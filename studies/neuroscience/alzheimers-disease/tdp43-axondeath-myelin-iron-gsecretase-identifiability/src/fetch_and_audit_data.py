"""Fetch and programmatically audit raw biological inputs for Modules 1, 2, and 3.

Performs:
  1. Downloads & SHA-256 hashes eLife 102274 workbooks (Fig 1, Fig 2, Fig 3) into data/elife102274/.
     Scans formula cells in Fig 1/2 for circular Fig 3 references, audits G117/P117 label conflict,
     and audits E14 (-53.09 nM) plus all silently clamped zeros in Fig 2 calculations.
  2. Downloads & programmatically audits cryo-EM structures against UniProt WT:
     - Human gamma-secretase PSEN1 (PDB 6IYC chain B) vs UniProt P49768
     - Human brain TDP-43 fibril (PDB 7PY2, 3-layer slab) vs UniProt Q13148
  3. Fetches exact GRCh38 coordinates & alleles for UNC13A rs12973499, rs12608932 and STMN2 via Ensembl REST.
  4. Streams GSE5281, GSE48350, and GSE138852 directly from NCBI GEO FTP to /tmp (immediately deleting
     raw .gz archives) to extract compact expanded gene panels covering cryptic splicing, axon transport,
     myelin, iron/ferritin, ferroptosis, and cholesterol efflux — while programmatically auditing
     repeated-donor pseudoreplication in GSE5281, GSE48350, and pooled libraries in GSE138852.
"""

from __future__ import annotations

import gzip
import json
import math
import re
import shutil
import tempfile
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np
import openpyxl
import pandas as pd

from src.common import (
    DATA,
    DLBS_DIR,
    ELIFE_DIR,
    ENIGMA_DIR,
    STRUCT_DIR,
    parse_pdb_ca_sequence,
    sha256_file,
    write_json,
)

ELIFE_URLS = {
    "elife-102274-fig1-data1-v1.xlsx": "https://cdn.elifesciences.org/articles/102274/elife-102274-fig1-data1-v1.xlsx",
    "elife-102274-fig2-data1-v1.xlsx": "https://cdn.elifesciences.org/articles/102274/elife-102274-fig2-data1-v1.xlsx",
    "elife-102274-fig3-data1-v1.xlsx": "https://cdn.elifesciences.org/articles/102274/elife-102274-fig3-data1-v1.xlsx",
}

TARGET_GENES = sorted(
    {
        # Module 2: TDP-43 cryptic splicing, axon transport, pan-synaptic null
        "TARDBP", "STMN2", "UNC13A", "HDGFL2", "KALRN", "ELAVL3", "ELAVL4",
        "NMNAT2", "SARM1", "KIF5A", "KIF5B", "MAPT",
        "SNAP25", "SYP", "SYT1", "NPTX2", "GAP43", "RIPK1", "MLKL",
        # Module 3: Myelin, iron storage/transport, ferroptosis, cholesterol efflux/LDAM, PS flip
        "MBP", "PLP1", "MOG", "MOBP", "MAG", "CNP", "OLIG2",
        "FTH1", "FTL", "TFRC", "SLC40A1", "NCOA4", "CP",
        "GPX4", "ACSL4", "HMOX1", "SLC7A11", "STEAP3",
        "PLIN2", "ACSL1", "SOAT1", "ABCA1", "ABCG1", "APOE", "TREM2", "TYROBP",
        "ANO3", "ATP11A", "ATP11C",
        # Controls & astrocytic/proteostasis context
        "GFAP", "SLC1A2", "AQP4", "C3", "LAMP1", "LAMP2", "SQSTM1", "TFEB",
        "CDKN2A", "CDKN1A", "ACTB", "GAPDH",
    }
)

GEO_BULK_URLS = {
    "GSE5281": "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE5nnn/GSE5281/matrix/GSE5281_series_matrix.txt.gz",
    "GSE48350": "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE48nnn/GSE48350/matrix/GSE48350_series_matrix.txt.gz",
}
GSE138852_COV_URL = (
    "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE138nnn/GSE138852/suppl/GSE138852_covariates.csv.gz"
)
GSE138852_CNT_URL = (
    "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE138nnn/GSE138852/suppl/GSE138852_counts.csv.gz"
)


def _download(url: str, dest: Path, timeout: int = 60) -> Path:
    dest.parent.mkdir(parents=True, exist_ok=True)
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=timeout) as resp, dest.open("wb") as out:
        shutil.copyfileobj(resp, out)
    return dest


