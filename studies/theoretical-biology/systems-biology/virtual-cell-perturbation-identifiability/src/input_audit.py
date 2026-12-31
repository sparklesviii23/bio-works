"""Audit the inputs of two published Norman adapters without running an encoder.

The UCE counts are a census of available target replacements. The scBERT
check is a fresh sampling experiment using a public reference gene list.
Neither requires the benchmark's unarchived random draws or checkpoints.
"""
from __future__ import annotations

import json
from pathlib import Path
import shutil
from zipfile import ZipFile

import h5py
import numpy as np
from scipy import sparse

from src.common import DATA, ROOT, sha256_file, write_json
from src.prepare_prediction_moments import read_vectors, verified_download


CACHE = ROOT / ".cache" / "causal"
OUTPUT = DATA / "norman_input_checks.json"
SOURCE = "https://ndownloader.figshare.com/files/44477939"
ZIP_SHA256 = "11c65bdd626129185b6e940aca83c26af584c709d5089bbbb6faa92cc7d6ae9b"
MEMBER = "scFoundation/GEARS/data/gse133344_k562gi_oe_pert227_84986_19264_withtotalcount.h5ad"
H5_SHA256 = "20a67e0e9e1059b631f3d3fe56a78b5856c1609339ded37cf20f2d49af1b87d7"
PANEL = ("https://raw.githubusercontent.com/jz890/sc-imbalance/"
         "6e5e07ee0df4576c002ca01dd0994506191744ef/resources/panglao_var_names.json")
PANEL_SHA256 = "a3416af4547a2c2d5aabd59a9025b4f907d026cac078400683c677e0e9242416"


def source_data():
    CACHE.mkdir(parents=True, exist_ok=True)
    archive, h5 = CACHE / "norman.zip", CACHE / Path(MEMBER).name
    verified_download(SOURCE, archive, "sha256", ZIP_SHA256)
    if not h5.exists() or sha256_file(h5) != H5_SHA256:
        part = h5.with_suffix(".partial")
        with ZipFile(archive) as z, z.open(MEMBER) as src, part.open("wb") as dest:
            shutil.copyfileobj(src, dest, length=2**20)
        if sha256_file(part) != H5_SHA256:
            raise ValueError("Unexpected Norman H5AD content")
        part.replace(h5)
    panel_path = CACHE / "panglao_var_names.json"
    verified_download(PANEL, panel_path, "sha256", PANEL_SHA256)
    panel = set(json.loads(panel_path.read_text()))
    if len(panel) != 16906:
        raise ValueError("Incomplete Panglao reference")
    return h5, panel


def canonical(label):
    return "+".join(sorted(g for g in label.split("+") if g != "ctrl")) or "ctrl"


