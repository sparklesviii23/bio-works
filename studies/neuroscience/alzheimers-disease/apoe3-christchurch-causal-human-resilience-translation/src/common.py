"""Shared paths, gene panels, legacy-HGNC symbol mapper, JSON purity guards, and stats helpers."""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
from typing import Any, Dict, Iterable, List, Sequence, Tuple

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from scipy import stats

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
RESULTS = ROOT / "results"
FIGS = ROOT / "figures"
PAPER = ROOT / "paper"
INTERACTIVE = ROOT / "interactive"
TISSUE_DATA = ROOT.parent / "amyloid-paradox-identifiability" / "unified_ad_mechanism" / "tissue" / "data"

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

AXES_GENES: Dict[str, List[str]] = {
    "H_A_HSPG_Endolysosomal": [
        "LRP1", "LRP8", "VLDLR", "SDC1", "SDC2", "SDC3", "SDC4", "GPC1",
        "EXT1", "EXT2", "NDST1", "HS6ST1", "HS6ST3", "SULF1", "SULF2",
        "BIN1", "PICALM", "RAB5A", "RAB7A", "VPS35", "VPS29", "CTSD",
    ],
    "H_B_cGAS_STING_IFN": [
        "CGAS", "STING1", "TBK1", "IRF3", "IRF7", "IRF9", "STAT1", "STAT2",
        "ISG15", "IFIT1", "IFIT2", "IFIT3", "IFITM3", "MX1", "OAS1", "OAS2",
        "BST2", "CXCL10", "USP18", "IFIH1", "DDX58", "C3",
    ],
    "H_C_Lipid_OXPHOS_Synapse": [
        "ABCA1", "ABCG1", "PLIN2", "ACSL1", "CLU", "LPL", "GPX4", "NDUFS1",
        "NDUFB8", "NDUFV1", "COX4I1", "COX5A", "UQCRC1", "ATP5F1A", "ATP5F1B",
        "SOD2", "TFAM", "PPARGC1A", "NPTX2", "SYP", "PVALB", "SLC1A2",
    ],
}

COVARIATE_GENES: List[str] = ["RBFOX3", "ENO2", "MAP2", "SNAP25", "GFAP", "AIF1", "MOG", "APOE", "MAPT"]

LEGACY_TO_HGNC: Dict[str, str] = {
    "MB21D1": "CGAS",
    "C6ORF150": "CGAS",
    "TMEM173": "STING1",
    "ATP5A1": "ATP5F1A",
    "ATP5B": "ATP5F1B",
    "PGC1A": "PPARGC1A",
    "EAAT2": "SLC1A2",
    "IBA1": "AIF1",
    "NEUN": "RBFOX3",
    "ADFP": "PLIN2",
    "RIGI": "DDX58",
    "FACL1": "ACSL1",
    "FACL2": "ACSL1",
    "KIAA1462": "JCAD",
}

ALL_PANEL_GENES = sorted({g for gl in AXES_GENES.values() for g in gl} | set(COVARIATE_GENES))


def map_gene_symbol(raw: str) -> str:
    s = str(raw).strip().upper()
    if "///" in s:
        s = s.split("///")[0].strip()
    if ";" in s:
        s = s.split(";")[0].strip()
    return LEGACY_TO_HGNC.get(s, s)


def ensure_dirs() -> None:
    for d in (DATA, RESULTS, FIGS, PAPER, INTERACTIVE):
        d.mkdir(parents=True, exist_ok=True)


