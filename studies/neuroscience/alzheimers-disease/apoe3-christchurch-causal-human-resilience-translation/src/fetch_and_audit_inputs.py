"""Stream and audit all six datasets for Study 16 via temporary directories (zero raw bloat retained):
  1. GSE338592: Human PSEN1 E280A +/- APOE3ch hiPSC neural cultures (10 MB xlsx)
  2. GSE297743: Humanized APOE3-R136S microglia amyloid & tau counts (525 KB + 863 KB csv.gz)
  3. GSE206744: Colombian PSEN1 E280A / APOE3ch homozygote patient brain (5,483 nuclei, 148 MB streamed)
  4. GSE118553: 112 sporadic donors (AsymAD, AD, Ctrl; 4 regions) via annot/GPL10558.annot.gz
  5. GSE132903: 195 MTG donors (97 AD, 98 ND) via annot/GPL10558.annot.gz
  6. GSE33000:  624 PFC donors (310 AD, 157 HD, 157 Ctrl) via annot/GPL4372.annot.gz
"""

from __future__ import annotations

import csv
import gzip
import json
import re
import subprocess
import tempfile
from pathlib import Path
from typing import Dict, List, Set, Tuple

import numpy as np
import openpyxl
import pandas as pd

from src.common import ALL_PANEL_GENES, DATA, RESULTS, TISSUE_DATA, ensure_dirs, map_gene_symbol, sha256_file, write_json

GPL10558_URL = "https://ftp.ncbi.nlm.nih.gov/geo/platforms/GPL10nnn/GPL10558/annot/GPL10558.annot.gz"
GPL4372_URL = "https://ftp.ncbi.nlm.nih.gov/geo/platforms/GPL4nnn/GPL4372/annot/GPL4372.annot.gz"
GSE338592_XLSX = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE338nnn/GSE338592/suppl/GSE338592_TGEN_PS1_and_PS1_Ch_RNA_EXPRESSION_ALL_GENES.xlsx"
GSE297743_AMYL = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE297nnn/GSE297743/suppl/GSE297743_gene_count_final_amyloid_file.csv.gz"
GSE297743_TAU = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE297nnn/GSE297743/suppl/GSE297743_gene_count_final_tau_file.csv.gz"
GSE206744_META = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE206nnn/GSE206744/suppl/GSE206744_BrainAPOEchmetadata.csv.gz"
GSE206744_CNT = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE206nnn/GSE206744/suppl/GSE206744_BraincountsAPOEch.csv.gz"
GSE118553_MAT = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE118nnn/GSE118553/matrix/GSE118553_series_matrix.txt.gz"
GSE132903_MAT = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE132nnn/GSE132903/matrix/GSE132903_series_matrix.txt.gz"
GSE33000_MAT = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE33nnn/GSE33000/matrix/GSE33000_series_matrix.txt.gz"


def _curl(url: str, dest: Path, timeout: int = 240) -> Path:
    subprocess.run(["curl", "-fsSL", "--retry", "3", "--max-time", str(timeout), "-o", str(dest), url], check=True)
    return dest


def _load_gpl_annot(annot_gz: Path, wanted_genes: Set[str]) -> Dict[str, str]:
    probe_to_gene: Dict[str, str] = {}
    in_tab = False
    id_i = sym_i = -1
    with gzip.open(annot_gz, "rt", encoding="utf-8", errors="replace") as fh:
        for raw in fh:
            ln = raw.rstrip("\n")
            if not in_tab:
                if ln == "!platform_table_begin":
                    hdr = fh.readline().rstrip("\n").split("\t")
                    id_i = hdr.index("ID")
                    sym_i = hdr.index("Gene symbol") if "Gene symbol" in hdr else hdr.index("Symbol")
                    in_tab = True
                continue
            if ln == "!platform_table_end":
                break
            parts = ln.split("\t")
            if len(parts) <= max(id_i, sym_i):
                continue
            g = map_gene_symbol(parts[sym_i])
            if g in wanted_genes:
                probe_to_gene[parts[id_i].strip()] = g
    return probe_to_gene


def _select_bg_genes(gse338592_xlsx: Path, exclude: Set[str], n_bg: int = 200) -> List[str]:
    """Select 200 deterministic expressed protein-coding background genes present in GSE338592."""
    wb = openpyxl.load_workbook(gse338592_xlsx, read_only=True)
    ws = wb[wb.sheetnames[0]]
    it = ws.iter_rows(values_only=True)
    hdr = list(next(it))
    sym_i = hdr.index("Gene Symbol")
    tpm_i = hdr.index("T_PS1 Average TPM")
    cands = []
    for row in it:
        sym = map_gene_symbol(row[sym_i] or "")
        if not sym or sym in exclude or not re.match(r"^[A-Z][A-Z0-9]{2,8}$", sym):
            continue
        if sym.startswith(("LOC", "LINC", "MIR", "SNOR", "RPL", "RPS", "MT-")):
            continue
        try:
            v = float(row[tpm_i])
        except (TypeError, ValueError):
            continue
        if v >= 5.0:
            cands.append(sym)
    wb.close()
    cands = sorted(set(cands))
    rng = np.random.default_rng(1601)
    idx = rng.choice(len(cands), size=min(n_bg, len(cands)), replace=False)
    return sorted(cands[i] for i in idx)


