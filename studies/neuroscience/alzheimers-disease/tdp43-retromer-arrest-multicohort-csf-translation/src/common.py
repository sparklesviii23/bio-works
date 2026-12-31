"""Shared paths, gene panels, legacy-HGNC mapper, JSON purity guards, and stats helpers."""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
from typing import Any, Dict, List, Sequence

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

TDP43_CORE_GENES: List[str] = [
    "STMN2", "UNC13A", "KALRN", "PFKP", "ELAVL3", "CELF5",
    "KCNQ2", "CAMK2B", "AARS1", "AGRN", "CYFIP2", "EPB41L4A",
    "RAP1GAP", "ATXN1", "RANBP1", "HDGFL2", "ACTL6B", "UNC13B",
]

RETROMER_APA_GENES: List[str] = [
    "VPS35", "VPS29", "VPS26B", "VPS26A", "SNX1", "SNX2",
    "SNX27", "SORT1", "CTSD", "ELK1", "SFPQ", "TMEM106B",
]

COVARIATE_GENES: List[str] = [
    "RBFOX3", "ENO2", "MAP2", "SNAP25", "SYP",
    "GFAP", "AIF1", "MOG", "TARDBP", "MAPT", "APP",
]

NEURONAL_COVS: List[str] = ["RBFOX3", "ENO2", "MAP2", "SNAP25", "SYP"]

CSF_BRIDGE_GENES: List[str] = [
    "NPTX2", "NPTX1", "NPTXR", "VGF", "SCG2", "PCSK1N", "CHGB",
    "CTSB", "CTSL", "LAMP1", "LAMP2", "GRN", "GAP43", "SYT1",
    "NRGN", "YWHAG", "NEFL",
]

ALL_PANEL_GENES: List[str] = sorted(
    set(TDP43_CORE_GENES) | set(RETROMER_APA_GENES) | set(COVARIATE_GENES) | set(CSF_BRIDGE_GENES)
)

LEGACY_TO_HGNC: Dict[str, str] = {
    "AARS": "AARS1",
    "HRP2": "HDGFL2",
    "C19ORF51": "HDGFL2",
    "HDGFRP2": "HDGFL2",
    "BAF53B": "ACTL6B",
    "KIAA1462": "JCAD",
    "NEUN": "RBFOX3",
    "IBA1": "AIF1",
    "VPS26": "VPS26A",
    "KIAA1032": "UNC13A",
    "KIAA0769": "ELAVL3",
    "SCG10": "STMN2",
    "MEM2": "VPS35",
    "HUVEC": "VPS29",
    "PEP8": "VPS29",
    "TDP43": "TARDBP",
    "TDP-43": "TARDBP",
    "NPTX-2": "NPTX2",
    "NP2": "NPTX2",
    "NARP": "NPTX2",
    "C19ORF10": "MYDGF",
    "KIAA0665": "TMEM106B",
    "FLJ11273": "TMEM106B",
    "KIAA1631": "SNX27",
    "MRT1": "SNX27",
    "ATXN-1": "ATXN1",
    "SCA1": "ATXN1",
    "FLJ10504": "EPB41L4A",
    "NBL4": "EPB41L4A",
    "KALIRIN": "KALRN",
    "DUET": "KALRN",
    "PFK-P": "PFKP",
    "PFK1": "PFKP",
    "HUC": "ELAVL3",
    "BRUNOL5": "CELF5",
    "KIAA0858": "UNC13B",
    "MUNC13-2": "UNC13B",
    "MUNC13-1": "UNC13A",
}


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
    m = np.isfinite(y) & np.all(np.isfinite(X), axis=1)
    out = np.full_like(y, np.nan, dtype=float)
    if int(np.sum(m)) <= X.shape[1] + 2:
        return out
    A = np.column_stack([np.ones(int(np.sum(m))), X[m]])
    beta, *_ = np.linalg.lstsq(A, y[m], rcond=None)
    out[m] = y[m] - A @ beta
    return out


def parse_braak_num(val: Any) -> float:
    if val is None:
        return float("nan")
    s = str(val).strip().upper()
    if s in ("", "NA", "NAN", "NONE", "NULL"):
        return float("nan")
    roman = {"0": 0.0, "I": 1.0, "II": 2.0, "III": 3.0, "IV": 4.0, "V": 5.0, "VI": 6.0}
    if s in roman:
        return roman[s]
    try:
        return float(s)
    except ValueError:
        return float("nan")
