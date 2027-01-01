#!/usr/bin/env python3
"""Nine-Contrast / Seven-Independent-Dataset Human BMPR2 Modifier Analysis.

Re-engineered to eliminate pseudoreplication, shared-control covariance inflation,
and conflation of carrier-only evidence with multi-tissue PAH remodeling association:

  Independent Dataset Layer (EXACTLY 1 donor-level contrast per GEO accession; 0 shared controls):
    1. GSE79613  (n=3 families, family-paired unaffected BMPR2 carrier vs averaged family HPAH iPSC-EC)
    2. GSE10767  (n=7 donors, unaffected elderly BMPR2 carrier vs PAH B-cells, GPL570)
    3. GSE117261 (n=25 Failed Donor vs n=37 combined FPAH+IPAH lungs, GPL6244; each control used ONCE)
    4. GSE113439 (n=11 Normal vs n=14 PAH lungs, GPL6244)
    5. GSE256539 (n=5 Control donors vs n=11 IPAH donors; GeoMx ROIs collapsed to donor mean FIRST!)
    6. GSE240921 (n=13 Compensated vs n=15 Decompensated human RVs)
    7. GSE345645 (n=78 pRV vs n=35 RVF human RVs)

  Secondary Nine-Contrast Layer (explicit covariance-adjusted Stouffer Z_cov_9 using 9x9 Sigma):
    - Splits GSE117261 into L1_Lung_FPAH (5 vs 25) and L2_Lung_IPAH (32 vs 25), sharing 25 controls.
    - Splits donor-level GSE256539 into V1_Vessel_Plex_Donor (11 vs 5) and V2_Vessel_Oblit_Donor (11 vs 5).
    - Models within-dataset shared-control / shared-donor correlation directly in Sigma:
      Z_cov = sum(Z_i) / sqrt(1^T Sigma 1), exporting exact VIF = (1^T Sigma 1) / k.

  Sign convention (every contrast oriented identically):
    +Z = HIGHER in healthy/compensated/unaffected state
    -Z = HIGHER in sick/decompensated/lesion state

  Evidence-tier discipline:
    - Explicitly reports direct carrier-only statistics (p_carriers, q_carriers, MDES_80).
    - Distinguishes Tier 1 (nominal carrier p < 0.05 AND indep-5 validation q < 0.05) from
      Tier 2 (multi-tissue PAH association passing indep-7 q < 0.05 with matching carrier sign
      but p_carriers >= 0.05 — causal penetrance modification remains UNESTABLISHED).
"""
from __future__ import annotations

import gzip
import json
import sqlite3
import urllib.request
from pathlib import Path
from typing import Dict, List

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.gridspec import GridSpec
from scipy import stats

from common_io import (
    CACHE_DIR,
    FRONTIERS_RES,
    GEO_DIR,
    PALETTE,
    RESULTS_DIR,
    ensg_to_symbol_map,
    load_geo_expression,
    load_gpl_symbol_map,
    load_gse256539_microdissected,
    parse_geo_metadata,
    save_figure,
    setup_mpl_style,
    style_axes_clean,
)

GPL570_PATH = next((p for p in [
    FRONTIERS_RES / "w5_geo" / "GPL570.annot.gz",
    Path.home() / "Projects/bio/ph-positive-frontiers/results/w5_geo/GPL570.annot.gz",
] if p.exists()), FRONTIERS_RES / "w5_geo" / "GPL570.annot.gz")


def load_gpl570_map() -> Dict[str, str]:
    mapping: Dict[str, str] = {}
    with gzip.open(GPL570_PATH, "rt", errors="ignore") as f:
        in_tbl = False
        id_i = sym_i = -1
        for ln in f:
            if ln.startswith("!platform_table_begin"):
                in_tbl = True
                hdr = f.readline().rstrip("\n").split("\t")
                id_i = hdr.index("ID")
                sym_i = hdr.index("Gene symbol")
                continue
            if in_tbl:
                if ln.startswith("!platform_table_end"):
                    break
                p = ln.rstrip("\n").split("\t")
                if len(p) <= max(id_i, sym_i):
                    continue
                raw = p[sym_i].strip()
                if not raw or raw == "---":
                    continue
                sym = raw.split("///")[0].strip().upper()
                if sym:
                    mapping[p[id_i].strip()] = sym
    return mapping


def welch_z_vector(mat: pd.DataFrame, mask_pos: np.ndarray, mask_neg: np.ndarray) -> pd.Series:
    """Fast vectorized Welch t -> standard normal Z score for (pos - neg)."""
    a = mat.iloc[:, mask_pos].astype(float).values
    b = mat.iloc[:, mask_neg].astype(float).values
    na = np.sum(np.isfinite(a), axis=1)
    nb = np.sum(np.isfinite(b), axis=1)
    ma = np.nanmean(a, axis=1)
    mb = np.nanmean(b, axis=1)
    va = np.nanvar(a, axis=1, ddof=1)
    vb = np.nanvar(b, axis=1, ddof=1)
    se = np.sqrt(va / np.maximum(na, 1) + vb / np.maximum(nb, 1))
    valid = (na >= 2) & (nb >= 2) & np.isfinite(se) & (se > 1e-12)
    t = np.zeros(len(mat), dtype=float)
    t[valid] = (ma[valid] - mb[valid]) / se[valid]
    # Approximate df (Welch-Satterthwaite)
    num = (va / np.maximum(na, 1) + vb / np.maximum(nb, 1)) ** 2
    den = (va / np.maximum(na, 1)) ** 2 / np.maximum(na - 1, 1) + (vb / np.maximum(nb, 1)) ** 2 / np.maximum(nb - 1, 1)
    df = np.where((den > 0) & valid, num / np.maximum(den, 1e-12), 10.0)
    z = np.zeros(len(mat), dtype=float)
    # Map two-sided exact t -> signed normal Z cleanly (clip extreme p safely)
    if np.any(valid):
        p_pos = np.clip(stats.t.sf(np.abs(t[valid]), df[valid]), 1e-15, 0.5)
        z_mag = stats.norm.isf(p_pos)
        z[valid] = np.sign(t[valid]) * np.clip(z_mag, 0.0, 8.0)
    return pd.Series(z, index=mat.index)


