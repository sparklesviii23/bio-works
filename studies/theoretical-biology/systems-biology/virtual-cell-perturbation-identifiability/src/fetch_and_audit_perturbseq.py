"""Download, stream-aggregate, subsample, and audit 3 real public Perturb-seq cohorts from NCBI GEO.

Datasets (100% open NCBI GEO FTP, zero WAF/CAPTCHA):
  1. Norman 2019 (GSE133344, Science 2019): K562 single + combinatorial double CRISPRa (~1.13 GB raw)
  2. Adamson 2016 Epistasis (GSE90546 / GSM2406677, Cell 2016): full 2^3 ATF6 x PERK x IRE1 CRISPRi (~200 MB)
  3. Adamson 2016 UPR (GSE90546 / GSM2406681, Cell 2016): single-gene UPR CRISPRi screen (~739 MB)

Memory-safe sparse streaming: aggregates CSR/CSC matrices to compact pseudobulk means, single-cell
variances, raw UMI mean/var/dropout, and real-cell stratified subsampling curves, then deletes its raw input cache.
"""

from __future__ import annotations

import gzip
import json
import re
import shutil
import subprocess
from pathlib import Path
from typing import Dict, List, Set, Tuple

import numpy as np
import pandas as pd
from scipy import io as sio
from scipy import sparse

from src.module3_optimal_combinatorial_design import _sym2_vec
from src.common import DATA, RESULTS, ensure_dirs, pearson_r_safe, sha256_file, write_json

CACHE = Path(__file__).resolve().parent.parent / ".cache" / "geo"


def _curl(url: str, dest: Path) -> Path:
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and dest.stat().st_size > 0:
        return dest
    tmp = dest.with_suffix(dest.suffix + ".part")
    subprocess.run(
        ["curl", "-fsSL", "--retry", "4", "--retry-delay", "3", "--max-time", "600", url, "-o", str(tmp)],
        check=True,
    )
    tmp.rename(dest)
    return dest


def _read_tsv_gz_lines(path: Path) -> List[str]:
    with gzip.open(path, "rt", encoding="utf-8", errors="replace") as f:
        return [l.strip() for l in f if l.strip()]


def _canon_norman_guide(gid: str) -> str:
    """Map Norman 2019 guide_identity (e.g. 'SET_KLF1__SET_KLF1' or 'ARID1A_NegCtrl0__...') -> canonical label."""
    s = str(gid).strip()
    if s in ("", "nan", "None"):
        return ""
    parts = [p.strip() for p in s.split("__") if p.strip()]
    genes: Set[str] = set()
    for p in parts:
        # Each half is 'GeneA_GeneB' or 'GeneA_NegCtrl0' or 'NegCtrl0_NegCtrl1'
        for tok in p.split("_"):
            t = tok.strip()
            if not t or t.lower().startswith("negctrl") or t.lower().startswith("ctrl"):
                continue
            genes.add(t.upper())
    if not genes:
        return "ctrl"
    if len(genes) == 1:
        return next(iter(genes))
    if len(genes) == 2:
        g1, g2 = sorted(genes)
        return f"{g1}+{g2}"
    return ""


def _canon_adamson_epi_guide(gid: str) -> str:
    """Map Adamson 2016 GSM2406677 guide_identity -> exact 2^3 ATF6/PERK/IRE1 state."""
    s = str(gid).strip().upper()
    if "NEG_CTRL" in s or "NEGCTRL" in s or "CTRL" in s:
        return "ctrl"
    found = [g for g in ("ATF6", "IRE1", "PERK") if g in s]
    if not found:
        return ""
    return "+".join(sorted(found))


def _canon_adamson_upr_guide(gid: str) -> str:
    """Map Adamson 2016 GSM2406681 guide_identity -> target gene or 'ctrl'."""
    s = str(gid).strip()
    sl = s.lower()
    if "neg" in sl or "ctrl" in sl or "control" in sl or "gal4" in sl or "unassigned" in sl:
        if "gal4" in sl or "neg" in sl or "ctrl" in sl or "control" in sl:
            return "ctrl"
        return ""
    tok = s.split("_")[0].strip().upper()
    if not tok:
        return ""
    return tok


