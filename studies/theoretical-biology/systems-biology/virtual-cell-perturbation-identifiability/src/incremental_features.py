"""Validation-selected kernel additions to measured effects and gene identities.

The positive-weight families are extensions of a zero-weight search. This tests
the practical gain of adding the archived kernel, not conditional independence.
"""

from __future__ import annotations

import numpy as np

from src.common import RESULTS, read_json, sha256_file, write_json
from src.decoder_diagnostics import GRID
from src.module9_readout_interventions import kernel_path, make_design, sq
from src.prepare_readouts import BUNDLE, MANIFEST, N, V

ID_WEIGHTS = (0., .1, .25, .5, .75, .9, 1.)
GF_WEIGHTS = (0., .01, .03, .1, .25, .5, .75, .9, 1.)
OUT = RESULTS / "module10_incremental.json"


def kernels(archive, membership, additive):
    """Recover centered train/query Gram blocks in original ridge units.

    H=K(K+I)^-1, W=Q(K+I)^-1. Thus [K; Q]=[H; W](I-H)^-1.
    For the residual control, regress the unobserved feature vectors Z on
    centered membership M using *training rows only*. Compute the Gram of
    Z - M pinv(M_train) Z_train without requiring individual coordinates.
    """
    eye = np.eye(N)
    gram = np.linalg.solve((eye-archive[:N]).T, archive.T).T
    gram[:N] = (gram[:N]+gram[:N].T)/2
    check = np.linalg.solve(eye+gram[:N], gram.T).T
    if not np.allclose(check, archive, rtol=0, atol=1e-8):
        raise ArithmeticError("Archived ridge reconstruction failed")
    energy = np.trace(gram[:N])
    m = membership-membership[:N].mean(0)
    a = additive-additive[:N].mean(0)
    p = m @ np.linalg.pinv(m[:N])
    resid = (gram-p@gram[:N]) @ (eye-p[:N]).T
    orth = np.max(np.abs(resid @ m[:N]))/energy
    if orth > 1e-9:
        raise ArithmeticError("Identity residualization failed")
    blocks = {"measured": a@a[:N].T, "identity": m@m[:N].T,
              "gf": gram, "residual_gf": resid}
    diagnostics = dict(operator_error=np.max(np.abs(check-archive)),
                       orthogonality_error=orth, residual_trace_share=np.trace(resid[:N])/energy)
    for k in blocks.values():
        k *= energy/np.trace(k[:N])
        if not np.allclose(k.mean(1), 0, atol=1e-7) or np.linalg.eigvalsh(k[:N]).min() < -1e-7:
            raise ArithmeticError("Kernel is not centered and positive semidefinite")
    return blocks, diagnostics


def candidates(blocks):
    """Yield the shared zero-weight trials first, so ties favor simpler models."""
    for g in GF_WEIGHTS:
        for t in (ID_WEIGHTS if g < 1 else [0.]):
            base = (1-t)*blocks["measured"]+t*blocks["identity"]
            for extra in (["gf", "residual_gf"] if g else ["gf"]):
                groups = ["plus_"+extra] if g else ["baseline", "plus_gf", "plus_residual_gf"]
                if t == 0:
                    if not g:
                        groups.extend(["measured", "measured_plus_gf"])
                    elif extra == "gf":
                        groups.append("measured_plus_gf")
                if t == 1 or g == 1:
                    if not g:
                        groups.extend(["identity", "identity_plus_gf"])
                    elif extra == "gf":
                        groups.append("identity_plus_gf")
                if g == 1 and extra == "gf":
                    groups.append("gf_only")
                yield groups, (1-g)*base+g*blocks[extra], t, g


def tune(keys, train, val, archive):
    """Jointly select target, mixture and ridge penalty on validation only."""
    ctrl, membership, additive, cal, _, _ = make_design(keys, train)
    blocks, checks = kernels(archive, membership, additive)
    offsets = {"full": np.zeros_like(cal), "calibrated": cal, "additive": additive}
    moments = {}
    for label, offset in offsets.items():
        y = train-offset[:N]
        dv = val-offset[N:N+V]
        moments[label] = (y@y.T, dv@y.T, sq(dv).sum())
    best = {}
    for groups, k, t, g in candidates(blocks):
        w = kernel_path(k[:N], k[N:N+V])
        for label, (yy, vy, vv) in moments.items():
            costs = (vv+np.sum((w@yy)*w-2*w*vy, axis=(1, 2)))/V
            idx = np.argmin(costs)
            # Retain fixed-target controls alongside the joint search.
            tags = groups+[name+"_"+label for name in groups]
            for name in tags:
                if name not in best or costs[idx] < best[name][0]["validation_loss"]:
                    pick = dict(target=label, identity_weight=(1-g)*t, gf_weight=g,
                                penalty=GRID[idx], validation_loss=costs[idx])
                    best[name] = (pick, k)
    predictions, choices = {}, {}
    for name, (pick, k) in best.items():
        offset = offsets[pick["target"]]
        w = np.linalg.solve(k[:N]+pick["penalty"]*np.eye(N), k[-V:].T).T+1/N
        predictions[name] = offset[-V:]+w@(train-offset[:N])
        choices[name] = pick
    return ctrl, predictions, choices, checks


