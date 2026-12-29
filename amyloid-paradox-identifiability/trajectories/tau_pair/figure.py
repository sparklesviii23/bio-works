"""Scientific figure for the two-site comparison."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D

import pair as p

INK = "#132E41"
SLATE = "#4A6274"
GRID = "#DCE7EA"
TEAL = "#007370"
PURPLE = "#714796"
ORANGE = "#B95014"
FAINT = "#DDEBED"
plt.rcParams.update(
    {
        "font.size": 11,
        "font.family": "DejaVu Sans",
        "text.color": INK,
        "axes.labelcolor": INK,
        "xtick.color": SLATE,
        "ytick.color": SLATE,
        "axes.spines.right": False,
        "axes.spines.top": False,
        "axes.edgecolor": GRID,
        "axes.labelpad": 7,
        "xtick.major.size": 0,
        "ytick.major.size": 0,
        "legend.frameon": False,
        "axes.axisbelow": True,
    }
)


def panel(ax, title, note, horiz=False):
    ax.text(0, 1.19, title, weight="bold", size=14.5, transform=ax.transAxes)
    ax.text(0, 1.085, note, size=10.6, color=SLATE, transform=ax.transAxes)
    ax.grid(axis="x" if horiz else "y", color=GRID, lw=0.85)
    ax.tick_params(pad=6)


def draw():
    f = plt.figure(figsize=(15, 11))
    f.text(
        0.059,
        0.95,
        "Can a Tyr29 pulse explain which neurons are vulnerable?",
        fontsize=23,
        weight="bold",
    )
    f.text(
        0.059,
        0.909,
        "A shared pulse predicts too much loss for 2N4R tau. A second test shows what would distinguish a joint mechanism from two independent effects.",
        fontsize=12,
        color=SLATE,
    )
    a = f.add_axes([0.09, 0.54, 0.365, 0.246])
    b = f.add_axes([0.582, 0.54, 0.365, 0.246])
    c = f.add_axes([0.09, 0.143, 0.365, 0.246])
    d = f.add_axes([0.601, 0.143, 0.346, 0.246])
    panel(
        a,
        "A   One pulse across six human tau forms",
        "The model uses basal pSer262 and fits the 1N4R group only.",
    )
    x = np.arange(6)
    forms = p.FORMS
    observed = np.array([p.loss(i) for i in forms])
    err = np.array([np.hypot(*p.values(i)[2:]) for i in forms])
    y = [p.prediction(i, "joint") for i in forms]
    a.axhline(0, color=SLATE, lw=1)
    a.axvspan(3.57, 4.43, color="#F9EFE5", zorder=-1)
    a.errorbar(
        x - 0.105, observed, yerr=err, color=INK, lw=1.6, fmt="o", ms=7, capsize=3
    )
    a.scatter(x + 0.105, y, color=ORANGE, marker="D", s=48, zorder=3)
    a.legend(
        handles=[
            Line2D([], [], marker="o", c=INK, ls="", label="Measured ± approx. SEM"),
            Line2D([], [], marker="D", c=ORANGE, ls="", label="Shared pulse model"),
        ],
        loc="upper left",
        fontsize=10,
        handletextpad=0.2,
    )
    a.set(
        xticks=x,
        xticklabels=forms,
        ylim=(-10, 21),
        xlim=(-0.48, 5.48),
        ylabel="Drop in active neurons (pp)",
        xlabel="Tau isoform in the human neuron culture",
    )
    a.text(4.09, 10.15, "8.3", color=ORANGE, weight="bold", ha="center")
    a.text(3.53, -3.95, "−3.3", color=INK, ha="center", weight="bold")
    a.get_xticklabels()[4].set_fontweight("bold")
    panel(
        b,
        "B   How weak would the 2N4R trigger need to be?",
        "This version lets pSer262 change the rate of dysfunction.",
    )
    rows = [r for r in p.read("results/trigger_curve.csv") if r["rule"] == "Ser262"]
    ratio, mid, lo, hi = np.array(
        [
            [
                float(r[k])
                for k in (
                    "relative_trigger",
                    "reference_loss_pp",
                    "min_loss_pp",
                    "max_loss_pp",
                )
            ]
            for r in rows
        ]
    ).T
    b.fill_between(ratio, lo, hi, color="#EFD3BE", alpha=0.9)
    b.plot(ratio, mid, color=ORANGE, lw=2.5)
    b.axhline(p.G + 2, color=TEAL, ls="--", lw=1.4)
    b.axvline(1, color=SLATE, lw=1, ls=":")
    b.plot(1, mid[100], "o", c=ORANGE, ms=7)
    b.plot(0.1757744, p.G + 2, "o", c=TEAL, ms=7)
    b.text(1.035, 7.9, "Equal trigger", color=INK, size=10)
    b.text(0.015, 9.3, "Shading spans 16 timing\nassumptions", size=10, color=SLATE)
    b.annotate(
        "About 18% for a 2 pp effect\nabove the tau-free background",
        (0.1757744, p.G + 2),
        xytext=(0.42, -3.38),
        fontsize=10,
        color=TEAL,
        arrowprops={"arrowstyle": "->", "color": TEAL},
    )
    b.set(
        xlabel="Effective trigger in 2N4R relative to 1N4R",
        xticks=[0, 0.25, 0.5, 0.75, 1, 1.25, 1.5],
        xticklabels=["0%", "25%", "50%", "75%", "100%", "125%", "150%"],
        ylabel="Predicted activity loss in 2N4R (pp)",
        xlim=(0, 1.5),
        ylim=(-4.4, 15),
    )
    panel(
        c,
        "C   The same endpoint can hide different timing",
        "Both curves fit the human wild-type versus tau-free difference.",
    )
    for mode, color, label in [
        ("pulse", ORANGE, "pSer262 plus a pTyr29 pulse"),
        ("primed", TEAL, "Pre-existing susceptibility alone"),
    ]:
        k = p.invert(p.sites.Q, mode)
        y = p.sites.trajectory(mode, k, 120) * p.sites.H
        c.plot(np.arange(61), y, color=color, lw=2.6, label=label)
        c.plot(10, y[10], "o", color=color, ms=6)
    c.axvline(10, ls=":", lw=1, c=SLATE)
    c.scatter(60, p.sites.V["excess"], color=INK, s=46, zorder=3)
    c.text(57, 16.9, "14.92", color=INK, weight="bold", ha="center", fontsize=10)
    c.text(
        16, 14, "pSer262 plus a pTyr29 pulse", color=ORANGE, weight="bold", fontsize=10
    )
    c.text(
        19,
        3.8,
        "Pre-existing susceptibility alone",
        color=TEAL,
        weight="bold",
        fontsize=10,
    )
    c.set(
        xlim=(0, 61),
        ylim=(0, 20),
        yticks=[0, 5, 10, 15, 20],
        xlabel="Minutes after amyloid exposure",
        ylabel="Tau-dependent activity loss (pp)",
    )
    panel(
        d,
        "D   Predicted protection from each reduction",
        "Each targeted input falls by 80% in the simulation.",
        True,
    )
    cases = [
        r
        for r in p.read("results/interaction.csv")
        if r["model"] in ("joint", "half parallel")
        and r["readout"] == "60"
        and r["recovery"] == "120"
        and r["decay"] == "5"
        and r["reduction"] == "0.8"
    ]
    for i, (r, col, lab) in enumerate(
        zip(cases, [INK, PURPLE], ["Both required", "Independent, 50/50"])
    ):
        score = np.array([float(r[k]) for k in ("rescue_S", "rescue_Y", "rescue_both")])
        ypos = np.arange(3) + (-0.18 if i == 0 else 0.18)
        d.barh(ypos, score, color=col, height=0.295, label=lab)
        for yp, val in zip(ypos, score):
            d.text(
                val + 0.18,
                yp,
                f"{val:.1f}",
                va="center",
                fontsize=10,
                weight="bold",
                color=col,
            )
    d.legend(loc="upper left", ncol=2, fontsize=10, handlelength=1, handletextpad=0.4)
    d.set(
        yticks=[0, 1, 2],
        yticklabels=["Basal pSer262", "pTyr29 pulse", "Both inputs"],
        xlim=(0, 16.4),
        xticks=[0, 3, 6, 9, 12, 15],
        ylim=(2.54, -1.05),
        xlabel="Activity loss prevented by minute 60 (pp)",
    )
    f.text(
        0.059,
        0.053,
        "pp = percentage points. The pulse peaks at minute 1. Its 5-minute decay half-life and the 120-minute recovery half-life are illustrative. The reductions are hypothetical.",
        color=SLATE,
        fontsize=9.6,
    )
    f.text(
        0.059,
        0.03,
        "Human sources include Buchholz et al. (2025), Figs. 4–5, and Williamson et al. (2002), Fig. 5. Activity is based on calcium imaging. The Tyr29 study used an amyloid fragment.",
        color=SLATE,
        fontsize=9.6,
    )
    f.savefig(p.HERE / "comparison.png", dpi=180)
    plt.close(f)


if __name__ == "__main__":
    draw()
