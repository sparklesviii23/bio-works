"""Fetch and programmatically audit all public biological datasets for Study 14.

Outputs compact audited tables under data/ (< 1 MB total) and results/source_inventory.json.
No raw multi-MB downloads (PDBs, GSE138852 counts) are retained on disk.
"""

from __future__ import annotations

import csv
import gzip
import io
import json
import math
import re
import subprocess
import tempfile
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Dict, List, Optional, Tuple

import numpy as np
import pandas as pd

from src.common import DATA, RESULTS, canonical_variant_key, ensure_dirs, sha256_file, write_json

PMC_BASE = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=pmc&id={pid}&retmode=xml"
AM_RAW = "https://raw.githubusercontent.com/jiyeonsongg/am_analysis/main"
GSE138852_COV_URL = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE138nnn/GSE138852/suppl/GSE138852_covariates.csv.gz"
GSE138852_CNT_URL = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE138nnn/GSE138852/suppl/GSE138852_counts.csv.gz"

AA3_TO_1 = {
    "ALA": "A", "ARG": "R", "ASN": "N", "ASP": "D", "CYS": "C",
    "GLN": "Q", "GLU": "E", "GLY": "G", "HIS": "H", "ILE": "I",
    "LEU": "L", "LYS": "K", "MET": "M", "PHE": "F", "PRO": "P",
    "SER": "S", "THR": "T", "TRP": "W", "TYR": "Y", "VAL": "V",
}

GSEC_GENES = ["PSEN1", "PSEN2", "NCSTN", "APH1A", "APH1B", "PSENEN", "APP"]


def _http_get(url: str, timeout: int = 30) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": "bio-works-research/1.0"})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()


def _curl_download(url: str, dest: Path, timeout: int = 180) -> Path:
    dest.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ["curl", "-fsSL", "--retry", "3", "--max-time", str(timeout), "-o", str(dest), url],
        check=True,
    )
    return dest


def _parse_float(val: str) -> Optional[float]:
    if val is None:
        return None
    s = str(val).strip().replace(",", "").replace("\u2212", "-").replace("\u2013", "-")
    if s in ("", "-", "–", "—", "n/a", "n.a", "n.a.", "NA", "ND", "nd"):
        return None
    m = re.search(r"[-+]?\d*\.?\d+(?:[eE][-+]?\d+)?", s)
    if not m:
        return None
    return float(m.group(0))


def _xml_table_rows(root: ET.Element, idx: int) -> List[List[str]]:
    tbl = root.findall(".//table-wrap")[idx]
    rows: List[List[str]] = []
    for tr in tbl.findall(".//tr"):
        cells = [" ".join("".join(c.itertext()).split()) for c in tr.findall("./*")]
        if cells:
            rows.append(cells)
    return rows


def _fetch_pmc9464800_liu2023() -> Dict[str, object]:
    """Parse Liu 2023 Table 1 (PSEN1 discovery) and Table 3 (living human CSF holdout)."""
    xml_bytes = _http_get(PMC_BASE.format(pid="9464800"), timeout=40)
    root = ET.fromstring(xml_bytes)

    # Table 1: PSEN1 mutations + WT
    t1_rows = _xml_table_rows(root, 0)
    pep_cols = ["ab37", "ab38", "ab39", "ab40", "ab42", "ab43"]
    recs = []
    for r in t1_rows[1:]:
        if len(r) < 8:
            continue
        mut_raw = r[0].strip()
        is_wt = mut_raw.upper().startswith("WT")
        aao = _parse_float(r[1])
        vals = [_parse_float(r[i]) for i in range(2, 8)]
        rec = {
            "mutation_raw": mut_raw,
            "variant_key": "WT" if is_wt else canonical_variant_key(mut_raw),
            "is_wt": is_wt,
            "aao": aao if aao is not None else np.nan,
        }
        for col, v in zip(pep_cols, vals):
            rec[col] = v if v is not None else np.nan
        rec["any_zero_lod"] = any((v is not None and v <= 0.0) for v in vals)
        rec["n_zero_lod"] = sum(1 for v in vals if (v is not None and v <= 0.0))
        recs.append(rec)

    df = pd.DataFrame(recs)
    # Audit LOD zeros & compute half-minimum-positive imputation columns
    lod_min_pos: Dict[str, float] = {}
    for col in pep_cols:
        pos = df.loc[df[col] > 0.0, col]
        min_pos = float(pos.min())
        lod_min_pos[col] = min_pos
        df[f"{col}_imp"] = df[col].where(df[col] > 0.0, 0.5 * min_pos)
    df["total_ab"] = df[pep_cols].sum(axis=1)
    df["total_ab_imp"] = df[[f"{c}_imp" for c in pep_cols]].sum(axis=1)

    n_wt = int(df["is_wt"].sum())
    n_mut = int((~df["is_wt"]).sum())
    n_mut_with_aao = int(((~df["is_wt"]) & df["aao"].notna()).sum())
    n_zero_rows = int((~df["is_wt"] & df["any_zero_lod"]).sum())
    zero_by_pep = {col: int(((~df["is_wt"]) & (df[col] <= 0.0)).sum()) for col in pep_cols}

    assert n_wt == 3, f"Expected 3 WT rows in Liu Table 1, got {n_wt}"
    assert n_mut >= 130, f"Expected ~131 mutant rows in Liu Table 1, got {n_mut}"

    out_psen1 = DATA / "psen1_liu2023_discovery.csv"
    df.to_csv(out_psen1, index=False)

    # Table 3: Living human sporadic CSF (handle rowspan on diagnosis group!)
    t3_rows = _xml_table_rows(root, 2)
    csf_recs = []
    cur_group = None
    for r in t3_rows[1:]:
        if len(r) == 7:
            cur_group = r[0].strip().upper()
            vals = [_parse_float(r[i]) for i in range(1, 7)]
        elif len(r) == 6 and cur_group is not None:
            vals = [_parse_float(r[i]) for i in range(0, 6)]
        else:
            continue
        if cur_group not in ("CN", "MCI", "AD"):
            raise ValueError(f"Unexpected CSF diagnosis group in Table 3: {cur_group}")
        csf_rec = {"group": cur_group}
        for col, v in zip(pep_cols, vals):
            csf_rec[col] = v if v is not None else np.nan
        csf_rec["any_zero_lod"] = any((v is not None and v <= 0.0) for v in vals)
        csf_recs.append(csf_rec)

    csf_df = pd.DataFrame(csf_recs)
    grp_counts = {k: int(v) for k, v in csf_df["group"].value_counts().items()}
    assert grp_counts == {"CN": 38, "MCI": 25, "AD": 16}, f"CSF counts mismatch: {grp_counts}"

    for col in pep_cols:
        pos = csf_df.loc[csf_df[col] > 0.0, col]
        csf_df[f"{col}_imp"] = csf_df[col].where(csf_df[col] > 0.0, 0.5 * float(pos.min()))

    out_csf = DATA / "human_csf_liu2023_holdout.csv"
    csf_df.to_csv(out_csf, index=False)

    return {
        "pmcid": "PMC9464800",
        "pmid": "35278341",
        "psen1_file": "data/psen1_liu2023_discovery.csv",
        "psen1_sha256": sha256_file(out_psen1),
        "n_wt": n_wt,
        "n_mut": n_mut,
        "n_mut_with_aao": n_mut_with_aao,
        "n_mut_any_zero_lod": n_zero_rows,
        "zero_lod_by_peptide": zero_by_pep,
        "min_positive_lod_pg_ml": lod_min_pos,
        "csf_file": "data/human_csf_liu2023_holdout.csv",
        "csf_sha256": sha256_file(out_csf),
        "csf_group_counts": grp_counts,
        "csf_total": int(len(csf_df)),
        "csf_any_zero_rows": int(csf_df["any_zero_lod"].sum()),
    }