def _fetch_text(url: str, timeout: int = 30, accept: str = "application/json") -> str:
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0", "Accept": accept})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read().decode("utf-8")


def audit_elife_workbooks() -> Dict[str, object]:
    ELIFE_DIR.mkdir(parents=True, exist_ok=True)
    hashes = {}
    sizes = {}
    for fname, url in ELIFE_URLS.items():
        p = ELIFE_DIR / fname
        if not p.exists():
            _download(url, p, timeout=30)
        hashes[fname] = sha256_file(p)
        sizes[fname] = int(p.stat().st_size)

    # Programmatic formula / dependency audit (no Fig 3 numbers inspected here!)
    wb1_f = openpyxl.load_workbook(ELIFE_DIR / "elife-102274-fig1-data1-v1.xlsx", data_only=False)
    wb2_f = openpyxl.load_workbook(ELIFE_DIR / "elife-102274-fig2-data1-v1.xlsx", data_only=False)
    wb2_v = openpyxl.load_workbook(ELIFE_DIR / "elife-102274-fig2-data1-v1.xlsx", data_only=True)

    circular_hits = []
    for name, wb in (("Fig1", wb1_f), ("Fig2", wb2_f)):
        for sname in wb.sheetnames:
            ws = wb[sname]
            for row in ws.iter_rows():
                for cell in row:
                    val = cell.value
                    if isinstance(val, str) and val.startswith("="):
                        low = val.lower()
                        if "fig 3" in low or "fig3" in low or "elisa" in low or "xlsx" in low:
                            circular_hits.append(f"{name}!{sname}!{cell.coordinate}:{val}")

    ws2_c = wb2_v["Fig 2 calculations"]
    ws2_cf = wb2_f["Fig 2 calculations"]
    g7_label = str(ws2_c["G7"].value)
    g117_label = str(ws2_c["G117"].value)
    p117_label = str(ws2_c["P117"].value)
    e14_val = float(ws2_c["E14"].value)
    e14_formula = str(ws2_cf["E14"].value)

    # Count all exact zero values and negative values in peptide rows of Fig 2 calculations (rows 4-34, cols B-E, H-K, N-Q, T-W)
    variant_blocks = [
        ("WTL", 4, 2, 8), ("WTH", 4, 14, 20),
        ("S169L", 14, 2, 8), ("S170F", 14, 14, 20),
        ("G378E", 22, 2, 8), ("F386S", 22, 14, 20),
        ("A431E", 31, 2, 8), ("A434T", 31, 14, 20),
    ]
    negative_cells = []
    exact_zero_cells = []
    for vname, r0, c49, c48 in variant_blocks:
        for line_tag, c0 in (("49-line", c49), ("48-line", c48)):
            for dr in range(4):
                for dc in range(4):
                    cell = ws2_c.cell(r0 + dr, c0 + dc)
                    v = cell.value
                    if isinstance(v, (int, float)):
                        if v < 0:
                            negative_cells.append({
                                "variant": vname, "line": line_tag, "step_idx": dr,
                                "rep": dc + 1, "cell": cell.coordinate, "value": float(v),
                            })
                        elif v == 0:
                            exact_zero_cells.append({
                                "variant": vname, "line": line_tag, "step_idx": dr,
                                "rep": dc + 1, "cell": cell.coordinate,
                            })

    wb1_f.close()
    wb2_f.close()
    wb2_v.close()
    return {
        "files_sha256": hashes,
        "files_bytes": sizes,
        "circular_formula_refs_to_fig3": circular_hits,
        "label_audit": {
            "G7": g7_label,
            "G117": g117_label,
            "P117": p117_label,
            "conflict_detected": ("48" in g117_label and "38" in g7_label),
            "note": "G117 and P117 read 'Aβ42->Aβ48' while G7 defines '[Aβ38] = [VVIA]'; treated as a typographical header for Aβ42->Aβ38.",
        },
        "E14_audit": {
            "value_nM": e14_val,
            "formula_or_literal": e14_formula,
            "variant": "S169L",
            "replicate": 4,
            "step": "[Aβ49] = [AICD50-99] - [ITL]",
        },
        "negative_cells_in_fig2_calc": negative_cells,
        "n_negative_cells": len(negative_cells),
        "n_exact_zero_cells": len(exact_zero_cells),
        "exact_zero_sample": exact_zero_cells[:16],
    }


def _fetch_uniprot_fasta(acc: str) -> str:
    text = _fetch_text(f"https://rest.uniprot.org/uniprotkb/{acc}.fasta", accept="text/plain")
    return "".join(line.strip() for line in text.splitlines() if not line.startswith(">"))


