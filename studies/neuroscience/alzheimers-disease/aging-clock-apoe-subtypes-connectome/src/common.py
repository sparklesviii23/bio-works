"""Shared read-only data loaders and publication Matplotlib styling."""

from __future__ import annotations

import csv
import math
from pathlib import Path
from typing import Dict

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import openpyxl
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
FIGS = ROOT / "figures"
DATA = ROOT / "data"

BIO_ALZ = Path("/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability")
DLBS_DIR = BIO_ALZ / "mechanism_discovery" / "data" / "dlbs"
ENIGMA_DIR = BIO_ALZ / "mechanism_discovery" / "data" / "enigma"
MAYO_DIR = BIO_ALZ / "mechanism_discovery" / "data" / "mayo"
PSVUE_CSV = BIO_ALZ / "full_mechanism_lab" / "inputs" / "Fig5Data_PsVue_changes.csv"
VSME_RESULTS = Path("/Users/vii/Projects/bio/virtual-synapse-mechanism-engine/results")

PALETTE = {
    "navy": "#14213d",
    "teal": "#0f766e",
    "amber": "#d97706",
    "crimson": "#b91c1c",
    "indigo": "#4338ca",
    "slate": "#475569",
    "muted": "#94a3b8",
    "green": "#15803d",
    "bg": "#f8fafc",
}


def setup_mpl():
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 9.3,
        "axes.titlesize": 10.6,
        "axes.titleweight": "bold",
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.edgecolor": "#cbd5e1",
        "figure.facecolor": "white",
        "axes.facecolor": "white",
        "savefig.bbox": "tight",
        "savefig.pad_inches": 0.16,
    })


def save_fig(fig: plt.Figure, stem: str):
    FIGS.mkdir(parents=True, exist_ok=True)
    fig.savefig(FIGS / f"{stem}.svg")
    fig.savefig(FIGS / f"{stem}.pdf")
    plt.close(fig)


def _to_float(v) -> float:
    if v is None:
        return math.nan
    s = str(v).strip()
    if s in ("", "n/a", "NA", "NaN", "nan", "None", "."):
        return math.nan
    try:
        return float(s)
    except ValueError:
        return math.nan


def _norm_id(v) -> str:
    if v is None:
        return ""
    s = str(v).strip()
    if s.startswith("sub-"):
        s = s[4:]
    try:
        f = float(s)
        if f.is_integer():
            return str(int(f))
    except ValueError:
        pass
    return s


def _read_xlsx(path: Path, sheet: str) -> pd.DataFrame:
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    try:
        rows = list(wb[sheet].iter_rows(values_only=True))
    finally:
        wb.close()
    if not rows:
        return pd.DataFrame()
    hdr = [str(h).strip() if h is not None else f"col_{i}" for i, h in enumerate(rows[0])]
    return pd.DataFrame(rows[1:], columns=hdr)


def load_enigma() -> Dict[str, object]:
    with open(ENIGMA_DIR / "strucLabels_ctx.csv", newline="") as f:
        labels = [c.strip() for c in next(csv.reader(f)) if c.strip()]
    sc = np.loadtxt(ENIGMA_DIR / "strucMatrix_ctx.csv", delimiter=",")
    fc = np.loadtxt(ENIGMA_DIR / "funcMatrix_ctx.csv", delimiter=",")
    sc = np.clip(0.5 * (sc + sc.T), 0.0, None)
    fc = 0.5 * (fc + fc.T)
    np.fill_diagonal(sc, 0.0)
    np.fill_diagonal(fc, 0.0)
    return {
        "labels": labels,
        "base_labels": [lb.split("_", 1)[1].lower() for lb in labels],
        "sc": sc,
        "fc": fc,
        "fc_pos": np.clip(fc, 0.0, None),
    }


