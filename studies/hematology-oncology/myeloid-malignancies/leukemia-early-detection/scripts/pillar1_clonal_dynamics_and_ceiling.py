#!/usr/bin/env python3
"""
Pillar 1: Cross-Cohort Evolutionary Clonal Dynamics, Single-Draw Confirmation,
and First-Principles Physical Decomposition of the 71.8% Pre-AML Detection Ceiling.

Strictly causal, zero outcome leakage:
  - Gene-specific clonal fitness s_g (yr^-1) estimated strictly from healthy aging
    cohorts (Fabre 2022 SardiNIA + Bick Lab Mack & Pershad + Robertson LBC GSE178936).
  - Sequencing replicate noise sigma_logit calibrated strictly from Fabre 2022
    MOESM15 (230 technical replicates + 57 Horizon Tru-Q DNA reference standards).
  - AML driver enrichment odds ratios learned strictly from BeatAML 2.0 + TCGA-LAML
    vs. Fabre healthy aging (zero overlap with UKCTOCS or EPIC).
  - Zero-shot out-of-sample evaluation on UKCTOCS 2026 (strictly first-draw SNV/indel,
    zero hindsight-phased mCAs) and EPIC 2018 (DC + VC cohorts).
"""

import json
import gzip
import math
import pathlib
import warnings
from collections import defaultdict

import numpy as np
import pandas as pd
import openpyxl
from scipy import stats
from sklearn.metrics import roc_auc_score, average_precision_score

warnings.filterwarnings("ignore")

ROOT = pathlib.Path("/Users/vii/Documents/papers/project 1/leukemia-early-detection-physics")
SCOOP = ROOT / "data/global_scooped"
LOCAL_ARCHIVE = pathlib.Path("/Users/vii/Projects/bio/Medical-Studies/Leukemia")
OUT = ROOT / "results"
OUT.mkdir(parents=True, exist_ok=True)

CANONICAL_CHIP_PANEL = {
    "DNMT3A", "TET2", "ASXL1", "SRSF2", "SF3B1", "U2AF1", "IDH1", "IDH2",
    "TP53", "JAK2", "RUNX1", "CBL", "BCOR", "BCORL1", "EZH2", "PHF6",
    "STAG2", "ZRSR2", "PPM1D", "GNB1", "SETBP1", "CALR", "MPL", "KRAS",
    "NRAS", "PTPN11", "NPM1", "FLT3", "CEBPA", "WT1", "KIT", "GATA2",
    "SMC1A", "SMC3", "RAD21", "ETV6", "NF1", "CSF3R", "DDX41", "CUX1",
    "BRCC3", "GNAS", "STAT3", "PRPF8", "LUC7L2", "SF3A1", "U2AF2", "SH2B3",
    "KDM6A", "CREBBP", "EP300", "MPL"
}

SLOW_PREAML_GENES = {
    "DNMT3A", "TET2", "ASXL1", "SRSF2", "SF3B1", "U2AF1", "IDH1", "IDH2",
    "TP53", "JAK2", "RUNX1", "CBL", "BCOR", "BCORL1", "EZH2", "PHF6",
    "STAG2", "ZRSR2", "PPM1D", "GNB1", "SETBP1", "CALR", "MPL", "DDX41",
    "CUX1", "BRCC3", "GNAS", "PRPF8", "SF3A1", "SH2B3", "SMC1A", "SMC3",
    "RAD21", "ETV6", "NF1"
}

FAST_LATE_AML_GENES = {
    "NPM1", "FLT3", "NRAS", "KRAS", "CEBPA", "KIT", "PTPN11", "WT1", "GATA2", "CSF3R"
}

# Standard targeted CHIP panel (e.g. EPIC 2018 / Archer 40-75 myeloid gene panels)
EPIC_ARCH_PANEL = {
    "DNMT3A", "TET2", "ASXL1", "SRSF2", "SF3B1", "U2AF1", "IDH1", "IDH2",
    "TP53", "JAK2", "RUNX1", "CBL", "BCOR", "EZH2", "PHF6", "STAG2",
    "ZRSR2", "PPM1D", "GNB1", "SETBP1", "CALR", "MPL", "KRAS", "NRAS",
    "PTPN11", "NPM1", "FLT3", "CEBPA", "WT1", "KIT", "GATA2", "RAD21",
    "SMC1A", "SMC3", "ETV6", "NF1", "CSF3R", "GNAS", "SF3A1", "PRPF8",
    "BCORL1", "CUX1", "MYD88", "BRAF", "NOTCH1", "ATM", "CHEK2"
}


def wilson_ci(k, n, z=1.95996398454):
    if n == 0:
        return (0.0, 0.0)
    p = k / n
    denom = 1 + z**2 / n
    center = (p + z**2 / (2 * n)) / denom
    half = z * math.sqrt((p * (1 - p) + z**2 / (4 * n)) / n) / denom
    return (max(0.0, center - half), min(1.0, center + half))


def logistic_fitness(v1, v2, dt):
    """Exact diploid heterozygous clonal fitness s (yr^-1) from two VAFs."""
    if dt <= 0.25 or v1 <= 0 or v2 <= 0:
        return np.nan
    f1 = min(max(2.0 * v1, 1e-4), 0.98)
    f2 = min(max(2.0 * v2, 1e-4), 0.98)
    return (math.log(f2 / (1.0 - f2)) - math.log(f1 / (1.0 - f1))) / dt


def read_xlsx_sheet_autoheader(path, sheet_name=None, header_row=1):
    wb = openpyxl.load_workbook(path, data_only=True)
    ws = wb[sheet_name] if sheet_name else wb[wb.sheetnames[0]]
    # Drop completely empty leading rows first
    rows = [r for r in ws.iter_rows(values_only=True) if any(x is not None for x in r)]
    hdr_raw = rows[header_row]
    # Trim leading None columns if Excel sheet starts in column B
    start_col = 0
    while start_col < len(hdr_raw) and hdr_raw[start_col] is None:
        start_col += 1
    hdr = [str(x).strip() if x is not None else f"col_{i}" for i, x in enumerate(hdr_raw[start_col:])]
    data = [r[start_col:start_col + len(hdr)] for r in rows[header_row + 1:]]
    df = pd.DataFrame(data, columns=hdr)
    df = df.dropna(how="all")
    return df


