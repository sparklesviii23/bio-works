"""Independent, no-tuning transfer of the four reduced Norman training arms.

Rebuild with python -m src.external_factorial. Public GEO files and temporary
cell panels live only under .cache/external_factorial.
"""
from collections import Counter, defaultdict
import csv
import gzip
import math
import subprocess

import numpy as np
from scipy import io

from src.common import ROOT, RESULTS, sha256_file, write_json
from src.fetch_and_audit_perturbseq import _canon_adamson_epi_guide
from src.module4_cross_lineage_and_timeseries_thm5 import _parse_dixit_gene_target
from src.neural_factorial import (ARMS, BATCH, EPOCHS, GROUPS, HIDDEN, KEEP, LR, SEEDS,
                                  UNIVERSE, average, scores, sq, train)
from src.objective_audit import fourth_shift

CACHE = ROOT / ".cache/external_factorial"
OUTPUT = RESULTS / "module11_external_factorial.json"
FOLD_SEED = 479
PREFIX = {"dixit_dc_0h": "GSM2396857_dc_0hr", "dixit_dc_3h": "GSM2396856_dc_3hr",
          "adamson_epistasis": "GSM2406677_10X005", "dixit_k562_7d": "GSM2396858_k562_tfs_7",
          "dixit_k562_13d": "GSM2396859_k562_tfs_13"}
HASHES = {
    "GSM2396856_dc_3hr.mtx.txt.gz": "2ecfce3f278760d68f628e389a9d4870a74a31b5c699c27e10588cd69c7b2ceb",
    "GSM2396856_dc_3hr_cbc_gbc_dict_strict.csv.gz": "f207b863fbdbdc494a75194d7dd5a989095550f9af9e588f388926e1aaa904c8",
    "GSM2396856_dc_3hr_cellnames.csv.gz": "e616d771023db66fc304fc96431050102216174b5a3c4e603c009b0783b75198",
    "GSM2396856_dc_3hr_genenames.csv.gz": "a8d0ebdf549b524ae890ac91ba86b24bb8af63d2ce6efd03cd002b4c25d14264",
    "GSM2396857_dc_0hr.mtx.txt.gz": "47f1d669401ce1d8bf8d29257a36c810074f1f6069fecde6df28606609faa8ab",
    "GSM2396857_dc_0hr_cbc_gbc_dict.csv.gz": "c52d5b1b44feb993ae8fef079a0c7be90cb9627736a6ce968b7eefd3074575ee",
    "GSM2396857_dc_0hr_cellnames.csv.gz": "d8f8733c397d032cb25749a0023ce48c0782a2be03befe2a96bbc266c4d0604a",
    "GSM2396857_dc_0hr_genenames.csv.gz": "c85a80f2883beaef4f04bd62d636c804cf828d453bc3cbb6b34eeca808dc7764",
    "GSM2396858_k562_tfs_7_cbc_gbc_dict.csv.gz": "fe15a07d7cca74e8bb5e494c228b0d9adea1da7fbb5add4c4b64a0196ce3e0ad",
    "GSM2396858_k562_tfs_7_cellnames.csv.gz": "9289236d490c782e451d1ea272cf62a4e287dc7cf0aeb3cdb6dc71015a558fd5",
    "GSM2396859_k562_tfs_13_cbc_gbc_dict.csv.gz": "9effa852a2af80dbbdbb13fc4c8e9ec8057bbb53016e57de903eca725dc09ee9",
    "GSM2396859_k562_tfs_13_cellnames.csv.gz": "38568c03ced5bc0233502b31071cb7d7e43324e158d99e371bcc50fb12840e6f",
    "GSM2406677_10X005_barcodes.tsv.gz": "0525bc03ebd7ba7c0b7a777ff9a739330fdaa092568363c9e0e7b85ebce15895",
    "GSM2406677_10X005_cell_identities.csv.gz": "fc9cb6314594345057c1b937fa0c7947399f073196a3104963da609be7b74d14",
    "GSM2406677_10X005_genes.tsv.gz": "a804084f5c41b55746aea5c932935937f0580aa375b205ecd75f445cb54fd5ad",
    "GSM2406677_10X005_matrix.mtx.txt.gz": "36392a38e727e5cf3c4c2eff4b0d19f4b16009926aabcc80d002256345c714b4",
}


