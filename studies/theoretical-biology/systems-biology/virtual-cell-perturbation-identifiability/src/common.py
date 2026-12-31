"""Shared paths, publication styling, finite JSON guards, and linear-algebra helpers."""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
from typing import Any, Dict, Sequence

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
            "svg.hashsalt": "vcell",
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
    return json.loads(Path(path).read_text(encoding="utf-8"))


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def save_fig(fig: plt.Figure, stem: str) -> None:
    FIGS.mkdir(parents=True, exist_ok=True)
    svg = FIGS / f"{stem}.svg"
    fig.savefig(svg, format="svg", metadata={"Date": None})
    # Strip Matplotlib's trailing spaces in multiline SVG paths.
    lines = svg.read_text(encoding="utf-8").splitlines()
    svg.write_text("\n".join(line.rstrip() for line in lines) + "\n", encoding="utf-8")
    fig.savefig(FIGS / f"{stem}.pdf", format="pdf", metadata={"CreationDate": None})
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


def pearson_r_safe(a: Sequence[float], b: Sequence[float]) -> float:
    xa = np.asarray(a, dtype=float)
    xb = np.asarray(b, dtype=float)
    m = np.isfinite(xa) & np.isfinite(xb)
    if int(m.sum()) < 3 or np.std(xa[m]) < 1e-12 or np.std(xb[m]) < 1e-12:
        return 0.0
    r, _ = stats.pearsonr(xa[m], xb[m])
    return float(r) if math.isfinite(float(r)) else 0.0


def marchenko_pastur_edge(sigma2: float, p: int, n: int) -> float:
    """Upper eigenvalue edge of Marchenko-Pastur bulk for n x p matrix (normalized by 1/n)."""
    gamma = float(p) / max(float(n), 1.0)
    return float(sigma2 * (1.0 + math.sqrt(gamma)) ** 2)


def effective_rank_pr(singular_values: np.ndarray) -> float:
    """Participation-ratio effective rank: (sum s_i^2)^2 / sum s_i^4."""
    eigs = np.asarray(singular_values, dtype=float) ** 2
    denom = float(np.sum(eigs ** 2))
    if denom <= 0.0:
        return 0.0
    return float((np.sum(eigs) ** 2) / denom)

def spectral_abscissa(jacobian: np.ndarray) -> float:
    return float(np.linalg.eigvals(jacobian).real.max())


def stable_partner(g1: np.ndarray, direction: np.ndarray, margin: float = 0.1):
    """Keep the original direction. Halve the step until both matrices are stable."""
    first = spectral_abscissa(np.linalg.inv(g1))
    if not first < -margin:
        raise ValueError("Reference Jacobian fails the stability margin")
    for halves in range(32):
        step = 0.45 * 0.5**halves
        g2 = g1 + step * direction
        try:
            j2 = np.linalg.inv(g2)
            second = spectral_abscissa(j2)
        except np.linalg.LinAlgError:
            second = None
        if halves == 0:
            initial = second
        if second is not None and second < -margin:
            distance = float(np.linalg.norm(j2 - np.linalg.inv(g1)))
            if distance < 1e-8:
                raise ValueError("Degenerate gauge pair")
            return g2, j2, dict(alpha_1=first, alpha_2_initial=initial,
                                alpha_2=second, step=step, halvings=halves,
                                jacobian_distance=distance)
    raise ArithmeticError("No distinct stable partner found within 32 steps")
