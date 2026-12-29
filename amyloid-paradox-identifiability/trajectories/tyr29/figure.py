"""Generate the figure from published symbols, profile fits and simulated traces."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D

import isoforms as iso

INK = "#172F43"
MUTED = "#4B6172"
GRID = "#D9E4E9"
BLUE = "#2B61AC"
TEAL = "#007B71"
GOLD = "#BA521B"
PURPLE = "#805294"
plt.rcParams.update(
    {
        "font.size": 11,
        "font.family": "DejaVu Sans",
        "text.color": INK,
        "axes.labelcolor": INK,
        "xtick.color": MUTED,
        "ytick.color": MUTED,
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
    ax.text(0, 1.18, title, weight="bold", size=14.5, transform=ax.transAxes)
    ax.text(0, 1.075, note, size=10.4, color=MUTED, transform=ax.transAxes)
    ax.grid(axis="x" if horiz else "y", color=GRID, lw=0.85)
    ax.tick_params(pad=6)


def draw():
    f = plt.figure(figsize=(14.5, 10.6))
    f.text(
        0.059,
        0.953,
        "Does a stronger pTyr29 pulse explain the 1N4R response?",
        fontsize=23,
        weight="bold",
    )
    f.text(
        0.059,
        0.91,
        "Human neurons showed different activity losses. Several mechanisms can reproduce that pattern, including ones with identical pTyr29 signals.",
        fontsize=12,
        color=MUTED,
    )
    a = f.add_axes([0.09, 0.54, 0.36, 0.25])
    b = f.add_axes([0.632, 0.54, 0.318, 0.25])
    c = f.add_axes([0.09, 0.143, 0.36, 0.25])
    d = f.add_axes([0.589, 0.143, 0.361, 0.25])
    panel(
        a,
        "A   Human neuronal activity",
        "Dots reproduce published plot symbols. Lines mark group means.",
    )
    for j, group in enumerate((iso.A, iso.B)):
        ctrl, amy, *_ = iso.p.values(group)
        for k, cond in enumerate(("control", "amyloid")):
            x = j * 2.7 + k
            v = iso.points(group, cond)
            col = BLUE if k == 0 else GOLD
            a.scatter(
                x + np.linspace(-0.19, 0.19, len(v)),
                np.sort(v),
                s=47,
                color=col,
                ec="white",
                lw=0.8,
                zorder=3,
            )
            a.hlines((ctrl, amy)[k], x - 0.34, x + 0.34, color=INK, lw=2.1, zorder=4)
        a.text(j * 2.7 + 0.5, 74.9, group, ha="center", weight="bold", fontsize=12)
        a.text(
            j * 2.7 + 0.5,
            71,
            ("14.15 pp fall", "3.32 pp rise")[j],
            ha="center",
            fontsize=10,
            color=MUTED,
        )
    a.axvline(1.85, color=GRID, lw=1)
    a.set(
        xlim=(-0.6, 4.3),
        ylim=(35, 78),
        xticks=[0, 1, 2.7, 3.7],
        xticklabels=["Control", "Amyloid", "Control", "Amyloid"],
        ylabel="Active neurons (%)",
        yticks=[40, 50, 60, 70],
    )
    panel(
        b,
        "B   Which response ratios fit?",
        "Model sensitivity bands under different assumptions.",
        True,
    )
    sel = [
        "equal susceptibility",
        "reference",
        "marker uncertainty",
        "negative correlation",
        "with location",
        "less precise summaries",
    ]
    labels = [
        "Equal susceptibility",
        "Basal pSer262",
        "Uncertain pSer262",
        "Correlation of −0.5",
        "Location included",
        "Double variance",
    ]
    bounds = {
        r["scenario"]: float(r["ratio_upper"]) for r in iso.read("results/bounds.csv")
    }
    for i, key in enumerate(sel):
        col = TEAL if i == 1 else SLATE
        v = bounds[key]
        b.plot([0, v], [i, i], color=col, lw=4.5, solid_capstyle="round")
        b.text(
            v + 0.043, i, f"{v:.2f}", va="center", fontsize=10, color=col, weight="bold"
        )
    b.axvline(1, ls="--", color=GOLD, lw=1.35)
    b.text(1.035, -0.82, "Equal response", color=GOLD, fontsize=9.5)
    b.set(
        xlim=(-0.03, 1.61),
        ylim=(5.53, -1.2),
        yticks=range(6),
        yticklabels=labels,
        xticks=[0, 0.5, 1, 1.5],
        xlabel="Effective trigger ratio (2N4R / 1N4R)",
    )
    b.get_yticklabels()[1].set_color(TEAL)
    b.get_yticklabels()[1].set_fontweight("bold")
    panel(
        c,
        "C   Three possible pTyr29 signals in 2N4R",
        "Illustrative pulses normalized to the assumed peak in 1N4R.",
    )
    panel(
        d,
        "D   The same final activity loss in 2N4R",
        "The smaller peak and weaker coupling give identical trajectories.",
    )
    data = iso.read("results/traces.csv")
    cases = [
        ("weaker coupling", "Same pulse, weaker coupling", TEAL),
        ("shorter duration", "Same peak, faster decay", PURPLE),
        ("smaller peak", "Smaller peak", GOLD),
    ]
    for name, lab, col in cases:
        rows = [r for r in data if r["scenario"] == name]
        t, x, y = np.array(
            [
                [float(r[k]) for k in ("minute", "relative_pY29", "extra_loss_pp")]
                for r in rows
            ]
        ).T
        arow = next(
            r for r in iso.read("results/alternatives.csv") if r["scenario"] == name
        )
        minute = np.arange(0, 10.005, 0.01)
        m = [
            iso.pulse_at(v, float(arow["relative_peak"]), float(arow["decay_half_min"]))
            for v in minute
        ]
        c.plot(minute, m, color=col, lw=2.6, label=lab)
        d.plot(t, y, color=col, lw=2.5, ls="--" if col == GOLD else "-")
    c.set(
        xlim=(0, 10),
        ylim=(0, 1.09),
        xlabel="Minutes after amyloid exposure",
        ylabel="Relative pTyr29 signal",
    )
    c.legend(loc="upper right", fontsize=9.5)
    d.set(
        xlim=(0, 61),
        ylim=(0, 3.25),
        xlabel="Minutes after amyloid exposure",
        ylabel="Loss above tau-free background (pp)",
    )
    d.scatter(60, 2, c=INK, s=46, zorder=5)
    d.text(59, 1.69, "2 pp by design", ha="right", color=INK, fontsize=10)
    d.text(13, 2.87, "Faster decay", color=PURPLE, weight="bold", fontsize=10.5)
    d.legend(
        handles=[
            Line2D([], [], c=TEAL, lw=2.5, label="Weaker coupling"),
            Line2D([], [], c=GOLD, lw=2.5, ls="--", label="Smaller peak"),
        ],
        loc="lower right",
        fontsize=10,
    )
    f.text(
        0.059,
        0.052,
        "pp = percentage points. Panel A uses Buchholz et al. (2025), Figure 5B–C. The sensitivity bands in B are conditional model results. The human study did not measure pTyr29.",
        color=MUTED,
        fontsize=9.8,
    )
    f.text(
        0.059,
        0.029,
        "Panels C–D show simulations. The 1-minute peak comes from a separate amyloid fragment study by Williamson et al. (2002). The decay rates and 2 pp example are assumptions.",
        color=MUTED,
        fontsize=9.8,
    )
    f.savefig(iso.HERE / "comparison.png", dpi=180)
    plt.close(f)


SLATE = "#56758A"
if __name__ == "__main__":
    draw()