def query_opentargets_batch(symbols: List[str]) -> pd.DataFrame:
    """Query live OpenTargets Platform GraphQL API for constraint & approved/clinical drugs."""
    url = "https://api.platform.opentargets.org/api/v4/graphql"
    q_search = """
    query($q: String!) {
      search(queryString: $q, entityNames: ["target"], page: {index: 0, size: 1}) {
        hits { id name }
      }
    }"""
    q_target = """
    query($id: String!) {
      target(ensemblId: $id) {
        approvedSymbol
        geneticConstraint { constraintType oe upperBin }
        associatedDiseases(page: {index: 0, size: 8}) {
          rows { score disease { name } }
        }
        tractability { modality label value }
        drugAndClinicalCandidates {
          count
          rows {
            maxClinicalStage
            drug { name }
          }
        }
      }
    }"""

    def post(query: str, variables: dict) -> dict:
        body = json.dumps({"query": query, "variables": variables}).encode()
        req = urllib.request.Request(url, data=body, headers={"Content-Type": "application/json", "User-Agent": "PH-Lab/1.0"})
        with urllib.request.urlopen(req, timeout=15) as resp:
            return json.loads(resp.read().decode())

    rows = []
    for sym in symbols:
        try:
            rs = post(q_search, {"q": sym})
            hits = rs.get("data", {}).get("search", {}).get("hits", [])
            if not hits:
                continue
            eid = hits[0]["id"]
            rt = post(q_target, {"id": eid})
            t = rt.get("data", {}).get("target")
            if not t:
                continue
            lof_oe = np.nan
            for gc in (t.get("geneticConstraint") or []):
                if gc.get("constraintType") == "lof":
                    lof_oe = gc.get("oe")
            dis_list = t.get("associatedDiseases", {}).get("rows", []) or []
            top_dis = "; ".join(f"{d['disease']['name']} ({d['score']:.2f})" for d in dis_list[:2])
            ph_hits = [d for d in dis_list if any(k in d["disease"]["name"].lower() for k in ("pulmonary", "hypertension", "cardio", "heart", "vascular"))]
            ph_score = max((d["score"] for d in ph_hits), default=0.0)
            dc = t.get("drugAndClinicalCandidates") or {}
            drugs = dc.get("rows", []) or []
            n_drugs_total = int(dc.get("count") or len(drugs))
            tract = [x["label"] for x in (t.get("tractability") or []) if x.get("value")]
            uniq_drugs = []
            seen = set()
            for dr in drugs:
                dn = (dr.get("drug") or {}).get("name")
                if not dn or dn in seen:
                    continue
                seen.add(dn)
                stg = dr.get("maxClinicalStage") or ""
                app_tag = str(stg).replace("PHASE_", "Ph").replace("APPROVAL", "APP")
                uniq_drugs.append(f"{dn} [{app_tag}]")
                if len(uniq_drugs) >= 3:
                    break
            rows.append({
                "gene": sym,
                "ensembl_id": eid,
                "lof_oe": lof_oe,
                "top_diseases": top_dis,
                "max_cv_ph_score": ph_score,
                "n_drugs_returned": n_drugs_total,
                "tractability": "; ".join(tract[:3]) if tract else "No tractability flag",
                "top_clinical_drugs": " | ".join(uniq_drugs) if uniq_drugs else "None posted",
            })
        except Exception as exc:
            rows.append({"gene": sym, "ensembl_id": "", "lof_oe": np.nan, "top_diseases": f"ERR:{exc}", "max_cv_ph_score": np.nan, "n_drugs_returned": 0, "top_clinical_drugs": ""})
    return pd.DataFrame(rows)


def paired_family_z_vector(diffs: np.ndarray, index: pd.Index) -> pd.Series:
    """One-sample paired t -> signed normal Z across family contrasts (n=3 families, df=2)."""
    n = np.sum(np.isfinite(diffs), axis=1)
    mean_d = np.nanmean(diffs, axis=1)
    sd_d = np.nanstd(diffs, axis=1, ddof=1)
    se = sd_d / np.sqrt(np.maximum(n, 1))
    valid = (n >= 2) & np.isfinite(se) & (se > 1e-12)
    t = np.zeros(len(index), dtype=float)
    t[valid] = mean_d[valid] / se[valid]
    df = np.maximum(n - 1, 1)
    z = np.zeros(len(index), dtype=float)
    if np.any(valid):
        p_pos = np.clip(stats.t.sf(np.abs(t[valid]), df[valid]), 1e-15, 0.5)
        z_mag = stats.norm.isf(p_pos)
        z[valid] = np.sign(t[valid]) * np.clip(z_mag, 0.0, 8.0)
    return pd.Series(z, index=index)


def bh_fdr(pvals: np.ndarray) -> np.ndarray:
    p = np.asarray(pvals, dtype=float)
    q = np.full_like(p, np.nan)
    ok = np.isfinite(p)
    if not np.any(ok):
        return q
    pv = p[ok]
    order = np.argsort(pv)
    m_tot = len(pv)
    ranked = pv[order] * m_tot / np.arange(1, m_tot + 1)
    ranked = np.minimum.accumulate(ranked[::-1])[::-1]
    out = np.empty(m_tot)
    out[order] = np.clip(ranked, 0.0, 1.0)
    q[ok] = out
    return q


def cov_stouffer(sub: pd.DataFrame, sigma_full: pd.DataFrame) -> np.ndarray:
    """Covariance-adjusted Stouffer Z: sum(Z_i) / sqrt(1^T Sigma_SS 1) per gene."""
    cols = list(sub.columns)
    vals = sub.values
    sig = sigma_full.loc[cols, cols].values
    n_genes, k = vals.shape
    out = np.zeros(n_genes, dtype=float)
    all_ok = np.all(np.isfinite(vals), axis=1)
    denom_all = float(np.sqrt(max(1e-12, sig.sum())))
    if np.any(all_ok):
        out[all_ok] = vals[all_ok].sum(axis=1) / denom_all
    for idx in np.where(~all_ok)[0]:
        ok = np.isfinite(vals[idx])
        if ok.any():
            denom = float(np.sqrt(max(1e-12, sig[np.ix_(ok, ok)].sum())))
            out[idx] = float(vals[idx, ok].sum()) / denom
    return out


def weighted_stouffer(sub: pd.DataFrame, weights: Dict[str, float]) -> np.ndarray:
    cols = list(sub.columns)
    w = np.array([weights[c] for c in cols], dtype=float)
    vals = sub.values
    ok = np.isfinite(vals)
    num = np.where(ok, vals * w[None, :], 0.0).sum(axis=1)
    den = np.sqrt(np.where(ok, (w ** 2)[None, :], 0.0).sum(axis=1))
    return np.where(den > 0, num / np.maximum(den, 1e-12), 0.0)