def _extract_gse338592(xlsx_p: Path, keep_genes: Set[str]) -> Dict[str, object]:
    wb = openpyxl.load_workbook(xlsx_p, read_only=True)
    ws = wb[wb.sheetnames[0]]
    it = ws.iter_rows(values_only=True)
    hdr = list(next(it))
    sym_i = hdr.index("Gene Symbol")
    sample_cols = [
        "T_PS1_Ch_c1_1 TPM", "T_PS1_Ch_c1_2 TPM", "T_PS1_Ch_c1_3 TPM",
        "T_PS1_Ch_c2_1 TPM", "T_PS1_Ch_c2_2 TPM",
        "T_PS1_Ch_c3_1 TPM", "T_PS1_Ch_c3_2 TPM",
        "T_PS1_1 TPM", "T_PS1_2 TPM", "T_PS1_3 TPM",
    ]
    cidx = [hdr.index(c) for c in sample_cols]
    short = [c.replace(" TPM", "") for c in sample_cols]
    rows: Dict[str, List[float]] = {}
    for row in it:
        g = map_gene_symbol(row[sym_i] or "")
        if g not in keep_genes or g in rows:
            continue
        vals = [float(row[i]) if row[i] is not None else 0.0 for i in cidx]
        rows[g] = vals
    wb.close()
    df = pd.DataFrame.from_dict(rows, orient="index", columns=short)
    df.index.name = "gene"
    out = DATA / "gse338592_hipsc_christchurch.csv.gz"
    df.to_csv(out, compression="gzip", float_format="%.4f")
    return {
        "file": "data/gse338592_hipsc_christchurch.csv.gz",
        "sha256": sha256_file(out),
        "n_genes_extracted": int(len(df)),
        "n_panel_found": int(len(set(df.index) & set(ALL_PANEL_GENES))),
        "samples": short,
    }


def _extract_gse297743(amyl_p: Path, tau_p: Path, keep_genes: Set[str]) -> Dict[str, object]:
    out_meta = {}
    for lbl, p, out_fn in (
        ("amyloid", amyl_p, "gse297743_amyloid_counts.csv.gz"),
        ("tau", tau_p, "gse297743_tau_counts.csv.gz"),
    ):
        df = pd.read_csv(p)
        gcol = df.columns[0]
        df["gene"] = df[gcol].astype(str).map(map_gene_symbol)
        # Compute library sizes (CPM denominator) across ALL genes before subsetting!
        sample_cols = [c for c in df.columns if c not in (gcol, "gene")]
        lib_sizes = df[sample_cols].sum(axis=0).astype(float).clip(lower=1.0)
        sub = df[df["gene"].isin(keep_genes)].groupby("gene", as_index=True)[sample_cols].sum()
        cpm = sub.div(lib_sizes, axis=1) * 1e6
        out_p = DATA / out_fn
        cpm.to_csv(out_p, compression="gzip", float_format="%.4f")
        out_meta[lbl] = {
            "file": f"data/{out_fn}",
            "sha256": sha256_file(out_p),
            "n_genes": int(len(cpm)),
            "n_panel_found": int(len(set(cpm.index) & set(ALL_PANEL_GENES))),
            "samples": sample_cols,
        }
    return out_meta


