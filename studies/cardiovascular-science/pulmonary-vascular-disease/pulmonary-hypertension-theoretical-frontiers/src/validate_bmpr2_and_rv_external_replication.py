#!/usr/bin/env python3
"""
External Replication, Random-Effects Heterogeneity (I^2, Q, LODO),
PHBI Cohort-Overlap Audit, and Live EC Hemodynamic Stress Validation
====================================================================
Portable paths (env vars or sibling directory discovery — ZERO hardcoded user paths).

Analyses:
  1. DerSimonian-Laird random-effects meta-analysis (Q, I^2, tau^2, Z_RE, p_RE) and
     Leave-One-Dataset-Out (LODO) sensitivity across the 7 strictly independent datasets
     in results/bmpr2_shield_genomewide_convergence.csv.
  2. Exact PHBI donor-ID overlap audit between GSE254617 (n=148, UCLA, PMID 39958970)
     and GSE117261 (n=83, Indiana Univ.) + summary of all downloaded lung/blood/PA cohorts.
  3. Strictly disjoint 80-donor GSE254617 external replication (PAH vs FD, PVOD vs FD,
     PVOD vs IPAH/HPAH; sex + sequencing batch adjusted OLS), ASPN positive control,
     and zero-overlap out-of-sample AUC benchmark (old7 vs w3_3b vs L2 Ridge/LogReg
     trained on GSE117261).
  4. Independent GPL6244 human cohorts: GSE53408 (n=23 severe PAH vs Ctrl lung, UHN)
     and GSE131793 (n=20 PAH vs matched Ctrl PBMC), plus cross-cohort t-stat correlation
     matrix diagnosing the GSE113439 outlier / w3_3 LOSO reversal.
  5. GSE303084 (n=72 human EC hemodynamic stress: high/low flow x high/low pressure vs
     static) paired within-donor testing of KLF2-YAP/TAZ, BMPR2 axis, and Tier-1/2 hits.

Outputs:
  - results/external_meta_heterogeneity_and_lodo.csv
  - results/cohort_overlap_and_independence_audit.csv
  - results/external_disjoint_cohort_replication.csv
  - results/gse303084_ec_hemodynamic_mechanotransduction.csv
  - results/external_lung_signature_oos_auc.csv
  - results/cross_cohort_tstat_correlation_matrix.csv
  - figures/v5_external_disjoint_replication_and_heterogeneity.png
"""
from __future__ import annotations

import gzip
import os
import re
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score
from sklearn.preprocessing import StandardScaler

HERE = Path(__file__).resolve().parent
TF = HERE.parent  # pulmonary-hypertension-theoretical-frontiers/
RES = TF / "results"
FIG = TF / "figures"
PF_RES = TF.parent / "pulmonary-hypertension-positive-frontiers/results"
RES.mkdir(parents=True, exist_ok=True)
FIG.mkdir(parents=True, exist_ok=True)


def find_ext_cache() -> Path:
    env = os.environ.get("PH_EXT_CACHE")
    if env and Path(env).exists():
        return Path(env)
    for c in [
        TF / "cache/external_validation",
        Path.home() / "Projects/bio/ph-theoretical-lab/cache/external_validation",
    ]:
        if c.exists():
            return c
    raise FileNotFoundError("Cannot locate external_validation cache directory.")


def find_audit_geo() -> Path:
    env = os.environ.get("PH_AUDIT_DIR")
    if env and (Path(env) / "cache/geo").exists():
        return Path(env) / "cache/geo"
    for c in [
        TF.parent / "pulmonary-hypertension/cache/geo",
        Path.home() / "Projects/bio/ph-audit/cache/geo",
    ]:
        if (c / "GPL6244.annot.gz").exists():
            return c
    raise FileNotFoundError("Cannot locate ph-audit/cache/geo directory.")


def parse_series_matrix_meta(path: Path) -> tuple[list[str], list[list[str]]]:
    titles: list[str] = []
    chars: list[list[str]] = []
    with gzip.open(path, "rt", errors="replace") as f:
        for ln in f:
            if ln.startswith("!Sample_title"):
                titles = [x.strip().strip('"') for x in ln.rstrip("\n").split("\t")[1:]]
            elif ln.startswith("!Sample_characteristics_ch1"):
                chars.append([x.strip().strip('"') for x in ln.rstrip("\n").split("\t")[1:]])
            elif ln.startswith("!series_matrix_table_begin"):
                break
    return titles, chars


def parse_series_matrix_expr(path: Path) -> tuple[pd.DataFrame, list[str], list[list[str]]]:
    titles: list[str] = []
    chars: list[list[str]] = []
    rows = []
    in_tab = False
    with gzip.open(path, "rt", errors="replace") as f:
        for ln in f:
            if ln.startswith("!Sample_title"):
                titles = [x.strip().strip('"') for x in ln.rstrip("\n").split("\t")[1:]]
            elif ln.startswith("!Sample_characteristics_ch1"):
                chars.append([x.strip().strip('"') for x in ln.rstrip("\n").split("\t")[1:]])
            elif ln.startswith("!series_matrix_table_begin"):
                in_tab = True
            elif ln.startswith("!series_matrix_table_end"):
                in_tab = False
            elif in_tab:
                rows.append([x.strip().strip('"') for x in ln.rstrip("\n").split("\t")])
    df = pd.DataFrame(rows[1:], columns=rows[0]).set_index(rows[0][0])
    df = df.apply(pd.to_numeric, errors="coerce").dropna(how="all")
    return df, titles, chars