def audit_structures() -> Dict[str, object]:
    STRUCT_DIR.mkdir(parents=True, exist_ok=True)
    out: Dict[str, object] = {}

    # 1. Human gamma-secretase cryo-EM 6IYC (PSEN1 chain B) vs UniProt P49768
    psen_wt = _fetch_uniprot_fasta("P49768")
    psen_sub_path = STRUCT_DIR / "6IYC_PSEN1_chainB_CA.pdb"
    if not psen_sub_path.exists():
        raw_6iyc = _fetch_text("https://files.rcsb.org/download/6IYC.pdb", timeout=60, accept="text/plain")
        kept = [
            ln for ln in raw_6iyc.splitlines()
            if ln.startswith("ATOM") and ln[21:22] == "B" and ln[12:16].strip() in ("N", "CA", "C", "O", "CB")
        ]
        # Keep only chain B backbone+CB (compact < 200 KB)
        psen_sub_path.write_text("\n".join(kept) + "\n")
    ca_b = parse_pdb_ca_sequence(psen_sub_path, chain_id="B")
    mismatches_psen = []
    for r in ca_b:
        pos = r["resseq"]
        if 1 <= pos <= len(psen_wt) and r["aa"] != psen_wt[pos - 1]:
            mismatches_psen.append({"resseq": pos, "pdb_aa": r["aa"], "uniprot_aa": psen_wt[pos - 1]})

    # Key FAD variant distances to catalytic D385 CA in 6IYC chain B
    pos_map = {r["resseq"]: np.array(r["xyz"]) for r in ca_b}
    d385_xyz = pos_map.get(385)
    fad_sites = [169, 170, 378, 386, 431, 434]
    fad_info = []
    for s in fad_sites:
        wt_aa = psen_wt[s - 1]
        xyz = pos_map.get(s)
        dist = float(np.linalg.norm(xyz - d385_xyz)) if (xyz is not None and d385_xyz is not None) else None
        fad_info.append({
            "resseq": s,
            "uniprot_wt_aa": wt_aa,
            "present_in_6IYC": xyz is not None,
            "pdb_aa_matches_wt": (xyz is not None and all(m["resseq"] != s for m in mismatches_psen)),
            "dist_CA_to_D385_A": dist,
        })
    out["gamma_secretase_6IYC"] = {
        "pdb_id": "6IYC",
        "uniprot_id": "P49768",
        "uniprot_len": len(psen_wt),
        "n_chainB_CA_resolved": len(ca_b),
        "sequence_mismatches_vs_wt": mismatches_psen,
        "fad_sites_audit": fad_info,
        "local_subset_sha256": sha256_file(psen_sub_path),
        "local_subset_bytes": int(psen_sub_path.stat().st_size),
    }

    # 2. Human TDP-43 fibril cryo-EM 7PY2 (3-layer slab) vs UniProt Q13148
    tdp_wt = _fetch_uniprot_fasta("Q13148")
    tdp_sub_path = STRUCT_DIR / "7PY2_3layer_CA.pdb"
    if not tdp_sub_path.exists():
        raw_7py2 = _fetch_text("https://files.rcsb.org/download/7PY2.pdb", timeout=60, accept="text/plain")
        atom_lines = [ln for ln in raw_7py2.splitlines() if ln.startswith("ATOM")]
        chains = sorted({ln[21:22] for ln in atom_lines})[:3]
        kept = [ln for ln in atom_lines if ln[21:22] in chains and ln[12:16].strip() in ("N", "CA", "C", "O", "CB")]
        tdp_sub_path.write_text("\n".join(kept) + "\n")
    ca_tdp_all = parse_pdb_ca_sequence(tdp_sub_path)
    chains_tdp = sorted({r["chain"] for r in ca_tdp_all})
    c0 = [r for r in ca_tdp_all if r["chain"] == chains_tdp[0]]
    mismatches_tdp = []
    for r in c0:
        pos = r["resseq"]
        if 1 <= pos <= len(tdp_wt) and r["aa"] != tdp_wt[pos - 1]:
            mismatches_tdp.append({"resseq": pos, "pdb_aa": r["aa"], "uniprot_aa": tdp_wt[pos - 1]})
    # Axial cross-beta spacing between consecutive layers
    axial_spacings = []
    if len(chains_tdp) >= 2:
        m0 = {r["resseq"]: np.array(r["xyz"]) for r in ca_tdp_all if r["chain"] == chains_tdp[0]}
        m1 = {r["resseq"]: np.array(r["xyz"]) for r in ca_tdp_all if r["chain"] == chains_tdp[1]}
        for pos in sorted(set(m0) & set(m1)):
            axial_spacings.append(float(np.linalg.norm(m1[pos] - m0[pos])))
    out["tdp43_fibril_7PY2"] = {
        "pdb_id": "7PY2",
        "uniprot_id": "Q13148",
        "uniprot_len": len(tdp_wt),
        "chains_retained": chains_tdp,
        "core_resseq_range": [int(min(r["resseq"] for r in c0)), int(max(r["resseq"] for r in c0))],
        "n_residues_per_layer": len(c0),
        "axial_CA_spacing_mean_A": float(np.mean(axial_spacings)) if axial_spacings else 0.0,
        "axial_CA_spacing_sd_A": float(np.std(axial_spacings, ddof=1)) if len(axial_spacings) > 1 else 0.0,
        "sequence_mismatches_vs_wt": mismatches_tdp,
        "local_subset_sha256": sha256_file(tdp_sub_path),
        "local_subset_bytes": int(tdp_sub_path.stat().st_size),
    }
    return out


