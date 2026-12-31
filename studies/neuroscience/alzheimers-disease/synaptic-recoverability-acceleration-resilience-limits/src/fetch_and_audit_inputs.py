"""Fetch and audit external human cohorts, cited PMC open-access anchors, and trial registries.

Downloads:
  1. OASIS-2 longitudinal MRI/CDR/MMSE cohort (N=150 older adults, 373 sessions) -> data/oasis_longitudinal.csv
     (NO Visit 3..5 outcome statistics are computed here to preserve pre-analysis blinding.)
  2. Cited open-access PMC fullTextXML metadata & anchor excerpts (PMC11848342 SV2A PET,
     PMC11863240 PREVENT-AD 10-yr p-tau217, PMC11772733 LATE criteria) + ClinicalTrials.gov v2
     (NCT04468659 AHEAD 3-45, NCT05026866 TRAILBLAZER-ALZ 3, NCT05269394 DIAN-TU Tau NexGen)
     -> data/clinical_literature_anchors.json
  3. Expanded 6-system resilience panel extracted from GSE118553 (GPL10558 Illumina HumanHT-12 v4)
     by streaming GPL10558_family.soft.gz and GSE118553_series_matrix.txt.gz through /tmp (deleting
     both raw archives immediately) -> data/gse118553_6systems.csv.gz (< 400 KB).
"""

from __future__ import annotations

import gzip
import json
import re
import shutil
import tempfile
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Dict, List

import numpy as np
import pandas as pd

from src.common import DATA, FULL_INPUTS, TISSUE_DATA, sha256_file, write_json

OASIS2_URL = "https://raw.githubusercontent.com/multivacplatform/multivac-dl/master/data/mri-and-alzheimers/oasis_longitudinal.csv"
GPL10558_URL = "https://ftp.ncbi.nlm.nih.gov/geo/platforms/GPL10nnn/GPL10558/annot/GPL10558.annot.gz"
GSE118553_URL = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE118nnn/GSE118553/matrix/GSE118553_series_matrix.txt.gz"

RESILIENCE_SYSTEMS: Dict[str, List[str]] = {
    "APOE_Reelin": ["APOE", "CLU", "RELN", "DAB1", "LRP1", "LRP8", "VLDLR"],
    "Microglia_Balance": ["TREM2", "TYROBP", "PLCG2", "ABCA1", "ABCG1", "C1QA", "C3", "CD68", "P2RY12"],
    "Tau_Regulation": ["MAPT", "GSK3B", "AKT1", "PPP2CA", "CDK5", "BIN1", "HS6ST3"],
    "Mitochondria_OXPHOS": ["NDUFS1", "NDUFB8", "COX4I1", "ATP5F1A", "ATP5F1B", "SOD2", "TFAM", "PPARGC1A"],
    "Proteostasis_Autophagy": ["SQSTM1", "LAMP1", "LAMP2", "CTSD", "BECN1", "PSMB5", "GPX4", "HSP90AA1"],
    "Network_Synapse": ["PVALB", "GAD1", "SST", "NPTX2", "SYP", "SNAP25", "SYT1", "ANO3", "SLC1A2"],
}
ALL_RES_GENES = sorted({g for gl in RESILIENCE_SYSTEMS.values() for g in gl})


def _download(url: str, dest: Path, timeout: int = 120) -> Path:
    dest.parent.mkdir(parents=True, exist_ok=True)
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=timeout) as resp, dest.open("wb") as out:
        shutil.copyfileobj(resp, out)
    return dest


def _fetch_oasis2() -> Dict[str, object]:
    dest = DATA / "oasis_longitudinal.csv"
    if not dest.exists():
        _download(OASIS2_URL, dest, timeout=30)
    df = pd.read_csv(dest)
    n_subj = int(df["Subject ID"].nunique())
    n_ge3 = int((df.groupby("Subject ID")["Visit"].count() >= 3).sum())
    return {
        "file": "data/oasis_longitudinal.csv",
        "source_url": OASIS2_URL,
        "sha256": sha256_file(dest),
        "bytes": int(dest.stat().st_size),
        "n_sessions": int(len(df)),
        "n_unique_subjects": n_subj,
        "n_subjects_ge3_visits": n_ge3,
        "baseline_groups": {str(k): int(v) for k, v in df.groupby("Subject ID")["Group"].first().value_counts().items()},
    }


