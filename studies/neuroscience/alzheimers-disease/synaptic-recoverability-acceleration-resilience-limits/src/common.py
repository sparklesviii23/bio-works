"""Shared paths, read-only loaders, JSON purity guards, and plotting utilities."""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
from typing import Any, Dict, List

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
RESULTS = ROOT / "results"
FIGS = ROOT / "figures"
PAPER = ROOT / "paper"
INTERACTIVE = ROOT / "interactive"

REPO_AD = ROOT.parent
DLBS_DIR = REPO_AD / "amyloid-paradox-identifiability" / "mechanism_discovery" / "data" / "dlbs"
TISSUE_DATA = REPO_AD / "amyloid-paradox-identifiability" / "unified_ad_mechanism" / "tissue" / "data"
FULL_INPUTS = REPO_AD / "amyloid-paradox-identifiability" / "full_mechanism_lab" / "inputs"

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
}


def setup_mpl() -> None:
    plt.rcParams.update(
        {
            "font.family": "DejaVu Sans",
            "font.size": 8.5,
            "axes.titlesize": 9.3,
            "axes.titleweight": "bold",
            "axes.spines.top": False,
            "axes.spines.right": False,
            "axes.edgecolor": "#cbd5e1",
            "axes.linewidth": 0.8,
            "figure.facecolor": "white",
            "axes.facecolor": "white",
            "savefig.bbox": "tight",
            "savefig.pad_inches": 0.16,
            "legend.frameon": False,
        }
    )


def save_fig(fig: plt.Figure, stem: str) -> None:
    FIGS.mkdir(parents=True, exist_ok=True)
    fig.savefig(FIGS / f"{stem}.svg")
    fig.savefig(FIGS / f"{stem}.pdf")
    plt.close(fig)


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def _sanitize(obj: Any) -> Any:
    if isinstance(obj, dict):
        return {str(k): _sanitize(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [_sanitize(v) for v in obj]
    if isinstance(obj, (np.floating, float)):
        val = float(obj)
        if not math.isfinite(val):
            raise ValueError(f"Non-finite float encountered: {val}")
        return val
    if isinstance(obj, (np.bool_, bool)):
        return bool(obj)
    if isinstance(obj, (np.integer, int)):
        return int(obj)
    if isinstance(obj, np.ndarray):
        return _sanitize(obj.tolist())
    return obj


def write_json(name: str, payload: Dict[str, Any]) -> Path:
    RESULTS.mkdir(parents=True, exist_ok=True)
    out = RESULTS / name
    out.write_text(json.dumps(_sanitize(payload), indent=2, allow_nan=False) + "\n")
    return out


def read_json(name: str) -> Dict[str, Any]:
    return json.loads((RESULTS / name).read_text())


def read_xlsx_sheet(path: Path, sheet_name: str) -> pd.DataFrame:
    import openpyxl

    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    ws = wb[sheet_name]
    rows = list(ws.iter_rows(values_only=True))
    wb.close()
    if len(rows) < 2:
        return pd.DataFrame()
    hdr = [str(c).strip() if c is not None else f"col_{i}" for i, c in enumerate(rows[0])]
    return pd.DataFrame(rows[1:], columns=hdr)


def load_dlbs_longitudinal() -> pd.DataFrame:
    df = pd.read_csv(DLBS_DIR / "participants.tsv", sep="\t")
    df["sid"] = df["participant_id"].astype(str).str.replace("sub-", "", regex=False).astype(int)
    for col in ("AgeMRI_W1", "AgeMRI_W2", "AgeMRI_W3", "AgeCog_W1", "AgeCog_W2", "AgeCog_W3",
                "MRIW1toW2", "MRIW2toW3", "CogW1toW2", "CogW2toW3", "MMSE_W1", "MMSE_W2", "MMSE_W3"):
        if col in df.columns:
            df[col] = pd.to_numeric(df[col], errors="coerce")

    def _merge(xlsx_name: str, sheet: str, cols: Dict[str, str]) -> None:
        nonlocal df
        sub = read_xlsx_sheet(DLBS_DIR / xlsx_name, sheet)
        if sub.empty or "S#" not in sub.columns:
            return
        sub = sub.copy()
        sub["sid"] = pd.to_numeric(sub["S#"], errors="coerce")
        sub = sub.dropna(subset=["sid"])
        sub["sid"] = sub["sid"].astype(int)
        keep = ["sid"] + [c for c in cols if c in sub.columns]
        sub = sub[keep].drop_duplicates(subset=["sid"]).rename(columns=cols)
        for v in cols.values():
            if v in sub.columns:
                sub[v] = pd.to_numeric(sub[v], errors="coerce")
        df = df.merge(sub, on="sid", how="left")

    for w in (1, 2, 3):
        _merge("Template17_Amyloid.xlsx", f"Wave{w}", {"GlobalSUVR": f"amy_suvr_w{w}"})
        _merge(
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
        _merge(
            "Construct4_EpisodicMemory.xlsx",
            f"WorkingMemory_W{w}",
            {"LetNumSeqTot5": f"lns_w{w}", "MMSE": f"mmse_xlsx_w{w}"},
        )
        if f"thick_lh_w{w}" in df.columns and f"thick_rh_w{w}" in df.columns:
            df[f"mean_thick_w{w}"] = 0.5 * (df[f"thick_lh_w{w}"] + df[f"thick_rh_w{w}"])
        if f"wmh_vol_w{w}" in df.columns and f"tiv_w{w}" in df.columns:
            df[f"wmh_frac_w{w}"] = df[f"wmh_vol_w{w}"] / df[f"tiv_w{w}"].replace(0, np.nan)
        if f"wm_vol_w{w}" in df.columns and f"tiv_w{w}" in df.columns:
            df[f"brain_frac_w{w}"] = (df[f"gm_vol_w{w}"] + df[f"wm_vol_w{w}"]) / df[f"tiv_w{w}"].replace(0, np.nan)

    for w in (2, 3):
        _merge(
            "Template18_Tau.xlsx",
            f"wave{w}",
            {"EntorhinalSUVR": f"tau_ec_w{w}", "InferiorTemporalSUVR": f"tau_it_w{w}"},
        )
    return df


def cohens_d(a: np.ndarray, b: np.ndarray) -> float:
    a = np.asarray(a, dtype=float)
    b = np.asarray(b, dtype=float)
    a = a[np.isfinite(a)]
    b = b[np.isfinite(b)]
    if len(a) < 2 or len(b) < 2:
        return 0.0
    v1 = float(np.var(a, ddof=1))
    v2 = float(np.var(b, ddof=1))
    sp = math.sqrt(0.5 * (v1 + v2))
    return float((a.mean() - b.mean()) / sp) if sp > 1e-12 else 0.0


def benjamini_hochberg(pvals: List[float]) -> List[float]:
    m = len(pvals)
    if m == 0:
        return []
    order = np.argsort(pvals)
    qvals = np.empty(m, dtype=float)
    prev = 1.0
    for ridx in range(m - 1, -1, -1):
        idx = int(order[ridx])
        q = min(prev, float(pvals[idx]) * m / (ridx + 1))
        qvals[idx] = q
        prev = q
    return [float(x) for x in qvals]