def _compute_log1p_cp10k(X_csc: sparse.csc_matrix) -> sparse.csr_matrix:
    """Convert raw UMI matrix (cells x genes, CSR) to log1p(CP10K)."""
    X = X_csc.tocsr().astype(np.float32)
    lib = np.asarray(X.sum(axis=1)).ravel()
    inv = np.where(lib > 0, 10000.0 / np.maximum(lib, 1.0), 0.0).astype(np.float32)
    X_norm = X.multiply(inv[:, None]).tocsr()
    X_norm.data = np.log1p(X_norm.data)
    return X_norm


def _select_hvgs(X_raw_csr: sparse.csr_matrix, gene_names: List[str], forced_targets: Set[str], n_hvg: int = 1500) -> np.ndarray:
    """Select top n_hvg genes by variance-to-mean ratio on raw counts (min mean 0.05) + forced targets."""
    n_cells = float(X_raw_csr.shape[0])
    s1 = np.asarray(X_raw_csr.sum(axis=0)).ravel()
    mu = s1 / max(n_cells, 1.0)
    sq = X_raw_csr.copy()
    sq.data = sq.data ** 2
    s2 = np.asarray(sq.sum(axis=0)).ravel()
    var = np.maximum(s2 / max(n_cells, 1.0) - mu ** 2, 0.0)
    # Use log-space dispersion proxy (Fano factor filtered to expressed genes)
    score = np.where(mu >= 0.08, var / np.maximum(mu, 1e-6), -1.0)
    top_idx = set(np.argsort(score)[-n_hvg:].tolist())
    # Force-include any perturbed gene present in matrix
    for idx, g in enumerate(gene_names):
        if g.upper() in forced_targets and mu[idx] > 0.001:
            top_idx.add(idx)
    return np.array(sorted(top_idx), dtype=int)


def _aggregate_groups(
    X_raw_sub: sparse.csr_matrix,
    X_log_sub: sparse.csr_matrix,
    labels: np.ndarray,
    pert_order: List[str],
) -> Dict[str, np.ndarray]:
    """Compute per-perturbation raw mean/var/dropout and log1p(CP10K) mean/var."""
    K, G = len(pert_order), X_raw_sub.shape[1]
    raw_mean = np.zeros((K, G), dtype=np.float32)
    raw_var = np.zeros((K, G), dtype=np.float32)
    dropout = np.zeros((K, G), dtype=np.float32)
    log_mean = np.zeros((K, G), dtype=np.float32)
    log_var = np.zeros((K, G), dtype=np.float32)
    counts = np.zeros(K, dtype=np.int32)

    for i, p in enumerate(pert_order):
        idx = np.where(labels == p)[0]
        m = len(idx)
        counts[i] = m
        Xr = X_raw_sub[idx]
        Xl = X_log_sub[idx]
        m1r = np.asarray(Xr.mean(axis=0)).ravel()
        Xr2 = Xr.copy()
        Xr2.data = Xr2.data ** 2
        m2r = np.asarray(Xr2.mean(axis=0)).ravel()
        raw_mean[i] = m1r
        raw_var[i] = np.maximum(m2r - m1r ** 2, 0.0)
        # Non-zero fraction per gene via binary CSR
        Xbin = Xr.copy()
        Xbin.data = np.ones_like(Xbin.data)
        nz_frac = np.asarray(Xbin.mean(axis=0)).ravel()
        dropout[i] = np.clip(1.0 - nz_frac, 0.0, 1.0)

        m1l = np.asarray(Xl.mean(axis=0)).ravel()
        Xl2 = Xl.copy()
        Xl2.data = Xl2.data ** 2
        m2l = np.asarray(Xl2.mean(axis=0)).ravel()
        log_mean[i] = m1l
        log_var[i] = np.maximum(m2l - m1l ** 2, 0.0)

    return {
        "counts": counts,
        "raw_mean": raw_mean,
        "raw_var": raw_var,
        "dropout": dropout,
        "log_mean": log_mean,
        "log_var": log_var,
    }


def _pair_holdout(
    singles: np.ndarray, pairs: np.ndarray, sampled: np.ndarray, target: np.ndarray,
    folds: list[np.ndarray], rank: int, penalty: float,
) -> np.ndarray:
    """Return one per-pair loss for each predictor on the same unseen joint shift."""
    n = len(pairs)
    if not np.array_equal(np.sort(np.concatenate(folds)), np.arange(n)):
        raise ValueError("Every double must be scored exactly once")
    a, b = pairs.T
    additive = singles[a] + singles[b]
    # The only features are derived from single-arm estimates.
    u, s, _ = np.linalg.svd(singles, full_matrices=False)
    emb = u[:, :rank] * s[:rank]
    emb /= max(float(np.sqrt(np.mean(np.sum(emb**2, axis=1)))), 1e-8)
    phi = np.stack([_sym2_vec(emb[i], emb[j]) for i, j in pairs])
    corrected = additive.copy()
    for test in folds:
        train = np.setdiff1d(np.arange(n), test)
        x = phi[train]
        coef = np.linalg.solve(x.T @ x + penalty * np.eye(x.shape[1]),
                               x.T @ (sampled[train] - additive[train]))
        corrected[test] += phi[test] @ coef
    return np.stack([np.mean((pred - target)**2, axis=1) for pred in (additive, corrected)])