def main() -> None:
    setup_mpl_style()
    rng = np.random.default_rng(2026)
    print("=== RE-ENGINEERED 7-INDEPENDENT-DATASET / 9-CONTRAST BMPR2 MODIFIER ANALYSIS ===", flush=True)

    # Secondary 9-contrast (donor-level within each dataset, covariance-adjusted via Sigma)
    cohorts_z: Dict[str, pd.Series] = {}
    # Primary 7-independent-dataset contrasts (EXACTLY 1 donor-level contrast per GEO accession)
    indep_z: Dict[str, pd.Series] = {}
    indep_weights: Dict[str, float] = {}
    cohort_info: List[dict] = []

    # 1. GSE79613 (iPSC-ECs: 3 families; collapse Fam1_HPAH_P1..P3 into 1 family mean FIRST!)
    d79 = pd.read_csv(GEO_DIR / "GSE79613_DESeq2_vsd_exp.txt.gz", sep="\t").set_index("id")
    d79.index = d79.index.astype(str).str.upper()
    d79 = d79.groupby(level=0).mean()
    fam_diffs = []
    for fam in ("Fam1", "Fam2", "Fam3"):
        c_cols = [c for c in d79.columns if c.startswith(fam) and "Carrier" in c]
        h_cols = [c for c in d79.columns if c.startswith(fam) and "HPAH" in c]
        fam_diffs.append(d79[c_cols].mean(axis=1).values - d79[h_cols].mean(axis=1).values)
    z79_paired = paired_family_z_vector(np.column_stack(fam_diffs), d79.index)
    # Also compute ungrouped Welch only as diagnostic comparison
    m79_pos = np.array(["Carrier" in c for c in d79.columns])
    m79_neg = np.array(["HPAH" in c for c in d79.columns])
    z79_ungrouped = welch_z_vector(d79, m79_pos, m79_neg)
    cohorts_z["C1_iPSC_Carriers"] = z79_paired
    indep_z["I1_GSE79613_FamPaired"] = z79_paired
    indep_weights["I1_GSE79613_FamPaired"] = float(np.sqrt(3.0))  # 3 independent families
    cohort_info.append({"contrast": "C1_iPSC_Carriers", "dataset": "GSE79613", "in_indep7": True, "unit": "family (paired)", "n_pos": 3, "n_neg": 3, "layer": "Direct BMPR2 carriers (iPSC-EC, 3 families)"})
    print(f"  Loaded GSE79613 (family-paired, n=3 families): {d79.shape[0]} genes (Fam1 3 HPAH lines averaged)", flush=True)

    # 2. GSE10767 (B-cells: Elderly healthy BMPR2 carriers vs PAH, n=7 donors)
    d10 = load_geo_expression("GSE10767")
    g570 = load_gpl570_map()
    d10.index = pd.Index([g570.get(str(p), "") for p in d10.index])
    d10 = d10.loc[d10.index != ""].groupby(level=0).mean()
    d10 = np.log2(np.maximum(d10, 0.0) + 1.0)
    t10, _, _ = parse_geo_metadata("GSE10767")
    m10_pos = np.array(["no clinical" in t.lower() for t in t10])
    m10_neg = np.array(["clinical pah" in t.lower() for t in t10])
    z10 = welch_z_vector(d10, m10_pos, m10_neg)
    n10_p, n10_n = int(m10_pos.sum()), int(m10_neg.sum())
    cohorts_z["C2_Bcell_Carriers"] = z10
    indep_z["I2_GSE10767_Bcell"] = z10
    indep_weights["I2_GSE10767_Bcell"] = float(np.sqrt(4.0 * n10_p * n10_n / (n10_p + n10_n)))
    cohort_info.append({"contrast": "C2_Bcell_Carriers", "dataset": "GSE10767", "in_indep7": True, "unit": "donor", "n_pos": n10_p, "n_neg": n10_n, "layer": "Direct BMPR2 carriers (B-cell)"})
    print(f"  Loaded GSE10767: {d10.shape[0]} genes ({n10_p} healthy carriers vs {n10_n} PAH donors)", flush=True)

    # 3 & 4. GSE117261 (Human Lungs: Failed Donor vs FPAH, IPAH, AND combined FPAH+IPAH for indep-7)
    g6244 = load_gpl_symbol_map("GPL6244")
    d117 = load_geo_expression("GSE117261")
    d117.index = pd.Index([g6244.get(str(p), "") for p in d117.index])
    d117 = d117.loc[d117.index != ""].groupby(level=0).mean()
    _, ch117, _ = parse_geo_metadata("GSE117261")
    sub117 = np.array(ch117.get("pah_subtype", []))
    m117_ctrl = sub117 == "Failed Donor"
    m117_fpah = sub117 == "FPAH"
    m117_ipah = sub117 == "IPAH"
    m117_allpah = m117_fpah | m117_ipah
    cohorts_z["L1_Lung_FPAH"] = welch_z_vector(d117, m117_ctrl, m117_fpah)
    cohorts_z["L2_Lung_IPAH"] = welch_z_vector(d117, m117_ctrl, m117_ipah)
    indep_z["I3_GSE117261_LungAllPAH"] = welch_z_vector(d117, m117_ctrl, m117_allpah)
    n117_c, n117_f, n117_i = int(m117_ctrl.sum()), int(m117_fpah.sum()), int(m117_ipah.sum())
    n117_all = int(m117_allpah.sum())
    indep_weights["I3_GSE117261_LungAllPAH"] = float(np.sqrt(4.0 * n117_c * n117_all / (n117_c + n117_all)))
    cohort_info.append({"contrast": "L1_Lung_FPAH", "dataset": "GSE117261", "in_indep7": False, "unit": "donor", "n_pos": n117_c, "n_neg": n117_f, "layer": "Human Lung (Ctrl vs FPAH; shares 25 ctrl)"})
    cohort_info.append({"contrast": "L2_Lung_IPAH", "dataset": "GSE117261", "in_indep7": False, "unit": "donor", "n_pos": n117_c, "n_neg": n117_i, "layer": "Human Lung (Ctrl vs IPAH; shares 25 ctrl)"})
    cohort_info.append({"contrast": "I3_GSE117261_LungAllPAH", "dataset": "GSE117261", "in_indep7": True, "unit": "donor", "n_pos": n117_c, "n_neg": n117_all, "layer": "Human Lung (Ctrl vs FPAH+IPAH; unique)"})
    print(f"  Loaded GSE117261: {d117.shape[0]} genes (Ctrl={n117_c}, FPAH={n117_f}, IPAH={n117_i}, Combined={n117_all})", flush=True)

    # 5. GSE113439 (Human Lungs: Normal minus PAH)
    d113 = load_geo_expression("GSE113439")
    d113.index = pd.Index([g6244.get(str(p), "") for p in d113.index])
    d113 = d113.loc[d113.index != ""].groupby(level=0).mean()
    _, ch113, _ = parse_geo_metadata("GSE113439")
    ds113 = np.array(ch113.get("disease state", []))
    m113_ctrl = np.array(["normal" in s.lower() for s in ds113])
    m113_pah = np.array(["pah" in s.lower() for s in ds113])
    z113 = welch_z_vector(d113, m113_ctrl, m113_pah)
    n113_c, n113_p = int(m113_ctrl.sum()), int(m113_pah.sum())
    cohorts_z["L3_Lung_PAH"] = z113
    indep_z["I4_GSE113439_LungPAH"] = z113
    indep_weights["I4_GSE113439_LungPAH"] = float(np.sqrt(4.0 * n113_c * n113_p / (n113_c + n113_p)))
    cohort_info.append({"contrast": "L3_Lung_PAH", "dataset": "GSE113439", "in_indep7": True, "unit": "donor", "n_pos": n113_c, "n_neg": n113_p, "layer": "Human Lung (Ctrl vs PAH)"})
    print(f"  Loaded GSE113439: {d113.shape[0]} genes (Ctrl={n113_c}, PAH={n113_p})", flush=True)

    # 6 & 7. GSE256539 (GeoMx ROIs collapsed to TRUE DONOR MEANS first — ZERO ROI pseudoreplication!)
    e256_roi, meta256 = load_gse256539_microdissected()
    # Keep only intima/media control & plexiform/obliterative lesion ROIs; collapse by (donor, region)
    keep_regs = {"Control_IntimaMedia", "IPAH_Plexiform", "IPAH_Obliterative"}
    m_sub = meta256[meta256["region"].isin(keep_regs)].copy()
    gsm_col = "gsm" if "gsm" in m_sub.columns else ("index" if "index" in m_sub.columns else None)
    sample_ids = m_sub[gsm_col].values if gsm_col else m_sub.index.values
    e_sub = e256_roi[sample_ids].copy()
    # Diagnostic ROI-level counts (kept strictly for comparison logging!)
    roi_c = (m_sub["region"] == "Control_IntimaMedia").values
    roi_p = (m_sub["region"] == "IPAH_Plexiform").values
    roi_o = (m_sub["region"] == "IPAH_Obliterative").values
    z256_roi_plex_diag = welch_z_vector(e_sub, roi_c, roi_p)

    # Collapse (donor, region) -> 1 column per donor per region
    dr_keys = [f"{d}__{r}" for d, r in zip(m_sub["donor"], m_sub["region"])]
    e_dr = e_sub.copy()
    e_dr.columns = dr_keys
    e_dr = e_dr.T.groupby(level=0).mean().T
    dr_reg = np.array([c.split("__")[1] for c in e_dr.columns])
    md_c = dr_reg == "Control_IntimaMedia"
    md_p = dr_reg == "IPAH_Plexiform"
    md_o = dr_reg == "IPAH_Obliterative"
    cohorts_z["V1_Vessel_Plex"] = welch_z_vector(e_dr, md_c, md_p)
    cohorts_z["V2_Vessel_Oblit"] = welch_z_vector(e_dr, md_c, md_o)

    # Collapse to 1 single observation per biological donor (Ctrl Intima+Media vs IPAH Plexiform+Obliterative)
    donor_keys = [f"{d}__{'Ctrl' if r == 'Control_IntimaMedia' else 'IPAH'}" for d, r in zip(m_sub["donor"], m_sub["region"])]
    e_don = e_sub.copy()
    e_don.columns = donor_keys
    e_don = e_don.T.groupby(level=0).mean().T
    don_grp = np.array([c.split("__")[1] for c in e_don.columns])
    mdon_c = don_grp == "Ctrl"
    mdon_i = don_grp == "IPAH"
    indep_z["I5_GSE256539_VesselDonor"] = welch_z_vector(e_don, mdon_c, mdon_i)
    n256_dc, n256_di = int(mdon_c.sum()), int(mdon_i.sum())
    n256_dp, n256_do = int(md_p.sum()), int(md_o.sum())
    indep_weights["I5_GSE256539_VesselDonor"] = float(np.sqrt(4.0 * n256_dc * n256_di / (n256_dc + n256_di)))
    cohort_info.append({"contrast": "V1_Vessel_Plex", "dataset": "GSE256539", "in_indep7": False, "unit": "donor", "n_pos": int(md_c.sum()), "n_neg": n256_dp, "layer": "Microdissected vessel (donor-mean Ctrl vs Plex)"})
    cohort_info.append({"contrast": "V2_Vessel_Oblit", "dataset": "GSE256539", "in_indep7": False, "unit": "donor", "n_pos": int(md_c.sum()), "n_neg": n256_do, "layer": "Microdissected vessel (donor-mean Ctrl vs Oblit)"})
    cohort_info.append({"contrast": "I5_GSE256539_VesselDonor", "dataset": "GSE256539", "in_indep7": True, "unit": "donor", "n_pos": n256_dc, "n_neg": n256_di, "layer": "Microdissected vessel (donor-mean Ctrl vs All Lesion)"})
    print(f"  Loaded GSE256539 (DONOR-COLLAPSED): {e_don.shape[0]} genes ({n256_dc} Ctrl donors vs {n256_di} IPAH donors; collapsed from {int(roi_c.sum())}/{int(roi_p.sum())}/{int(roi_o.sum())} ROIs)", flush=True)

    # 8. GSE240921 (Human RVs: Compensated minus Decompensated)
    e2s = ensg_to_symbol_map()
    d24 = pd.read_parquet(CACHE_DIR / "240921.parquet")
    d24.index = pd.Index([e2s.get(str(g).split(".")[0], "") for g in d24.index])
    d24 = d24.loc[d24.index != ""].groupby(level=0).mean()
    m24_comp = np.array([("Comp" in c) for c in d24.columns])
    m24_dec = np.array([("Decomp" in c) or ("Failing" in c) for c in d24.columns])
    z24 = welch_z_vector(d24, m24_comp, m24_dec)
    n24_c, n24_d = int(m24_comp.sum()), int(m24_dec.sum())
    cohorts_z["R1_RV_240921"] = z24
    indep_z["I6_GSE240921_RV"] = z24
    indep_weights["I6_GSE240921_RV"] = float(np.sqrt(4.0 * n24_c * n24_d / (n24_c + n24_d)))
    cohort_info.append({"contrast": "R1_RV_240921", "dataset": "GSE240921", "in_indep7": True, "unit": "donor", "n_pos": n24_c, "n_neg": n24_d, "layer": "Human RV (Compensated vs Failing)"})
    print(f"  Loaded GSE240921: {d24.shape[0]} genes (Comp={n24_c}, Fail={n24_d})", flush=True)

    # 9. GSE345645 (Human RVs: pRV minus RVF)
    d34 = pd.read_csv(GEO_DIR / "GSE345645_gene_counts.csv.gz").set_index("target_id")
    d34.index = pd.Index([str(g).strip().upper() for g in d34.index])
    d34 = d34.groupby(level=0).mean()
    cs = d34.sum(axis=0).replace(0, np.nan)
    d34 = np.log2(d34.div(cs, axis=1) * 1e6 + 1.0)
    t34, ch34, _ = parse_geo_metadata("GSE345645")
    pid_to_state = {}
    for title, st in zip(t34, ch34.get("disease state", [])):
        parts = title.split("_")
        if len(parts) >= 2:
            pid_to_state[parts[1]] = st
    states34 = np.array([pid_to_state.get(str(c), "") for c in d34.columns])
    m34_prv = states34 == "pRV"
    m34_rvf = states34 == "RVF"
    z34 = welch_z_vector(d34, m34_prv, m34_rvf)
    n34_p, n34_r = int(m34_prv.sum()), int(m34_rvf.sum())
    cohorts_z["R2_RV_345645"] = z34
    indep_z["I7_GSE345645_RV"] = z34
    indep_weights["I7_GSE345645_RV"] = float(np.sqrt(4.0 * n34_p * n34_r / (n34_p + n34_r)))
    cohort_info.append({"contrast": "R2_RV_345645", "dataset": "GSE345645", "in_indep7": True, "unit": "donor", "n_pos": n34_p, "n_neg": n34_r, "layer": "Human RV (Preserved pRV vs Failing RVF)"})
    print(f"  Loaded GSE345645: {d34.shape[0]} genes (pRV={n34_p}, RVF={n34_r})", flush=True)

    # Build aligned matrices (require >= 7 of 9 contrasts AND >= 5 of 7 independent datasets)
    df_z = pd.DataFrame(cohorts_z)
    df_ind = pd.DataFrame(indep_z)
    keep_genes = df_z.index[(df_z.notna().sum(axis=1) >= 7) & (df_ind.reindex(df_z.index).notna().sum(axis=1) >= 5)]
    df_z = df_z.loc[keep_genes].copy()
    df_ind = df_ind.loc[keep_genes].copy()
    print(f"  Aligned gene matrix: {len(df_z)} genes across 7 independent datasets (9 donor-level contrasts)", flush=True)

    # Build 9x9 correlation matrix Sigma explicitly accounting for shared controls/donors!
    all_cols = list(df_z.columns)
    carr_cols = ["C1_iPSC_Carriers", "C2_Bcell_Carriers"]
    val_cols_9 = [c for c in all_cols if c not in carr_cols]
    ind_carr_cols = ["I1_GSE79613_FamPaired", "I2_GSE10767_Bcell"]
    ind_val_cols = [c for c in df_ind.columns if c not in ind_carr_cols]
    ind_all_cols = list(df_ind.columns)

    # Theoretical shared-control correlations (exact formula for difference-of-means sharing controls)
    rho_theo_l1_l2 = float(np.sqrt((n117_f * n117_i) / ((n117_f + n117_c) * (n117_i + n117_c))))
    # For V1/V2: share BOTH control donors (n256_dc) AND IPAH donors (n256_di)
    rho_theo_v1_v2 = float(np.sqrt((n256_dp * n256_do) / ((n256_dp + n256_dc) * (n256_do + n256_dc))))

    # Empirical null-trimmed correlations within shared-dataset pairs
    null_mask_l = (df_z["L3_Lung_PAH"].abs().fillna(0) < 1.5) & (df_z["R2_RV_345645"].abs().fillna(0) < 1.5)
    emp_l1_l2 = float(df_z.loc[null_mask_l, ["L1_Lung_FPAH", "L2_Lung_IPAH"]].corr().iloc[0, 1])
    emp_v1_v2 = float(df_z.loc[null_mask_l, ["V1_Vessel_Plex", "V2_Vessel_Oblit"]].corr().iloc[0, 1])

    sigma_9 = pd.DataFrame(np.eye(len(all_cols)), index=all_cols, columns=all_cols)
    rho_use_l = max(rho_theo_l1_l2, emp_l1_l2)
    rho_use_v = max(rho_theo_v1_v2, emp_v1_v2)
    sigma_9.loc["L1_Lung_FPAH", "L2_Lung_IPAH"] = sigma_9.loc["L2_Lung_IPAH", "L1_Lung_FPAH"] = rho_use_l
    sigma_9.loc["V1_Vessel_Plex", "V2_Vessel_Oblit"] = sigma_9.loc["V2_Vessel_Oblit", "V1_Vessel_Plex"] = rho_use_v
    sigma_9.to_csv(RESULTS_DIR / "bmpr2_shield_correlation_matrix.csv")

    naive_denom_9 = float(np.sqrt(len(all_cols)))
    cov_denom_9 = float(np.sqrt(sigma_9.values.sum()))
    vif_9 = float(sigma_9.values.sum() / len(all_cols))
    print(f"  [Sigma 9x9] L1-L2: theo={rho_theo_l1_l2:.3f}, emp_null={emp_l1_l2:.3f}, used={rho_use_l:.3f}", flush=True)
    print(f"  [Sigma 9x9] V1-V2: theo={rho_theo_v1_v2:.3f}, emp_null={emp_v1_v2:.3f}, used={rho_use_v:.3f}", flush=True)
    print(f"  [Sigma 9x9] Naive sqrt(9)={naive_denom_9:.3f} vs true sqrt(1^T Sigma 1)={cov_denom_9:.3f} | VIF={vif_9:.3f}", flush=True)

    # Diagnostic check: how much did ROI->donor collapse reduce GSE256539 Z-score inflation?
    shared_256 = df_z.index.intersection(z256_roi_plex_diag.index)
    med_abs_roi = float(np.median(np.abs(z256_roi_plex_diag.loc[shared_256])))
    med_abs_don = float(np.median(np.abs(df_z.loc[shared_256, "V1_Vessel_Plex"])))
    print(f"  [Pseudoreplication fix] GSE256539 Plexiform median |Z|: ROI-level={med_abs_roi:.2f} -> Donor-level={med_abs_don:.2f} (factor {med_abs_roi/max(med_abs_don,1e-6):.2f}x inflation removed!)", flush=True)

    # Compute naive (for audit comparison), covariance-adjusted 9-contrast, and PRIMARY 7-independent-dataset statistics!
    def stouffer_naive(sub: pd.DataFrame) -> np.ndarray:
        vals = sub.values
        k = np.sum(np.isfinite(vals), axis=1)
        s = np.nansum(vals, axis=1)
        return np.where(k > 0, s / np.sqrt(np.maximum(k, 1)), 0.0)

    df_z["n_cohorts"] = df_z[all_cols].notna().sum(axis=1)
    df_z["Z_carriers"] = stouffer_naive(df_z[carr_cols])  # GSE79613 & GSE10767 are independent
    df_z["p_carriers"] = 2.0 * stats.norm.sf(np.abs(df_z["Z_carriers"].values))
    df_z["q_carriers"] = bh_fdr(df_z["p_carriers"].values)
    df_z["Z_carrier_iPSC_ungrouped_diag"] = z79_ungrouped.reindex(df_z.index)
    df_z["Z_val_indep_5"] = stouffer_naive(df_ind[ind_val_cols])
    df_z["p_val_indep_5"] = 2.0 * stats.norm.sf(np.abs(df_z["Z_val_indep_5"].values))
    df_z["q_val_indep_5"] = bh_fdr(df_z["p_val_indep_5"].values)
    df_z["Z_indep_7"] = stouffer_naive(df_ind[ind_all_cols])
    df_z["p_indep_7"] = 2.0 * stats.norm.sf(np.abs(df_z["Z_indep_7"].values))
    df_z["q_indep_7"] = bh_fdr(df_z["p_indep_7"].values)
    df_z["Z_indep_7_weighted"] = weighted_stouffer(df_ind[ind_all_cols], indep_weights)
    df_z["p_indep_7_weighted"] = 2.0 * stats.norm.sf(np.abs(df_z["Z_indep_7_weighted"].values))
    df_z["q_indep_7_weighted"] = bh_fdr(df_z["p_indep_7_weighted"].values)

    df_z["Z_cov_9"] = cov_stouffer(df_z[all_cols], sigma_9)
    df_z["p_cov_9"] = 2.0 * stats.norm.sf(np.abs(df_z["Z_cov_9"].values))
    df_z["q_cov_9"] = bh_fdr(df_z["p_cov_9"].values)
    df_z["Z_naive_9_audit_only"] = stouffer_naive(df_z[all_cols])
    df_z["Z_validation_7_donor_audit"] = cov_stouffer(df_z[val_cols_9], sigma_9.loc[val_cols_9, val_cols_9])
    # Preserve clean alias for downstream read compatibility while pointing at TRUE covariance-adjusted Z!
    df_z["Z_meta_9"] = df_z["Z_cov_9"]
    df_z["p_meta_9"] = df_z["p_cov_9"]
    df_z["q_meta_9"] = df_z["q_cov_9"]
    df_z["Z_validation_7"] = df_z["Z_val_indep_5"]

    df_z["n_pos_indep7"] = (df_ind[ind_all_cols].fillna(0) > 0).sum(axis=1)
    df_z["n_neg_indep7"] = (df_ind[ind_all_cols].fillna(0) < 0).sum(axis=1)
    df_z["n_pos_cohorts"] = (df_z[all_cols].fillna(0) > 0).sum(axis=1)
    df_z["n_neg_cohorts"] = (df_z[all_cols].fillna(0) < 0).sum(axis=1)
    df_z["carrier_and_val_same_sign"] = (np.sign(df_z["Z_carriers"]) == np.sign(df_z["Z_val_indep_5"])) & (df_z["Z_carriers"] != 0)
    df_z["concordance_frac"] = np.maximum(df_z["n_pos_indep7"], df_z["n_neg_indep7"]) / np.maximum(df_ind[ind_all_cols].notna().sum(axis=1), 1)
    df_z["carrier_nominal_p05"] = df_z["p_carriers"] < 0.05

    # Honest evidence-tier classification separating direct carrier evidence from multi-tissue PAH association
    def assign_tier(row) -> str:
        if row["carrier_and_val_same_sign"] and row["p_carriers"] < 0.05 and row["q_val_indep_5"] < 0.05:
            return "Tier1_Carrier_Nominal_And_Indep5_FDR"
        if row["carrier_and_val_same_sign"] and row["q_indep_7"] < 0.05:
            return "Tier2_MultiTissue_Assoc_Carrier_Dir_Consistent_Penetrance_Unestablished"
        if row["q_val_indep_5"] < 0.05:
            return "Tier3_NonCarrier_Tissue_Remodeling_Only"
        return "Null_Or_Inconsistent"

    df_z["evidence_tier"] = df_z.apply(assign_tier, axis=1)

    # MDES at 80% power (two-sided alpha=0.05) for the carrier layer (3 family pairs + 7 B-cell donors)
    # Approximate SE for paired n=3 is ~1/sqrt(3)=0.577; unpaired 3v4 is ~sqrt(1/3+1/4)=0.764
    mdes80_gse79613_d = float(2.80 / np.sqrt(3.0))
    mdes80_gse10767_d = float(2.80 * np.sqrt(1.0 / n10_p + 1.0 / n10_n))
    mdes80_carrier_stouffer = float(2.80 / np.sqrt(2.0) * 0.5 * (1.0 / np.sqrt(3.0) + np.sqrt(1.0 / n10_p + 1.0 / n10_n)))

    # 2,000-permutation global concordance test on STRICT 7 INDEPENDENT DATASETS (zero shared controls!)
    n_perm = 2000
    obs_strong = int(((np.abs(df_z["Z_carriers"]) > 1.5) & (np.abs(df_z["Z_val_indep_5"]) > 2.0) & df_z["carrier_and_val_same_sign"]).sum())
    mat_val = df_z["Z_val_indep_5"].values
    zc_abs = np.abs(df_z["Z_carriers"].values)
    zc_sign = np.sign(df_z["Z_carriers"].values)
    perm_counts = np.zeros(n_perm, dtype=int)
    for b in range(n_perm):
        vp = rng.permutation(mat_val)
        perm_counts[b] = int(((zc_abs > 1.5) & (np.abs(vp) > 2.0) & (np.sign(vp) == zc_sign)).sum())
    perm_p = float((1 + np.sum(perm_counts >= obs_strong)) / (1 + n_perm))
    perm_mean = float(np.mean(perm_counts))
    enrich = obs_strong / max(perm_mean, 1e-6)
    print(f"  [Strict 7-indep permutation 2,000x] Observed={obs_strong} vs null={perm_mean:.1f} ({enrich:.2f}x, p={perm_p:.4f})", flush=True)
    print(f"  [Evidence Tiers] {df_z['evidence_tier'].value_counts().to_dict()}", flush=True)
    print(f"  [Direct Carrier Power] q_carriers<0.05={int((df_z['q_carriers']<0.05).sum())}, p_carriers<0.05={int((df_z['p_carriers']<0.05).sum())}, MDES80(GSE79613 d={mdes80_gse79613_d:.2f}, GSE10767 d={mdes80_gse10767_d:.2f})", flush=True)

    # Save compact (< 9.5 MB) genome-wide matrix + cohort inventory (keeps q3 compatibility aliases)
    df_out = df_z.reset_index().rename(columns={"index": "gene"})
    df_out = df_out.sort_values("Z_indep_7", ascending=False)
    df_out["evidence_tier"] = df_out["evidence_tier"].replace({
        "Tier2_MultiTissue_Assoc_Carrier_Dir_Consistent_Penetrance_Unestablished": "Tier2_MultiTissue_Assoc",
        "Tier3_NonCarrier_Tissue_Remodeling_Only": "Tier3_Tissue_Only",
        "Tier1_Carrier_Nominal_And_Indep5_FDR": "Tier1_Carrier_Nom_Indep5_FDR",
        "Null_Or_Inconsistent": "Null",
    })
    drop_dups = [c for c in ["Z_carrier_iPSC_ungrouped_diag", "Z_validation_7_donor_audit", "Z_naive_9_audit_only"] if c in df_out.columns]
    df_out.drop(columns=drop_dups).to_csv(RESULTS_DIR / "bmpr2_shield_genomewide_convergence.csv", index=False, float_format="%.4g")
    pd.DataFrame(cohort_info).to_csv(RESULTS_DIR / "bmpr2_shield_cohort_inventory.csv", index=False)

    # Explicitly inspect PDE8A, LTBP1, and classic candidates
    print("\n  EXPLICIT AUDIT OF CITED GENES (PDE8A, LTBP1, CLASSIC MODIFIERS):")
    audit_genes = ["PDE8A", "LTBP1", "BIRC3", "BMPR2", "SOX17", "KCNK3", "ACVRL1", "SMAD1", "SMAD5", "ID1", "ID3", "DNAJC19", "NFU1", "OSMR", "NOX4", "CA4"]
    df_classic = df_out[df_out["gene"].isin(audit_genes)][[
        "gene", "Z_carriers", "p_carriers", "q_carriers", "Z_val_indep_5", "q_val_indep_5",
        "Z_indep_7", "q_indep_7", "Z_cov_9", "q_cov_9", "n_pos_indep7", "n_neg_indep7", "evidence_tier",
    ]].sort_values("Z_indep_7", key=lambda s: np.abs(s), ascending=False)
    df_classic.to_csv(RESULTS_DIR / "bmpr2_shield_classic_gene_audit.csv", index=False)
    print(df_classic[["gene", "Z_carriers", "p_carriers", "Z_val_indep_5", "Z_indep_7", "q_indep_7", "Z_cov_9", "q_cov_9"]].to_string(index=False))

    # Select top 12 positive & top 12 negative strictly by independent 7-dataset convergence (same carrier & val sign)
    strict_prot = df_out[df_out["carrier_and_val_same_sign"] & (df_out["Z_carriers"] > 0.8) & (df_out["Z_val_indep_5"] > 2.0)].sort_values("Z_indep_7", ascending=False)
    strict_vuln = df_out[df_out["carrier_and_val_same_sign"] & (df_out["Z_carriers"] < -0.8) & (df_out["Z_val_indep_5"] < -2.0)].sort_values("Z_indep_7", ascending=True)
    top_prot = strict_prot.head(12) if len(strict_prot) >= 10 else df_out[df_out["carrier_and_val_same_sign"] & (df_out["Z_indep_7"] > 0)].sort_values("Z_indep_7", ascending=False).head(12)
    top_vuln = strict_vuln.head(12) if len(strict_vuln) >= 10 else df_out[df_out["carrier_and_val_same_sign"] & (df_out["Z_indep_7"] < 0)].sort_values("Z_indep_7", ascending=True).head(12)

    print("\n  TOP 10 POSITIVE (HIGHER IN HEALTHY/UNAFFECTED) — 7 INDEPENDENT DATASETS:")
    print(top_prot[["gene", "Z_carriers", "p_carriers", "Z_val_indep_5", "Z_indep_7", "q_indep_7", "Z_cov_9", "q_cov_9"]].head(10).to_string(index=False))
    print("\n  TOP 10 NEGATIVE (HIGHER IN AFFECTED/FAILING) — 7 INDEPENDENT DATASETS:")
    print(top_vuln[["gene", "Z_carriers", "p_carriers", "Z_val_indep_5", "Z_indep_7", "q_indep_7", "Z_cov_9", "q_cov_9"]].head(10).to_string(index=False))

    # Re-use cached OpenTargets annotations where available, query only new genes (keeps fast & offline-safe)
    ot_targets = list(dict.fromkeys(list(top_prot["gene"].head(12)) + list(top_vuln["gene"].head(12))))
    ot_cache_p = RESULTS_DIR / "bmpr2_shield_top24_opentargets_drugs.csv"
    df_ot_old = pd.read_csv(ot_cache_p) if ot_cache_p.exists() else pd.DataFrame()
    known_ot = set(df_ot_old["gene"].dropna()) if len(df_ot_old) else set()
    missing_ot = [g for g in ot_targets if g not in known_ot]
    if missing_ot:
        print(f"\n  Querying live OpenTargets GraphQL API for {len(missing_ot)} newly ranked genes...", flush=True)
        df_ot_new = query_opentargets_batch(missing_ot)
        cols_keep = ["gene", "ensembl_id", "lof_oe", "top_diseases", "max_cv_ph_score", "n_drugs_returned", "tractability", "top_clinical_drugs"]
        base_old = df_ot_old[[c for c in cols_keep if c in df_ot_old.columns]] if len(df_ot_old) else pd.DataFrame(columns=cols_keep)
        df_ot_all = pd.concat([base_old, df_ot_new], ignore_index=True).drop_duplicates("gene")
    else:
        df_ot_all = df_ot_old[[c for c in ["gene", "ensembl_id", "lof_oe", "top_diseases", "max_cv_ph_score", "n_drugs_returned", "tractability", "top_clinical_drugs"] if c in df_ot_old.columns]].copy()

    df_ot = df_ot_all[df_ot_all["gene"].isin(ot_targets)].merge(
        df_out[["gene", "Z_carriers", "p_carriers", "q_carriers", "Z_val_indep_5", "Z_indep_7", "q_indep_7", "Z_cov_9", "q_cov_9", "evidence_tier"]],
        on="gene", how="right",
    )
    df_ot["role"] = np.where(df_ot["Z_indep_7"] > 0, "PROTECTIVE_ASSOC_CANDIDATE", "VULNERABILITY_ASSOC_CANDIDATE")
    df_ot = df_ot.sort_values("Z_indep_7", ascending=False)
    df_ot.to_csv(ot_cache_p, index=False)

    # Save summary stats JSON
    summary = {
        "n_independent_datasets": 7,
        "n_donor_level_contrasts": 9,
        "n_genes_stitched": int(len(df_out)),
        "gse256539_donor_collapsed": {"ctrl_donors": n256_dc, "ipah_donors": n256_di, "median_abs_Z_roi_diag": round(med_abs_roi, 3), "median_abs_Z_donor": round(med_abs_don, 3)},
        "gse79613_family_paired": {"n_families": 3, "fam1_hpah_lines_averaged": 3},
        "sigma_9x9_vif": round(vif_9, 4),
        "sigma_9x9_naive_denom": round(naive_denom_9, 4),
        "sigma_9x9_true_denom": round(cov_denom_9, 4),
        "rho_L1_L2_used": round(rho_use_l, 4),
        "rho_V1_V2_used": round(rho_use_v, 4),
        "n_perm": n_perm,
        "obs_concordant_strong_indep7": obs_strong,
        "null_mean_indep7": round(perm_mean, 2),
        "enrichment_x_indep7": round(enrich, 3),
        "perm_p_indep7": round(perm_p, 5),
        "n_q_indep7_lt_005": int((df_out["q_indep_7"] < 0.05).sum()),
        "n_q_cov9_lt_005": int((df_out["q_cov_9"] < 0.05).sum()),
        "n_q_carriers_lt_005": int((df_out["q_carriers"] < 0.05).sum()),
        "n_p_carriers_lt_005": int((df_out["p_carriers"] < 0.05).sum()),
        "n_tier1": int((df_out["evidence_tier"] == "Tier1_Carrier_Nominal_And_Indep5_FDR").sum()),
        "n_tier2": int((df_out["evidence_tier"] == "Tier2_MultiTissue_Assoc_Carrier_Dir_Consistent_Penetrance_Unestablished").sum()),
        "mdes80_gse79613_d": round(mdes80_gse79613_d, 2),
        "mdes80_gse10767_d": round(mdes80_gse10767_d, 2),
        "mdes80_carrier_stouffer": round(mdes80_carrier_stouffer, 2),
        "top_positive_genes": list(top_prot["gene"].head(8)),
        "top_negative_genes": list(top_vuln["gene"].head(8)),
    }
    (RESULTS_DIR / "bmpr2_shield_summary.json").write_text(json.dumps(summary, indent=2))

    # Build crisp analytical 3-panel figure (ZERO subjective labels)
    fig = plt.figure(figsize=(16.8, 10.8))
    gs = GridSpec(2, 2, figure=fig, hspace=0.42, wspace=0.36)
    fig.suptitle(
        "Seven-Independent-Dataset Human BMPR2 Modifier Analysis (Donor-Level, Σ-Adjusted)",
        fontsize=15.0, fontweight="bold", color=PALETTE["navy"], y=0.98,
    )
    fig.text(
        0.5, 0.943,
        f"{len(df_out):,} genes  •  GSE256539 collapsed to 11 IPAH vs 5 Ctrl donors  •  GSE79613 paired across 3 families  •  9-contrast VIF = {vif_9:.2f}  •  Indep-7 perm p = {perm_p:.4f}",
        ha="center", fontsize=9.6, color=PALETTE["slate"],
    )

    # Panel A: Cross-dataset heatmap (strictly 7 independent datasets — 1 column per GEO accession)
    ax = fig.add_subplot(gs[0, :])
    hm_genes = list(top_prot["gene"].head(8)) + list(top_vuln["gene"].head(8))
    hm_df = df_ind.loc[hm_genes, ind_all_cols].copy()
    pretty_cols = [
        "GSE79613\n3-family\npaired EC", "GSE10767\nB-cell\n(n=7)",
        "GSE117261\nLung Ctrl vs\nFPAH+IPAH", "GSE113439\nLung Ctrl\nvs PAH",
        "GSE256539\nVessel donor\n(5 vs 11)",
        "GSE240921\nRV Comp vs\nFailing", "GSE345645\nRV pRV vs\nRVF",
    ]
    im = ax.imshow(np.clip(hm_df.values, -4.5, 4.5), aspect="auto", cmap="RdBu_r", vmin=-4.5, vmax=4.5)
    for i in range(hm_df.shape[0]):
        for j in range(hm_df.shape[1]):
            v = hm_df.values[i, j]
            txt = f"{v:+.1f}" if np.isfinite(v) else "·"
            col = "white" if (np.isfinite(v) and abs(v) > 2.4) else "#1E293B"
            ax.text(j, i, txt, ha="center", va="center", fontsize=8.0, fontweight="bold", color=col)
    ax.axhline(7.5, color="black", lw=2.0)
    ax.set_xticks(np.arange(len(pretty_cols)))
    ax.set_xticklabels(pretty_cols, fontsize=8.5)
    ax.set_yticks(np.arange(len(hm_genes)))
    ax.set_yticklabels(hm_genes, fontsize=8.8, fontweight="bold")
    ax.text(-1.12, 3.5, "HIGHER IN\nHEALTHY\n(Red = +Z)", ha="center", va="center", fontsize=7.6, fontweight="bold", color="#991B1B")
    ax.text(-1.12, 11.5, "HIGHER IN\nAFFECTED\n(Blue = -Z)", ha="center", va="center", fontsize=7.6, fontweight="bold", color="#1E3A8A")
    ax.set_title("A. Donor-Level Z-Scores Across 7 Independent Human Datasets (Zero Shared Controls or Regional Pseudoreplication)")
    cbar = fig.colorbar(im, ax=ax, shrink=0.88, pad=0.015)
    cbar.set_label("Z-score (+ = higher in healthy/unaffected)", fontsize=8.5)

    # Panel B: Carrier-only Z vs 5-dataset independent validation Z
    ax = fig.add_subplot(gs[1, 0])
    sc_x = df_out["Z_carriers"].values
    sc_y = df_out["Z_val_indep_5"].values
    ax.scatter(sc_x, sc_y, s=6, alpha=0.18, color=PALETTE["gray"], edgecolors="none", rasterized=True)
    ax.scatter(top_prot["Z_carriers"], top_prot["Z_val_indep_5"], s=40, color=PALETTE["teal"], edgecolor="white", lw=0.6, label="Top positive multi-tissue assoc.")
    ax.scatter(top_vuln["Z_carriers"], top_vuln["Z_val_indep_5"], s=40, color=PALETTE["red"], edgecolor="white", lw=0.6, label="Top negative multi-tissue assoc.")
    ax.axvline(-1.96, color="#64748B", lw=0.8, ls=":", label="Carrier nominal p = 0.05 (|Z| = 1.96)")
    ax.axvline(1.96, color="#64748B", lw=0.8, ls=":")
    for sym, color, off in [("PDE8A", "#1E3A8A", (-34, -13)), ("LTBP1", "#1E3A8A", (6, -12)), ("BIRC3", "#92400E", (6, 6))]:
        r = df_out[df_out["gene"] == sym]
        if len(r):
            rr = r.iloc[0]
            ax.scatter([rr["Z_carriers"]], [rr["Z_val_indep_5"]], s=68, color=color, edgecolor="white", lw=1.0, zorder=6)
            ax.annotate(f"{sym}\n(p_c={rr['p_carriers']:.2f})", (rr["Z_carriers"], rr["Z_val_indep_5"]),
                        xytext=off, textcoords="offset points", fontsize=7.0, fontweight="bold", color=color)
    ax.axhline(0, color="#334155", lw=0.9, ls="--")
    ax.axvline(0, color="#334155", lw=0.9, ls="--")
    ax.set_xlabel("Direct BMPR2 carriers (GSE79613 paired + GSE10767 Z)")
    ax.set_ylabel("5 independent non-carrier datasets (Z_val_indep_5)")
    ax.set_title("B. Carrier-Only Z vs. 5 Independent Validation Datasets\n(Causal penetrance modification remains unestablished when p_c >= 0.05)")
    ax.legend(loc="lower right", fontsize=7.3)
    style_axes_clean(ax)

    # Panel C: Strict 7-Independent Permutation Null + Bias-Correction Diagnostics
    ax = fig.add_subplot(gs[1, 1])
    ax.hist(perm_counts, bins=25, color=PALETTE["sky"], edgecolor="white", alpha=0.85, label="Null permutations (2,000x)")
    ax.axvline(obs_strong, color=PALETTE["red"], lw=2.6, label=f"Observed: {obs_strong} ({enrich:.2f}× null, p={perm_p:.4f})")
    ax.set_xlabel("Genes with |Z_carrier| > 1.5, |Z_val_indep_5| > 2.0, same sign")
    ax.set_ylabel("Count of permutations")
    ax.set_title("C. Global Cross-Dataset Concordance vs. Permutation Null\n(Note: global enrichment does not establish single-gene causality)")
    ax.legend(loc="upper right", fontsize=7.8)
    diag_txt = (
        f"Methodological Corrections Applied:\n"
        f"• GSE256539 ROI->Donor med|Z|: {med_abs_roi:.2f} → {med_abs_don:.2f}\n"
        f"• GSE79613 paired across 3 families (df=2)\n"
        f"• 9-contrast Σ-adjusted VIF = {vif_9:.2f} (√9={naive_denom_9:.2f}→{cov_denom_9:.2f})\n"
        f"• Indep-7 BH q<0.05: {summary['n_q_indep7_lt_005']:,} | Carrier q<0.05: {summary['n_q_carriers_lt_005']}\n"
        f"• Carrier 80% MDES (d): {mdes80_gse79613_d:.2f} (iPSC), {mdes80_gse10767_d:.2f} (B-cell)"
    )
    ax.text(0.03, 0.96, diag_txt, transform=ax.transAxes, fontsize=7.2,
            bbox=dict(boxstyle="round,pad=0.36", fc="#F8FAFC", ec=PALETTE["navy"], lw=1.0), va="top")
    style_axes_clean(ax)

    save_figure(fig, "bmpr2_shield_discovery.png")
    print("[BMPR2 RE-ENGINEERING OK] Saved updated bmpr2_shield_discovery.png & CSVs!")


if __name__ == "__main__":
    main()
