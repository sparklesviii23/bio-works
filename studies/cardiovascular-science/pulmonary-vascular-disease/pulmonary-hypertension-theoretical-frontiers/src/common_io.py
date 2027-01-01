"""Shared data loaders, provenance tracking, and plain-English visual styling
for the Pulmonary Hypertension Theoretical & In-Silico Research Laboratory.
"""
from __future__ import annotations
import os

import gzip
import sqlite3
import tarfile
from pathlib import Path
from typing import Dict, List, Optional, Tuple

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

# Read-only upstream roots (NEVER write to these!)
PH_AUDIT = Path(os.environ.get("PH_AUDIT_DIR", str(Path.home() / "Projects/bio/ph-audit")))
GEO_DIR = PH_AUDIT / "cache" / "geo"
CACHE_DIR = PH_AUDIT / "cache"
PH_AUDIT_RES = PH_AUDIT / "results"
FRONTIERS_RES = Path(__file__).resolve().parents[2] / "pulmonary-hypertension-positive-frontiers/results" if (Path(__file__).resolve().parents[2] / "pulmonary-hypertension-positive-frontiers/results").exists() else (Path.home() / "Projects/bio/ph-positive-frontiers/results")
FRONTIERS_STRUCT = Path(os.environ.get("PH_PDB_DIR", str(Path.home() / "Projects/bio/ph-positive-frontiers/structures/atomistic_md")))

# Lab output roots
LAB_ROOT = Path(__file__).resolve().parents[1]
RESULTS_DIR = LAB_ROOT / "results"
FIGURES_DIR = LAB_ROOT / "figures"
FORMAL_DIR = LAB_ROOT / "formal"

RESULTS_DIR.mkdir(parents=True, exist_ok=True)
FIGURES_DIR.mkdir(parents=True, exist_ok=True)
FORMAL_DIR.mkdir(parents=True, exist_ok=True)

# Colorblind-safe high-contrast palette (Okabe-Ito inspired)
PALETTE = {
    "navy": "#1B365D",
    "blue": "#0072B2",
    "sky": "#56B4E9",
    "teal": "#009E73",
    "amber": "#E69F00",
    "orange": "#D55E00",
    "red": "#B22222",
    "purple": "#CC79A7",
    "slate": "#4E5D6C",
    "gray": "#9AA5B1",
    "light": "#F4F6F9",
    "bg": "#FFFFFF",
    "green_soft": "#D9F2E6",
    "red_soft": "#FADBD8",
    "amber_soft": "#FCF3CF",
}


def setup_mpl_style() -> None:
    """Clean, large-font, plain-English-friendly publication styling."""
    plt.rcParams.update({
        "figure.facecolor": "#FFFFFF",
        "axes.facecolor": "#FAFBFD",
        "axes.edgecolor": "#CBD5E1",
        "axes.linewidth": 0.9,
        "axes.grid": True,
        "grid.color": "#E2E8F0",
        "grid.linewidth": 0.7,
        "grid.alpha": 0.85,
        "axes.axisbelow": True,
        "axes.titlesize": 12.5,
        "axes.titleweight": "bold",
        "axes.titlepad": 9,
        "axes.labelsize": 10.5,
        "axes.labelcolor": "#1E293B",
        "xtick.labelsize": 9.5,
        "ytick.labelsize": 9.5,
        "xtick.color": "#334155",
        "ytick.color": "#334155",
        "legend.fontsize": 9.0,
        "legend.frameon": True,
        "legend.facecolor": "#FFFFFF",
        "legend.edgecolor": "#CBD5E1",
        "legend.framealpha": 0.94,
        "font.family": "DejaVu Sans",
        "savefig.dpi": 180,
        "savefig.bbox": "tight",
        "savefig.facecolor": "#FFFFFF",
    })


def style_axes_clean(ax: plt.Axes) -> None:
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)


def save_figure(fig: plt.Figure, filename: str) -> Path:
    out = FIGURES_DIR / filename
    fig.savefig(out, dpi=180, bbox_inches="tight", pad_inches=0.22, facecolor="#FFFFFF")
    plt.close(fig)
    return out


class ProvenanceLog:
    """Records every parameter used in a simulator with explicit source tagging."""

    def __init__(self, wall_name: str):
        self.wall_name = wall_name
        self.rows: List[Dict[str, str]] = []

    def add(self, param: str, value: object, source_type: str, dataset_or_note: str) -> None:
        valid = {"EMPIRICAL", "PHYSICAL_CONST", "MECHANISTIC_SWEEP", "LITERATURE_RANGE", "DERIVED"}
        if source_type not in valid:
            raise ValueError(f"Invalid source_type '{source_type}', expected one of {valid}")
        self.rows.append({
            "wall": self.wall_name,
            "param": param,
            "value": str(value),
            "source_type": source_type,
            "dataset_or_note": dataset_or_note,
        })

    def save(self, filename: str) -> Path:
        out = RESULTS_DIR / filename
        pd.DataFrame(self.rows).to_csv(out, index=False)
        return out


