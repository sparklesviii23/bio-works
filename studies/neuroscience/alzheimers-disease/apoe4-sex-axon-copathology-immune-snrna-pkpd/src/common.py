"""Shared paths, read-only loaders, JSON serialization, and plotting helpers."""

from __future__ import annotations

import csv
import json
import math
from pathlib import Path
from typing import Any, Dict

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
PDB_DIR = DATA / "pdb"
CRYOEM_DIR = DATA / "cryoem"
RESULTS = ROOT / "results"
FIGS = ROOT / "figures"
PAPER = ROOT / "paper"
INTERACTIVE = ROOT / "interactive"

BIO_ALZ = Path("/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability")
DLBS_DIR = BIO_ALZ / "mechanism_discovery" / "data" / "dlbs"
ENIGMA_DIR = BIO_ALZ / "mechanism_discovery" / "data" / "enigma"
GEO_BULK_CSV = Path(
    "/Users/vii/Documents/papers/project 1/alzheimer-deep-mechanisms-and-validation/data/geo_human_brain_panel.csv"
)
LOCAL_5O3L = Path(
    "/Users/vii/Documents/papers/project 1/alzheimer-nanoscale-biophysics/data/cryoem_tau/5O3L_3layer.pdb"
)

PALETTE = {
    "navy": "#14213d",
    "teal": "#0f766e",
    "amber": "#d97706",
    "crimson": "#b91c1c",
    "indigo": "#4338ca",
    "slate": "#475569",
    "muted": "#94a3b8",
    "green": "#15803d",
    "violet": "#6d28d9",
    "sky": "#0284c7",
    "bg": "#f8fafc",
}


def setup_mpl() -> None:
    plt.rcParams.update(
        {
            "font.family": "DejaVu Sans",
            "font.size": 8.8,
            "axes.titlesize": 9.8,
            "axes.titleweight": "bold",
            "axes.spines.top": False,
            "axes.spines.right": False,
            "axes.edgecolor": "#cbd5e1",
            "axes.linewidth": 0.8,
            "figure.facecolor": "white",
            "axes.facecolor": "white",
            "savefig.bbox": "tight",
            "savefig.pad_inches": 0.14,
            "legend.frameon": False,
        }
    )


def save_fig(fig: plt.Figure, stem: str) -> None:
    FIGS.mkdir(parents=True, exist_ok=True)
    fig.savefig(FIGS / f"{stem}.svg")
    fig.savefig(FIGS / f"{stem}.pdf")
    plt.close(fig)


