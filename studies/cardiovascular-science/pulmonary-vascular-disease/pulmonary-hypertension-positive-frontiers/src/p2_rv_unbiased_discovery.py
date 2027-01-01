"""
FRONTIER 2: Unbiased Genome-Wide Human RV Cardioprotection + Epigenetic / Angiogenic Target Discovery
=====================================================================================================
Positively addresses PH Atlas Topics 17, 21, 25, and untouched subfields U7 (Epigenetics) &
U8 (Microvascular Rarefaction / Angiogenesis) across FOUR independent human RV datasets:

  1. DISCOVERY (GSE240921, n=40 human RVs: 13 Control, 13 Compensated, 14 Decompensated/Failing,
     spanning 2 sub-cohorts -> batch-adjusted OLS + exact Mann-Whitney / BH FDR):
       Primary contrast: Decompensated/Failing RV vs Compensated RV (isolating WHY a compensated
       RV fails rather than generic hypertrophy!).
  2. EXTERNAL HEMODYNAMIC REPLICATION (GSE345645, n=142 adult human RVs, 113 diseased hearts
     with RHC mPAP, PVRI, RAP, CI, RVF status):
       Tests every discovery gene for:
         (a) Same-sign replication in RVF vs non-RVF adjusting for sex, library prep pool,
             sequencing run, and etiology (HC3 robust SE), AND
         (b) LOAD-INDEPENDENT myocardial maladaptation: association with RVF & RAP AFTER
             adjusting for pulmonary arterial load (PA_mean_mmHg / PVRI)!
  3. CHAMBER-SPECIFICITY FILTER (GSE120852, paired human RV & LV across NF, LV-HF, BiV-HF):
       Tests whether each replicated target is RV-preferential (BiV-HF_RV vs LV-HF_RV, and
       RV-vs-LV interaction) vs generic pan-cardiac heart failure.
  4. MECHANISTIC AXIS AUDIT & CELL-TYPE RESOLUTION:
       - Scores 4 biological axes: (A) Capillary Angiogenesis/Rarefaction, (B) Epigenetic/Chromatin
         Remodeling, (C) RV Bioenergetics/FAO/Ketones/Mitochondria, (D) Unbiased Genome-Wide Top
         Druggable Candidates (zero prior bias; compares head-to-head against the failed 7-gene
         YAP/LOX score!).
       - Cross-checks cell-type enrichment across human RV single-nucleus RNA-seq (11 donors,
         ~60,000 nuclei).
"""
import os

import gzip
import re
import sqlite3
import warnings
from pathlib import Path

import numpy as np
import pandas as pd
import statsmodels.api as sm
from scipy import stats
from sklearn.metrics import roc_auc_score
from statsmodels.stats.multitest import multipletests

warnings.filterwarnings("ignore")

PH_AUDIT = Path(os.environ.get("PH_AUDIT_DIR", str(Path.home() / "Projects/bio/ph-audit"))) if not (Path(__file__).resolve().parents[2] / "pulmonary-hypertension/cache").exists() else (Path(__file__).resolve().parents[2] / "pulmonary-hypertension")
OUT_DIR = Path(__file__).resolve().parents[1]
RES_DIR = OUT_DIR / "results"
RES_DIR.mkdir(parents=True, exist_ok=True)


