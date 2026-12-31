"""Controlled changes to the ridge readout using a fixed archived feature map."""

from __future__ import annotations

import numpy as np
import pandas as pd

from src.common import DATA, RESULTS, read_json, sha256_file, write_json
from src.decoder_diagnostics import GRID
from src.mask_diagnostic import mask_check
from src.prepare_readouts import BUNDLE, MANIFEST, N, V

ORIGINAL = int(np.flatnonzero(GRID == 1)[0])


def center(a):
    return a-a.mean(0)


def sq(a):
    return np.einsum("ij,ij->i", a, a)


def make_design(keys, y):
    """Use only the training conditions to construct single-gene features."""
    single = [i for i, z in enumerate(keys[:len(y)]) if z != "ctrl" and "+" not in z]
    columns = {keys[i]: j for j, i in enumerate(single)}
    membership = np.zeros((len(keys), len(single)))
    for i, z in enumerate(keys):
        if z != "ctrl":
            for g in z.split("+"):
                membership[i, columns[g]] = 1
    ctrl = y[list(keys[:len(y)]).index("ctrl")]
    additive = ctrl + membership @ (y[single]-ctrl)
    doubles = np.flatnonzero(membership[:len(y)].sum(1) == 2)
    a, b = center(additive[doubles]), center(y[doubles])
    slope = np.sum(a*b)/np.sum(a*a)
    baseline = y[doubles].mean(0)+slope*(additive-additive[doubles].mean(0))
    # No residual label for control or singles. Preserve those measured responses.
    keep = np.flatnonzero(membership[:len(y)].sum(1) < 2)
    baseline[keep] = additive[keep] = y[keep]
    return ctrl, membership, additive, baseline, doubles, slope


def kernel_path(k, q):
    """Grid of linear prediction operators, including an unpenalized intercept."""
    n = len(k)
    eig, u = np.linalg.eigh((k+k.T)/2)
    return ((q @ u)[None, :, :]/(eig[None, None, :]+GRID[:, None, None])) @ u.T + 1/n


def operators(archive, membership, additive):
    """Keep archived features fixed. Give both control kernels the same training trace."""
    n = archive.shape[1]
    h, w = archive[:n], archive[n:]
    diff = np.eye(n)-h
    energy = np.trace(np.linalg.solve(diff, h))
    eig, u = np.linalg.eigh((h+h.T)/2)
    denom = GRID[:, None] + (1-GRID[:, None])*eig
    paths = dict(geneformer=((w @ u)[None, :, :]/denom[:, None, :]) @ u.T + 1/n)
    if not np.allclose(paths["geneformer"][ORIGINAL], w+1/n, rtol=0, atol=1e-10):
        raise ArithmeticError("Wrong original operator")
    for name, x in [("identity", membership), ("measured", additive)]:
        centered = x-x[:n].mean(0)
        k = centered @ centered[:n].T
        k *= energy/np.trace(k[:n])
        paths[name] = kernel_path(k[:n], k[n:])
    return paths


def shuffle_loss(weights, labels, target):
    """Exact mean loss over every permutation of the double residual labels."""
    m = len(labels)
    if m < 2:
        raise ValueError("Need at least two labels")
    expected = weights.sum(1, keepdims=True)*labels.mean(0)
    dispersion = np.sum(center(labels)**2)*np.sum(center(weights.T)**2)/(m-1)
    return (sq(expected-target).sum()+dispersion)/len(target)


def select(path, y, validation, offset):
    """Minimize validation SSE. Inputs contain no test outcomes."""
    delta = validation-offset[:len(validation)]
    w = path[:, :len(validation)]
    # Coefficient form avoids materializing a grid of 5000-gene predictions.
    costs = np.sum((w @ (y @ y.T))*w-2*w*(delta @ y.T), axis=(1, 2))
    return int(np.argmin(costs))