def parse_geo_metadata(gse_id: str) -> Tuple[List[str], Dict[str, List[str]], List[str]]:
    """Parse sample titles, characteristics, and GSM IDs from a GEO series matrix."""
    path = GEO_DIR / f"{gse_id}_series_matrix.txt.gz"
    titles: List[str] = []
    gsms: List[str] = []
    chars: Dict[str, List[str]] = {}
    descs: List[str] = []
    with gzip.open(path, "rt", errors="ignore") as f:
        for line in f:
            if line.startswith("!Sample_title"):
                titles = [x.strip('"') for x in line.rstrip("\n").split("\t")[1:]]
            elif line.startswith("!Sample_geo_accession"):
                gsms = [x.strip('"') for x in line.rstrip("\n").split("\t")[1:]]
            elif line.startswith("!Sample_description"):
                vals = [x.strip('"') for x in line.rstrip("\n").split("\t")[1:]]
                if not descs:
                    descs = vals
            elif line.startswith("!Sample_characteristics_ch1"):
                vals = [x.strip('"') for x in line.rstrip("\n").split("\t")[1:]]
                key = vals[0].split(":", 1)[0].strip() if vals and ":" in vals[0] else f"char_{len(chars)}"
                idx = 1
                base = key
                while key in chars:
                    idx += 1
                    key = f"{base}_{idx}"
                chars[key] = [v.split(":", 1)[1].strip() if ":" in v else v for v in vals]
            elif line.startswith("!series_matrix_table_begin"):
                break
    if descs:
        chars["_description"] = descs
    return titles, chars, gsms


def load_geo_expression(gse_id: str) -> pd.DataFrame:
    """Load expression matrix inside a GEO series matrix file."""
    path = GEO_DIR / f"{gse_id}_series_matrix.txt.gz"
    rows = []
    header = None
    in_tbl = False
    with gzip.open(path, "rt", errors="ignore") as f:
        for line in f:
            if line.startswith("!series_matrix_table_begin"):
                in_tbl = True
                header = [x.strip('"') for x in f.readline().rstrip("\n").split("\t")]
                continue
            if in_tbl:
                if line.startswith("!series_matrix_table_end"):
                    break
                parts = line.rstrip("\n").split("\t")
                rows.append(parts)
    df = pd.DataFrame(rows, columns=header)
    id_col = df.columns[0]
    df[id_col] = df[id_col].astype(str).str.strip('"')
    df = df.set_index(id_col)
    for c in df.columns:
        df[c] = pd.to_numeric(df[c], errors="coerce")
    return df


def load_gpl_symbol_map(gpl_id: str) -> Dict[str, str]:
    """Parse probe ID -> primary HGNC gene symbol from GPL*.annot.gz."""
    path = GEO_DIR / f"{gpl_id}.annot.gz"
    mapping: Dict[str, str] = {}
    with gzip.open(path, "rt", errors="ignore") as f:
        in_tbl = False
        id_idx = sym_idx = -1
        for line in f:
            if line.startswith("!platform_table_begin"):
                in_tbl = True
                hdr = line.rstrip("\n").split("\t")
                hdr = f.readline().rstrip("\n").split("\t")
                id_idx = hdr.index("ID")
                for cand in ["Gene symbol", "Gene Symbol", "gene_assignment"]:
                    if cand in hdr:
                        sym_idx = hdr.index(cand)
                        break
                continue
            if in_tbl:
                if line.startswith("!platform_table_end"):
                    break
                parts = line.rstrip("\n").split("\t")
                if len(parts) <= max(id_idx, sym_idx):
                    continue
                pid = parts[id_idx].strip()
                raw = parts[sym_idx].strip()
                if not raw or raw == "---":
                    continue
                sym = raw.split("///")[0].strip().upper()
                if sym:
                    mapping[pid] = sym
    return mapping


def ensg_to_symbol_map() -> Dict[str, str]:
    """Build Ensembl gene ID -> HGNC symbol map from cached org.Hs.eg.db.sqlite."""
    db_path = CACHE_DIR / "org.Hs.eg.db.sqlite"
    con = sqlite3.connect(str(db_path))
    rows = con.execute(
        "SELECT e.ensembl_id, g.symbol FROM ensembl e "
        "JOIN gene_info g ON e._id = g._id"
    ).fetchall()
    con.close()
    return {str(k).split(".")[0]: str(v).upper() for k, v in rows if k and v}


