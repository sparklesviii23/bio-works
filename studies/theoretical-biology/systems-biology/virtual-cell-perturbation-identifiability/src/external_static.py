"""Out-of-study evaluation of fixed scGPT gene representations.

Run python -m src.external_static --fetch to obtain pinned public inputs.
All large inputs and intermediate data stay in .cache. No model is fine-tuned.
"""

from __future__ import annotations

import argparse
from collections import Counter
import gzip
import hashlib
from pathlib import Path
import shutil
import tarfile
import urllib.request

import numpy as np
import pandas as pd

from src.common import ROOT, RESULTS, read_json, sha256_file, write_json
from src.module9_readout_interventions import kernel_path, make_design, sq
from src.static_gene_trial import (DIM, GRID, MIX, ORIGIN, REPS, SEED, VOCAB,
                                   WEIGHTS, controls, pair_gram)

CACHE = ROOT/".cache"/"external_static"
OUTPUT = RESULTS/"module11_external_static.json"
THP = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE213nnn/GSE213957/suppl/"
REP = "https://ftp.ncbi.nlm.nih.gov/geo/samples/GSM4367nnn/GSM4367984/suppl/"
URLS = {
    "thp.tsv.gz": THP+"GSE213957_THP1-CaRPool-seq.metadata.tsv.gz",
    "thp.tar.gz": THP+"GSE213957_THP1-CaRPool-seq_and_GSE213957_HEX293FTstabRNA.tar.gz",
    **{f"rep.{s}.gz": REP+f"GSM4367984_exp6.{s}.gz" for s in
       ("barcodes.tsv", "features.tsv", "matrix.mtx")},
    "rep.cell_identities.csv.gz": REP+"GSM4367984_exp6.cell_identities.csv.gz",
}
HASHES = {
    "rep.barcodes.tsv.gz": "ceb956ed0ed9c8b17e67f5fea12f8971e7280c4aa1719edd1cd321a2ea0d363a",
    "rep.cell_identities.csv.gz": "368ba30f51975f506d8aa4671f19d836ace019620792b75d680434cf68f6732c",
    "rep.features.tsv.gz": "99a442b7c9270d4b52ee14f331c3fac3bc9f146b6c01f9fc82a015d426004bbe",
    "rep.matrix.mtx.gz": "46d16ff1158f24bfebd44ee384353fdb1275ec6c7811d39fb0fe26877c497abb",
    "thp.tar.gz": "0e13c092c8128cd71406ce24c6d92a662651125cbbd886fd5af038eec86c199f",
    "thp.tsv.gz": "878b3ad4a86f65e20494baf1761753ce72f28f708186c7ea96b710952e1f0c79",
}
MIN_CELLS = 20
FOLDS = 5


def labels(dataset):
    """Use only the original authors' labeled cells and canonical unordered pairs."""
    if dataset == "wessels23":
        m = pd.read_csv(CACHE/"thp.tsv.gz", sep="\t", index_col=0)
        # NCBI Gene 9730 lists both names for the same human gene.
        keys = [tuple(sorted("DCAF1" if g == "VPRBP" else g for g in x.split("_") if g != "NT"))
                for x in m.GenePair]
        sizes = m["Guide.Class"].map({"NT": 0, "Single": 1, "Dual": 2})
        check_totals = m.nCount_RNA
    else:
        cols = ["cell_barcode", "gene_A", "gene_B", "target_A", "target_B",
                "single", "double", "control", "good_coverage"]
        m = pd.read_csv(CACHE/"rep.cell_identities.csv.gz", usecols=cols, index_col="cell_barcode")
        if not m.good_coverage.all() or not (m.single+m.double+m.control == 1).all():
            raise ValueError("Unexpected cell assignments")
        # Alternate labels with the same Ensembl ID must be in the same fold.
        symbols = {}
        for side in "AB":
            for g, ident in zip(m["gene_"+side], m["target_"+side]):
                if ident != "Non-Targeting":
                    symbols.setdefault(ident, set()).add(g)
        lookup = {i: min(v, key=lambda x: (len(x), x)) for i, v in symbols.items()}
        if len(set(lookup.values())) != len(lookup):
            raise ValueError("Ambiguous Ensembl mapping")
        keys = [tuple(sorted(lookup[i] for i in ids if i != "Non-Targeting"))
                for ids in zip(m.target_A, m.target_B)]
        sizes = m.single+2*m.double
        check_totals = None
    if not m.index.is_unique or not np.array_equal(sizes, [len(k) for k in keys]):
        raise ValueError("Inconsistent metadata")
    counts = Counter(keys)
    pairs = sorted(p for p, n in counts.items() if len(p) == 2 and len(set(p)) == 2
                   and n >= MIN_CELLS and all(counts[(g,)] >= MIN_CELLS for g in p))
    singles = sorted(set(g for p in pairs for g in p))
    eligible = [()]+[(g,) for g in singles]+pairs
    ids = {k: i for i, k in enumerate(eligible)}
    groups = {bar: ids[k] for bar,k in zip(m.index, keys) if k in ids}
    if counts[()] < MIN_CELLS or len(pairs) < 20:
        raise ValueError("Insufficient supported pairs")
    return (groups, np.array(["+".join(k) or "ctrl" for k in eligible]),
            np.array([counts[k] for k in eligible]), check_totals,
            dict(n_labeled_cells=len(m), n_candidate_pairs=sum(len(k) == 2 for k in counts)))