def fetch_genomic_annotations() -> Dict[str, object]:
    """Query Ensembl REST for GRCh38 UNC13A cryptic-exon risk variants and STMN2/UNC13A coordinates."""
    variants = {}
    for rsid in ("rs12973192", "rs12608932"):
        try:
            raw = _fetch_text(f"https://rest.ensembl.org/variation/human/{rsid}?content-type=application/json")
            js = json.loads(raw)
            grch38 = next((m for m in js.get("mappings", []) if m.get("assembly_name") == "GRCh38"), None)
            variants[rsid] = {
                "name": js.get("name"),
                "most_severe_consequence": js.get("most_severe_consequence"),
                "minor_allele": js.get("minor_allele"),
                "maf": float(js["MAF"]) if js.get("MAF") is not None else None,
                "location_grch38": grch38.get("location") if grch38 else None,
                "allele_string": grch38.get("allele_string") if grch38 else None,
                "seq_region_name": grch38.get("seq_region_name") if grch38 else None,
                "start": grch38.get("start") if grch38 else None,
                "strand": grch38.get("strand") if grch38 else None,
            }
        except Exception as exc:
            variants[rsid] = {"error": str(exc)}

    genes = {}
    for sym in ("STMN2", "UNC13A", "TARDBP", "NMNAT2", "SARM1"):
        try:
            raw = _fetch_text(
                f"https://rest.ensembl.org/lookup/symbol/homo_sapiens/{sym}?expand=0;content-type=application/json"
            )
            js = json.loads(raw)
            genes[sym] = {
                "ensembl_id": js.get("id"),
                "assembly_name": js.get("assembly_name"),
                "seq_region_name": js.get("seq_region_name"),
                "start": js.get("start"),
                "end": js.get("end"),
                "strand": js.get("strand"),
                "biotype": js.get("biotype"),
            }
        except Exception as exc:
            genes[sym] = {"error": str(exc)}

    return {"variants": variants, "genes": genes, "source": "Ensembl REST API (GRCh38)"}


def fetch_gpl570_probe_map() -> Dict[str, List[str]]:
    cache = DATA / "gpl570_expanded_probe_map.json"
    if cache.exists():
        return json.loads(cache.read_text())
    pmap: Dict[str, List[str]] = {}
    for g in TARGET_GENES:
        url = (
            f"https://mygene.info/v3/query?q=symbol:{urllib.parse.quote(g)}"
            "&species=human&fields=symbol,reporter.HG-U133_Plus_2&size=3"
        )
        try:
            js = json.loads(_fetch_text(url, timeout=15))
            probes: List[str] = []
            for hit in js.get("hits", []):
                if hit.get("symbol", "").upper() == g.upper():
                    rep = hit.get("reporter", {}).get("HG-U133_Plus_2")
                    if isinstance(rep, str):
                        probes.append(rep)
                    elif isinstance(rep, list):
                        probes.extend([str(x) for x in rep])
            if probes:
                pmap[g] = sorted(set(probes))
        except Exception:
            continue
    cache.write_text(json.dumps(pmap, indent=2) + "\n")
    return pmap