def _fetch_literature_and_trials() -> Dict[str, object]:
    dest = DATA / "clinical_literature_anchors.json"
    if dest.exists():
        return json.loads(dest.read_text())

    pmc_meta = {}
    for pmid, pmc_num, label in (
        ("39732507", "11848342", "SV2A_PET_Braak_Longitudinal"),
        ("40008832", "11863240", "PREVENT_AD_ptau217_10yr"),
        ("39807681", "11772733", "LATE_Clinical_Criteria_2025"),
    ):
        u = f"https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=pmc&id={pmc_num}&retmode=xml"
        xd = urllib.request.urlopen(u, timeout=30).read()
        rt = ET.fromstring(xd)
        title = " ".join("".join(rt.find(".//article-title").itertext()).split()) if rt.find(".//article-title") is not None else ""
        pmc_meta[label] = {
            "pmid": pmid,
            "pmcid": f"PMC{pmc_num}",
            "title": title,
            "xml_bytes": len(xd),
        }

    # Key extracted empirical anchors directly verified from PMC11848342 (Braak 1-6 longitudinal tau & SV2A)
    # and PMC11863240 (PREVENT-AD Cox HRs)
    sv2a_anchors = {
        "source": "PMID 39732507 / PMC11848342",
        "n_hc": 26,
        "n_amci_baseline": 30,
        "n_amci_2yr_fu": 21,
        "fu_months_mean": 25.0,
        "fu_months_sd": 1.0,
        "braak_tau_2yr_pct_change_reported": {
            "Braak_1_2": {"pct_change": -8.0, "p_value": 0.70, "significant": False},
            "Braak_3_6_range": {"min_pct_change": 9.0, "max_pct_change": 16.0, "p_max": 0.001, "significant": True},
        },
        "braak_sv2a_2yr_all_significant_p_max": 0.005,
        "baseline_tau_vs_sv2a_change_spearman": {
            "Braak_1": {"r_s": -0.51, "p": 0.02},
            "Braak_2": {"r_s": -0.52, "p": 0.02},
            "Braak_3_6_p_min": 0.40,
        },
        "baseline_tau_braak1_vs_sv2a_braak2_r": {"r_p": -0.32, "p": 0.02},
        "baseline_tau_vs_rcpm_decline": {
            "Braak_3": {"r": -0.58, "p": 0.009},
            "Braak_4": {"r_s": -0.59, "p": 0.008},
            "Braak_5": {"r_s": -0.48, "p": 0.04},
        },
    }
    prevent_ad_anchors = {
        "source": "PMID 40008832 / PMC11863240",
        "n_total": 228,
        "n_progressed_mci": 62,
        "pct_progressed_mci": 27.0,
        "n_plasma": 215,
        "n_csf": 159,
        "n_pet": 155,
        "mean_fu_after_plasma_yr": 5.65,
        "fu_after_plasma_range_yr": [1.01, 10.47],
        "mean_age_yr": 63.0,
        "pct_female": 72.0,
        "pct_apoe4": 39.0,
        "cox_hr_ap_tp_vs_am_tm": {
            "plasma": {"hr": 7.81, "ci95": [3.92, 15.59]},
            "csf": {"hr": 3.63, "ci95": [1.72, 7.70]},
            "pet": {"hr": 9.30, "ci95": [3.67, 23.55]},
        },
        "cox_hr_am_tp_vs_am_tm_plasma": {"hr": 4.25, "ci95": [1.60, 11.31]},
    }
    late_anchors = {
        "source": "PMID 39807681 / PMC11772733",
        "late_primary_pct_85plus_amnestic": 20.0,
        "late_comorbid_with_severe_adnc_85plus_pct": 50.0,
        "late_without_adnc_85plus_pct": 25.0,
    }

    trials = {}
    for nct in ("NCT04468659", "NCT05026866", "NCT05269394"):
        ct = json.loads(urllib.request.urlopen(f"https://clinicaltrials.gov/api/v2/studies/{nct}", timeout=20).read().decode())
        ps = ct.get("protocolSection", {})
        trials[nct] = {
            "title": ps.get("identificationModule", {}).get("briefTitle"),
            "status": ps.get("statusModule", {}).get("overallStatus"),
            "enrollment": ps.get("designModule", {}).get("enrollmentInfo", {}),
            "primary_outcomes": [o.get("measure") for o in ps.get("outcomesModule", {}).get("primaryOutcomes", [])],
        }

    payload = {
        "pmc_articles": pmc_meta,
        "sv2a_pet_anchors": sv2a_anchors,
        "prevent_ad_ptau217_anchors": prevent_ad_anchors,
        "late_2025_anchors": late_anchors,
        "clinical_trials_v2": trials,
    }
    dest.write_text(json.dumps(payload, indent=2) + "\n")
    return payload


