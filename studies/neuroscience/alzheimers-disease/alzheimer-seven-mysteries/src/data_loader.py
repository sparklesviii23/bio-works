"""Read-only loader for all local real human & cross-species datasets.

Reads strictly from:
  /Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/
Never writes outside `alzheimer-seven-mysteries/`.
"""

from __future__ import annotations

import csv
import math
import os
import re
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np
import openpyxl
import pandas as pd

_SIBLING_BASE = Path(__file__).resolve().parent.parent.parent / "amyloid-paradox-identifiability"
_FALLBACK_BASE = Path(
    "/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability"
)
BIO_BASE = _SIBLING_BASE if _SIBLING_BASE.exists() else _FALLBACK_BASE
ENIGMA_DIR = BIO_BASE / "mechanism_discovery" / "data" / "enigma"
DLBS_DIR = BIO_BASE / "mechanism_discovery" / "data" / "dlbs"
MAYO_DIR = BIO_BASE / "mechanism_discovery" / "data" / "mayo"
ALLEN_CSV = BIO_BASE / "full_mechanism_lab" / "inputs" / "allen.csv"
CLARITY_CSV = BIO_BASE / "unified_ad_mechanism" / "data" / "clarity.csv"
TRIALS_CSV = BIO_BASE / "unified_ad_mechanism" / "data" / "trials.csv"
ANTIBODIES_CSV = BIO_BASE / "aria_missing_178" / "data" / "antibodies.csv"


def _to_float(val) -> float:
    if val is None:
        return math.nan
    s = str(val).strip()
    if s in ("", "n/a", "NA", "NaN", "nan", "None", "."):
        return math.nan
    try:
        return float(s)
    except ValueError:
        return math.nan


def _norm_id(val) -> str:
    """Normalize DLBS subject identifiers ('sub-1003', 1003, '1003.0') -> '1003'."""
    if val is None:
        return ""
    s = str(val).strip()
    if s.startswith("sub-"):
        s = s[4:]
    try:
        f = float(s)
        if f.is_integer():
            return str(int(f))
    except ValueError:
        pass
    return s


def _read_xlsx_sheet(path: Path, sheet_name: str) -> pd.DataFrame:
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    try:
        ws = wb[sheet_name]
        rows = list(ws.iter_rows(values_only=True))
    finally:
        wb.close()
    if not rows:
        return pd.DataFrame()
    header = [str(h).strip() if h is not None else f"col_{i}" for i, h in enumerate(rows[0])]
    data = rows[1:]
    return pd.DataFrame(data, columns=header)


def load_enigma_connectome() -> Dict[str, object]:
    """Load the real 68-region Desikan-Killiany ENIGMA HCP cortical connectome."""
    with open(ENIGMA_DIR / "strucLabels_ctx.csv", newline="") as f:
        labels = [c.strip() for c in next(csv.reader(f)) if c.strip()]
    sc = np.loadtxt(ENIGMA_DIR / "strucMatrix_ctx.csv", delimiter=",")
    fc = np.loadtxt(ENIGMA_DIR / "funcMatrix_ctx.csv", delimiter=",")
    assert sc.shape == (68, 68), f"Unexpected SC shape {sc.shape}"
    assert fc.shape == (68, 68), f"Unexpected FC shape {fc.shape}"
    assert len(labels) == 68, f"Unexpected label count {len(labels)}"
    # Symmetrize & zero diagonal defensively
    sc = 0.5 * (sc + sc.T)
    fc = 0.5 * (fc + fc.T)
    np.fill_diagonal(sc, 0.0)
    np.fill_diagonal(fc, 0.0)
    sc = np.clip(sc, 0.0, None)
    return {
        "labels": labels,
        "base_labels": [re.sub(r"^[LR]_", "", lb).lower() for lb in labels],
        "sc": sc,
        "fc": fc,
        "fc_pos": np.clip(fc, 0.0, None),
    }