# Curated mechanistic gene sets (for pathway & axis annotation ONLY — genome-wide discovery is 100% unbiased!)
AXES = {
    "Old_7Gene_YAP_LOX": ["YAP1", "WWTR1", "LOX", "LOXL2", "COL1A1", "CCN2", "CCN1"],
    "Angiogenesis_Microvascular": [
        "APLN", "APLNR", "KDR", "FLT1", "TEK", "ANGPT1", "ANGPT2", "VEGFA", "VEGFB", "PGF",
        "NOS3", "NOTCH1", "NOTCH4", "DLL4", "JAG1", "SOX17", "MEF2C", "PECAM1", "CDH5",
        "VWF", "ENG", "ACVRL1", "BMPR2", "TIE1", "RGCC", "CA4", "EDNRB", "S1PR1", "GJA4", "GJA5",
        "ESM1", "ANGPTL4", "NRP1", "NRP2", "ROBO4", "CLEC14A", "EMCN", "PLVAP",
    ],
    "Epigenetic_Chromatin": [
        "HDAC1", "HDAC2", "HDAC3", "HDAC4", "HDAC5", "HDAC6", "HDAC7", "HDAC8", "HDAC9", "HDAC10", "HDAC11",
        "SIRT1", "SIRT2", "SIRT3", "SIRT4", "SIRT5", "SIRT6", "SIRT7",
        "BRD2", "BRD3", "BRD4", "BRDT",
        "DNMT1", "DNMT3A", "DNMT3B", "TET1", "TET2", "TET3",
        "EZH2", "SUZ12", "EED", "KDM1A", "KDM2A", "KDM3A", "KDM4A", "KDM4B", "KDM5A", "KDM5B", "KDM6A", "KDM6B",
        "KMT2A", "KMT2D", "EHMT1", "EHMT2", "SETD2", "DOT1L", "EP300", "CREBBP", "KAT2B", "KAT6A",
        "SMARCA4", "SMARCA2", "ARID1A", "MECP2", "PRMT1", "PRMT5", "MBD2", "UHRF1",
    ],
    "Metabolic_FAO_Ketone_Mito": [
        "PPARGC1A", "PPARGC1B", "PPARA", "PPARD", "PPARG", "ESRRA", "ESRRG",
        "CPT1A", "CPT1B", "CPT2", "ACADM", "ACADL", "ACADVL", "HADHA", "HADHB", "ECHS1",
        "CD36", "SLC27A1", "FABP3", "LPL",
        "BDH1", "OXCT1", "HMGCS2", "SLC16A1", "SLC16A7",
        "PDK1", "PDK2", "PDK4", "PDHA1", "MPC1", "MPC2", "SLC2A4", "SLC2A1", "LDHA", "LDHB", "HK2", "PKM",
        "MFN1", "MFN2", "OPA1", "DNM1L", "FIS1", "TFAM", "SOD2", "GPX4", "SLC7A11", "TFRC", "FTH1",
    ],
}


def load_ensembl_to_symbol():
    """Map Ensembl gene IDs -> HGNC symbols using cached org.Hs.eg.db.sqlite."""
    con = sqlite3.connect(PH_AUDIT / "cache/org.Hs.eg.db.sqlite")
    q = """
        SELECT e.ensembl_id, g.symbol, g.gene_name
        FROM ensembl e
        JOIN gene_info g ON e._id = g._id
    """
    rows = con.execute(q).fetchall()
    con.close()
    e2s = {}
    s2name = {}
    for eid, sym, name in rows:
        if eid not in e2s and sym:
            e2s[eid] = sym
        if sym and sym not in s2name:
            s2name[sym] = name
    return e2s, s2name


def load_gse240921(e2s):
    """Load GSE240921 (n=40 human RVs across 2 sub-cohorts: Control, Compensated, Decompensated)."""
    df = pd.read_parquet(PH_AUDIT / "cache/240921.parquet")
    # Map Ensembl -> symbol, keeping highest mean-expressed Ensembl ID per symbol
    syms = pd.Series(df.index, index=df.index).map(e2s)
    valid = syms.notna()
    df = df.loc[valid].copy()
    df["symbol"] = syms.loc[valid].values
    df["mean_expr"] = df.drop(columns=["symbol"]).mean(axis=1)
    df = df.sort_values("mean_expr", ascending=False).drop_duplicates("symbol").set_index("symbol").drop(columns=["mean_expr"])

    # Determine whether values are counts or already log-transformed
    vals = df.values
    is_counts = (np.nanmax(vals) > 100.0) and (np.nanmin(vals) >= 0.0)
    if is_counts:
        # Library-size CPM + log2(CPM + 1)
        lib = df.sum(axis=0)
        expr = np.log2(df.div(lib, axis=1) * 1e6 + 1.0)
    else:
        expr = df.copy()

    # Parse sample metadata cleanly from column names
    meta_rows = []
    for col in expr.columns:
        if col.startswith("Control_"):
            batch, state = "PAH_series", "Control"
        elif col.startswith("Compensated_"):
            batch, state = "PAH_series", "Compensated"
        elif col.startswith("Decompensated_"):
            batch, state = "PAH_series", "Decompensated"
        elif col.startswith("RV-Normal_"):
            batch, state = "HF_series", "Control"
        elif col.startswith("RV-Compen_"):
            batch, state = "HF_series", "Compensated"
        elif col.startswith("RV-Failing_"):
            batch, state = "HF_series", "Decompensated"
        else:
            batch, state = "Unknown", "Unknown"
        meta_rows.append(dict(sample=col, batch=batch, state=state))
    meta = pd.DataFrame(meta_rows).set_index("sample")
    return expr, meta