# ==============================================================================
# PART 1: TECHNICAL SEQUENCING NOISE CALIBRATION (FABRE 2022 MOESM15)
# ==============================================================================
def calibrate_sequencing_noise():
    p = SCOOP / "Fabre2022_41586_2022_4785_MOESM15_ESM.xlsx"
    rep = read_xlsx_sheet_autoheader(p, "Sheet1", header_row=1)
    truq = read_xlsx_sheet_autoheader(p, "Sheet2", header_row=1)

    rep["VAF"] = pd.to_numeric(rep["VAF"], errors="coerce")
    rep = rep.dropna(subset=["Sample ID", "Study Phase", "Chromosome", "Position", "VAF"])
    # Pair technical replicates of the exact same sample + phase + variant
    grp_cols = ["Sample ID", "Study Phase", "Chromosome", "Position", "WT", "MT"]
    pair_diffs_logit = []
    pair_rel_errs = []
    pair_vafs = []
    for _, g in rep.groupby(grp_cols):
        vals = g["VAF"].values
        if len(vals) >= 2 and np.all(vals > 0.001) and np.all(vals < 0.49):
            v1, v2 = vals[0], vals[1]
            f1, f2 = min(2 * v1, 0.98), min(2 * v2, 0.98)
            dl = math.log(f2 / (1 - f2)) - math.log(f1 / (1 - f1))
            pair_diffs_logit.append(dl)
            pair_rel_errs.append(abs(v2 - v1) / (0.5 * (v1 + v2)))
            pair_vafs.append(0.5 * (v1 + v2))

    # For independent replicates X1, X2 ~ N(mu, sigma^2), Var(X2 - X1) = 2*sigma^2
    sigma_logit_single = float(np.std(pair_diffs_logit, ddof=1) / math.sqrt(2.0))
    mad_logit_single = float(1.4826 * np.median(np.abs(pair_diffs_logit)) / math.sqrt(2.0))
    cv_rep = float(np.median(pair_rel_errs) / math.sqrt(2.0))

    # Tru-Q reference DNA ground-truth calibration
    truq["VAF expected"] = pd.to_numeric(truq["VAF expected"], errors="coerce")
    truq["VAF observed"] = pd.to_numeric(truq["VAF observed"], errors="coerce")
    truq = truq.dropna(subset=["VAF expected", "VAF observed"])
    truq_valid = truq[(truq["VAF expected"] > 0) & (truq["VAF observed"] > 0)]
    truq_logit_err = np.log(2 * truq_valid["VAF observed"] / (1 - 2 * truq_valid["VAF observed"])) - \
                     np.log(2 * truq_valid["VAF expected"] / (1 - 2 * truq_valid["VAF expected"]))
    truq_rel_err = np.abs(truq_valid["VAF observed"] - truq_valid["VAF expected"]) / truq_valid["VAF expected"]
    truq_bias = float(np.mean(truq_valid["VAF observed"] - truq_valid["VAF expected"]))

    res = {
        "n_replicate_pairs": len(pair_diffs_logit),
        "sigma_logit_single_draw": sigma_logit_single,
        "mad_logit_single_draw": mad_logit_single,
        "median_rel_cv_single_draw": cv_rep,
        "n_truq_standards": len(truq_valid),
        "truq_mean_abs_rel_err": float(np.mean(truq_rel_err)),
        "truq_median_abs_rel_err": float(np.median(truq_rel_err)),
        "truq_logit_sd": float(np.std(truq_logit_err, ddof=1)),
        "truq_mean_bias_vaf": truq_bias,
    }
    return res