def _fetch_petit2022_mef_holdout(liu_keys: set[str], merged_aao: Dict[str, float]) -> Dict[str, object]:
    """Merge PSEN1_Petit.csv (5-peptide MEF assay) with PMC9156411 Table 1 clinical AAO."""
    xml_bytes = _http_get(PMC_BASE.format(pid="9156411"), timeout=30)
    root = ET.fromstring(xml_bytes)
    t1_rows = _xml_table_rows(root, 0)
    xml_aao: Dict[str, float] = {}
    xml_pos: Dict[str, str] = {}
    for r in t1_rows[1:]:
        if len(r) < 3:
            continue
        k = canonical_variant_key(r[0])
        xml_pos[k] = r[1].strip()
        m = re.match(r"^\s*(\d+(?:\.\d+)?)", r[2])
        if m:
            xml_aao[k] = float(m.group(1))

    raw_csv = _http_get(f"{AM_RAW}/raw_data/PSEN1_Petit.csv", timeout=30).decode("utf-8")
    p_df = pd.read_csv(io.StringIO(raw_csv))
    # Inspect WT / peptide columns robustly
    def find_col(prefix: str) -> str:
        for c in p_df.columns:
            if prefix in c and "SD" not in c:
                return c
        raise KeyError(f"Column matching {prefix} not found in PSEN1_Petit.csv: {list(p_df.columns[:15])}")

    c37, c38, c40, c42, c43 = [find_col(p) for p in ("37", "38", "40", "42", "43")]
    recs = []
    for _, row in p_df.iterrows():
        mut_raw = str(row["Mutation"]).strip()
        is_wt = mut_raw.upper() in ("WT", "WT-PSEN1", "WILD-TYPE", "WILDTYPE")
        vk = "WT" if is_wt else canonical_variant_key(mut_raw)
        if vk in xml_aao:
            aao, aao_src = xml_aao[vk], "PMC9156411_Table1"
        elif vk in merged_aao:
            aao, aao_src = merged_aao[vk], "Sun2017_PSEN1_merged"
        else:
            aao, aao_src = np.nan, "missing"
        vals = {
            "ab37": float(row[c37]) if pd.notna(row[c37]) else np.nan,
            "ab38": float(row[c38]) if pd.notna(row[c38]) else np.nan,
            "ab40": float(row[c40]) if pd.notna(row[c40]) else np.nan,
            "ab42": float(row[c42]) if pd.notna(row[c42]) else np.nan,
            "ab43": float(row[c43]) if pd.notna(row[c43]) else np.nan,
        }
        any_zero = any(np.isfinite(v) and v <= 0.0 for v in vals.values())
        recs.append({
            "mutation_raw": mut_raw,
            "variant_key": vk,
            "is_wt": is_wt,
            "position": xml_pos.get(vk, ""),
            "aao": aao,
            "aao_source": aao_src,
            "disjoint_from_liu2023": (not is_wt) and (vk not in liu_keys),
            "any_zero_lod": any_zero,
            **vals,
        })
    df = pd.DataFrame(recs)
    # Note: Petit CSV reports % of WT peptide total; check whether WT row exists
    has_wt_row = bool(df["is_wt"].any())
    for col in ("ab37", "ab38", "ab40", "ab42", "ab43"):
        pos = df.loc[df[col] > 0.0, col]
        min_pos = float(pos.min()) if len(pos) else 0.01
        df[f"{col}_imp"] = df[col].where(df[col] > 0.0, 0.5 * min_pos)
    df["total_ab"] = df[["ab37", "ab38", "ab40", "ab42", "ab43"]].sum(axis=1)

    out = DATA / "psen1_petit2022_mef_holdout.csv"
    df.to_csv(out, index=False)

    non_wt = df[~df["is_wt"]]
    with_aao = non_wt[non_wt["aao"].notna()]
    return {
        "pmcid": "PMC9156411",
        "pmid": "35365805",
        "file": "data/psen1_petit2022_mef_holdout.csv",
        "sha256": sha256_file(out),
        "n_total_rows": int(len(df)),
        "has_wt_row": has_wt_row,
        "n_mut": int(len(non_wt)),
        "n_mut_with_aao": int(len(with_aao)),
        "n_disjoint_from_liu2023": int(non_wt["disjoint_from_liu2023"].sum()),
        "n_disjoint_with_aao": int(with_aao["disjoint_from_liu2023"].sum()),
        "n_overlap_with_liu2023": int((~non_wt["disjoint_from_liu2023"]).sum()),
        "n_any_zero_lod": int(non_wt["any_zero_lod"].sum()),
        "aao_source_counts": {str(k): int(v) for k, v in with_aao["aao_source"].value_counts().items()},
    }


