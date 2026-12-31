#!/usr/bin/env python3
"""
Module 6: Multi-Modal Orthogonal Validation Beyond Bulk RNA-seq
  Part A: Single-cell CD8+ T-cell donor-level pseudobulk deconvolution (GSE120575,
          Sade-Feldman et al. 2018: 16,291 CD45+ immune cells, 48 melanoma ICI biopsies).
          Reports BOTH donor-level and cell-level statistics to expose pseudoreplication.
  Part B: Direct LC-MS Tumor Interstitial Fluid (TIF) vs Plasma metabolomics
          (eLife 95652 human ccRCC, n=46 TIF / 37 KIF / 27 Plasma;
           eLife 44235 murine autochthonous PDAC, n=7 TIF / 18 Plasma).
          Evaluates measured TIF lactate & glucose directly against Theorems 1 & 2.
  Part C: Direct human GeoMx DSP spatial transcriptomics (GSE240531, 112 CRC AOIs:
          PanCK+ tumor vs Vim+FAP+ CAF stroma; AN vs TIM margin vs TC core).

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module6_sc_tif_spatial_validation.json
"""

import gzip
import json
import math
import os
import subprocess
import time
import warnings
import numpy as np
import pandas as pd
from scipy.stats import mannwhitneyu

warnings.filterwarnings("ignore", category=UserWarning, module="openpyxl")

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
GEO_CACHE = os.path.join(STUDY_DIR, ".cache_data", "geo")
TIF_CACHE = os.path.join(STUDY_DIR, ".cache_data", "tif")
OUT_PATH = os.path.join(STUDY_DIR, "results", "module6_sc_tif_spatial_validation.json")
os.makedirs(GEO_CACHE, exist_ok=True)
os.makedirs(TIF_CACHE, exist_ok=True)
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)

SC_GENES = sorted({
    "CD3D", "CD3E", "CD8A", "CD8B", "CD4", "PTPRC",
    "TCF7", "SLAMF6", "IL7R", "CCR7", "SELL", "LEF1",
    "TOX", "ENTPD1", "HAVCR2", "LAG3", "TIGIT", "PDCD1", "CTLA4",
    "LDHA", "LDHB", "SLC16A1", "SLC16A3", "SLC2A1", "HK2", "PFKP", "GAPDH",
    "NT5E", "ADORA2A", "IDO1", "TDO2", "KYNU", "AHR",
    "GZMB", "PRF1", "IFNG", "CXCL9", "CXCL10", "CXCL13", "CD274",
    "TGFB1", "JUN", "MKI67", "FOXP3", "CD68", "CD163", "MS4A1", "NKG7",
})


