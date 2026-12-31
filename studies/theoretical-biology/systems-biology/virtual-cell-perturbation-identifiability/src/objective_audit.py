"""Test the error pattern predicted by a change of loss, without retraining.

The fourth-power optimum here is the best *constant* for one condition and
gene. A shared, regularized model with random control inputs need not reach it.
Only the training-doubles offsets below can be applied without test outcomes.
"""
from pathlib import Path

import numpy as np
from scipy.sparse import csr_matrix

from src.common import DATA, sha256_file, write_json
from src.prepare_prediction_moments import read_vectors
from src.prepare_readouts import BUNDLE, N, V

OBJECTIVE_DATA = DATA / "norman_objective_checks.json"
METHODS = ("scfoundation", "gears", "scgpt")
HALF_SEED = 1207


def fourth_shift(moments):
    """Solve d^3 + 3 Var(Y) d = E[(Y - EY)^3] for d = argmin L4 - EY."""
    m, m2, m3 = np.asarray(moments, dtype=float)
    var = np.maximum(m2 - m*m, 0)
    skew = m3 - m**3 - 3*m*var
    # Hyperbolic form of the real root avoids cancellation when skew is small.
    d = np.zeros_like(m)
    idx = var > 0
    sd = np.sqrt(var[idx])
    d[idx] = 2*sd * np.sinh(np.arcsinh(skew[idx]/(2*sd**3))/3)
    if not np.allclose(d**3 + 3*var*d, skew, rtol=0, atol=1e-10):
        raise ArithmeticError("Fourth-power optimum failed stationarity check")
    return d


def cell_moments(path, labels, genes):
    """Stream CSR expression and compute raw moments for disjoint cell halves."""
    import h5py

    with h5py.File(path, "r") as f:
        x = f["X"]
        g = f["var/gene_name"].asstr()[:]
        gene_id = {name: j for j, name in enumerate(g)}
        cols = np.array([gene_id[name] for name in genes])
        if len(gene_id) != len(g) or len(set(cols)) != len(genes):
            raise ValueError("Nonunique gene names")
        name, condition = f["obs/condition_name"], f["obs/condition"]
        codes, long_codes = condition["codes"][:], name["codes"][:]
        categories = ["+".join(sorted(k.split("+"))) for k in condition["categories"].asstr()[:]]
        if len(set(categories)) != len(categories) or x.attrs["encoding-type"] != "csr_matrix":
            raise ValueError("Expected unique conditions and CSR input")
        # The referenced GEARS fork uses this condition-specific loss filter.
        # Check membership even for held-out pairs as a panel consistency check.
        rng = np.random.default_rng(HALF_SEED)
        group = np.full(len(codes), -1)
        for i, label in enumerate(labels):
            rows = np.flatnonzero(codes == categories.index(label))
            code, = np.unique(long_codes[rows])
            mask = f["uns/non_zeros_gene_idx"][name["categories"].asstr()[code]][:]
            if not np.isin(cols, mask).all():
                raise ValueError("A panel gene is excluded by the reference loss filter")
            group[rng.permutation(rows)] = 2*i + np.arange(len(rows)) % 2
        count = np.bincount(group[group >= 0], minlength=2*len(labels)).reshape(-1, 2)
        if count.min() == 0:
            raise ValueError("Missing cell half")
        sums = np.zeros((3, 2*len(labels), len(cols)))
        ptr = x["indptr"][:]
        for start in range(0, len(group), 2048):
            end = min(start + 2048, len(group))
            entries = slice(ptr[start], ptr[end])
            block = csr_matrix((x["data"][entries], x["indices"][entries],
                                ptr[start:end+1]-ptr[start]), shape=(end-start, len(g)))
            ids = group[start:end]
            use = ids >= 0
            values = block[use][:, cols].toarray().astype(float)
            for power in range(1, 4):
                np.add.at(sums[power-1], ids[use], values**power)
    sums = sums.reshape(3, len(labels), 2, len(cols))
    return count, sums.sum(2)/count.sum(1)[:, None], sums/count[:, :, None]


def loss(x):
    return np.mean(np.sum(x*x, axis=-1))


def alignment(error, shift):
    """Projection through zero. A perfect signature gives unit slope and cosine."""
    dot = np.mean(np.sum(error*shift, axis=-1))
    a, b = loss(error), loss(shift)
    nz = (error != 0) & (shift != 0)
    return dict(error_sq=a, shift_sq=b, slope=dot/b, cosine=dot/np.sqrt(a*b),
                sign_agreement=np.mean(error[nz]*shift[nz] > 0))


def components(error, shift):
    e, d = error.mean(0), shift.mean(0)
    return dict(total=alignment(error, shift), mean=alignment(e, d),
                centered=alignment(error-e, shift-d))