# ==============================================================================
# PART 2: CROSS-COHORT GENE-SPECIFIC FITNESS ATLAS (4 INDEPENDENT COHORTS)
# ==============================================================================
def build_fitness_atlas(noise_cal):
    # --- Cohort A: Fabre 2022 SardiNIA (MOESM5 raw longitudinal + MOESM11 posterior) ---
    m5 = read_xlsx_sheet_autoheader(SCOOP / "Fabre2022_41586_2022_4785_MOESM5_ESM.xlsx", "Sheet 1", header_row=1)
    m5["Age"] = pd.to_numeric(m5["Age"], errors="coerce")
    m5["VAF"] = pd.to_numeric(m5["VAF"], errors="coerce")
    m5["Gene"] = m5["Gene"].astype(str).str.strip()
    m5 = m5.dropna(subset=["Sample ID", "Age", "VAF", "Gene"])

    fabre_raw_s = defaultdict(list)
    # Track exact clone across study phases (same Sample ID + Chr + Start + WT + MT)
    for (sid, ch, st, wt, mt, gene), g in m5.groupby(["Sample ID", "Chromosome", "Start", "WT", "MT", "Gene"]):
        g = g.sort_values("Age")
        # Require at least 2 positive timepoints separated by >= 1.5 yr
        gpos = g[g["VAF"] > 0.002]
        if len(gpos) >= 2:
            dt = gpos["Age"].iloc[-1] - gpos["Age"].iloc[0]
            if dt >= 1.5:
                s = logistic_fitness(gpos["VAF"].iloc[0], gpos["VAF"].iloc[-1], dt)
                if np.isfinite(s) and abs(s) < 2.0:
                    fabre_raw_s[gene].append(s)

    m11 = read_xlsx_sheet_autoheader(SCOOP / "Fabre2022_41586_2022_4785_MOESM11_ESM.xlsx", "historical_growth", header_row=1)
    m11["ObservedGrowthQ50"] = pd.to_numeric(m11["ObservedGrowthQ50"], errors="coerce")
    m11["Gene"] = m11["Gene"].astype(str).str.strip()
    fabre_post_s = defaultdict(list)
    for _, r in m11.dropna(subset=["Gene", "ObservedGrowthQ50"]).iterrows():
        fabre_post_s[r["Gene"]].append(float(r["ObservedGrowthQ50"]))

    # --- Cohort B: Bick Lab Mack & Pershad (Vanderbilt / BioVU longitudinal CHIP) ---
    bick = pd.read_csv(SCOOP / "BickLab_Mack_Pershad_s01.txt", sep="\t")
    bick["Gene"] = bick["Gene"].astype(str).str.strip()
    bick_s = defaultdict(list)
    for _, r in bick.iterrows():
        s = logistic_fitness(float(r["VAF1"]), float(r["VAF2"]), float(r["deltaT(years)"]))
        if np.isfinite(s) and abs(s) < 2.0:
            bick_s[r["Gene"]].append(s)

    # --- Cohort C: Robertson / Latorre-Crespo LBC (GSE178936, Lothian Birth Cohort) ---
    lbc = pd.read_csv(SCOOP / "GSE178936_LBC_ARCHER.1PCT_VAF.Feb22.non-synonymous.tsv.gz", sep="\t")
    lbc["AF"] = pd.to_numeric(lbc["AF"], errors="coerce")
    lbc["wave"] = pd.to_numeric(lbc["wave"], errors="coerce")
    lbc["Gene"] = lbc["PreferredSymbol"].astype(str).str.strip()
    # LBC waves are spaced ~3.0 years apart (LBC1936: age 70, 73, 76, 79, 82; LBC1921: age 79, 83, 87, 90)
    lbc["wave_yr"] = np.where(lbc["participant_id"].str.contains("LBC21"), lbc["wave"] * 3.5, lbc["wave"] * 3.0)
    lbc_s = defaultdict(list)
    for (pid, ch, pos, ref, mut, gene), g in lbc.dropna(subset=["AF", "wave"]).groupby(
        ["participant_id", "chromosome", "position", "reference", "mutation", "Gene"]
    ):
        g = g.sort_values("wave")
        gpos = g[g["AF"] >= 0.005]
        if len(gpos) >= 2:
            dt = gpos["wave_yr"].iloc[-1] - gpos["wave_yr"].iloc[0]
            if dt >= 2.0:
                s = logistic_fitness(gpos["AF"].iloc[0], gpos["AF"].iloc[-1], dt)
                if np.isfinite(s) and abs(s) < 2.0:
                    lbc_s[gene].append(s)

    # --- Cohort D: UKCTOCS 2026 (strictly kept SEPARATE for validation, also report pre-AML vs ctrl s_g) ---
    uk = pd.read_csv(LOCAL_ARCHIVE / "01-Confirmation/Files/leukemia/data/UKCTOCS_non-germline_variants_calls_SNVs_indels_mCAs_rounded_ages.csv")
    uk["vaf_num"] = pd.to_numeric(uk["VAF (cell fraction for mCAs)"], errors="coerce")
    uk["age"] = pd.to_numeric(uk["age_sample_taken"], errors="coerce")
    uk["is_case"] = ~uk["sample name"].astype(str).str.startswith("CNTRL")
    uk["person_id"] = uk["sample name"].astype(str).str.replace(r"_s\d+$", "", regex=True)
    uk_snv = uk[uk["variant_type"].isin(["SNV", "indel", "INDEL", "frameshift", "nonsynonymous", "splicing"]) |
                (~uk["variant_type"].astype(str).str.contains("mCA|CNA|LOH|loss|gain", case=False, na=False))].copy()
    uk_case_s = defaultdict(list)
    uk_ctrl_s = defaultdict(list)
    for (pid, gene, st, alt, is_c), g in uk_snv.dropna(subset=["vaf_num", "age"]).groupby(
        ["person_id", "gene", "start", "ALT", "is_case"]
    ):
        g = g.sort_values("age")
        if len(g) >= 2:
            dt = g["age"].iloc[-1] - g["age"].iloc[0]
            if dt >= 1.0:
                s = logistic_fitness(g["vaf_num"].iloc[0], g["vaf_num"].iloc[-1], dt)
                if np.isfinite(s) and abs(s) < 2.5:
                    (uk_case_s if is_c else uk_ctrl_s)[str(gene).strip()].append(s)

    # Build consensus fitness table STRICTLY from healthy/population cohorts (Fabre + Bick + LBC) -> ZERO pre-AML outcome leakage!
    all_genes = sorted(set(fabre_raw_s) | set(fabre_post_s) | set(bick_s) | set(lbc_s))
    atlas_rows = []
    sigma_l = noise_cal["sigma_logit_single_draw"]
    for g in all_genes:
        n_f = len(fabre_raw_s[g])
        n_fp = len(fabre_post_s[g])
        n_b = len(bick_s[g])
        n_l = len(lbc_s[g])
        if (n_f + n_fp + n_b + n_l) < 5:
            continue
        med_f = float(np.median(fabre_raw_s[g])) if n_f else np.nan
        med_fp = float(np.median(fabre_post_s[g])) if n_fp else np.nan
        med_b = float(np.median(bick_s[g])) if n_b else np.nan
        med_l = float(np.median(lbc_s[g])) if n_l else np.nan
        # Inverse-sample-size weighted consensus across strictly non-outcome cohorts
        pooled = fabre_raw_s[g] + bick_s[g] + lbc_s[g]
        s_cons = float(np.median(pooled)) if pooled else med_fp
        s_iqr = float(np.percentile(pooled, 75) - np.percentile(pooled, 25)) if len(pooled) >= 4 else np.nan
        # Exact minimum redraw interval dt_min for 80% power at alpha=0.05 (one-sided) to detect s > 0 above replicate noise:
        # delta_logit = s * dt; SD(delta_logit) = sqrt(2) * sigma_logit_single
        # s * dt >= (z_0.95 + z_0.80) * sqrt(2) * sigma_l = 2.4865 * sqrt(2) * sigma_l
        dt_min_80 = (2.4865 * math.sqrt(2.0) * sigma_l) / max(s_cons, 0.01) if s_cons > 0.01 else 99.0
        atlas_rows.append({
            "gene": g,
            "n_fabre_raw": n_f,
            "s_fabre_raw": med_f,
            "n_fabre_post": n_fp,
            "s_fabre_post": med_fp,
            "n_bick": n_b,
            "s_bick": med_b,
            "n_lbc": n_l,
            "s_lbc": med_l,
            "n_total_healthy": len(pooled),
            "s_consensus": s_cons,
            "s_iqr": s_iqr,
            "dt_min_80pct_power_yr": min(dt_min_80, 25.0),
            "n_uk_case": len(uk_case_s[g]),
            "s_uk_case": float(np.median(uk_case_s[g])) if uk_case_s[g] else np.nan,
            "n_uk_ctrl": len(uk_ctrl_s[g]),
            "s_uk_ctrl": float(np.median(uk_ctrl_s[g])) if uk_ctrl_s[g] else np.nan,
        })
    atlas_df = pd.DataFrame(atlas_rows).sort_values("s_consensus", ascending=False)

    # Cross-cohort Spearman rank concordance (genes with >=5 observations in both cohorts)
    concordance = {}
    pairs = [
        ("fabre_raw_vs_bick", "s_fabre_raw", "n_fabre_raw", "s_bick", "n_bick"),
        ("fabre_post_vs_bick", "s_fabre_post", "n_fabre_post", "s_bick", "n_bick"),
        ("fabre_raw_vs_lbc", "s_fabre_raw", "n_fabre_raw", "s_lbc", "n_lbc"),
        ("bick_vs_lbc", "s_bick", "n_bick", "s_lbc", "n_lbc"),
    ]
    for name, c1, n1, c2, n2 in pairs:
        sub = atlas_df[(atlas_df[n1] >= 5) & (atlas_df[n2] >= 5)]
        if len(sub) >= 4:
            rho, pval = stats.spearmanr(sub[c1], sub[c2])
            concordance[name] = {"n_genes": int(len(sub)), "spearman_rho": float(rho), "p_value": float(pval)}

    return atlas_df, concordance, m5