def _fetch_psen2_homology_holdout() -> Dict[str, object]:
    """Parse PMC11667513 TABLE 1: PSEN2 variants + homologous PSEN1 pairs."""
    xml_bytes = _http_get(PMC_BASE.format(pid="11667513"), timeout=40)
    root = ET.fromstring(xml_bytes)
    rows = _xml_table_rows(root, 0)
    # Row 0: group header; Row 1: PSEN2 | PSEN1 subheader; Row 2: WT | WT
    recs = []
    for r in rows[2:]:
        # Pad to 10 cols if trailing empty cells were omitted
        rr = r + [""] * max(0, 10 - len(r))
        p2_var, p1_var = rr[0].strip(), rr[1].strip()
        is_wt = p2_var.upper() == "WT"
        acmg2 = rr[8].strip()
        acmg1 = rr[9].strip()

        def classify_acmg(s: str) -> str:
            sl = s.lower()
            if "likely benign" in sl or re.search(r"\bbenign\b", sl):
                if "pathogenic" in sl:
                    return "conflicting"
                return "B_LB"
            if "likely pathogenic" in sl or re.search(r"\bpathogenic\b", sl):
                return "P_LP"
            return "VUS_or_NC"

        recs.append({
            "is_wt": is_wt,
            "psen2_variant": p2_var,
            "psen2_key": "WT" if is_wt else canonical_variant_key(p2_var),
            "psen1_variant": p1_var,
            "psen1_key": "WT" if (is_wt and p1_var.upper() == "WT") else (canonical_variant_key(p1_var) if p1_var else ""),
            "psen2_aao": _parse_float(rr[2]) if _parse_float(rr[2]) is not None else np.nan,
            "psen1_aao": _parse_float(rr[3]) if _parse_float(rr[3]) is not None else np.nan,
            "psen2_ab42_40": _parse_float(rr[4]) if _parse_float(rr[4]) is not None else np.nan,
            "psen1_ab42_40": _parse_float(rr[5]) if _parse_float(rr[5]) is not None else np.nan,
            "psen2_ab37_42": _parse_float(rr[6]) if _parse_float(rr[6]) is not None else np.nan,
            "psen1_ab37_42": _parse_float(rr[7]) if _parse_float(rr[7]) is not None else np.nan,
            "psen2_acmg_raw": acmg2,
            "psen1_acmg_raw": acmg1,
            "psen2_acmg_class": classify_acmg(acmg2),
            "psen1_acmg_class": classify_acmg(acmg1),
        })

    df = pd.DataFrame(recs)
    wt_row = df[df["is_wt"]].iloc[0]
    assert abs(float(wt_row["psen2_ab42_40"]) - 0.15) < 1e-6
    assert abs(float(wt_row["psen2_ab37_42"]) - 0.44) < 1e-6
    assert abs(float(wt_row["psen1_ab37_42"]) - 0.41) < 1e-6
    assert (df["psen2_variant"] == "A85V").any()
    assert (df["psen2_variant"] == "T122R").any()
    assert (df["psen2_variant"] == "D439A").any()

    out = DATA / "psen2_homology_holdout.csv"
    df.to_csv(out, index=False)

    non_wt = df[~df["is_wt"]]
    pairs_both_aao = non_wt[non_wt["psen2_aao"].notna() & non_wt["psen1_aao"].notna()]
    return {
        "pmcid": "PMC11667513",
        "pmid": "39559858",
        "file": "data/psen2_homology_holdout.csv",
        "sha256": sha256_file(out),
        "wt_psen2_ab42_40": float(wt_row["psen2_ab42_40"]),
        "wt_psen2_ab37_42": float(wt_row["psen2_ab37_42"]),
        "wt_psen1_ab42_40": float(wt_row["psen1_ab42_40"]),
        "wt_psen1_ab37_42": float(wt_row["psen1_ab37_42"]),
        "n_psen2_mut": int(len(non_wt)),
        "n_psen2_with_aao": int(non_wt["psen2_aao"].notna().sum()),
        "n_psen2_with_ab37_42": int(non_wt["psen2_ab37_42"].notna().sum()),
        "n_homologous_pairs_both_aao": int(len(pairs_both_aao)),
        "psen2_acmg_counts": {str(k): int(v) for k, v in non_wt["psen2_acmg_class"].value_counts().items()},
    }