def _parse_geo_bulk_cohort(dataset: str, url: str, pmap: Dict[str, List[str]]) -> Tuple[pd.DataFrame, Dict[str, object]]:
    probe_to_genes: Dict[str, List[str]] = {}
    for g, plist in pmap.items():
        for pr in plist:
            probe_to_genes.setdefault(pr, []).append(g)

    with tempfile.NamedTemporaryFile(suffix=".txt.gz", delete=False) as tf:
        tmp_path = Path(tf.name)
    try:
        _download(url, tmp_path, timeout=90)
        file_sha = sha256_file(tmp_path)
        titles: List[str] = []
        gsms: List[str] = []
        chars_rows: List[List[str]] = []
        expr_by_gene: Dict[str, List[np.ndarray]] = {}
        in_table = False

        with gzip.open(tmp_path, "rt", encoding="utf-8", errors="replace") as fh:
            for raw in fh:
                line = raw.rstrip("\n")
                if not in_table:
                    if line.startswith("!Sample_title\t"):
                        titles = [x.strip('"') for x in line.split("\t")[1:]]
                    elif line.startswith("!Sample_geo_accession\t"):
                        gsms = [x.strip('"') for x in line.split("\t")[1:]]
                    elif line.startswith("!Sample_characteristics_ch1\t"):
                        chars_rows.append([x.strip('"') for x in line.split("\t")[1:]])
                    elif line.startswith("!series_matrix_table_begin"):
                        in_table = True
                        next(fh, None)  # skip header line
                    continue
                if line.startswith("!series_matrix_table_end"):
                    break
                parts = line.split("\t")
                pr = parts[0].strip('"')
                if pr not in probe_to_genes:
                    continue
                vals = np.array(
                    [float(x) if x not in ("", "null", "NA", "NaN") else np.nan for x in parts[1:]],
                    dtype=np.float64,
                )
                for g in probe_to_genes[pr]:
                    expr_by_gene.setdefault(g, []).append(vals)
    finally:
        tmp_path.unlink(missing_ok=True)

    n = len(gsms)
    meta_rows = []
    for i in range(n):
        title = titles[i] if i < len(titles) else ""
        ch = [row[i] for row in chars_rows if i < len(row)]
        blob = (title + " | " + " | ".join(ch)).lower()
        # Disease status
        if any(k in blob for k in ("braak stage", "_ad_", "alzheimer", "disease: ad", "condition: ad", "state: ad", "mmse:")):
            is_ad = 0 if ("non-alzheimer" in blob or "non-affected" in blob or "unaffected" in blob) else 1
        elif "affected" in blob and "non-affected" not in blob and "unaffected" not in blob:
            is_ad = 1
        elif any(k in blob for k in ("control", "normal", "healthy", "non-demented", "nondemented", "individual:")):
            is_ad = 0
        else:
            is_ad = -1

        # Age
        age = np.nan
        m_age = re.search(r"age\s*[:=]\s*(\d+(?:\.\d+)?)", blob)
        if m_age:
            age = float(m_age.group(1))
        else:
            m_yr = re.search(r"(\d{2,3})\s*yrs", blob)
            if m_yr:
                age = float(m_yr.group(1))

        # Sex
        sex = "U"
        if re.search(r"gender\s*:\s*f|sex\s*:\s*f|\bfemale\b|_f_", blob):
            sex = "F"
        elif re.search(r"gender\s*:\s*m|sex\s*:\s*m|\bmale\b|_m_", blob):
            sex = "M"

        # Region
        region = "UNK"
        for tag, norm in (
            ("entorhinal", "EC"), ("_ec_", "EC"), ("ec ", "EC"),
            ("hippocampus", "HIP"), ("_hip_", "HIP"), ("hip ", "HIP"),
            ("middle temporal", "MTG"), ("_mtg_", "MTG"), ("mtg ", "MTG"),
            ("superior frontal", "SFG"), ("_sfg_", "SFG"), ("sfg ", "SFG"),
            ("postcentral", "PCG"), ("_pcg_", "PCG"), ("pcg ", "PCG"),
            ("posterior cingulate", "PC"), ("_pc_", "PC"),
            ("primary visual", "VCX"), ("visual cortex", "VCX"), ("_vcx_", "VCX"),
        ):
            if tag in blob:
                region = norm
                break

        # Donor ID parsing to expose repeated-donor regions!
        donor_id = f"{dataset}_S{i:03d}"
        if dataset == "GSE48350":
            # Titles typically like "Hippocampus_male_23yrs_indiv47" or "Individual: X"
            m_ind = re.search(r"individual\s*:\s*([a-z0-9_\-]+)", blob)
            if m_ind:
                donor_id = f"48350_{m_ind.group(1)}"
            else:
                # Fallback grouping by exact (sex, age, is_ad) signature when individual ID absent
                if math.isfinite(age):
                    donor_id = f"48350_{sex}_{int(round(age))}_{is_ad}"
        elif dataset == "GSE5281":
            # Titles often carry case ID e.g. "Case: 1" or "_EC_AD_12" or trailing digits
            m_case = re.search(r"(?:case|patient|donor|sample)\s*(?:id)?\s*[:=#]?\s*([a-z]*\d+[a-z]?)", blob)
            m_tail = re.search(r"(?:ec|hip|mtg|pc|sfg|vcx)[_\s]+(?:normal|control|ad|affected)?[_\s]*(\d+)", blob)
            if m_case:
                donor_id = f"5281_{'AD' if is_ad == 1 else 'Ctrl'}_{m_case.group(1)}"
            elif m_tail:
                donor_id = f"5281_{'AD' if is_ad == 1 else 'Ctrl'}_c{m_tail.group(1)}"
            elif math.isfinite(age):
                donor_id = f"5281_{'AD' if is_ad == 1 else 'Ctrl'}_{sex}_{int(round(age))}"

        meta_rows.append({
            "dataset": dataset,
            "gsm": gsms[i],
            "donor_id": donor_id,
            "is_ad": is_ad,
            "region": region,
            "age": age,
            "sex": sex,
            "sample_title": title[:60],
        })

    df = pd.DataFrame(meta_rows)
    # Collapse multiple probes per gene via median across probes (in log2 scale if raw values look linear)
    sample_all_vals = []
    for g, mats in sorted(expr_by_gene.items()):
        stacked = np.vstack(mats)
        med = np.nanmedian(stacked, axis=0)
        sample_all_vals.append(np.nanmedian(med))
    is_linear = bool(np.nanmedian(sample_all_vals) > 30.0) if sample_all_vals else False

    for g, mats in sorted(expr_by_gene.items()):
        stacked = np.vstack(mats)
        if is_linear:
            stacked = np.log2(np.clip(stacked, 1.0, None))
        df[g] = np.nanmedian(stacked, axis=0)

    valid = df[df["is_ad"].isin([0, 1])].copy()
    n_unique_donors = int(valid["donor_id"].nunique())
    meta = {
        "dataset": dataset,
        "source_url": url,
        "sha256_gz": file_sha,
        "n_samples_raw": int(len(df)),
        "n_samples_labeled": int(len(valid)),
        "n_ad_samples": int((valid["is_ad"] == 1).sum()),
        "n_ctrl_samples": int((valid["is_ad"] == 0).sum()),
        "n_unique_donors_inferred": n_unique_donors,
        "n_ad_donors_inferred": int(valid[valid["is_ad"] == 1]["donor_id"].nunique()),
        "n_ctrl_donors_inferred": int(valid[valid["is_ad"] == 0]["donor_id"].nunique()),
        "regions": {k: int(v) for k, v in valid["region"].value_counts().to_dict().items()},
        "log2_transformed_from_linear": is_linear,
        "n_target_genes_found": int(len(expr_by_gene)),
        "genes_found": sorted(expr_by_gene.keys()),
        "genes_missing": sorted(set(TARGET_GENES) - set(expr_by_gene.keys())),
    }
    return valid, meta