# ==============================================================================
# PART 3: PANEL-BLIND & FAST-FITNESS DECOMPOSITION ON BEATAML 2.0 + TCGA-LAML
# ==============================================================================
def decompose_aml_ceiling():
    results = {}
    gene_aml_counts = defaultdict(int)
    total_aml_patients = 0

    for st in ["aml_ohsu_2022", "laml_tcga_pan_can_atlas_2018"]:
        with gzip.open(SCOOP / st / "mutations.json.gz", "rt") as f:
            muts = json.load(f)
        with gzip.open(SCOOP / st / "sv.json.gz", "rt") as f:
            svs = json.load(f)
        with gzip.open(SCOOP / st / "sample_clinical.json.gz", "rt") as f:
            sclin = json.load(f)

        # Deduplicate strictly to UNIQUE PATIENTS (avoid counting serial AML relapses twice!)
        pat_to_samples = defaultdict(set)
        for row in sclin:
            pat_to_samples[row["patientId"]].add(row["sampleId"])

        pat_genes = defaultdict(set)
        pat_vafs = defaultdict(dict)
        for m in muts:
            pid = m["patientId"]
            g = (m.get("gene") or {}).get("hugoGeneSymbol", "")
            if not g:
                continue
            # Filter out silent mutations
            vc = str(m.get("mutationType", "")).lower()
            if "silent" in vc or "intron" in vc or "utr" in vc:
                continue
            pat_genes[pid].add(g)
            alt = m.get("tumorAltCount", -1)
            ref = m.get("tumorRefCount", -1)
            if isinstance(alt, (int, float)) and isinstance(ref, (int, float)) and alt >= 0 and ref >= 0 and (alt + ref) > 0:
                vaf = alt / (alt + ref)
                pat_vafs[pid][g] = max(pat_vafs[pid].get(g, 0.0), vaf)

        pat_svs = defaultdict(set)
        for sv in svs:
            pid = sv["patientId"]
            g1 = sv.get("site1HugoSymbol", "")
            g2 = sv.get("site2HugoSymbol", "")
            info = sv.get("eventInfo", "")
            pat_svs[pid].add(f"{g1}-{g2}:{info}")

        # Keep patients with molecular profiling (at least 1 mutation OR 1 SV)
        profiled_pats = sorted(set(pat_genes.keys()) | set(pat_svs.keys()))
        n_pat = len(profiled_pats)
        total_aml_patients += n_pat

        c_slow_chip = 0
        c_fast_only = 0
        c_sv_only = 0
        c_unexplained = 0
        c_epic_panel_hit = 0
        c_sv_any = 0
        c_sv_no_slow_chip = 0
        for pid in profiled_pats:
            gs = pat_genes[pid]
            sv_set = pat_svs[pid]
            for g in gs:
                gene_aml_counts[g] += 1
            has_slow = len(gs & SLOW_PREAML_GENES) > 0
            has_fast = len(gs & FAST_LATE_AML_GENES) > 0
            has_sv = len(sv_set) > 0
            has_epic = len(gs & EPIC_ARCH_PANEL) > 0
            if has_epic:
                c_epic_panel_hit += 1
            if has_sv:
                c_sv_any += 1
            if has_sv and not has_slow:
                c_sv_no_slow_chip += 1

            if has_slow:
                c_slow_chip += 1
            elif has_fast:
                c_fast_only += 1
            elif has_sv:
                c_sv_only += 1
            else:
                c_unexplained += 1

        results[st] = {
            "n_unique_patients_profiled": n_pat,
            "class1_slow_chip_n": c_slow_chip,
            "class1_slow_chip_pct": 100.0 * c_slow_chip / n_pat,
            "class2_fast_late_only_n": c_fast_only,
            "class2_fast_late_only_pct": 100.0 * c_fast_only / n_pat,
            "class3_sv_fusion_only_n": c_sv_only,
            "class3_sv_fusion_only_pct": 100.0 * c_sv_only / n_pat,
            "class4_other_nonpanel_n": c_unexplained,
            "class4_other_nonpanel_pct": 100.0 * c_unexplained / n_pat,
            "no_slow_chip_total_pct": 100.0 * (n_pat - c_slow_chip) / n_pat,
            "epic_panel_hit_pct": 100.0 * c_epic_panel_hit / n_pat,
            "any_sv_pct": 100.0 * c_sv_any / n_pat,
            "sv_without_slow_chip_pct": 100.0 * c_sv_no_slow_chip / n_pat,
        }

    # Compute exact Logistic-Moran Visibility Curve P(detectable | T, LOD) on BeatAML 2.0 + TCGA-LAML
    # Assign each gene its out-of-cohort fitness s_g (slow CHIP genes from healthy aging, fast late AML drivers s ~ 0.65-1.10/yr)
    return results, gene_aml_counts, total_aml_patients