def _fetch_vep_liposome_and_pillai(liu_keys: set[str]) -> Tuple[Dict[str, object], Dict[str, float]]:
    """Fetch Sun 2017 liposome + VEP benchmarks, AF3 RSA, and Pillai PSEN1/PSEN2/APP CSVs."""
    merged_txt = _http_get(f"{AM_RAW}/processed_data/PSEN1_merged.csv", timeout=30).decode("utf-8")
    mdf = pd.read_csv(io.StringIO(merged_txt))
    rsa1 = pd.read_csv(io.StringIO(_http_get(f"{AM_RAW}/processed_data/PSEN1_AF3_RSA.csv", timeout=20).decode("utf-8")))
    rsa2 = pd.read_csv(io.StringIO(_http_get(f"{AM_RAW}/processed_data/PSEN2_AF3_RSA.csv", timeout=20).decode("utf-8")))

    # Match available VEP columns dynamically
    wanted_veps = [
        "AlphaMissense_score", "ESM1b_score", "REVEL_score", "CADD_raw",
        "BayesDel_addAF_score", "ClinPred_score", "SIFT_score", "Polyphen2_HDIV_score",
    ]
    keep_cols = [
        "Mutation", "AAO", "Total Activity", "Ab42/Ab40 ratio",
        "Amount of Ab40", "Amount of Ab42", "aaref", "aaalt",
    ] + [c for c in wanted_veps if c in mdf.columns]
    sub = mdf[keep_cols].copy()
    sub["variant_key"] = sub["Mutation"].map(canonical_variant_key)
    sub["resnum"] = sub["variant_key"].str.extract(r"(\d+)").astype(float)
    sub = sub.merge(rsa1[["ResNum", "RSA"]].rename(columns={"ResNum": "resnum", "RSA": "af3_rsa"}), on="resnum", how="left")
    sub["disjoint_from_liu2023"] = ~sub["variant_key"].isin(liu_keys)

    out_vep = DATA / "vep_and_liposome_benchmark.csv"
    sub.to_csv(out_vep, index=False)

    # Build AAO lookup for any Petit variant absent from PMC9156411 Table 1
    merged_aao: Dict[str, float] = {}
    for _, row in sub.iterrows():
        if pd.notna(row["AAO"]):
            merged_aao[str(row["variant_key"])] = float(row["AAO"])

    # Pillai PSEN1 / PSEN2 / APP
    pillai_frames = []
    for gene, fn in [("PSEN1", "PSEN1_Pillai.csv"), ("PSEN2", "PSEN2_Pillai.csv"), ("APP", "APP_Pillai.csv")]:
        pdf = pd.read_csv(io.StringIO(_http_get(f"{AM_RAW}/raw_data/{fn}", timeout=30).decode("utf-8")))
        c40 = [c for c in pdf.columns if "40" in c and "42" not in c][0]
        c42 = [c for c in pdf.columns if "42" in c and "40" not in c][0]
        crat = [c for c in pdf.columns if "42/40" in c][0]
        cols = {"Mutation": "mutation_raw", c40: "ab40_rel_wt", c42: "ab42_rel_wt", crat: "ab42_40_ratio"}
        for vc in ("AlphaMissense_score", "ESM1b_score", "REVEL_score", "CADD_raw"):
            if vc in pdf.columns:
                cols[vc] = vc
        part = pdf[list(cols.keys())].rename(columns=cols).copy()
        part["gene"] = gene
        part["variant_key"] = part["mutation_raw"].map(canonical_variant_key)
        part["resnum"] = part["variant_key"].str.extract(r"(\d+)").astype(float)
        if gene == "PSEN2":
            part = part.merge(rsa2[["ResNum", "RSA"]].rename(columns={"ResNum": "resnum", "RSA": "af3_rsa"}), on="resnum", how="left")
        elif gene == "PSEN1":
            part = part.merge(rsa1[["ResNum", "RSA"]].rename(columns={"ResNum": "resnum", "RSA": "af3_rsa"}), on="resnum", how="left")
        else:
            part["af3_rsa"] = np.nan
        pillai_frames.append(part)

    pillai_all = pd.concat(pillai_frames, ignore_index=True)
    out_pillai = DATA / "pillai_psen1_psen2_app.csv"
    pillai_all.to_csv(out_pillai, index=False)

    # Also save compact PSEN1/PSEN2 RSA tables for Module 1/2 VEP lookup
    rsa1.to_csv(DATA / "psen1_af3_rsa.csv", index=False)
    rsa2.to_csv(DATA / "psen2_af3_rsa.csv", index=False)

    info = {
        "vep_liposome_file": "data/vep_and_liposome_benchmark.csv",
        "vep_liposome_sha256": sha256_file(out_vep),
        "n_sun2017_rows": int(len(sub)),
        "n_sun2017_with_aao": int(sub["AAO"].notna().sum()),
        "n_sun2017_overlap_liu": int((~sub["disjoint_from_liu2023"]).sum()),
        "n_sun2017_disjoint_liu": int(sub["disjoint_from_liu2023"].sum()),
        "vep_columns_present": [c for c in wanted_veps if c in sub.columns],
        "pillai_file": "data/pillai_psen1_psen2_app.csv",
        "pillai_counts": {str(k): int(v) for k, v in pillai_all["gene"].value_counts().items()},
    }
    return info, merged_aao