def parts(dataset):
    """Read three RNA-count inputs per lane, without unpacking arbitrary paths."""
    extensions = ("barcodes.tsv", "features.tsv", "matrix.mtx")
    if dataset == "replogle20":
        yield "", [CACHE/("rep."+s+".gz") for s in extensions]
    else:
        lanes = {f"THP1-CaRPool-seq_and_HEK293FTstabRNA.GEXGDO{i}.{s}.gz": CACHE/f"lane{i}.{s}.gz"
                 for i in range(1,5) for s in extensions}
        with tarfile.open(CACHE/"thp.tar.gz", "r|gz") as archive:
            for entry in archive:
                if entry.isfile() and entry.name in lanes:
                    dest = lanes.pop(entry.name)
                    tmp = dest.with_suffix(".tmp")
                    with archive.extractfile(entry) as src, tmp.open("wb") as out:
                        shutil.copyfileobj(src, out)
                    tmp.replace(dest)
        if lanes:
            raise ValueError("Missing RNA-count files")
        for i in range(1, 5):
            yield f"L{i}_", [CACHE/f"lane{i}.{s}.gz" for s in extensions]


def read_matrix(path, group_id, features, check, out):
    """Stream column-sorted 10x count triples. Retain complete cells in each batch."""
    with gzip.open(path, "rb") as f:
        if not f.readline().startswith(b"%%MatrixMarket matrix coordinate integer general"):
            raise ValueError("Unexpected matrix type")
        dims = f.readline()
        while dims.startswith(b"%"):
            dims = f.readline()
        ng, nc, nnz = map(int, dims.split())
        if (ng, nc) != (len(features), len(group_id)):
            raise ValueError("Wrong 10x matrix dimensions")
        counts = np.zeros(nc, dtype=float)
        triples = pd.read_csv(f, sep=" ", header=None, dtype=np.int32, chunksize=2_000_000)
        n_read, last = 0, -1
        tail = np.empty((0, 3), dtype=np.int32)
        for block in triples:
            n_read += len(block)
            z = np.vstack([tail, block.to_numpy()])
            cut = len(z) if n_read == nnz else np.searchsorted(z[:, 1], z[-1, 1])
            tail = z[cut:].copy()
            g, b, x = z[:cut].T
            g, b = g-1, b-1
            if len(b) == 0 or b[0] <= last or (np.diff(b)<0).any() or x.min() <= 0:
                raise ValueError("Expected complete cell blocks and positive counts")
            last = b[-1]
            keep = (group_id[b] >= 0) & (features[g] >= 0)
            b, g, x = b[keep], features[g[keep]], x[keep]
            counts += np.bincount(b, weights=x, minlength=nc)
            np.add.at(out, (group_id[b], g), np.log1p(10000.*x/counts[b]))
    use = group_id >= 0
    if n_read != nnz or len(tail) or not np.all(counts[use] > 0):
        raise ValueError("Incomplete expression counts")
    if check is not None:
        delta = counts[use]-check[use]
        if not np.all((delta >= 0) & (delta < .01*counts[use])):
            raise ValueError("RNA totals inconsistent with published metadata")
        print("Raw minus metadata RNA totals", delta.min(), delta.mean(), delta.max(), flush=True)
        return delta
    return np.array([])