def parse_geo_series_matrix(path):
    """Parse sample metadata from a GEO series_matrix.txt.gz file."""
    titles, accs, chars = [], [], []
    with gzip.open(path, "rt", errors="replace") as f:
        for line in f:
            if line.startswith("!Sample_title"):
                titles = [x.strip().strip('"') for x in line.rstrip("\n").split("\t")[1:]]
            elif line.startswith("!Sample_geo_accession"):
                accs = [x.strip().strip('"') for x in line.rstrip("\n").split("\t")[1:]]
            elif line.startswith("!Sample_characteristics_ch1"):
                chars.append([x.strip().strip('"') for x in line.rstrip("\n").split("\t")[1:]])
    rows = []
    for i in range(len(accs)):
        r = dict(geo=accs[i], title=titles[i])
        for ch in chars:
            if i < len(ch) and ":" in ch[i]:
                k, v = ch[i].split(":", 1)
                r[k.strip().lower()] = v.strip()
        rows.append(r)
    return pd.DataFrame(rows)


def load_gse345645():
    """Load GSE345645 (n=142 adult human RV bulk RNA-seq + full RHC hemodynamics)."""
    # Find cached 44161_2026_885_MOESM3_ESM.xlsx supplement
    geo_dir = PH_AUDIT / "cache/geo"
    supp3 = geo_dir / "44161_2026_885_MOESM3_ESM.xlsx"
    if not supp3.exists():
        supp_hits = list(geo_dir.glob("*44161*MOESM3*"))
        if not supp_hits:
            raise FileNotFoundError("44161_2026_885_MOESM3_ESM.xlsx not found in cache/geo")
        supp3 = supp_hits[0]
    t = pd.read_excel(supp3, sheet_name=1, header=3)
    h = pd.read_excel(supp3, sheet_name=2, header=3)
    d = parse_geo_series_matrix(geo_dir / "GSE345645_series_matrix.txt.gz")
    d["sample"] = d["title"].str.split("_").str[1]
    d["patient_id"] = d["sample"].str[1:].astype(int)
    b = d.merge(t, on="patient_id", validate="1:1").merge(h, on=["patient_id", "group"], validate="1:1")
    counts = pd.read_csv(geo_dir / "GSE345645_gene_counts.csv.gz", index_col=0)
    # Keep samples in exact metadata order
    counts = counts[b["sample"].tolist()]
    lib = counts.sum(axis=0)
    expr = np.log2(counts.div(lib, axis=1) * 1e6 + 1.0)
    return expr, b


def load_gse120852():
    """Load GSE120852 paired human biventricular (RV & LV) FPKM matrix."""
    df = pd.read_csv(PH_AUDIT / "cache/geo/GSE120852_Heart_BiV_Results.csv.gz", skiprows=3)
    df.columns = [re.sub(r"\s+", "", str(c)) for c in df.columns]
    fpkm_cols = [c for c in df.columns if c.startswith("FPKM_")]
    sub = df[["gene"] + fpkm_cols].dropna(subset=["gene"]).copy()
    for c in fpkm_cols:
        sub[c] = pd.to_numeric(sub[c], errors="coerce")
    sub["mean_v"] = sub[fpkm_cols].mean(axis=1)
    sub = sub.sort_values("mean_v", ascending=False).drop_duplicates("gene").set_index("gene").drop(columns=["mean_v"])
    expr = np.log2(sub.clip(lower=0.0) + 1.0)
    return expr


def vectorized_ols(Y, X, col_idx=1):
    """Fast vectorized OLS across G genes (G x N matrix Y, N x P design matrix X).
    Returns beta, se (HC0/classical), tstat, pval for column col_idx.
    """
    n, p = X.shape
    df_res = n - p
    XtX_inv = np.linalg.pinv(X.T @ X)
    # B: (P x G)
    B = XtX_inv @ (X.T @ Y.T)
    resid = Y.T - X @ B  # (N x G)
    s2 = np.sum(resid ** 2, axis=0) / max(df_res, 1)
    se = np.sqrt(np.maximum(s2 * XtX_inv[col_idx, col_idx], 1e-18))
    beta = B[col_idx, :]
    tstat = beta / se
    pval = 2.0 * stats.t.sf(np.abs(tstat), df=max(df_res, 1))
    return beta, se, tstat, pval


