"""Static scGPT gene-label assignment controls for the Norman double splits.

Run with no arguments using the small derived Gram. To rebuild that Gram,
supply --extract DIR containing official best_model.pt and vocab.json. Only
this optional step requires PyTorch with weights_only support.
"""

from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np

from src.common import DATA, RESULTS, read_json, sha256_file, write_json
from src.decoder_diagnostics import GRID
from src.module9_readout_interventions import kernel_path, make_design, sq
from src.prepare_readouts import BUNDLE, MANIFEST, N, V

KERNEL = DATA / "norman_static_kernels.npz"
WEIGHTS = "6cb5d451ab5c4b33eb673adbe4fddc61d2389df1b89b7651a9fe2e557572b922"
VOCAB = "acca93d114ca62c3f0f50debbd23e8c87f0714f4737764454f6b2b13f2e8580f"
SEED, REPS, DIM = 20261231, 99, 512
MIX = (0., .01, .03, .1, .25, .5, .75, .9, 1.)
SOURCE = "https://github.com/bowang-lab/scGPT/blob/cebd6fae655b9c585a4807daa3ac31bb764f06b4/"
BENCH = "https://github.com/const-ae/linear_perturbation_prediction-Paper/blob/bfa6eeea2bd145a1af2ec0127a2e808cc38456a9/"
ORIGIN = dict(model="Cui et al., scGPT, whole-human (33M), Bo Wang Lab",
              paper="https://doi.org/10.1038/s41592-024-02201-0",
              official=SOURCE+"README.md#pretrained-scgpt-model-zoo",
              encoder=SOURCE+"scgpt/model/model.py#L717-L733",
              initialization=SOURCE+"scgpt/model/model.py#L155-L158",
              extraction_reference=BENCH+"benchmark/src/extract_gene_embedding_scgpt.py",
              folder="https://drive.google.com/drive/folders/1oWh_-ZRdhtoGQ2Fw24HP41FgLoomVo-y",
              best_model_id="14AebJfGOUF047Eg40hk57HCtrb0fyDTm",
              vocab_id="1H3E_MJ-Dl36AQV6jLbna2EdvgPaqvqcC",
              best_model_sha256=WEIGHTS, vocab_sha256=VOCAB,
              purpose="Test the static gene encoder used in the separate single-gene "
                      "extraction workflow on double perturbations. No contextual forward "
                      "pass, model fine-tuning or reproduction of the double runner.")


def extract(directory, genes):
    import torch

    model, vocab = directory/"best_model.pt", directory/"vocab.json"
    if sha256_file(model) != WEIGHTS or sha256_file(vocab) != VOCAB:
        raise ValueError("Expected official whole-human checkpoint and vocabulary")
    ids = read_json(vocab)
    state = torch.load(model, map_location="cpu", weights_only=True)
    table = state["encoder.embedding.weight"]
    if tuple(table.shape) != (len(ids), DIM):
        raise ValueError("Incompatible encoder dimensions")
    with torch.no_grad():
        z = torch.nn.functional.layer_norm(
            table[[ids[g] for g in genes]], (DIM,),
            state["encoder.enc_norm.weight"], state["encoder.enc_norm.bias"], eps=1e-5,
        ).double().numpy()
    np.savez_compressed(KERNEL, genes=genes, gram=z@z.T, weights_sha256=WEIGHTS, vocab_sha256=VOCAB)


def controls(gram):
    """Reuse each assignment across all folds to respect repeated conditions."""
    yield "scgpt", gram
    yield "identity", np.eye(len(gram))
    rng = np.random.default_rng(SEED)
    for _ in range(REPS):
        perm = rng.permutation(len(gram))
        yield "permuted", gram[np.ix_(perm, perm)]
        # Fresh scGPT-style initialization with default LayerNorm gain and bias.
        z = rng.uniform(-.1, .1, (len(gram), DIM))
        z = (z-z.mean(1, keepdims=True))/np.sqrt(z.var(1, keepdims=True)+1e-5)
        yield "random", z@z.T


def pair_gram(gram, pairs):
    """Symmetric tensor features. Nonzero only for double perturbations."""
    a, b = pairs.T
    return (gram[np.ix_(a,a)]*gram[np.ix_(b,b)] +
            gram[np.ix_(a,b)]*gram[np.ix_(b,a)])