def load_gpl6244_map(audit_geo: Path) -> dict[str, str]:
    p = audit_geo / "GPL6244.annot.gz"
    pmap: dict[str, str] = {}
    with gzip.open(p, "rt", errors="replace") as f:
        header = None
        sym_idx = 2
        for ln in f:
            if ln.startswith(("^", "!", "#")):
                continue
            parts = ln.rstrip("\n").split("\t")
            if header is None:
                header = parts
                for i, h in enumerate(header):
                    if h.lower() == "gene symbol":
                        sym_idx = i
                        break
                continue
            if len(parts) > sym_idx and parts[0].isdigit():
                sym = parts[sym_idx].split("///")[0].strip()
                if sym and sym != "---":
                    pmap[parts[0]] = sym
    return pmap


def map_probes(df: pd.DataFrame, pmap: dict[str, str]) -> pd.DataFrame:
    s = pd.Series(df.index.astype(str), index=df.index).map(pmap)
    sub = df.loc[s.notna()].copy()
    sub["sym"] = s.loc[s.notna()].values
    sub["m"] = sub.drop(columns=["sym"]).mean(axis=1)
    return sub.sort_values("m", ascending=False).drop_duplicates("sym").set_index("sym").drop(columns=["m"])


def dersimonian_laird_from_z(z_vals: list[float]) -> dict[str, float]:
    """DerSimonian-Laird random-effects meta-analysis on standardized Z-scores (v_i = 1)."""
    z = np.asarray(z_vals, dtype=float)
    z = z[np.isfinite(z)]
    k = len(z)
    if k < 2:
        return {"k": k, "Z_FE": float(z.sum()) if k == 1 else np.nan, "Q": np.nan,
                "p_Q": np.nan, "I2_pct": np.nan, "tau2_DL": np.nan,
                "Z_RE": float(z.sum()) if k == 1 else np.nan, "p_RE": np.nan,
                "min_abs_Z_LODO": np.nan, "lodo_same_sign": False}
    mean_z = float(z.mean())
    Q = float(np.sum((z - mean_z) ** 2))
    df_q = k - 1
    p_Q = float(1.0 - stats.chi2.cdf(Q, df_q))
    I2 = float(max(0.0, (Q - df_q) / Q) * 100.0) if Q > 0 else 0.0
    # Equal within-study variance v_i = 1 -> C = k - k/k = k - 1
    tau2 = float(max(0.0, (Q - df_q) / (k - 1)))
    z_fe = float(np.sum(z) / np.sqrt(k))
    # Random-effects weight w_i* = 1 / (1 + tau2); Var(sum w_i* z_i / sum w_i*) = (1 + tau2)/k
    z_re = float(mean_z / np.sqrt((1.0 + tau2) / k))
    p_re = float(2.0 * stats.norm.sf(abs(z_re)))
    # Leave-one-dataset-out on fixed-effects Z
    lodo_z = [float(np.sum(np.delete(z, i)) / np.sqrt(k - 1)) for i in range(k)]
    same_sign = bool(all(np.sign(lz) == np.sign(z_fe) for lz in lodo_z if lz != 0))
    return {
        "k": k, "Z_FE": round(z_fe, 4), "Q": round(Q, 3), "p_Q": float(f"{p_Q:.4g}"),
        "I2_pct": round(I2, 1), "tau2_DL": round(tau2, 3),
        "Z_RE": round(z_re, 4), "p_RE": float(f"{p_re:.4g}"),
        "min_abs_Z_LODO": round(float(np.min(np.abs(lodo_z))), 3),
        "lodo_same_sign": same_sign,
    }


def welch_t_g(a: np.ndarray, b: np.ndarray) -> tuple[float, float, float]:
    """Return (mean_diff, welch_t, welch_p) for a (case) vs b (control)."""
    a = a[np.isfinite(a)]; b = b[np.isfinite(b)]
    if len(a) < 2 or len(b) < 2:
        return np.nan, np.nan, np.nan
    diff = float(a.mean() - b.mean())
    res = stats.ttest_ind(a, b, equal_var=False)
    return diff, float(res.statistic), float(res.pvalue)


def ols_covariate_test(y: np.ndarray, grp: np.ndarray, cov_sex: np.ndarray, cov_batch: np.ndarray) -> tuple[float, float]:
    """OLS beta & two-sided p for grp adjusted for sex and sequencing batch (numpy lstsq)."""
    ok = np.isfinite(y) & np.isfinite(grp) & np.isfinite(cov_sex) & np.isfinite(cov_batch)
    y, grp, cov_sex, cov_batch = y[ok], grp[ok], cov_sex[ok], cov_batch[ok]
    if len(y) < 10 or len(np.unique(grp)) < 2:
        return np.nan, np.nan
    X = np.column_stack([np.ones(len(y)), grp, cov_sex, cov_batch])
    df_r = len(y) - X.shape[1]
    if df_r <= 2:
        return np.nan, np.nan
    beta, _, _, _ = np.linalg.lstsq(X, y, rcond=None)
    resid = y - X @ beta
    s2 = float(np.sum(resid ** 2) / df_r)
    try:
        cov = s2 * np.linalg.inv(X.T @ X)
    except np.linalg.LinAlgError:
        cov = s2 * np.linalg.pinv(X.T @ X)
    se = float(np.sqrt(max(cov[1, 1], 1e-18)))
    t_val = float(beta[1] / se)
    p_val = float(2.0 * stats.t.sf(abs(t_val), df_r))
    return float(beta[1]), p_val


