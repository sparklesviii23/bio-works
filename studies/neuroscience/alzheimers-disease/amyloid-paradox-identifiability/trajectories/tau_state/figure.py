"""Generate the evidence figure from the offline calculations."""

import csv
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D

HERE = Path(__file__).resolve().parent


def read(name):
    with (HERE / "results" / (name + ".csv")).open() as f:
        return list(csv.DictReader(f))


ink, slate, gray, rule = "#102d41", "#476075", "#7b8b96", "#d9e3eb"
blue, green, red = "#3456a3", "#037766", "#b54220"
plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 11,
        "text.color": ink,
        "axes.labelcolor": ink,
        "xtick.color": slate,
        "ytick.color": slate,
        "axes.spines.right": False,
        "axes.spines.top": False,
        "axes.spines.left": False,
        "axes.spines.bottom": False,
        "axes.unicode_minus": True,
    }
)


def make():
    fig = plt.figure(figsize=(14.5, 10.8), facecolor="white")

    def text(x, y, s, c=slate, sz=10.4, bold=False):
        fig.text(x, y, s, color=c, size=sz, weight="bold" if bold else "normal")

    def panel(x, y, name, subtitle, box, axis="y"):
        text(x, y, name, ink, 14, True)
        text(x, y - 0.033, subtitle, slate, 10.9)
        ax = fig.add_axes(box)
        ax.set_axisbelow(True)
        ax.grid(axis=axis, color=rule, linewidth=0.9)
        ax.tick_params(length=0, pad=6)
        return ax

    def line(y):
        fig.add_artist(Line2D([0.039, 0.962], [y, y], color=rule, lw=1))

    text(
        0.04,
        0.946,
        "Does amyloid have to change tau to disrupt a neuron?",
        ink,
        22,
        True,
    )
    text(
        0.04,
        0.909,
        "Both explanations predict protection when all tau is removed. A selective change to tau would separate their predictions.",
        slate,
        12.3,
    )
    line(0.888)
    line(0.488)
    line(0.089)
    a = panel(
        0.04,
        0.848,
        "A    Simulator  ·  Blocking the induced change only",
        "Predicted fall in active neurons at one hour, percentage points",
        [0.08, 0.577, 0.375, 0.198],
    )
    b = panel(
        0.528,
        0.848,
        "B    Human neurons  ·  After three hours",
        "Cell-body tau and synaptic Homer1 cluster size, % of control",
        [0.572, 0.577, 0.374, 0.198],
    )
    c = panel(
        0.04,
        0.445,
        "C    Human neurons  ·  Predicting synaptic change",
        "Error on held-out synapsin measurements, percentage points",
        [0.081, 0.181, 0.367, 0.192],
    )
    d = panel(
        0.528,
        0.445,
        "D    Patients  ·  Posdinemab at week 104",
        "Adjusted CDR-SB benefit versus placebo, points and 95% intervals",
        [0.611, 0.181, 0.33, 0.192],
        "x",
    )
    rows = read("brain")
    for w, col, label, dy in [
        ("0", green, "Pre-existing susceptibility", 0.75),
        ("0.5", gray, "Half via induced tau", 0.5),
        ("1", red, "All via induced tau", -0.4),
    ]:
        pts = [
            v for v in rows if v["intervention"].startswith("selective") and v["w"] == w
        ]
        x = [0] + [float(v["induced_block"]) * 100 for v in pts]
        y = [
            float(
                next(
                    z
                    for z in rows
                    if z["intervention"] == "selective_80" and z["w"] == "0"
                )["predicted_1h_loss_if_at_target"]
            )
        ] + [float(v["predicted_1h_loss_if_at_target"]) for v in pts]
        a.plot(x, y, "o-", lw=2.2, ms=5, color=col)
        a.text(
            103,
            y[-1] + dy,
            label,
            ha="left",
            va="center",
            color=col,
            weight="bold",
            size=9.6,
        )
    a.set(
        xlim=(-2, 181),
        ylim=(-0.5, 18.5),
        xticks=[0, 40, 80, 100],
        xticklabels=["0%", "40%", "80%", "100%"],
        yticks=[0, 4, 8, 12, 16],
    )
    a.axvline(80, ls=":", lw=1, c=gray)
    for v, col, off in [(15.958, green, 0.78), (4.025, red, -2.1)]:
        a.text(80, v + off, f"{v:.1f}", ha="center", color=col, size=10, weight="bold")
    text(
        0.04,
        0.507,
        "Horizontal axis shows how much of the proposed tau change is blocked.",
        sz=9.6,
    )
    rows = read("markers")[1:]
    b.axhline(100, lw=1.2, c=slate, ls="--")
    for m, s, col, dx, lab in [
        ("somatic_tau", "tau_se", red, -0.105, "Cell-body tau"),
        ("Homer1", "Homer1_se", blue, 0.105, "Homer1 size"),
    ]:
        vals = [float(v[m]) * 100 for v in rows]
        sems = [float(v[s]) * 100 for v in rows]
        b.errorbar(
            np.arange(4) + dx,
            vals,
            yerr=sems,
            color=col,
            marker="o",
            ms=7,
            lw=1.8,
            capsize=4,
            ls="none",
            label=lab,
        )
        for j in [0, 1]:
            b.text(
                j + dx + (-0.08 if dx < 0 else 0.09),
                vals[j] + (sems[j] + 4 if dx < 0 else -sems[j] - 12),
                f"{vals[j]:.0f}%",
                ha="center",
                color=col,
                weight="bold",
                size=10,
            )
    b.set(
        xlim=(-0.55, 3.54),
        ylim=(15, 195),
        yticks=[25, 50, 75, 100, 125, 150, 175],
        xticks=range(4),
        xticklabels=["Aβ alone", "+ TTLL1 ↓", "+ TTLL4 ↓", "+ TTLL6 ↓"],
    )
    b.legend(
        ncol=2,
        frameon=False,
        loc="upper center",
        bbox_to_anchor=(0.63, 1.08),
        fontsize=10,
    )
    text(
        0.528,
        0.507,
        "All groups received amyloid (Aβ). Arrows show reduced enzyme levels. Means ± SE.",
        sz=9.5,
    )
    curves = read("timing")
    for key, lab, col in [
        ("p396_404", "Proportional p-tau", red),
        ("saturate_0.25", "Saturating p-tau", blue),
        ("steady", "Steady response", green),
    ]:
        vals = [
            float(v["RMSE"])
            for v in curves
            if v["sensitivity"] == "0" and v["exposure"] == "all" and v["drive"] == key
        ]
        c.plot(np.arange(6), vals, "o-", color=col, lw=2, ms=5, label=lab)
        c.text(
            5.15,
            vals[-1] + {"steady": 1.5, "p396_404": 0, "saturate_0.25": -2.7}[key],
            lab,
            color=col,
            va="center",
            size=9.7,
            weight="bold",
        )
    c.set(
        xlim=(-0.1, 7.99),
        ylim=(7, 32),
        yticks=[10, 15, 20, 25, 30],
        xticks=range(6),
        xticklabels=["0", "1", "3", "7", "14", "30"],
    )
    text(
        0.04,
        0.112,
        "Horizontal axis shows response half-time in days. Lower error is better.",
        sz=9.6,
    )
    d.axvline(0, color=slate, lw=1.2)
    d.set(
        xlim=(-0.9, 1.03),
        ylim=(1.68, -0.65),
        xticks=[-0.8, -0.4, 0, 0.4, 0.8],
        yticks=[0, 1],
        yticklabels=["1,000 mg", "3,000 mg"],
    )
    for j, z in enumerate(v for v in read("patients") if v["outcome"] == "CDR_SB"):
        v, lo, hi = [float(z[k]) for k in ("estimate", "low", "high")]
        d.errorbar(
            v,
            j,
            xerr=[[v - lo], [hi - v]],
            fmt="o",
            color=blue,
            ms=7,
            lw=2.4,
            capsize=4,
        )
        d.text(
            v,
            j - 0.23,
            f"{v:+.2f}    [{lo:.2f}, {hi:.2f}]".replace("-", "−"),
            ha="center",
            size=10.5,
            weight="bold",
            color=blue,
            bbox={"fc": "white", "ec": "none", "pad": 1.5},
        )
    text(
        0.528,
        0.112,
        "Positive values favor treatment. The antibody targets extracellular p-tau217.",
        sz=9.6,
    )
    text(
        0.04,
        0.055,
        "Sources    A   Model scaled to Buchholz et al. (2025)     •     B   Al Kabbani et al. (2026)     •     C   Bassil et al. (2021), pS396/404     •     D   AuTonomy, NCT04619420",
        sz=9.65,
    )
    text(
        0.04,
        0.027,
        "The panels test different outcomes. Neither the enzyme interventions nor the antibody establishes selective suppression of an intracellular toxic tau state.",
        sz=9.65,
    )
    fig.savefig(HERE / "comparison.png", dpi=180)
    plt.close(fig)


if __name__ == "__main__":
    make()