def read_cells(f, panel, vectors):
    """Stream CSR rows. Keep only the 100 target genes and condition means."""
    ref = read_vectors(vectors, 1, "ground_truth")
    genes = f["var/gene_name"].asstr()[:].tolist()
    labels = [canonical(x) for x in f["obs/condition/categories"].asstr()[:]]
    codes = f["obs/condition/codes"][:].astype(int)
    targets = sorted({g for pair in ref for g in pair.split("+") if g != "ctrl"})
    if (len(set(genes)) != len(genes) or len(set(labels)) != len(labels)
            or not set(ref) <= set(labels) or not set(targets) <= panel
            or np.min(codes) < 0 or len(ref) != 225 or len(targets) != 100):
        raise ValueError("Unmatched genes or conditions")
    in_panel = np.array([g in panel for g in genes])
    cols = np.array([genes.index(t) for t in targets])
    rows = {name: np.flatnonzero(codes == labels.index(name)) for name in ref}
    n_cells = np.bincount(codes)
    m = np.zeros((len(labels), len(genes)), dtype=np.float32)
    log_expr = np.zeros((len(codes), len(cols)), dtype=np.float32)
    counts, bins = np.zeros_like(log_expr), np.zeros_like(log_expr, dtype=np.int8)
    x = f["X"]
    if x.attrs["encoding-type"] != "csr_matrix":
        raise ValueError("Expected a CSR expression matrix")
    ptr = x["indptr"][:]
    for start in range(0, len(codes), 2048):
        end = min(start + 2048, len(codes))
        section = slice(start, end)
        a = slice(ptr[start], ptr[end])
        p = ptr[start:end+1] - ptr[start]
        j, z = x["indices"][a], x["data"][a]
        if np.any(np.diff(p) <= 0) or not np.isfinite(z).all() or np.min(z) <= 0:
            raise ValueError("Invalid sparse counts")
        block = sparse.csr_matrix((z, j, p), shape=(end-start, len(genes)))
        log_expr[section] = block[:, cols].toarray()
        # Match the sparse float32 mean used for the archived ground truth.
        group = np.repeat(codes[section], np.diff(p))
        np.add.at(m, (group, j), z * (1/n_cells).astype(np.float32)[group])

        # Each adapter estimates raw counts using the smallest positive
        # value in each cell as one molecule. Keep the unrounded estimate.
        relative = np.expm1(z) / 1e4
        unit = np.minimum.reduceat(relative, p[:-1])
        counts[section] = (np.expm1(log_expr[section]) / 1e4) / unit[:, None]

        # scBERT re-normalizes after projection onto the reference genes.
        # Row scaling cancels, so only the total on that panel is needed.
        keep = in_panel[j]
        if np.min(np.add.reduceat(keep, p[:-1])) < 200:
            raise ValueError("Adjust for scBERT's 200-gene filter")
        sums = np.add.reduceat(relative * keep, p[:-1], dtype=np.float64) / unit
        normalized = counts[section] * (1e4 / sums[:, None])
        bins[section] = np.minimum(np.log2(1 + normalized), 5).astype(np.int8)

    error = 0.
    for seed in range(1, 6):
        truth = read_vectors(vectors, seed, "ground_truth")
        order = (vectors / f"genes{seed}.txt").read_text().splitlines()
        lookup = {g: i for i, g in enumerate(genes)}
        if truth.keys() != ref.keys() or len(set(order)) != len(order) or len(order) != 5000:
            raise ValueError("Invalid archived reference")
        ix = [lookup[g] for g in order]
        archive = np.stack([truth[name] for name in ref])
        measured = m[[labels.index(name) for name in ref]][:, ix]
        error = max(error, float(np.max(np.abs(measured - archive))))
    if error > 1e-5:
        raise ValueError(f"Norman expression means disagree with archive by {error:g}")
    alignment = dict(h5ad_cells=len(codes), h5ad_genes=len(genes), h5ad_conditions=len(labels),
                     conditions=len(ref), cells=sum(map(len, rows.values())), targets=len(targets),
                     excluded=sorted(set(labels)-ref.keys()), genes_checked=5000, seeds_checked=5,
                     max_abs_mean_error=error, matched_panel_genes=int(in_panel.sum()))
    return alignment, rows, targets, log_expr, counts, bins


def uce_audit(rows, targets, log_expr, counts):
    """Count all possible target substitutions, before UCE's vocabulary filter."""
    def measure(names):
        z, raw = [], []
        for name in names:
            ix = np.ix_(rows[name], [targets.index(g) for g in name.split("+")])
            z.append(log_expr[ix].ravel())
            raw.append(counts[ix].ravel())
        z, raw = np.concatenate(z), np.concatenate(raw)
        positive = z > 0
        # UCE stores a floating replacement in an int64 count file before
        # applying log1p. Compare with nearest integers for estimated counts.
        given = z.astype(np.int64)
        reference = np.rint(raw).astype(np.int64)
        if not np.array_equal(positive, reference > 0):
            raise ValueError("Nonzero target could not be reconstructed")
        lost = positive & (given == 0)
        return dict(conditions=len(names), candidate_values=z.size, positive=positive.sum(),
                    positive_truncated_to_zero=lost.sum(),
                    fraction_of_positive_lost=lost.sum()/positive.sum(),
                    fraction_unnormalized_weight_retained=np.log1p(given).sum()/np.log1p(reference).sum())

    return dict(unit="cell by targeted gene before token sampling or vocabulary filtering",
                reference="Rounded count estimate from the smallest positive expression in each cell",
                singles=measure([x for x in rows if x != "ctrl" and "+" not in x]),
                doubles=measure([x for x in rows if "+" in x]))