def _extract_gse206744(meta_p: Path, cnt_p: Path, keep_genes: Set[str]) -> Dict[str, object]:
    meta = pd.read_csv(meta_p)
    bc_col = meta.columns[0]
    meta["barcode"] = meta[bc_col].astype(str)
    meta["stratum"] = meta["Region"].astype(str) + "__" + meta["Cell.broad"].astype(str)
    bc_to_st = dict(zip(meta["barcode"], meta["stratum"]))

    # Stream 148 MB dense count matrix line-by-line
    agg: Dict[str, np.ndarray] = {}
    strata_list: List[str] = []
    st_idx: Dict[str, int] = {}
    col_st_arr = None
    total_umi = None
    n_cells_st = None
    with gzip.open(cnt_p, "rt", encoding="utf-8", errors="replace") as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        bcs = hdr[1:]
        for bc in bcs:
            st = bc_to_st.get(bc)
            if st is None:
                continue
            if st not in st_idx:
                st_idx[st] = len(strata_list)
                strata_list.append(st)
        n_st = len(strata_list)
        col_st_arr = np.array([st_idx.get(bc_to_st.get(bc, ""), -1) for bc in bcs], dtype=np.int32)
        valid_mask = col_st_arr >= 0
        valid_pos = np.where(valid_mask)[0]
        valid_st = col_st_arr[valid_mask]
        n_cells_st = np.bincount(valid_st, minlength=n_st).astype(int)
        total_umi = np.zeros(n_st, dtype=np.float64)

        for row in reader:
            g = map_gene_symbol(row[0])
            vals = np.fromiter((float(x) if x else 0.0 for x in row[1:]), dtype=np.float64, count=len(bcs))
            v_valid = vals[valid_pos]
            np.add.at(total_umi, valid_st, v_valid)
            if g in keep_genes:
                sums = np.bincount(valid_st, weights=v_valid, minlength=n_st)
                if g in agg:
                    agg[g] += sums
                else:
                    agg[g] = sums

    # Convert to log2(CPM + 1) across 24 Region x Cell.broad strata
    cpm_dict = {}
    for g, arr in sorted(agg.items()):
        cpm_dict[g] = np.log2((arr / np.maximum(total_umi, 1.0)) * 1e6 + 1.0)
    out_df = pd.DataFrame.from_dict(cpm_dict, orient="index", columns=strata_list)
    out_df.index.name = "gene"
    out_p = DATA / "gse206744_apoech_patient_pseudobulk.csv.gz"
    out_df.to_csv(out_p, compression="gzip", float_format="%.4f")

    st_info = {st: {"n_cells": int(n_cells_st[i]), "total_umi": float(total_umi[i])} for i, st in enumerate(strata_list)}
    return {
        "file": "data/gse206744_apoech_patient_pseudobulk.csv.gz",
        "sha256": sha256_file(out_p),
        "n_genes": int(len(out_df)),
        "n_panel_found": int(len(set(out_df.index) & set(ALL_PANEL_GENES))),
        "n_strata": int(len(strata_list)),
        "strata_counts": st_info,
    }


def _extract_geo_matrix(
    mat_gz: Path,
    probe_to_gene: Dict[str, str],
    out_csv: Path,
    char_prefix: str,
    accession: str,
) -> Dict[str, object]:
    gsms: List[str] = []
    titles: List[str] = []
    chars: List[List[str]] = []
    expr_by_gene: Dict[str, List[np.ndarray]] = {}
    in_mat = False
    with gzip.open(mat_gz, "rt", encoding="utf-8", errors="replace") as fh:
        for raw in fh:
            ln = raw.rstrip("\n")
            if not in_mat:
                if ln.startswith("!Sample_geo_accession\t"):
                    gsms = [x.strip('"') for x in ln.split("\t")[1:]]
                elif ln.startswith("!Sample_title\t"):
                    titles = [x.strip('"') for x in ln.split("\t")[1:]]
                elif ln.startswith(char_prefix + "\t"):
                    chars.append([x.strip('"') for x in ln.split("\t")[1:]])
                elif ln.startswith("!series_matrix_table_begin"):
                    fh.readline()
                    in_mat = True
                continue
            if ln.startswith("!series_matrix_table_end"):
                break
            parts = ln.split("\t")
            pid = parts[0].strip('"')
            g = probe_to_gene.get(pid)
            if g is None:
                continue
            vals = np.array(
                [float(x) if x not in ("", "null", "NA", "NaN") else np.nan for x in parts[1:]],
                dtype=np.float64,
            )
            expr_by_gene.setdefault(g, []).append(vals)

    meta_df = pd.DataFrame({"gsm": gsms, "title": titles})
    for idx, row_c in enumerate(chars):
        if len(row_c) == len(gsms):
            key = row_c[0].split(":")[0].strip().lower().replace(" ", "_") if ":" in row_c[0] else f"char_{idx}"
            # Avoid duplicate key collisions
            while key in meta_df.columns:
                key = f"{key}_{idx}"
            meta_df[key] = [x.split(":", 1)[1].strip() if ":" in x else x for x in row_c]

    expr_cols = {}
    for g, mats in sorted(expr_by_gene.items()):
        expr_cols[g] = np.nanmedian(np.vstack(mats), axis=0)
    merged = pd.concat([meta_df, pd.DataFrame(expr_cols)], axis=1)

    # For GSE118553, join canonical unique donor & condition labels from local audited table
    if accession == "GSE118553":
        loc = pd.read_csv(TISSUE_DATA / "gse118553.csv.gz")[["gsm", "sex", "age", "donor", "region", "condition"]]
        merged = loc.merge(merged[["gsm"] + sorted(expr_cols.keys())], on="gsm", how="inner")

    merged.to_csv(out_csv, index=False, compression="gzip", float_format="%.4f")
    return {
        "accession": accession,
        "file": f"data/{out_csv.name}",
        "sha256": sha256_file(out_csv),
        "n_samples": int(len(merged)),
        "n_genes": int(len(expr_cols)),
        "n_panel_found": int(len(set(expr_cols.keys()) & set(ALL_PANEL_GENES))),
        "meta_columns": [c for c in merged.columns if c not in expr_cols],
    }


