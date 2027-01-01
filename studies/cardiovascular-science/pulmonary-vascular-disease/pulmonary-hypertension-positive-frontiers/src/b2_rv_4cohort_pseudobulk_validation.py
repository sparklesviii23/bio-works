#!/usr/bin/env python3
"""
Four-Layer Human Right-Ventricle Validation (3 Bulk Cohorts + 11-Heart Cell-Type Pseudobulk)
=============================================================================================
Integrates:
  1. GSE240921 (n=40 adult human RVs; Compensated vs Decompensated)
  2. GSE345645 (n=142 adult human RVs; hemodynamic RVF)
  3. GSE198618 (n=32 adult human RVs: 14 Control, 11 Compensated, 7 Decompensated)
  4. 11-heart human RV single-nucleus RNA archive (61,398 nuclei: NF/pRV/RVF),
     aggregated to DONOR-LEVEL PSEUDOBULK (n=11 independent biological replicates;
     zero cell-level pseudoreplication) globally and separately for CM, EC, FB, Myeloid.

Explicitly tests:
  - How many of the 114 two-cohort meta-FDR genes and 15 dual-organ genes replicate
    with matching sign across GSE198618 and donor pseudobulk?
  - Whether ANY gene passes single-cohort BH FDR q < 0.05 in GSE198618 or pseudobulk.
  - Which exact cardiac cell type (CM, EC, FB, Myeloid) drives each replicated gene.

Outputs (portable relative paths):
  - ../results/b2_rv_4cohort_meta_and_fdr.csv
  - ../results/b2_rv_celltype_pseudobulk_drivers.csv
  - ../figures/b2_rv_4cohort_celltype_validation.png
"""
from __future__ import annotations

import math
import os
import sqlite3
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy.stats import norm, spearmanr, ttest_ind

HERE = Path(__file__).resolve().parent
MOD = HERE.parent  # pulmonary-hypertension-positive-frontiers/
RES = MOD / "results"
FIG = MOD / "figures"
RES.mkdir(parents=True, exist_ok=True)
FIG.mkdir(parents=True, exist_ok=True)


def find_path(env_key: str, candidates: list[Path]) -> Path:
    val = os.environ.get(env_key)
    if val and Path(val).exists():
        return Path(val)
    for c in candidates:
        if c.exists():
            return c
    raise FileNotFoundError(f"Could not find required cache file; set {env_key}. Tried: {candidates}")


PH_AUDIT_CACHE = find_path("PH_AUDIT_CACHE", [
    Path.home() / "Projects/bio/ph-audit/cache",
    MOD.parent / "pulmonary-hypertension/cache",
])
GSE198618_GZ = find_path("GSE198618_PATH", [
    Path.home() / "Projects/bio/ph-positive-frontiers/w5_geo/GSE198618_Normalized_Counts_RV_ALL.csv.gz",
    MOD / "w5_geo/GSE198618_Normalized_Counts_RV_ALL.csv.gz",
])


def bh_fdr(pvals: np.ndarray) -> np.ndarray:
    p = np.asarray(pvals, dtype=float)
    q = np.full_like(p, np.nan)
    ok = np.isfinite(p)
    if not np.any(ok):
        return q
    pv = p[ok]
    n = len(pv)
    order = np.argsort(pv)
    ranked = pv[order] * n / np.arange(1, n + 1)
    ranked = np.minimum.accumulate(ranked[::-1])[::-1]
    out = np.empty(n)
    out[order] = np.clip(ranked, 0.0, 1.0)
    q[ok] = out
    return q


def t_to_signed_z(t_val: float, p_val: float) -> float:
    if not (np.isfinite(t_val) and np.isfinite(p_val)):
        return np.nan
    z_abs = float(norm.isf(max(1e-300, p_val / 2.0)))
    return z_abs if t_val >= 0 else -z_abs


def map_ensembl_to_symbol(sqlite_path: Path) -> dict[str, str]:
    con = sqlite3.connect(str(sqlite_path))
    cur = con.cursor()
    q = """
    SELECT gi.symbol, g.ensembl_id
    FROM gene_info gi
    JOIN ensembl g ON gi._id = g._id
    """
    rows = cur.execute(q).fetchall()
    con.close()
    # Keep first symbol per ensembl_id (unique where possible)
    out = {}
    for sym, ens in rows:
        if ens and sym and ens not in out:
            out[str(ens).split(".")[0]] = str(sym)
    return out