def fetch(prefix):
    accession = prefix.split("_")[0]
    base = f"https://ftp.ncbi.nlm.nih.gov/geo/samples/{accession[:-3]}nnn/{accession}/suppl/"
    sources = {}
    CACHE.mkdir(parents=True, exist_ok=True)
    for fn, checksum in HASHES.items():
        if not fn.startswith(prefix):
            continue
        path = CACHE/fn
        if not path.exists():
            tmp = path.with_suffix(".part")
            subprocess.run(["curl", "-fsSL", "--retry", "4", "--max-time", "600",
                            "-o", str(tmp), base+fn], check=True)
            if sha256_file(tmp) != checksum:
                raise ValueError(f"GEO checksum mismatch for {fn}")
            tmp.rename(path)
        elif sha256_file(path) != checksum:
            raise ValueError(f"Unexpected checksum for {fn}")
        sources[fn] = dict(url=base+fn, sha256=checksum)
    return sources


def rows(name, sep=","):
    with gzip.open(CACHE/name, "rt") as f:
        yield from csv.reader(f, delimiter=sep)


def dixit(prefix):
    """Use only the identifiers supplied by the release. Never infer assignments from RNA."""
    guides = defaultdict(list)
    suffix = "_strict" if prefix.endswith("3hr") else ""
    for key, barcodes in rows(prefix+"_cbc_gbc_dict"+suffix+".csv.gz"):
        for bc in barcodes.split(","):
            guides[bc.strip()].append(_parse_dixit_gene_target(key))
    cells = [r[1] for r in rows(prefix+"_cellnames.csv.gz")][1:]
    if len(cells) != len(set(cells)):
        raise ValueError("Nonunique matrix barcodes")
    labels = []
    for cell in cells:
        hits = guides.get(cell, [])
        if len(hits) == 1:
            labels.append(hits[0])
        elif len(hits) == 2 and len(set(hits)) == 2 and "ctrl" not in hits:
            labels.append("+".join(sorted(hits)))
        else:
            labels.append("")
    counts = Counter(labels)
    audit = dict(matrix_barcodes=len(cells), assignment_barcodes=len(guides),
                 unmatched_assignment_barcodes=len(set(guides)-set(cells)),
                 assignment_multiplicity=dict(sorted(Counter(map(len, guides.values())).items())),
                 double_cells=sum(n for k, n in counts.items() if "+" in k),
                 candidate_pairs=sum("+" in k for k in counts))
    if "k562" in prefix:
        if audit["candidate_pairs"]:
            raise ValueError("Expected single-guide public K562 dictionaries")
        return audit, None
    genes = [r[1].split("_", 1)[-1].upper() for r in rows(prefix+"_genenames.csv.gz")][1:]
    return audit, (prefix+".mtx.txt.gz", genes, np.asarray(labels))


def adamson(prefix):
    ids = list(rows(prefix+"_cell_identities.csv.gz"))
    pos = {k: i for i, k in enumerate(ids[0])}
    calls = {}
    for r in ids[1:]:
        if r[pos["good coverage"]].lower() != "true" or r[pos["number of cells"]] != "1":
            continue
        key = r[pos["cell BC"]]
        if key in calls:
            raise ValueError("Duplicate QC cell barcode")
        calls[key] = _canon_adamson_epi_guide(r[pos["guide identity"]])
    cells = [r[0] for r in rows(prefix+"_barcodes.tsv.gz", "\t")]
    genes = [r[1].upper() for r in rows(prefix+"_genes.tsv.gz", "\t")]
    labels = np.asarray([calls.get(cell, "") for cell in cells])
    audit = dict(matrix_barcodes=len(cells), qc_barcodes=len(calls),
                 unmatched_assignment_barcodes=len(set(calls)-set(cells)),
                 excluded_triples=sum(k.count("+") == 2 for k in labels),
                 candidate_pairs=sum(k.count("+") == 1 for k in set(labels)))
    return audit, (prefix+"_matrix.mtx.txt.gz", genes, labels)


def prepare(name):
    """Select the top 1,000 output genes by control expression only."""
    from scipy.io import _fast_matrix_market
    prefix = PREFIX[name]
    sources = fetch(prefix)
    audit, raw = (adamson if name.startswith("adamson") else dixit)(prefix)
    audit.update(sources=sources, accession=prefix.split("_")[0])
    if raw is None:
        return audit, None
    fn, genes, labels = raw
    previous = _fast_matrix_market.PARALLELISM
    try:
        _fast_matrix_market.PARALLELISM = 1
        with gzip.open(CACHE/fn, "rb") as f:
            matrix = io.mmread(f).T.tocsr().astype("f")
    finally:
        _fast_matrix_market.PARALLELISM = previous
    if matrix.shape != (len(labels), len(genes)) or matrix.data.min() < 0:
        raise ValueError("Mismatched or negative expression matrix")
    total = np.asarray(matrix.sum(axis=1)).ravel()
    valid = np.array([bool(k) and k.count("+") <= 1 for k in labels]) & (total > 0)
    audit.update(zero_library_cells=int((total == 0).sum()))
    labels = labels[valid]
    matrix = matrix[valid]
    matrix.data *= np.repeat(1e4/total[valid], np.diff(matrix.indptr))
    np.log1p(matrix.data, out=matrix.data)
    means = np.asarray(matrix[labels == "ctrl"].mean(0, dtype=float)).ravel()
    panel = np.argsort(-means, kind="stable")[:1000]
    if means[panel[-1]] <= 0:
        raise ValueError("Fewer than 1,000 expressed control genes")
    data = dict(labels=labels, genes=np.asarray(genes)[panel], cells=matrix[:, panel].toarray())
    np.savez(CACHE/f"{name}_panel.npz", **data)
    return audit, data