def _subsample_norman(X: sparse.csr_matrix, labels: np.ndarray, controls: list[np.ndarray]):
    """Repeated cross-validation of held-out pairs, conditional on observed singles."""
    rng = np.random.default_rng(1901)
    grid = [10, 25, 36, 37, 50, 100, 200]
    repeats, n_folds, rank, penalty = 10, 5, 10, 2.0
    idx = {p: np.flatnonzero(labels == p) for p in np.unique(labels)}
    eligible = {p for p, rows in idx.items() if len(rows) >= max(grid)}
    doubles = sorted(p for p in eligible if p.count("+") == 1 and set(p.split("+")) <= eligible)
    singles = sorted(p for p in eligible if "+" not in p and p != "ctrl")
    lookup = {name: j for j, name in enumerate(singles)}
    pairs = np.array([[lookup[g] for g in p.split("+")] for p in doubles])
    if not np.array_equal(np.sort(np.concatenate(controls)), idx["ctrl"]):
        raise ValueError("Control partitions must be disjoint and exhaustive")
    _, train_ctrl, test_ctrl = controls

    def mean(rows):
        return np.asarray(X[rows].mean(axis=0, dtype=np.float64)).ravel()

    # Each double is scored against its full group mean only when the entire
    # pair is absent from training. The test control is never used for fitting.
    target = np.stack([mean(idx[p]) for p in doubles]) - mean(test_ctrl)
    losses = {m: [] for m in grid}
    for _ in range(repeats):
        folds = np.array_split(rng.permutation(len(doubles)), n_folds)
        order = {p: rng.permutation(idx[p]) for p in singles + doubles}
        ctrl = rng.permutation(train_ctrl)
        for m in grid:
            baseline = mean(ctrl[:4*m])
            y1 = np.stack([mean(order[p][:m]) for p in singles]) - baseline
            y2 = np.stack([mean(order[p][:m]) for p in doubles]) - baseline
            errors = _pair_holdout(y1, pairs, y2, target, folds, rank, penalty)
            losses[m].append(errors.mean(axis=1))

    curves = []
    for m in grid:
        lin, bilinear = np.array(losses[m]).T
        curves.append({
            "m_cells_per_arm": m, "n_pairs": len(doubles), "n_draws": repeats,
            "lin_mse_mean": lin.mean(), "bilinear_mse_mean": bilinear.mean(),
            "paired_difference_mean": (bilinear - lin).mean(),
            "paired_difference_sd": (bilinear - lin).std(ddof=1),
            "bilinear_wins_draws": np.sum(bilinear < lin),
            "draw_losses_additive_bilinear": losses[m],
        })
    return {
        "target": "same held-out double log expression shift for both predictors",
        "seed": 1901, "n_folds": n_folds, "rank": rank, "ridge": penalty,
        "n_doubles_evaluated": len(doubles), "n_singles": len(singles),
        "n_readouts": X.shape[1], "feature_train_test_control_sizes": list(map(len, controls)),
        "training_controls_per_m": 4, "curves": curves,
    }