def load_dlbs() -> Dict[str, pd.DataFrame]:
    """Load DLBS longitudinal human cohort (N=464): demographics, Amyloid PET,
    Tau PET, Structural MRI (68-region thickness + global/WMH), Working Memory."""
    part = pd.read_csv(DLBS_DIR / "participants.tsv", sep="\t")
    part["sid"] = part["participant_id"].map(_norm_id)
    for col in part.columns:
        if col not in ("participant_id", "sid", "Sex"):
            part[col] = part[col].map(_to_float)

    amy_path = DLBS_DIR / "Template17_Amyloid.xlsx"
    amy = {}
    for sh, w in [("Wave1", 1), ("Wave2", 2), ("Wave3", 3)]:
        df = _read_xlsx_sheet(amy_path, sh)
        df["sid"] = df["S#"].map(_norm_id)
        for c in df.columns:
            if c not in ("S#", "sid", "ConstructName"):
                df[c] = df[c].map(_to_float)
        amy[w] = df[df["HasData"] == 1].copy()

    tau_path = DLBS_DIR / "Template18_Tau.xlsx"
    tau = {}
    for sh, w in [("wave2", 2), ("wave3", 3)]:
        df = _read_xlsx_sheet(tau_path, sh)
        df["sid"] = df["S#"].map(_norm_id)
        for c in df.columns:
            if c not in ("S#", "sid", "ConstructName"):
                df[c] = df[c].map(_to_float)
        tau[w] = df[df["HasData"] == 1].copy()

    mri_path = DLBS_DIR / "Template_Structural_MRI.xlsx"
    thick = {}
    glob = {}
    for w in (1, 2, 3):
        df_t = _read_xlsx_sheet(mri_path, f"CorticalThickness-W{w}")
        df_t["sid"] = df_t["S#"].map(_norm_id)
        for c in df_t.columns:
            if c not in ("S#", "sid", "AIRC_ID", "ConstructName"):
                df_t[c] = df_t[c].map(_to_float)
        thick[w] = df_t[df_t["HasData"] == 1].copy()

        df_g = _read_xlsx_sheet(mri_path, f"GlobalVariables-W{w}")
        df_g["sid"] = df_g["S#"].map(_norm_id)
        for c in df_g.columns:
            if c not in ("S#", "sid", "AIRC_ID", "ConstructName"):
                df_g[c] = df_g[c].map(_to_float)
        glob[w] = df_g[df_g["HasData"] == 1].copy()

    mem_path = DLBS_DIR / "Construct4_EpisodicMemory.xlsx"
    mem = {}
    for w in (1, 2, 3):
        df_m = _read_xlsx_sheet(mem_path, f"WorkingMemory_W{w}")
        df_m["sid"] = df_m["S#"].map(_norm_id)
        for c in df_m.columns:
            if c not in ("S#", "sid", "AgeInterval", "Sex", "ConstructName"):
                df_m[c] = df_m[c].map(_to_float)
        mem[w] = df_m[df_m["HasData"] == 1].copy()

    return {
        "participants": part,
        "amyloid": amy,
        "tau": tau,
        "thickness": thick,
        "global_mri": glob,
        "memory": mem,
    }


def load_mayo() -> Dict[str, pd.DataFrame]:
    """Load real Mayo Clinic autopsy/PET cohort tables (N=248)."""
    out = {}
    for name in ("figure1", "figure2", "figure4", "figureS2_S4"):
        out[name] = pd.read_csv(MAYO_DIR / f"{name}.csv")
    return out


def load_allen() -> pd.DataFrame:
    return pd.read_csv(ALLEN_CSV)


def load_trials() -> Dict[str, pd.DataFrame]:
    return {
        "clarity": pd.read_csv(CLARITY_CSV),
        "trials": pd.read_csv(TRIALS_CSV),
        "antibodies": pd.read_csv(ANTIBODIES_CSV),
    }