def _parse_gse138852_expanded() -> Dict[str, object]:
    out_stats = DATA / "gse138852_expanded_stats.json"
    out_cells = DATA / "gse138852_expanded_cells.csv.gz"
    if out_stats.exists() and out_cells.exists():
        return json.loads(out_stats.read_text())

    with tempfile.NamedTemporaryFile(suffix="_cov.csv.gz", delete=False) as tf1:
        cov_tmp = Path(tf1.name)
    with tempfile.NamedTemporaryFile(suffix="_cnt.csv.gz", delete=False) as tf2:
        cnt_tmp = Path(tf2.name)
    try:
        _download(GSE138852_COV_URL, cov_tmp, timeout=60)
        _download(GSE138852_CNT_URL, cnt_tmp, timeout=120)
        cov_sha = sha256_file(cov_tmp)
        cnt_sha = sha256_file(cnt_tmp)

        cov = pd.read_csv(cov_tmp, index_col=0)
        # Identify pool library ID from barcode suffix (e.g. "AAAC...-AD1_AD2" or batch column)
        barcodes = cov.index.astype(str).tolist()
        pools = []
        for bc in barcodes:
            if "_" in bc:
                pools.append("_".join(bc.split("_")[1:]))
            elif "-" in bc:
                pools.append(bc.split("-", 1)[1])
            else:
                pools.append("UNK")
        cov["pool_id"] = pools
        cov["is_ad"] = cov["oupSample.batchCond"].astype(str).str.upper().eq("AD").astype(int)
        cov["celltype"] = cov["oupSample.cellType"].astype(str)

        target_set = set(TARGET_GENES)
        gene_rows: Dict[str, np.ndarray] = {}
        n_genes_total = 0
        # Compute total counts per cell for log1p(CP10K) normalization across the full matrix
        with gzip.open(cnt_tmp, "rt", encoding="utf-8", errors="replace") as fh:
            hdr = fh.readline().rstrip("\n").split(",")
            cell_ids = [x.strip('"') for x in hdr[1:]]
            n_cells = len(cell_ids)
            totals = np.zeros(n_cells, dtype=np.float64)
            for line in fh:
                n_genes_total += 1
                comma = line.find(",")
                gname = line[:comma].strip('"')
                vals = np.fromstring(line[comma + 1:], sep=",", dtype=np.float64)
                if len(vals) != n_cells:
                    continue
                totals += vals
                if gname in target_set:
                    gene_rows[gname] = vals
    finally:
        cov_tmp.unlink(missing_ok=True)
        cnt_tmp.unlink(missing_ok=True)

    # Align covariate order with count columns
    cov = cov.reindex(cell_ids)
    denom = np.where(totals > 0, totals, 1.0)
    log_norm = {g: np.log1p(1e4 * (v / denom)) for g, v in sorted(gene_rows.items())}

    df_cells = pd.DataFrame(
        {
            "cell_id": cell_ids,
            "pool_id": cov["pool_id"].to_numpy(),
            "is_ad": cov["is_ad"].to_numpy(),
            "celltype": cov["celltype"].to_numpy(),
        }
    )
    for g, arr in log_norm.items():
        df_cells[g] = arr.astype(np.float32)

    # Save compact compressed subset of oligo, mg, astro, neuron nuclei (< 1.5 MB)
    keep_ct = {"oligo", "mg", "astro", "neuron", "OPC", "endo"}
    sub_df = df_cells[df_cells["celltype"].isin(keep_ct)].copy()
    sub_df.to_csv(out_cells, index=False, compression="gzip", float_format="%.4f")

    from scipy import stats as sstats
    from src.common import cohens_d

    gene_stats: Dict[str, Dict[str, Dict[str, object]]] = {}
    ct_counts: Dict[str, Dict[str, object]] = {}
    n_ad_tot = int((df_cells["is_ad"] == 1).sum())
    n_ct_tot = int((df_cells["is_ad"] == 0).sum())

    for ct in sorted(df_cells["celltype"].dropna().unique()):
        csub = df_cells[df_cells["celltype"] == ct]
        na = int((csub["is_ad"] == 1).sum())
        nc = int((csub["is_ad"] == 0).sum())
        ct_counts[ct] = {
            "n_total": int(len(csub)),
            "n_ad": na,
            "n_ctrl": nc,
            "frac_ad": float(na / max(n_ad_tot, 1)),
            "frac_ctrl": float(nc / max(n_ct_tot, 1)),
        }
        if ct not in keep_ct:
            continue
        gene_stats[ct] = {}
        ad_mask = (csub["is_ad"] == 1).to_numpy()
        ct_mask = (csub["is_ad"] == 0).to_numpy()
        pb_df = csub.groupby(["pool_id", "is_ad"], as_index=False)[sorted(log_norm.keys())].mean()
        pb_ad = pb_df[pb_df["is_ad"] == 1]
        pb_ct = pb_df[pb_df["is_ad"] == 0]
        for g in sorted(log_norm.keys()):
            xa = csub[g].to_numpy()[ad_mask]
            xc = csub[g].to_numpy()[ct_mask]
            d_sc = cohens_d(xa, xc)
            _, p_mw = sstats.mannwhitneyu(xa, xc, alternative="two-sided") if (len(xa) > 0 and len(xc) > 0) else (0.0, 1.0)
            ya = pb_ad[g].to_numpy()
            yc = pb_ct[g].to_numpy()
            d_pb = cohens_d(ya, yc)
            if len(ya) >= 2 and len(yc) >= 2 and (np.var(ya, ddof=1) + np.var(yc, ddof=1) > 1e-12):
                _, p_pb = sstats.ttest_ind(ya, yc, equal_var=False)
                p_pb = float(p_pb) if math.isfinite(float(p_pb)) else 1.0
            else:
                p_pb = 1.0
            gene_stats[ct][g] = {
                "mean_all": float(csub[g].mean()),
                "mean_ad": float(xa.mean()) if len(xa) else 0.0,
                "mean_ctrl": float(xc.mean()) if len(xc) else 0.0,
                "pct_expr": float((csub[g] > 0).mean()),
                "d_singlecell": float(d_sc),
                "p_singlecell_mw": float(p_mw),
                "pb_mean_ad": float(ya.mean()) if len(ya) else 0.0,
                "pb_mean_ctrl": float(yc.mean()) if len(yc) else 0.0,
                "pb_d": float(d_pb),
                "pb_p": float(p_pb),
            }

    stats_payload = {
        "accession": "GSE138852",
        "source": "Grubman et al., Nature Neuroscience 2019 (human entorhinal cortex snRNA-seq)",
        "sha256_covariates_gz": cov_sha,
        "sha256_counts_gz": cnt_sha,
        "n_genes_total": int(n_genes_total),
        "n_cells_total": int(len(df_cells)),
        "n_ad_cells": n_ad_tot,
        "n_ctrl_cells": n_ct_tot,
        "pool_ids": sorted(df_cells["pool_id"].unique().tolist()),
        "n_ad_pools": int(df_cells[df_cells["is_ad"] == 1]["pool_id"].nunique()),
        "n_ctrl_pools": int(df_cells[df_cells["is_ad"] == 0]["pool_id"].nunique()),
        "genes_found": sorted(log_norm.keys()),
        "genes_missing": sorted(target_set - set(log_norm.keys())),
        "celltype_counts": ct_counts,
        "gene_stats_by_celltype": gene_stats,
    }
    out_stats.write_text(json.dumps(stats_payload, indent=2) + "\n")
    return stats_payload