def design(data, minimum):
    """Match both constituent singles to each candidate double within the same sample."""
    labels, genes, cells = data["labels"], data["genes"], data["cells"]
    counts = Counter(labels)
    singles = sorted(k for k, n in counts.items() if n >= 40 and "+" not in k and k != "ctrl")
    pairs = sorted(k for k, n in counts.items() if n >= minimum and "+" in k
                   and all(g in singles for g in k.split("+")))
    if counts["ctrl"] < 40 or len(pairs) < 3:
        raise ValueError("Too few matched conditions")
    names = ["ctrl", *singles, *pairs]
    lookup = {name: j for j, name in enumerate(names)}
    ids = np.array([lookup.get(k, -1) for k in labels])
    x = np.array([[g in k.split("+") for g in singles] for k in names], dtype="f")
    if not np.all(x[1:1+len(singles)] == np.eye(len(singles))):
        raise ValueError("Single perturbations are misaligned")
    # Match the Norman mask distribution exactly even though these GEO releases
    # differ in gene count. Shared genes occupy shared slots in the virtual draw.
    alias = {"IRE1": "ERN1", "PERK": "EIF2AK3"}
    slot = []
    for i, g in enumerate(singles):
        matches = np.flatnonzero(genes == alias.get(g, g))
        if len(matches) > 1:
            raise ValueError("An input matches multiple output genes")
        slot.append(matches[0] if len(matches) else len(genes)+i)
    inputs, outputs = np.asarray(slot), np.arange(len(genes))
    if len(set(slot)) != len(singles) or max(slot) >= UNIVERSE:
        raise ValueError("Invalid flag slots")
    def moments(i):
        z = cells[ids == i].astype(float)
        return np.stack([z.mean(0), (z*z).mean(0), (z*z*z).mean(0)])
    raw = np.stack([moments(i) for i in range(len(names))], axis=1)
    sizes = np.array([counts[k] for k in names])
    noise = (raw[1] - raw[0]**2).sum(1)/(sizes-1)
    return dict(cells=cells, ids=ids, flags=x, inputs=inputs, outputs=outputs, truth=raw[0],
                sizes=sizes, pairs=pairs, noise=noise, shift=fourth_shift(raw))


def fit(data, singles_only=False, match_updates=False):
    """Predict every held-out double exactly once per initialization."""
    x, y = data["flags"], data["truth"]
    ids, inputs, outputs = data["ids"], data["inputs"], data["outputs"]
    pairs = np.flatnonzero(x.sum(1) == 2)
    single = np.flatnonzero(x.sum(1) == 1)
    n = len(pairs)
    order = np.random.default_rng(FOLD_SEED).permutation(n)
    folds = np.array_split(order, 1 if singles_only else min(5, n))
    if not np.array_equal(np.sort(np.concatenate(folds)), np.arange(n)):
        raise ValueError("Test folds must partition all matched doubles")
    valid = ids >= 0
    seeds = SEEDS[:1] if match_updates else SEEDS
    predictions = np.full((len(seeds), len(ARMS), n, y.shape[1]), np.nan)
    shift = np.zeros_like(y[pairs])
    meta = []
    for fold in folds:
        holdout = pairs[fold]
        use = valid & ~np.isin(ids, holdout)
        tr = np.unique(ids[use])
        train_pairs = np.intersect1d(tr, pairs)
        if (len(train_pairs) != n-len(fold) or np.intersect1d(tr, holdout).size
                or not np.isin(single, tr).all() or 0 not in tr):
            raise ValueError("Mixed or incomplete train and test partitions")
        shift[fold] = data["shift"][train_pairs if len(train_pairs) else single].mean(0)
        runs = []
        # A separate sensitivity matches the approximate Norman number of updates
        # instead of epochs. Restore the shared trainer's setting even on failure.
        from src import neural_factorial
        original_epochs = neural_factorial.EPOCHS
        steps = math.ceil(use.sum()/(BATCH*GROUPS))
        epochs = round(2000/steps) if match_updates else EPOCHS
        try:
            neural_factorial.EPOCHS = epochs
            for j, seed in enumerate(seeds):
                pred, record = train(seed, ids[use], x, data["cells"][use], inputs, outputs,
                                     y[0].astype("f"), LR)
                predictions[j][:, fold] = pred[:, holdout]
                runs.append(record)
        finally:
            neural_factorial.EPOCHS = original_epochs
        meta.append(dict(test_indices=fold, train_pair_count=len(train_pairs),
                         train_cells=use.sum(), epochs=epochs, updates=runs[0]["steps"],
                         double_masks=sum(r["double_flag_counts"] for r in runs)))
    if not np.isfinite(predictions).all():
        raise ValueError("Missing or non-finite held-out prediction")
    return predictions, shift, meta