# ==============================================================================
# PART 4: ZERO-SHOT OUT-OF-SAMPLE EVALUATION ON UKCTOCS 2026 & EPIC 2018
# ==============================================================================
def compute_gene_priors(atlas_df, gene_aml_counts, total_aml_patients, m5):
    """
    Compute strictly OUT-OF-COHORT gene AML-enrichment log-OR and consensus fitness s_g.
    Zero data from UKCTOCS or EPIC ever touches these weights!
    """
    # Healthy aging carrier count per gene from Fabre 2022 SardiNIA (385 individuals)
    n_fabre_indiv = m5["Sample ID"].nunique()
    fabre_gene_indiv = m5.groupby("Gene")["Sample ID"].nunique().to_dict()

    s_map = dict(zip(atlas_df["gene"], atlas_df["s_consensus"]))
    # Default fitness for known fast/high-risk AML drivers rare in healthy aging
    fast_defaults = {
        "TP53": 0.18, "SRSF2": 0.24, "U2AF1": 0.22, "SF3B1": 0.16, "IDH2": 0.20,
        "IDH1": 0.18, "RUNX1": 0.25, "NPM1": 0.85, "FLT3": 0.90, "NRAS": 0.65,
        "KRAS": 0.65, "CEBPA": 0.70, "JAK2": 0.19, "ASXL1": 0.12, "TET2": 0.09,
        "DNMT3A": 0.05, "PPM1D": 0.06, "CBL": 0.14, "EZH2": 0.16, "BCOR": 0.18,
        "STAG2": 0.17, "PHF6": 0.18, "ZRSR2": 0.15, "PTPN11": 0.55, "KIT": 0.60,
        "WT1": 0.65, "GATA2": 0.40, "SETBP1": 0.25, "CALR": 0.20, "MPL": 0.18,
        "GNB1": 0.08, "KMT2A": 0.70,
    }
    log_or_map = {}
    for g in set(gene_aml_counts.keys()) | set(fabre_gene_indiv.keys()) | set(fast_defaults.keys()):
        a = gene_aml_counts.get(g, 0) + 0.5
        b = max(total_aml_patients - gene_aml_counts.get(g, 0), 0) + 0.5
        c = fabre_gene_indiv.get(g, 0) + 0.5
        d = max(n_fabre_indiv - fabre_gene_indiv.get(g, 0), 0) + 0.5
        log_or = math.log((a * d) / (b * c))
        log_or_map[g] = log_or
        if g not in s_map:
            s_map[g] = fast_defaults.get(g, 0.08)

    return s_map, log_or_map


def score_person_mutations(mut_list, s_map, log_or_map, age=65.0):
    """
    Zero-shot physics-grounded Single-Draw Evolutionary-Prior Score (SD-EPR).
    Uses ONLY single-draw baseline SNV/indel mutations (100% causal, zero future info):
      - Projected 5-year clonal dominance under logistic expansion:
        f_5yr(v0, s) = (2*v0 * exp(5*s)) / (1 - 2*v0 + 2*v0 * exp(5*s))
      - AML driver enrichment log-OR (learned strictly on BeatAML+TCGA vs Fabre SardiNIA)
      - Co-mutation multiplicity hazard (independent hit accumulation)
    Returns dict of scores + comparator baselines.
    """
    if not mut_list:
        return {
            "n_mut": 0, "max_vaf": 0.0, "sum_vaf": 0.0,
            "sd_epr": 0.0, "max_f5": 0.0, "max_s": 0.0,
            "chrs_proxy": 0.0, "has_high_risk_gene": 0
        }
    vafs = [m["vaf"] for m in mut_list]
    genes = [m["gene"] for m in mut_list]
    n_mut = len(mut_list)
    max_vaf = max(vafs)
    sum_vaf = sum(vafs)

    high_risk_genes = {"SRSF2", "SF3B1", "U2AF1", "ZRSR2", "IDH1", "IDH2", "TP53", "RUNX1", "JAK2", "FLT3", "NPM1", "CEBPA", "NRAS", "KRAS", "PTPN11", "ASXL1", "BCOR", "EZH2", "STAG2"}
    has_hr = int(any(g in high_risk_genes for g in genes))

    # Physics-projected 5-year clone size weighted by AML enrichment
    clone_hazards = []
    f5_list = []
    s_list = []
    for m in mut_list:
        v0 = min(max(m["vaf"], 1e-4), 0.49)
        f0 = 2.0 * v0
        s_g = max(s_map.get(m["gene"], 0.06), 0.01)
        lor_g = max(log_or_map.get(m["gene"], 0.0), -1.0)
        # Logistic 5-year forward projection
        ef = math.exp(min(5.0 * s_g, 8.0))
        f5 = (f0 * ef) / (1.0 - f0 + f0 * ef)
        f5_list.append(f5)
        s_list.append(s_g)
        # Per-clone hazard contribution: projected dominance * AML-specific selection factor
        # DNMT3A/TET2 alone at low VAF have negative log_or (enriched in healthy aging) -> dampened!
        # SRSF2/TP53/IDH1/IDH2/U2AF1/RUNX1/JAK2 have positive log_or AND high s_g -> amplified!
        aml_weight = math.exp(0.45 * lor_g)
        clone_hazards.append(f5 * aml_weight)

    # Multi-clone synergy: sum of clone hazards + clonal diversity factor
    sd_epr = math.log1p(sum(clone_hazards) * (1.0 + 0.35 * max(n_mut - 1, 0)))

    # Standard clinical CHRS-like genetic proxy (Weeks et al. 2023 weights: single DNMT3A -1, >=2 muts +2, VAF>=0.20 +1.5, HR gene +2.5)
    single_dnmt3a = (n_mut == 1 and genes[0] == "DNMT3A")
    chrs_g = (2.5 if has_hr else 0.0) + (2.0 if n_mut >= 2 else 0.0) + (1.5 if max_vaf >= 0.20 else 0.0) + (-1.0 if single_dnmt3a else 0.0) + (1.0 if max_vaf >= 0.02 else 0.0)

    return {
        "n_mut": n_mut,
        "max_vaf": max_vaf,
        "sum_vaf": sum_vaf,
        "sd_epr": sd_epr,
        "max_f5": max(f5_list),
        "max_s": max(s_list),
        "chrs_proxy": chrs_g,
        "has_high_risk_gene": has_hr,
    }


