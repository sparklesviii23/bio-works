"""Shared read-only paths and publication Matplotlib helpers."""

from __future__ import annotations

from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
RESULTS = ROOT / "results"
FIGS = ROOT / "figures"

PROJECT1 = ROOT.parent
F5_ROOT = PROJECT1 / "alzheimer-five-frontiers"
BYPASS_ROOT = PROJECT1 / "alzheimer-theoretical-bypasses"
F5_PDB = F5_ROOT / "data" / "pdb"
BYPASS_PDB = BYPASS_ROOT / "data" / "pdb"
F5_RESULTS = F5_ROOT / "results"
BYPASS_RESULTS = BYPASS_ROOT / "results"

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
        "font.size": 9.2,
        "axes.titlesize": 10.4,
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