def classify_fit(bundle):
    """Compare the same double perturbations across train and test assignments."""
    keys = bundle["conditions"][bundle["order"]]
    groups = []
    for row in keys:
        groups.append([("train" if i < N else "test" if i >= N+V else "val")
                       if "+" in k else "single_or_ctrl" for i, k in enumerate(row)])
    groups = np.array(groups)
    common = sorted(set(keys[groups == "train"]) & set(keys[groups == "test"]))
    scores = {}
    for j, model in enumerate(bundle["models"]):
        err = bundle["squared_errors"][:, j]
        by = [np.array([err[(keys == k) & (groups == g)].mean() for k in common])
              for g in ("train", "test")]
        train, test = bundle["variance_ratios"][:, j].mean(0)
        scores[str(model)] = dict(matched_train=by[0].mean(), matched_test=by[1].mean(),
                                  train_lower=int((by[0] < by[1]).sum()),
                                  variance_ratio_train=train, variance_ratio_test=test)
    return dict(n_pairs=len(common), methods=scores)


def evaluate_fold(keys, truth, archive):
    y, val, test = truth[:N], truth[N:N+V], truth[N+V:]
    ctrl, membership, additive, baseline, d, slope = make_design(keys, y)
    a, b = additive[N:], baseline[N:]
    targets = {"full": (y, np.zeros_like(a)), "additive": (y-additive[:N], a),
               "calibrated": (y-baseline[:N], b)}
    paths = operators(archive, membership, additive)
    predictions = dict(additive=a[V:], calibrated=b[V:])
    choices, shuffled = {}, {}
    for name, path in paths.items():
        for label, (response, offset) in targets.items():
            tag = name+"_"+label
            best = select(path, response, val, offset)
            choices[tag] = GRID[best]
            def predict(k):
                return offset[V:] + path[k, V:] @ response
            predictions[tag] = predict(best)
            if name == "geneformer":
                predictions[tag+"_original"] = predict(ORIGINAL)
                predictions[tag+"_fixed"] = predict(int(np.flatnonzero(GRID == choices["geneformer_full"])[0]))
            if label == "calibrated":
                shuffled[tag] = shuffle_loss(path[best, V:][:, d], response[d], test-offset[V:])
    m = paths["geneformer"][ORIGINAL, V:]
    h = archive[:N]+1/N
    # Delete the entire block of training doubles from the decoder only.
    deletion = np.linalg.solve(np.eye(len(d))-h[np.ix_(d,d)], y[d]-h[d] @ y)
    predictions["geneformer_singles_only_fit"] = m @ y - m[:, d] @ deletion
    main = m @ additive[:N] - additive[-V:]
    other = predictions["geneformer_additive_original"]-test
    if not np.allclose(main+other, predictions["geneformer_full_original"]-test, rtol=0, atol=1e-9):
        raise ArithmeticError("Full error identity failed")
    weights = m @ membership[:N]
    active = membership[-V:] == 1
    # Replace only coefficients on the two known gene effects. Keep all other terms fixed.
    single_idx = [i for i,z in enumerate(keys[:N]) if "+" not in z and z != "ctrl"]
    own = ((weights-1)*active) @ (y[single_idx]-ctrl)
    predictions["geneformer_replace_own"] = predictions["geneformer_full_original"]-own
    predictions["geneformer_remove_other_genes"] = predictions["geneformer_full_original"]-main+own
    components = dict(slope=slope, main=sq(main).mean(), remaining=sq(other).mean(),
                      cross=2*np.sum(main*other)/len(test),
                      own_gene_mean_weight=weights[active].mean(),
                      own_gene_median_weight=np.median(weights[active]),
                      other_gene_mass_sq=sq(weights*(~active)).mean(),
                      own_cost=sq(own).mean(), other_cost=sq(main-own).mean())
    def change_corr(pred):
        y0, p0 = center((test-ctrl).T).T, center((pred-ctrl).T).T
        return np.sum(y0*p0, axis=1)/np.sqrt(sq(y0)*sq(p0))
    return dict(choices=choices, components=components, shuffled=shuffled,
                losses={k: sq(test-p) for k,p in predictions.items()},
                pearson={k: change_corr(p) for k,p in predictions.items()})