def run() -> Dict[str, object]:
    print("  [1/4] Auditing eLife 102274 workbooks (Fig 1, Fig 2, Fig 3 hashes & formulas)...")
    elife_audit = audit_elife_workbooks()

    print("  [2/4] Auditing cryo-EM structures (6IYC vs P49768, 7PY2 vs Q13148)...")
    struct_audit = audit_structures()

    print("  [3/4] Fetching Ensembl GRCh38 coordinates (UNC13A rs12973192/rs12608932, STMN2)...")
    genomic = fetch_genomic_annotations()

    print("  [4/4] Extracting expanded human brain multi-omics (GSE5281, GSE48350, GSE138852)...")
    pmap = fetch_gpl570_probe_map()
    bulk_csv = DATA / "geo_expanded_bulk_panel.csv"
    bulk_meta_path = DATA / "geo_expanded_bulk_meta.json"
    if not (bulk_csv.exists() and bulk_meta_path.exists()):
        frames = []
        bulk_meta = {}
        for ds, url in GEO_BULK_URLS.items():
            df_ds, m_ds = _parse_geo_bulk_cohort(ds, url, pmap)
            frames.append(df_ds)
            bulk_meta[ds] = m_ds
        merged = pd.concat(frames, ignore_index=True)
        merged.to_csv(bulk_csv, index=False, float_format="%.5f")
        bulk_meta_path.write_text(json.dumps(bulk_meta, indent=2) + "\n")
    else:
        bulk_meta = json.loads(bulk_meta_path.read_text())

    sn_stats = _parse_gse138852_expanded()

    # Local DLBS + ENIGMA checksum inventory
    local_hashes = {}
    for p in sorted(DLBS_DIR.glob("*")) + sorted(ENIGMA_DIR.glob("*")):
        if p.is_file():
            local_hashes[f"{p.parent.name}/{p.name}"] = sha256_file(p)

    inventory = {
        "elife102274_audit": elife_audit,
        "structure_audits": struct_audit,
        "ensembl_grch38": genomic,
        "geo_bulk_audit": bulk_meta,
        "gse138852_audit": {
            "accession": sn_stats["accession"],
            "n_cells_total": sn_stats["n_cells_total"],
            "n_ad_cells": sn_stats["n_ad_cells"],
            "n_ctrl_cells": sn_stats["n_ctrl_cells"],
            "pool_ids": sn_stats["pool_ids"],
            "n_ad_pools": sn_stats["n_ad_pools"],
            "n_ctrl_pools": sn_stats["n_ctrl_pools"],
            "n_genes_found": len(sn_stats["genes_found"]),
            "genes_missing": sn_stats["genes_missing"],
            "sha256_covariates_gz": sn_stats["sha256_covariates_gz"],
            "sha256_counts_gz": sn_stats["sha256_counts_gz"],
        },
        "local_dlbs_enigma_sha256": local_hashes,
    }
    write_json("source_inventory.json", inventory)
    print("  Saved results/source_inventory.json")
    return inventory


if __name__ == "__main__":
    run()