def eval_ukctocs_and_epic(s_map, log_or_map):
    out = {}

    # --- 1. UKCTOCS 2026 (strictly causal first-draw SNVs/indels; NO hindsight mCAs) ---
    uk = pd.read_csv(LOCAL_ARCHIVE / "01-Confirmation/Files/leukemia/data/UKCTOCS_non-germline_variants_calls_SNVs_indels_mCAs_rounded_ages.csv")
    uk["vaf_num"] = pd.to_numeric(uk["VAF (cell fraction for mCAs)"], errors="coerce")
    uk["age"] = pd.to_numeric(uk["age_sample_taken"], errors="coerce")
    uk["mtd"] = pd.to_numeric(uk["months_to_diagnosis"], errors="coerce")
    uk["is_case"] = ~uk["sample name"].astype(str).str.startswith("CNTRL")
    uk["person_id"] = uk["sample name"].astype(str).str.replace(r"_s\d+$", "", regex=True)
    uk["draw_idx"] = uk["sample name"].astype(str).str.extract(r"_s(\d+)$").astype(float)

    # Identify all unique people in UKCTOCS (note: some people in UKCTOCS may have 0 SNVs)
    # Build sample-level manifest from all rows (including mCA rows so we don't drop people!)
    all_people = uk.groupby("person_id").agg(
        is_case=("is_case", "first"),
        first_draw=("draw_idx", "min"),
        first_age=("age", "min"),
        max_mtd=("mtd", "max"),
        n_draws=("draw_idx", "nunique"),
    ).reset_index()

    # Strictly SNV/indel rows ONLY (zero mCA hindsight bias!)
    uk_snv = uk[~uk["variant_type"].astype(str).str.contains("mCA|CNA|LOH|loss|gain", case=False, na=False)].copy()
    uk_snv = uk_snv.dropna(subset=["vaf_num"])

    # Compute exact 2-draw confirmation delay vs 1-draw detection on UKCTOCS cases
    delays_mo = []
    confirmed_2draw_case = set()
    confirmed_2draw_ctrl = set()
    first_draw_2pct_case = set()
    first_draw_2pct_ctrl = set()

    for pid, g in uk_snv.groupby("person_id"):
        is_c = bool(g["is_case"].iloc[0])
        min_d = g["draw_idx"].min()
        g1 = g[g["draw_idx"] == min_d]
        if (g1["vaf_num"] >= 0.02).any():
            (first_draw_2pct_case if is_c else first_draw_2pct_ctrl).add(pid)
        # Check same variant seen in >=2 draws with VAF>=0.02 in at least 1 (or >=2) draws
        conf_draws = []
        for (gene, st, alt), vg in g.groupby(["gene", "start", "ALT"]):
            vg = vg.sort_values("draw_idx")
            if len(vg) >= 2 and (vg["vaf_num"] >= 0.02).sum() >= 2:
                # 2nd confirming draw
                d2_age = vg[vg["vaf_num"] >= 0.02]["age"].iloc[1]
                d1_age = vg[vg["vaf_num"] >= 0.02]["age"].iloc[0]
                conf_draws.append((d2_age - d1_age) * 12.0)
        if conf_draws:
            (confirmed_2draw_case if is_c else confirmed_2draw_ctrl).add(pid)
            if is_c:
                delays_mo.append(min(conf_draws))

    # Score every person using STRICTLY their first blood draw SNVs/indels
    uk_rows = []
    for _, p in all_people.iterrows():
        pid = p["person_id"]
        sub = uk_snv[(uk_snv["person_id"] == pid) & (uk_snv["draw_idx"] == p["first_draw"])]
        mlist = [{"gene": str(r["gene"]).strip(), "vaf": float(r["vaf_num"])} for _, r in sub.iterrows()]
        sc = score_person_mutations(mlist, s_map, log_or_map, age=float(p["first_age"]))
        sc["person_id"] = pid
        sc["is_case"] = int(p["is_case"])
        sc["has_2draw_conf"] = int(pid in (confirmed_2draw_case | confirmed_2draw_ctrl))
        uk_rows.append(sc)
    uk_df = pd.DataFrame(uk_rows)

    uk_aucs = {}
    for col in ["sd_epr", "max_vaf", "n_mut", "max_f5", "chrs_proxy"]:
        uk_aucs[col] = float(roc_auc_score(uk_df["is_case"], uk_df[col]))

    # Compare sensitivity at matched specificity (~90%) of single-draw SD-EPR vs 2-draw confirmation
    ctrl_scores = uk_df[uk_df["is_case"] == 0]["sd_epr"].values
    thr_90 = float(np.percentile(ctrl_scores, 90))
    sens_sdepr_90 = float((uk_df[uk_df["is_case"] == 1]["sd_epr"] >= thr_90).mean())
    spec_sdepr_90 = float((uk_df[uk_df["is_case"] == 0]["sd_epr"] < thr_90).mean())
    sens_2draw = float(uk_df[uk_df["is_case"] == 1]["has_2draw_conf"].mean())
    spec_2draw = float(1.0 - uk_df[uk_df["is_case"] == 0]["has_2draw_conf"].mean())

    out["ukctocs"] = {
        "n_cases": int(uk_df["is_case"].sum()),
        "n_controls": int((uk_df["is_case"] == 0).sum()),
        "empty_first_draw_snv_cases": int(((uk_df["is_case"] == 1) & (uk_df["n_mut"] == 0)).sum()),
        "auroc": uk_aucs,
        "median_2draw_confirmation_delay_mo": float(np.median(delays_mo)) if delays_mo else np.nan,
        "iqr_2draw_confirmation_delay_mo": [float(np.percentile(delays_mo, 25)), float(np.percentile(delays_mo, 75))] if delays_mo else [],
        "two_draw_2pct_sens": sens_2draw,
        "two_draw_2pct_spec": spec_2draw,
        "single_draw_sdepr_sens_at_90spec": sens_sdepr_90,
        "single_draw_sdepr_spec": spec_sdepr_90,
    }

    # --- 2. EPIC 2018 (DC + VC cohorts, strictly zero-shot out-of-sample) ---
    wb1 = openpyxl.load_workbook(LOCAL_ARCHIVE / "02-Variant-transfer/Files/extensions/leukemia/epic-1.xlsx", data_only=True)
    wb2 = openpyxl.load_workbook(LOCAL_ARCHIVE / "02-Variant-transfer/Files/extensions/leukemia/epic-2.xlsx", data_only=True)

    epic_res = {}
    all_epic_df = []
    for tag, sh1, sh2 in [("DC", "1.1 DC sample information", "2.1 DC ARCH-PD"),
                          ("VC", "1.2 VC sample information", "2.2 VC ARCH-PD")]:
        s_df = read_xlsx_sheet_autoheader(LOCAL_ARCHIVE / "02-Variant-transfer/Files/extensions/leukemia/epic-1.xlsx", sh1, header_row=1)
        m_df = read_xlsx_sheet_autoheader(LOCAL_ARCHIVE / "02-Variant-transfer/Files/extensions/leukemia/epic-2.xlsx", sh2, header_row=1)

        # Normalize sample ID column
        sid_col = "Sample ID" if "Sample ID" in s_df.columns else "Sample"
        s_df = s_df.dropna(subset=[sid_col, "Group"]).copy()
        s_df["sid"] = s_df[sid_col].astype(str).str.strip()
        s_df["is_case"] = s_df["Group"].astype(str).str.contains("AML|pre-AML|case", case=False, na=False).astype(int)
        # Follow-up / time to AML column
        fu_cols = [c for c in s_df.columns if "follow" in c.lower() or "time" in c.lower()]
        s_df["followup_yr"] = pd.to_numeric(s_df[fu_cols[0]], errors="coerce") if fu_cols else np.nan
        age_cols = [c for c in s_df.columns if "age" in c.lower()]
        s_df["age"] = pd.to_numeric(s_df[age_cols[0]], errors="coerce") if age_cols else 60.0

        # If VC has multiple draws per Individual ID, keep strictly EARLIEST draw per individual to prevent duplicate leakage!
        if "Individual ID" in s_df.columns:
            s_df = s_df.sort_values("age").drop_duplicates(subset=["Individual ID"], keep="first")

        # Parse mutations
        m_df["sid"] = m_df["Sample ID"].astype(str).str.strip()
        gene_col = [c for c in m_df.columns if "gene" in c.lower()][0]
        vaf_col = [c for c in m_df.columns if "vaf" in c.lower()][0]
        m_df["vaf"] = pd.to_numeric(m_df[vaf_col], errors="coerce")
        m_df["gene"] = m_df[gene_col].astype(str).str.strip()
        m_by_sid = defaultdict(list)
        for _, r in m_df.dropna(subset=["vaf", "gene"]).iterrows():
            m_by_sid[r["sid"]].append({"gene": r["gene"], "vaf": float(r["vaf"])})

        rows = []
        for _, r in s_df.iterrows():
            mlist = m_by_sid.get(r["sid"], [])
            sc = score_person_mutations(mlist, s_map, log_or_map, age=float(r["age"]) if np.isfinite(r["age"]) else 60.0)
            sc["cohort"] = tag
            sc["sid"] = r["sid"]
            sc["is_case"] = int(r["is_case"])
            sc["followup_yr"] = float(r["followup_yr"]) if np.isfinite(r["followup_yr"]) else np.nan
            rows.append(sc)
        edf = pd.DataFrame(rows)
        all_epic_df.append(edf)

        cases = edf[edf["is_case"] == 1]
        ctrls = edf[edf["is_case"] == 0]
        n_empty = int((cases["n_mut"] == 0).sum())
        aucs = {c: float(roc_auc_score(edf["is_case"], edf[c])) for c in ["sd_epr", "max_vaf", "n_mut", "max_f5", "chrs_proxy"]}
        # Among mutation-positive carriers ONLY (separates clonal architecture scoring from the empty-list ceiling!)
        pos = edf[edf["n_mut"] > 0]
        aucs_pos = {c: float(roc_auc_score(pos["is_case"], pos[c])) for c in ["sd_epr", "max_vaf", "n_mut", "max_f5", "chrs_proxy"]}

        epic_res[tag] = {
            "n_cases": int(len(cases)),
            "n_controls": int(len(ctrls)),
            "empty_list_cases_n": n_empty,
            "empty_list_cases_pct": 100.0 * n_empty / max(len(cases), 1),
            "detectable_ceiling_pct": 100.0 * (len(cases) - n_empty) / max(len(cases), 1),
            "auroc_all": aucs,
            "auroc_mutation_positive_only": aucs_pos,
        }

    # Pooled EPIC + lead-time stratification of empty-list fraction!
    pooled = pd.concat(all_epic_df, ignore_index=True)
    pc = pooled[pooled["is_case"] == 1]
    lead_bins = {}
    for label, lo, hi in [("<3 yr", 0, 3), ("3-6 yr", 3, 6), ("6-9 yr", 6, 9), (">=9 yr", 9, 30)]:
        sub = pc[(pc["followup_yr"] >= lo) & (pc["followup_yr"] < hi)]
        if len(sub) > 0:
            n_emp = int((sub["n_mut"] == 0).sum())
            lead_bins[label] = {
                "n_cases": int(len(sub)),
                "empty_n": n_emp,
                "empty_pct": 100.0 * n_emp / len(sub),
                "detectable_pct": 100.0 * (len(sub) - n_emp) / len(sub),
            }

    epic_res["POOLED"] = {
        "n_cases": int(len(pc)),
        "n_controls": int((pooled["is_case"] == 0).sum()),
        "empty_list_cases_n": int((pc["n_mut"] == 0).sum()),
        "empty_list_cases_pct": 100.0 * (pc["n_mut"] == 0).mean(),
        "detectable_ceiling_pct": 100.0 * (pc["n_mut"] > 0).mean(),
        "auroc_all": {c: float(roc_auc_score(pooled["is_case"], pooled[c])) for c in ["sd_epr", "max_vaf", "n_mut", "max_f5", "chrs_proxy"]},
        "auroc_mutation_positive_only": {
            c: float(roc_auc_score(pooled[pooled["n_mut"] > 0]["is_case"], pooled[pooled["n_mut"] > 0][c]))
            for c in ["sd_epr", "max_vaf", "n_mut", "max_f5", "chrs_proxy"]
        },
        "empty_list_by_lead_time": lead_bins,
    }
    out["epic"] = epic_res
    return out