def _clean(obj):
    if isinstance(obj, (bool, np.bool_)):
        return bool(obj)
    if isinstance(obj, (int, np.integer)):
        return int(obj)
    if isinstance(obj, (float, np.floating)):
        v = float(obj)
        if not math.isfinite(v):
            raise ValueError(f"Non-finite float: {v}")
        return v
    if isinstance(obj, dict):
        return {str(k): _clean(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_clean(x) for x in obj]
    return obj


def _dl(url, dest, min_bytes=500):
    if os.path.exists(dest) and os.path.getsize(dest) >= min_bytes:
        return dest
    for attempt in range(4):
        r = subprocess.run(["curl", "-sfL", "--max-time", "240", url, "-o", dest], capture_output=True, text=True)
        if r.returncode == 0 and os.path.exists(dest) and os.path.getsize(dest) >= min_bytes:
            return dest
        time.sleep(2 ** attempt)
    raise RuntimeError(f"Failed downloading {url}")


def _mw_auroc(vals_pos, vals_neg):
    pos = np.asarray(vals_pos, dtype=float)
    neg = np.asarray(vals_neg, dtype=float)
    pos = pos[np.isfinite(pos)]
    neg = neg[np.isfinite(neg)]
    if len(pos) < 2 or len(neg) < 2:
        return None
    u, p = mannwhitneyu(pos, neg, alternative="two-sided")
    auc = float(u / (len(pos) * len(neg)))
    pooled_sd = math.sqrt(((len(pos) - 1) * np.var(pos, ddof=1) + (len(neg) - 1) * np.var(neg, ddof=1)) / max(1, len(pos) + len(neg) - 2))
    d = float((np.mean(pos) - np.mean(neg)) / pooled_sd) if pooled_sd > 1e-12 else 0.0
    return {
        "n_pos": int(len(pos)),
        "n_neg": int(len(neg)),
        "median_pos": float(np.median(pos)),
        "median_neg": float(np.median(neg)),
        "auroc": auc,
        "mannwhitney_p": float(p),
        "cohens_d": d,
    }


def run_part_a_scrna():
    meta_p = _dl(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE120nnn/GSE120575/suppl/GSE120575_patient_ID_single_cells.txt.gz",
        os.path.join(GEO_CACHE, "GSE120575_patient_ID.txt.gz"),
        20000,
    )
    tpm_p = _dl(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE120nnn/GSE120575/suppl/GSE120575_Sade_Feldman_melanoma_single_cells_TPM_GEO.txt.gz",
        os.path.join(GEO_CACHE, "GSE120575_TPM.txt.gz"),
        50_000_000,
    )

    # Parse cell-level metadata
    cell_meta = {}
    with gzip.open(meta_p, "rt", encoding="latin1", errors="ignore") as fh:
        hdr_seen = False
        for line in fh:
            if line.startswith("Sample name\t"):
                hdr_seen = True
                continue
            if not hdr_seen or not line.strip() or line.startswith("#"):
                continue
            parts = line.rstrip("\n").split("\t")
            if len(parts) < 7:
                continue
            cid, pid, resp, tx = parts[1].strip(), parts[4].strip(), parts[5].strip(), parts[6].strip()
            if resp in ("Responder", "Non-responder") and pid:
                cell_meta[cid] = {"patient_id": pid, "response": resp, "therapy": tx}

    target_set = set(SC_GENES)
    gene_vecs = {}
    with gzip.open(tpm_p, "rt", encoding="latin1", errors="ignore") as fh:
        hdr_cells = fh.readline().rstrip("\n").split("\t")[1:]
        n_cells = len(hdr_cells)
        hdr_pts = fh.readline().rstrip("\n").split("\t")[1:n_cells + 1]
        for line in fh:
            tab_i = line.find("\t")
            if tab_i <= 0:
                continue
            g = line[:tab_i].strip()
            if g not in target_set:
                continue
            vals = line.rstrip("\n").split("\t")[1:n_cells + 1]
            gene_vecs[g] = np.array([float(x) if x else 0.0 for x in vals], dtype=np.float32)

    df = pd.DataFrame(gene_vecs)
    df["cell_id"] = hdr_cells[:n_cells]
    # Collapse technical "_T_enriched" aliquots back to base biopsy ID to avoid duplicate donor entries
    df["patient_id_hdr"] = pd.Series(hdr_pts[:n_cells]).astype(str).str.replace(r"_T_enriched$", "", regex=True).values
    df["response"] = [cell_meta.get(c, {}).get("response", "") for c in df["cell_id"]]
    df["therapy"] = [cell_meta.get(c, {}).get("therapy", "") for c in df["cell_id"]]
    df["is_pre"] = df["patient_id_hdr"].str.startswith("Pre_")
    df = df[df["response"].isin(["Responder", "Non-responder"])].copy().reset_index(drop=True)

    # Identify CD8+ T cells (strictly immune-sorted CD45+ -> CD3+ CD8+)
    cd3_pos = (df["CD3D"] + df["CD3E"]) > 0.0
    cd8_pos = (df["CD8A"] + df["CD8B"]) > 0.0
    is_cd8 = cd3_pos & cd8_pos
    cd8 = df[is_cd8].copy().reset_index(drop=True)

    # Cell-level intrinsic metrics
    tpex_genes = [g for g in ["TCF7", "IL7R", "CCR7", "SELL"] if g in cd8.columns]
    tex_genes = [g for g in ["TOX", "ENTPD1", "HAVCR2", "LAG3", "TIGIT"] if g in cd8.columns]
    glyc_genes = [g for g in ["LDHA", "GAPDH", "PFKP", "SLC2A1", "HK2"] if g in cd8.columns]

    cd8["tpex_score"] = cd8[tpex_genes].mean(axis=1)
    cd8["tex_score"] = cd8[tex_genes].mean(axis=1)
    cd8["tex_minus_tpex"] = cd8["tex_score"] - cd8["tpex_score"]
    cd8["glyc_score"] = cd8[glyc_genes].mean(axis=1)
    cd8["is_tpex_cell"] = ((cd8["TCF7"] > 0.0) & (cd8["ENTPD1"] == 0.0)).astype(float)
    cd8["is_tox_cd39_cell"] = ((cd8["TOX"] > 0.0) & (cd8["ENTPD1"] > 0.0)).astype(float)
    cd8["ldha_minus_ldhb"] = cd8["LDHA"] - cd8["LDHB"]

    # Aggregate strictly to donor/biopsy pseudobulk (>= 10 CD8+ T cells per biopsy)
    pb_rows = []
    for pid, grp in cd8.groupby("patient_id_hdr"):
        if len(grp) < 10:
            continue
        pb_rows.append({
            "patient_id": pid,
            "response": grp["response"].iloc[0],
            "is_nr": int(grp["response"].iloc[0] == "Non-responder"),
            "is_pre": bool(grp["is_pre"].iloc[0]),
            "therapy": grp["therapy"].iloc[0],
            "n_cd8": int(len(grp)),
            "frac_tpex_TCF7pos_CD39neg": float(grp["is_tpex_cell"].mean()),
            "frac_tex_TOXpos_CD39pos": float(grp["is_tox_cd39_cell"].mean()),
            "tex_minus_tpex_mean": float(grp["tex_minus_tpex"].mean()),
            "mean_TOX": float(grp["TOX"].mean()),
            "mean_ENTPD1": float(grp["ENTPD1"].mean()),
            "mean_TCF7": float(grp["TCF7"].mean()),
            "mean_ADORA2A": float(grp["ADORA2A"].mean()),
            "mean_SLC16A1_MCT1": float(grp["SLC16A1"].mean()),
            "mean_LDHA": float(grp["LDHA"].mean()),
            "mean_ldha_minus_ldhb": float(grp["ldha_minus_ldhb"].mean()),
            "mean_glyc_score": float(grp["glyc_score"].mean()),
        })
    pb = pd.DataFrame(pb_rows)

    # Also compute biopsy-level CD8 fraction among all CD45+ immune cells (Theorem 13 context)
    df["is_cd8"] = is_cd8.values
    imm_frac = df.groupby("patient_id_hdr").agg(
        response=("response", "first"),
        is_pre=("is_pre", "first"),
        n_cd45=("cell_id", "size"),
        cd8_frac=("is_cd8", "mean"),
    ).reset_index()

    metrics = [
        "frac_tex_TOXpos_CD39pos",
        "frac_tpex_TCF7pos_CD39neg",
        "tex_minus_tpex_mean",
        "mean_TOX",
        "mean_ENTPD1",
        "mean_TCF7",
        "mean_ADORA2A",
        "mean_SLC16A1_MCT1",
        "mean_LDHA",
        "mean_ldha_minus_ldhb",
        "mean_glyc_score",
    ]
    donor_all = {m: _mw_auroc(pb.loc[pb["is_nr"] == 1, m], pb.loc[pb["is_nr"] == 0, m]) for m in metrics}
    donor_pre = {m: _mw_auroc(pb.loc[(pb["is_nr"] == 1) & pb["is_pre"], m], pb.loc[(pb["is_nr"] == 0) & pb["is_pre"], m]) for m in metrics}
    donor_post = {m: _mw_auroc(pb.loc[(pb["is_nr"] == 1) & (~pb["is_pre"]), m], pb.loc[(pb["is_nr"] == 0) & (~pb["is_pre"]), m]) for m in metrics}

    # Naive cell-level stats ONLY to expose pseudoreplication next to donor-level p-values
    cell_nr = cd8["response"] == "Non-responder"
    cell_inflated = {
        "tex_minus_tpex": _mw_auroc(cd8.loc[cell_nr, "tex_minus_tpex"], cd8.loc[~cell_nr, "tex_minus_tpex"]),
        "is_tox_cd39_cell": _mw_auroc(cd8.loc[cell_nr, "is_tox_cd39_cell"], cd8.loc[~cell_nr, "is_tox_cd39_cell"]),
        "is_tpex_cell": _mw_auroc(cd8.loc[cell_nr, "is_tpex_cell"], cd8.loc[~cell_nr, "is_tpex_cell"]),
        "LDHA": _mw_auroc(cd8.loc[cell_nr, "LDHA"], cd8.loc[~cell_nr, "LDHA"]),
        "ENTPD1": _mw_auroc(cd8.loc[cell_nr, "ENTPD1"], cd8.loc[~cell_nr, "ENTPD1"]),
        "ADORA2A": _mw_auroc(cd8.loc[cell_nr, "ADORA2A"], cd8.loc[~cell_nr, "ADORA2A"]),
    }

    cd8_frac_all = _mw_auroc(
        imm_frac.loc[imm_frac["response"] == "Non-responder", "cd8_frac"],
        imm_frac.loc[imm_frac["response"] == "Responder", "cd8_frac"],
    )

    return {
        "dataset": "GSE120575 (Sade-Feldman et al., Cell 2018)",
        "total_cd45_cells_matched": int(len(df)),
        "total_cd8_t_cells": int(len(cd8)),
        "total_biopsies_all": int(imm_frac["patient_id_hdr"].nunique()),
        "biopsies_with_ge10_cd8": int(len(pb)),
        "biopsies_pre_ge10_cd8": int(pb["is_pre"].sum()),
        "biopsies_post_ge10_cd8": int((~pb["is_pre"]).sum()),
        "genes_recovered": len(gene_vecs),
        "cd8_fraction_of_cd45_NR_vs_R": cd8_frac_all,
        "donor_level_all_biopsies_NR_vs_R": donor_all,
        "donor_level_pre_biopsies_NR_vs_R": donor_pre,
        "donor_level_post_biopsies_NR_vs_R": donor_post,
        "cell_level_pseudoreplicated_reference": cell_inflated,
    }


def run_part_b_tif():
    p_ccrcc = _dl(
        "https://cdn.elifesciences.org/articles/95652/elife-95652-supp2-v1.xlsx",
        os.path.join(TIF_CACHE, "elife-95652-supp2-v1.xlsx"),
        50000,
    )
    p_pdac = _dl(
        "https://cdn.elifesciences.org/articles/44235/elife-44235-fig2-data1-v2.xlsx",
        os.path.join(TIF_CACHE, "elife-44235-fig2-data1-v2.xlsx"),
        20000,
    )

    # Human ccRCC (eLife 95652 — Abbott et al. 2024): absolute concentrations in µM
    df95 = pd.read_excel(p_ccrcc, sheet_name="Concentrations")
    sample_types = df95.iloc[0, 1:].astype(str)
    mask_t = sample_types.str.contains("Tumor IF", case=False).values
    mask_k = sample_types.str.contains("Kidney IF", case=False).values
    mask_p = sample_types.str.contains("Plasma", case=False).values

    targets_95 = [
        ("D-Glucose", "Glucose", "mM"),
        ("L-Lactic acid", "Lactate", "mM"),
        ("L-Tryptophan", "Tryptophan", "uM"),
        ("L-Kynurenine", "Kynurenine", "uM"),
        ("Adenosine monophosphate", "AMP", "uM"),
        ("Pyruvic acid", "Pyruvate", "uM"),
        ("L-Glutamine", "Glutamine", "uM"),
        ("L-Arginine", "Arginine", "uM"),
        ("L-Glutamic acid", "Glutamate", "uM"),
    ]
    human_mets = []
    tif_lactate_mM = None
    tif_glucose_mM = None
    for row_name, label, disp_unit in targets_95:
        hit = df95.index[df95.iloc[:, 0].astype(str).str.strip() == row_name].tolist()
        if not hit:
            continue
        vals_row = pd.to_numeric(df95.iloc[hit[0], 1:], errors="coerce").values
        scale = 1e-3 if disp_unit == "mM" else 1.0
        vt = vals_row[mask_t] * scale
        vk = vals_row[mask_k] * scale
        vp = vals_row[mask_p] * scale
        vt = vt[np.isfinite(vt)]
        vk = vk[np.isfinite(vk)]
        vp = vp[np.isfinite(vp)]
        if label == "Lactate":
            tif_lactate_mM = vt
        elif label == "Glucose":
            tif_glucose_mM = vt
        med_t = float(np.median(vt)) if len(vt) else 0.0
        med_k = float(np.median(vk)) if len(vk) else 0.0
        med_p = float(np.median(vp)) if len(vp) else 0.0
        human_mets.append({
            "metabolite": label,
            "raw_name": row_name,
            "unit": disp_unit,
            "n_tif": int(len(vt)), "tif_median": med_t, "tif_p25": float(np.percentile(vt, 25)), "tif_p75": float(np.percentile(vt, 75)),
            "n_kif": int(len(vk)), "kif_median": med_k,
            "n_plasma": int(len(vp)), "plasma_median": med_p, "plasma_p25": float(np.percentile(vp, 25)), "plasma_p75": float(np.percentile(vp, 75)),
            "tif_over_plasma_ratio": float(med_t / max(1e-9, med_p)),
        })

    # Plug real measured human ccRCC TIF lactate directly into Theorem 1 (L_in = 4.0 mM, pH_in = 7.2)
    ph_grid = [6.5, 6.7, 6.8, 7.0, 7.2, 7.4]
    l_in = 4.0
    ph_in = 7.2
    mct1_wall = []
    for ph_o in ph_grid:
        l_crit = l_in * (10.0 ** (ph_o - ph_in))
        frac_exceed = float(np.mean(tif_lactate_mM > l_crit)) if tif_lactate_mM is not None else 0.0
        mct1_wall.append({
            "pH_out": ph_o,
            "L_crit_mM_at_Lin4": float(l_crit),
            "frac_human_ccRCC_TIF_exceeding_L_crit": frac_exceed,
            "n_exceeding": int(np.sum(tif_lactate_mM > l_crit)),
            "n_total": int(len(tif_lactate_mM)),
        })

    gluc_depl = {
        "frac_below_2mM": float(np.mean(tif_glucose_mM < 2.0)),
        "frac_below_1mM": float(np.mean(tif_glucose_mM < 1.0)),
        "n_total": int(len(tif_glucose_mM)),
    }

    # Murine autochthonous PDAC (eLife 44235 — Sullivan et al. 2019): absolute concentrations in µM
    df44 = pd.read_excel(p_pdac, sheet_name="Figure 2 source data 1", header=1)
    is_ptif = df44["Sample type"].astype(str).str.contains("TIF", case=False)
    is_ppl = df44["Sample type"].astype(str).str.lower().str.strip() == "plasma"
    murine_mets = []
    for col, label, disp_unit in [
        ("glucose", "Glucose", "mM"),
        ("lactate", "Lactate", "mM"),
        ("tryptophan", "Tryptophan", "uM"),
        ("kynurenine", "Kynurenine", "uM"),
        ("arginine", "Arginine", "uM"),
        ("glutamine", "Glutamine", "uM"),
        ("pyruvate", "Pyruvate", "uM"),
    ]:
        if col not in df44.columns:
            continue
        scale = 1e-3 if disp_unit == "mM" else 1.0
        vt = pd.to_numeric(df44.loc[is_ptif, col], errors="coerce").dropna().values * scale
        vp = pd.to_numeric(df44.loc[is_ppl, col], errors="coerce").dropna().values * scale
        med_t, med_p = float(np.median(vt)), float(np.median(vp))
        murine_mets.append({
            "metabolite": label,
            "unit": disp_unit,
            "n_tif": int(len(vt)), "tif_median": med_t,
            "n_plasma": int(len(vp)), "plasma_median": med_p,
            "tif_over_plasma_ratio": float(med_t / max(1e-9, med_p)),
        })

    return {
        "human_ccRCC_eLife_95652": {
            "source": "Abbott et al., eLife 2024 (PMC11126308, elife-95652-supp2-v1.xlsx)",
            "n_tif": int(mask_t.sum()),
            "n_kif": int(mask_k.sum()),
            "n_plasma": int(mask_p.sum()),
            "metabolites": human_mets,
            "theorem1_mct1_reversal_vs_measured_TIF": mct1_wall,
            "theorem2_glucose_depletion_summary": gluc_depl,
        },
        "murine_PDAC_eLife_44235": {
            "source": "Sullivan et al., eLife 2019 (PMC6510537, elife-44235-fig2-data1-v2.xlsx)",
            "n_tif": int(is_ptif.sum()),
            "n_plasma": int(is_ppl.sum()),
            "caveat": "Murine tail-bleed plasma lactate is elevated by restraint/sampling stress (5.36 mM), so TIF/plasma ratio understates physiological human gradients.",
            "metabolites": murine_mets,
        },
    }


def run_part_c_spatial():
    cnt_p = _dl(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE240nnn/GSE240531/suppl/GSE240531_112AOIs_n1222_5LOQ_Filtered_all_linear_normalized_counts.xlsx",
        os.path.join(GEO_CACHE, "GSE240531_counts.xlsx"),
        1_000_000,
    )
    df = pd.read_excel(cnt_p, sheet_name="all")
    scan_col = df.columns[0]
    seg_col = df.columns[3]
    mark_col = df.columns[4]
    gene_cols = list(df.columns[6:])

    expr = df[gene_cols].apply(pd.to_numeric, errors="coerce").fillna(0.0)
    expr_log = np.log2(np.maximum(0.0, expr) + 1.0)
    # Standardize across all 112 AOIs for module scores
    z = (expr_log - expr_log.mean(axis=0)) / expr_log.std(axis=0).replace(0.0, 1.0)

    def _parse_region(tag):
        s = str(tag)
        if "-NO" in s:
            return "AN"   # Adjacent Normal
        if "-TF" in s:
            return "TIM"  # Tumor Invasive Front / Margin
        if "-TC" in s:
            return "TC"   # Tumor Core
        return "UNK"

    meta = pd.DataFrame({
        "scan_id": df[scan_col].astype(str).str.strip(),
        "seg_tag": df[seg_col].astype(str).str.strip(),
        "marker": df[mark_col].astype(str).str.strip(),
    })
    meta["region"] = meta["seg_tag"].apply(_parse_region)
    meta["is_stroma"] = meta["marker"].isin(["Vim+FAP+", "Vim+FAP_i"])

    spatial_mods = {
        "Stroma_TGFB": [g for g in ["TGFB1", "COL1A1", "COL3A1", "FAP", "ACTA2"] if g in z.columns],
        "Warburg_Glycolysis": [g for g in ["SLC2A1", "HK2", "VEGFA"] if g in z.columns],
        "Adenosine_CD39_CD73": [g for g in ["ENTPD1", "NT5E"] if g in z.columns],
        "Immune_Tcell_Cytolytic": [g for g in ["CD3D", "CD3E", "GZMB", "CXCL9", "CXCL10", "TCF7", "SLAMF6"] if g in z.columns],
        "Exhaustion_TOX_TIGIT": [g for g in ["TOX", "HAVCR2", "TIGIT"] if g in z.columns],
    }
    for mn, gl in spatial_mods.items():
        meta[mn] = z[gl].mean(axis=1).values

    # 1. Stroma (Vim+FAP+/Vim+FAP_i) vs Epithelial Tumor (PanCK+) compartmentalization
    comp_roi = {}
    comp_scan = {}
    for mn in spatial_mods:
        comp_roi[mn] = _mw_auroc(meta.loc[meta["is_stroma"], mn], meta.loc[~meta["is_stroma"], mn])
        # Patient/scan-level aggregation to avoid spatial ROI pseudoreplication
        agg = meta.groupby(["scan_id", "is_stroma"])[mn].mean().reset_index()
        comp_scan[mn] = _mw_auroc(agg.loc[agg["is_stroma"], mn], agg.loc[~agg["is_stroma"], mn])

    # 2. Region comparisons: TIM (Invasive Margin) vs TC (Tumor Core) vs AN (Adjacent Normal)
    region_means = {}
    for reg in ["AN", "TIM", "TC"]:
        sub_r = meta[meta["region"] == reg]
        region_means[reg] = {
            "n_aois": int(len(sub_r)),
            "means": {mn: float(sub_r[mn].mean()) for mn in spatial_mods},
            "means_panck_only": {mn: float(sub_r.loc[~sub_r["is_stroma"], mn].mean()) for mn in spatial_mods},
            "means_stroma_only": {mn: float(sub_r.loc[sub_r["is_stroma"], mn].mean()) for mn in spatial_mods},
        }

    tim_vs_tc_all = {mn: _mw_auroc(meta.loc[meta["region"] == "TIM", mn], meta.loc[meta["region"] == "TC", mn]) for mn in spatial_mods}
    tim_vs_tc_panck = {
        mn: _mw_auroc(meta.loc[(meta["region"] == "TIM") & (~meta["is_stroma"]), mn],
                      meta.loc[(meta["region"] == "TC") & (~meta["is_stroma"]), mn])
        for mn in spatial_mods
    }

    return {
        "dataset": "GSE240531 (GeoMx DSP Human Colorectal Cancer)",
        "n_aois": int(len(meta)),
        "n_scans": int(meta["scan_id"].nunique()),
        "n_filtered_genes": int(len(gene_cols)),
        "modules_gene_coverage": spatial_mods,
        "region_counts": meta["region"].value_counts().to_dict(),
        "marker_counts": meta["marker"].value_counts().to_dict(),
        "stroma_vs_panck_roi_level": comp_roi,
        "stroma_vs_panck_scan_level": comp_scan,
        "region_means": region_means,
        "TIM_margin_vs_TC_core_all_aois": tim_vs_tc_all,
        "TIM_margin_vs_TC_core_panck_only": tim_vs_tc_panck,
    }


def main():
    print("  [6A] Streaming GSE120575 single-cell CD45+ TPM...")
    part_a = run_part_a_scrna()
    print(f"       CD8+ T cells: {part_a['total_cd8_t_cells']} across {part_a['biopsies_with_ge10_cd8']} biopsies (ge10 CD8+)")
    d_all = part_a["donor_level_all_biopsies_NR_vs_R"]
    c_ref = part_a["cell_level_pseudoreplicated_reference"]
    print(f"       Donor-level Tex-Tpex AUC={d_all['tex_minus_tpex_mean']['auroc']:.3f} (p={d_all['tex_minus_tpex_mean']['mannwhitney_p']:.4f}) vs Cell-level p={c_ref['tex_minus_tpex']['mannwhitney_p']:.2e}")
    print(f"       Donor-level TCF7+CD39- Tpex AUC={d_all['frac_tpex_TCF7pos_CD39neg']['auroc']:.3f} (p={d_all['frac_tpex_TCF7pos_CD39neg']['mannwhitney_p']:.4f})")
    print(f"       Donor-level TOX+CD39+ Tex   AUC={d_all['frac_tex_TOXpos_CD39pos']['auroc']:.3f} (p={d_all['frac_tex_TOXpos_CD39pos']['mannwhitney_p']:.4f})")

    print("  [6B] Extracting eLife 95652 (human ccRCC) & eLife 44235 (PDAC) LC-MS TIF...")
    part_b = run_part_b_tif()
    hm = {x["metabolite"]: x for x in part_b["human_ccRCC_eLife_95652"]["metabolites"]}
    print(f"       Human ccRCC Lactate TIF={hm['Lactate']['tif_median']:.2f} vs Plasma={hm['Lactate']['plasma_median']:.2f} mM ({hm['Lactate']['tif_over_plasma_ratio']:.1f}x)")
    print(f"       Human ccRCC Glucose TIF={hm['Glucose']['tif_median']:.2f} vs Plasma={hm['Glucose']['plasma_median']:.2f} mM ({hm['Glucose']['tif_over_plasma_ratio']:.2f}x)")
    print(f"       Human ccRCC AMP     TIF={hm['AMP']['tif_median']:.1f} vs Plasma={hm['AMP']['plasma_median']:.1f} uM ({hm['AMP']['tif_over_plasma_ratio']:.1f}x)")

    print("  [6C] Analyzing GSE240531 GeoMx DSP human CRC spatial architecture...")
    part_c = run_part_c_spatial()
    for mn in ["Stroma_TGFB", "Adenosine_CD39_CD73", "Warburg_Glycolysis", "Immune_Tcell_Cytolytic"]:
        sr = part_c["stroma_vs_panck_roi_level"][mn]
        tt = part_c["TIM_margin_vs_TC_core_all_aois"][mn]
        print(f"       {mn:24s} | Stroma vs PanCK AUC={sr['auroc']:.3f} (p={sr['mannwhitney_p']:.2e}) | TIM vs TC AUC={tt['auroc']:.3f} (p={tt['mannwhitney_p']:.4f})")

    payload = {
        "module": "module6_sc_tif_spatial_validation",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[OBSERVED DATA]",
        "part_a_scrna_gse120575": part_a,
        "part_b_tif_metabolomics": part_b,
        "part_c_spatial_gse240531": part_c,
    }
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(_clean(payload), fh, indent=2, allow_nan=False)
    print(f"OK: Module 6 saved -> {OUT_PATH}")


if __name__ == "__main__":
    main()