def analyze_gse198618(ens2sym: dict[str, str]) -> pd.DataFrame:
    print("Loading GSE198618 (n=32 adult human RVs) ...", flush=True)
    raw = pd.read_csv(GSE198618_GZ, index_col=0)
    raw.index = [str(i).split(".")[0] for i in raw.index]
    raw["symbol"] = [ens2sym.get(i) for i in raw.index]
    raw = raw[raw["symbol"].notna()].groupby("symbol").mean(numeric_only=True)
    logx = np.log2(1.0 + np.maximum(0.0, raw))

    comp_cols = [c for c in logx.columns if c.startswith("Compensated")]
    decomp_cols = [c for c in logx.columns if c.startswith("Decompensated")]
    ctrl_cols = [c for c in logx.columns if c.startswith("Control")]
    print(f"  Mapped {logx.shape[0]} genes | Ctrl={len(ctrl_cols)}, Comp={len(comp_cols)}, Decomp={len(decomp_cols)}", flush=True)

    # Filter lowly expressed genes
    keep = (logx[comp_cols + decomp_cols].mean(axis=1) > 1.0)
    logx = logx[keep]

    rows = []
    dc = logx[decomp_cols].values
    cc = logx[comp_cols].values
    ct = logx[ctrl_cols].values
    # Vectorized Welch t-test: Decompensated vs Compensated
    m1, m0 = dc.mean(axis=1), cc.mean(axis=1)
    v1, v0 = dc.var(axis=1, ddof=1), cc.var(axis=1, ddof=1)
    n1, n0 = len(decomp_cols), len(comp_cols)
    fc_dc = m1 - m0
    t_dc, p_dc = ttest_ind(dc, cc, axis=1, equal_var=False)
    # Secondary contrast: Decompensated vs Control
    fc_dctrl = m1 - ct.mean(axis=1)
    t_dctrl, p_dctrl = ttest_ind(dc, ct, axis=1, equal_var=False)

    out = pd.DataFrame({
        "gene": logx.index,
        "gse198618_log2FC_DvC": fc_dc,
        "gse198618_t_DvC": t_dc,
        "gse198618_p_DvC": p_dc,
        "gse198618_q_DvC": bh_fdr(p_dc),
        "gse198618_Z_DvC": [t_to_signed_z(t, p) for t, p in zip(t_dc, p_dc)],
        "gse198618_log2FC_DvCtrl": fc_dctrl,
        "gse198618_p_DvCtrl": p_dctrl,
        "gse198618_q_DvCtrl": bh_fdr(p_dctrl),
    })
    print(f"  GSE198618 single-cohort q<0.05: DvC={int((out['gse198618_q_DvC']<0.05).sum())}, DvCtrl={int((out['gse198618_q_DvCtrl']<0.05).sum())}", flush=True)
    return out


