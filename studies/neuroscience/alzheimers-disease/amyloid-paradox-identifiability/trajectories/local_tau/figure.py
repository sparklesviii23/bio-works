"""Static scientific figure for the first-hour analysis."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D

from local import HERE, T, pulse, read, recovering, step, target

ink = "#132e45"
gray = "#466278"
rule = "#d6e1e9"
orange = "#b04423"
green = "#007567"
blue = "#345ba1"
plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 11,
        "text.color": ink,
        "axes.labelcolor": gray,
        "xtick.color": gray,
        "ytick.color": gray,
        "axes.spines.left": False,
        "axes.spines.right": False,
        "axes.spines.top": False,
        "axes.spines.bottom": False,
        "axes.unicode_minus": True,
    }
)


def make():
    fig = plt.figure(figsize=(13, 10.6), facecolor="white")

    def txt(x, y, s, c=gray, sz=11, bold=False):
        fig.text(x, y, s, color=c, size=sz, weight="bold" if bold else "normal")

    def line(y):
        fig.add_artist(Line2D([0.045, 0.956], [y, y], color=rule, lw=1))

    def axes(box):
        ax = fig.add_axes(box)
        ax.set_axisbelow(True)
        ax.grid(axis="y", color=rule, lw=0.8)
        ax.tick_params(pad=6, length=0)
        return ax

    v = target()
    txt(0.045, 0.941, "Could a local tau change act within an hour?", ink, 23, True)
    txt(
        0.045,
        0.904,
        "The timing fits several mechanisms. How long the change or its consequences last determines which ones fit.",
        gray,
        12,
    )
    line(0.883)
    txt(0.045, 0.844, "A    Three explanations fit the same endpoint", ink, 15, True)
    txt(
        0.045,
        0.812,
        "Additional loss of active neurons with tau present, percentage points",
        gray,
        11,
    )
    a = axes([0.083, 0.529, 0.549, 0.248])
    t = np.arange(0, 60.1, 0.5)
    k = float(
        next(
            r["threshold_hazard_per_minute"]
            for r in read("results/recovery.csv")
            if r["capacity"] == "0.5" and r["recovery_half"] == "60"
        )
    )
    pulsepath = np.array([recovering(z, 5, k, 60) for z in t]) * 0.5 * v["headroom"]
    a.axvline(15, color=gray, ls=":", lw=1.1)
    a.set(
        xlim=(0, 62),
        ylim=(-0.4, 26),
        xticks=[0, 5, 15, 30, 45, 60],
        yticks=[0, 5, 10, 15, 20, 25],
    )
    for y, col, title, desc, loc in [
        (
            pulsepath,
            orange,
            "Brief change, lasting effect",
            "22.6 points at 15 min",
            0.733,
        ),
        (
            np.array([step(z, 0, 15) for z in t]) * v["excess"] / step(60, 0, 15),
            green,
            "Pre-existing susceptibility",
            "8.0 points at 15 min",
            0.65,
        ),
        (
            np.array([step(z, 15, 15) for z in t]) * v["excess"] / step(60, 15, 15),
            blue,
            "Sustained tau change",
            "3.0 points at 15 min",
            0.567,
        ),
    ]:
        a.plot(t, y, color=col, lw=2.7)
        a.scatter(
            15, y[30], s=56, color=col, zorder=6, edgecolors="white", linewidths=1.2
        )
        txt(0.677, loc, title, col, 12.4, True)
        txt(0.677, loc - 0.031, desc, gray, 11)
    a.scatter(60, v["excess"], s=74, color=ink, edgecolor="white", lw=1.4, zorder=8)
    a.annotate(
        "14.92 points",
        xy=(60, v["excess"]),
        xytext=(58, 19.5),
        ha="right",
        weight="bold",
        size=11,
        color=ink,
        arrowprops={"color": ink, "arrowstyle": "-"},
    )
    a.set_xlabel("Minutes from amyloid exposure", labelpad=9)
    line(0.448)
    txt(0.045, 0.414, "B    Can a sustained change act fast enough?", ink, 13.3, True)
    txt(
        0.045,
        0.383,
        "Maximum loss at 60 min, equal half-times for both steps",
        gray,
        10.7,
    )
    txt(0.533, 0.414, "C    Can a short pulse leave enough effect?", ink, 13.3, True)
    txt(
        0.533,
        0.383,
        "Maximum loss at 60 min, best reversible response time",
        gray,
        10.7,
    )
    b = axes([0.083, 0.166, 0.375, 0.182])
    c = axes([0.57, 0.166, 0.373, 0.182])
    u = np.linspace(0.5, 90, 480)
    for cap, ls, lab in [
        (1, "-", "All eligible neurons"),
        (0.5, "--", "Half eligible"),
    ]:
        b.plot(
            u,
            [v["headroom"] * cap * step(T, h, h) for h in u],
            color=blue,
            ls=ls,
            lw=2.2,
            label=lab,
        )
        b.set(
            ylim=(0, 63),
            xlim=(0, 90),
            xticks=[0, 15, 30, 45, 60, 75, 90],
            yticks=[0, 15, 30, 45, 60],
        )
    b.legend(loc="upper right", frameon=False, prop={"size": 9.2})
    b.set_xlabel("Half-time of each step (min)", labelpad=8)
    for x in [25.36678, 44.02856]:
        b.scatter(x, v["excess"], s=40, c=blue, zorder=6)
        b.text(
            x,
            6.6 if x < 30 else 19.7,
            f"{x:.0f}",
            color=blue,
            size=10,
            weight="bold",
            ha="center",
            bbox={"fc": "white", "ec": "none", "pad": 0.2},
        )
    # Grid of reversible response filters. Values checked against continuous optimum.
    xx = np.linspace(0.25, 60, 280)
    ys = (
        np.array([max(pulse(T, x, h) for h in np.arange(0, 55, 0.25)) for x in xx])
        * v["headroom"]
    )
    c.plot(xx, ys, color=orange, lw=2.5)
    c.set(
        ylim=(0, 40),
        xlim=(0, 60),
        xticks=[0, 10, 20, 30, 40, 50, 60],
        yticks=[0, 10, 20, 30, 40],
    )
    c.set_xlabel(
        "Signal decay half-life after the one-minute peak (min)",
        labelpad=8,
        fontsize=10.4,
    )
    for x, y, lab, pt in [
        (5, 3.353, "5 min → 3.35 points", (10, 2.1)),
        (18.297, v["excess"], "18.3 min", (7, 21)),
    ]:
        c.scatter(x, y, s=40, c=orange, zorder=6)
        c.annotate(
            lab,
            (x, y),
            xytext=pt,
            color=orange,
            size=10,
            weight="bold",
            arrowprops={"arrowstyle": "-", "lw": 0.8, "color": orange},
        )
    for ax in [b, c]:
        ax.axhline(v["excess"], lw=1.4, color=ink, ls=":", zorder=1)
        ax.text(
            0.99,
            v["excess"] + 0.8,
            "Target 14.92",
            ha="right",
            va="bottom",
            transform=ax.get_yaxis_transform(),
            size=9.4,
            color=ink,
            weight="bold",
        )
    line(0.089)
    txt(
        0.045,
        0.056,
        "Curves are simulations. The target comes from Buchholz et al. (2025), Figure 4E. The assumed peak time comes from Williamson et al. (2002), Figure 5.",
        sz=9.6,
    )
    txt(
        0.045,
        0.032,
        "The study used one hour of exposure before staining and imaging. Panels B and C assume a linear response without network amplification.",
        sz=9.6,
    )
    fig.savefig(HERE / "comparison.png", dpi=180)
    plt.close(fig)


if __name__ == "__main__":
    make()
