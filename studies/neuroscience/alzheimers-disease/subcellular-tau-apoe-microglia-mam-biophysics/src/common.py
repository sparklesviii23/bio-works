"""Shared read-only paths and publication Matplotlib helpers."""

from __future__ import annotations

from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
CRYO_DIR = DATA / "cryoem_tau"
RESULTS = ROOT / "results"
FIGS = ROOT / "figures"

PROJECT1 = ROOT.parent
F5_PDB = PROJECT1 / "alzheimer-five-frontiers" / "data" / "pdb"
BYPASS_PDB = PROJECT1 / "alzheimer-theoretical-bypasses" / "data" / "pdb"
GEO_PANEL_CSV = PROJECT1 / "alzheimer-deep-mechanisms-and-validation" / "data" / "geo_human_brain_panel.csv"
PSVUE_CSV = Path("/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/full_mechanism_lab/inputs/Fig5Data_PsVue_changes.csv")

PALETTE = {
    "navy": "#14213d",
    "teal": "#0f766e",
    "amber": "#d97706",
    "crimson": "#b91c1c",
    "indigo": "#4338ca",
    "slate": "#475569",
    "muted": "#94a3b8",
    "green": "#15803d",
    "purple": "#7c3aed",
    "bg": "#f8fafc",
}


def setup_mpl():
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 9.1,
        "axes.titlesize": 10.3,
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
