"""Small, lossless readout inputs from the published RDS export."""
from pathlib import Path

import numpy as np

from src.common import DATA, sha256_file, write_json
from src.module6_foundation_model_benchmark_audit import MODELS
from src.prepare_prediction_moments import read_vectors, ARCHIVE_URL, MD5, PARAMS_MD5

BUNDLE = DATA / "norman_readout_inputs.npz"
MANIFEST = DATA / "norman_readout_sources.json"
N, V = 163, 31


def recover(y, prediction):
    """Recover train and query operators with a separate 4,500-gene check."""
    n = len(y)
    mu = y.mean(0)
    a, b = y-mu, prediction-mu
    cols = np.arange(0, 1000, 2)
    if np.linalg.matrix_rank(a[:, cols], tol=1e-8) != n-1:
        raise ValueError("Coefficient recovery needs full centered row rank")
    weights = b[:, cols] @ np.linalg.pinv(a[:, cols], rcond=1e-10)
    h = weights[:n]
    eig = np.linalg.eigvalsh((h+h.T)/2)
    error = weights @ a - b
    check = np.delete(np.arange(a.shape[1]), cols)
    diag = dict(max_absolute_error=abs(error).max(),
                extra_genes_relative_error=np.linalg.norm(error[:, check])/np.linalg.norm(b[:, check]),
                asymmetry=np.linalg.norm(h-h.T)/np.linalg.norm(h),
                max_row_sum=abs(weights.sum(1)).max(),
                min_eigenvalue=eig.min(), max_eigenvalue=eig.max())
    if (max(diag[k] for k in ("max_absolute_error","extra_genes_relative_error","asymmetry","max_row_sum")) > 1e-8
            or eig.min() < -1e-8 or eig.max() >= 1):
        raise ArithmeticError("Unstable ridge reconstruction")
    return weights, diag


def shrinkage_inputs(training, fits):
    """Absolute stability of training degrees of freedom, with no extrapolation."""
    n = len(training)
    y = training-training.mean(0)
    if np.linalg.matrix_rank(y, tol=1e-8) != n-1:
        raise ValueError("Deficient centered outcome span")
    inv = np.linalg.pinv(y, rcond=1e-10)
    norm = np.sqrt(n)
    out = {}
    for model, fit in fits.items():
        f = fit-fit.mean(0)
        h = f @ inv
        sym = (h+h.T)/2
        eig, u = np.linalg.eigh(sym)
        # One compatible training operator, not an estimate of held-out effects.
        feasible = (u*np.clip(eig, 0, 1-1e-10)) @ u.T
        feasible = feasible-feasible.mean(0)
        feasible = feasible-feasible.mean(1,keepdims=True)
        out[model] = dict(trace=np.trace(h), largest=eig.max(),
                          compatible_rms_l2=np.linalg.norm(feasible @ y-f)/norm)
    return dict(models=out, trace_sensitivity=norm*np.linalg.norm(inv),
                spectral_sensitivity=norm*np.linalg.norm(inv,2))


def prepare_readouts(directory: Path):
    operators, diagnostics, orders, errors, spreads = [], [], [], [], []
    shrinkage = []
    truth = read_vectors(directory, 1, "ground_truth")
    labels = sorted(truth)
    genes = (directory/"genes1.txt").read_text().splitlines()
    values = np.stack([truth[k] for k in labels])
    if not np.array_equal(values, values.astype("f")):
        raise ValueError("Expression conversion would lose precision")
    for seed in range(1, 6):
        groups = [(directory/f"split-{seed}-{s}.txt").read_text().splitlines()
                  for s in ("train", "val", "test")]
        keys = sum(groups, [])
        if (list(map(len, groups)) != [N,V,V] or sorted(keys) != labels
                or not all("+" in k for k in keys[N:]) or "ctrl" not in groups[0]):
            raise ValueError("Unexpected partitions")
        ix = [labels.index(k) for k in keys]
        orders.append(ix)
        y = values[ix]
        def stack(name):
            raw = read_vectors(directory, seed, name)
            return np.stack([raw[k] for k in keys])
        if not (np.array_equal(y, stack("ground_truth"))
                and genes == (directory/f"genes{seed}.txt").read_text().splitlines()):
            raise ValueError("Truth or gene order changed across splits")
        weights, diag = recover(y[:N], stack("geneformer"))
        shrinkage.append(shrinkage_inputs(y[:N,:1000],
                        {k:stack(k)[:N,:1000] for k in ("geneformer","scbert","uce")}))
        operators.append(weights)
        diagnostics.append(diag)
        dbl = [i for i in range(N) if "+" in keys[i]]
        if len(dbl) != 62:
            raise ValueError("Expected 62 training doubles")
        err, var = [], []
        for method in MODELS:
            z = stack(method)[:, :1000]
            err.append(np.sum((z-y[:, :1000])**2, axis=1))
            def centered(a):
                return np.sum((a-a.mean(0))**2)
            var.append([centered(z[idx])/centered(y[idx, :1000]) for idx in (dbl, slice(-V,None))])
        errors.append(err)
        spreads.append(var)
    np.savez_compressed(BUNDLE, conditions=labels, genes=genes, truth=values.astype("f"),
                        order=orders, operators=operators, models=MODELS,
                        squared_errors=errors, variance_ratios=spreads)
    write_json(MANIFEST, dict(archive=ARCHIVE_URL, archive_md5=MD5, params_md5=PARAMS_MD5,
                              sha256=sha256_file(BUNDLE), reconstruction=diagnostics, shrinkage=shrinkage,
                              operator="Centered training rows followed by validation and test queries",
                              order=["163 training", "31 validation", "31 test"],
                              variance_ratios=["62 training doubles", "31 test doubles"],
                              reconstruction_columns="Zero-based columns 0, 2, ..., 998 of the 5000 readouts"))


if __name__ == "__main__":
    import sys
    prepare_readouts(Path(sys.argv[1]))