def _fetch_gtex_and_gse138852_stoichiometry() -> Dict[str, object]:
    """Fetch GTEx v8 brain TPM and stream GSE138852 entorhinal snRNA-seq UMI pools via /tmp."""
    gtex_rows = []
    for sym in GSEC_GENES:
        ref = json.loads(_http_get(f"https://gtexportal.org/api/v2/reference/gene?geneId={sym}&datasetId=gtex_v8", timeout=20))
        gid = ref["data"][0]["gencodeId"]
        expr = json.loads(_http_get(f"https://gtexportal.org/api/v2/expression/medianGeneExpression?gencodeId={gid}&datasetId=gtex_v8", timeout=20))
        for item in expr["data"]:
            ts = item["tissueSiteDetailId"]
            if ts.startswith("Brain_"):
                gtex_rows.append({"gene": sym, "gencode_id": gid, "tissue": ts, "median_tpm": float(item["median"])})
    gtex_df = pd.DataFrame(gtex_rows)
    out_gtex = DATA / "gtex_brain_gsecretase_tpm.csv"
    gtex_df.to_csv(out_gtex, index=False)

    # Stream GSE138852 covariates + counts through temporary directory (deleted immediately)
    with tempfile.TemporaryDirectory(prefix="gse138852_") as tmpdir:
        tmp = Path(tmpdir)
        cov_p = _curl_download(GSE138852_COV_URL, tmp / "cov.csv.gz", timeout=90)
        cnt_p = _curl_download(GSE138852_CNT_URL, tmp / "cnt.csv.gz", timeout=180)
        cov = pd.read_csv(cov_p)
        # First column is cell barcode (e.g., AAAC..._AD5_AD6)
        bc_col = cov.columns[0]
        cov["barcode"] = cov[bc_col].astype(str)
        cov["pool"] = cov["barcode"].str.split("_", n=1).str[1]
        cov["group"] = np.where(cov["pool"].str.startswith("AD"), "AD", "Ctrl")
        cell_type_col = "cellType" if "cellType" in cov.columns else [c for c in cov.columns if "cell" in c.lower()][0]
        cov["cell_type"] = cov[cell_type_col].astype(str)
        bc_meta = dict(zip(cov["barcode"], zip(cov["pool"], cov["group"], cov["cell_type"])))

        gene_set = set(GSEC_GENES)
        counts_by_gene: Dict[str, np.ndarray] = {}
        barcodes: List[str] = []
        total_umi: Optional[np.ndarray] = None
        with gzip.open(cnt_p, "rt", encoding="utf-8") as fh:
            reader = csv.reader(fh)
            hdr = next(reader)
            barcodes = hdr[1:]
            total_umi = np.zeros(len(barcodes), dtype=np.int64)
            for row in reader:
                g = row[0].strip()
                arr = np.fromiter((int(x) if x else 0 for x in row[1:]), dtype=np.int64, count=len(barcodes))
                total_umi += arr
                if g in gene_set:
                    counts_by_gene[g] = arr

        # Aggregate to (pool, group, cell_type)
        agg: Dict[Tuple[str, str, str], Dict[str, int]] = {}
        for idx, bc in enumerate(barcodes):
            meta = bc_meta.get(bc)
            if meta is None:
                continue
            d = agg.setdefault(meta, {"n_cells": 0, "total_umi": 0, **{g: 0 for g in GSEC_GENES}})
            d["n_cells"] += 1
            d["total_umi"] += int(total_umi[idx])
            for g in GSEC_GENES:
                if g in counts_by_gene:
                    d[g] += int(counts_by_gene[g][idx])

        pool_rows = []
        for (pool, grp, ct), vals in sorted(agg.items()):
            rec = {"pool": pool, "group": grp, "cell_type": ct, **vals}
            p1, p2 = vals.get("PSEN1", 0), vals.get("PSEN2", 0)
            rec["psen2_share"] = float(p2 / (p1 + p2)) if (p1 + p2) > 0 else np.nan
            pool_rows.append(rec)

    pool_df = pd.DataFrame(pool_rows)
    out_pool = DATA / "gse138852_gsecretase_umi_pools.csv"
    pool_df.to_csv(out_pool, index=False)

    # Summary checks
    neuron_df = pool_df[pool_df["cell_type"].str.lower() == "neuron"]
    neuron_p1 = int(neuron_df["PSEN1"].sum())
    neuron_p2 = int(neuron_df["PSEN2"].sum())
    gtex_ctx = gtex_df[gtex_df["tissue"] == "Brain_Cortex"].set_index("gene")["median_tpm"].to_dict()
    return {
        "gtex_file": "data/gtex_brain_gsecretase_tpm.csv",
        "gtex_sha256": sha256_file(out_gtex),
        "gtex_brain_tissues": int(gtex_df["tissue"].nunique()),
        "gtex_cortex_psen1_tpm": float(gtex_ctx.get("PSEN1", 0.0)),
        "gtex_cortex_psen2_tpm": float(gtex_ctx.get("PSEN2", 0.0)),
        "gse138852_file": "data/gse138852_gsecretase_umi_pools.csv",
        "gse138852_sha256": sha256_file(out_pool),
        "gse138852_genes_found": sorted(counts_by_gene.keys()),
        "gse138852_n_pools": int(pool_df["pool"].nunique()),
        "gse138852_n_cells_total": int(pool_df["n_cells"].sum()),
        "gse138852_cell_types": sorted(pool_df["cell_type"].unique().tolist()),
        "gse138852_neuron_psen1_umi": neuron_p1,
        "gse138852_neuron_psen2_umi": neuron_p2,
        "gse138852_neuron_psen2_share": float(neuron_p2 / (neuron_p1 + neuron_p2)) if (neuron_p1 + neuron_p2) > 0 else 0.0,
    }