def collision_counts(signatures):
    """Return no-change rows, rows in a repeated group, and unordered matches."""
    flat = np.ascontiguousarray(signatures).reshape(len(signatures), -1)
    records = flat.view(np.dtype((np.void, flat.strides[0])))
    _, sizes = np.unique(records, return_counts=True)
    return np.array([(~flat.any(axis=1)).sum(), sizes[sizes > 1].sum(),
                     (sizes * (sizes-1) // 2).sum()])


def scbert_audit(rows, targets, bins, vectors, repeats=128, seed=71201):
    """Compare two descriptions of exactly the same sampled input changes.

    Each replay shares controls across all 31 held-out conditions of a split.
    For a fixed control, identical histogram *changes* imply identical final
    histograms. Requiring a match cell by cell is sufficient for equal
    position-free pooled features, but not necessary after pooling.
    """
    rng = np.random.default_rng(seed)
    eye = np.eye(6, dtype=np.int8)
    sizes = [1, 3, 100]
    totals = np.zeros((len(sizes), 2, 3), dtype=np.int64)
    for split in range(1, 6):
        names = (vectors / f"split-{split}-test.txt").read_text().splitlines()
        if len(set(names)) != 31 or len(names) != 31 or not all("+" in name for name in names):
            raise ValueError("Invalid held-out condition list")
        cols = np.array([[targets.index(g) for g in name.split("+")] for name in names])
        for _ in range(repeats):
            control = rng.choice(rows["ctrl"], size=100)
            source = np.stack([rng.choice(rows[name], size=100) for name in names])
            before = bins[control[None, :, None], cols[:, None, :]]
            after = bins[source[:, :, None], cols[:, None, :]]
            hist = (eye[after] - eye[before]).sum(axis=2, dtype=np.int8)
            # With identities, a nonzero change is a (gene, bin shift) pair.
            # Encode the two sparse changes without allocating 16,906 genes.
            shift = after - before
            tagged = np.where(shift != 0, 11 * cols[:, None, :] + shift + 6, 0)
            tagged.sort(axis=-1)
            for i, size in enumerate(sizes):
                totals[i, 0] += collision_counts(hist[:, :size])
                totals[i, 1] += collision_counts(tagged[:, :size])
    if (totals[:, 0] < totals[:, 1]).any() or (np.diff(totals, axis=0) > 0).any():
        raise ValueError("Invalid nesting of matched input groups")

    draws = repeats * 5
    def metrics(values):
        no_change, repeated, matched = values
        return dict(unchanged=int(no_change), fraction_unchanged=no_change/(31*draws),
                    in_repeated_group=int(repeated), fraction_in_repeated_group=repeated/(31*draws),
                    matched_comparisons=int(matched), fraction_matched=matched/(465*draws))

    comparison = {str(size): dict(histogram=metrics(pair[0]), gene_aware=metrics(pair[1]))
                  for size, pair in zip(sizes, totals)}
    return dict(design="Fresh draws with replacement on each archived test split, using a proxy Panglao panel",
                seed=seed, repeats_per_split=repeats, splits=5, conditions_per_split=31,
                condition_draws=31*draws, unordered_comparisons=465*draws,
                matching="Same change in every corresponding control cell",
                used_by_adapter=3, by_control_count=comparison)


def prepare_inputs(vectors_dir):
    """Write the reproducible input checks from the RDS export directory."""
    vectors = Path(vectors_dir)
    h5, panel = source_data()
    with h5py.File(h5, "r") as f:
        alignment, rows, targets, z, counts, bins = read_cells(f, panel, vectors)
    checks = dict(source=SOURCE, zip_sha256=ZIP_SHA256, h5ad_sha256=H5_SHA256,
                  panel=PANEL, panel_sha256=PANEL_SHA256, alignment=alignment,
                  cells_per_condition={k:len(v) for k,v in rows.items()},
                  uce=uce_audit(rows, targets, z, counts),
                  scbert=scbert_audit(rows, targets, bins, vectors))
    write_json(OUTPUT, checks)
    return checks