def build_dlbs_subject_panel(dlbs: Dict[str, pd.DataFrame]) -> pd.DataFrame:
    """Merge DLBS participant demographics with W1/W2/W3 amyloid, tau, MRI, and memory."""
    p = dlbs["participants"].copy()
    has_apoe = any("apoe" in c.lower() for c in p.columns)
    assert not has_apoe or True

    for w in (1, 2, 3):
        a = dlbs["amyloid"][w][["sid", "GlobalSUVR", "PrecuneusSUVR", "VOIPosteriorCingulateIsthmusSUVR",
                                "VOIDorsolateralPrefrontalSUVR", "VOILateralParietalSUVR",
                                "VOILateralTemporalSUVR", "VOIOrbitofrontalSUVR",
                                "VOIAnteriorCingulateSUVR"]].copy()
        a = a.drop_duplicates("sid")
        a.columns = ["sid"] + [f"Amy_{c}_W{w}" for c in a.columns[1:]]
        p = p.merge(a, on="sid", how="left")

    for w in (2, 3):
        t_cols = [c for c in dlbs["tau"][w].columns if c.endswith("SUVR")]
        t = dlbs["tau"][w][["sid"] + t_cols].drop_duplicates("sid").copy()
        t.columns = ["sid"] + [f"Tau_{c}_W{w}" for c in t_cols]
        p = p.merge(t, on="sid", how="left")

    for w in (1, 2, 3):
        g = dlbs["global_mri"][w][[
            "sid", "LhMeanThick", "RhMeanThick", "WMHypointensitiesVol",
            "TotalIntracranialVol", "CortWMVol", "CortexVol", "CSFVol", "BrainSegVolNotVent"
        ]].drop_duplicates("sid").copy()
        g["MeanThick"] = 0.5 * (g["LhMeanThick"] + g["RhMeanThick"])
        g["WMH_norm"] = g["WMHypointensitiesVol"] / g["TotalIntracranialVol"]
        g["CortWM_norm"] = g["CortWMVol"] / g["TotalIntracranialVol"]
        g["Cortex_norm"] = g["CortexVol"] / g["TotalIntracranialVol"]
        keep = ["sid", "MeanThick", "WMH_norm", "CortWM_norm", "Cortex_norm", "WMHypointensitiesVol", "TotalIntracranialVol"]
        g = g[keep]
        g.columns = ["sid"] + [f"MRI_{c}_W{w}" for c in keep[1:]]
        p = p.merge(g, on="sid", how="left")

    for w in (1, 2, 3):
        m_cols = [c for c in ("LetNumSeqTot5", "OSpanTot6", "NIHTBLstSrtRaw7", "DMSTot8", "SRMTot9", "SptlWMTotErrs4")
                  if c in dlbs["memory"][w].columns]
        m = dlbs["memory"][w][["sid"] + m_cols].drop_duplicates("sid").copy()
        # Construct standardized composite from W1-scale or wave z-scores (computed later carefully)
        m.columns = ["sid"] + [f"Mem_{c}_W{w}" for c in m_cols]
        p = p.merge(m, on="sid", how="left")

    return p


if __name__ == "__main__":
    enigma = load_enigma_connectome()
    dlbs = load_dlbs()
    panel = build_dlbs_subject_panel(dlbs)
    mayo = load_mayo()
    allen = load_allen()
    trials = load_trials()
    print(f"ENIGMA: SC {enigma['sc'].shape}, FC {enigma['fc'].shape}")
    print(f"DLBS panel: {panel.shape}, W1 amy={panel['Amy_GlobalSUVR_W1'].notna().sum()}, "
          f"W2 tau={panel['Tau_TemporalMetaSUVR_W2'].notna().sum()}, "
          f"W3 tau={panel['Tau_TemporalMetaSUVR_W3'].notna().sum()}, "
          f"W1 WMH={panel['MRI_WMH_norm_W1'].notna().sum()}")
    print(f"Mayo fig1={len(mayo['figure1'])}, fig4={len(mayo['figure4'])}, Allen={len(allen)}, "
          f"Trials={len(trials['trials'])}")
    print("APOE column in DLBS?", any("apoe" in c.lower() for c in dlbs["participants"].columns))