def prepare(bundle, order, archive, genes):
    keys = bundle["conditions"][order]
    y = bundle["truth"][order, :1000].astype(float)
    ctrl, m, _, cal, doubles, _ = make_design(keys, y[:N])
    singles = [z for z in keys[:N] if z != "ctrl" and "+" not in z]
    m = m[:, [singles.index(z) for z in genes]]
    # Match the training trace and grid used by the earlier readout controls.
    trace = np.trace(np.linalg.solve(np.eye(N)-archive[:N], archive[:N]))
    if np.any(m[N:].sum(1) != 2):
        raise ValueError("All held-out rows must be doubles")
    rows = np.r_[doubles, N:len(y)]
    pairs = np.argwhere(m[rows])[:, 1].reshape(-1, 2)
    full, residual = y, y-cal
    single_effects = y[[list(keys[:N]).index(g) for g in genes]]-ctrl
    measured = single_effects@single_effects.T
    return (m, pairs, trace, rows, measured,
            {"sum_full": moments(full), "sum_calibrated": moments(residual),
             "tensor_calibrated": moments(residual[rows])})


def moments(y):
    train, val = y[:-2*V], y[-2*V:-V]
    return train@train.T, val@train.T, train, y[-V:]


def normalize(k, training_trace):
    """Center at the training mean and normalize by the training Gram trace."""
    n = len(k)-2*V
    k = k[:, :n]-k[:n, :n].mean(0)
    k -= k.mean(1, keepdims=True)
    return k*(training_trace/np.trace(k[:n]))


def choose(k, yy, vy):
    n = k.shape[1]
    w = kernel_path(k[:n], k[n:-V])
    losses = np.sum((w@yy)*w-2*w*vy, axis=(1, 2))
    idx = np.argmin(losses)
    return losses[idx], GRID[idx]


def predict_loss(k, lam, train, test):
    n = len(train)
    test_w = np.linalg.solve(k[:n]+lam*np.eye(n), k[-V:].T).T+1/n
    return sq(test_w@train-test)


def score(k, target):
    yy, vy, train, test = target
    _, lam = choose(k, yy, vy)
    return predict_loss(k, lam, train, test), lam, None


def mix_score(base, tensor, rows, target):
    """Joint validation tuning. Tensor is centered on training doubles, then
    zero-padded on singles and control, whose calibrated residuals are zero.
    The intercept on training doubles is also zero by the calibration fit.
    This makes both endpoints coincide with their standalone fits.
    """
    padded = np.zeros_like(base)
    padded[np.ix_(rows, rows[:-2*V])] = tensor
    yy, vy, train, test = target
    best = None
    for g in MIX:
        k = (1-g)*base+g*padded
        cost, lam = choose(k, yy, vy)
        if best is None or cost < best[0]:
            best = cost, lam, g, k
    _, lam, g, k = best
    return predict_loss(k, lam, train, test), lam, g


def evaluate(gram, fold):
    m, pairs, trace, rows, measured, targets = fold
    # The measured control is constructed independently in each training split.
    g = measured if gram is None else gram
    centered = g-g.mean(0)-g.mean(1, keepdims=True)+g.mean()
    summed = normalize(m@g@m.T, trace)
    tensor = normalize(pair_gram(g, pairs), trace)
    centered_tensor = normalize(pair_gram(centered, pairs), trace)
    base = normalize(m@measured@m.T, trace)
    return dict(sum_full=score(summed, targets["sum_full"]),
                sum_calibrated=score(summed, targets["sum_calibrated"]),
                tensor_calibrated=score(tensor, targets["tensor_calibrated"]),
                centered_tensor=score(centered_tensor, targets["tensor_calibrated"]),
                mixed=mix_score(base, tensor, rows, targets["sum_calibrated"]))


def summarize(trials, loc):
    result = {}
    for method, groups in trials.items():
        summary = {}
        learned = np.mean(groups["scgpt"][0][0])
        for kind, values in groups.items():
            arr = np.array([loss for loss, _, _ in values])
            pooled = arr.mean(axis=(1, 2))
            pairs = [np.mean(np.bincount(loc, weights=loss.ravel())/np.bincount(loc)) for loss in arr]
            row = dict(loss=pooled.mean(), by_seed=arr.mean(axis=(0, 2)),
                       equal_pair_loss=np.mean(pairs), mean_l2=np.sqrt(arr).mean(),
                       gain_from_correct_ids=pooled.mean()-learned)
            if len(values) > 1:
                row.update(replicate_loss=pooled, n_as_good_or_better=np.sum(pooled <= learned),
                           loss_quantiles_025_50_975=np.quantile(pooled, [.025,.5,.975]))
            else:
                row["penalties"] = values[0][1]
            summary[kind] = row
        result[method] = summary
    return result


