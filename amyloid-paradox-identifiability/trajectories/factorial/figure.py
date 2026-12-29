"""Generate the static comparison for the report."""

import csv

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.ticker import PercentFormatter

from model import HERE, OUT, Brain, Design, four, sample


def draw():
    ink = "#13343b"
    grey = "#51686d"
    line = "#d7e1df"
    colors = ["#007467", "#745591", "#b9491d"]
    labels = ["Direct", "50% via tau", "Fully via tau"]
    plt.rcParams.update(
        {
            "font.family": "DejaVu Sans",
            "font.size": 11,
            "text.color": ink,
            "axes.labelcolor": ink,
            "xtick.color": grey,
            "ytick.color": grey,
            "axes.spines.top": False,
            "axes.spines.right": False,
            "axes.spines.left": False,
            "ytick.major.size": 0,
            "xtick.major.size": 0,
            "ytick.major.pad": 6,
            "xtick.major.pad": 7,
            "axes.edgecolor": line,
        }
    )
    fig = plt.figure(figsize=(12.5, 8.3), facecolor="white")
    gs = fig.add_gridspec(
        2,
        2,
        left=0.08,
        right=0.962,
        bottom=0.152,
        top=0.798,
        wspace=0.31,
        hspace=0.61,
        height_ratios=[1.06, 1],
    )
    a = fig.add_subplot(gs[0, :])
    b = fig.add_subplot(gs[1, 0])
    c = fig.add_subplot(gs[1, 1])
    fig.text(
        0.044,
        0.938,
        "How much protection does amyloid suppression still add?",
        size=21,
        weight="bold",
    )
    fig.text(
        0.045,
        0.895,
        "Each curve compares the added synaptic response with and without a separate tau intervention.",
        size=12,
        color=grey,
    )
    for ax in (a, b, c):
        ax.set_ylim(0, 1.105)
        ax.set_yticks([0, 0.25, 0.5, 0.75, 1])
        ax.yaxis.set_major_formatter(PercentFormatter(1))
        ax.grid(axis="y", color=line, lw=0.8)
        ax.set_axisbelow(True)
    brain = Brain()
    t = np.arange(211)
    a.axvspan(56, 140, color="#f9eddb", zorder=-1)
    for j, w in enumerate((0, 0.5, 1)):
        r = brain.run(Design(schedule="pulse"), w)
        x, y, _ = four(sample(r, "ng", t * brain.steps))
        ratio = np.divide(y, x, out=np.ones_like(y), where=x > 1e-10)
        a.plot(
            t[1:],
            ratio[1:],
            lw=2.6,
            c=colors[j],
            label=labels[j],
            ls=["-", "--", "-"][j],
            zorder=4 - j,
        )
        a.scatter([140], ratio[140], s=45, c=colors[j], zorder=6, edgecolor="white")
        a.text(
            145,
            ratio[140] - 0.032,
            f"{ratio[140]:.0%}",
            color=colors[j],
            weight="bold",
            va="top",
        )
    a.set(
        xlim=(0, 210),
        xticks=[0, 28, 56, 84, 112, 140, 168, 189, 210],
        xlabel="Days since amyloid treatment began",
        ylabel="Benefit retained",
    )
    a.text(98, 0.41, "Tau block on", color="#785732", ha="center", weight="bold")
    a.set_title(
        "A    Temporary tau suppression",
        fontsize=14,
        loc="left",
        pad=13,
        weight="bold",
        color=ink,
    )
    a.legend(loc="lower right", bbox_to_anchor=(1, 0.995), ncol=3, frameon=False)
    with (OUT / "confounds.csv").open() as stream:
        rows = list(csv.DictReader(stream))
    for j, (ax, exposure, title) in enumerate(
        [
            (b, "1", "B    Reference antibody exposure"),
            (c, "0.25", "C    Quarter antibody exposure"),
        ]
    ):
        ax.set_title(title, fontsize=13.3, loc="left", pad=12, weight="bold", color=ink)
        for key, label, col, ls, m in [
            ("ceiling_direct", "Direct with a ceiling", colors[0], "--", "o"),
            ("tau", "Fully via tau", colors[2], "-", "s"),
        ]:
            z = [r for r in rows if r["scenario"] == key and r["access"] == exposure]
            ax.plot(
                [float(r["tau_strength"]) for r in z],
                [float(r["retained"]) for r in z],
                lw=2.1,
                marker=m,
                ms=5.8,
                ls=ls,
                c=col,
                label=label,
            )
        ax.set(
            xlim=(-0.03, 1.03),
            xticks=np.linspace(0, 1, 6),
            xlabel="Continuous tau suppression",
        )
        ax.xaxis.set_major_formatter(PercentFormatter(1))
        ax.legend(loc="lower left", frameon=False, fontsize=9.6)
    b.set_ylabel("Benefit at week 12")
    fig.text(
        0.045,
        0.064,
        "A shows an 80% target block on days 56–140. B and C compare an independent pathway capped at 40% injury prevention with full tau mediation.",
        fontsize=10,
        color=grey,
    )
    fig.text(
        0.045,
        0.037,
        "All values are simulated using a 14-day neurogranin proxy. The true response of this marker to the combination is unknown.",
        fontsize=10,
        color=grey,
    )
    fig.savefig(HERE / "comparison.png", dpi=154)
    plt.close(fig)


if __name__ == "__main__":
    draw()
