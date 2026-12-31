"""Download, parse, harmonize, and audit all real public inputs for Study 17.

Sources:
  Causal Anchors (zero AD/HD exposure):
    - GSE252892 (PMC12768243, Day-7 human NGN2 iNeurons shControl vs shTDP-43, n=6 RNA-seq)
    - GSE121569 (Klim 2019, human stem-cell neurons siScr vs siTDP43, n=12 + 6 control)
    - GSE122069 (Melamed 2019, human neurons siControl vs siTDP-43, n=10)
  Human Positive Controls:
    - GSE126542 (Liu 2019, paired FACS NeuN+/TDP-43- vs TDP-43+ cortical nuclei, n=7 donors)
    - PMC12768243 s016.xlsx (FTLD-TDP postmortem VPS35 APA, VPS35/VPS29 protein, STMN2-CE, pTDP-43)
  Blind Human Holdout Cohorts (1,225 profiles; 1,136 unique donors after Banner caseid dedup):
    - GSE33000 (PFC: 310 AD, 157 HD, 157 Ctrl) + GPL4372.annot.gz
    - GSE125583 (FG: 289 AD/Ctrl RNA-seq, with case id, braak.score, age, Sex)
    - GSE132903 (MTG: 195 AD/Ctrl microarray) + GPL10558.annot.gz
    - GSE95587 (FG: 117 AD/Ctrl RNA-seq, with caseid, braak score, rin_score, PMI, age, Sex)
  Living Human CSF Mass-Spectrometry Proteomics (2026):
    - PMC13071172 DAD2-18-e70278-s001.xlsx (Discovery n=110, Rep1 n=112, Rep2 n=78)
    - PMC13846432 13024_2026_983_MOESM1_ESM.xlsx (ADNI n=1,104 TMT-MS, SRM, SomaLogic)
"""

from __future__ import annotations

import gzip
import io
import json
import math
import re
import shutil
import subprocess
import time
from pathlib import Path
from typing import Dict, List, Optional, Tuple

import numpy as np
import openpyxl
import pandas as pd

from src.common import (
    ALL_PANEL_GENES,
    DATA,
    RESULTS,
    ensure_dirs,
    map_gene_symbol,
    parse_braak_num,
    sha256_file,
    write_json,
)

CACHE = Path(__file__).resolve().parent.parent / ".cache"


def _curl_download(url: str, dest: Path) -> Path:
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and dest.stat().st_size > 0:
        return dest
    tmp = dest.with_suffix(dest.suffix + ".part")
    subprocess.run(
        ["curl", "-fsSL", "--retry", "4", "--retry-delay", "2", "--max-time", "180", url, "-o", str(tmp)],
        check=True,
    )
    tmp.rename(dest)
    return dest


def _parse_entrez_annot(annot_path: Path) -> Dict[str, str]:
    df = pd.read_csv(annot_path, sep="\t", compression="gzip", usecols=["GeneID", "Symbol"], dtype=str)
    mapping: Dict[str, str] = {}
    for gid, sym in zip(df["GeneID"], df["Symbol"]):
        if pd.notna(gid) and pd.notna(sym):
            mapping[str(gid).strip()] = map_gene_symbol(sym)
    return mapping


def _parse_gpl_annot(annot_path: Path) -> Dict[str, str]:
    """Parse GEO GPL*.annot.gz (probe ID -> mapped HGNC symbol)."""
    mapping: Dict[str, str] = {}
    in_table = False
    id_idx, sym_idx = -1, -1
    with gzip.open(annot_path, "rt", encoding="utf-8", errors="replace") as f:
        for line in f:
            if line.startswith("!platform_table_begin"):
                in_table = True
                header = f.readline().rstrip("\n").split("\t")
                header_l = [h.strip().lower() for h in header]
                id_idx = header_l.index("id")
                for cand in ("gene symbol", "symbol", "ilmn_gene"):
                    if cand in header_l:
                        sym_idx = header_l.index(cand)
                        break
                continue
            if line.startswith("!platform_table_end"):
                break
            if in_table and id_idx >= 0 and sym_idx >= 0:
                parts = line.rstrip("\n").split("\t")
                if len(parts) > max(id_idx, sym_idx):
                    pid = parts[id_idx].strip()
                    sym = parts[sym_idx].strip()
                    if pid and sym and sym != "---":
                        mapping[pid] = map_gene_symbol(sym)
    return mapping


def _parse_series_matrix_meta(matrix_path: Path, channel: int = 1) -> Tuple[pd.DataFrame, int]:
    """Parse sample metadata from GEO series_matrix.txt.gz (returns meta DataFrame, table header line offset)."""
    titles: List[str] = []
    gsms: List[str] = []
    chars: List[List[str]] = []
    char_key = f"!Sample_characteristics_ch{channel}"
    with gzip.open(matrix_path, "rt", encoding="utf-8", errors="replace") as f:
        for lineno, line in enumerate(f):
            s = line.rstrip("\n")
            if s.startswith("!Sample_title\t"):
                titles = [x.strip('"') for x in s.split("\t")[1:]]
            elif s.startswith("!Sample_geo_accession\t"):
                gsms = [x.strip('"') for x in s.split("\t")[1:]]
            elif s.startswith(char_key + "\t"):
                chars.append([x.strip('"') for x in s.split("\t")[1:]])
            elif s.startswith("!series_matrix_table_begin"):
                return _build_meta_df(gsms, titles, chars), lineno + 1
    raise RuntimeError(f"Could not find !series_matrix_table_begin in {matrix_path}")