def _fetch_rg6289_pharmacology() -> Dict[str, object]:
    """Parse PMC13254515 Table 5 (in vivo APPSwe dose-response) and Table 6 (E280A vs N141I IC50)."""
    xml_bytes = _http_get(PMC_BASE.format(pid="13254515"), timeout=40)
    root = ET.fromstring(xml_bytes)

    def parse_mean_sd(cell: str) -> Tuple[Optional[float], Optional[float]]:
        s = cell.replace(",", "").replace("\u00a0", " ").strip()
        m = re.search(r"([-+]?\d*\.?\d+)\s*[±]\s*([-+]?\d*\.?\d+)", s)
        if m:
            return float(m.group(1)), float(m.group(2))
        v = _parse_float(s)
        return v, None

    t5 = _xml_table_rows(root, 4)
    # Row 0: ​ | Vehicle | GSI | Nivegacetor
    # Row 1: 30 mg/kg | 30 mg/kg | 10 mg/kg | 3 mg/kg | 1 mg/kg
    arms = ["vehicle", "gsi_30mgkg", "rg6289_30mgkg", "rg6289_10mgkg", "rg6289_3mgkg", "rg6289_1mgkg"]
    in_vivo: Dict[str, Dict[str, object]] = {a: {} for a in arms}
    for r in t5[2:]:
        lbl = r[0].lower()
        if "42" in lbl:
            key = "ab42_pct"
        elif "40" in lbl:
            key = "ab40_pct"
        elif "38" in lbl:
            key = "ab38_pct"
        elif "37" in lbl:
            key = "ab37_pct"
        elif "total" in lbl:
            key = "ab_total_pct"
        elif "exposure" in lbl:
            key = "brain_exposure_ng_g"
        else:
            continue
        for arm, cell in zip(arms, r[1:7]):
            mu, sd = parse_mean_sd(cell)
            in_vivo[arm][key] = mu
            if sd is not None:
                in_vivo[arm][f"{key}_sd"] = sd

    t6 = _xml_table_rows(root, 5)
    # Mean IC50 ± SD (nM) row and N row across 9 cell lines
    cell_lines = [
        "WT_H4_APPSwe",
        "WT_PSEN1_endog",
        "WT_PSEN1_KO",
        "PSEN1_E280A_endog",
        "PSEN1_E280A_KO",
        "WT_PSEN2_endog",
        "WT_PSEN2_KO",
        "PSEN2_N141I_endog",
        "PSEN2_N141I_KO",
    ]
    ic50_row = [r for r in t6 if "IC50" in r[0]][0]
    n_row = [r for r in t6 if r[0].strip() == "N"][0]
    ic50_table = {}
    for cl, ic, nn in zip(cell_lines, ic50_row[1:10], n_row[1:10]):
        mu, sd = parse_mean_sd(ic)
        ic50_table[cl] = {
            "ic50_mean_nm": mu,
            "ic50_sd_nm": sd,
            "n_exp": int(_parse_float(nn)),
        }

    assert abs(float(ic50_table["PSEN1_E280A_KO"]["ic50_mean_nm"]) - 27.78) < 0.05
    assert abs(float(ic50_table["PSEN2_N141I_KO"]["ic50_mean_nm"]) - 6030.80) < 0.1

    payload = {
        "pmcid": "PMC13254515",
        "pmid": "42292846",
        "compound": "nivegacetor (RG6289)",
        "in_vivo_appswe_table5": in_vivo,
        "mutation_ic50_table6": ic50_table,
    }
    out = DATA / "rg6289_clinical_gsm_pharmacology.json"
    write_json(out, payload)
    return {
        "pmcid": "PMC13254515",
        "pmid": "42292846",
        "file": "data/rg6289_clinical_gsm_pharmacology.json",
        "sha256": sha256_file(out),
        "wt_psen1_ko_ic50_nm": ic50_table["WT_PSEN1_KO"]["ic50_mean_nm"],
        "psen1_e280a_ko_ic50_nm": ic50_table["PSEN1_E280A_KO"]["ic50_mean_nm"],
        "wt_psen2_ko_ic50_nm": ic50_table["WT_PSEN2_KO"]["ic50_mean_nm"],
        "psen2_n141i_ko_ic50_nm": ic50_table["PSEN2_N141I_KO"]["ic50_mean_nm"],
    }


def _align_psen1_to_psen2_global(seq1: str, seq2: str) -> Tuple[Dict[int, int], Dict[int, int]]:
    """Needleman-Wunsch global alignment (affine-free linear gap) between P49768 and P49810."""
    n, m = len(seq1), len(seq2)
    gap = -4
    match_s = 3
    mis_s = -2
    dp = np.zeros((n + 1, m + 1), dtype=np.int32)
    bt = np.zeros((n + 1, m + 1), dtype=np.int8)  # 0=diag, 1=up, 2=left
    dp[:, 0] = np.arange(n + 1) * gap
    dp[0, :] = np.arange(m + 1) * gap
    bt[1:, 0] = 1
    bt[0, 1:] = 2
    for i in range(1, n + 1):
        c1 = seq1[i - 1]
        for j in range(1, m + 1):
            s = dp[i - 1, j - 1] + (match_s if c1 == seq2[j - 1] else mis_s)
            u = dp[i - 1, j] + gap
            l = dp[i, j - 1] + gap
            if s >= u and s >= l:
                dp[i, j], bt[i, j] = s, 0
            elif u >= l:
                dp[i, j], bt[i, j] = u, 1
            else:
                dp[i, j], bt[i, j] = l, 2
    p1_to_p2: Dict[int, int] = {}
    p2_to_p1: Dict[int, int] = {}
    i, j = n, m
    while i > 0 or j > 0:
        move = bt[i, j]
        if move == 0:
            p1_to_p2[i] = j
            p2_to_p1[j] = i
            i -= 1
            j -= 1
        elif move == 1:
            i -= 1
        else:
            j -= 1
    return p1_to_p2, p2_to_p1