def compare_mixtures(trials):
    baseline = np.array(trials["sum_calibrated"]["measured"][0][0]).mean(1)
    result = {}
    for kind, values in trials["mixed"].items():
        by_seed = np.array([s[0] for s in values]).mean(2)
        gains = baseline-by_seed
        row = dict(gain=gains.mean(), gain_by_seed=gains.mean(0),
                   tensor_weights=np.array([s[2] for s in values]),
                   penalties=np.array([s[1] for s in values]))
        if len(values) > 1:
            row.update(replicate_gain=gains.mean(1), replicate_gain_by_seed=gains,
                       n_improved_over_measured=np.sum(gains.mean(1) > 1e-9))
        result[kind] = row
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--extract", type=Path)
    args = parser.parse_args()
    digest = sha256_file(BUNDLE)
    if digest != read_json(MANIFEST)["sha256"]:
        raise ValueError("Readout input checksum mismatch")
    with np.load(BUNDLE, allow_pickle=False) as bundle:
        genes = np.array(sorted(z for z in bundle["conditions"] if "+" not in z and z != "ctrl"))
        if args.extract:
            extract(args.extract, genes)
        with np.load(KERNEL, allow_pickle=False) as data:
            gram = data["gram"]
            if (not np.array_equal(data["genes"], genes) or data["weights_sha256"] != WEIGHTS
                    or data["vocab_sha256"] != VOCAB or not np.isfinite(gram).all()
                    or not np.allclose(gram, gram.T) or np.linalg.eigvalsh(gram).min() < -1e-7):
                raise ValueError("Invalid static Gram or vocabulary")
        folds = [prepare(bundle, order, archive, genes)
                 for order, archive in zip(bundle["order"], bundle["operators"])]
        pairs, loc = np.unique(bundle["conditions"][bundle["order"][:, -V:]].ravel(), return_inverse=True)
    trials = {}
    for kind, k in [("measured", None), *controls(gram)]:
        scores = [evaluate(k, fold) for fold in folds]
        for method in scores[0]:
            item = ([s[method][0] for s in scores], [s[method][1] for s in scores], [s[method][2] for s in scores])
            trials.setdefault(method, {}).setdefault(kind, []).append(item)
    result = dict(source=ORIGIN, input_sha256=digest, kernel_sha256=sha256_file(KERNEL),
                  n_symbols=len(genes), dimension=DIM, n_genes=1000, n_pairs=len(pairs),
                  n_rows=len(loc), rng_seed=SEED, repeats_per_control=REPS, penalty_grid=GRID,
                  mix_grid=MIX, mixed_vs_measured=compare_mixtures(trials),
                  mixture_protocol="Jointly tune g and penalty on validation. K=(1-g) measured "
                                   "sum kernel + g symmetric pair tensor kernel for calibrated "
                                   "residuals. Both traces normalized. Center the tensor on "
                                   "training doubles and pad single and control features with "
                                   "zeros to reproduce both standalone endpoints. Positive gains "
                                   "indicate improvements over measured calibrated ridge alone. "
                                   "The separate centered_tensor sensitivity subtracts the mean "
                                   "gene embedding before forming tensor products.",
                  protocol="Use 5 official splits. Predictions sum static gene vectors (zero for "
                           "control), then ridge fits full outcomes or calibrated residuals on 163 "
                           "training rows. Separate symmetric tensor ridge fits calibrated residuals "
                           "on 62 training doubles. Match training traces to the archived readout. "
                           "Select ridge penalty separately per assignment and fold using 31 validation "
                           "pairs. Score mean squared L2 on 31 test pairs. Reuse each permuted ID "
                           "mapping and fresh uniform-plus-LayerNorm draw across folds. Positive "
                           "gain means correct assignment has lower loss. Null quantiles describe "
                           "control draws conditional on these splits, not population uncertainty.",
                  scores=summarize(trials, loc))
    write_json(RESULTS/"module10_static.json", result)
    for method, groups in result["scores"].items():
        print(method, {k: (v["loss"],v.get("n_as_good_or_better")) for k,v in groups.items()})


if __name__ == "__main__":
    main()