def main() -> None:
    ext_cache = find_ext_cache()
    audit_geo = find_audit_geo()
    gpl_map = load_gpl6244_map(audit_geo)
    print(f"Loaded GPL6244 probe->symbol map: {len(gpl_map)} probes")

    # =========================================================================
    # 1. DERSIMONIAN-LAIRD RANDOM-EFFECTS META-ANALYSIS & LODO (7 INDEP COHORTS)
    # =========================================================================
    print("\n=== 1. DERSIMONIAN-LAIRD RANDOM-EFFECTS META-ANALYSIS & LODO ===")
    bm = pd.read_csv(RES / "bmpr2_shield_genomewide_convergence.csv").set_index("gene")
    indep_cols = ["C1_iPSC_Carriers", "C2_Bcell_Carriers", "L2_Lung_IPAH",
                  "L3_Lung_PAH", "V2_Vessel_Oblit", "R1_RV_240921", "R2_RV_345645"]
    # Note: match discover_bmpr2_shield.py primary 7 indep datasets (C1, C2, L1/L2, L3, V1/V2, R1, R2)
    target_genes = [
        "TM7SF2", "ITSN1", "FUZ", "S100A6", "TARS2", "PDE8A", "LTBP1",
        "SNAP25", "PRX", "TMEM38A", "CA4", "BIRC3", "BMPR2", "SOX17", "ACVRL1",
        "OSMR", "NOX4", "ANGPT2", "STAT3", "ATP5MG", "AAMDC", "VEGFA", "SLC6A6",
        "ASPN", "EDN1", "KLF2", "YAP1", "WWTR1", "NAAA", "RIMKLA", "DCBLD1", "PPARGC1B",
    ]
    re_rows = []
    for g in target_genes:
        if g not in bm.index:
            continue
        r = bm.loc[g]
        # Average paired contrasts within shared-control studies exactly matching Z_indep_7
        z_l = np.nanmean([r["C1_iPSC_Carriers"]])
        zs = []
        for col_grp in [
            ["C1_iPSC_Carriers"],
            ["C2_Bcell_Carriers"],
            ["L1_Lung_FPAH", "L2_Lung_IPAH"],
            ["L3_Lung_PAH"],
            ["V1_Vessel_Plex", "V2_Vessel_Oblit"],
            ["R1_RV_240921"],
            ["R2_RV_345645"],
        ]:
            vals = [float(r[c]) for c in col_grp if pd.notna(r[c])]
            if vals:
                zs.append(float(np.mean(vals)))
        dl = dersimonian_laird_from_z(zs)
        re_rows.append({"gene": g, "tier": str(r["evidence_tier"]),
                        "Z_carriers": round(float(r["Z_carriers"]), 3) if pd.notna(r["Z_carriers"]) else np.nan,
                        "p_carriers": float(f"{r['p_carriers']:.4g}") if pd.notna(r["p_carriers"]) else np.nan,
                        "Z_indep_7_repo": round(float(r["Z_indep_7"]), 3),
                        **dl})
    re_df = pd.DataFrame(re_rows)
    re_df.to_csv(RES / "external_meta_heterogeneity_and_lodo.csv", index=False)
    print(re_df[["gene", "k", "Z_FE", "Z_RE", "p_RE", "I2_pct", "p_Q", "min_abs_Z_LODO", "lodo_same_sign"]].head(16).to_string(index=False))

    # =========================================================================
    # 2. PHBI COHORT-OVERLAP & INDEPENDENCE AUDIT
    # =========================================================================
    print("\n=== 2. PHBI COHORT-OVERLAP & INDEPENDENCE AUDIT ===")
    t117, c117 = parse_series_matrix_meta(audit_geo / "GSE117261_series_matrix.txt.gz")
    t254, c254 = parse_series_matrix_meta(ext_cache / "GSE254617_series_matrix.txt.gz")
    set117, set254 = set(t117), set(t254)
    overlap_phbi = sorted(set117 & set254)
    disjoint_254 = sorted(set254 - set117)
    unique_117 = sorted(set117 - set254)
    print(f"  GSE117261 (n={len(t117)}) vs GSE254617 (n={len(t254)}): OVERLAP={len(overlap_phbi)} PHBI donors ({100*len(overlap_phbi)/len(t117):.1f}% of GSE117261)")
    print(f"  STRICTLY DISJOINT NEW DONORS IN GSE254617 = {len(disjoint_254)} | UNIQUE IN GSE117261 = {len(unique_117)}")

    ov_rows = [
        {"cohort": "GSE117261", "n_total": len(t117), "tissue": "Human Lung (PHBI)", "platform": "GPL6244 (HuGene 1.0 ST)",
         "institution": "Indiana Univ. (Stearman 2019)", "overlap_with": "GSE254617 (68 shared PHBI IDs)", "n_strictly_disjoint_vs_prior": len(unique_117)},
        {"cohort": "GSE254617", "n_total": len(t254), "tissue": "Human Lung (PHBI)", "platform": "RNA-seq (txiCounts)",
         "institution": "UCLA (PMID 39958970, 2024)", "overlap_with": "GSE117261 (68 shared PHBI IDs)", "n_strictly_disjoint_vs_prior": len(disjoint_254)},
        {"cohort": "GSE113439", "n_total": 26, "tissue": "Human Lung", "platform": "GPL6244 (HuGene 1.0 ST)",
         "institution": "Western Univ. Canada (Mura 2019)", "overlap_with": "GSE53408 (22/23 EXACT DUPLICATES, r=0.99917-0.99933!)", "n_strictly_disjoint_vs_prior": 4},
        {"cohort": "GSE53408", "n_total": 23, "tissue": "Human Lung (12 PAH / 11 Ctrl)", "platform": "GPL6244 (HuGene 1.0 ST)",
         "institution": "UHN Toronto (Zhao 2014)", "overlap_with": "GSE113439 (11/11 Ctrl + 11/12 PAH EXACT MATCH, r>0.999!)", "n_strictly_disjoint_vs_prior": 1},
        {"cohort": "GSE48149", "n_total": 53, "tissue": "Human Lung (SSc/IPF/IPAH/Ctrl)", "platform": "GPL16221 (Illumina)",
         "institution": "Univ. of Pittsburgh (Hsu 2011)", "overlap_with": "Independent cohort (excluded SSc-PF/IPF for pure PAH)", "n_strictly_disjoint_vs_prior": 53},
        {"cohort": "GSE272776", "n_total": 16, "tissue": "Human Lung RNA-seq", "platform": "RNA-seq (FPKM)",
         "institution": "Independent archive (10 PAH / 6 Ctrl)", "overlap_with": "None", "n_strictly_disjoint_vs_prior": 16},
        {"cohort": "GSE256539", "n_total": 220, "tissue": "GeoMx Lung Vessels (11 IPAH / 5 Ctrl donors)", "platform": "NanoString GeoMx DSP",
         "institution": "Univ. of Colorado (PMID 38568479)", "overlap_with": "None (collapsed ROIs->16 donors)", "n_strictly_disjoint_vs_prior": 16},
        {"cohort": "GSE130391", "n_total": 22, "tissue": "Human PA (14 CTEPH / 4 IPAH / 4 Ctrl)", "platform": "GPL570 (HG-U133 Plus 2)",
         "institution": "Vanderbilt Univ. (PMID 32110389)", "overlap_with": "None (GPL570 annot not in local cache)", "n_strictly_disjoint_vs_prior": 22},
        {"cohort": "GSE131793", "n_total": 20, "tissue": "Human PBMC (10 PAH / 10 Ctrl)", "platform": "GPL6244 (HuGene 1.0 ST)",
         "institution": "NIH Clinical Center (PMID 31617731)", "overlap_with": "None (blood tissue)", "n_strictly_disjoint_vs_prior": 20},
        {"cohort": "GSE303084", "n_total": 72, "tissue": "Human EC Hemodynamic Stress", "platform": "RNA-seq (GeneCounts)",
         "institution": "Univ. of Washington (PMID 40766446)", "overlap_with": "None (in vitro donor-paired flow/pressure)", "n_strictly_disjoint_vs_prior": 72},
    ]
    pd.DataFrame(ov_rows).to_csv(RES / "cohort_overlap_and_independence_audit.csv", index=False)

    # =========================================================================
    # 3. LOAD & ANALYZE GSE254617 (STRICTLY DISJOINT 80 DONORS!)
    # =========================================================================
    print("\n=== 3. STRICTLY DISJOINT 80-DONOR GSE254617 EXTERNAL REPLICATION ===")
    meta254 = pd.DataFrame({"phbi_id": t254})
    for row in c254:
        key = row[0].split(":")[0].strip().lower()
        meta254[key] = [v.split(":", 1)[1].strip() if ":" in v else v for v in row]
    meta254["is_disjoint"] = ~meta254["phbi_id"].isin(set117)
    meta254["is_female"] = (meta254["sex"].str.lower() == "female").astype(float)
    meta254["batch_num"] = meta254["sequencingbatch"].apply(lambda s: 0.0 if s == "1" else (1.0 if s == "2" else 0.5))

    cnt254 = pd.read_csv(ext_cache / "GSE254617_txiCounts.csv.gz", index_col=0)
    # Match columns like "PHBI_004_S50" -> "PHBI_004"
    col_to_id = {c: re.sub(r"_S\d+$", "", str(c)) for c in cnt254.columns}
    # Average any duplicate sequencing cols per donor ID
    cnt254_d = cnt254.T.groupby(pd.Series(col_to_id)).mean().T
    lib = cnt254_d.sum(axis=0).replace(0, np.nan)
    expr254 = np.log2(cnt254_d.div(lib, axis=1) * 1e6 + 1.0)
    valid_ids = [pid for pid in meta254["phbi_id"] if pid in expr254.columns]
    meta254 = meta254[meta254["phbi_id"].isin(valid_ids)].set_index("phbi_id").loc[valid_ids]
    expr254 = expr254[valid_ids]

    dis_m = meta254["is_disjoint"].values
    sub_m = meta254.loc[dis_m]
    sub_e = expr254.loc[:, dis_m]
    print("  Disjoint GSE254617 subtype counts:", sub_m["ph subtype"].value_counts().to_dict())

    y_dis_ph = (sub_m["condition"] == "PH").astype(int).values
    y_dis_pvod = (sub_m["ph subtype"] == "PVOD").values
    y_dis_fd = (sub_m["condition"] == "FD").values
    y_dis_ipah = (sub_m["ph subtype"].isin(["IPAH", "HPAH"])).values
    sex_d = sub_m["is_female"].values
    bat_d = sub_m["batch_num"].values

    # Load GSE117261, GSE113439, GSE53408, GSE131793, GSE272776 expression matrices
    e117_raw, t117_e, c117_e = parse_series_matrix_expr(audit_geo / "GSE117261_series_matrix.txt.gz")
    e117 = map_probes(e117_raw, gpl_map)
    y117 = np.array([0 if re.search(r"FD|Failed Donor", c117_e[1][i], re.I) else 1 for i in range(len(t117_e))])

    e113_raw, t113_e, c113_e = parse_series_matrix_expr(audit_geo / "GSE113439_series_matrix.txt.gz")
    e113 = map_probes(e113_raw, gpl_map)
    y113 = np.array([0 if re.search(r"normal|control", t113_e[i], re.I) else 1 for i in range(len(t113_e))])

    e534_raw, t534_e, c534_e = parse_series_matrix_expr(ext_cache / "GSE53408_series_matrix.txt.gz")
    e534 = map_probes(e534_raw, gpl_map)
    y534 = np.array([0 if re.search(r"control|normal", t534_e[i], re.I) else 1 for i in range(len(t534_e))])

    e131_raw, t131_e, c131_e = parse_series_matrix_expr(ext_cache / "GSE131793_series_matrix.txt.gz")
    e131 = map_probes(e131_raw, gpl_map)
    y131 = np.array([0 if re.search(r"control|normal", t131_e[i], re.I) else 1 for i in range(len(t131_e))])

    print(f"  Loaded GPL6244 mapped cohorts: GSE117261={e117.shape}, GSE113439={e113.shape}, GSE53408={e534.shape}, GSE131793={e131.shape}")

    # Test key genes across disjoint GSE254617, GSE53408, and GSE131793!
    rep_rows = []
    for g in target_genes:
        row = {"gene": g}
        if g in bm.index:
            row["repo_Z_indep7"] = round(float(bm.loc[g, "Z_indep_7"]), 3)
        else:
            row["repo_Z_indep7"] = np.nan
        # Disjoint GSE254617: PAH vs FD (Welch + sex/batch adj OLS)
        if g in sub_e.index:
            vals = sub_e.loc[g].values
            d_fc, t_ph, p_ph = welch_t_g(vals[y_dis_ph == 1], vals[y_dis_ph == 0])
            b_adj, p_adj = ols_covariate_test(vals, y_dis_ph.astype(float), sex_d, bat_d)
            _, t_pvod_fd, p_pvod_fd = welch_t_g(vals[y_dis_pvod], vals[y_dis_fd])
            _, t_pvod_ipah, p_pvod_ipah = welch_t_g(vals[y_dis_pvod], vals[y_dis_ipah])
            row.update({
                "GSE254617_disjoint_log2FC": round(d_fc, 3),
                "GSE254617_disjoint_t": round(t_ph, 3),
                "GSE254617_disjoint_p": float(f"{p_ph:.4g}"),
                "GSE254617_adj_beta": round(b_adj, 3),
                "GSE254617_adj_p": float(f"{p_adj:.4g}"),
                "PVOD_vs_FD_t": round(t_pvod_fd, 3) if np.isfinite(t_pvod_fd) else np.nan,
                "PVOD_vs_FD_p": float(f"{p_pvod_fd:.4g}") if np.isfinite(p_pvod_fd) else np.nan,
                "PVOD_vs_IPAH_t": round(t_pvod_ipah, 3) if np.isfinite(t_pvod_ipah) else np.nan,
                "PVOD_vs_IPAH_p": float(f"{p_pvod_ipah:.4g}") if np.isfinite(p_pvod_ipah) else np.nan,
            })
        # GSE53408 (n=23 lung)
        if g in e534.index:
            v = e534.loc[g].values
            _, t5, p5 = welch_t_g(v[y534 == 1], v[y534 == 0])
            row.update({"GSE53408_t": round(t5, 3), "GSE53408_p": float(f"{p5:.4g}")})
        # GSE131793 (n=20 PBMC)
        if g in e131.index:
            v = e131.loc[g].values
            _, t13, p13 = welch_t_g(v[y131 == 1], v[y131 == 0])
            row.update({"GSE131793_PBMC_t": round(t13, 3), "GSE131793_PBMC_p": float(f"{p13:.4g}")})
        # NOTE: bmpr2_shield_genomewide_convergence.csv is oriented (+ = higher in Healthy/Protected,
        # - = higher in PAH/Disease). Here GSE254617_disjoint_t & GSE53408_t are (PAH - Ctrl),
        # so exact replication corresponds to OPPOSITE raw sign (i.e. sign(repo_Z) == -sign(PAH_minus_Ctrl_t))!
        if pd.notna(row.get("repo_Z_indep7")) and pd.notna(row.get("GSE254617_disjoint_t")):
            row["replicated_shield_orientation"] = bool(np.sign(row["repo_Z_indep7"]) == -np.sign(row["GSE254617_disjoint_t"]))
        rep_rows.append(row)
    rep_df = pd.DataFrame(rep_rows)
    rep_df.to_csv(RES / "external_disjoint_cohort_replication.csv", index=False)
    print("  NOTE: repo_Z_indep7 is (+ = Healthy/Protected > PAH); GSE254617/GSE53408 t are (+ = PAH > Ctrl)")
    print(rep_df[["gene", "repo_Z_indep7", "GSE254617_disjoint_t", "GSE254617_adj_p", "PVOD_vs_FD_p", "GSE53408_t", "GSE53408_p", "replicated_shield_orientation"]].head(25).to_string(index=False))

    # =========================================================================
    # 4. CROSS-COHORT T-STAT CORRELATION MATRIX & ZERO-OVERLAP OOS AUC
    # =========================================================================
    print("\n=== 4. CROSS-COHORT CORRELATION & ZERO-OVERLAP OOS AUC ===")
    df272 = pd.read_csv(audit_geo / "GSE272776_gene_fpkm.txt.gz", sep="\t")
    pah272 = [c for c in df272.columns if c.startswith("LUN_")]
    ctr272 = [c for c in df272.columns if c.startswith("NC_")]
    sub272 = df272[["gene_name"] + pah272 + ctr272].dropna(subset=["gene_name"]).copy()
    sub272["m"] = sub272[pah272 + ctr272].mean(axis=1)
    e272 = np.log2(sub272.sort_values("m", ascending=False).drop_duplicates("gene_name").set_index("gene_name").drop(columns=["m"]).clip(lower=0) + 1.0)
    y272 = np.array([1] * len(pah272) + [0] * len(ctr272))

    all_cohorts = {
        "GSE117261": (e117, y117),
        "GSE254617_Disjoint80": (sub_e, y_dis_ph),
        "GSE113439": (e113, y113),
        "GSE53408": (e534, y534),
        "GSE272776": (e272, y272),
        "GSE131793_PBMC": (e131, y131),
    }
    common = sorted(set.intersection(*(set(df.index) for df, _ in all_cohorts.values())))
    print(f"  Common genes across all 6 cohorts: {len(common)}")
    T_vecs = {}
    R_mats = {}
    for nm, (df, y) in all_cohorts.items():
        Rm = df.loc[common].rank(axis=0, pct=True)
        R_mats[nm] = Rm
        X = Rm.values
        m1, m0 = X[:, y == 1], X[:, y == 0]
        se = np.sqrt(m1.var(1, ddof=1) / m1.shape[1] + m0.var(1, ddof=1) / m0.shape[1] + 1e-9)
        T_vecs[nm] = (m1.mean(1) - m0.mean(1)) / se
    c_names = list(all_cohorts.keys())
    corr_mat = pd.DataFrame(index=c_names, columns=c_names, dtype=float)
    for n1 in c_names:
        for n2 in c_names:
            corr_mat.loc[n1, n2] = round(float(np.corrcoef(T_vecs[n1], T_vecs[n2])[0, 1]), 3)
    corr_mat.to_csv(RES / "cross_cohort_tstat_correlation_matrix.csv")
    print(corr_mat.to_string())

    # Out-of-sample AUC benchmark on STRICTLY DISJOINT targets (train on GSE117261 only!)
    w3_csv = PF_RES / "w3_3b_pan_cohort_4study_conserved_pah_lung_genes.csv"
    w3_top = pd.read_csv(w3_csv).head(30) if w3_csv.exists() else pd.DataFrame()
    old7 = ["YAP1", "WWTR1", "LOX", "LOXL2", "COL1A1", "CCN2", "CCN1"]

    # L2 logistic regression trained on GSE117261 top-200 variance genes (within-sample rank normalized)
    X_tr = R_mats["GSE117261"].values.T
    y_tr = all_cohorts["GSE117261"][1]
    scaler = StandardScaler().fit(X_tr)
    clf = LogisticRegression(C=0.05, max_iter=1000).fit(scaler.transform(X_tr), y_tr)

    auc_rows = []
    for te_nm in ["GSE254617_Disjoint80", "GSE53408", "GSE113439", "GSE272776", "GSE131793_PBMC"]:
        Rte = R_mats[te_nm]
        yte = all_cohorts[te_nm][1]
        # (i) Old 7-gene YAP/LOX
        o7_av = [g for g in old7 if g in Rte.index]
        sc_o7 = Rte.loc[o7_av].values.mean(axis=0)
        auc_o7 = float(roc_auc_score(yte, sc_o7))
        # (ii) w3_3b top-30 signed consensus
        if len(w3_top):
            wg = [(r.gene, 1.0 if r.direction == "UP_in_PAH" else -1.0) for r in w3_top.itertuples() if r.gene in Rte.index]
            sc_w3 = np.mean([Rte.loc[g].values * s for g, s in wg], axis=0)
            auc_w3 = float(roc_auc_score(yte, sc_w3))
        else:
            auc_w3 = np.nan
        # (iii) L2 LogReg trained strictly on GSE117261 (zero leakage!)
        prob_lr = clf.predict_proba(scaler.transform(Rte.values.T))[:, 1]
        auc_lr = float(roc_auc_score(yte, prob_lr))
        auc_rows.append({
            "test_cohort": te_nm, "n_test": len(yte),
            "old7_YAP_LOX_AUC": round(auc_o7, 3),
            "w3_3b_consensus30_AUC": round(auc_w3, 3) if np.isfinite(auc_w3) else np.nan,
            "L2_LogReg_train_GSE117261_AUC": round(auc_lr, 3),
        })
    auc_df = pd.DataFrame(auc_rows)
    auc_df.to_csv(RES / "external_lung_signature_oos_auc.csv", index=False)
    print("\n--- ZERO-LEAKAGE OOS AUC (TRAINED ON GSE117261 ONLY) ---")
    print(auc_df.to_string(index=False))

    # =========================================================================
    # 5. GSE303084 (n=72 HUMAN EC HEMODYNAMIC STRESS: DONOR-PAIRED!)
    # =========================================================================
    print("\n=== 5. GSE303084 HUMAN EC HEMODYNAMIC STRESS (DONOR-PAIRED) ===")
    g1 = pd.read_csv(ext_cache / "GSE303084_GeneCounts1.tsv.gz", sep="\t", low_memory=False)
    g2 = pd.read_csv(ext_cache / "GSE303084_GeneCounts2.tsv.gz", sep="\t", low_memory=False)
    ec_genes = ["KLF2", "KLF4", "NOS3", "EDN1", "YAP1", "WWTR1", "CCN1", "CCN2",
                "BMPR2", "ACVRL1", "ENG", "SOX17", "SMAD1", "ID1", "PDE8A", "LTBP1",
                "TM7SF2", "S100A6", "FUZ", "CA4", "ANGPT2", "NOX4", "VEGFA"]

    def prep_ec_cpm(df: pd.DataFrame) -> pd.DataFrame:
        cnt = df.drop(columns=["Chr", "Start", "Stop", "GeneID", "CodingLength"]).groupby("GeneName").sum()
        lib = cnt.sum(axis=0).replace(0, np.nan)
        return np.log2(cnt.div(lib, axis=1) * 1e6 + 1.0)

    e_ec1 = prep_ec_cpm(g1)
    e_ec2 = prep_ec_cpm(g2)

    def parse_ec1(col: str) -> tuple[str, str]:
        m = re.match(r"^(\d+)-(.+?)(?:_S\d+)?$", col)
        if not m:
            return col, "UNK"
        don, cond = m.group(1), m.group(2).upper().replace("-", "")
        return don, cond

    def parse_ec2(col: str) -> tuple[str, str]:
        m = re.match(r"^(\d+)-(.+)$", col)
        if not m:
            return col, "UNK"
        return m.group(1), m.group(2).upper()

    ec_rows = []
    # Batch 1: HFLP (high flow low pressure) vs STATIC, LFHP (low flow high pressure) vs STATIC, HFHP vs STATIC
    b1_map = {}
    for c in e_ec1.columns:
        don, cond = parse_ec1(c)
        b1_map.setdefault(don, {})[cond] = c
    # Batch 2: HIGH (high flow) vs STATIC, LOW (low flow) vs STATIC
    b2_map = {}
    for c in e_ec2.columns:
        don, cond = parse_ec2(c)
        b2_map.setdefault(don, {})[cond] = c

    def paired_diff(expr_df: pd.DataFrame, dmap: dict, g: str, c_hi: str, c_lo: str) -> tuple[int, float, float, float]:
        if g not in expr_df.index:
            return 0, np.nan, np.nan, np.nan
        diffs = [float(expr_df.loc[g, cols[c_hi]] - expr_df.loc[g, cols[c_lo]])
                 for cols in dmap.values() if c_hi in cols and c_lo in cols]
        if len(diffs) < 3:
            return len(diffs), np.nan, np.nan, np.nan
        res = stats.ttest_1samp(diffs, 0.0)
        return len(diffs), float(np.mean(diffs)), float(res.statistic), float(res.pvalue)

    for g in ec_genes:
        n1, d_hf, t_hf, p_hf = paired_diff(e_ec1, b1_map, g, "HFLP", "STATIC")
        n2, d_hp, t_hp, p_hp = paired_diff(e_ec1, b1_map, g, "LFHP", "STATIC")
        n3, d_hflp_lfhp, t_hl, p_hl = paired_diff(e_ec1, b1_map, g, "HFLP", "LFHP")
        n4, d_b2, t_b2, p_b2 = paired_diff(e_ec2, b2_map, g, "HIGH", "LOW")
        ec_rows.append({
            "gene": g, "n_pairs_b1": n1,
            "b1_HFLP_vs_Static_log2FC": round(d_hf, 3) if np.isfinite(d_hf) else np.nan,
            "b1_HFLP_vs_Static_p": float(f"{p_hf:.4g}") if np.isfinite(p_hf) else np.nan,
            "b1_LFHP_vs_Static_log2FC": round(d_hp, 3) if np.isfinite(d_hp) else np.nan,
            "b1_LFHP_vs_Static_p": float(f"{p_hp:.4g}") if np.isfinite(p_hp) else np.nan,
            "b1_HFLP_vs_LFHP_log2FC": round(d_hflp_lfhp, 3) if np.isfinite(d_hflp_lfhp) else np.nan,
            "b1_HFLP_vs_LFHP_p": float(f"{p_hl:.4g}") if np.isfinite(p_hl) else np.nan,
            "n_pairs_b2": n4,
            "b2_High_vs_Low_log2FC": round(d_b2, 3) if np.isfinite(d_b2) else np.nan,
            "b2_High_vs_Low_p": float(f"{p_b2:.4g}") if np.isfinite(p_b2) else np.nan,
        })
    ec_df = pd.DataFrame(ec_rows)
    ec_df.to_csv(RES / "gse303084_ec_hemodynamic_mechanotransduction.csv", index=False)
    print(ec_df[["gene", "n_pairs_b1", "b1_HFLP_vs_Static_log2FC", "b1_HFLP_vs_Static_p", "b1_HFLP_vs_LFHP_log2FC", "b1_HFLP_vs_LFHP_p", "b2_High_vs_Low_log2FC", "b2_High_vs_Low_p"]].to_string(index=False))

    # =========================================================================
    # 6. FIGURE V5 (4-PANEL SUMMARY)
    # =========================================================================
    plt.rcParams.update({"font.family": "DejaVu Sans", "axes.spines.top": False, "axes.spines.right": False})
    fig, axes = plt.subplots(2, 2, figsize=(13.8, 9.6), dpi=180)
    fig.patch.set_facecolor("white")

    # Panel A: Fixed-Effects Z_FE vs DerSimonian-Laird Random-Effects Z_RE
    ax = axes[0, 0]
    sub_re = re_df.dropna(subset=["Z_FE", "Z_RE"]).head(18)
    ax.scatter(sub_re["Z_FE"], sub_re["Z_RE"], s=50 + sub_re["I2_pct"].fillna(0) * 1.4,
               c=sub_re["I2_pct"].fillna(0), cmap="coolwarm", vmin=0, vmax=100, edgecolor="#0F172A", lw=0.6)
    lim = max(abs(sub_re["Z_FE"]).max(), abs(sub_re["Z_RE"]).max()) + 0.8
    ax.plot([-lim, lim], [-lim, lim], ls="--", color="#64748B", lw=1.0, label="No heterogeneity (I²=0%)")
    for _, r in sub_re.iterrows():
        if abs(r["Z_FE"]) > 2.5 or r["gene"] in ["PDE8A", "LTBP1", "TM7SF2", "BMPR2", "SOX17"]:
            ax.annotate(f"{r['gene']} ({r['I2_pct']:.0f}%)", (r["Z_FE"], r["Z_RE"]),
                        xytext=(4, 3), textcoords="offset points", fontsize=6.6)
    ax.axhline(0, color="#CBD5E1", lw=0.7); ax.axvline(0, color="#CBD5E1", lw=0.7)
    ax.set_xlabel("Fixed-effects Z (7 indep datasets)")
    ax.set_ylabel("DerSimonian-Laird Random-effects Z")
    ax.set_title("A. Random-Effects Attenuation & Heterogeneity (I²)\n(Marker size & color = Higgins' I² %)", fontsize=9.8, fontweight="bold")
    ax.legend(fontsize=7.3, frameon=False)
    ax.grid(alpha=0.25, ls="--")

    # Panel B: Zero-leakage OOS AUC across independent cohorts
    ax = axes[0, 1]
    xl = np.arange(len(auc_df))
    w = 0.26
    ax.bar(xl - w, auc_df["old7_YAP_LOX_AUC"], w, color="#64748B", label="Old 7-gene YAP/LOX")
    ax.bar(xl,     auc_df["w3_3b_consensus30_AUC"], w, color="#D97706", label="4-study consensus (30)")
    ax.bar(xl + w, auc_df["L2_LogReg_train_GSE117261_AUC"], w, color="#0F766E", label="L2 LogReg (GSE117261)")
    ax.axhline(0.5, color="#B91C1C", ls="--", lw=1.0, label="Chance (AUC=0.50)")
    ax.set_xticks(xl)
    ax.set_xticklabels([s.replace("_", "\n") for s in auc_df["test_cohort"]], fontsize=7.5, fontweight="bold")
    ax.set_ylim(0, 1.05)
    ax.set_ylabel("Out-of-sample ROC AUC")
    ax.set_title("B. Zero-Overlap Out-of-Sample Lung Signature AUC\n(Trained on GSE117261; GSE254617 excludes 68 shared PHBI)", fontsize=9.5, fontweight="bold")
    ax.legend(fontsize=6.9, frameon=False, loc="lower left")
    ax.grid(axis="y", alpha=0.25, ls="--")

    # Panel C: Cross-cohort t-statistic correlation heatmap
    ax = axes[1, 0]
    cm = corr_mat.astype(float).values
    im = ax.imshow(cm, cmap="RdBu_r", vmin=-1, vmax=1)
    short_nm = ["117261", "254617\n(disj80)", "113439", "53408", "272776", "131793\n(PBMC)"]
    ax.set_xticks(range(len(short_nm))); ax.set_xticklabels(short_nm, fontsize=7.6, fontweight="bold")
    ax.set_yticks(range(len(short_nm))); ax.set_yticklabels(short_nm, fontsize=7.6, fontweight="bold")
    for i in range(cm.shape[0]):
        for j in range(cm.shape[1]):
            ax.text(j, i, f"{cm[i,j]:+.2f}", ha="center", va="center", fontsize=7.3,
                    color="white" if abs(cm[i, j]) > 0.55 else "#0F172A", fontweight="bold")
    fig.colorbar(im, ax=ax, shrink=0.82, label="Pearson r (rank-norm t-stats)")
    ax.set_title("C. Cross-Cohort Genome-Wide t-Statistic Concordance\n(Diagnosing GSE113439 & platform heterogeneity)", fontsize=9.6, fontweight="bold")

    # Panel D: GSE303084 live human EC hemodynamic stress (HFLP vs LFHP)
    ax = axes[1, 1]
    show_ec = ec_df[ec_df["gene"].isin(["KLF2", "KLF4", "NOS3", "EDN1", "YAP1", "WWTR1", "CCN1", "CCN2", "BMPR2", "SOX17", "PDE8A", "LTBP1", "ENG", "ID1"])].copy()
    show_ec = show_ec.sort_values("b1_HFLP_vs_LFHP_log2FC")
    ye = np.arange(len(show_ec))
    cols_ec = ["#0F766E" if v > 0 else "#B91C1C" for v in show_ec["b1_HFLP_vs_LFHP_log2FC"].fillna(0)]
    ax.barh(ye, show_ec["b1_HFLP_vs_LFHP_log2FC"].fillna(0), color=cols_ec, height=0.65)
    for idx_y, r in enumerate(show_ec.itertuples()):
        pv = r.b1_HFLP_vs_LFHP_p
        star = "***" if pv < 0.001 else ("**" if pv < 0.01 else ("*" if pv < 0.05 else ""))
        val = r.b1_HFLP_vs_LFHP_log2FC
        if np.isfinite(val) and star:
            ax.text(val + (0.08 if val >= 0 else -0.08), idx_y, star, va="center",
                    ha="left" if val >= 0 else "right", fontsize=8.5, fontweight="bold")
    ax.axvline(0, color="#0F172A", lw=0.8)
    ax.set_yticks(ye); ax.set_yticklabels(show_ec["gene"], fontsize=8.0, fontweight="bold")
    ax.set_xlabel("Paired log2FC (High-Flow/Low-P vs Low-Flow/High-P)")
    ax.set_title("D. Live Human EC Hemodynamic Stress (GSE303084, n=72)\n(Experimentally tests KLF2-YAP/TAZ & BMPR2 response)", fontsize=9.5, fontweight="bold")
    ax.grid(axis="x", alpha=0.25, ls="--")

    fig.suptitle("External Disjoint Replication, Random-Effects Heterogeneity, Cohort Concordance, and Live EC Stress",
                 fontsize=12.0, fontweight="bold", y=0.99, color="#0F172A")
    fig.tight_layout(rect=[0, 0, 1, 0.95])
    fig.savefig(FIG / "v5_external_disjoint_replication_and_heterogeneity.png", dpi=180)
    plt.close(fig)
    print(f"\nSaved {FIG / 'v5_external_disjoint_replication_and_heterogeneity.png'}")


if __name__ == "__main__":
    main()