def aggregate(dataset):
    groups, keys, sizes, check, stats = labels(dataset)
    out, symbols = None, None
    seen, audit = set(), []
    for prefix, (b_file, f_file, matrix) in parts(dataset):
        bars = [prefix+b for b in pd.read_csv(b_file, header=None)[0]]
        feats = pd.read_csv(f_file, sep="\t", header=None, dtype=str, keep_default_na=False)
        use = feats[2].eq("Gene Expression").to_numpy()
        if symbols is None:
            symbols = feats[1].to_numpy(dtype=str)[use]
            out = np.zeros((len(keys), len(symbols)))
        if not np.array_equal(symbols, feats[1].to_numpy(dtype=str)[use]) or seen.intersection(bars):
            raise ValueError("Inconsistent genes or duplicated barcodes")
        seen.update(bars)
        selected = np.array([groups.get(b, -1) for b in bars])
        print(dataset, prefix, "matched cells", (selected >= 0).sum(), flush=True)
        rna_features = np.where(use, np.cumsum(use)-1, -1)
        expected = check.reindex(bars).to_numpy() if check is not None else None
        audit.append(read_matrix(matrix, selected, rna_features, expected, out))
    if not seen.issuperset(groups):
        raise ValueError("Missing selected barcodes")
    out /= sizes[:, None]
    np.savez_compressed(CACHE/(dataset+".npz"), keys=keys, y=out, sizes=sizes, symbols=symbols, raw_extra=np.concatenate(audit))
    print(dataset, out.shape, sizes.sum(), stats, flush=True)


def splits(keys, seed=SEED):
    """Yield disjoint indices for train, validation and test conditions in order."""
    singles = np.array([i for i,k in enumerate(keys) if "+" not in k])
    pairs = np.array([i for i,k in enumerate(keys) if "+" in k])
    chunks = np.array_split(np.random.default_rng(seed).permutation(pairs), FOLDS)
    for i, test in enumerate(chunks):
        val = chunks[(i+1) % FOLDS]
        train = np.r_[singles, np.setdiff1d(pairs, np.r_[val, test])]
        if len(np.unique(np.r_[train, val, test])) != len(keys):
            raise ValueError("Overlapping folds")
        yield train, val, test


def panel(keys, y, n=1000):
    """Top mean RNA levels, using only the control and measured singles."""
    refs = [k for k,z in enumerate(keys) if "+" not in z]
    return np.argsort(-y[refs].mean(0), kind="stable")[:n]


def embeddings(genes, directory):
    """Use only the static lookup and learned LayerNorm, exactly as in module 10."""
    import torch

    model, vocab = directory/"best_model.pt", directory/"vocab.json"
    if sha256_file(model) != WEIGHTS or sha256_file(vocab) != VOCAB:
        raise ValueError("Expected official whole-human scGPT files")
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
    return z@z.T


def centered(k, n, trace):
    """Center features on the training rows and set the training Gram trace."""
    a = k[:, :n]-k[:n, :n].mean(0)
    a -= a.mean(1, keepdims=True)
    return a*(trace/np.trace(a[:n]))


def moments(y, n, v):
    train = y[:n]
    return (train@train.T, y[n:n+v]@train.T, y[n+v:]@train.T, sq(y[n+v:]))


def choose(k, yy, vy):
    n = len(yy)
    w = kernel_path(k[:n], k[n:n+len(vy)])
    costs = np.sum((w@yy)*w-2*w*vy, axis=(1, 2))
    idx = np.argmin(costs)
    return costs[idx], GRID[idx]


def losses(k, lam, yy, vy, ty, tt):
    n = len(yy)
    w = np.linalg.solve(k[:n]+lam*np.eye(n), k[n+len(vy):].T).T+1/n
    return tt+np.sum((w@yy)*w-2*w*ty, axis=1)


def fit(k, target):
    _, lam = choose(k, *target[:2])
    return losses(k, lam, *target), lam, None