def _parse_pdb_residues_and_ligands(pdb_path: Path) -> Tuple[Dict[str, Dict[int, Dict[str, object]]], Dict[str, np.ndarray]]:
    chains: Dict[str, Dict[int, Dict[str, object]]] = {}
    ligands: Dict[str, List[Tuple[float, float, float]]] = {}
    with pdb_path.open("r", encoding="utf-8") as fh:
        for line in fh:
            if line.startswith("ATOM"):
                chain = line[21]
                resi = int(line[22:26])
                resn = line[17:20].strip()
                atom = line[12:16].strip()
                xyz = (float(line[30:38]), float(line[38:46]), float(line[46:54]))
                rec = chains.setdefault(chain, {}).setdefault(resi, {"resn": resn, "aa": AA3_TO_1.get(resn, "X"), "coords": []})
                rec["coords"].append(xyz)
                if atom == "CA":
                    rec["ca"] = xyz
            elif line.startswith("HETATM"):
                resn = line[17:20].strip()
                if resn in ("GZR", "FTO"):
                    xyz = (float(line[30:38]), float(line[38:46]), float(line[46:54]))
                    ligands.setdefault(resn, []).append(xyz)
    # Convert coord lists to numpy arrays
    for ch in chains.values():
        for rec in ch.values():
            rec["coords"] = np.asarray(rec["coords"], dtype=float)
    lig_arr = {k: np.asarray(v, dtype=float) for k, v in ligands.items()}
    return chains, lig_arr


def _min_dist(a: np.ndarray, b: np.ndarray) -> float:
    diff = a[:, None, :] - b[None, :, :]
    return float(np.sqrt(np.min(np.sum(diff * diff, axis=2))))