def main() -> None:
    ensure_dirs()
    with tempfile.TemporaryDirectory(prefix="study16_") as tmpd:
        tmp = Path(tmpd)
        print("1/6 Downloading GSE338592 (10 MB) & selecting 200 expressed background genes...")
        p_338 = _curl(GSE338592_XLSX, tmp / "gse338592.xlsx", 120)
        bg_genes = _select_bg_genes(p_338, set(ALL_PANEL_GENES), n_bg=200)
        keep_genes = set(ALL_PANEL_GENES) | set(bg_genes)
        info_338 = _extract_gse338592(p_338, keep_genes)
        (DATA / "background_genes_200.json").write_text(json.dumps(bg_genes, indent=2) + "\n")

        print("2/6 Downloading & extracting GSE297743 (humanized APOE3-R136S amyloid + tau)...")
        p_am = _curl(GSE297743_AMYL, tmp / "am.csv.gz", 60)
        p_ta = _curl(GSE297743_TAU, tmp / "ta.csv.gz", 60)
        info_297 = _extract_gse297743(p_am, p_ta, keep_genes)

        print("3/6 Streaming GSE206744 (Colombian E280A/APOE3ch patient, 5,483 nuclei, 148 MB)...")
        p_m206 = _curl(GSE206744_META, tmp / "m206.csv.gz", 60)
        p_c206 = _curl(GSE206744_CNT, tmp / "c206.csv.gz", 300)
        info_206 = _extract_gse206744(p_m206, p_c206, keep_genes)

        print("4/6 Downloading GPL10558.annot.gz (7 MB) & extracting GSE118553 (112 donors)...")
        p_gpl10 = _curl(GPL10558_URL, tmp / "gpl10558.annot.gz", 90)
        map_10 = _load_gpl_annot(p_gpl10, keep_genes)
        p_118 = _curl(GSE118553_MAT, tmp / "gse118553.txt.gz", 240)
        info_118 = _extract_geo_matrix(p_118, map_10, DATA / "gse118553_donors_panel.csv.gz", "!Sample_characteristics_ch1", "GSE118553")

        print("5/6 Extracting GSE132903 (195 MTG donors) using GPL10558...")
        p_132 = _curl(GSE132903_MAT, tmp / "gse132903.txt.gz", 240)
        info_132 = _extract_geo_matrix(p_132, map_10, DATA / "gse132903_mtg_panel.csv.gz", "!Sample_characteristics_ch1", "GSE132903")

        print("6/6 Downloading GPL4372.annot.gz (3.3 MB) & extracting GSE33000 (624 PFC AD/HD/Ctrl)...")
        p_gpl43 = _curl(GPL4372_URL, tmp / "gpl4372.annot.gz", 90)
        map_43 = _load_gpl_annot(p_gpl43, keep_genes)
        p_330 = _curl(GSE33000_MAT, tmp / "gse33000.txt.gz", 300)
        info_330 = _extract_geo_matrix(p_330, map_43, DATA / "gse33000_pfc_ad_hd_ctrl_panel.csv.gz", "!Sample_characteristics_ch2", "GSE33000")

    inv = {
        "study": "apoe3-christchurch-causal-human-resilience-translation",
        "n_panel_genes_requested": len(ALL_PANEL_GENES),
        "n_bg_genes": len(bg_genes),
        "GSE338592_hiPSC": info_338,
        "GSE297743_microglia": info_297,
        "GSE206744_patient_apoech": info_206,
        "GSE118553_asymad": info_118,
        "GSE132903_mtg": info_132,
        "GSE33000_pfc_ad_hd_ctrl": info_330,
    }
    write_json(RESULTS / "source_inventory.json", inv)
    print("Study 16 data audit DONE -> results/source_inventory.json")
    for k, v in inv.items():
        if isinstance(v, dict) and "n_panel_found" in v:
            print(f"  {k}: panel_found={v['n_panel_found']}/{len(ALL_PANEL_GENES)} samples={v.get('n_samples', v.get('n_strata'))}")


if __name__ == "__main__":
    main()
