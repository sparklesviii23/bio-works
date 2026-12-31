"""Evaluate a supplied condition embedding without fitting on held-out doubles."""
import numpy as np

from src.external_static import CACHE, panel, splits
from src.module9_readout_interventions import center, make_design, sq
from src.module10_pretraining import WIDE
from src.prepare_readouts import BUNDLE, N, V


def rows(dataset, fold):
    if fold not in range(1, 6):
        raise ValueError("Fold must be 1 through 5")
    if dataset == "norman":
        with np.load(BUNDLE) as b:
            return b["conditions"], b["truth"][:, :1000].astype(float), b["order"][fold-1], N, V
    if dataset not in ("wessels23", "replogle20"):
        raise ValueError("Unknown screen")
    with np.load(CACHE/(dataset+".npz")) as b:
        keys, y = b["keys"], b["y"]
        train, val, test = list(splits(keys))[fold-1]
        return keys, y[:, panel(keys, y)].astype(float), np.r_[train, val, test], len(train), len(val)


def ridge_path(features, n):
    """Validation and test weights for the same normalized training trace."""
    x = features-features[:n].mean(0)
    k = x @ x[:n].T
    trace = np.trace(k[:n])
    if not np.isfinite(trace) or trace <= 0:
        raise ValueError("Empty representation")
    k *= n/trace
    eig, u = np.linalg.eigh(k[:n])
    return ((k[n:] @ u)[None, :, :]/(np.maximum(eig, 0)[None, None, :]+WIDE[:, None, None])) @ u.T


def score(dataset, fold, features):
    """Return one JSON-compatible record. All penalties and mixtures use validation only."""
    keys, truth, order, n, v = rows(dataset, fold)
    x = np.asarray(features, dtype=float)
    if x.shape != (len(keys), 512) or not np.isfinite(x).all():
        raise ValueError("Expected finite 512-dimensional representations in original condition order")
    if np.count_nonzero(x[keys == "ctrl"]):
        raise ValueError("The benchmark sets the control feature to zero")
    keys, truth, x = keys[order], truth[order], x[order]
    y, val, test = truth[:n], truth[n:n+v], truth[n+v:]
    _, m, additive, cal, doubles, gamma = make_design(keys, y)
    singles = np.flatnonzero(m[:n].sum(1) == 1)
    if not (np.all(m[n:].sum(1) == 2) and len(doubles) > 1):
        raise ValueError("Expected training and held-out pairs")

    # Compose in feature space before the same fitted linear decoder. The
    # scale and offset use only observed training doubles and single features.
    sums = m @ x[singles]
    a, b = center(x[doubles]), center(sums[doubles])
    energy = np.sum(b*b)
    slope = np.sum(a*b)/energy if energy else 0.
    share = sq(a-slope*b).sum()/sq(a).sum() if np.any(a) else 0.
    composed = x[doubles].mean(0)+slope*(sums[n:]-sums[doubles].mean(0))
    mean = x[:n].mean(0)
    z = x[:n]-mean
    beta = z.T @ np.linalg.solve(z @ z.T + np.eye(n), center(y))
    pred = dict(fixed=y.mean(0)+(x[n:]-mean) @ beta,
                recomposed=y.mean(0)+(composed-mean) @ beta,
                additive=additive[n:], calibrated=cal[n:])

    penalties = {}
    def choose(key, weights, baseline):
        delta = y-baseline[:n]
        offset = baseline[n:]+delta.mean(0)
        response = center(delta)
        # Validation loss up to a constant, in the training row dimension.
        w = weights[:, :v]
        residual = val-offset[:v]
        cost = np.sum((w @ (response @ response.T))*w - 2*w*(residual @ response.T), axis=(1, 2))
        j = int(np.argmin(cost))
        penalties[key] = float(WIDE[j])
        pred[key] = offset + weights[j] @ response

    gf = ridge_path(x, n)
    choose("tuned", gf, np.zeros_like(truth))
    choose("gf_calibrated", gf, cal)
    choose("measured", ridge_path(additive, n), cal)
    direction = pred["gf_calibrated"]-pred["measured"]
    denom = sq(direction[:v]).sum()
    frac = np.clip(np.sum(direction[:v]*(val-pred["measured"][:v]))/denom, 0, 1) if denom else 0.
    pred["mixed"] = pred["measured"]+frac*direction
    losses = {name: sq(p[v:]-test) for name, p in pred.items()}
    if not all(np.isfinite(s).all() for s in losses.values()):
        raise ArithmeticError("Nonfinite held-out scores")
    return dict(dataset=dataset, fold=int(fold), pairs=keys[n+v:].tolist(), n_train=n, n_val=v,
                loss={k: float(z.mean()) for k, z in losses.items()},
                losses={k: z.tolist() for k, z in losses.items()}, penalties=penalties,
                slope=float(slope), train_nonadditive_share=float(share),
                calibration_slope=float(gamma), mixed_gf_weight=float(frac))