def analyze(bundle, selected, panel):
    keys = bundle["conditions"][bundle["order"]]
    truth = bundle["truth"][:, selected].astype(float)
    rows, folds = [], []
    for seed, order in enumerate(bundle["order"]):
        fold = evaluate_fold(keys[seed], truth[order], bundle["operators"][seed])
        folds.append(fold)
        if panel == "primary":
            if not np.allclose(fold["losses"]["geneformer_full_original"],
                               bundle["squared_errors"][seed,0,-V:], rtol=0, atol=1e-8):
                raise ArithmeticError("Published predictions changed")
        rows.extend(dict(seed=seed+1, pair=z, panel=panel, **{k:v[j] for k,v in fold["losses"].items()})
                    for j,z in enumerate(keys[seed,-V:]))
    frame = pd.DataFrame(rows)
    names = list(folds[0]["losses"])
    by_seed = frame.groupby("seed")[names].mean()
    by_pair = frame.groupby("pair")[names].mean()
    scores = {}
    for k in names:
        scores[k] = dict(loss=frame[k].mean(), by_seed=by_seed[k].values,
                         mean_l2=np.sqrt(frame[k]).mean(), equal_pair_loss=by_pair[k].mean(),
                         pearson=np.mean([f["pearson"][k] for f in folds]),
                         pairs_better_than_calibrated=(by_pair[k]<by_pair["calibrated"]).sum())
        if k in folds[0]["choices"]:
            scores[k]["penalties"] = [s["choices"][k] for s in folds]
        if k in folds[0]["shuffled"]:
            scores[k]["expected_shuffled_loss"] = np.mean([s["shuffled"][k] for s in folds])
    comp = {k:np.mean([f["components"][k] for f in folds]) for k in folds[0]["components"]}
    return dict(scores=scores, components=comp, n_pairs=len(by_pair), n_genes=truth.shape[1]), frame


def shrinkage_bounds(folds):
    """Uniform bounds under a stated upper limit on centered training-fit discrepancy."""
    results = {}
    for model in folds[0]["models"]:
        values = [r["models"][model] for r in folds]
        bounds = []
        for tol in (1e-5, 1e-4, 1e-3):
            lower = [x["trace"]-tol*r["trace_sensitivity"] for x,r in zip(values, folds)]
            upper = [x["trace"]+tol*r["trace_sensitivity"] for x,r in zip(values, folds)]
            eig = [x["largest"]+tol*r["spectral_sensitivity"] for x,r in zip(values, folds)]
            bounds.append(dict(rms_l2_tolerance=tol, trace_lower=max(min(lower),0.),
                               trace_upper=max(upper), largest_eigenvalue_upper=min(max(eig),1.)))
        results[model] = dict(max_compatible_rms_l2=max(x["compatible_rms_l2"] for x in values),
                              bounds=bounds)
    return results


def main():
    meta = read_json(MANIFEST)
    if sha256_file(BUNDLE) != meta["sha256"]:
        raise ValueError("Readout input checksum mismatch")
    with np.load(BUNDLE, allow_pickle=False) as bundle:
        targets = {part for z in bundle["conditions"] for part in z.split("+") if part != "ctrl"}
        exclude = [i for i,g in enumerate(bundle["genes"][:1000]) if g not in targets]
        output = dict(seen_vs_unseen=classify_fit(bundle), penalty_grid=GRID,
                      shrinkage=shrinkage_bounds(meta["shrinkage"]),
                      reconstruction_error=max(k["max_absolute_error"] for k in meta["reconstruction"]))
        inputs = read_json(DATA/"norman_input_checks.json")
        objective = read_json(DATA/"norman_objective_checks.json")
        if (objective["h5ad_sha256"] != inputs["h5ad_sha256"]
                or objective["readouts_sha256"] != meta["sha256"]):
            raise ValueError("Mismatched objective audit")
        output["mask"] = mask_check(bundle, inputs, exclude, make_design, N, V)
        parts = []
        for name, panel in [("primary", slice(1000)), ("exclude_targets", exclude), ("top5000", slice(5000))]:
            output[name], part = analyze(bundle, panel, name)
            parts.append(part)
        pd.concat(parts).to_csv(DATA/"norman_readout_losses.csv", index=False, float_format="%.10g")
        write_json(RESULTS/"module9_readout_interventions.json", output)


if __name__ == "__main__":
    main()