def mix(base, tensor, rows, target):
    """The zero-padded tensor and measured-effect sum have matching traces."""
    padded = np.zeros_like(base)
    padded[np.ix_(rows, rows[:tensor.shape[1]])] = tensor
    best = None
    for g in MIX:
        k = (1-g)*base+g*padded
        cost, lam = choose(k, *target[:2])
        if best is None or cost < best[0]:
            best = cost, lam, g, k
    _, lam, g, k = best
    return losses(k, lam, *target), lam, g


def prepare(keys, expr, train, val, test):
    order = np.r_[train, val, test]
    n, v = len(train), len(val)
    y = expr[order]
    ctrl, m, additive, cal, doubles, _ = make_design(keys[order], y[:n])
    row = np.r_[doubles, n:len(order)]
    if not np.all(m[row].sum(1) == 2):
        raise ValueError("Expected pair-only tensor conditions")
    pairs = np.argwhere(m[row])[:, 1].reshape(-1, 2)
    # Singles follow control and are in the same order used to build the Gram.
    if not np.array_equal(m[1:1+m.shape[1]], np.eye(m.shape[1])):
        raise ValueError("Mismatched gene ordering")
    delta = y[1:1+m.shape[1]]-ctrl
    measured = delta@delta.T
    residual = y-cal
    if np.max(abs(residual[doubles].mean(0))) > 1e-10:
        raise ArithmeticError("Calibration did not center training residuals")
    base = centered(m@measured@m.T, n, n)
    return dict(n=n, m=m, pairs=pairs, rows=row, d=len(doubles), measured=measured, base=base,
                full=moments(y,n,v), cal=moments(residual,n,v),
                pair=moments(residual[row],len(doubles),v),
                simple=dict(additive=sq((y-additive)[n+v:]), calibrated=sq(residual[n+v:]),
                            training_mean=sq(y[n+v:]-y[:n].mean(0))))


def evaluate(gram, f):
    m, n = f["m"], f["n"]
    g = f["measured"] if gram is None else gram
    raw = centered(m@g@m.T, n, n)
    tensor = centered(pair_gram(g, f["pairs"]), f["d"], n)
    gc = g-g.mean(0)-g.mean(1, keepdims=True)+g.mean()
    no_mean = centered(pair_gram(gc, f["pairs"]), f["d"], n)
    return dict(sum_full=fit(raw, f["full"]), sum_calibrated=fit(raw, f["cal"]),
                tensor_calibrated=fit(tensor, f["pair"]), centered_tensor=fit(no_mean, f["pair"]),
                mixed=mix(f["base"], tensor, f["rows"], f["cal"]))


def summarize(samples):
    """Pool pairwise losses, rather than equally weighting unequal test folds."""
    arr = np.array([np.concatenate([x[0] for x in item]) for item in samples])
    by_fold = np.array([[x[0].mean() for x in item] for item in samples])
    stats = dict(loss=arr.mean(), mean_l2=np.sqrt(arr).mean(), by_fold=by_fold.mean(0))
    if len(samples) == 1:
        if samples[0][0][1] is not None:
            stats["penalties"] = [s[1] for s in samples[0]]
        if samples[0][0][2] is not None:
            stats["tensor_weights"] = [s[2] for s in samples[0]]
    return stats, arr


def analyze(keys, expr, gram):
    folds = [prepare(keys, expr, *idx) for idx in splits(keys)]
    simple = {name: summarize([[(f["simple"][name],None,None) for f in folds]])[0]
              for name in folds[0]["simple"]}
    trials = {}
    for kind, k in [("measured", None), *controls(gram)]:
        scores = [evaluate(k, fold) for fold in folds]
        for method in scores[0]:
            trials.setdefault(method, {}).setdefault(kind, []).append([s[method] for s in scores])
    stats = {}
    base, ref = summarize(trials["sum_calibrated"]["measured"])
    for method, groups in trials.items():
        stats[method] = {}
        learned, _ = summarize(groups["scgpt"])
        for kind, samples in groups.items():
            row, arr = summarize(samples)
            row["gain_vs_measured_calibrated"] = base["loss"]-row["loss"]
            if len(samples) > 1:
                losses_by_draw = arr.mean(1)
                row["n_as_good_or_better"] = np.sum(losses_by_draw <= learned["loss"]+1e-9)
                row["n_improved_over_measured"] = np.sum(losses_by_draw < base["loss"]-1e-9)
                row["loss_quantiles_025_50_975"] = np.quantile(losses_by_draw, [.025,.5,.975])
                if method == "mixed":
                    row["gain_by_draw"] = base["loss"]-losses_by_draw
            else:
                gain = ref-arr
                row["pairs_improved_over_measured"] = np.sum(gain > 1e-9)
                row["pairs_tied_with_measured"] = np.sum(abs(gain) <= 1e-9)
                row["gain_by_fold"] = base["by_fold"]-row["by_fold"]
            stats[method][kind] = row
    if not np.isclose(stats["tensor_calibrated"]["identity"]["loss"],
                      simple["calibrated"]["loss"], atol=1e-8, rtol=0):
        raise ArithmeticError("Identity tensor should predict zero residual on unseen pairs")
    return dict(n_genes=expr.shape[1], baselines=simple, scores=stats)