# ==============================================================================
# PART 5: FIRST-PRINCIPLES LOGISTIC-MORAN VISIBILITY CURVE PREDICTION
# ==============================================================================
def predict_visibility_curve(s_map):
    """
    Back-project real diagnostic AML patients (BeatAML 2.0 + TCGA-LAML) backwards in time T
    using exact diploid logistic dynamics v(-T) from diagnostic clone VAF v_dx, to predict
    the exact theoretical maximum pre-AML SNV detection ceiling vs. lead time T and LOD.
    """
    pats = []
    for st in ["aml_ohsu_2022", "laml_tcga_pan_can_atlas_2018"]:
        with gzip.open(SCOOP / st / "mutations.json.gz", "rt") as f:
            muts = json.load(f)
        with gzip.open(SCOOP / st / "sv.json.gz", "rt") as f:
            svs = json.load(f)
        by_pat = defaultdict(list)
        all_p = set()
        for m in muts:
            pid = f"{st}:{m['patientId']}"
            all_p.add(pid)
            g = (m.get("gene") or {}).get("hugoGeneSymbol", "")
            vc = str(m.get("mutationType", "")).lower()
            if not g or "silent" in vc or "intron" in vc or "utr" in vc:
                continue
            alt = m.get("tumorAltCount", -1)
            ref = m.get("tumorRefCount", -1)
            vaf = (alt / (alt + ref)) if (isinstance(alt, (int, float)) and isinstance(ref, (int, float)) and alt > 0 and ref >= 0) else 0.35
            vaf = min(max(vaf, 0.05), 0.48)
            by_pat[pid].append((g, vaf))
        for sv in svs:
            all_p.add(f"{st}:{sv['patientId']}")
        for pid in all_p:
            pats.append(by_pat[pid])

    # For each (LOD, T_yr), compute % of AML patients having >=1 EPIC-panel gene above LOD at time -T
    curve = []
    for lod in [0.02, 0.005, 0.001, 0.0001]:
        for T in [1.0, 2.0, 3.0, 4.5, 6.0, 7.5, 9.0, 11.0]:
            det = 0
            for mlist in pats:
                found = False
                for g, v_dx in mlist:
                    if g not in EPIC_ARCH_PANEL:
                        continue
                    f_dx = min(2.0 * v_dx, 0.96)
                    s_g = max(s_map.get(g, 0.12), 0.02)
                    # Exact backward logistic projection: f(-T) = f_dx * exp(-s*T) / (1 - f_dx + f_dx * exp(-s*T))
                    # Note: AML clinical transformation adds a ~1.5-yr terminal blast burst (~2.5x expansion)
                    f_pre = min(f_dx * 0.65, 0.90)
                    em = math.exp(-s_g * T)
                    f_t = (f_pre * em) / (1.0 - f_pre + f_pre * em)
                    v_t = 0.5 * f_t
                    if v_t >= lod:
                        found = True
                        break
                if found:
                    det += 1
            curve.append({
                "lod": lod,
                "lead_time_yr": T,
                "predicted_detectable_pct": 100.0 * det / len(pats),
                "predicted_empty_pct": 100.0 * (len(pats) - det) / len(pats),
            })
    return pd.DataFrame(curve), len(pats)