def _subsample_adamson_epi(
    X_log_sub: sparse.csr_matrix,
    labels: np.ndarray,
    pert_order: List[str],
    full_log_mean: np.ndarray,
) -> Dict[str, object]:
    p2i = {p: i for i, p in enumerate(pert_order)}
    perts_idx = {p: np.where(labels == p)[0] for p in pert_order}
    mu0_true = full_log_mean[p2i["ctrl"]]
    d_true = {p: full_log_mean[p2i[p]] - mu0_true for p in pert_order}
    epi_pairs = [("ATF6+PERK", "ATF6", "PERK"), ("ATF6+IRE1", "ATF6", "IRE1"), ("IRE1+PERK", "IRE1", "PERK")]
    epi_pairs = [t for t in epi_pairs if all(x in p2i for x in t)]
    # True 3rd-order interaction
    has_tri = "ATF6+IRE1+PERK" in p2i and len(epi_pairs) == 3
    if has_tri:
        tri_true = (
            d_true["ATF6+IRE1+PERK"]
            - (d_true["ATF6+PERK"] + d_true["ATF6+IRE1"] + d_true["IRE1+PERK"])
            + (d_true["ATF6"] + d_true["IRE1"] + d_true["PERK"])
        )
    m_grid = [10, 25, 50, 100, 200, 400]
    n_draws = 10
    rng = np.random.default_rng(1902)
    curves = []
    for mv in m_grid:
        if min(len(perts_idx[p]) for p in pert_order) < mv:
            continue
        r2_errs, r3_errs, lin_errs, epi2_corrs, epi3_corrs = [], [], [], [], []
        for _ in range(n_draws):
            mu_s = {p: np.asarray(X_log_sub[rng.choice(perts_idx[p], size=mv, replace=False)].mean(axis=0)).ravel() for p in pert_order}
            d_s = {p: mu_s[p] - mu_s["ctrl"] for p in pert_order}
            for ab, a, b in epi_pairs:
                et = d_true[ab] - (d_true[a] + d_true[b])
                es = d_s[ab] - (d_s[a] + d_s[b])
                lin_errs.append(float(np.mean((d_s[a] + d_s[b] - d_true[ab]) ** 2)))
                r2_errs.append(float(np.mean((es - et) ** 2)))
                epi2_corrs.append(pearson_r_safe(es, et))
            if has_tri:
                tri_s = (
                    d_s["ATF6+IRE1+PERK"]
                    - (d_s["ATF6+PERK"] + d_s["ATF6+IRE1"] + d_s["IRE1+PERK"])
                    + (d_s["ATF6"] + d_s["IRE1"] + d_s["PERK"])
                )
                r3_errs.append(float(np.mean((tri_s - tri_true) ** 2)))
                epi3_corrs.append(pearson_r_safe(tri_s, tri_true))
        curves.append({
            "m_cells_per_arm": int(mv),
            "lin_mse_mean": float(np.mean(lin_errs)),
            "epi2_mse_mean": float(np.mean(r2_errs)),
            "epi2_corr_mean": float(np.mean(epi2_corrs)),
            "epi3_mse_mean": float(np.mean(r3_errs)) if r3_errs else 0.0,
            "epi3_corr_mean": float(np.mean(epi3_corrs)) if epi3_corrs else 0.0,
        })
    return {"has_full_2x2x2": bool(has_tri), "curves": curves}


