"""Shared paths, JSON purity guards, statistical helpers, and plotting utilities."""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
from typing import Any, Callable, Dict, Iterable, Sequence, Tuple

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

R_GAS_KCAL = 0.00198720425864083  # kcal / (mol * K)
T_PHYSIO_K = 310.15  # 37 C
RT_KCAL = R_GAS_KCAL * T_PHYSIO_K  # ~0.6163 kcal/mol


def ensure_dirs() -> None:
    for d in (DATA, RESULTS, FIGS, PAPER, INTERACTIVE):
        d.mkdir(parents=True, exist_ok=True)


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


def sanitize_json(obj: Any) -> Any:
    """Recursively convert numpy types and reject NaN/Infinity."""
    if isinstance(obj, (np.bool_, bool)):
        return bool(obj)
    if isinstance(obj, (np.integer, int)):
        return int(obj)
    if isinstance(obj, (np.floating, float)):
        val = float(obj)
        if not math.isfinite(val):
            raise ValueError(f"Non-finite float encountered in JSON serialization: {val}")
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
    clean = sanitize_json(payload)
    text = json.dumps(clean, indent=2, sort_keys=False, allow_nan=False)
    if "NaN" in text or "Infinity" in text:
        raise ValueError(f"Non-finite token found in JSON output: {path}")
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
    mask = np.isfinite(xa) & np.isfinite(ya)
    return xa[mask], ya[mask]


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


def regression_metrics(y_true: Sequence[float], y_pred: Sequence[float], train_mean: float | None = None) -> Dict[str, float]:
    yt, yp = finite_pair(y_true, y_pred)
    err = yp - yt
    mae = float(np.mean(np.abs(err)))
    rmse = float(np.sqrt(np.mean(err ** 2)))
    bias = float(np.mean(err))
    r, rp = safe_pearson(yt, yp)
    rho, rhop = safe_spearman(yt, yp)
    sse = float(np.sum(err ** 2))
    ref = float(np.mean(yt)) if train_mean is None else float(train_mean)
    sst_ref = float(np.sum((yt - ref) ** 2))
    sst_centered = float(np.sum((yt - np.mean(yt)) ** 2))
    r2_oos = float(1.0 - sse / sst_ref) if sst_ref > 0 else 0.0
    r2_centered = float(1.0 - sse / sst_centered) if sst_centered > 0 else 0.0
    return {
        "n": int(len(yt)),
        "mae": mae,
        "rmse": rmse,
        "bias": bias,
        "pearson_r": r,
        "pearson_p": rp,
        "spearman_rho": rho,
        "spearman_p": rhop,
        "r2_vs_ref": r2_oos,
        "r2_centered": r2_centered,
    }


def roc_auc_binary(y_true: Sequence[int], scores: Sequence[float]) -> float:
    """Mann-Whitney U exact ROC-AUC with tie handling."""
    yt = np.asarray(y_true, dtype=int)
    sc = np.asarray(scores, dtype=float)
    mask = np.isfinite(sc)
    yt = yt[mask]
    sc = sc[mask]
    pos = sc[yt == 1]
    neg = sc[yt == 0]
    if len(pos) == 0 or len(neg) == 0:
        return 0.5
    u, _ = stats.mannwhitneyu(pos, neg, alternative="two-sided")
    return float(u / (len(pos) * len(neg)))


def pr_auc_binary(y_true: Sequence[int], scores: Sequence[float]) -> float:
    """Average precision (stepwise PR-AUC) without sklearn."""
    yt = np.asarray(y_true, dtype=int)
    sc = np.asarray(scores, dtype=float)
    mask = np.isfinite(sc)
    yt = yt[mask]
    sc = sc[mask]
    n_pos = int(np.sum(yt == 1))
    if n_pos == 0 or len(yt) == n_pos:
        return 0.0
    order = np.argsort(-sc, kind="mergesort")
    yt_sorted = yt[order]
    tp = np.cumsum(yt_sorted == 1)
    fp = np.cumsum(yt_sorted == 0)
    precision = tp / np.maximum(tp + fp, 1)
    return float(np.sum(precision * (yt_sorted == 1)) / n_pos)