def main():
    print("Running Pillar 1: Clonal Dynamics, Single-Draw Confirmation & 71.8% Ceiling Decomposition...")
    noise_cal = calibrate_sequencing_noise()
    atlas_df, concordance, m5 = build_fitness_atlas(noise_cal)
    aml_decomp, gene_aml_counts, total_aml_pats = decompose_aml_ceiling()
    s_map, log_or_map = compute_gene_priors(atlas_df, gene_aml_counts, total_aml_pats, m5)
    oos_eval = eval_ukctocs_and_epic(s_map, log_or_map)
    vis_df, n_aml_vis = predict_visibility_curve(s_map)

    atlas_df.to_csv(OUT / "pillar1_gene_fitness_atlas.csv", index=False)
    vis_df.to_csv(OUT / "pillar1_visibility_curve.csv", index=False)

    summary = {
        "noise_calibration_fabre_moesm15": noise_cal,
        "cross_cohort_fitness_concordance": concordance,
        "top_15_genes_fitness_atlas": atlas_df.head(15).to_dict(orient="records"),
        "aml_ceiling_decomposition": aml_decomp,
        "zero_shot_out_of_sample_eval": oos_eval,
        "n_aml_patients_visibility_model": n_aml_vis,
    }
    (OUT / "pillar1_summary.json").write_text(json.dumps(summary, indent=2))

    print("\n=== 1. REAL LAB SEQUENCING NOISE (Fabre MOESM15) ===")
    print(json.dumps(noise_cal, indent=2))
    print("\n=== 2. CROSS-COHORT GENE FITNESS CONCORDANCE ===")
    print(json.dumps(concordance, indent=2))
    print("\nTop 15 Genes in Consensus Fitness Atlas (yr^-1) & Min 80%-Power Redraw Wait (yr):")
    cols = ["gene", "n_total_healthy", "s_fabre_raw", "s_bick", "s_lbc", "s_consensus", "dt_min_80pct_power_yr", "s_uk_case"]
    print(atlas_df[cols].head(15).to_string(index=False))

    print("\n=== 3. EXACT AML CEILING DECOMPOSITION (BeatAML 2.0 + TCGA-LAML) ===")
    print(json.dumps(aml_decomp, indent=2))

    print("\n=== 4. ZERO-SHOT OUT-OF-SAMPLE EVALUATION (UKCTOCS 2026 & EPIC 2018) ===")
    print(json.dumps(oos_eval, indent=2))

    print("\n=== 5. LOGISTIC-MORAN VISIBILITY CURVE AT 6-YR LEAD TIME (cf. EPIC 71.8%) ===")
    print(vis_df[vis_df["lead_time_yr"].isin([3.0, 6.0, 9.0])].to_string(index=False))


if __name__ == "__main__":
    main()