def _process_dataset(
    name: str,
    mtx_path: Path,
    genes_path: Path,
    barcodes_path: Path,
    ident_path: Path,
    canon_fn,
    min_cells: int,
    n_hvg: int = 1500,
) -> Dict[str, object]:
    print(f"  Loading {name} metadata & sparse matrix...")
    genes_raw = _read_tsv_gz_lines(genes_path)
    gene_names = [l.split("\t")[1].strip().upper() if "\t" in l else l.strip().upper() for l in genes_raw]
    # Deduplicate symbols deterministically
    seen: Dict[str, int] = {}
    uniq_genes = []
    for g in gene_names:
        c = seen.get(g, 0)
        seen[g] = c + 1
        uniq_genes.append(g if c == 0 else f"{g}_{c}")

    barcodes = [l.split("\t")[0].strip() for l in _read_tsv_gz_lines(barcodes_path)]
    bc_to_col = {bc: i for i, bc in enumerate(barcodes)}

    idf = pd.read_csv(ident_path, compression="gzip")
    idf.columns = [c.strip().lower().replace(" ", "_") for c in idf.columns]
    bc_col = "cell_barcode" if "cell_barcode" in idf.columns else "cell_bc"
    gc_col = "good_coverage"
    nc_col = "number_of_cells"
    id_col = "guide_identity"

    idf["good_ok"] = idf[gc_col].astype(str).str.upper().isin(["TRUE", "1"])
    idf["n_cells_ok"] = pd.to_numeric(idf[nc_col], errors="coerce").fillna(99).astype(int) == 1
    idf = idf[idf["good_ok"] & idf["n_cells_ok"]].copy()
    idf["pert"] = idf[id_col].map(canon_fn)
    idf = idf[idf["pert"] != ""].copy()
    idf["col_idx"] = idf[bc_col].astype(str).str.strip().map(bc_to_col)
    idf = idf.dropna(subset=["col_idx"]).copy()
    idf["col_idx"] = idf["col_idx"].astype(int)

    # Filter perturbations with >= min_cells
    vc = idf["pert"].value_counts()
    keep_perts = sorted(vc[vc >= min_cells].index.tolist())
    assert "ctrl" in keep_perts, f"{name} missing 'ctrl' after filtering! Top labels: {vc.head(10).to_dict()}"
    idf = idf[idf["pert"].isin(keep_perts)].copy()

    # Load sparse matrix (genes x cells in MTX) -> slice kept cells -> cells x genes CSR
    print(f"  Reading MTX for {name} (retaining {len(idf)} QC cells, {len(keep_perts)} perturbations)...")
    with gzip.open(mtx_path, "rb") as f:
        M = sio.mmread(f, spmatrix=True).tocsc()
    sel_cols = idf["col_idx"].to_numpy(dtype=int)
    X_raw_cxg = M[:, sel_cols].T.tocsr().astype(np.float32)
    del M
    X_log_cxg = _compute_log1p_cp10k(X_raw_cxg)

    # Forced target gene retention
    forced: Set[str] = set()
    for p in keep_perts:
        if p == "ctrl":
            continue
        for t in p.split("+"):
            forced.add(t.upper())
    gene_idx = _select_hvgs(X_raw_cxg, uniq_genes, forced, n_hvg=n_hvg)
    sel_gene_names = np.array([uniq_genes[i] for i in gene_idx])
    X_raw_sub = X_raw_cxg[:, gene_idx].tocsr()
    X_log_sub = X_log_cxg[:, gene_idx].tocsr()
    labels = idf["pert"].to_numpy(dtype=str)
    if name == "norman2019":
        # Separate the prediction experiment from the historical pooled gene
        # panel, which used all rows (including held-out doubles) for selection.
        control_rows = np.flatnonzero(labels == "ctrl")
        controls = np.array_split(np.random.default_rng(1900).permutation(control_rows), 3)
        panel = _select_hvgs(X_raw_cxg[controls[0]], uniq_genes, set(), n_hvg=n_hvg)
        pred_matrix = X_log_cxg[:, panel].tocsr()
    del X_raw_cxg, X_log_cxg
    agg = _aggregate_groups(X_raw_sub, X_log_sub, labels, keep_perts)

    # Save compact NPZ
    out_npz = DATA / f"{name}_summary.npz"
    np.savez_compressed(
        out_npz,
        perts=np.array(keep_perts),
        genes=sel_gene_names,
        **agg,
    )

    sub_data = None
    if name == "norman2019":
        print("  Running real-cell stratified subsampling on Norman 2019...")
        sub_data = _subsample_norman(pred_matrix, labels, controls)
        write_json(DATA / "norman2019_subsampling_curves.json", sub_data)
    elif name == "adamson2016_epistasis":
        print("  Running real-cell stratified subsampling on Adamson 2016 Epistasis...")
        sub_data = _subsample_adamson_epi(X_log_sub, labels, keep_perts, agg["log_mean"])
        write_json(DATA / "adamson2016_epistasis_subsampling.json", sub_data)

    # Compute summary counts
    n_singles = sum(1 for p in keep_perts if p != "ctrl" and "+" not in p)
    n_doubles = sum(1 for p in keep_perts if p.count("+") == 1)
    n_triples = sum(1 for p in keep_perts if p.count("+") == 2)
    ctrl_i = keep_perts.index("ctrl")
    c_mu = agg["raw_mean"][ctrl_i]
    c_var = agg["raw_var"][ctrl_i]
    c_drop = agg["dropout"][ctrl_i]
    valid_a = c_mu > 0.1
    alpha_est = (c_var[valid_a] - c_mu[valid_a]) / np.maximum(c_mu[valid_a] ** 2, 1e-6)
    alpha_est = np.clip(alpha_est, 0.0, 20.0)

    return {
        "name": name,
        "n_cells_retained": int(len(labels)),
        "n_genes_retained": int(len(sel_gene_names)),
        "n_perts_total": int(len(keep_perts)),
        "n_ctrl_cells": int(agg["counts"][ctrl_i]),
        "n_singles": int(n_singles),
        "n_doubles": int(n_doubles),
        "n_triples": int(n_triples),
        "median_cells_per_pert": float(np.median(agg["counts"])),
        "ctrl_median_raw_umi_per_gene": float(np.median(c_mu)),
        "ctrl_median_dropout": float(np.median(c_drop)),
        "ctrl_median_nb_alpha": float(np.median(alpha_est)),
        "ctrl_p90_nb_alpha": float(np.percentile(alpha_est, 90)),
        "npz_bytes": int(out_npz.stat().st_size),
        "npz_sha256": sha256_file(out_npz),
    }