def assess(data, fitted):
    """Average tests by pair, then summarize across matched initializations."""
    pred, shift, meta = fitted
    x, y = data["flags"], data["truth"]
    pairs = np.flatnonzero(x.sum(1) == 2)
    singles = np.flatnonzero(x.sum(1) == 1)
    target = y[pairs]
    baseline = dict(control=np.broadcast_to(y[0], target.shape),
                    single_mean=np.broadcast_to(y[singles].mean(0), target.shape),
                    additive=y[0]+x[pairs] @ (y[singles]-y[0]))
    non_target = ~np.isin(data["outputs"], data["inputs"])
    def metric(p):
        return dict(**scores(p, target), non_target_loss=sq((p-target)[:, non_target]))
    arms = {arm: average([metric(p) for p in pred[:, j]]) for j, arm in enumerate(ARMS)}
    base = {name: metric(p) for name, p in baseline.items()}
    difference = pred-target
    loss = (difference**2).sum(-1)
    def contrast(d):
        pair = d.mean(0)
        return dict(mean=pair.mean(), median_pair=np.median(pair), positive_pairs=(pair > 0).sum(),
                    by_seed=d.mean(1))
    def comparisons(values):
        a, b, c, d = values.transpose(1, 0, 2)
        return dict(mask_l2=contrast(a-b), mask_l4=contrast(c-d),
                    quartic_masked=contrast(c-a), quartic_retained=contrast(d-b))
    def agreement(i):
        effect = (pred[:, i+2]-pred[:, i]).mean(1)
        direction = shift.mean(0)
        dot = effect @ direction
        cosine = dot/np.sqrt((effect*effect).sum(1)*sq(direction))
        return dict(cosine=cosine.mean(), slope=dot.mean()/sq(direction),
                    l4_subtract_train_shift=sq(pred[:, i+2]-shift-target))
    return dict(arms=arms, baselines=base, folds=meta, contrasts=comparisons(loss),
                non_target_contrasts=comparisons((difference[..., non_target]**2).sum(-1)),
                shift_agreement=dict(masked=agreement(0), retained=agreement(1)),
                pair_loss_by_arm=loss.mean(0), additive_pair_loss=((baseline["additive"]-target)**2).sum(1))


def experiment(data, minimum=40, include_flat=True):
    d = design(data, minimum)
    pair = d["flags"].sum(1) == 2
    sizes = d["sizes"]
    results = dict(matched_pairs=len(d["pairs"]), pair_labels=d["pairs"], pair_counts=sizes[pair],
                   matched_cells=sizes.sum(), pair_cells=sizes[pair].sum(),
                   control_cells=sizes[0], single_conditions=len(d["inputs"]),
                   min_single_cells=sizes[1:1+len(d["inputs"])].min(),
                   min_pair_cells=sizes[pair].min(), max_pair_cells=sizes[pair].max(),
                   noise_proxy=d["noise"][pair].mean(),
                   non_target_genes=(~np.isin(d["outputs"], d["inputs"])).sum(),
                   cross_fit=assess(d, fit(d)))
    if include_flat:
        results["singles_only"] = assess(d, fit(d, singles_only=True))
        results["matched_updates"] = assess(d, fit(d, match_updates=True))
    return results