def bootstrap_auc_ci(y_true: Sequence[int], scores: Sequence[float], n_boot: int = 2000, seed: int = 1401) -> Dict[str, float]:
    yt = np.asarray(y_true, dtype=int)
    sc = np.asarray(scores, dtype=float)
    mask = np.isfinite(sc)
    yt = yt[mask]
    sc = sc[mask]
    obs = roc_auc_binary(yt, sc)
    rng = np.random.default_rng(seed)
    pos_idx = np.where(yt == 1)[0]
    neg_idx = np.where(yt == 0)[0]
    vals = []
    for _ in range(n_boot):
        ip = rng.choice(pos_idx, size=len(pos_idx), replace=True)
        ineg = rng.choice(neg_idx, size=len(neg_idx), replace=True)
        idx = np.concatenate([ip, ineg])
        vals.append(roc_auc_binary(yt[idx], sc[idx]))
    lo, hi = np.percentile(vals, [2.5, 97.5])
    return {"auc": float(obs), "ci95_low": float(lo), "ci95_high": float(hi)}


def paired_bootstrap_delta_mae(
    y_true: Sequence[float],
    pred_a: Sequence[float],
    pred_b: Sequence[float],
    n_boot: int = 2000,
    seed: int = 1402,
) -> Dict[str, float]:
    """Bootstrap delta MAE = MAE(A) - MAE(B); positive favors B."""
    yt = np.asarray(y_true, dtype=float)
    ea = np.abs(np.asarray(pred_a, dtype=float) - yt)
    eb = np.abs(np.asarray(pred_b, dtype=float) - yt)
    mask = np.isfinite(ea) & np.isfinite(eb)
    ea, eb = ea[mask], eb[mask]
    diff = ea - eb
    obs = float(np.mean(diff))
    rng = np.random.default_rng(seed)
    n = len(diff)
    boots = np.empty(n_boot, dtype=float)
    for i in range(n_boot):
        idx = rng.integers(0, n, size=n)
        boots[i] = np.mean(diff[idx])
    lo, hi = np.percentile(boots, [2.5, 97.5])
    p_two = float(2.0 * min(np.mean(boots <= 0.0), np.mean(boots >= 0.0)))
    return {
        "delta_mae_a_minus_b": obs,
        "ci95_low": float(lo),
        "ci95_high": float(hi),
        "p_boot_two_sided": min(1.0, p_two),
        "n": int(n),
    }


def paired_bootstrap_delta_auc(
    y_true: Sequence[int],
    score_a: Sequence[float],
    score_b: Sequence[float],
    n_boot: int = 2000,
    seed: int = 1403,
) -> Dict[str, float]:
    """Bootstrap delta AUC = AUC(B) - AUC(A); positive favors B."""
    yt = np.asarray(y_true, dtype=int)
    sa = np.asarray(score_a, dtype=float)
    sb = np.asarray(score_b, dtype=float)
    mask = np.isfinite(sa) & np.isfinite(sb)
    yt, sa, sb = yt[mask], sa[mask], sb[mask]
    obs = roc_auc_binary(yt, sb) - roc_auc_binary(yt, sa)
    rng = np.random.default_rng(seed)
    pos_idx = np.where(yt == 1)[0]
    neg_idx = np.where(yt == 0)[0]
    boots = np.empty(n_boot, dtype=float)
    for i in range(n_boot):
        idx = np.concatenate(
            [
                rng.choice(pos_idx, size=len(pos_idx), replace=True),
                rng.choice(neg_idx, size=len(neg_idx), replace=True),
            ]
        )
        boots[i] = roc_auc_binary(yt[idx], sb[idx]) - roc_auc_binary(yt[idx], sa[idx])
    lo, hi = np.percentile(boots, [2.5, 97.5])
    p_two = float(2.0 * min(np.mean(boots <= 0.0), np.mean(boots >= 0.0)))
    return {
        "delta_auc_b_minus_a": float(obs),
        "ci95_low": float(lo),
        "ci95_high": float(hi),
        "p_boot_two_sided": min(1.0, p_two),
    }


def canonical_variant_key(text: str) -> str:
    """Normalize mutation labels such as 'E120D (A>T)' or 'A79V*' -> 'E120D'."""
    import re

    s = str(text).strip()
    m = re.match(r"^([A-Z]\d+[A-Z])", s)
    if m:
        return m.group(1)
    return re.sub(r"\s+", " ", s)