def _build_meta_df(gsms: List[str], titles: List[str], chars: List[List[str]]) -> pd.DataFrame:
    df = pd.DataFrame({"gsm": gsms, "title": titles})
    for idx, row in enumerate(chars):
        if len(row) != len(gsms):
            continue
        # Detect key name from non-empty entries
        keys = [x.split(":", 1)[0].strip().lower() for x in row if ":" in x]
        col_name = keys[0] if keys else f"char_{idx}"
        col_name = re.sub(r"[^a-z0-9]+", "_", col_name).strip("_")
        # Avoid duplicate column collisions
        base = col_name
        k = 2
        while col_name in df.columns:
            col_name = f"{base}_{k}"
            k += 1
        df[col_name] = [x.split(":", 1)[1].strip() if ":" in x else x.strip() for x in row]
    return df


def _load_geo_matrix_by_symbol(matrix_path: Path, probe_to_sym: Dict[str, str], skiprows: int) -> pd.DataFrame:
    """Stream GEO series matrix expression table, collapse duplicate probes to gene mean (gene x GSM)."""
    rows_by_gene: Dict[str, List[np.ndarray]] = {}
    cols: List[str] = []
    with gzip.open(matrix_path, "rt", encoding="utf-8", errors="replace") as f:
        for _ in range(skiprows):
            f.readline()
        header = f.readline().rstrip("\n").split("\t")
        cols = [x.strip('"') for x in header[1:]]
        for line in f:
            if line.startswith("!series_matrix_table_end"):
                break
            parts = line.rstrip("\n").split("\t")
            pid = parts[0].strip('"')
            sym = probe_to_sym.get(pid)
            if not sym:
                continue
            try:
                vals = np.array([float(x) if x not in ("", "null", "NA", "NaN") else np.nan for x in parts[1:]], dtype=float)
            except ValueError:
                continue
            if len(vals) == len(cols) and np.isfinite(vals).sum() > len(cols) * 0.5:
                rows_by_gene.setdefault(sym, []).append(vals)
    gene_names = sorted(rows_by_gene.keys())
    mat = np.empty((len(gene_names), len(cols)), dtype=float)
    for i, g in enumerate(gene_names):
        arrs = rows_by_gene[g]
        if len(arrs) == 1:
            mat[i] = arrs[0]
        else:
            # Pick probe with highest finite variance (standard microarray collapsing)
            best = max(arrs, key=lambda a: float(np.nanvar(a)))
            mat[i] = best
    return pd.DataFrame(mat, index=gene_names, columns=cols)


def _load_ncbi_tpm_by_symbol(tpm_path: Path, entrez_to_sym: Dict[str, str]) -> pd.DataFrame:
    """Load NCBI GRCh38.p13 TPM table and collapse to symbol (pick highest-mean row on ties)."""
    df = pd.read_csv(tpm_path, sep="\t", compression="gzip", dtype={"GeneID": str})
    df["sym"] = df["GeneID"].astype(str).str.strip().map(entrez_to_sym)
    df = df.dropna(subset=["sym"])
    gsm_cols = [c for c in df.columns if c not in ("GeneID", "sym")]
    vals = df[gsm_cols].to_numpy(dtype=float)
    df["_mean"] = np.nanmean(vals, axis=1)
    df = df.sort_values("_mean", ascending=False).drop_duplicates(subset=["sym"], keep="first")
    out = df.set_index("sym")[gsm_cols].astype(float)
    return out