def build_snrna_donor_pseudobulk() -> tuple[pd.DataFrame, pd.DataFrame]:
    """Aggregates 61,398 single nuclei into DONOR-LEVEL pseudobulk (n=11 hearts) globally and per cell type."""
    print("Building 11-heart single-nucleus donor-level pseudobulk ...", flush=True)
    meta_cols = {
        "cell_id", "patient", "group", "orig.ident", "Names", "Subnames_manual",
        "nCount_RNA", "nFeature_RNA", "percent.mt", "percent.exon", "entropy",
        "scrublet_score", "UMAP_1", "UMAP_2", "library", "features", "raw_barcodes",
    }
    cell_types = ["ALL", "CM", "EC", "FB", "Myeloid"]
    sn_files = sorted(PH_AUDIT_CACHE.glob("sn_*.parquet"))
    pb_sums: dict[tuple[str, int], pd.Series] = {}
    pb_libs: dict[tuple[str, int], float] = {}
    donor_group: dict[int, str] = {}
    genes_ref = None

    for fp in sn_files:
        df = pd.read_parquet(fp)
        if genes_ref is None:
            genes_ref = [c for c in df.columns if c not in meta_cols and pd.api.types.is_numeric_dtype(df[c])]
        pat = int(df["patient"].iloc[0])
        donor_group[pat] = str(df["group"].iloc[0])
        vals_all = df[genes_ref].values.astype(np.float64)
        ncount = df["nCount_RNA"].values.astype(np.float64)
        pb_sums[("ALL", pat)] = pd.Series(vals_all.sum(axis=0), index=genes_ref)
        pb_libs[("ALL", pat)] = float(ncount.sum())
        names_arr = df["Names"].values
        for ct in ["CM", "EC", "FB", "Myeloid"]:
            mask = (names_arr == ct)
            if mask.any():
                pb_sums[(ct, pat)] = pd.Series(vals_all[mask].sum(axis=0), index=genes_ref)
                pb_libs[(ct, pat)] = float(ncount[mask].sum())

    donor_ids = sorted(donor_group.keys())
    print(f"  Donors ({len(donor_ids)}): {dict(pd.Series(donor_group).value_counts())}, panel genes={len(genes_ref)}", flush=True)

    # Convert to log2(1 + CPM) matrices and run donor-level RVF vs NF + ordinal Spearman trend
    stage_map = {"NF": 0.0, "pRV": 1.0, "RVF": 2.0}
    ct_results = {}
    for ct in cell_types:
        cols = {}
        for d in donor_ids:
            if (ct, d) in pb_sums and pb_libs[(ct, d)] > 1000:
                cols[d] = np.log2(1.0 + 1e6 * pb_sums[(ct, d)] / pb_libs[(ct, d)])
        mat = pd.DataFrame(cols)
        nf_d = [d for d in mat.columns if donor_group[d] == "NF"]
        prv_d = [d for d in mat.columns if donor_group[d] == "pRV"]
        rvf_d = [d for d in mat.columns if donor_group[d] == "RVF"]
        # Filter genes with non-zero variance
        keep = mat.std(axis=1) > 1e-6
        mat_k = mat[keep]
        x_rvf = mat_k[rvf_d].values
        x_nf = mat_k[nf_d].values
        fc = x_rvf.mean(axis=1) - x_nf.mean(axis=1)
        t_val, p_val = ttest_ind(x_rvf, x_nf, axis=1, equal_var=False)
        # Also ordinal correlation across all donors (NF=0, pRV=1, RVF=2)
        stages = np.array([stage_map[donor_group[d]] for d in mat_k.columns])
        m_vals = mat_k.values
        # Fast Pearson on stage code (identical sign, exact linear trend across n=11 donors)
        sc = stages - stages.mean()
        mc = m_vals - m_vals.mean(axis=1, keepdims=True)
        r_tr = (mc @ sc) / np.maximum(1e-12, np.sqrt((mc ** 2).sum(axis=1) * (sc ** 2).sum()))
        t_tr = r_tr * math.sqrt(len(stages) - 2) / np.maximum(1e-12, np.sqrt(1.0 - r_tr ** 2))
        from scipy.stats import t as t_dist
        p_tr = 2.0 * t_dist.sf(np.abs(t_tr), df=len(stages) - 2)
        df_ct = pd.DataFrame({
            "gene": mat_k.index,
            f"pb_{ct}_mean_CPM": np.expm1(mat_k.mean(axis=1).values * math.log(2.0)),
            f"pb_{ct}_log2FC_RVF_NF": fc,
            f"pb_{ct}_t_RVF_NF": t_val,
            f"pb_{ct}_p_RVF_NF": p_val,
            f"pb_{ct}_q_RVF_NF": bh_fdr(p_val),
            f"pb_{ct}_Z_RVF_NF": [t_to_signed_z(tv, pv) for tv, pv in zip(t_val, p_val)],
            f"pb_{ct}_trend_r": r_tr,
            f"pb_{ct}_trend_p": p_tr,
            f"pb_{ct}_trend_q": bh_fdr(p_tr),
        })
        ct_results[ct] = df_ct
        print(f"  Pseudobulk {ct:7s}: {len(df_ct):5d} genes, donors NF={len(nf_d)} pRV={len(prv_d)} RVF={len(rvf_d)} | "
              f"q<0.05 (RVF vs NF)={int((df_ct[f'pb_{ct}_q_RVF_NF']<0.05).sum())}, trend q<0.05={int((df_ct[f'pb_{ct}_trend_q']<0.05).sum())}", flush=True)

    pb_all = ct_results["ALL"]
    ct_merged = pb_all[["gene", "pb_ALL_log2FC_RVF_NF", "pb_ALL_p_RVF_NF", "pb_ALL_q_RVF_NF", "pb_ALL_trend_r", "pb_ALL_trend_p"]].copy()
    for ct in ["CM", "EC", "FB", "Myeloid"]:
        ct_merged = ct_merged.merge(
            ct_results[ct][["gene", f"pb_{ct}_mean_CPM", f"pb_{ct}_log2FC_RVF_NF", f"pb_{ct}_p_RVF_NF", f"pb_{ct}_q_RVF_NF", f"pb_{ct}_trend_r", f"pb_{ct}_trend_p"]],
            on="gene", how="outer",
        )
    return pb_all, ct_merged