def analyze(bundle, selected):
    truth = bundle["truth"][:, selected].astype(float)
    names, losses, corrs, choices, checks = [], {}, {}, [], []
    for seed, order in enumerate(bundle["order"]):
        keys = bundle["conditions"][order]
        y = truth[order]
        ctrl, predictions, picks, diagnostics = tune(keys, y[:N], y[N:N+V], bundle["operators"][seed])
        checks.append(diagnostics)
        choices.append(picks)
        names.extend(keys[-V:])
        test = y[-V:]
        delta = test-ctrl
        delta -= delta.mean(1, keepdims=True)
        for tag, pred in predictions.items():
            losses.setdefault(tag, []).append(sq(pred-test))
            change = pred-ctrl
            change -= change.mean(1, keepdims=True)
            corrs.setdefault(tag, []).append(np.sum(change*delta, axis=1)/np.sqrt(sq(change)*sq(delta)))
    pair_names, loc = np.unique(names, return_inverse=True)
    scores, by_pair = {}, {}
    for tag, values in losses.items():
        arr = np.array(values)
        means = np.bincount(loc, weights=arr.ravel())/np.bincount(loc)
        by_pair[tag] = means
        scores[tag] = dict(loss=arr.mean(), by_seed=arr.mean(1), mean_l2=np.sqrt(arr).mean(),
                           equal_pair_loss=means.mean(), pearson=np.mean(corrs[tag]),
                           choices=[s[tag] for s in choices])
    comparisons = {}
    for tag in scores:
        if tag.startswith("plus_"):
            ref = tag.replace("plus_residual_gf", "baseline").replace("plus_gf", "baseline")
        elif "_plus_gf" in tag:
            ref = tag.replace("_plus_gf", "")
        else:
            continue
        diff = scores[ref]["by_seed"]-scores[tag]["by_seed"]
        pair = by_pair[ref]-by_pair[tag]
        vgain = [s[ref]["validation_loss"]-s[tag]["validation_loss"] for s in choices]
        if min(vgain) < -1e-9:
            raise ArithmeticError("Non-nested comparison")
        comparisons[tag] = dict(reference=ref, gain=diff.mean(), gain_by_seed=diff,
                                validation_gain=np.mean(vgain), equal_pair_gain=pair.mean(),
                                folds_won=np.sum(diff > 1e-9), folds_tied=np.sum(abs(diff) <= 1e-9),
                                pairs_won=np.sum(pair > 1e-9), pairs_tied=np.sum(abs(pair) <= 1e-9),
                                gf_weights=[s[tag]["gf_weight"] for s in choices])
    return dict(n_genes=truth.shape[1], n_pairs=len(pair_names), n_rows=len(names),
                comparisons=comparisons, scores=scores, checks=checks)


def main():
    digest = sha256_file(BUNDLE)
    if digest != read_json(MANIFEST)["sha256"]:
        raise ValueError("Readout input checksum mismatch")
    result = dict(input_sha256=digest, penalty_grid=GRID, identity_mix=ID_WEIGHTS, gf_mix=GF_WEIGHTS,
                  targets=["full", "calibrated", "additive"],
                  split_sizes=dict(training=N, validation=V, test=V),
                  interpretation="This tests additional predictive value under a finite search. "
                                 "A zero weight or negative mean gain does not establish absence "
                                 "of information or a causal role for pretraining.",
                  protocol="Normalize train traces. K=(1-g)((1-t)measured+t identity)+g GF. "
                           "Fit on train and select target, t, g and penalty by validation SSE. "
                           "Each extension includes g=0. Residual GF removes linear identity "
                           "features on train. No test refit. Gains are reference minus extension "
                           "mean squared L2 loss. Folds and repeated pairs are dependent. "
                           "Reported identity_weight is (1-g)t. The measured weight is (1-g)(1-t). "
                           "Targets full, calibrated and additive denote the raw outcome, residual "
                           "from calibrated additive predictions and raw additive residual.")
    with np.load(BUNDLE, allow_pickle=False) as bundle:
        targets = {p for z in bundle["conditions"] for p in z.split("+") if p != "ctrl"}
        exclude = [i for i,g in enumerate(bundle["genes"][:1000]) if g not in targets]
        for label, panel in [("primary", slice(1000)), ("exclude_targets", exclude), ("top5000", slice(5000))]:
            result[label] = analyze(bundle, panel)
            print(label, result[label]["comparisons"]["plus_gf"])
    write_json(OUT, result)


if __name__ == "__main__":
    main()