def _parse_pmc12768243_xlsx(xlsx_path: Path) -> Dict[str, object]:
    """Extract numerical source data from PMC12768243 (PLoS Biology 2026) s016.xlsx."""
    wb = openpyxl.load_workbook(xlsx_path, read_only=True, data_only=True)

    def _num_pair(sheet: str, c1: int, c2: int, start_row: int = 3) -> List[List[float]]:
        rows = list(wb[sheet].iter_rows(values_only=True))
        pairs = []
        for r in rows[start_row:]:
            if len(r) > max(c1, c2):
                a, b = r[c1], r[c2]
                if isinstance(a, (int, float)) and isinstance(b, (int, float)):
                    if math.isfinite(a) and math.isfinite(b):
                        pairs.append([float(a), float(b)])
        return pairs

    def _num_col(sheet: str, c: int, start_row: int = 3) -> List[float]:
        rows = list(wb[sheet].iter_rows(values_only=True))
        vals = []
        for r in rows[start_row:]:
            if len(r) > c and isinstance(r[c], (int, float)) and math.isfinite(r[c]):
                vals.append(float(r[c]))
        return vals

    # Print header checks strictly to ensure exact alignment
    for sn in ("Fig 1.", "Fig 2.", "Fig 3.", "S4 Fig"):
        hdr = list(wb[sn].iter_rows(values_only=True))[:3]
        print(f"  [PMC12768243 {sn}] r0={hdr[0][:12]} | r2={hdr[2][:12]}")

    out = {
        "source": "PMC12768243 (PLoS Biology Jan 2026) pbio.3003573.s016.xlsx",
        "fig1D_vps35_apa_ipsc_ctrl": _num_col("Fig 1.", 0),
        "fig1D_vps35_apa_ipsc_tdp43_kd": _num_col("Fig 1.", 1),
        "fig1E_vps35_apa_ftld_ctrl": _num_col("Fig 1.", 3),
        "fig1E_vps35_apa_ftld_tdp": _num_col("Fig 1.", 4),
        "fig1F_vps26b_apa_ftld_ctrl": _num_col("Fig 1.", 6),
        "fig1F_vps26b_apa_ftld_tdp": _num_col("Fig 1.", 7),
        "fig2A_vps35_apa_vs_stmn2_ce": _num_pair("Fig 2.", 0, 1),
        "fig2C_stmn2_ce_high_vps35_apa": _num_col("Fig 2.", 6),
        "fig2C_stmn2_ce_low_vps35_apa": _num_col("Fig 2.", 7),
        "fig3B_vps35_protein_ctrl": _num_col("Fig 3.", 0),
        "fig3B_vps35_protein_low_apa": _num_col("Fig 3.", 1),
        "fig3B_vps35_protein_high_apa": _num_col("Fig 3.", 2),
        "fig3C_vps35_apa_vs_vps35_protein": _num_pair("Fig 3.", 4, 5),
        "fig3D_vps35_protein_vs_vps29_protein": _num_pair("Fig 3.", 7, 8),
        "figS4_vps35_apa_vs_ptdp43": _num_pair("S4 Fig", 0, 1),
    }
    return out


def _parse_pmc13071172_xlsx(xlsx_path: Path) -> Dict[str, object]:
    """Extract PMC13071172 (2026 CSF MS proteomics) Discovery (Table_1), Rep1 (Table_2), Rep2 (Table_3)."""
    wb = openpyxl.load_workbook(xlsx_path, read_only=True, data_only=True)
    focus = sorted(
        set(ALL_PANEL_GENES)
        | {"NPTX2", "NPTX1", "NPTXR", "VGF", "SCG2", "PCSK1N", "CHGB", "CTSD", "CTSB", "CTSL",
           "LAMP1", "LAMP2", "SORT1", "GRN", "GAP43", "SYT1", "NRGN", "YWHAG", "NEFL", "MAPT",
           "SNAP25", "VPS35", "VPS29", "VPS26B", "VPS26A", "STMN2", "UNC13A", "TREM2", "SPP1",
           "GFAP", "SYP", "APOE", "CLU", "CST3", "CHI3L1", "MBP", "NFASC", "ENO2", "UCHL1"}
    )

    def _extract_table(sheet: str, groups: List[str], presence_col: int, include_col: int,
                       emmean_start: int, se_start: int) -> Dict[str, object]:
        rows = list(wb[sheet].iter_rows(values_only=True))
        header = [str(x or "").strip() for x in rows[3]]
        out_rows = []
        n_total_proteins = 0
        n_included = 0
        for r in rows[4:]:
            if not r or r[0] is None:
                continue
            n_total_proteins += 1
            inc = str(r[include_col]).strip().upper() == "TRUE"
            if inc:
                n_included += 1
            g_raw = str(r[1] or "").strip()
            g_base = g_raw.split(".")[0].split("-")[0].strip().upper()
            g_map = map_gene_symbol(g_base)
            # Keep canonical matches or exact isoform matches like SPP1.isoform5
            if g_map not in focus and g_base not in focus:
                continue
            pct = r[presence_col]
            pct_f = float(pct) if isinstance(pct, (int, float)) and math.isfinite(pct) else 0.0
            entry: Dict[str, object] = {
                "uniprot": str(r[0]).strip(),
                "gene_raw": g_raw,
                "gene": g_map,
                "presence_pct": pct_f,
                "included": inc,
                "emmean": {},
                "se": {},
            }
            for i, grp in enumerate(groups):
                em = r[emmean_start + i] if len(r) > emmean_start + i else None
                se = r[se_start + i] if len(r) > se_start + i else None
                entry["emmean"][grp] = float(em) if isinstance(em, (int, float)) and math.isfinite(em) else None
                entry["se"][grp] = float(se) if isinstance(se, (int, float)) and math.isfinite(se) else None
            out_rows.append(entry)
        return {
            "sheet": sheet,
            "header_preview": header[:18],
            "groups": groups,
            "n_total_proteins": n_total_proteins,
            "n_included_proteins": n_included,
            "proteins": out_rows,
        }

    return {
        "source": "PMC13071172 (Alzheimers & Dementia DADM 2026) DAD2-18-e70278-s001.xlsx",
        "discovery": _extract_table("Table_1", ["SCD", "MCI_Ab-", "MCI_Ab+", "AD", "DLB", "FTD"], 3, 4, 5, 11),
        "replication_1": _extract_table("Table_2", ["SCD", "MCI_Ab+", "AD", "DLB", "FTD"], 3, 4, 5, 10),
        "replication_2": _extract_table("Table_3", ["CN", "MCI_Ab-", "MCI_Ab+", "AD"], 2, 3, 4, 8),
    }


