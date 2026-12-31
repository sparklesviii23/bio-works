"""Shared paths, JSON purity guards, stats helpers, and plotting utilities for Study 15."""

from __future__ import annotations

import hashlib
import json
import math
import re
from pathlib import Path
from typing import Any, Dict, Iterable, Sequence, Tuple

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
STUDY14_DATA = ROOT.parent / "gsecretase-processivity-onset-clock-gsm-allostery" / "data"

RT_KCAL = 0.00198720425864083 * 310.15  # 37 C (~0.6163 kcal/mol)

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
        val = float(obj)
        if not math.isfinite(val):
            raise ValueError(f"Non-finite float in JSON: {val}")
        return val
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


def finite_pair(x: Iterable[float], y: Iterable[float]) -> Tuple[np.ndarray, np.ndarray]:
    xa = np.asarray(x, dtype=float)
    ya = np.asarray(y, dtype=float)
    m = np.isfinite(xa) & np.isfinite(ya)
    return xa[m], ya[m]


def safe_pearson(x: Sequence[float], y: Sequence[float]) -> Tuple[float, float]:
    xa, ya = finite_pair(x, y)
    if len(xa) < 3 or np.std(xa) == 0 or np.std(ya) == 0:
        return 0.0, 1.0
    r, p = stats.pearsonr(xa, ya)
    return float(r), float(p)


def safe_spearman(x: Sequence[float], y: Sequence[float]) -> Tuple[float, float]:
    xa, ya = finite_pair(x, y)
    if len(xa) < 3 or np.std(xa) == 0 or np.std(ya) == 0:
        return 0.0, 1.0
    r, p = stats.spearmanr(xa, ya)
    return float(r), float(p)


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


def bootstrap_auc_ci(y_true: Sequence[int], scores: Sequence[float], n_boot: int = 2000, seed: int = 1501) -> Dict[str, float]:
    yt = np.asarray(y_true, dtype=int)
    sc = np.asarray(scores, dtype=float)
    m = np.isfinite(sc)
    yt, sc = yt[m], sc[m]
    obs = roc_auc_binary(yt, sc)
    rng = np.random.default_rng(seed)
    pi, ni = np.where(yt == 1)[0], np.where(yt == 0)[0]
    if len(pi) == 0 or len(ni) == 0:
        return {"auc": 0.5, "ci95_low": 0.5, "ci95_high": 0.5}
    vals = [
        roc_auc_binary(yt[np.concatenate([rng.choice(pi, len(pi), True), rng.choice(ni, len(ni), True)])],
                       sc[np.concatenate([rng.choice(pi, len(pi), True), rng.choice(ni, len(ni), True)])])
        for _ in range(n_boot)
    ]
    lo, hi = np.percentile(vals, [2.5, 97.5])
    return {"auc": float(obs), "ci95_low": float(lo), "ci95_high": float(hi)}


def paired_bootstrap_delta_corr(
    y_true: Sequence[float], pred_a: Sequence[float], pred_b: Sequence[float], n_boot: int = 2000, seed: int = 1502
) -> Dict[str, float]:
    """Bootstrap delta Spearman |rho(B)| - |rho(A)|; positive favors B."""
    yt = np.asarray(y_true, dtype=float)
    pa = np.asarray(pred_a, dtype=float)
    pb = np.asarray(pred_b, dtype=float)
    m = np.isfinite(yt) & np.isfinite(pa) & np.isfinite(pb)
    yt, pa, pb = yt[m], pa[m], pb[m]
    obs = abs(safe_spearman(pb, yt)[0]) - abs(safe_spearman(pa, yt)[0])
    rng = np.random.default_rng(seed)
    n = len(yt)
    diffs = np.empty(n_boot, dtype=float)
    for i in range(n_boot):
        idx = rng.integers(0, n, size=n)
        diffs[i] = abs(safe_spearman(pb[idx], yt[idx])[0]) - abs(safe_spearman(pa[idx], yt[idx])[0])
    lo, hi = np.percentile(diffs, [2.5, 97.5])
    p_two = float(2.0 * min(np.mean(diffs <= 0.0), np.mean(diffs >= 0.0)))
    return {"delta_abs_rho_b_minus_a": float(obs), "ci95_low": float(lo), "ci95_high": float(hi), "p_boot": min(1.0, p_two)}


def canonical_variant_key(text: str) -> str:
    s = str(text).strip()
    m = re.match(r"^([A-Z]\d+[A-Z])", s)
    return m.group(1) if m else re.sub(r"\s+", " ", s)