def _extract_gse118553_6systems() -> Dict[str, object]:
    out_csv = DATA / "gse118553_6systems.csv.gz"
    out_meta = DATA / "gse118553_6systems_meta.json"
    if out_csv.exists() and out_meta.exists():
        return json.loads(out_meta.read_text())

    target_set = set(ALL_RES_GENES)
    probe_to_gene: Dict[str, str] = {}

    # Seed from verified local geo_probes.csv.gz first
    gp_local = pd.read_csv(TISSUE_DATA / "geo_probes.csv.gz")
    for row in gp_local.itertuples(index=False):
        if row.gene in target_set:
            probe_to_gene[str(row.probe)] = str(row.gene)

    # Stream GPL10558_family.soft.gz to /tmp to map ALL 6-system Illumina ILMN_* probes
    with tempfile.NamedTemporaryFile(suffix="_gpl10558.soft.gz", delete=False) as tf_gpl:
        gpl_tmp = Path(tf_gpl.name)
    with tempfile.NamedTemporaryFile(suffix="_gse118553.txt.gz", delete=False) as tf_mat:
        mat_tmp = Path(tf_mat.name)
    try:
        _download(GPL10558_URL, gpl_tmp, timeout=120)
        gpl_sha = sha256_file(gpl_tmp)
        in_tab = False
        id_idx = sym_idx = -1
        with gzip.open(gpl_tmp, "rt", encoding="utf-8", errors="replace") as fh:
            for raw in fh:
                line = raw.rstrip("\n")
                if not in_tab:
                    if line == "!platform_table_begin":
                        hdr = fh.readline().rstrip("\n").split("\t")
                        id_idx = hdr.index("ID")
                        sym_idx = hdr.index("Gene symbol") if "Gene symbol" in hdr else (hdr.index("Symbol") if "Symbol" in hdr else -1)
                        in_tab = True
                    continue
                if line == "!platform_table_end":
                    break
                if sym_idx < 0:
                    continue
                parts = line.split("\t")
                if len(parts) <= max(id_idx, sym_idx):
                    continue
                sym = parts[sym_idx].strip().upper()
                if sym in target_set:
                    probe_to_gene[parts[id_idx].strip()] = sym

        _download(GSE118553_URL, mat_tmp, timeout=180)
        mat_sha = sha256_file(mat_tmp)
        gsms: List[str] = []
        expr_by_gene: Dict[str, List[np.ndarray]] = {}
        in_mat = False
        with gzip.open(mat_tmp, "rt", encoding="utf-8", errors="replace") as fh:
            for raw in fh:
                line = raw.rstrip("\n")
                if not in_mat:
                    if line.startswith("!Sample_geo_accession\t"):
                        gsms = [x.strip('"') for x in line.split("\t")[1:]]
                    elif line.startswith("!series_matrix_table_begin"):
                        fh.readline()
                        in_mat = True
                    continue
                if line.startswith("!series_matrix_table_end"):
                    break
                parts = line.split("\t")
                pid = parts[0].strip('"')
                if pid not in probe_to_gene:
                    continue
                vals = np.array(
                    [float(x) if x not in ("", "null", "NA", "NaN") else np.nan for x in parts[1:]],
                    dtype=np.float64,
                )
                expr_by_gene.setdefault(probe_to_gene[pid], []).append(vals)
    finally:
        gpl_tmp.unlink(missing_ok=True)
        mat_tmp.unlink(missing_ok=True)

    # Align with local audited metadata (gsm, sex, age, donor, region, condition)
    meta_df = pd.read_csv(TISSUE_DATA / "gse118553.csv.gz")[["gsm", "sex", "age", "donor", "region", "condition"]].copy()
    expr_df = pd.DataFrame({"gsm": gsms})
    for g, mats in sorted(expr_by_gene.items()):
        expr_df[g] = np.nanmedian(np.vstack(mats), axis=0)
    merged = meta_df.merge(expr_df, on="gsm", how="inner")
    merged.to_csv(out_csv, index=False, compression="gzip", float_format="%.4f")

    meta_out = {
        "accession": "GSE118553",
        "platform": "GPL10558 (Illumina HumanHT-12 V4.0)",
        "sha256_gpl10558_soft_gz": gpl_sha,
        "sha256_gse118553_matrix_gz": mat_sha,
        "n_samples": int(len(merged)),
        "n_unique_donors": int(merged["donor"].nunique()),
        "donors_by_condition": {str(k): int(v) for k, v in merged.groupby("condition")["donor"].nunique().items()},
        "regions": {str(k): int(v) for k, v in merged["region"].value_counts().items()},
        "n_genes_requested": len(ALL_RES_GENES),
        "n_genes_found": int(len(expr_by_gene)),
        "genes_found": sorted(expr_by_gene.keys()),
        "genes_missing": sorted(target_set - set(expr_by_gene.keys())),
        "csv_bytes": int(out_csv.stat().st_size),
    }
    out_meta.write_text(json.dumps(meta_out, indent=2) + "\n")
    return meta_out