def setup_mpl() -> None:
    plt.rcParams.update(
        {
            "font.family": "DejaVu Sans",
            "font.size": 8.4,
            "axes.titlesize": 9.2,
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


def sanitize_json(obj: Any) -> Any:
    if isinstance(obj, (np.bool_, bool)):
        return bool(obj)
    if isinstance(obj, (np.integer, int)):
        return int(obj)
    if isinstance(obj, (np.floating, float)):
        v = float(obj)
        if not math.isfinite(v):
            raise ValueError(f"Non-finite float in JSON: {v}")
        return v
    if isinstance(obj, dict):
        return {str(k): sanitize_json(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [sanitize_json(v) for v in obj]
    if isinstance(obj, np.ndarray):
        return [sanitize_json(v) for v in obj.tolist()]
    if isinstance(obj, Path):
        return str(obj)
    return obj


def write_json(path: Path, payload: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    text = json.dumps(sanitize_json(payload), indent=2, sort_keys=False, allow_nan=False)
    if "NaN" in text or "Infinity" in text:
        raise ValueError(f"Non-finite token in {path}")
    path.write_text(text + "\n", encoding="utf-8")


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def save_fig(fig: plt.Figure, stem: str) -> None:
    FIGS.mkdir(parents=True, exist_ok=True)
    fig.savefig(FIGS / f"{stem}.svg", format="svg")
    fig.savefig(FIGS / f"{stem}.pdf", format="pdf")
    plt.close(fig)


def hedges_g(a: Sequence[float], b: Sequence[float]) -> float:
    """Standardized mean difference (a - b) with small-sample Hedges correction."""
    xa = np.asarray(a, dtype=float)
    xb = np.asarray(b, dtype=float)
    xa, xb = xa[np.isfinite(xa)], xb[np.isfinite(xb)]
    na, nb = len(xa), len(xb)
    if na < 2 or nb < 2:
        return 0.0
    va, vb = float(np.var(xa, ddof=1)), float(np.var(xb, ddof=1))
    sp = math.sqrt(max(((na - 1) * va + (nb - 1) * vb) / max(na + nb - 2, 1), 1e-12))
    d = float((np.mean(xa) - np.mean(xb)) / sp)
    j = 1.0 - 3.0 / max(4.0 * (na + nb - 2) - 1.0, 1.0)
    return d * j


def roc_auc_binary(y_true: Sequence[int], scores: Sequence[float]) -> float:
    yt = np.asarray(y_true, dtype=int)
    sc = np.asarray(scores, dtype=float)
    m = np.isfinite(sc)
    yt, sc = yt[m], sc[m]
    pos, neg = sc[yt == 1], sc[yt == 0]
    if len(pos) == 0 or len(neg) == 0:
        return 0.5
    u, _ = stats.mannwhitneyu(pos, neg, alternative="two-sided")
    return float(u / (len(pos) * len(neg)))


def group_contrast(pos_vals: Sequence[float], neg_vals: Sequence[float]) -> Dict[str, float]:
    xp = np.asarray(pos_vals, dtype=float)
    xn = np.asarray(neg_vals, dtype=float)
    xp, xn = xp[np.isfinite(xp)], xn[np.isfinite(xn)]
    g = hedges_g(xp, xn)
    if len(xp) >= 2 and len(xn) >= 2 and (np.std(xp) > 0 or np.std(xn) > 0):
        t_stat, p_val = stats.ttest_ind(xp, xn, equal_var=False)
        p_val = float(p_val) if math.isfinite(float(p_val)) else 1.0
        t_stat = float(t_stat) if math.isfinite(float(t_stat)) else 0.0
    else:
        t_stat, p_val = 0.0, 1.0
    yt = np.concatenate([np.ones(len(xp), dtype=int), np.zeros(len(xn), dtype=int)])
    sc = np.concatenate([xp, xn])
    auc = roc_auc_binary(yt, sc)
    return {
        "n_pos": int(len(xp)),
        "n_neg": int(len(xn)),
        "mean_pos": float(np.mean(xp)) if len(xp) else 0.0,
        "mean_neg": float(np.mean(xn)) if len(xn) else 0.0,
        "hedges_g": float(g),
        "welch_t": t_stat,
        "welch_p": p_val,
        "auc": float(auc),
    }


def residualize_ols(y: np.ndarray, X: np.ndarray) -> np.ndarray:
    """Return residuals of y regressed on [1, X] (rows with finite y and X)."""
    m = np.isfinite(y) & np.all(np.isfinite(X), axis=1)
    out = np.full_like(y, np.nan, dtype=float)
    if np.sum(m) <= X.shape[1] + 2:
        return out
    A = np.column_stack([np.ones(int(np.sum(m))), X[m]])
    beta, *_ = np.linalg.lstsq(A, y[m], rcond=None)
    out[m] = y[m] - A @ beta
    return out