def _fetch_and_audit_cryoem() -> Dict[str, object]:
    """Fetch UniProt FASTAs and RCSB 7D8X/6IYC via curl, audit WT sequences, build pocket atlas."""
    with tempfile.TemporaryDirectory(prefix="cryoem_") as tmpdir:
        tmp = Path(tmpdir)
        # UniProt canonical FASTAs
        seqs = {}
        for acc in ("P49768", "P49810", "P05067"):
            fa = _curl_download(f"https://rest.uniprot.org/uniprotkb/{acc}.fasta", tmp / f"{acc}.fasta", timeout=30).read_text()
            seqs[acc] = "".join(line.strip() for line in fa.splitlines() if not line.startswith(">"))

        p1_seq, p2_seq, app_seq = seqs["P49768"], seqs["P49810"], seqs["P05067"]
        p1_to_p2, p2_to_p1 = _align_psen1_to_psen2_global(p1_seq, p2_seq)
        # Verify landmark alignment (N135 <-> N141, D257 <-> D263, E280 <-> E286, D385 <-> D366)
        assert p1_to_p2[135] == 141, f"Expected PSEN1 N135 -> PSEN2 N141, got {p1_to_p2.get(135)}"
        assert p1_to_p2[257] == 263, f"Expected PSEN1 D257 -> PSEN2 D263, got {p1_to_p2.get(257)}"
        assert p1_to_p2[280] == 286, f"Expected PSEN1 E280 -> PSEN2 E286, got {p1_to_p2.get(280)}"

        pdb_7d8x = _curl_download("https://files.rcsb.org/download/7D8X.pdb", tmp / "7D8X.pdb", timeout=90)
        pdb_6iyc = _curl_download("https://files.rcsb.org/download/6IYC.pdb", tmp / "6IYC.pdb", timeout=90)

        ch_7, lig_7 = _parse_pdb_residues_and_ligands(pdb_7d8x)
        ch_6, _ = _parse_pdb_residues_and_ligands(pdb_6iyc)

        # Audit Chain B (PSEN1) in both structures against UniProt P49768 WT
        audits = {}
        for name, ch in (("7D8X", ch_7), ("6IYC", ch_6)):
            b = ch["B"]
            mismatches = []
            for ri, rec in sorted(b.items()):
                if 1 <= ri <= len(p1_seq) and rec["aa"] != p1_seq[ri - 1]:
                    mismatches.append(f"{p1_seq[ri-1]}{ri}{rec['aa']}")
            audits[name] = {
                "psen1_chain": "B",
                "n_resolved_residues": int(len(b)),
                "res_range": [int(min(b.keys())), int(max(b.keys()))],
                "wt_mismatches": mismatches,
            }

        # Verify APP-C83 chain in 6IYC (usually Chain E)
        app_chain_6 = "E" if "E" in ch_6 else sorted(ch_6.keys())[-1]
        app_coords_6 = np.vstack([rec["coords"] for rec in ch_6[app_chain_6].values()])

        # Catalytic dyad coords in 7D8X
        asp257_7 = ch_7["B"][257]["coords"]
        asp385_7 = ch_7["B"][385]["coords"]
        dyad_7 = np.vstack([asp257_7, asp385_7])
        gzr_7 = lig_7["GZR"]
        fto_7 = lig_7["FTO"]

        # Build residue atlas across all 467 PSEN1 positions
        rows = []
        for ri in range(1, len(p1_seq) + 1):
            p1_aa = p1_seq[ri - 1]
            p2_ri = p1_to_p2.get(ri)
            p2_aa = p2_seq[p2_ri - 1] if p2_ri is not None else ""
            rec7 = ch_7["B"].get(ri)
            rec6 = ch_6["B"].get(ri)
            if rec7 is not None:
                c7 = rec7["coords"]
                d_gzr = _min_dist(c7, gzr_7)
                d_fto = _min_dist(c7, fto_7)
                d_dyad = _min_dist(c7, dyad_7)
                tier = "Tier1_Direct" if d_gzr < 8.0 else ("Tier2_Allosteric" if d_gzr <= 18.0 else "Tier3_Distal")
            else:
                d_gzr = d_fto = d_dyad = np.nan
                tier = "Unresolved_Loop"
            d_app6 = _min_dist(rec6["coords"], app_coords_6) if rec6 is not None else np.nan
            rows.append({
                "psen1_resnum": ri,
                "psen1_aa": p1_aa,
                "psen2_resnum": p2_ri if p2_ri is not None else np.nan,
                "psen2_aa": p2_aa,
                "paralog_identical": bool(p1_aa == p2_aa) if p2_aa else False,
                "dist_7d8x_gzr_gsm_A": d_gzr,
                "dist_7d8x_fto_gsi_A": d_fto,
                "dist_7d8x_dyad_A": d_dyad,
                "dist_6iyc_appc83_A": d_app6,
                "gsm_tier": tier,
            })

    atlas_df = pd.DataFrame(rows)
    out = DATA / "cryoem_7d8x_6iyc_pocket_atlas.csv"
    atlas_df.to_csv(out, index=False)

    # Verify TM3 paralog switch (PSEN1 176-181 vs PSEN2 182-187)
    tm3 = atlas_df[(atlas_df["psen1_resnum"] >= 176) & (atlas_df["psen1_resnum"] <= 181)]
    tm3_p1 = "".join(tm3["psen1_aa"].tolist())
    tm3_p2 = "".join(tm3["psen2_aa"].tolist())
    tm3_diff = int((~tm3["paralog_identical"]).sum())
    n135 = atlas_df[atlas_df["psen1_resnum"] == 135].iloc[0]
    e280 = atlas_df[atlas_df["psen1_resnum"] == 280].iloc[0]

    return {
        "file": "data/cryoem_7d8x_6iyc_pocket_atlas.csv",
        "sha256": sha256_file(out),
        "uniprot_lengths": {"P49768_PSEN1": len(p1_seq), "P49810_PSEN2": len(p2_seq), "P05067_APP": len(app_seq)},
        "structure_audits": audits,
        "app_c83_chain_6iyc": app_chain_6,
        "n_psen1_mapped_7d8x": int(atlas_df["dist_7d8x_gzr_gsm_A"].notna().sum()),
        "tier_counts": {str(k): int(v) for k, v in atlas_df["gsm_tier"].value_counts().items()},
        "tm3_switch_176_181": {"psen1": tm3_p1, "psen2": tm3_p2, "n_differing_of_6": tm3_diff},
        "n135_dist_gzr_A": float(n135["dist_7d8x_gzr_gsm_A"]),
        "e280_dist_gzr_A": float(e280["dist_7d8x_gzr_gsm_A"]),
    }


def main() -> None:
    ensure_dirs()
    print("1/6 Fetching & auditing PMC9464800 (Liu 2023 PSEN1 + living human CSF)...")
    liu_info = _fetch_pmc9464800_liu2023()
    liu_df = pd.read_csv(DATA / "psen1_liu2023_discovery.csv")
    liu_keys = set(liu_df.loc[~liu_df["is_wt"], "variant_key"].astype(str))

    print("2/6 Fetching & auditing Sun 2017 liposome + VEP + Pillai PSEN1/PSEN2/APP...")
    vep_info, merged_aao = _fetch_vep_liposome_and_pillai(liu_keys)

    print("3/6 Fetching & auditing Petit 2022 MEF holdout (PMC9156411 + PSEN1_Petit.csv)...")
    petit_info = _fetch_petit2022_mef_holdout(liu_keys, merged_aao)

    print("4/6 Fetching & auditing PMC11667513 PSEN2 + homologous PSEN1 pairs...")
    psen2_info = _fetch_psen2_homology_holdout()

    print("5/6 Fetching GTEx v8 brain TPM & streaming GSE138852 entorhinal UMI pools...")
    stoich_info = _fetch_gtex_and_gse138852_stoichiometry()

    print("6/6 Fetching PMC13254515 RG6289 pharmacology & auditing cryo-EM 7D8X/6IYC vs UniProt...")
    rg_info = _fetch_rg6289_pharmacology()
    cryo_info = _fetch_and_audit_cryoem()

    inventory = {
        "study": "gsecretase-processivity-onset-clock-gsm-allostery",
        "liu2023_discovery_and_csf": liu_info,
        "petit2022_mef_holdout": petit_info,
        "psen2_homology_holdout": psen2_info,
        "vep_liposome_and_pillai": vep_info,
        "human_brain_stoichiometry": stoich_info,
        "rg6289_pharmacology": rg_info,
        "cryoem_7d8x_6iyc_audit": cryo_info,
    }
    write_json(RESULTS / "source_inventory.json", inventory)
    print("DONE -> results/source_inventory.json")
    print(json.dumps(inventory, indent=2))


if __name__ == "__main__":
    main()
