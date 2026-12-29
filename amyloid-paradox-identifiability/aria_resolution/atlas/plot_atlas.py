"""Generate human vascular transcript figure as editable vector PDF and companion PNG."""

from matplotlib import use

use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.colors import LinearSegmentedColormap, PowerNorm

from markers import FIGURES, INFER, OBS, TARGETS

INK = "#132E40"
SUB = "#476174"
TEAL = "#04736F"
BLUE = "#2C5D97"
CORAL = "#AC491E"
RULE = "#D6E4E8"
CM = LinearSegmentedColormap.from_list(
    "teal", ["#F0F6F7", "#C1E5E0", "#72BFB4", "#2D918E", "#11636E", "#143A55"]
)


def draw(aggregates, summary):
    plt.rcParams.update(
        {
            "font.family": "DejaVu Sans",
            "font.size": 10,
            "axes.labelcolor": INK,
            "text.color": INK,
            "axes.edgecolor": RULE,
            "axes.spines.top": False,
            "axes.spines.left": False,
            "axes.spines.right": False,
            "xtick.color": SUB,
            "ytick.color": SUB,
            "xtick.major.size": 0,
            "ytick.major.size": 0,
            "axes.axisbelow": True,
            "pdf.fonttype": 42,
            "axes.labelpad": 6,
            "axes.grid": False,
        }
    )
    fig = plt.figure(figsize=(13.2, 8.35), facecolor="white")
    fig.text(
        0.037,
        0.955,
        "HUMAN HIPPOCAMPUS    /    VINE-seq      " + OBS,
        fontsize=9.0,
        weight="bold",
        color=TEAL,
    )
    fig.text(
        0.037,
        0.902,
        "Where are the receptor and complement transcripts?",
        fontsize=20.8,
        weight="bold",
    )
    fig.text(
        0.037,
        0.862,
        "Each tile gives the mean percentage of nuclei with detectable RNA. Each donor has equal weight within a row.",
        fontsize=11.2,
        color=SUB,
    )
    ref = {
        (r["group"], r["gene"]): r
        for r in summary
        if r["rule"] == "reference" and r["region"] == "HPC"
    }
    groups = [
        "arterial_EC",
        "arteriole_like_EC",
        "capillary_EC",
        "venous_EC",
        "PVM_like",
        "microglia_like",
        "astrocyte_like",
    ]
    labels = [
        "Arterial EC",
        "Arteriole-like subset",
        "Capillary EC",
        "Venous EC",
        "PVM-like",
        "Microglia-like",
        "Astrocyte-like",
    ]
    ax = fig.add_axes([0.214, 0.473, 0.741, 0.293])
    h = np.array([[ref[g, k]["mean_pct_detected"] for k in TARGETS] for g in groups])
    norm = PowerNorm(gamma=0.45, vmin=0, vmax=80)
    ax.imshow(h, aspect="auto", norm=norm, cmap=CM, interpolation="none")
    ax.tick_params(axis="x", labeltop=True, labelbottom=False, pad=7, labelsize=9.5)
    ax.set_xticks(range(len(TARGETS)), TARGETS)
    ax.set_yticks(range(len(groups)), labels, fontsize=10)
    ax.tick_params(axis="y", pad=43)
    ax.spines["bottom"].set_visible(False)
    for i, g in enumerate(groups):
        ax.text(
            -0.032,
            1 - (i + 0.5) / len(groups),
            str(ref[g, TARGETS[0]]["n_donors"]),
            transform=ax.transAxes,
            ha="center",
            va="center",
            fontsize=9.4,
            color=SUB,
        )
        for j, k in enumerate(TARGETS):
            v = h[i, j]
            label = "0" if v == 0 else "<0.1" if v < 0.1 else f"{v:.1f}"
            ax.text(
                j,
                i,
                label,
                ha="center",
                va="center",
                color="white" if norm(v) >= 0.595 else INK,
                fontsize=9.4,
                weight="bold" if v >= 20 else "normal",
            )
    ax.text(
        -0.032,
        1.055,
        "n",
        fontsize=9.5,
        ha="center",
        va="center",
        color=SUB,
        transform=ax.transAxes,
    )
    for i in np.arange(0.5, len(groups) - 1, 1):
        ax.axhline(i, color="white", lw=2.3 if i in (3.5, 5.5) else 0.9)
    for i in np.arange(0.5, len(TARGETS) - 1, 1):
        ax.axvline(i, color="white", lw=2.2 if i in (2.5, 5.5, 9.5) else 0.9)
    fig.text(
        0.037,
        0.435,
        "EC = endothelial cell.  PVM = perivascular macrophage.  n = donors with at least five qualifying nuclei.  Zero means no detected counts.",
        color=SUB,
        fontsize=9.5,
    )
    specs = [
        (
            "TFRC",
            ["arterial_EC", "capillary_EC"],
            ["Arterial EC", "Capillary EC"],
            "TFRC",
            [BLUE, TEAL],
        ),
        (
            "any_FCGR",
            ["arterial_EC", "PVM_like", "microglia_like"],
            ["Arterial EC", "PVM-like", "Microglia-like"],
            "Any of three Fc receptors",
            [BLUE, CORAL, TEAL],
        ),
        (
            "any_C1Q",
            ["arterial_EC", "PVM_like", "microglia_like"],
            ["Arterial EC", "PVM-like", "Microglia-like"],
            "Any of three C1q chains",
            [BLUE, CORAL, TEAL],
        ),
    ]
    for i, (gene, groups1, labels1, title, colors) in enumerate(specs):
        ax = fig.add_axes([0.068 + i * 0.317, 0.167, 0.252, 0.175])
        points = [
            {
                r["sample"]: r["pct_detected"]
                for r in aggregates
                if r["region"] == "HPC" and r["group"] == g and r["gene"] == gene
            }
            for g in groups1
        ]
        ids = sorted(set.intersection(*[set(p) for p in points]))
        pct = np.array([[p[id_] for p in points] for id_ in ids])
        ax.set_title(
            title + "   ·   " + str(len(ids)) + " donors",
            loc="left",
            weight="bold",
            fontsize=11,
            pad=10,
        )
        xs = np.arange(len(points))
        ax.plot(xs, pct.T, color="#9CB2BB", lw=0.8, alpha=0.72, zorder=1, marker="o", ms=2.5)
        ax.plot(xs, pct.mean(0), color=INK, lw=2.2, zorder=2)
        ax.scatter(xs, pct.mean(0), s=54, c=colors, edgecolor="white", lw=0.85, zorder=3)
        ax.set_xticks(xs, labels1, fontsize=9.2)
        ax.set_ylim(-3, 83)
        ax.set_yticks(range(0, 81, 20), [str(n) + "%" for n in range(0, 81, 20)], fontsize=8.5)
        ax.set_xlim(-0.35, len(points) - 0.65)
        ax.grid(axis="y", color=RULE, lw=0.7)
    fig.text(
        0.037,
        0.097,
        "Thin lines connect measurements from the same donor. The dark line shows their mean. The paired comparisons use complete groups only.",
        fontsize=9.6,
        color=SUB,
    )
    fig.text(
        0.037,
        0.061,
        INFER
        + "  Marker-defined subgroups approximate cell identity. Nuclei alone cannot place a macrophage beside a specific vessel.",
        fontsize=9.0,
        color=SUB,
    )
    fig.text(
        0.037,
        0.028,
        OBS
        + "  Yang et al., Nature 2022, GEO GSE163577. Reanalysis of filtered count matrices from 17 donors.",
        fontsize=8.85,
        color=SUB,
    )
    for fmt in ["png", "pdf"]:
        fig.savefig(FIGURES / f"atlas.{fmt}", dpi=230, metadata={"Creator": "Matplotlib"})
    plt.close(fig)