def experiment(dataset, directory):
    with np.load(CACHE/(dataset+".npz"), allow_pickle=False) as b:
        keys, y, symbols, sizes = (b[k] for k in ("keys", "y", "symbols", "sizes"))
        groups, order, counts, _, stats = labels(dataset)
        if not np.array_equal(keys, order) or not np.array_equal(counts, sizes) or not np.isfinite(y).all():
            raise ValueError("Invalid cached condition means")
        if "raw_extra" in b and len(b["raw_extra"]):
            extra = b["raw_extra"]
            stats["raw_minus_metadata_rna"] = dict(mean=extra.mean(), max=extra.max(),
                                                   n_different=np.count_nonzero(extra))
    genes = np.array([k for k in keys if k != "ctrl" and "+" not in k])
    gram = embeddings(genes, directory)
    n = len(genes)+1
    stats.update(n_cells=sizes.sum(), n_controls=sizes[0], n_singles=len(genes),
                 n_pairs=len(keys)-n, pair_cells_quantiles=np.quantile(sizes[n:], [0,.5,1]),
                 split_sizes=[[len(a)-n, len(b), len(c)] for a,b,c in splits(keys)],
                 test_folds_sha256=hashlib.sha256(
                     str([keys[test].tolist() for _,_,test in splits(keys)]).encode()).hexdigest())
    selected = panel(keys, y)
    for name, idx in [("primary", selected),
                      ("exclude_targets", selected[~np.isin(symbols[selected],genes)]),
                      ("all_rna", slice(None))]:
        stats[name] = analyze(keys, y[:,idx], gram)
        method = stats[name]["scores"]
        print(dataset, name, "additive/calibrated", stats[name]["baselines"]["additive"]["loss"],
              stats[name]["baselines"]["calibrated"]["loss"], flush=True)
        for tag in method:
            print(tag, {kind: (round(float(x["loss"]),6),int(x.get("n_as_good_or_better",-1)))
                        for kind,x in method[tag].items()}, flush=True)
    stability = partition_sensitivity(keys, y[:,selected], gram)
    stability["permuted"] = stability_shuffles(keys, y[:,selected], gram, stability)
    stats["split_stability"] = stability
    stats["mixed_full"] = full_sensitivity(keys, y[:,selected], gram)
    stats["mixed_full_stability"] = full_stability(keys, y[:,selected], gram)
    return stats


def partition_sensitivity(keys, y, gram):
    """Repeat the measured and scGPT mixture comparison on the primary panel."""
    seeds = np.arange(20)
    gains, refs, mixed_loss = [], [], []
    for seed in seeds:
        ref, mixed = [], []
        for idx in splits(keys, seed=seed):
            f = prepare(keys, y, *idx)
            tensor = centered(pair_gram(gram, f["pairs"]), f["d"], f["n"])
            ref.extend(fit(f["base"], f["cal"])[0])
            mixed.extend(mix(f["base"], tensor, f["rows"], f["cal"])[0])
        refs.append(np.mean(ref))
        mixed_loss.append(np.mean(mixed))
        gains.append(refs[-1]-mixed_loss[-1])
    gains = np.array(gains)
    return dict(seeds=seeds, measured=np.mean(refs), mixed=np.mean(mixed_loss),
                mean_gain=gains.mean(), gain_by_partition=gains, n_improved=np.sum(gains > 1e-9),
                n_tied=np.sum(abs(gains) <= 1e-9))


