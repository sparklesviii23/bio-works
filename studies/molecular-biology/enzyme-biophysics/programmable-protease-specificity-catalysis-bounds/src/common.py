"""Shared paths, JSON purity guards, curl downloader, stats helpers, and plotting defaults.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import hashlib
import json
import math
import subprocess
from pathlib import Path
from typing import Any, Dict, Sequence, Tuple

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from scipy import stats
from sklearn.metrics import average_precision_score, brier_score_loss, roc_auc_score

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
CACHE = ROOT / ".cache_raw"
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

AA20 = "ACDEFGHIKLMNPQRSTVWY"
AA_TO_IDX = {a: i for i, a in enumerate(AA20)}

# Kyte-Doolittle hydropathy, net charge at pH 7.4, residue volume (A^3, Zamyatnin), polarity proxy
AA_PROPS: Dict[str, Tuple[float, float, float, float]] = {
    "A": (1.8, 0.0, 88.6, 0.0),
    "C": (2.5, -0.1, 108.5, 0.2),
    "D": (-3.5, -1.0, 111.1, 1.0),
    "E": (-3.5, -1.0, 138.4, 1.0),
    "F": (2.8, 0.0, 189.9, 0.0),
    "G": (-0.4, 0.0, 60.1, 0.1),
    "H": (-3.2, 0.1, 153.2, 0.8),
    "I": (4.5, 0.0, 166.7, 0.0),
    "K": (-3.9, 1.0, 168.6, 1.0),
    "L": (3.8, 0.0, 166.7, 0.0),
    "M": (1.9, 0.0, 162.9, 0.1),
    "N": (-3.5, 0.0, 114.1, 0.9),
    "P": (-1.6, 0.0, 112.7, 0.2),
    "Q": (-3.5, 0.0, 143.8, 0.9),
    "R": (-4.5, 1.0, 173.4, 1.0),
    "S": (-0.8, 0.0, 89.0, 0.7),
    "T": (-0.7, 0.0, 116.1, 0.6),
    "V": (4.2, 0.0, 140.0, 0.0),
    "W": (-0.9, 0.0, 227.8, 0.2),
    "Y": (-1.3, 0.0, 193.6, 0.5),
}

AA3_TO_1: Dict[str, str] = {
    "ALA": "A", "CYS": "C", "ASP": "D", "GLU": "E", "PHE": "F",
    "GLY": "G", "HIS": "H", "ILE": "I", "LYS": "K", "LEU": "L",
    "MET": "M", "ASN": "N", "PRO": "P", "GLN": "Q", "ARG": "R",
    "SER": "S", "THR": "T", "VAL": "V", "TRP": "W", "TYR": "Y",
    "MSE": "M", "CSO": "C", "SEP": "S", "TPO": "T", "PTR": "Y",
    "KCX": "K", "CSD": "C", "CME": "C",
}


def ensure_dirs() -> None:
    for d in (DATA, CACHE, RESULTS, FIGS, PAPER, INTERACTIVE):
        d.mkdir(parents=True, exist_ok=True)


def curl_bytes(url: str, timeout: int = 120) -> bytes:
    res = subprocess.run(
        ["curl", "-fsSL", "-L", "--retry", "3", "--retry-delay", "1", "--max-time", str(timeout), url],
        check=True,
        capture_output=True,
    )
    return res.stdout


def curl_file(url: str, dest: Path, timeout: int = 180) -> Path:
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and dest.stat().st_size > 0:
        return dest
    tmp = dest.with_suffix(dest.suffix + ".part")
    subprocess.run(
        ["curl", "-fsSL", "-L", "--retry", "3", "--retry-delay", "1", "--max-time", str(timeout), "-o", str(tmp), url],
        check=True,
    )
    tmp.rename(dest)
    return dest


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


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


def save_fig(fig: plt.Figure, stem: str) -> None:
    FIGS.mkdir(parents=True, exist_ok=True)
    fig.savefig(FIGS / f"{stem}.svg", format="svg")
    fig.savefig(FIGS / f"{stem}.pdf", format="pdf")
    plt.close(fig)


def binary_metrics(y_true: Sequence[int], y_prob: Sequence[float]) -> Dict[str, float]:
    yt = np.asarray(y_true, dtype=int)
    yp = np.clip(np.asarray(y_prob, dtype=float), 1e-6, 1.0 - 1e-6)
    n = int(len(yt))
    pos = int(np.sum(yt == 1))
    neg = int(np.sum(yt == 0))
    if pos == 0 or neg == 0:
        return {"n": n, "n_pos": pos, "n_neg": neg, "roc_auc": 0.5, "pr_auc": float(pos / max(n, 1)), "brier": float(brier_score_loss(yt, yp)), "cal_slope": 0.0}
    auc = float(roc_auc_score(yt, yp))
    ap = float(average_precision_score(yt, yp))
    br = float(brier_score_loss(yt, yp))
    logit = np.log(yp / (1.0 - yp))
    slope = 0.0
    if np.std(logit) > 1e-8:
        try:
            lr = stats.linregress(logit, yt.astype(float))
            slope = float(lr.slope) if math.isfinite(float(lr.slope)) else 0.0
        except Exception:
            slope = 0.0
    return {
        "n": n,
        "n_pos": pos,
        "n_neg": neg,
        "roc_auc": auc,
        "pr_auc": ap,
        "brier": br,
        "cal_slope": slope,
    }


def bootstrap_auc_ci(y_true: Sequence[int], y_score: Sequence[float], n_boot: int = 1000, seed: int = 2026) -> Tuple[float, float, float]:
    yt = np.asarray(y_true, dtype=int)
    ys = np.asarray(y_score, dtype=float)
    obs = float(roc_auc_score(yt, ys)) if len(np.unique(yt)) == 2 else 0.5
    rng = np.random.default_rng(seed)
    vals = []
    n = len(yt)
    for _ in range(n_boot):
        idx = rng.integers(0, n, size=n)
        if len(np.unique(yt[idx])) < 2:
            continue
        vals.append(float(roc_auc_score(yt[idx], ys[idx])))
    if not vals:
        return obs, obs, obs
    lo, hi = np.percentile(vals, [2.5, 97.5])
    return obs, float(lo), float(hi)