def average(rows):
    if isinstance(rows[0], dict):
        return {key: average([r[key] for r in rows]) for key in rows[0]}
    return np.mean(rows)


def prepare_objective(path: Path, vectors_dir: Path):
    """Rebuild the diagnostic from the Norman H5AD and exported RDS vectors."""
    with np.load(BUNDLE) as data:
        conditions, genes, orders = data["conditions"], data["genes"][:1000], data["order"]
        pairs = np.array(["+" in name for name in conditions])
        labels, truth = conditions[pairs], data["truth"][pairs, :1000].astype(float)
    if truth.shape != (124, 1000) or orders.shape != (5, N + 2*V):
        raise ValueError("Unexpected Norman data dimensions")
    count, moments, half = cell_moments(path, labels, genes)
    max_error = np.max(np.abs(moments[0]-truth))
    if max_error > 1e-5:
        raise ValueError("Cell means disagree with archived truth")
    delta, half_delta = fourth_shift(moments), fourth_shift(half)
    index = {k: i for i, k in enumerate(labels)}
    by_model = {name: [] for name in METHODS}
    for seed, order in enumerate(orders, 1):
        if (vectors_dir/f"genes{seed}.txt").read_text().splitlines()[:1000] != genes.tolist():
            raise ValueError("Unexpected archive gene order")
        train = [index[k] for k in conditions[order[:N]] if k in index]
        test = [index[k] for k in conditions[order[-V:]]]
        if len(set(train)) != 62 or len(set(test)) != V or set(train) & set(test):
            raise ValueError("Inconsistent double perturbation splits")
        for model in METHODS:
            raw = read_vectors(vectors_dir, seed, model)
            pred = np.stack([raw[k][:1000] for k in labels])
            error = pred-truth
            # Keep each test cell out of the half estimating its matching shift.
            cross = [components(pred[test]-half[0, test, i], half_delta[test, 1-i])
                     for i in (0, 1)]
            by_model[model].append(dict(
                train=components(error[train], delta[train]),
                test=components(error[test], delta[test]),
                test_disjoint_cells=average(cross),
                test_loss=dict(raw=loss(error[test]),
                               subtract_train_shift=loss(error[test]-delta[train].mean(0)),
                               subtract_train_error=loss(error[test]-error[train].mean(0)))))
    summary = {k: average(rows) for k, rows in by_model.items()}
    runners = "https://github.com/const-ae/linear_perturbation_prediction-Paper/blob/bfa6eeea2bd145a1af2ec0127a2e808cc38456a9/benchmark/src/"
    fork = "https://github.com/biomap-research/scFoundation/blob/69b0710660aded7e071d4f67e9f3ac03b096e587/"
    result = dict(
        h5ad=path.name, h5ad_sha256=sha256_file(path), readouts_sha256=sha256_file(BUNDLE),
        code_references=dict(loss=fork+"GEARS/gears/utils.py#L251-L276",
                             gene_filter=fork+"GEARS/gears/gears.py#L70-L74",
                             scfoundation=runners+"run_scfoundation.py#L62-L89",
                             gears=runners+"run_gears.py#L30-L66",
                             scgpt=runners+"run_scgpt.py#L311-L327"),
        comparator="The published Norman runners reference the same GEARS fork for scFoundation "
                   "and GEARS. The scGPT runner uses squared error. Runtime commits unverified.",
        pairs=len(labels), genes=len(genes), cells=count.sum(),
        min_cells=count.sum(1).min(), max_cells=count.sum(1).max(),
        max_abs_mean_error=max_error, reference_filter="All panel entries in uns/non_zeros_gene_idx",
        shift="Unconstrained empirical fourth-power optimum minus observed cell mean",
        error="Archived prediction minus observed cell mean",
        projection="Slope through zero of error on shift. Sign agreement excludes ties.",
        aggregation="Equal average across five overlapping splits, 62 train and 31 test doubles each. "
                    "Mean and centered refer to averaging over pairs separately by gene within split.",
        test_disjoint_cells="Two directions averaged. Estimate shift and error on opposite halves "
                            "of cells per test pair, leaving predictions fixed.",
        cell_split_seed=HALF_SEED,
        test_loss="Mean squared L2 over test pairs. Subtract the unscaled mean training-double "
                  "shift or training-double error by gene. No test shifts used in these corrections.",
        interpretation="Diagnostic only. A shared predictor need not attain per-gene optima. "
                       "Neither alignment nor offset removal establishes a training-loss effect.",
        summary=summary, folds=by_model)
    write_json(OBJECTIVE_DATA, result)
    return result


if __name__ == "__main__":
    import sys
    prepare_objective(Path(sys.argv[1]), Path(sys.argv[2]))