def _parse_pmc13846432_xlsx(xlsx_path: Path) -> Dict[str, object]:
    """Extract PMC13846432 (Molecular Neurodegeneration 2026, n=1,104 ADNI CSF TMT-MS/SRM/SomaLogic)."""
    wb = openpyxl.load_workbook(xlsx_path, read_only=True, data_only=True)
    # 1. Summarize Table S1 cohort counts
    s1_rows = list(wb["Table S1"].iter_rows(values_only=True))
    s1_hdr = [str(x or "").strip() for x in s1_rows[3]]
    dx_idx = s1_hdr.index("DX_bl") if "DX_bl" in s1_hdr else -1
    am_idx = s1_hdr.index("AMYLOID_STATUS") if "AMYLOID_STATUS" in s1_hdr else -1
    n_s1 = 0
    dx_counts: Dict[str, int] = {}
    am_counts: Dict[str, int] = {}
    for r in s1_rows[4:]:
        if r and r[0] is not None:
            n_s1 += 1
            if dx_idx >= 0:
                k = str(r[dx_idx] or "NA").strip()
                dx_counts[k] = dx_counts.get(k, 0) + 1
            if am_idx >= 0:
                k = str(r[am_idx] or "NA").strip()
                am_counts[k] = am_counts.get(k, 0) + 1

    # 2. Extract Table S4 TMT-MS differential stats
    focus = {
        "NPTX2", "NPTX1", "NPTXR", "VGF", "SCG2", "PCSK1N", "CHGB",
        "CTSD", "CTSB", "CTSL", "LAMP1", "LAMP2", "SORT1", "GRN",
        "GAP43", "SYT1", "NRGN", "YWHAG", "NEFL", "MAPT", "SNAP25",
        "VPS35", "VPS29", "VPS26B", "VPS26A", "SNX1", "SNX2", "SNX27",
        "STMN2", "UNC13A", "KALRN", "PFKP", "ELAVL3", "CELF5", "CAMK2B",
        "TREM2", "SPP1", "GFAP", "CHI3L1", "CLU", "APOE", "ENO2", "UCHL1",
    }
    s4_rows = list(wb["Table S4"].iter_rows(values_only=True))
    tmt_rows = []
    n_tmt_total = 0
    for r in s4_rows[5:]:
        if not r or r[0] is None:
            continue
        n_tmt_total += 1
        prot = str(r[0]).strip()
        sym = map_gene_symbol(prot.split("|")[0].strip())
        if sym not in focus:
            continue
        def _f(idx: int) -> Optional[float]:
            v = r[idx] if len(r) > idx else None
            return float(v) if isinstance(v, (int, float)) and math.isfinite(v) else None
        tmt_rows.append({
            "protein": prot,
            "gene": sym,
            "sym_ad_vs_atneg_coef": _f(1),
            "sym_ad_vs_atneg_p": _f(2),
            "sym_ad_vs_atneg_std_coef": _f(3),
            "sym_ad_vs_atneg_fdr": _f(4),
            "asym_ad_vs_atneg_coef": _f(6),
            "asym_ad_vs_atneg_p": _f(7),
            "asym_ad_vs_atneg_std_coef": _f(8),
            "asym_ad_vs_atneg_fdr": _f(9),
        })

    # 3. Also grab SRM overlap Table S5 if available
    srm_rows = []
    if "Table S5" in wb.sheetnames:
        s5 = list(wb["Table S5"].iter_rows(values_only=True))
        for r in s5[5:]:
            if not r or r[0] is None:
                continue
            prot = str(r[0]).strip()
            sym = map_gene_symbol(prot.split("|")[0].strip())
            if sym in focus and isinstance(r[3], (int, float)):
                srm_rows.append({"protein": prot, "gene": sym, "row_len": len(r)})

    return {
        "source": "PMC13846432 (Molecular Neurodegeneration Sep 2026) 13024_2026_983_MOESM1_ESM.xlsx",
        "cohort_n_total": n_s1,
        "dx_bl_counts": dx_counts,
        "amyloid_status_counts": am_counts,
        "n_tmt_proteins_tested": n_tmt_total,
        "tmt_ms_focus": tmt_rows,
        "srm_focus_count": len(srm_rows),
    }


def _clean_age(val: object) -> float:
    if val is None:
        return float("nan")
    s = str(val).strip()
    m = re.search(r"(\d+(?:\.\d+)?)", s)
    return float(m.group(1)) if m else float("nan")