def load_dlbs_panel() -> pd.DataFrame:
    """Compact merged DLBS W1/W2/W3 participant panel (amyloid, tau, MRI, WMH, memory)."""
    p = pd.read_csv(DLBS_DIR / "participants.tsv", sep="\t")
    p["sid"] = p["participant_id"].map(_norm_id)
    for c in p.columns:
        if c not in ("participant_id", "sid", "Sex"):
            p[c] = p[c].map(_to_float)

    for sh, w in (("Wave1", 1), ("Wave2", 2), ("Wave3", 3)):
        a = _read_xlsx(DLBS_DIR / "Template17_Amyloid.xlsx", sh)
        a["sid"] = a["S#"].map(_norm_id)
        for c in ("HasData", "GlobalSUVR", "PrecuneusSUVR", "VOIPosteriorCingulateIsthmusSUVR"):
            a[c] = a[c].map(_to_float)
        a = a[a["HasData"] == 1][["sid", "GlobalSUVR", "PrecuneusSUVR", "VOIPosteriorCingulateIsthmusSUVR"]].drop_duplicates("sid")
        a.columns = ["sid", f"Amy_Global_W{w}", f"Amy_Prec_W{w}", f"Amy_PCC_W{w}"]
        p = p.merge(a, on="sid", how="left")

    for sh, w in (("wave2", 2), ("wave3", 3)):
        t = _read_xlsx(DLBS_DIR / "Template18_Tau.xlsx", sh)
        t["sid"] = t["S#"].map(_norm_id)
        for c in ("HasData", "GlobalSUVR", "TemporalMetaSUVR", "EntorhinalSUVR", "InferiorTemporalSUVR"):
            t[c] = t[c].map(_to_float)
        t = t[t["HasData"] == 1][["sid", "GlobalSUVR", "TemporalMetaSUVR", "EntorhinalSUVR", "InferiorTemporalSUVR"]].drop_duplicates("sid")
        t.columns = ["sid", f"Tau_Global_W{w}", f"Tau_Meta_W{w}", f"Tau_ERC_W{w}", f"Tau_IT_W{w}"]
        p = p.merge(t, on="sid", how="left")

    for w in (1, 2, 3):
        g = _read_xlsx(DLBS_DIR / "Template_Structural_MRI.xlsx", f"GlobalVariables-W{w}")
        g["sid"] = g["S#"].map(_norm_id)
        cols = ["HasData", "LhMeanThick", "RhMeanThick", "WMHypointensitiesVol",
                "TotalIntracranialVol", "CSFVol", "CortWMVol", "CortexVol"]
        for c in cols:
            g[c] = g[c].map(_to_float)
        g = g[g["HasData"] == 1].drop_duplicates("sid").copy()
        g[f"MRI_Thick_W{w}"] = 0.5 * (g["LhMeanThick"] + g["RhMeanThick"])
        g[f"MRI_WMH_W{w}"] = g["WMHypointensitiesVol"] / g["TotalIntracranialVol"]
        g[f"MRI_CSF_W{w}"] = g["CSFVol"] / g["TotalIntracranialVol"]
        g[f"MRI_CortWM_W{w}"] = g["CortWMVol"] / g["TotalIntracranialVol"]
        g[f"MRI_Cortex_W{w}"] = g["CortexVol"] / g["TotalIntracranialVol"]
        p = p.merge(g[["sid", f"MRI_Thick_W{w}", f"MRI_WMH_W{w}", f"MRI_CSF_W{w}", f"MRI_CortWM_W{w}", f"MRI_Cortex_W{w}"]], on="sid", how="left")

    for w in (1, 2, 3):
        m = _read_xlsx(DLBS_DIR / "Construct4_EpisodicMemory.xlsx", f"WorkingMemory_W{w}")
        m["sid"] = m["S#"].map(_norm_id)
        for c in ("HasData", "LetNumSeqTot5", "SptlWMTotErrs4"):
            m[c] = m[c].map(_to_float)
        m = m[m["HasData"] == 1][["sid", "LetNumSeqTot5", "SptlWMTotErrs4"]].drop_duplicates("sid")
        m.columns = ["sid", f"Mem_LNS_W{w}", f"Mem_SWMErr_W{w}"]
        p = p.merge(m, on="sid", how="left")

    # Apples-to-apples 3-wave working-memory composite anchored to W1 mean/SD
    mu_l = float(np.nanmean(p["Mem_LNS_W1"]))
    sd_l = float(np.nanstd(p["Mem_LNS_W1"], ddof=1))
    mu_e = float(np.nanmean(p["Mem_SWMErr_W1"]))
    sd_e = float(np.nanstd(p["Mem_SWMErr_W1"], ddof=1))
    for w in (1, 2, 3):
        z1 = (p[f"Mem_LNS_W{w}"].to_numpy() - mu_l) / sd_l
        z2 = -(p[f"Mem_SWMErr_W{w}"].to_numpy() - mu_e) / sd_e
        zm = np.vstack([z1, z2])
        ok = np.any(np.isfinite(zm), axis=0)
        comp = np.full(len(p), np.nan)
        comp[ok] = np.nanmean(zm[:, ok], axis=0)
        p[f"MemComp_W{w}"] = comp
    return p


def load_dlbs_thickness_68(wave: int = 1) -> tuple[pd.DataFrame, list[str]]:
    df = _read_xlsx(DLBS_DIR / "Template_Structural_MRI.xlsx", f"CorticalThickness-W{wave}")
    df["sid"] = df["S#"].map(_norm_id)
    thick_cols = [c for c in df.columns if c.endswith("Thick") and (c.startswith("Lh") or c.startswith("Rh"))]
    for c in ["HasData"] + thick_cols:
        df[c] = df[c].map(_to_float)
    df = df[df["HasData"] == 1].drop_duplicates("sid").copy()
    return df[["sid"] + thick_cols], thick_cols
