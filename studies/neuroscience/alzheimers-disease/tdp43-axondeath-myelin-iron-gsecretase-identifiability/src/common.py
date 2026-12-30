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
ELIFE_DIR = DATA / "elife102274"
STRUCT_DIR = DATA / "structures"
RESULTS = ROOT / "results"
FIGS = ROOT / "figures"
PAPER = ROOT / "paper"
INTERACTIVE = ROOT / "interactive"

REPO_AD = ROOT.parent
DLBS_DIR = REPO_AD / "amyloid-paradox-identifiability" / "mechanism_discovery" / "data" / "dlbs"
ENIGMA_DIR = REPO_AD / "amyloid-paradox-identifiability" / "mechanism_discovery" / "data" / "enigma"
STUDY11_DATA = Path(
    "/Users/vii/Documents/papers/project 1/alzheimer-apoe-sex-axon-immune-singlecell-pkpd/data"
)
STUDY9_DATA = Path(
    "/Users/vii/Documents/papers/project 1/alzheimer-deep-mechanisms-and-validation/data"
)
STUDY10_DATA = Path(
    "/Users/vii/Documents/papers/project 1/alzheimer-nanoscale-biophysics/data"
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
            "font.size": 8.6,
            "axes.titlesize": 9.4,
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
            raise ValueError(f"Non-finite float encountered during JSON write: {val}")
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
    clean = _sanitize(payload)
    out.write_text(json.dumps(clean, indent=2, allow_nan=False) + "\n")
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


def load_dlbs_merged() -> pd.DataFrame:
    """Load real DLBS ds004856 longitudinal table (N=464, 3 waves)."""
    df = pd.read_csv(DLBS_DIR / "participants.tsv", sep="\t")
    df["sid"] = df["participant_id"].astype(str).str.replace("sub-", "", regex=False).astype(int)

    def _merge_wave(xlsx_name: str, sheet: str, cols: Dict[str, str]) -> None:
        nonlocal df
        sub = read_xlsx_sheet(DLBS_DIR / xlsx_name, sheet)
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
            {
                "LetNumSeqTot5": f"lns_w{w}",
                "MMSE": f"mmse_w{w}",
                "DMS12SecTot8": f"dms_w{w}",
                "SRMTot9": f"srm_w{w}",
            },
        )
        if f"thick_lh_w{w}" in df.columns and f"thick_rh_w{w}" in df.columns:
            df[f"mean_thick_w{w}"] = 0.5 * (df[f"thick_lh_w{w}"] + df[f"thick_rh_w{w}"])
        if f"wmh_vol_w{w}" in df.columns and f"tiv_w{w}" in df.columns:
            df[f"wmh_frac_w{w}"] = df[f"wmh_vol_w{w}"] / df[f"tiv_w{w}"].replace(0, np.nan)
        if f"wm_vol_w{w}" in df.columns and f"tiv_w{w}" in df.columns:
            df[f"wm_frac_w{w}"] = df[f"wm_vol_w{w}"] / df[f"tiv_w{w}"].replace(0, np.nan)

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
            df[f"tau_meta_w{w}"] = df[
                [f"tau_ec_w{w}", f"tau_it_w{w}", f"tau_amyg_w{w}", f"tau_phc_w{w}"]
            ].mean(axis=1)

    return df


def parse_pdb_ca_sequence(path: Path, chain_id: str | None = None, first_model_only: bool = True) -> List[Dict[str, Any]]:
    aa3to1 = {
        "ALA": "A", "ARG": "R", "ASN": "N", "ASP": "D", "CYS": "C",
        "GLN": "Q", "GLU": "E", "GLY": "G", "HIS": "H", "ILE": "I",
        "LEU": "L", "LYS": "K", "MET": "M", "PHE": "F", "PRO": "P",
        "SER": "S", "THR": "T", "TRP": "W", "TYR": "Y", "VAL": "V",
    }
    rows: List[Dict[str, Any]] = []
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
            if line[12:16].strip() != "CA":
                continue
            alt = line[16].strip()
            if alt not in ("", "A"):
                continue
            ch = line[21].strip() or "A"
            if chain_id is not None and ch != chain_id:
                continue
            resname = line[17:20].strip()
            resseq = int(line[22:26].strip())
            x = float(line[30:38])
            y = float(line[38:46])
            z = float(line[46:54])
            rows.append({
                "chain": ch,
                "resseq": resseq,
                "resname": resname,
                "aa": aa3to1.get(resname, "X"),
                "xyz": [x, y, z],
            })
    return rows


def load_enigma_connectome() -> Dict[str, Any]:
    sc = np.loadtxt(ENIGMA_DIR / "strucMatrix_ctx.csv", delimiter=",")
    fc = np.loadtxt(ENIGMA_DIR / "funcMatrix_ctx.csv", delimiter=",")
    sc_labels = [x.strip() for x in (ENIGMA_DIR / "strucLabels_ctx.csv").read_text().replace("\n", ",").split(",") if x.strip()]
    fc_labels = [x.strip() for x in (ENIGMA_DIR / "funcLabels_ctx.csv").read_text().replace("\n", ",").split(",") if x.strip()]
    return {"sc": sc, "fc": fc, "sc_labels": sc_labels, "fc_labels": fc_labels}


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
    for rank_idx in range(m - 1, -1, -1):
        idx = int(order[rank_idx])
        rank = rank_idx + 1
        q = min(prev, float(pvals[idx]) * m / rank)
        qvals[idx] = q
        prev = q
    return [float(x) for x in qvals]