def stability_shuffles(keys, y, gram, observed):
    """Reuse each ID permutation over every fold and partition, retuning both knobs."""
    null = [k for label, k in controls(gram) if label == "permuted"]
    scores = np.zeros((len(observed["seeds"]), len(null)))
    n_pairs = sum("+" in z for z in keys)
    for i, seed in enumerate(observed["seeds"]):
        for idx in splits(keys, seed=seed):
            f = prepare(keys, y, *idx)
            for j,k in enumerate(null):
                tensor = centered(pair_gram(k, f["pairs"]), f["d"], f["n"])
                loss, _, _ = mix(f["base"], tensor, f["rows"], f["cal"])
                scores[i,j] += loss.sum()/n_pairs
    gains = observed["measured"]-scores.mean(0)
    return dict(loss=scores.mean(), mean_gain=gains.mean(), gains_by_draw=gains,
                n_improved_over_measured=np.sum(gains > 1e-9),
                n_as_good_or_better=np.sum(gains >= observed["mean_gain"]-1e-9))


def full_sensitivity(keys, y, gram):
    """Does the zero-padded tensor help a direct measured-effects readout?"""
    folds = [prepare(keys, y, *idx) for idx in splits(keys)]
    samples = {}
    base, _ = summarize([[fit(f["base"], f["full"]) for f in folds]])
    for label, k in [("measured", None), *controls(gram)]:
        row = []
        for f in folds:
            g = f["measured"] if k is None else k
            tensor = centered(pair_gram(g, f["pairs"]), f["d"], f["n"])
            row.append(mix(f["base"], tensor, f["rows"], f["full"]))
        samples.setdefault(label, []).append(row)
    result = {"baseline": base}
    learned, _ = summarize(samples["scgpt"])
    for kind, entries in samples.items():
        stats, arr = summarize(entries)
        stats["gain_vs_measured_full"] = base["loss"]-stats["loss"]
        if len(entries) > 1:
            stats["n_as_good_or_better"] = np.sum(arr.mean(1) <= learned["loss"]+1e-9)
            stats["n_improved_over_measured"] = np.sum(arr.mean(1) < base["loss"]-1e-9)
        result[kind] = stats
    return result


def full_stability(keys, y, gram):
    """Check both measured and static tensor additions across the same partitions."""
    seeds = np.arange(20)
    gains = {"measured": [], "scgpt": []}
    baseline = []
    for seed in seeds:
        ref, scores = [], {k: [] for k in gains}
        for idx in splits(keys, seed=seed):
            f = prepare(keys, y, *idx)
            ref.extend(fit(f["base"], f["full"])[0])
            for tag, k in [("measured", f["measured"]), ("scgpt", gram)]:
                tensor = centered(pair_gram(k, f["pairs"]), f["d"], f["n"])
                loss, _, _ = mix(f["base"], tensor, f["rows"], f["full"])
                scores[tag].extend(loss)
        baseline.append(np.mean(ref))
        for tag in gains:
            gains[tag].append(baseline[-1]-np.mean(scores[tag]))
    result = dict(seeds=seeds, baseline=np.mean(baseline))
    for tag,a in gains.items():
        g = np.array(a)
        result[tag] = dict(loss=result["baseline"]-g.mean(), mean_gain=g.mean(),
                           gain_by_partition=g, n_improved=np.sum(g>1e-9), n_tied=np.sum(abs(g)<1e-9))
    return result


