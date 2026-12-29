"""Draw the experimental results and the two separate human comparisons."""

import csv
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D

HERE = Path(__file__).resolve().parent


def read(name):
    with (HERE / name).open() as f:
        return list(csv.DictReader(f))


ink, slate, gray, rule = "#132f44", "#456076", "#6d8597", "#dbe4e9"
blue, green, red = "#335eab", "#007966", "#b64721"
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
    fig = plt.figure(figsize=(14, 10.6), facecolor="white")
    write = fig.text

    def line(y):
        fig.add_artist(Line2D([0.04, 0.96], [y, y], color=rule, lw=1))

    write(
        0.04,
        0.949,
        "Does amyloid still disrupt neurons when tau is absent?",
        size=23,
        weight="bold",
    )
    write(
        0.04,
        0.912,
        "Removing tau reduced a rapid response in cultured human neurons. Patient studies did not independently switch tau off.",
        size=12.4,
        color=slate,
    )
    line(0.89)
    line(0.492)
    line(0.10)

    def panel(x, y, name, subtitle, box, axis="y"):
        write(x, y, name, size=14.5, weight="bold")
        write(x, y - 0.033, subtitle, size=11, color=slate)
        ax = fig.add_axes(box)
        ax.set_axisbelow(True)
        ax.grid(axis=axis, color=rule, linewidth=0.8)
        ax.tick_params(length=0, pad=7)
        return ax

    a = panel(
        0.04,
        0.85,
        "A    Human neurons after one hour",
        "Neurons showing spontaneous calcium activity, %",
        [0.082, 0.575, 0.367, 0.203],
    )
    b = panel(
        0.53,
        0.85,
        "B    Restoring individual tau isoforms",
        "Loss of active neurons after amyloid, percentage points",
        [0.622, 0.575, 0.31, 0.205],
        "x",
    )
    c = panel(
        0.04,
        0.448,
        "C    Four biomarker groups in 787 people",
        "Mean spinal fluid GAP-43, pg/mL",
        [0.10, 0.177, 0.36, 0.201],
    )
    d = panel(
        0.53,
        0.448,
        "D    Randomized amyloid treatment",
        "CDR-SB benefit at lower minus higher baseline tau PET",
        [0.641, 0.177, 0.293, 0.200],
        "x",
    )
    cells = read("neurons.csv")
    dots = read("symbols.csv")
    for state, color, label, offset in (
        ("WT", red, "Tau present", -0.06),
        ("KO", green, "Tau absent", 0.06),
    ):
        group = [q for q in cells if q["figure"] == "B4E" and q["state"] == state]
        vals = [float(q["mean"]) for q in group]
        errs = [float(q["sem"]) for q in group]
        a.errorbar(
            np.arange(2) + offset,
            vals,
            yerr=errs,
            fmt="o-",
            markersize=7,
            lw=2.6,
            capsize=5,
            elinewidth=1.6,
            color=color,
        )
        for i, q in enumerate(group):
            pts = [
                float(p["active_pct"])
                for p in dots
                if p["state"] == state and p["condition"] == q["condition"]
            ]
            a.scatter(
                i + offset * 2.35 + np.linspace(-0.023, 0.023, len(pts)),
                pts,
                s=16,
                alpha=0.60,
                color=color,
            )
        a.text(
            1.235,
            vals[1],
            label + "\n−%.1f points" % (vals[0] - vals[1]),
            va="center",
            size=10.4,
            color=color,
            weight="bold",
        )
    a.set(ylim=(40, 70), xlim=(-0.28, 1.85), yticks=[40, 50, 60, 70])
    a.set_xticks([0, 1], ["Control", "With amyloid"])
    labels = []
    for i, q in enumerate(
        row for row in read("results/effects.csv") if row["figure"] == "B5BC"
    ):
        name = q["state"]
        color = {"WT": red, "KO_GFP": green, "1N4R": red}.get(name, gray)
        labels.append({"WT": "Tau present", "KO_GFP": "Tau absent"}.get(name, name))
        b.errorbar(
            float(q["amyloid_effect"]),
            i,
            xerr=float(q["se_independent"]),
            fmt="o",
            color=color,
            capsize=3,
            lw=1.5,
            markersize=6,
        )
    b.axvline(0, color=slate, lw=1.1)
    b.set(xlim=(-10, 20), xticks=[-10, 0, 10, 20], ylim=(7.8, -0.8))
    b.set_yticks(range(8), labels, fontsize=10)
    b.get_yticklabels()[3].set(fontweight="bold", color=red)
    b.text(13.9, 2.38, "14.2", size=10.6, ha="center", color=red, weight="bold")
    patients = read("patients.csv")
    for j, key in enumerate(["0", "1"]):
        group = [p for p in patients if p["cohort"] == "ADNI" and p["tau"] == key]
        color = [blue, green][j]
        values = [float(q["mean"]) for q in group]
        errs = [float(q["sd"]) / float(q["n"]) ** 0.5 for q in group]
        c.errorbar(
            range(2),
            values,
            yerr=errs,
            fmt="o-",
            markersize=7,
            lw=2.4,
            capsize=5,
            elinewidth=1.6,
            color=color,
        )
        c.text(
            1.17,
            values[1],
            "p-tau181 " + ["−", "+"][j],
            va="center",
            size=11,
            color=color,
            weight="bold",
        )
        for i, v in enumerate(values):
            c.text(
                i,
                v + errs[i] + 170,
                f"{v:,.0f}",
                ha="center",
                va="bottom",
                fontsize=10,
                color=color,
            )
    c.set(
        ylim=(2850, 8950),
        xlim=(-0.3, 1.77),
        yticks=[3000, 5000, 7000, 9000],
        yticklabels=["3,000", "5,000", "7,000", "9,000"],
    )
    c.set_xticks([0, 1], ["Amyloid PET −", "Amyloid PET +"])
    d.axvline(0, color=slate, lw=1.1)
    labels = []
    for j, q in enumerate(
        row for row in read("results/clinical.csv") if float(row["rho"]) == 0
    ):
        v, lo, hi = [float(q[k]) for k in ("difference", "low", "high")]
        labels.append(q["drug"].capitalize())
        d.errorbar(
            v, j, xerr=hi - v, fmt="o", markersize=8, capsize=5, color=blue, lw=2.4
        )
        d.text(
            v,
            j - 0.23,
            f"{v:+.2f}   [{lo:.2f}, {hi:.2f}]".replace("-", "−"),
            color=blue,
            weight="bold",
            ha="center",
            size=11,
            bbox={"fc": "white", "ec": "none", "pad": 1.5},
        )
    d.set(ylim=(1.68, -0.65), xlim=(-1.05, 1.05), xticks=[-1, -0.5, 0, 0.5, 1])
    d.set_yticks([0, 1], labels)
    for x, y, t in [
        (
            0.04,
            0.511,
            "Small dots are published observations. Larger dots are means ± SE.",
        ),
        (
            0.53,
            0.511,
            "Separate experiment. Error bars assume independent means (± SE).",
        ),
        (
            0.04,
            0.116,
            "Means ± SE. These groups had naturally different biomarker levels.",
        ),
        (
            0.53,
            0.116,
            "Approximate 95% intervals. Positive favors the lower tau group.",
        ),
    ]:
        write(x, y, t, color=slate, size=9.45)
    write(
        0.04,
        0.066,
        "Sources    A–B   Buchholz et al. (2025), Figs. 4–5     •     C   Roveta et al. (2026), ADNI     •     D   Charil et al. (2024) and Sims et al. (2023)",
        color=slate,
        size=10,
    )
    write(
        0.04,
        0.037,
        "Cell values and lecanemab interval widths were read from figures. Calcium activity, synaptic proteins and clinical decline are separate outcomes.",
        size=10,
        color=slate,
    )
    fig.savefig(HERE / "comparison.png", dpi=175)
    plt.close(fig)


if __name__ == "__main__":
    make()