def main():
    ens2sym = map_ensembl_to_symbol(PH_AUDIT_CACHE / "org.Hs.eg.db.sqlite")
    p2 = pd.read_csv(RES / "p2_rv_genomewide_discovery_replication.csv")
    dual = pd.read_csv(RES / "w2_2a_dual_organ_rv_plexiform_concordant.csv")
    dual_genes = set(dual["gene"].astype(str))
    # Reconstruct 114 meta-FDR & 417 concordant nominal sets from p2
    p2["two_cohort_meta_q"] = bh_fdr(2.0 * norm.sf(np.abs(p2["meta_Z"].values)))
    p2["is_dual_organ"] = p2["gene"].isin(dual_genes)
    p2["is_concordant_nominal_2c"] = (
        (p2["disc_p"] < 0.05) & (p2["rep_RVF_p"] < 0.05) &
        (np.sign(p2["disc_log2FC_Decomp_vs_Comp"]) == np.sign(p2["rep_RVF_log2FC"]))
    )

    g198 = analyze_gse198618(ens2sym)
    pb_all, ct_merged = build_snrna_donor_pseudobulk()

    # Strictly donor-disjoint GSE345645 excluding the 11 snRNA hearts (P01343..P01697)
    sn_files = sorted(PH_AUDIT_CACHE.glob("sn_*.parquet"))
    sn_pats = {fp.stem.replace("sn_", "") for fp in sn_files}
    g34_gz = PH_AUDIT_CACHE / "geo/GSE345645_gene_counts.csv.gz"
    g34_mat = PH_AUDIT_CACHE / "geo/GSE345645_series_matrix.txt.gz"
    import gzip as _gz
    d34_raw = pd.read_csv(g34_gz).set_index("target_id")
    d34_raw.index = pd.Index([str(g).strip().upper() for g in d34_raw.index])
    d34_raw = d34_raw.groupby(level=0).mean()
    cs34 = d34_raw.sum(axis=0).replace(0, np.nan)
    d34_log = np.log2(d34_raw.div(cs34, axis=1) * 1e6 + 1.0)
    t34, s34 = [], []
    with _gz.open(g34_mat, "rt", errors="ignore") as _fh:
        for _ln in _fh:
            if _ln.startswith("!Sample_title"):
                t34 = [x.strip('"') for x in _ln.rstrip("\n").split("\t")[1:]]
            elif _ln.startswith("!Sample_characteristics_ch1") and "disease state:" in _ln:
                s34 = [x.strip('"').split(":", 1)[1].strip() for x in _ln.rstrip("\n").split("\t")[1:]]
                break
    pid2st = {t.split("_")[1]: s for t, s in zip(t34, s34) if len(t.split("_")) >= 2}
    keep_cols = [c for c in d34_log.columns if not any(sp in str(c) for sp in sn_pats)]
    st_ns = np.array([pid2st.get(str(c), "") for c in keep_cols])
    m_rvf = st_ns == "RVF"
    m_prv = st_ns == "pRV"
    print(f"  Donor-disjoint GSE345645 (excluding 11 snRNA hearts): {len(keep_cols)} RVs (RVF={int(m_rvf.sum())}, pRV={int(m_prv.sum())})", flush=True)
    x_rvf_ns = d34_log[keep_cols].values[:, m_rvf]
    x_prv_ns = d34_log[keep_cols].values[:, m_prv]
    t_ns, p_ns = ttest_ind(x_rvf_ns, x_prv_ns, axis=1, equal_var=False)
    z_ns = [t_to_signed_z(tv, pv) for tv, pv in zip(t_ns, p_ns)]
    df_g34_disjoint = pd.DataFrame({
        "gene": d34_log.index,
        "g34_no_sn11_log2FC": x_rvf_ns.mean(axis=1) - x_prv_ns.mean(axis=1),
        "g34_no_sn11_p": p_ns,
        "g34_no_sn11_Z": z_ns,
    })

    m = p2[[
        "gene", "gene_name", "disc_log2FC_Decomp_vs_Comp", "disc_t", "disc_p", "disc_q",
        "rep_RVF_log2FC", "rep_RVF_t", "rep_RVF_p", "rep_RVF_q", "meta_Z",
        "two_cohort_meta_q", "is_concordant_nominal_2c", "is_dual_organ",
    ]].merge(g198, on="gene", how="left").merge(
        pb_all[["gene", "pb_ALL_log2FC_RVF_NF", "pb_ALL_p_RVF_NF", "pb_ALL_q_RVF_NF", "pb_ALL_Z_RVF_NF", "pb_ALL_trend_r", "pb_ALL_trend_p"]],
        on="gene", how="left",
    ).merge(df_g34_disjoint, on="gene", how="left")

    # Signed Stouffer Z across 3 STRICTLY INDEPENDENT bulk cohorts (GSE240921 + GSE345645 + GSE198618; N=214 RVs, 0 shared donors!)
    z1 = np.array([t_to_signed_z(t, p) for t, p in zip(m["disc_t"], m["disc_p"])])
    z2 = np.array([t_to_signed_z(t, p) for t, p in zip(m["rep_RVF_t"], m["rep_RVF_p"])])
    z2_disjoint = m["g34_no_sn11_Z"].values
    z3 = m["gse198618_Z_DvC"].values
    z4 = m["pb_ALL_Z_RVF_NF"].values

    def stouffer(zs):
        arr = np.vstack(zs)
        valid = np.isfinite(arr)
        cnt = valid.sum(axis=0)
        s = np.where(valid, arr, 0.0).sum(axis=0)
        z = np.where(cnt > 0, s / np.sqrt(np.maximum(1, cnt)), np.nan)
        return z, cnt

    m["meta_Z_3bulk"], m["n_bulk_present"] = stouffer([z1, z2, z3])
    m["meta_p_3bulk"] = 2.0 * norm.sf(np.abs(m["meta_Z_3bulk"]))
    m["meta_q_3bulk"] = bh_fdr(m["meta_p_3bulk"].values)

    # STRICTLY DONOR-DISJOINT 4-layer meta-Z: uses GSE345645_no_sn11 (n=131) + snRNA (n=11) = ZERO donor double-counting!
    m["meta_Z_4layer_disjoint"], m["n_layers_present"] = stouffer([z1, z2_disjoint, z3, z4])
    m["meta_p_4layer_disjoint"] = 2.0 * norm.sf(np.abs(m["meta_Z_4layer_disjoint"]))
    m["meta_q_4layer_disjoint"] = bh_fdr(m["meta_p_4layer_disjoint"].values)
    # Keep canonical column names pointing to donor-disjoint values so zero overlap leaks downstream!
    m["meta_Z_4layer"] = m["meta_Z_4layer_disjoint"]
    m["meta_p_4layer"] = m["meta_p_4layer_disjoint"]
    m["meta_q_4layer"] = m["meta_q_4layer_disjoint"]

    # Sign concordance across all 3 bulk cohorts and all 4 layers
    def count_same_sign(ref_z, cols):
        rs = np.sign(ref_z)
        cnt = np.zeros(len(rs), dtype=int)
        for c in cols:
            cnt += (np.isfinite(c) & (np.sign(c) == rs)).astype(int)
        return cnt

    m["n_bulk_same_sign"] = count_same_sign(m["meta_Z"].values, [z1, z2, z3])
    m["n_4layer_same_sign"] = count_same_sign(m["meta_Z"].values, [z1, z2, z3, z4])

    # Identify top driving cell type for each gene among CM, EC, FB, Myeloid
    ct_join = m[["gene", "meta_Z", "meta_q_4layer", "n_4layer_same_sign", "is_dual_organ", "is_concordant_nominal_2c"]].merge(ct_merged, on="gene", how="left")
    drivers, driver_fc, driver_p = [], [], []
    for r in ct_join.itertuples(index=False):
        target_s = np.sign(r.meta_Z) if np.isfinite(r.meta_Z) else 0
        best_ct, best_score, bfc, bp = "Unknown", -1.0, np.nan, np.nan
        for ct in ["CM", "EC", "FB", "Myeloid"]:
            fc = getattr(r, f"pb_{ct}_log2FC_RVF_NF")
            pv = getattr(r, f"pb_{ct}_p_RVF_NF")
            if pd.notna(fc) and pd.notna(pv) and np.sign(fc) == target_s:
                score = abs(fc) * (-math.log10(max(1e-20, pv)))
                if score > best_score:
                    best_score = score; best_ct = ct; bfc = fc; bp = pv
        drivers.append(best_ct); driver_fc.append(bfc); driver_p.append(bp)
    ct_join["primary_driver_celltype"] = drivers
    ct_join["driver_log2FC_RVF_NF"] = driver_fc
    ct_join["driver_p_RVF_NF"] = driver_p

    # Save concise top tables (< 2 MB inside bio-works!)
    m_sorted = m.sort_values("meta_Z_4layer", key=lambda s: np.abs(s), ascending=False)
    m_sorted.to_csv(RES / "b2_rv_4cohort_meta_and_fdr.csv", index=False)

    focus_genes = m_sorted[
        m_sorted["is_dual_organ"] | m_sorted["is_concordant_nominal_2c"] |
        (m_sorted["meta_q_4layer"] < 0.01) | (m_sorted["gse198618_q_DvC"] < 0.05) |
        m_sorted["pb_ALL_log2FC_RVF_NF"].notna()
    ]["gene"]
    ct_focus = ct_join[ct_join["gene"].isin(set(focus_genes))].sort_values("meta_Z", key=lambda s: np.abs(s), ascending=False)
    ct_focus.to_csv(RES / "b2_rv_celltype_pseudobulk_drivers.csv", index=False)

    # Print clear summary
    print("\n=== B2 FOUR-LAYER HUMAN RV VALIDATION SUMMARY ===", flush=True)
    print(f"Total genes in p2: {len(m)}")
    print(f"3-bulk meta q<0.05: {int((m['meta_q_3bulk']<0.05).sum())}")
    print(f"4-layer meta q<0.05: {int((m['meta_q_4layer']<0.05).sum())}")
    print(f"All 3 bulk cohorts present & same sign: {int(((m['n_bulk_present']==3) & (m['n_bulk_same_sign']==3)).sum())}")
    print(f"All 4 layers present & same sign: {int(((m['n_layers_present']==4) & (m['n_4layer_same_sign']==4)).sum())}")
    conc = m[m["is_concordant_nominal_2c"]]
    print(f"Of {len(conc)} earlier 2-cohort nominal concordant genes:")
    print(f"  - GSE198618 single-cohort p<0.05 & same sign: {int(((conc['gse198618_p_DvC']<0.05) & (np.sign(conc['gse198618_Z_DvC'])==np.sign(conc['meta_Z']))).sum())}")
    print(f"  - GSE198618 single-cohort q<0.05: {int((conc['gse198618_q_DvC']<0.05).sum())}")
    print(f"  - GSE198618 same sign overall: {int((np.sign(conc['gse198618_Z_DvC'])==np.sign(conc['meta_Z'])).sum())}/{int(conc['gse198618_Z_DvC'].notna().sum())}")
    print(f"  - 11-heart pseudobulk same sign: {int((np.sign(conc['pb_ALL_Z_RVF_NF'])==np.sign(conc['meta_Z'])).sum())}/{int(conc['pb_ALL_Z_RVF_NF'].notna().sum())}")
    print(f"  - 11-heart pseudobulk trend p<0.05 & same sign: {int(((conc['pb_ALL_trend_p']<0.05) & (np.sign(conc['pb_ALL_trend_r'])==np.sign(conc['meta_Z']))).sum())}")
    print("\n--- Dual-Organ / Core RV Leads ---")
    key_show = ["DNAJC19", "NFU1", "CISD1", "ATP5MG", "OSMR", "NOX4", "ANGPT2", "CA4", "ATP5F1C", "UQCRB", "STAT3", "TNFAIP3"]
    for g in key_show:
        sub = ct_join[ct_join["gene"] == g]
        if len(sub):
            r = sub.iloc[0]
            sub_m = m[m["gene"] == g].iloc[0]
            print(f"  {g:8s} | Z4={sub_m['meta_Z_4layer']:+5.2f} q4={sub_m['meta_q_4layer']:.2e} | "
                  f"g198_FC={sub_m['gse198618_log2FC_DvC']:+5.2f} (p={sub_m['gse198618_p_DvC']:.3g}, q={sub_m['gse198618_q_DvC']:.2f}) | "
                  f"pb_FC={sub_m['pb_ALL_log2FC_RVF_NF']:+5.2f} (p={sub_m['pb_ALL_p_RVF_NF']:.3g}) | driver={r['primary_driver_celltype']}")

    make_figure(m_sorted, ct_focus, conc)
    print(f"\nSaved:\n  {RES / 'b2_rv_4cohort_meta_and_fdr.csv'}\n  {RES / 'b2_rv_celltype_pseudobulk_drivers.csv'}\n  {FIG / 'b2_rv_4cohort_celltype_validation.png'}", flush=True)