def load_gse256539_microdissected() -> Tuple[pd.DataFrame, pd.DataFrame]:
    """Load real human GeoMx WTA microdissected PAH vascular lesion data (n=220 ROIs).
    Uses the series matrix directly (already normalized & HGNC-symbol-indexed!).
    Returns (expr_by_gene, sample_meta) aligned by GSM ID.
    """
    titles, chars, gsms = parse_geo_metadata("GSE256539")
    regions = []
    donors = []
    for t in titles:
        parts = t.split("-")
        if t.startswith("IPAH-Plx"):
            regions.append("IPAH_Plexiform")
        elif t.startswith("IPAH-Oblit"):
            regions.append("IPAH_Obliterative")
        elif t.startswith("IPAH-Intima+Media"):
            regions.append("IPAH_IntimaMedia")
        elif t.startswith("IPAH-Adventitia"):
            regions.append("IPAH_Adventitia")
        elif t.startswith("Control-Intima+Media"):
            regions.append("Control_IntimaMedia")
        elif t.startswith("Control-Adventitia"):
            regions.append("Control_Adventitia")
        else:
            regions.append("Lymph_Other")
        donors.append(parts[2] if len(parts) > 2 else "unknown")

    expr = load_geo_expression("GSE256539")
    expr.index = pd.Index([str(g).strip().upper() for g in expr.index])
    expr = expr.groupby(level=0).mean()

    meta = pd.DataFrame({
        "gsm": gsms,
        "title": titles,
        "region": regions,
        "donor": donors,
        "batch": chars.get("batch", [""] * len(titles)),
    })
    meta = meta.set_index("gsm").reindex(expr.columns).reset_index()
    return expr, meta


def load_gse236251_ph_lhd() -> Tuple[pd.DataFrame, pd.DataFrame]:
    """Load real human pulmonary artery RNA-seq from PH-LHD patients (n=28)."""
    titles, chars, gsms = parse_geo_metadata("GSE236251")
    frames = []
    with tarfile.open(GEO_DIR / "GSE236251_RAW.tar") as tf:
        for m in sorted(tf.getmembers(), key=lambda x: x.name):
            if not m.name.endswith(".txt.gz"):
                continue
            gsm = m.name.split("_")[0]
            with gzip.open(tf.extractfile(m), "rt", errors="ignore") as fh:
                df = pd.read_csv(fh, sep="\t")
                # Pick gene id column and count column robustly
                val_col = df.columns[-1]
                id_col = df.columns[0]
                s = pd.to_numeric(df[val_col], errors="coerce").fillna(0.0)
                s.index = df[id_col].astype(str)
                s.name = gsm
                frames.append(s)
    mat = pd.concat(frames, axis=1).fillna(0.0)
    col_sums = mat.sum(axis=0).replace(0, np.nan)
    log_cpm = np.log2(mat.div(col_sums, axis=1) * 1e6 + 1.0)
    meta = pd.DataFrame({"gsm": gsms, "title": titles})
    for k, v in chars.items():
        if not k.startswith("_") and len(v) == len(gsms):
            meta[k] = v
    meta = meta.set_index("gsm").reindex(log_cpm.columns).reset_index()
    return log_cpm, meta


def load_aspire_patients() -> Tuple[pd.DataFrame, pd.DataFrame]:
    """Return patient-level baseline-summarized ASPIRE train & locked test cohorts."""
    tr = pd.read_csv(GEO_DIR / "public_aspire_train.csv")
    te = pd.read_csv(GEO_DIR / "public_aspire_test.csv")

    def summarize(df: pd.DataFrame) -> pd.DataFrame:
        df = df.sort_values(["id", "time"])
        first = df.groupby("id", as_index=False).first()
        n_visits = df.groupby("id")["time"].count().rename("n_visits")
        return first.merge(n_visits, on="id")

    return summarize(tr), summarize(te)


def load_cmr_cohort() -> pd.DataFrame:
    return pd.read_excel(GEO_DIR / "public_cmr.xlsx", engine="openpyxl")


def load_trial_aes() -> pd.DataFrame:
    return pd.read_csv(FRONTIERS_RES / "w5_3b_clinical_trials_posted_key_aes.csv")


def zscore_axis(mat: pd.DataFrame, genes: List[str]) -> pd.Series:
    """Compute mean z-score across available genes in mat (genes x samples)."""
    present = [g for g in genes if g in mat.index]
    if not present:
        return pd.Series(0.0, index=mat.columns)
    sub = mat.loc[present].astype(float)
    std = sub.std(axis=1).replace(0, np.nan)
    z = sub.sub(sub.mean(axis=1), axis=0).div(std, axis=0).fillna(0.0)
    return z.mean(axis=0)


def log2fc_series(mat: pd.DataFrame, mask_a: np.ndarray, mask_b: np.ndarray, genes: List[str]) -> pd.DataFrame:
    """Welch t-test & mean log2-difference (A - B) for selected genes."""
    from scipy import stats

    rows = []
    for g in genes:
        if g not in mat.index:
            continue
        a = mat.loc[g].values[mask_a].astype(float)
        b = mat.loc[g].values[mask_b].astype(float)
        a = a[np.isfinite(a)]
        b = b[np.isfinite(b)]
        if len(a) < 2 or len(b) < 2:
            continue
        t_stat, p_val = stats.ttest_ind(a, b, equal_var=False)
        rows.append({
            "gene": g,
            "mean_a": float(np.mean(a)),
            "mean_b": float(np.mean(b)),
            "diff": float(np.mean(a) - np.mean(b)),
            "t_stat": float(t_stat),
            "p_val": float(p_val),
            "n_a": len(a),
            "n_b": len(b),
        })
    return pd.DataFrame(rows)
