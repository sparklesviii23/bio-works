"""Exploratory ridge sensitivity for the three archived embedding-plus-ridge adapters."""

import numpy as np


ADAPTERS = ("geneformer", "scbert", "uce")
GRID = np.logspace(-3, 5, 33)


def ridge_path(training_y, fitted, query, ratios):
    """Transport a centered ridge fit to other penalty ratios, or decline an unstable transport.

    On the centered subspace H = K (K+lambda Id)^-1. From the training
    outcomes and fits, recover H using only training genes. Test reconstruction
    on a second set of genes. No held-out pair labels are used.
    """
    n = len(training_y)
    mu = training_y.mean(axis=0)
    y, f, q = training_y-mu, fitted-mu, query-mu
    left, right = np.arange(0, y.shape[1], 2), np.arange(1, y.shape[1], 2)
    if np.linalg.matrix_rank(y[:, left], tol=1e-8) != n-1:
        raise ValueError("Centered training labels must have rank n-1")
    inv = np.linalg.pinv(y[:, left], rcond=1e-10)
    h, w = f[:, left] @ inv, q[:, left] @ inv
    holdout = np.vstack([h, w]) @ y[:, right]
    both = np.vstack([f, q])[:, right]
    reconstruction = np.linalg.norm(holdout-both)/max(np.linalg.norm(both), 1e-15)
    asym = np.linalg.norm(h-h.T)/max(np.linalg.norm(h), 1e-15)
    eig = np.linalg.eigvalsh((h+h.T)/2)
    checks = dict(heldout_genes_relative_error=reconstruction, asymmetry=asym,
                  min_eigenvalue=eig.min(), max_eigenvalue=eig.max(), trace=np.trace(h))
    # Do not amplify numerical noise from nearly constant archived predictions.
    if max(reconstruction, asym, -eig.min(), eig.max()-1.) > 1e-8:
        return checks, None
    if np.any(np.asarray(ratios) <= 0):
        raise ValueError("Ridge ratios must be positive")
    # H_r = [r Id + (1-r) H]^-1 H. The equivalent query weights multiply
    # the same inverse on the right, and Y is centered across training rows.
    paths = []
    for r in ratios:
        transported = np.linalg.solve((r*np.eye(n)+(1-r)*h).T, w.T).T
        paths.append(mu+transported @ y)
    return checks, np.stack(paths)


def decoder_check(raw, keys):
    train = sorted(set(raw["ground_truth"])-set(keys[0])-set(keys[1]))
    if len(train) != 163 or "ctrl" not in train:
        raise ValueError("Incomplete training conditions")
    def values(model, labels):
        return np.stack([raw[model][k][:1000] for k in labels])
    y = values("ground_truth", train)
    held = keys[0]+keys[1]
    truth = values("ground_truth", held)
    def loss(a):
        return np.sum(a*a, axis=-1).reshape(-1, 2, len(keys[0])).mean(axis=-1)
    out = {"constant_train_mean": loss(truth-y.mean(axis=0))[0], "methods": {}}
    for model in ADAPTERS:
        query = values(model, held)
        checks, paths = ridge_path(y, values(model, train), query, GRID)
        record = {"checks": checks, "raw": loss(truth-query)[0],
                  "distance_to_train_mean": loss(query-y.mean(axis=0))[0],
                  "path": None}
        if paths is not None:
            if not np.allclose(paths[GRID == 1][0], query, rtol=0., atol=1e-8):
                raise ArithmeticError("Original penalty did not reproduce the archived prediction")
            record["path"] = loss(paths-truth)
        out["methods"][model] = record
    return out


def evaluate_decoder_checks(data):
    folds, ratios = data["folds"], np.array(data["penalty_ratios"])
    output = {"constant_mean_test_loss": np.mean([s["constant_train_mean"][1] for s in folds])}
    for name in ADAPTERS:
        runs = [s["methods"][name] for s in folds]
        result = dict(mean_sq_distance_to_train_mean=np.mean([r["distance_to_train_mean"][1] for r in runs]),
                      original_test_loss=np.mean([r["raw"][1] for r in runs]),
                      eligible_splits=sum(r["path"] is not None for r in runs))
        if result["eligible_splits"] == len(runs):
            costs = np.stack([r["path"] for r in runs])
            chosen = np.argmin(costs[:, :, 0], axis=1)
            tested = costs[np.arange(len(runs)), chosen, 1]
            result.update(selected_ratios=ratios[chosen], test_by_seed=tested, test_loss=tested.mean(),
                          best_per_split_test_bound=costs[:, :, 1].min(axis=1).mean(),
                          n_improved=sum(x < r["raw"][1] for x, r in zip(tested, runs)))
        output[name] = result
    return output