def _sanitize(obj: Any) -> Any:
    if isinstance(obj, dict):
        return {str(k): _sanitize(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [_sanitize(v) for v in obj]
    if isinstance(obj, (np.floating, float)):
        val = float(obj)
        if not math.isfinite(val):
            raise ValueError(f"Non-finite float encountered during JSON write: {val}")
        return val
    if isinstance(obj, (np.integer, int)):
        return int(obj)
    if isinstance(obj, (np.bool_, bool)):
        return bool(obj)
    if isinstance(obj, np.ndarray):
        return _sanitize(obj.tolist())
    return obj


def write_json(name: str, payload: Dict[str, Any]) -> Path:
    RESULTS.mkdir(parents=True, exist_ok=True)
    out = RESULTS / name
    clean = _sanitize(payload)
    text = json.dumps(clean, indent=2, allow_nan=False)
    out.write_text(text + "\n")
    return out


def _read_xlsx_sheet(path: Path, sheet_name: str) -> pd.DataFrame:
    import openpyxl

    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    ws = wb[sheet_name]
    rows = list(ws.iter_rows(values_only=True))
    wb.close()
    if len(rows) < 2:
        return pd.DataFrame()
    hdr = [str(c).strip() if c is not None else f"col_{i}" for i, c in enumerate(rows[0])]
    return pd.DataFrame(rows[1:], columns=hdr)


def load_dlbs_panel() -> pd.DataFrame:
    """Load merged real DLBS longitudinal cohort (N=464, 3 waves, Amyloid/Tau/MRI/WMH/Memory)."""
    p_tsv = DLBS_DIR / "participants.tsv"
    if not p_tsv.exists():
        raise FileNotFoundError(f"DLBS participants.tsv not found at {p_tsv}")
    df = pd.read_csv(p_tsv, sep="\t")
    df["sid"] = df["participant_id"].astype(str).str.replace("sub-", "", regex=False).astype(int)

    def _merge_wave(xlsx_name: str, sheet: str, cols: Dict[str, str]) -> None:
        nonlocal df
        sub = _read_xlsx_sheet(DLBS_DIR / xlsx_name, sheet)
        if sub.empty or "S#" not in sub.columns:
            return
        sub = sub.copy()
        sub["sid"] = pd.to_numeric(sub["S#"], errors="coerce")
        sub = sub.dropna(subset=["sid"])
        sub["sid"] = sub["sid"].astype(int)
        keep = ["sid"] + [c for c in cols.keys() if c in sub.columns]
        sub = sub[keep].drop_duplicates(subset=["sid"]).rename(columns=cols)
        for c in cols.values():
            if c in sub.columns:
                sub[c] = pd.to_numeric(sub[c], errors="coerce")
        df = df.merge(sub, on="sid", how="left")

    for w in (1, 2, 3):
        _merge_wave(
            "Template17_Amyloid.xlsx",
            f"Wave{w}",
            {"GlobalSUVR": f"amy_suvr_w{w}", "PrecuneusSUVR": f"amy_prec_w{w}"},
        )
        _merge_wave(
            "Template_Structural_MRI.xlsx",
            f"GlobalVariables-W{w}",
            {
                "LhMeanThick": f"thick_lh_w{w}",
                "RhMeanThick": f"thick_rh_w{w}",
                "WMHypointensitiesVol": f"wmh_vol_w{w}",
                "TotalIntracranialVol": f"tiv_w{w}",
                "CortWMVol": f"wm_vol_w{w}",
                "TotalGMVol": f"gm_vol_w{w}",
            },
        )
        _merge_wave(
            "Construct4_EpisodicMemory.xlsx",
            f"WorkingMemory_W{w}",
            {"DMSTot8": f"dms_w{w}", "SRMTot9": f"srm_w{w}", "OSpanTot6": f"ospan_w{w}"},
        )
        if f"thick_lh_w{w}" in df.columns and f"thick_rh_w{w}" in df.columns:
            df[f"mean_thick_w{w}"] = 0.5 * (df[f"thick_lh_w{w}"] + df[f"thick_rh_w{w}"])
        if f"wmh_vol_w{w}" in df.columns and f"tiv_w{w}" in df.columns:
            df[f"wmh_frac_w{w}"] = df[f"wmh_vol_w{w}"] / df[f"tiv_w{w}"].replace(0, np.nan)

    for w in (2, 3):
        _merge_wave(
            "Template18_Tau.xlsx",
            f"wave{w}",
            {
                "EntorhinalSUVR": f"tau_ec_w{w}",
                "InferiorTemporalSUVR": f"tau_it_w{w}",
                "AmygdalaSUVR": f"tau_amyg_w{w}",
                "HippocampusSUVR": f"tau_hipp_w{w}",
                "ParahippocampalSUVR": f"tau_phc_w{w}",
            },
        )
        if f"tau_ec_w{w}" in df.columns and f"tau_it_w{w}" in df.columns:
            df[f"tau_meta_w{w}"] = df[[f"tau_ec_w{w}", f"tau_it_w{w}", f"tau_amyg_w{w}", f"tau_phc_w{w}"]].mean(axis=1)

    return df


def load_geo_bulk_panel() -> pd.DataFrame:
    """Load verified 414-sample human brain bulk microarray panel (GSE5281 + GSE48350)."""
    return pd.read_csv(GEO_BULK_CSV)


def load_snrnaseq_stats() -> Dict[str, Any]:
    return json.loads((DATA / "gse138852_celltype_stats.json").read_text())


def parse_pdb_atoms(path: Path, first_model_only: bool = True) -> list[dict]:
    atoms = []
    seen_model = False
    with path.open() as fh:
        for line in fh:
            if line.startswith("MODEL"):
                if first_model_only and seen_model:
                    break
                seen_model = True
                continue
            if line.startswith("ENDMDL") and first_model_only:
                break
            if not line.startswith("ATOM"):
                continue
            name = line[12:16].strip()
            alt = line[16].strip()
            if alt not in ("", "A"):
                continue
            resname = line[17:20].strip()
            chain = line[21].strip() or "A"
            resseq = int(line[22:26].strip())
            x = float(line[30:38])
            y = float(line[38:46])
            z = float(line[46:54])
            bfac = float(line[60:66].strip() or 0.0) if len(line) >= 66 else 0.0
            elem = line[76:78].strip() if len(line) >= 78 else name[0]
            atoms.append(
                {
                    "name": name,
                    "resname": resname,
                    "chain": chain,
                    "resseq": resseq,
                    "xyz": np.array([x, y, z], dtype=np.float64),
                    "bfac": bfac,
                    "elem": elem,
                }
            )
    return atoms