def main() -> None:
    ensure_dirs()
    CACHE.mkdir(parents=True, exist_ok=True)
    hashes: Dict[str, str] = {}

    print("[1/8] Fetching NCBI Homo_sapiens.gene_info.gz annotation...")
    annot_p = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/gene/DATA/GENE_INFO/Mammalia/Homo_sapiens.gene_info.gz",
        CACHE / "Homo_sapiens.gene_info.gz",
    )
    entrez_to_sym = _parse_entrez_annot(annot_p)
    print(f"  Mapped {len(entrez_to_sym)} Entrez IDs.")

    print("[2/8] Fetching Causal Anchor 1: GSE252892 (PMC12768243 Day-7 NGN2 iNeurons shTDP-43)...")
    p252 = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE252nnn/GSE252892/suppl/GSE252892_D7-scr-vs-kd-gene-normalized-counts.csv.gz",
        CACHE / "gse252892.csv.gz",
    )
    df252_raw = pd.read_csv(p252, compression="gzip")
    ens_to_sym = {
        str(gid).split(".")[0].strip(): map_gene_symbol(gname)
        for gid, gname in zip(df252_raw["gene_id"], df252_raw["gene_name"])
        if pd.notna(gid) and pd.notna(gname)
    }
    df252_raw["sym"] = df252_raw["gene_name"].map(map_gene_symbol)
    rcols252 = [c for c in df252_raw.columns if c.startswith("RNAseq")]
    df252_raw["_m"] = df252_raw[rcols252].mean(axis=1)
    df252 = df252_raw.sort_values("_m", ascending=False).drop_duplicates("sym").set_index("sym")[rcols252]
    # Verify TARDBP / STMN2 direction between RNAseq1..3 (shControl) and RNAseq4..6 (shTDP-43)
    tardbp_ctrl = float(df252.loc["TARDBP", ["RNAseq1", "RNAseq2", "RNAseq3"]].mean())
    tardbp_kd = float(df252.loc["TARDBP", ["RNAseq4", "RNAseq5", "RNAseq6"]].mean())
    stmn2_ctrl = float(df252.loc["STMN2", ["RNAseq1", "RNAseq2", "RNAseq3"]].mean())
    stmn2_kd = float(df252.loc["STMN2", ["RNAseq4", "RNAseq5", "RNAseq6"]].mean())
    print(f"  GSE252892 QC: TARDBP {tardbp_ctrl:.1f}->{tardbp_kd:.1f} | STMN2 {stmn2_ctrl:.1f}->{stmn2_kd:.1f}")
    assert tardbp_kd < tardbp_ctrl * 0.6 and stmn2_kd < stmn2_ctrl * 0.6, "GSE252892 column order mismatch!"
    df252_panel = df252.reindex([g for g in ALL_PANEL_GENES if g in df252.index])
    df252_panel.to_csv(DATA / "gse252892_ineuron_tardbp_panel.csv.gz", compression="gzip")

    print("[3/8] Fetching Causal Anchor 2: GSE121569 (Klim 2019 human motor neurons siTDP43)...")
    p121 = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE121nnn/GSE121569/suppl/GSE121569_tpm.csv.gz",
        CACHE / "gse121569_tpm.csv.gz",
    )
    df121_raw = pd.read_csv(p121, compression="gzip")
    df121_raw["sym"] = df121_raw["rowname"].astype(str).str.split(".").str[0].map(ens_to_sym)
    df121_raw = df121_raw.dropna(subset=["sym"])
    scols121 = [c for c in df121_raw.columns if c not in ("rowname", "sym")]
    df121_raw["_m"] = df121_raw[scols121].mean(axis=1)
    df121 = df121_raw.sort_values("_m", ascending=False).drop_duplicates("sym").set_index("sym")[scols121]
    t121_c = float(df121.loc["TARDBP", [c for c in scols121 if c.startswith("siScr")]].mean())
    t121_k = float(df121.loc["TARDBP", [c for c in scols121 if c.startswith("siTDP43")]].mean())
    s121_c = float(df121.loc["STMN2", [c for c in scols121 if c.startswith("siScr")]].mean())
    s121_k = float(df121.loc["STMN2", [c for c in scols121 if c.startswith("siTDP43")]].mean())
    print(f"  GSE121569 QC: TARDBP {t121_c:.1f}->{t121_k:.1f} | STMN2 {s121_c:.1f}->{s121_k:.1f}")
    df121_panel = df121.reindex([g for g in ALL_PANEL_GENES if g in df121.index])
    df121_panel.to_csv(DATA / "gse121569_neuron_tardbp_panel.csv.gz", compression="gzip")

    print("[4/8] Fetching Causal Anchor 3 (GSE122069) & Positive Control (GSE126542 FACS nuclei)...")
    p122_tpm = _curl_download(
        "https://www.ncbi.nlm.nih.gov/geo/download/?format=file&type=rnaseq_counts&acc=GSE122069&file=GSE122069_norm_counts_TPM_GRCh38.p13_NCBI.tsv.gz",
        CACHE / "gse122069_tpm.tsv.gz",
    )
    p122_mat = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE122nnn/GSE122069/matrix/GSE122069_series_matrix.txt.gz",
        CACHE / "gse122069_meta.txt.gz",
    )
    m122, _ = _parse_series_matrix_meta(p122_mat)
    df122 = _load_ncbi_tpm_by_symbol(p122_tpm, entrez_to_sym)
    df122_panel = df122.reindex([g for g in ALL_PANEL_GENES if g in df122.index])
    df122_panel.to_csv(DATA / "gse122069_neuron_tardbp_panel.csv.gz", compression="gzip")
    m122.to_csv(DATA / "gse122069_meta.csv", index=False)

    # Check GSE122069 QC
    c122 = m122[m122["title"].str.lower().str.contains("control")]["gsm"].tolist()
    k122 = m122[m122["title"].str.lower().str.contains("tdp")]["gsm"].tolist()
    t122_c = float(df122.loc["TARDBP", [g for g in c122 if g in df122.columns]].mean())
    t122_k = float(df122.loc["TARDBP", [g for g in k122 if g in df122.columns]].mean())
    s122_c = float(df122.loc["STMN2", [g for g in c122 if g in df122.columns]].mean())
    s122_k = float(df122.loc["STMN2", [g for g in k122 if g in df122.columns]].mean())
    print(f"  GSE122069 QC ({len(c122)} ctrl vs {len(k122)} kd): TARDBP {t122_c:.1f}->{t122_k:.1f} | STMN2 {s122_c:.1f}->{s122_k:.1f}")

    p126_tpm = _curl_download(
        "https://www.ncbi.nlm.nih.gov/geo/download/?format=file&type=rnaseq_counts&acc=GSE126542&file=GSE126542_norm_counts_TPM_GRCh38.p13_NCBI.tsv.gz",
        CACHE / "gse126542_tpm.tsv.gz",
    )
    p126_mat = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE126nnn/GSE126542/matrix/GSE126542_series_matrix.txt.gz",
        CACHE / "gse126542_meta.txt.gz",
    )
    m126, _ = _parse_series_matrix_meta(p126_mat)
    df126 = _load_ncbi_tpm_by_symbol(p126_tpm, entrez_to_sym)
    df126_panel = df126.reindex([g for g in ALL_PANEL_GENES if g in df126.index])
    df126_panel.to_csv(DATA / "gse126542_facs_tdp43_nuclei_panel.csv.gz", compression="gzip")
    m126.to_csv(DATA / "gse126542_meta.csv", index=False)

    print("[5/8] Fetching 4 Blind Human Brain Holdout Cohorts (1,225 profiles)...")
    # Cohort 1: GSE33000 (PFC, 624 samples: 310 AD, 157 HD, 157 Ctrl)
    gpl4372 = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/geo/platforms/GPL4nnn/GPL4372/annot/GPL4372.annot.gz",
        CACHE / "GPL4372.annot.gz",
    )
    p33000 = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE33nnn/GSE33000/matrix/GSE33000_series_matrix.txt.gz",
        CACHE / "gse33000_matrix.txt.gz",
    )
    m33, skip33 = _parse_series_matrix_meta(p33000, channel=2)
    sym_4372 = _parse_gpl_annot(gpl4372)
    df33 = _load_geo_matrix_by_symbol(p33000, sym_4372, skip33)
    print(f"  GSE33000 loaded: {df33.shape}, meta cols={list(m33.columns)}")

    # Cohort 2: GSE125583 (FG, 289 samples RNA-seq)
    p125_tpm = _curl_download(
        "https://www.ncbi.nlm.nih.gov/geo/download/?format=file&type=rnaseq_counts&acc=GSE125583&file=GSE125583_norm_counts_TPM_GRCh38.p13_NCBI.tsv.gz",
        CACHE / "gse125583_tpm.tsv.gz",
    )
    p125_mat = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE125nnn/GSE125583/matrix/GSE125583_series_matrix.txt.gz",
        CACHE / "gse125583_meta.txt.gz",
    )
    m125, _ = _parse_series_matrix_meta(p125_mat)
    df125 = _load_ncbi_tpm_by_symbol(p125_tpm, entrez_to_sym)
    print(f"  GSE125583 loaded: {df125.shape}, meta cols={list(m125.columns)}")

    # Cohort 3: GSE132903 (MTG, 195 samples microarray)
    gpl10558 = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/geo/platforms/GPL10nnn/GPL10558/annot/GPL10558.annot.gz",
        CACHE / "GPL10558.annot.gz",
    )
    p132 = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE132nnn/GSE132903/matrix/GSE132903_series_matrix.txt.gz",
        CACHE / "gse132903_matrix.txt.gz",
    )
    m132, skip132 = _parse_series_matrix_meta(p132, channel=1)
    sym_10558 = _parse_gpl_annot(gpl10558)
    df132 = _load_geo_matrix_by_symbol(p132, sym_10558, skip132)
    print(f"  GSE132903 loaded: {df132.shape}, meta cols={list(m132.columns)}")

    # Cohort 4: GSE95587 (FG, 117 samples RNA-seq)
    p95_tpm = _curl_download(
        "https://www.ncbi.nlm.nih.gov/geo/download/?format=file&type=rnaseq_counts&acc=GSE95587&file=GSE95587_norm_counts_TPM_GRCh38.p13_NCBI.tsv.gz",
        CACHE / "gse95587_tpm.tsv.gz",
    )
    p95_mat = _curl_download(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE95nnn/GSE95587/matrix/GSE95587_series_matrix.txt.gz",
        CACHE / "gse95587_meta.txt.gz",
    )
    m95, _ = _parse_series_matrix_meta(p95_mat)
    df95 = _load_ncbi_tpm_by_symbol(p95_tpm, entrez_to_sym)
    print(f"  GSE95587 loaded: {df95.shape}, meta cols={list(m95.columns)}")

    print("[6/8] Selecting 400 shared well-expressed background genes & saving compact cohort files...")
    shared_bg = sorted(
        (set(df33.index) & set(df125.index) & set(df132.index) & set(df95.index)) - set(ALL_PANEL_GENES)
    )
    # Require positive variance in all 4 cohorts & decent expression in RNA-seq cohorts
    good_bg = []
    for g in shared_bg:
        if (
            np.nanstd(df33.loc[g].to_numpy(float)) > 0
            and np.nanstd(df132.loc[g].to_numpy(float)) > 0
            and np.nanmean(df125.loc[g].to_numpy(float)) > 5.0
            and np.nanmean(df95.loc[g].to_numpy(float)) > 5.0
        ):
            good_bg.append(g)
    rng = np.random.default_rng(1701)
    bg_400 = sorted(rng.choice(good_bg, size=min(400, len(good_bg)), replace=False).tolist())
    (DATA / "background_genes_400.json").write_text(json.dumps(bg_400, indent=2) + "\n", encoding="utf-8")
    keep_genes = sorted(set(ALL_PANEL_GENES) | set(bg_400))

    # Build clean standardized metadata + compact expression tables (samples x genes)
    def _save_cohort(name: str, expr_gxs: pd.DataFrame, meta_df: pd.DataFrame, is_rnaseq: bool) -> Dict[str, object]:
        common_gsms = [g for g in meta_df["gsm"] if g in expr_gxs.columns]
        m = meta_df[meta_df["gsm"].isin(common_gsms)].copy().set_index("gsm").loc[common_gsms].reset_index()
        sub = expr_gxs.reindex([g for g in keep_genes if g in expr_gxs.index])[common_gsms].T
        if is_rnaseq:
            sub = np.log2(sub.clip(lower=0.0) + 1.0)
        # Ensure panel columns saved separately from metadata
        out_df = pd.concat([m.reset_index(drop=True), sub.reset_index(drop=True)], axis=1)
        out_p = DATA / f"{name}_panel_bg.csv.gz"
        out_df.to_csv(out_p, index=False, compression="gzip", float_format="%.5f")
        hashes[out_p.name] = sha256_file(out_p)
        panel_present = [g for g in ALL_PANEL_GENES if g in sub.columns]
        return {
            "n_samples": int(len(m)),
            "n_panel_present": int(len(panel_present)),
            "n_panel_total": int(len(ALL_PANEL_GENES)),
            "panel_missing": sorted(set(ALL_PANEL_GENES) - set(panel_present)),
            "n_bg_present": int(len([g for g in bg_400 if g in sub.columns])),
            "file_bytes": int(out_p.stat().st_size),
        }

    # Standardize condition/age/sex/caseid/braak/rin/pmi columns per cohort
    m33_clean = pd.DataFrame({
        "gsm": m33["gsm"],
        "condition": m33["disease_status"].map(
            lambda x: "AD" if "alzheimer" in str(x).lower() else ("HD" if "huntington" in str(x).lower() else "Ctrl")
        ),
        "age": m33["age"].map(_clean_age),
        "sex": m33["gender"].astype(str).str.strip().str.upper().str[0],
        "caseid": m33["gsm"],
        "braak": np.nan,
        "rin": np.nan,
        "pmi": np.nan,
    })

    m125_clean = pd.DataFrame({
        "gsm": m125["gsm"],
        "condition": m125["diagnosis"].map(lambda x: "AD" if "alzheimer" in str(x).lower() else "Ctrl"),
        "age": m125["age"].map(_clean_age),
        "sex": m125["sex"].astype(str).str.strip().str.upper().str[0],
        "caseid": m125["case_id"].astype(str).str.strip(),
        "braak": m125["braak_score"].map(parse_braak_num),
        "rin": np.nan,
        "pmi": np.nan,
    })

    # Detect exact condition/age/sex columns in GSE132903
    c132_dx = next((c for c in m132.columns if "state" in c or "diagnos" in c or "disease" in c), m132.columns[2])
    c132_age = next((c for c in m132.columns if "age" in c), None)
    c132_sex = next((c for c in m132.columns if "sex" in c or "gender" in c), None)
    m132_clean = pd.DataFrame({
        "gsm": m132["gsm"],
        "condition": m132[c132_dx].map(lambda x: "AD" if ("ad" in str(x).lower() and "nd" not in str(x).lower()) or "alzheimer" in str(x).lower() else "Ctrl"),
        "age": m132[c132_age].map(_clean_age) if c132_age else np.nan,
        "sex": m132[c132_sex].astype(str).str.strip().str.upper().str[0] if c132_sex else "U",
        "caseid": m132["gsm"],
        "braak": np.nan,
        "rin": np.nan,
        "pmi": np.nan,
    })

    m95_clean = pd.DataFrame({
        "gsm": m95["gsm"],
        "condition": m95["diagnosis"].map(lambda x: "AD" if "alzheimer" in str(x).lower() else "Ctrl"),
        "age": m95["age_at_death"].map(_clean_age),
        "sex": m95["sex"].astype(str).str.strip().str.upper().str[0],
        "caseid": m95["caseid"].astype(str).str.strip(),
        "braak": m95["braak_score"].map(parse_braak_num),
        "rin": m95["rin_score"].map(_clean_age),
        "pmi": m95["post_mortem_interval"].map(_clean_age),
    })

    # Verify Banner caseid overlap
    overlap_ids = sorted(set(m125_clean["caseid"]) & set(m95_clean["caseid"]))
    print(f"  Banner overlap GSE125583 & GSE95587: {len(overlap_ids)} shared unique donors.")

    c_stats = {
        "GSE33000": {**_save_cohort("gse33000", df33, m33_clean, is_rnaseq=False), "counts": m33_clean["condition"].value_counts().to_dict(), "region": "PFC"},
        "GSE125583": {**_save_cohort("gse125583", df125, m125_clean, is_rnaseq=True), "counts": m125_clean["condition"].value_counts().to_dict(), "region": "FG"},
        "GSE132903": {**_save_cohort("gse132903", df132, m132_clean, is_rnaseq=False), "counts": m132_clean["condition"].value_counts().to_dict(), "region": "MTG"},
        "GSE95587": {**_save_cohort("gse95587", df95, m95_clean, is_rnaseq=True), "counts": m95_clean["condition"].value_counts().to_dict(), "region": "FG"},
    }

    print("[7/8] Fetching 2026 PMC Excel source tables (PMC12768243, PMC13071172, PMC13846432)...")
    x_1276 = _curl_download("https://pmc-oa-opendata.s3.amazonaws.com/PMC12768243.1/pbio.3003573.s016.xlsx", CACHE / "pmc12768243.xlsx")
    x_1307 = _curl_download("https://pmc-oa-opendata.s3.amazonaws.com/PMC13071172.1/DAD2-18-e70278-s001.xlsx", CACHE / "pmc13071172.xlsx")
    x_1384 = _curl_download("https://pmc-oa-opendata.s3.amazonaws.com/PMC13846432.1/13024_2026_983_MOESM1_ESM.xlsx", CACHE / "pmc13846432.xlsx")

    j_1276 = _parse_pmc12768243_xlsx(x_1276)
    j_1307 = _parse_pmc13071172_xlsx(x_1307)
    j_1384 = _parse_pmc13846432_xlsx(x_1384)
    write_json(DATA / "pmc12768243_ftld_retromer.json", j_1276)
    write_json(DATA / "pmc13071172_csf_ms.json", j_1307)
    write_json(DATA / "pmc13846432_adni_csf_ms.json", j_1384)

    print("[8/8] Writing results/input_audit.json and cleaning .cache/...")
    total_profiles = sum(v["n_samples"] for v in c_stats.values())
    unique_donors = total_profiles - len(overlap_ids)
    audit = {
        "study": "tdp43-retromer-arrest-multicohort-csf-translation",
        "total_brain_profiles": int(total_profiles),
        "banner_shared_caseids_gse125583_gse95587": int(len(overlap_ids)),
        "unique_human_donors": int(unique_donors),
        "n_background_genes_shared": int(len(bg_400)),
        "causal_anchor_qc": {
            "GSE252892": {"tardbp_ctrl": tardbp_ctrl, "tardbp_kd": tardbp_kd, "stmn2_ctrl": stmn2_ctrl, "stmn2_kd": stmn2_kd, "n_panel": int(len(df252_panel))},
            "GSE121569": {"tardbp_ctrl": t121_c, "tardbp_kd": t121_k, "stmn2_ctrl": s121_c, "stmn2_kd": s121_k, "n_panel": int(len(df121_panel))},
            "GSE122069": {"tardbp_ctrl": t122_c, "tardbp_kd": t122_k, "stmn2_ctrl": s122_c, "stmn2_kd": s122_k, "n_ctrl": len(c122), "n_kd": len(k122), "n_panel": int(len(df122_panel))},
        },
        "holdout_cohorts": c_stats,
        "positive_control_gse126542_samples": int(len(m126)),
        "csf_proteomics_audit": {
            "PMC13071172_discovery_proteins_included": int(j_1307["discovery"]["n_included_proteins"]),
            "PMC13071172_rep1_proteins_included": int(j_1307["replication_1"]["n_included_proteins"]),
            "PMC13071172_rep2_proteins_included": int(j_1307["replication_2"]["n_included_proteins"]),
            "PMC13846432_adni_n": int(j_1384["cohort_n_total"]),
            "PMC13846432_tmt_proteins": int(j_1384["n_tmt_proteins_tested"]),
            "PMC13846432_dx_counts": j_1384["dx_bl_counts"],
        },
        "data_sha256": hashes,
    }
    write_json(RESULTS / "input_audit.json", audit)
    shutil.rmtree(CACHE, ignore_errors=True)
    print(f"DONE. Total profiles={total_profiles}, shared Banner caseids={len(overlap_ids)}, unique donors={unique_donors}.")
    for k, v in c_stats.items():
        print(f"  {k:10s} ({v['region']:3s}): n={v['n_samples']:3d} {v['counts']} | panel={v['n_panel_present']}/{v['n_panel_total']} | missing={v['panel_missing']}")


if __name__ == "__main__":
    main()