def save(datasets):
    import torch

    panels = [entry["primary"] for entry in datasets.values() if "primary" in entry]
    counts = np.sum([row["double_masks"] for data in panels
                     for row in data["cross_fit"]["folds"]], axis=0)
    for data in panels:
        for mode in ("cross_fit", "singles_only", "matched_updates"):
            rec = data[mode]
            idx = np.concatenate([r["test_indices"] for r in rec["folds"]])
            if not np.array_equal(np.sort(idx), np.arange(data["matched_pairs"])):
                raise ArithmeticError("Repeated or incomplete test set")
            for key, values in zip(ARMS, rec["pair_loss_by_arm"]):
                metrics = rec["arms"][key]
                if (abs(metrics["loss"]-np.mean(values)) > 1e-8 or
                        abs(metrics["loss"]-metrics["bias_sq"]-metrics["centered_sq"]) > 1e-8):
                    raise ArithmeticError("Loss decomposition failed")
    out = dict(
        scope="External tests of a small network trained independently from scratch per cohort. "
              "The recipe and optimizer settings transfer from Norman. No pretrained encoders.",
        sources=dict(dixit="https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE90063",
                     adamson="https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM2406677"),
        software=dict(torch=str(torch.__version__), numpy=np.__version__, device="cpu", threads=1),
        assignment="Dixit requires one assigned guide for a single or control, exactly two different "
                   "noncontrol targets for a double, and an exact matrix barcode match. Duplicates, "
                   "larger sets and mixtures with controls excluded. Adamson requires good coverage, "
                   "one cell and a recognized assignment. Triples excluded. Labels do not confirm "
                   "functional perturbations.",
        eligibility="At least 40 cells for control, each single and each primary pair. Sensitivity "
                    "threshold_20 relaxes only the pair cutoff in the DC samples. Positive libraries.",
        readout="Log1p counts per 10,000, top 1,000 genes ranked by mean transformed control level. "
                "Case-insensitive flag matches with ERN1 and EIF2AK3 for IRE1 and PERK.",
        model=dict(train="src.neural_factorial.train", paired_arms=ARMS, seeds=SEEDS, lr=LR,
                   hidden=HIDDEN, batch=BATCH, groups_per_update=GROUPS, epochs=EPOCHS,
                   inputs="Condition flags predicting changes from the training control mean.",
                   training="Adam and cosine decay, same masks, output supervision, cell order, "
                            "initialization and update count within a paired fit. Full flags at test."),
        mask=dict(population=UNIVERSE, selected=KEEP, observed_double_counts=counts,
                  observed_double_proportions=counts/counts.sum(),
                  interpretation="Exactly the Norman hypergeometric law, using a virtual vocabulary. "
                                 "Flag and readout share a slot if names match. Unused slots model "
                                 "unsampled context. Counts give zero, one and two flags retained "
                                 "among primary training double rows across batches and epochs."),
        splits=dict(fold_seed=FOLD_SEED, train="Every control and eligible single plus non-held-out "
                    "eligible pairs. Disjoint five-fold tests or leave-one-pair-out for Adamson. "
                    "No tuning, no validation, and no use of triples.",
                    singles_only="One fit per seed withholding every double.",
                    matched_updates="Primary folds, first seed only, nearest whole epoch to 2,000 "
                                    "updates to check convergence under smaller sample sizes."),
        scoring="Equal weight per held-out pair within cohort. Loss is squared L2 on mean profiles, "
                "then averaged over initializations. Per-arm rows follow paired_arms. Positive contrasts "
                "mean masking or fourth power increased error. Mean and centered error components "
                "concatenate all out-of-fold predictions within each initialization.",
        noise="Average of the summed unbiased within-pair sample variances divided by pair cell count. "
              "Descriptive under independent sampling of cells. No noise subtraction or clipping.",
        shifts="Compare mean test L4 minus L2 prediction to the empirical fourth-power shift "
               "averaged over training doubles per fold, or singles when all pairs are held out. "
               "Shift correction uses the corresponding training-only vector.",
        limitations="Repeated pair labels across DC time points, shared constituents, cells from one "
                    "experiment and overlapping training sets preclude treating comparisons as independent. "
                    "The three Adamson pairs are descriptive. No raw loss pooling across screens.",
        pair_contexts=sum(s["matched_pairs"] for s in panels),
        distinct_pair_labels=len(set(k for s in panels for k in s["pair_labels"])),
        datasets=datasets)
    write_json(OUTPUT, out)
    return out


def main():
    import torch
    torch.set_num_threads(1)
    datasets = {}
    for name in PREFIX:
        print("External factorial", name, flush=True)
        audit, data = prepare(name)
        entry = dict(audit=audit)
        if data is None:
            entry["exclusion"] = "No double assignments in the published cell-to-guide dictionary"
        else:
            entry["primary"] = experiment(data)
            if name.startswith("dixit"):
                entry["threshold_20"] = experiment(data, 20, False)
        datasets[name] = entry
    return save(datasets)


if __name__ == "__main__":
    main()