def pinned(path, url, expected, fetch):
    if not path.exists() and fetch:
        path.parent.mkdir(parents=True, exist_ok=True)
        tmp = path.with_suffix(".part")
        with urllib.request.urlopen(url, timeout=180) as src, tmp.open("wb") as target:
            shutil.copyfileobj(src, target)
        if sha256_file(tmp) != expected:
            raise ValueError(f"Unexpected download for {path.name}")
        tmp.replace(path)
    if not path.exists() or sha256_file(path) != expected:
        raise ValueError(f"Check {path.name} or use --fetch")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fetch", action="store_true", help="Download missing public inputs.")
    parser.add_argument("--reuse-means", action="store_true",
                        help="Use locally aggregated means rather than rereading the raw GEO matrices.")
    parser.add_argument("--model-dir", type=Path, help="Local scGPT whole-human checkpoint directory.")
    args = parser.parse_args()
    CACHE.mkdir(parents=True, exist_ok=True)
    directory = args.model_dir or ROOT/".cache"/"static"
    if args.model_dir is None and not (directory/"best_model.pt").exists():
        directory = CACHE/"model"
    for filename, key, digest in [("best_model.pt", "best_model_id", WEIGHTS),
                                  ("vocab.json", "vocab_id", VOCAB)]:
        url = "https://drive.usercontent.google.com/download?id="+ORIGIN[key]+"&export=download&confirm=t"
        pinned(directory/filename, url, digest, args.fetch and directory == CACHE/"model")
    for name,url in URLS.items():
        pinned(CACHE/name, url, HASHES[name], args.fetch)
    result = dict(
        source=ORIGIN, files={k:dict(url=v, sha256=HASHES[k]) for k,v in URLS.items()},
        studies=dict(
            wessels23=dict(cell_line="THP-1", assay="CaRPool-seq", author="Wessels et al.",
                           geo="https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE213957",
                           paper="https://doi.org/10.1038/s41592-022-01705-x",
                           alias="https://www.ncbi.nlm.nih.gov/gene/9730"),
            replogle20=dict(cell_line="K562", assay="direct-capture Perturb-seq", author="Replogle et al.",
                            geo="https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM4367984",
                            paper="https://doi.org/10.1038/s41587-020-0470-y")),
        split_seed=SEED, n_folds=FOLDS, minimum_cells=MIN_CELLS, penalty_grid=GRID,
        mix_grid=MIX, control_seed=SEED, control_draws=REPS,
        preprocessing="Use original labeled cells only. Canonicalize unordered pairs and pool "
                      "alternate labels sharing Ensembl IDs before splitting. Match the legacy "
                      "VPRBP symbol to DCAF1. Retain pairs and both constituent singles with "
                      "at least 20 cells each. Exclude all other single conditions. Take the mean "
                      "of per-cell log1p(10000 RNA counts / raw total RNA counts). Gene Expression "
                      "features only. Rank by mean across single conditions and control. Report the "
                      "first 1000, those 1000 excluding assayed targets, and all RNA features.",
        protocol="Independent screens. Refit readouts within each screen. Each pair tested once. "
                 "The next fold supplies validation pairs. All singles and control join training. "
                 "Split sizes count training, validation and test doubles. Select penalties by "
                 "validation squared L2. Each kernel has trace equal to the full training row count. "
                 "Scores are mean squared L2 across unique held-out pairs. Mean L2 also reported. "
                 "Numerical loss scales differ across datasets and gene panels.",
        methods="sum_full fits full responses from summed gene features. sum_calibrated fits "
                "residuals about additive with a scalar slope and per-output offset fit on training "
                "pairs. tensor_calibrated uses symmetric tensor products on pairs only. "
                "centered_tensor subtracts the mean gene feature first. mixed adds a pair tensor "
                "to the measured-effect sum kernel on calibrated residuals. Jointly select tensor "
                "weight and penalty, including weight zero. Pair features are centered on training "
                "pairs, then zero-padded on singles and control to preserve both endpoints. "
                "The additional primary-panel mixed_full analysis adds that same padded tensor "
                "to the measured-effect kernel for full outcomes, retaining all training rows.",
        controls="Each fixed gene-ID permutation and independent fresh uniform-plus-LayerNorm "
                 "draw is reused across folds. n_as_good_or_better counts draws at least as good "
                 "as scGPT in the same model family. Positive mixed gains denote improvement on "
                 "measured calibrated ridge. Partition stability reuses the same pairs with 20 "
                 "additional fold assignments. The stability null averages the same assignments "
                 "for each fixed permutation with independent validation tuning in every split. "
                 "Neither control draws nor re-partitions are "
                 "independent experimental replications.",
        scope="Static encoder substitution. No contextual model retraining, no inference about the "
              "cause of pretraining effects and no assertion that pretraining excluded these studies.")
    for dataset in ("wessels23", "replogle20"):
        if not args.reuse_means:
            aggregate(dataset)
        result[dataset] = experiment(dataset, directory)
    write_json(OUTPUT, result)


if __name__ == "__main__":
    main()