def main() -> None:
    ensure_dirs()
    CACHE.mkdir(parents=True, exist_ok=True)
    print("[1/3] Fetching & processing Adamson 2016 Epistasis (GSM2406677, 2^3 UPR)...")
    base_epi = "https://ftp.ncbi.nlm.nih.gov/geo/samples/GSM2406nnn/GSM2406677/suppl"
    d_epi = _process_dataset(
        "adamson2016_epistasis",
        _curl(f"{base_epi}/GSM2406677_10X005_matrix.mtx.txt.gz", CACHE / "epi.mtx.gz"),
        _curl(f"{base_epi}/GSM2406677_10X005_genes.tsv.gz", CACHE / "epi.genes.tsv.gz"),
        _curl(f"{base_epi}/GSM2406677_10X005_barcodes.tsv.gz", CACHE / "epi.barcodes.tsv.gz"),
        _curl(f"{base_epi}/GSM2406677_10X005_cell_identities.csv.gz", CACHE / "epi.ident.csv.gz"),
        _canon_adamson_epi_guide,
        min_cells=50,
        n_hvg=1500,
    )
    print(f"  Adamson Epistasis DONE: {d_epi['n_cells_retained']} cells, {d_epi['n_perts_total']} states (1/2/3={d_epi['n_singles']}/{d_epi['n_doubles']}/{d_epi['n_triples']})")

    print("[2/3] Fetching & processing Adamson 2016 UPR Screen (GSM2406681)...")
    base_upr = "https://ftp.ncbi.nlm.nih.gov/geo/samples/GSM2406nnn/GSM2406681/suppl"
    d_upr = _process_dataset(
        "adamson2016_upr",
        _curl(f"{base_upr}/GSM2406681_10X010_matrix.mtx.txt.gz", CACHE / "upr.mtx.gz"),
        _curl(f"{base_upr}/GSM2406681_10X010_genes.tsv.gz", CACHE / "upr.genes.tsv.gz"),
        _curl(f"{base_upr}/GSM2406681_10X010_barcodes.tsv.gz", CACHE / "upr.barcodes.tsv.gz"),
        _curl(f"{base_upr}/GSM2406681_10X010_cell_identities.csv.gz", CACHE / "upr.ident.csv.gz"),
        _canon_adamson_upr_guide,
        min_cells=50,
        n_hvg=1500,
    )
    print(f"  Adamson UPR DONE: {d_upr['n_cells_retained']} cells, {d_upr['n_perts_total']} perts ({d_upr['n_singles']} singles)")

    print("[3/3] Fetching & processing Norman 2019 (GSE133344, K562 Combinatorial CRISPRa)...")
    base_n = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE133nnn/GSE133344/suppl"
    d_norm = _process_dataset(
        "norman2019",
        _curl(f"{base_n}/GSE133344_filtered_matrix.mtx.gz", CACHE / "norman.mtx.gz"),
        _curl(f"{base_n}/GSE133344_filtered_genes.tsv.gz", CACHE / "norman.genes.tsv.gz"),
        _curl(f"{base_n}/GSE133344_filtered_barcodes.tsv.gz", CACHE / "norman.barcodes.tsv.gz"),
        _curl(f"{base_n}/GSE133344_filtered_cell_identities.csv.gz", CACHE / "norman.ident.csv.gz"),
        _canon_norman_guide,
        min_cells=30,
        n_hvg=1500,
    )
    print(f"  Norman 2019 DONE: {d_norm['n_cells_retained']} cells, {d_norm['n_perts_total']} perts (1/2={d_norm['n_singles']}/{d_norm['n_doubles']})")

    audit = {
        "datasets": {
            "norman2019": d_norm,
            "adamson2016_epistasis": d_epi,
            "adamson2016_upr": d_upr,
        },
        "total_qc_cells": int(d_norm["n_cells_retained"] + d_epi["n_cells_retained"] + d_upr["n_cells_retained"]),
    }
    write_json(RESULTS / "input_audit.json", audit)
    shutil.rmtree(CACHE, ignore_errors=True)
    print(f"ALL FETCHED & AUDITED. Total QC cells = {audit['total_qc_cells']:,}. Raw input cache deleted.")


if __name__ == "__main__":
    main()