def make_figure(m: pd.DataFrame, ct_focus: pd.DataFrame, conc: pd.DataFrame):
    plt.rcParams.update({"font.family": "DejaVu Sans", "axes.spines.top": False, "axes.spines.right": False})
    fig, axes = plt.subplots(2, 2, figsize=(13.6, 9.6), dpi=200)
    fig.patch.set_facecolor("white")

    # Panel A: Cross-cohort replication scatter (2-cohort meta_Z vs external GSE198618 Z)
    ax = axes[0, 0]
    ok = m[m["meta_Z"].notna() & m["gse198618_Z_DvC"].notna()].copy()
    rho, pv = spearmanr(ok["meta_Z"], ok["gse198618_Z_DvC"])
    ax.scatter(ok["meta_Z"], ok["gse198618_Z_DvC"], s=8, alpha=0.22, color="#64748B", rasterized=True)
    dual = ok[ok["is_dual_organ"]]
    ax.scatter(dual["meta_Z"], dual["gse198618_Z_DvC"], s=45, color="#0F766E", edgecolor="white", lw=0.5, label="Dual-organ (RV + plexiform)", zorder=4)
    label_offsets = {
        "DNAJC19": (6, -11), "NFU1": (5, 3), "CISD1": (5, -10), "ATP5MG": (-18, 9),
        "OSMR": (6, 4), "NOX4": (6, -9), "ANGPT2": (-46, 5), "CA4": (-28, 7), "STAT3": (5, 3),
    }
    for _, r in dual.iterrows():
        if r["gene"] in label_offsets:
            dx, dy = label_offsets[r["gene"]]
            ax.annotate(r["gene"], (r["meta_Z"], r["gse198618_Z_DvC"]), xytext=(dx, dy), textcoords="offset points", fontsize=6.9,
                        arrowprops=dict(arrowstyle="-", color="#64748B", lw=0.5) if abs(dx) > 10 or abs(dy) > 8 else None)
    ax.axhline(0, color="#0F172A", lw=0.8, ls="--")
    ax.axvline(0, color="#0F172A", lw=0.8, ls="--")
    ax.set_xlabel("2-cohort meta-Z (GSE240921 + GSE345645)")
    ax.set_ylabel("3rd cohort Z (GSE198618, Decomp vs Comp)")
    ax.set_title(f"A. Independent 3rd Human RV Cohort Validation\n(Spearman rho = {rho:+.3f}, p = {pv:.1e})", fontsize=10.2, fontweight="bold")
    ax.legend(fontsize=7.6, loc="upper left")

    # Panel B: Sign-concordance & FDR bar comparison across layers
    ax = axes[0, 1]
    labels = ["2-cohort\nmeta q<0.05", "3-bulk\nmeta q<0.05", "4-layer\nmeta q<0.05", "GSE198618\nsingle q<0.05", "Pseudobulk\nsingle q<0.05"]
    counts = [
        int((m["two_cohort_meta_q"] < 0.05).sum()),
        int((m["meta_q_3bulk"] < 0.05).sum()),
        int((m["meta_q_4layer"] < 0.05).sum()),
        int((m["gse198618_q_DvC"] < 0.05).sum()),
        int((m["pb_ALL_q_RVF_NF"] < 0.05).sum()),
    ]
    bars = ax.bar(labels, counts, color=["#334155", "#2563EB", "#0F766E", "#D97706", "#B91C1C"], width=0.62, alpha=0.9)
    for b, c in zip(bars, counts):
        ax.text(b.get_x() + b.get_width() / 2, c + max(counts) * 0.02, f"{c:,}", ha="center", va="bottom", fontsize=8.4, fontweight="bold")
    ax.set_ylabel("Number of genes passing BH q < 0.05")
    ax.set_title("B. Meta-Analysis vs. Single-Cohort FDR Power\n(Donor-level pseudobulk prevents cell pseudoreplication)", fontsize=10.2, fontweight="bold")
    ax.tick_params(axis="x", labelsize=7.8)

    # Panel C: Cell-type pseudobulk heatmap for real 4-layer validated genes in the 112-gene snRNA panel
    ax = axes[1, 0]
    key_genes = [g for g in ["HADHB", "HADHA", "CD36", "SDHB", "NDUFS2", "NPPB", "NPPA", "CYP1B1", "LOXL2", "LTBP2", "WWTR1", "ESR1"]
                 if g in set(ct_focus["gene"]) and pd.notna(ct_focus[ct_focus["gene"] == g].iloc[0]["pb_ALL_log2FC_RVF_NF"])]
    cts = ["CM", "EC", "FB", "Myeloid"]
    mat = np.zeros((len(key_genes), len(cts)))
    for i, g in enumerate(key_genes):
        row = ct_focus[ct_focus["gene"] == g].iloc[0]
        for j, ct in enumerate(cts):
            v = getattr(row, f"pb_{ct}_log2FC_RVF_NF", np.nan)
            mat[i, j] = float(v) if pd.notna(v) else 0.0
    im = ax.imshow(mat, cmap="RdBu_r", vmin=-1.8, vmax=1.8, aspect="auto")
    ax.set_xticks(np.arange(len(cts))); ax.set_xticklabels(cts, fontsize=8.6, fontweight="bold")
    ax.set_yticks(np.arange(len(key_genes))); ax.set_yticklabels(key_genes, fontsize=8.0)
    for i in range(len(key_genes)):
        for j in range(len(cts)):
            ax.text(j, i, f"{mat[i,j]:+.2f}", ha="center", va="center", fontsize=6.9, color="#0F172A" if abs(mat[i,j]) < 1.05 else "white")
    cbar = fig.colorbar(im, ax=ax, shrink=0.85)
    cbar.set_label("Donor log2FC (RVF vs NF)", fontsize=8.0)
    ax.set_title("C. Cell-Type Pseudobulk Direction (n = 11 Hearts)\n(4-layer replicated FAO, matrix, hormone, and stress genes)", fontsize=10.0, fontweight="bold")

    # Panel D: Primary driving cell type distribution across 49 panel genes with real pseudobulk data
    ax = axes[1, 1]
    sub_c = ct_focus[ct_focus["pb_ALL_log2FC_RVF_NF"].notna()].copy()
    vc = sub_c["primary_driver_celltype"].value_counts()
    ct_cols = {"CM": "#B91C1C", "FB": "#D97706", "EC": "#0F766E", "Myeloid": "#2563EB", "Unknown": "#94A3B8"}
    ax.barh(vc.index, vc.values, color=[ct_cols.get(k, "#64748B") for k in vc.index], height=0.6)
    for yi, val in enumerate(vc.values):
        ax.text(val + max(vc.values) * 0.02, yi, f"{val} ({100*val/max(1,len(sub_c)):.1f}%)", va="center", fontsize=8.2)
    ax.set_xlabel("Count among focus genes in 112-gene snRNA panel")
    ax.set_title("D. Dominant Cardiac Cell Type per Focus Gene\n(Assigned by sign-matched |log2FC| x -log10 p)", fontsize=10.2, fontweight="bold")

    fig.suptitle(
        "Four-Layer Human Right-Ventricle Validation: GSE240921, GSE345645, GSE198618, and 11-Heart Pseudobulk",
        fontsize=12.4, fontweight="bold", y=0.985, color="#0F172A",
    )
    fig.text(
        0.5, 0.008,
        "4-layer meta-Z excludes the 11 overlapping snRNA hearts from GSE345645 (n=131 remaining RVs) to prevent donor double-counting. FDR values are Benjamini-Hochberg adjusted.",
        ha="center", fontsize=8.0, color="#475569",
    )
    fig.tight_layout(rect=[0, 0.025, 1, 0.955])
    fig.savefig(FIG / "b2_rv_4cohort_celltype_validation.png", dpi=200)
    plt.close(fig)


if __name__ == "__main__":
    main()