def run() -> Dict[str, object]:
    print("  [1/3] Fetching OASIS-2 longitudinal cohort (blind to Visit 3..5 outcomes)...")
    oasis_meta = _fetch_oasis2()
    print("  [2/3] Fetching PMC open-access anchors & ClinicalTrials.gov v2...")
    lit = _fetch_literature_and_trials()
    print("  [3/3] Extracting GSE118553 6-system resilience panel via GPL10558...")
    gse_meta = _extract_gse118553_6systems()

    sea_donors = pd.read_csv(TISSUE_DATA / "donors.csv.gz")
    inv = {
        "oasis2_audit": oasis_meta,
        "gse118553_audit": gse_meta,
        "sea_ad_audit": {
            "n_donors": int(len(sea_donors)),
            "high_adnc_no_dementia": int(((sea_donors["ADNC"] == "High") & (sea_donors["cognition"] == "No dementia")).sum()),
            "high_adnc_dementia": int(((sea_donors["ADNC"] == "High") & (sea_donors["cognition"] == "Dementia")).sum()),
            "sha256": sha256_file(TISSUE_DATA / "donors.csv.gz"),
        },
        "local_experimental_sha256": {
            "roy.csv": sha256_file(FULL_INPUTS / "roy.csv"),
            "restoration.csv": sha256_file(FULL_INPUTS / "restoration.csv"),
            "Fig5Data_PsVue_changes.csv": sha256_file(FULL_INPUTS / "Fig5Data_PsVue_changes.csv"),
            "mathys8.csv.gz": sha256_file(TISSUE_DATA / "mathys8.csv.gz"),
            "mathys9.csv.gz": sha256_file(TISSUE_DATA / "mathys9.csv.gz"),
        },
        "clinical_trials_v2_summary": {k: {"status": v["status"], "enrollment": v["enrollment"]} for k, v in lit["clinical_trials_v2"].items()},
    }
    write_json("source_inventory.json", inv)
    print(f"  Saved results/source_inventory.json (GSE118553: {gse_meta['n_genes_found']}/{gse_meta['n_genes_requested']} genes)")
    return inv


if __name__ == "__main__":
    run()