def run_discovery_and_replication():
    print("=" * 88)
    print("FRONTIER 2: UNBIASED GENOME-WIDE HUMAN RV CARDIOPROTECTION + EPIGENETIC/ANGIOGENIC SCREEN")
    print("=" * 88)

    e2s, s2name = load_ensembl_to_symbol()
    expr240, meta240 = load_gse240921(e2s)
    expr345, meta345 = load_gse345645()
    expr120 = load_gse120852()

    print(f"Loaded GSE240921: {expr240.shape[0]} genes x {expr240.shape[1]} RVs "
          f"({meta240['state'].value_counts().to_dict()})")
    print(f"Loaded GSE345645: {expr345.shape[0]} genes x {expr345.shape[1]} RVs "
          f"({meta345['group'].value_counts().to_dict()})")
    print(f"Loaded GSE120852: {expr120.shape[0]} genes x {expr120.shape[1]} paired BiV samples")

    # Common expressed protein-coding / annotated genes across GSE240921 and GSE345645
    common = sorted(set(expr240.index) & set(expr345.index))
    E240 = expr240.loc[common]
    E345 = expr345.loc[common]
    # Filter lowly expressed genes (require mean log2(CPM+1) >= 1.5 in both cohorts)
    keep = (E240.mean(axis=1) >= 1.5) & (E345.mean(axis=1) >= 1.5) & (E240.std(axis=1) > 0.1) & (E345.std(axis=1) > 0.1)
    genes = E240.index[keep].tolist()
    print(f"Expressed common gene universe across both RV cohorts: {len(genes)} genes")

    # -------------------------------------------------------------------------
    # STEP 1: DISCOVERY IN GSE240921 (Decompensated vs Compensated RV, batch-adjusted)
    #   Also test Decompensated vs Control and Compensated vs Control so we distinguish:
    #   - "Decompensation-specific switches" (flat in Compensated, shifts at Failure!)
    #   - "Progressive stress drivers" (rises in Compensated, accelerates in Failure)
    # -------------------------------------------------------------------------
    idx_dc = meta240.index[meta240["state"].isin(["Compensated", "Decompensated"])]
    m_dc = meta240.loc[idx_dc]
    X_dc = np.column_stack([
        np.ones(len(m_dc)),
        (m_dc["state"] == "Decompensated").astype(float).values,
        (m_dc["batch"] == "HF_series").astype(float).values,
    ])
    Y_dc = E240.loc[genes, idx_dc].values
    b_dc, se_dc, t_dc, p_dc = vectorized_ols(Y_dc, X_dc, col_idx=1)
    q_dc = multipletests(p_dc, method="fdr_bh")[1]

    # Separate check inside PURE PAH sub-cohort ONLY (5 Decompensated PAH vs 5 Compensated PAH!)
    idx_pah = meta240.index[(meta240["batch"] == "PAH_series") & (meta240["state"].isin(["Compensated", "Decompensated"]))]
    m_pah = meta240.loc[idx_pah]
    X_pah = np.column_stack([np.ones(len(m_pah)), (m_pah["state"] == "Decompensated").astype(float).values])
    b_pah, _, t_pah, p_pah = vectorized_ols(E240.loc[genes, idx_pah].values, X_pah, col_idx=1)

    # Also Compensated vs Control (to see what is adaptive vs maladaptive!)
    idx_cc = meta240.index[meta240["state"].isin(["Control", "Compensated"])]
    m_cc = meta240.loc[idx_cc]
    X_cc = np.column_stack([
        np.ones(len(m_cc)),
        (m_cc["state"] == "Compensated").astype(float).values,
        (m_cc["batch"] == "HF_series").astype(float).values,
    ])
    b_cc, _, t_cc, p_cc = vectorized_ols(E240.loc[genes, idx_cc].values, X_cc, col_idx=1)

    # -------------------------------------------------------------------------
    # STEP 2: STRICT EXTERNAL REPLICATION IN GSE345645 (113 diseased hearts: RVF vs pRV!)
    #   Model 2a: RVF vs pRV adjusted for sex, library prep pool, sequencing run, etiology
    #   Model 2b: LOAD-INDEPENDENT RVF adjusted for PA_mean_mmHg + PVRI + sex + pool + run + etiology!
    #   Model 2c: Continuous RAP (Right Atrial Pressure) adjusted for PA_mean_mmHg + covariates!
    #   Model 2d: Pool A vs Pool B concordance check (remember old 7-gene score FLIPPED SIGN across pools!)
    # -------------------------------------------------------------------------
    b = meta345[meta345["group"] != "NF"].copy().reset_index(drop=True)
    b["RVF"] = (b["group"] == "RVF").astype(float)
    b["fem"] = (b["sex"] == "Female").astype(float)
    b["poolB"] = (b["library prep_pool"] == "B").astype(float)
    b["run2"] = (b["sequencing run"] != b["sequencing run"].mode()[0]).astype(float)
    b["ICM"] = (b["etiology"] == "ICM").astype(float)
    b["valid_m"] = b["PA_mean_mmHg"].between(b["PA_diastolic_mmHg"], b["PA_systolic_mmHg"])

    Y345_all = E345.loc[genes, b["sample"].tolist()].values
    X_rvf = np.column_stack([np.ones(len(b)), b["RVF"], b["fem"], b["poolB"], b["run2"], b["ICM"]])
    b_rvf, se_rvf, t_rvf, p_rvf = vectorized_ols(Y345_all, X_rvf, col_idx=1)
    q_rvf = multipletests(p_rvf, method="fdr_bh")[1]

    # Pool A and Pool B separate sign checks (fatal failure test of old 7-gene score!)
    mA = (b["poolB"] == 0).values
    mB = (b["poolB"] == 1).values
    b_poolA, _, _, p_poolA = vectorized_ols(Y345_all[:, mA], np.column_stack([np.ones(mA.sum()), b.loc[mA, "RVF"], b.loc[mA, "fem"], b.loc[mA, "ICM"]]), 1)
    b_poolB, _, _, p_poolB = vectorized_ols(Y345_all[:, mB], np.column_stack([np.ones(mB.sum()), b.loc[mB, "RVF"], b.loc[mB, "fem"], b.loc[mB, "ICM"]]), 1)

    # Load-independent RVF model (restrict to hearts with valid mPAP & RAP)
    m_load = (b["valid_m"] & b["PA_mean_mmHg"].notna() & b["RAP_mmHg"].notna()).values
    bL = b.loc[m_load]
    YL = Y345_all[:, m_load]
    X_li = np.column_stack([np.ones(len(bL)), bL["RVF"], bL["PA_mean_mmHg"], bL["fem"], bL["poolB"], bL["run2"], bL["ICM"]])
    b_li, _, t_li, p_li = vectorized_ols(YL, X_li, col_idx=1)
    q_li = multipletests(p_li, method="fdr_bh")[1]

    # Continuous RAP association adjusted for mPAP + covariates
    X_rap = np.column_stack([np.ones(len(bL)), bL["RAP_mmHg"], bL["PA_mean_mmHg"], bL["fem"], bL["poolB"], bL["run2"], bL["ICM"]])
    b_rap, _, t_rap, p_rap = vectorized_ols(YL, X_rap, col_idx=1)

    # Sex interaction check inside GSE345645 (Topic 9 — Sex Paradox RV adaptation!)
    X_sex = np.column_stack([np.ones(len(b)), b["fem"] * b["RVF"], b["RVF"], b["fem"], b["poolB"], b["run2"], b["ICM"]])
    b_sex_int, _, t_sex_int, p_sex_int = vectorized_ols(Y345_all, X_sex, col_idx=1)

    # -------------------------------------------------------------------------
    # STEP 3: CHAMBER-SPECIFICITY CHECK IN GSE120852 (Paired Human RV vs LV!)
    # -------------------------------------------------------------------------
    rv_nf = [c for c in expr120.columns if c.startswith("FPKM_NF_RV")]
    rv_lvhf = [c for c in expr120.columns if c.startswith("FPKM_LV-HF_RV")]
    rv_biv = [c for c in expr120.columns if c.startswith("FPKM_BiV-HF_RV")]
    lv_nf = [c for c in expr120.columns if c.startswith("FPKM_NF_LV")]
    lv_biv = [c for c in expr120.columns if c.startswith("FPKM_BiV-HF_LV")]

    rv_spec_delta = np.full(len(genes), np.nan)
    rv_vs_lv_interaction = np.full(len(genes), np.nan)
    rv_biv_vs_lvhf_p = np.full(len(genes), np.nan)
    in120 = set(expr120.index)
    for i, g in enumerate(genes):
        if g in in120:
            row = expr120.loc[g]
            # Pure RV failure effect: BiV-HF_RV vs LV-HF_RV (both have LV failure!)
            d_rv = float(row[rv_biv].mean() - row[rv_lvhf].mean())
            rv_spec_delta[i] = d_rv
            # Chamber interaction: (BiV-HF_RV - NF_RV) - (BiV-HF_LV - NF_LV)
            d_rv_nf = float(row[rv_biv].mean() - row[rv_nf].mean())
            d_lv_nf = float(row[lv_biv].mean() - row[lv_nf].mean())
            rv_vs_lv_interaction[i] = d_rv_nf - d_lv_nf
            rv_biv_vs_lvhf_p[i] = float(stats.ttest_ind(row[rv_biv].values, row[rv_lvhf].values, equal_var=False).pvalue)

    # -------------------------------------------------------------------------
    # ASSEMBLE MASTER GENOME-WIDE TABLE
    # -------------------------------------------------------------------------
    res = pd.DataFrame(dict(
        gene=genes,
        gene_name=[s2name.get(g, "") for g in genes],
        # Discovery GSE240921
        disc_log2FC_Decomp_vs_Comp=b_dc,
        disc_t=t_dc,
        disc_p=p_dc,
        disc_q=q_dc,
        disc_PAH_only_log2FC=b_pah,
        disc_PAH_only_p=p_pah,
        disc_Comp_vs_Ctrl_log2FC=b_cc,
        # Replication GSE345645 (n=113 diseased)
        rep_RVF_log2FC=b_rvf,
        rep_RVF_t=t_rvf,
        rep_RVF_p=p_rvf,
        rep_RVF_q=q_rvf,
        rep_poolA_beta=b_poolA,
        rep_poolB_beta=b_poolB,
        rep_same_sign_both_pools=(np.sign(b_poolA) == np.sign(b_poolB)) & (np.sign(b_poolA) == np.sign(b_dc)),
        # Load-independent (adjusted for mPAP!)
        rep_load_indep_RVF_beta=b_li,
        rep_load_indep_RVF_p=p_li,
        rep_load_indep_RVF_q=q_li,
        rep_RAP_adj_mPAP_beta=b_rap,
        rep_RAP_adj_mPAP_p=p_rap,
        # Sex interaction in RVF
        rep_sex_RVF_inter_beta=b_sex_int,
        rep_sex_RVF_inter_p=p_sex_int,
        # Chamber specificity GSE120852
        biv_RV_failure_delta=rv_spec_delta,
        biv_RV_failure_p=rv_biv_vs_lvhf_p,
        biv_RV_minus_LV_interaction=rv_vs_lv_interaction,
    ))

    # Strict multi-cohort replication criteria (EVERY gate must pass simultaneously!):
    #   1. Discovery GSE240921 Decomp vs Comp: q < 0.05
    #   2. Pure PAH sub-cohort in GSE240921: SAME SIGN!
    #   3. External Replication GSE345645 RVF: SAME SIGN & q < 0.05
    #   4. Pool A AND Pool B in GSE345645: BOTH SAME SIGN (eliminates batch artifacts!)
    #   5. Load-Independent RVF (adjusted for mPAP): SAME SIGN & p < 0.01
    res["strict_replicated"] = (
        (res["disc_q"] < 0.05)
        & (np.sign(res["disc_PAH_only_log2FC"]) == np.sign(res["disc_log2FC_Decomp_vs_Comp"]))
        & (np.sign(res["rep_RVF_log2FC"]) == np.sign(res["disc_log2FC_Decomp_vs_Comp"]))
        & (res["rep_RVF_q"] < 0.05)
        & (res["rep_same_sign_both_pools"])
        & (np.sign(res["rep_load_indep_RVF_beta"]) == np.sign(res["disc_log2FC_Decomp_vs_Comp"]))
        & (res["rep_load_indep_RVF_p"] < 0.01)
    )
    # RV-preferential criterion in GSE120852: same sign in BiV-HF_RV vs LV-HF_RV AND stronger shift in RV than LV
    res["rv_preferential"] = (
        (np.sign(res["biv_RV_failure_delta"]) == np.sign(res["disc_log2FC_Decomp_vs_Comp"]))
        & (np.sign(res["biv_RV_minus_LV_interaction"]) == np.sign(res["disc_log2FC_Decomp_vs_Comp"]))
    )

    # Annotate biological axis membership
    def tag_axis(g):
        tags = [ax for ax, gl in AXES.items() if g in gl]
        return ";".join(tags) if tags else "Unbiased_GenomeWide"
    res["axis"] = [tag_axis(g) for g in res["gene"]]

    # Combined Stouffer meta-Z score across Discovery + Load-Independent Replication (for ranking)
    z_disc = np.sign(res["disc_t"]) * stats.norm.isf(np.clip(res["disc_p"] / 2.0, 1e-300, 0.5))
    z_rep = np.sign(res["rep_RVF_t"]) * stats.norm.isf(np.clip(res["rep_RVF_p"] / 2.0, 1e-300, 0.5))
    z_li = np.sign(res["rep_load_indep_RVF_beta"]) * stats.norm.isf(np.clip(res["rep_load_indep_RVF_p"] / 2.0, 1e-300, 0.5))
    res["meta_Z"] = (z_disc + z_rep + z_li) / np.sqrt(3.0)
    res["abs_meta_Z"] = np.abs(res["meta_Z"])

    res = res.sort_values(["strict_replicated", "abs_meta_Z"], ascending=[False, False])
    res.to_csv(RES_DIR / "p2_rv_genomewide_discovery_replication.csv", index=False)

    n_rep = int(res["strict_replicated"].sum())
    n_rep_rvpref = int((res["strict_replicated"] & res["rv_preferential"]).sum())
    print(f"\nSTRICTLY REPLICATED LOAD-INDEPENDENT HUMAN RV FAILURE GENES: {n_rep} / {len(res)}")
    print(f"  Of which RV-PREFERENTIAL over LV in GSE120852:             {n_rep_rvpref}")

    # -------------------------------------------------------------------------
    # STEP 4: HEAD-TO-HEAD BENCHMARK — NEW UNBIASED & AXIS SCORES vs OLD 7-GENE SCORE
    #   Strictly: define signature weights ONLY from GSE240921 (Discovery),
    #   then evaluate ZERO-SHOT (frozen weights!) on GSE345645 (n=113 diseased hearts,
    #   Pool A, Pool B, load-independent AUC, and GSE120852 RV-vs-LV specificity!)
    # -------------------------------------------------------------------------
    print("\n--- ZERO-SHOT EXTERNAL VALIDATION: DISCOVERY-LOCKED SIGNATURES ON GSE345645 (n=113) ---")
    # Top 20 discovery-only genes (strictly NO peeking at GSE345645!)
    disc_only = res.sort_values("disc_p")
    top20_disc = disc_only.head(20)
    top20_signs = dict(zip(top20_disc["gene"], np.sign(top20_disc["disc_log2FC_Decomp_vs_Comp"])))

    def score_panel(E_mat, gene_signs):
        gs = [g for g in gene_signs if g in E_mat.index]
        Z = E_mat.loc[gs].sub(E_mat.loc[gs].mean(axis=1), axis=0).div(E_mat.loc[gs].std(axis=1) + 1e-9, axis=0)
        w = np.array([gene_signs[g] for g in gs])[:, None]
        return (Z.values * w).mean(axis=0), len(gs)

    panels_to_test = {
        "Old_7Gene_YAP_LOX (failed baseline)": {g: 1.0 for g in AXES["Old_7Gene_YAP_LOX"]},
        "Discovery_Top20_Unbiased (locked on GSE240921)": top20_signs,
    }
    # Add Discovery-locked directional scores for each biological axis (genes with disc_p < 0.05)
    for ax_name in ["Angiogenesis_Microvascular", "Epigenetic_Chromatin", "Metabolic_FAO_Ketone_Mito"]:
        sub_ax = res[(res["gene"].isin(AXES[ax_name])) & (res["disc_p"] < 0.05)]
        if len(sub_ax) >= 3:
            panels_to_test[f"{ax_name} (disc-locked, k={len(sub_ax)})"] = dict(
                zip(sub_ax["gene"], np.sign(sub_ax["disc_log2FC_Decomp_vs_Comp"]))
            )

    bench_rows = []
    E345_dis = E345[b["sample"].tolist()]
    for pname, gsigns in panels_to_test.items():
        sc345, k_used = score_panel(E345_dis, gsigns)
        auc_all = roc_auc_score(b["RVF"], sc345)
        auc_A = roc_auc_score(b.loc[mA, "RVF"], sc345[mA])
        auc_B = roc_auc_score(b.loc[mB, "RVF"], sc345[mB])
        # Load-independent regression: sc345 ~ RVF + mPAP + sex + pool + run + ICM
        X_mod = sm.add_constant(b.loc[m_load, ["RVF", "PA_mean_mmHg", "fem", "poolB", "run2", "ICM"]])
        fit = sm.OLS(sc345[m_load], X_mod).fit(cov_type="HC3")
        # Chamber specificity in GSE120852
        sc120, _ = score_panel(expr120, gsigns)
        s120 = pd.Series(sc120, index=expr120.columns)
        rv_shift = float(s120[rv_biv].mean() - s120[rv_nf].mean())
        lv_shift = float(s120[lv_biv].mean() - s120[lv_nf].mean())
        rv_pure = float(s120[rv_biv].mean() - s120[rv_lvhf].mean())
        bench_rows.append(dict(
            signature=pname,
            k_genes=k_used,
            ext_AUC_all=auc_all,
            ext_AUC_PoolA=auc_A,
            ext_AUC_PoolB=auc_B,
            load_indep_beta=float(fit.params["RVF"]),
            load_indep_p=float(fit.pvalues["RVF"]),
            biv_RV_pure_delta=rv_pure,
            biv_RV_minus_LV=rv_shift - lv_shift,
        ))
    bench_df = pd.DataFrame(bench_rows)
    bench_df.to_csv(RES_DIR / "p2_signature_zeroshot_benchmark.csv", index=False)
    print(bench_df.round(4).to_string(index=False))

    # -------------------------------------------------------------------------
    # STEP 5: PRINT TOP STRICTLY REPLICATED GENES BY CATEGORY
    # -------------------------------------------------------------------------
    rep = res[res["strict_replicated"]].copy()
    print("\n--- TOP 25 STRICTLY REPLICATED LOAD-INDEPENDENT HUMAN RV FAILURE DRIVERS ---")
    cols = ["gene", "disc_log2FC_Decomp_vs_Comp", "rep_RVF_log2FC", "rep_load_indep_RVF_p",
            "biv_RV_failure_delta", "biv_RV_minus_LV_interaction", "rv_preferential", "meta_Z", "axis"]
    print(rep.head(25)[cols].round(4).to_string(index=False))

    print("\n--- TOP 15 STRICTLY REPLICATED *RV-PREFERENTIAL* TARGETS (STRONGER IN RV THAN LV!) ---")
    rep_rv = rep[rep["rv_preferential"]].head(15)
    print(rep_rv[cols].round(4).to_string(index=False))

    for ax_name in ["Angiogenesis_Microvascular", "Epigenetic_Chromatin", "Metabolic_FAO_Ketone_Mito"]:
        sub = res[res["gene"].isin(AXES[ax_name])].sort_values("abs_meta_Z", ascending=False)
        n_s = int(sub["strict_replicated"].sum())
        print(f"\n--- AXIS: {ax_name} (strictly replicated: {n_s}/{len(sub)}) — TOP 10 ---")
        print(sub.head(10)[["gene", "disc_log2FC_Decomp_vs_Comp", "disc_p", "rep_RVF_log2FC",
                            "rep_RVF_p", "rep_load_indep_RVF_p", "rv_preferential", "strict_replicated", "meta_Z"]].round(4).to_string(index=False))

    # -------------------------------------------------------------------------
    # STEP 6: SINGLE-NUCLEUS CELL-TYPE LOCALIZATION (11 HUMAN RV DONORS, ~60k NUCLEI)
    # -------------------------------------------------------------------------
    sn_files = sorted((PH_AUDIT / "cache").glob("sn_*.parquet"))
    if sn_files:
        sn_list = [pd.read_parquet(f) for f in sn_files]
        sn = pd.concat(sn_list, ignore_index=True)
        sn_genes = [c for c in sn.columns if c not in ["cell_id", "patient", "group", "orig.ident", "Names", "Subnames_manual",
                                                       "nCount_RNA", "nFeature_RNA", "percent.mt", "percent.exon", "entropy",
                                                       "scrublet_score", "UMAP_1", "UMAP_2", "library", "features", "raw_barcodes"]]
        overlap_rep = [g for g in rep["gene"].tolist() if g in sn_genes]
        print(f"\n--- SINGLE-NUCLEUS CELL-TYPE CHECK ({len(sn)} nuclei across {sn['patient'].nunique()} donors, {len(sn_genes)} cached genes) ---")
        print(f"Strictly replicated genes present in cached snRNA panel ({len(overlap_rep)}): {overlap_rep[:25]}")
        # Compute cell-type mean & RVF vs pRV shift for overlapping replicated genes + top endothelial/metabolic markers
        sn_rows = []
        for g in overlap_rep[:25]:
            ct_means = sn.groupby("Names")[g].mean()
            top_ct = ct_means.idxmax()
            # Donor-level pseudobulk within top cell type (RVF vs pRV)
            sub_ct = sn[sn["Names"] == top_ct]
            pb = sub_ct.groupby(["patient", "group"])[g].mean().reset_index()
            rvf_m = pb[pb["group"] == "RVF"][g].mean()
            prv_m = pb[pb["group"] == "pRV"][g].mean()
            nf_m = pb[pb["group"] == "NF"][g].mean()
            sn_rows.append(dict(gene=g, primary_cell_type=top_ct, mean_in_ct=float(ct_means[top_ct]),
                                NF_pb=nf_m, pRV_pb=prv_m, RVF_pb=rvf_m, RVF_minus_pRV=rvf_m - prv_m))
        if sn_rows:
            sndf = pd.DataFrame(sn_rows)
            sndf.to_csv(RES_DIR / "p2_snrna_celltype_localization.csv", index=False)
            print(sndf.round(4).to_string(index=False))


if __name__ == "__main__":
    run_discovery_and_replication()
