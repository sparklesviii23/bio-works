"""Figures for the independent single-spine and intervention audit."""

from pathlib import Path

import matplotlib as mpl
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib.patches import Rectangle

HERE = Path(__file__).resolve().parent
BLUE = "#183350"
TEAL = "#006C68"
AMBER = "#99410A"
MUTED = "#485E73"
LINE = "#CDDBE2"
PALE = "#F0F5F7"
OBS = "[OBSERVED NEURON/PRECLINICAL]"
INF = "[INFERRED BOUND]"
mpl.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.spines.left": False,
        "axes.edgecolor": LINE,
        "text.color": BLUE,
        "xtick.color": MUTED,
        "ytick.color": MUTED,
        "axes.labelcolor": MUTED,
        "svg.hashsalt": "spine",
        "svg.fonttype": "none",
    }
)


def write(fig, name):
    f = HERE / "figures"
    f.mkdir(exist_ok=True)
    fig.savefig(f / (name + ".png"), dpi=184)
    fig.savefig(f / (name + ".svg"), metadata={"Date": None})
    plt.close(fig)


def text(fig, x, y, s, size=11, color=BLUE, bold=False, **kw):
    fig.text(
        x,
        y,
        s,
        fontsize=size,
        weight="bold" if bold else "normal",
        color=color,
        va="center",
        **kw,
    )


def histories():
    q = pd.read_csv(HERE / "results/quiet_cases.csv")
    d = q[(q.cohort == "F3") & (q.Abeta == "+") & q.first_zero].copy()
    d = d.sort_values(
        ["return_repeat", "Slice_ID", "ROI"], ascending=[False, True, True]
    )
    fig = plt.figure(figsize=(12, 8.5))
    text(
        fig,
        0.046,
        0.954,
        OBS + "    /    MOUSE HIPPOCAMPAL SLICES    •    GOBBO ET AL. 2026",
        10,
        TEAL,
        True,
    )
    text(
        fig,
        0.046,
        0.895,
        "All 11 spines with a repeat showed activity again",
        20,
        BLUE,
        True,
    )
    text(
        fig,
        0.046,
        0.844,
        "All 14 initially active spines with a zero first recording at 2 h during exposure to Aβ-containing brain extract.",
        11,
        MUTED,
    )
    a = fig.add_axes([0.046, 0.139, 0.91, 0.65])
    a.set(xlim=(0, 12.7), ylim=(14.5, -1.7))
    a.axis("off")

    def lab(x, y, t, col=BLUE, bold=False, align="center", size=10):
        a.text(
            x,
            y,
            t,
            ha=align,
            va="center",
            color=col,
            fontsize=size,
            fontweight="bold" if bold else "normal",
        )

    for l, r, s in [
        (0, 2.95, "Spine identifier"),
        (3.2, 5.25, "Baseline"),
        (5.48, 8.49, "2 h recordings"),
        (8.76, 12.7, "24 h follow-up"),
    ]:
        lab((l + r) / 2, -1.28, s, TEAL, True)
        a.plot([l, r], [-0.93, -0.93], lw=1, c=LINE)
    xs = [3.7, 4.75, 5.95, 6.98, 8.02]
    for x, s in zip(
        [1.46] + xs + [9.49, 11.51],
        ["Slice  /  ROI", "1", "2", "1", "2", "3", "Structure", "Calcium record"],
    ):
        lab(x, -0.45, s, MUTED, size=9)
    for i, (_, r) in enumerate(d.iterrows()):
        y = i + 0.53
        if not i % 2:
            a.add_patch(Rectangle((0, i + 0.06), 12.69, 0.94, color="#F6F9FB", lw=0))
        lab(0.14, y, r.Slice_ID + "  /  " + r.ROI, align="left", size=9.6)
        for x, k in zip(xs, ["PRE_n", "PRE2_n", "POST_n", "POST2_n", "POST3_n"]):
            v = r[k]
            if np.isfinite(v):
                face = (
                    "#FBE6D5"
                    if v == 0
                    else ("#D6EEE9" if k.startswith("POST") else "#E4EFF7")
                )
                a.add_patch(
                    Rectangle((x - 0.48, i + 0.07), 0.96, 0.9, color=face, lw=0)
                )
                lab(x, y, str(int(v)), AMBER if v == 0 else BLUE, True)
            else:
                lab(x, y, "—", "#7C8B99")
        lost = r.Survived_day2 == "N"
        lab(9.49, y, "Absent" if lost else "Present", AMBER if lost else BLUE, lost)
        tag = {
            "conflict": "Conflicting signal",
            "no_S7": "No record",
            "retained_key": "Signal present" if r.date_match else "Date differs",
        }[r.link]
        lab(
            11.51,
            y,
            tag,
            AMBER if tag in ["Conflicting signal", "Date differs"] else MUTED,
            size=9.7,
        )
    a.axhline(11.03, color=BLUE, lw=1)
    text(
        fig,
        0.046,
        0.108,
        "Cells show detected calcium events per recording. A dash means no count. The bottom three spines had no repeat.",
        10,
        MUTED,
    )
    text(
        fig,
        0.046,
        0.071,
        "Four “absent” identifiers also have a 24 h signal in Fig. S7. The record with a different date is excluded from recovery counts.",
        10,
        AMBER,
    )
    text(
        fig,
        0.046,
        0.033,
        INF
        + "  A zero can reflect a missed event. A later absence cannot establish permanent loss.",
        9,
        MUTED,
    )
    write(fig, "histories")


def forest():
    d = pd.read_csv(HERE / "results/paired.csv").set_index(
        ["cohort", "Abeta", "comparison"]
    )
    b = pd.read_csv(HERE / "results/adjusted.csv").set_index(["cohort", "Abeta", "var"])
    fig = plt.figure(figsize=(11.9, 6.55))
    text(
        fig,
        0.046,
        0.95,
        INF + "    /    STRUCTURAL ABSENCE AT 24 HOURS    •    GOBBO ET AL. 2026",
        10,
        TEAL,
        True,
    )
    text(
        fig,
        0.046,
        0.875,
        "A large calcium drop did not consistently predict loss",
        19,
        BLUE,
        True,
    )
    text(
        fig,
        0.046,
        0.805,
        "Within-slice comparisons, averaged across mice. Positive values mean more spines were absent in the first group.",
        10.7,
        MUTED,
    )
    a = fig.add_axes([0.368, 0.228, 0.413, 0.509])
    a.set(xlim=(-41, 33), ylim=(-0.53, 6.05), yticks=[], xticks=range(-40, 31, 10))
    a.xaxis.grid(True, lw=0.65, c=LINE)
    a.set_axisbelow(True)
    a.axvline(0, color=BLUE, lw=1.1)
    a.set_xlabel("Difference in absence (percentage points)", labelpad=7)
    for y, tag, k, name in [
        (5.45, "F3", "half", "Activity fell ≥50%  ·  first cohort"),
        (4.53, "F6_vehicle", "half", "Activity fell ≥50%  ·  second cohort"),
        (3.32, "F3", "rise", "Activity rose  ·  first cohort"),
        (2.40, "F6_vehicle", "rise", "Activity rose  ·  second cohort"),
        (1.19, "F5_PS", "high", "Higher PS change  ·  Aβ present"),
        (0.27, "F5_PS", "high", "Higher PS change  ·  Aβ depleted"),
    ]:
        ab = "-" if "depleted" in name else "+"
        u = d.loc[(tag, ab, "PS_change_high_minus_low" if k == "high" else k)]
        v = b.loc[(tag, ab, k)]
        a.text(-99, y, name, va="center", fontsize=10.4, clip_on=False)
        a.text(
            -46.5,
            y,
            str(int(u.mice)),
            va="center",
            ha="center",
            fontsize=10,
            color=MUTED,
        )
        a.plot([u.lo, u.hi], [y, y], lw=2.2, c=TEAL, solid_capstyle="round")
        a.scatter(u.diff_pp, y, s=62, color=TEAL, zorder=3)
        a.scatter(
            v.diff_pp,
            y - 0.19,
            s=31,
            facecolors="white",
            edgecolors=AMBER,
            lw=1.6,
            marker="D",
            zorder=4,
        )
        a.text(
            37,
            y,
            f"{u.diff_pp:+.1f}    [{u.lo:+.1f}, {u.hi:+.1f}]",
            va="center",
            fontsize=10.1,
            color=TEAL,
        )
    for x, s in [
        (-99, "Group vs remainder"),
        (-46.5, "Mice"),
        (37, "Mean and 95% interval"),
    ]:
        a.text(
            x,
            6.37,
            s,
            ha="center" if s == "Mice" else "left",
            fontsize=10,
            weight="bold",
            color=BLUE,
        )
    text(
        fig,
        0.046,
        0.093,
        "●   Mouse mean and percentile bootstrap interval",
        10,
        TEAL,
        True,
    )
    text(
        fig,
        0.483,
        0.093,
        "◇   Pooled estimate adjusted for baseline and astrocyte proximity",
        10,
        AMBER,
        True,
    )
    text(
        fig,
        0.046,
        0.039,
        "Both calcium cohorts received Aβ. PS is phosphatidylserine, measured in different slices. “Higher” means above each slice’s median change.",
        9.4,
        MUTED,
    )
    write(fig, "associations")


def intervention():
    d = pd.read_csv(HERE / "contact/data/depletion.csv")
    d = d[d.injury == "Spine-PD"]
    effect = pd.read_csv(HERE / "contact/results/depletion_effects.csv")
    effect = effect[effect.injury == "Spine-PD"].set_index("endpoint")
    fig = plt.figure(figsize=(12, 7.3))
    text(
        fig,
        0.05,
        0.956,
        OBS + "    /    RANDOMIZED MOUSE STUDY    •    CANGALAYA ET AL. 2020",
        10,
        TEAL,
        True,
    )
    text(
        fig,
        0.05,
        0.89,
        "Fewer spines disappeared and fewer formed after depletion",
        19,
        BLUE,
        True,
    )
    text(
        fig,
        0.05,
        0.834,
        "Direct laser injury in adult mouse cortex. Each thin line follows one mouse across two imaging sessions, four weeks apart.",
        10.6,
        MUTED,
    )
    for i, (k, title) in enumerate(
        [("loss_pct", "Spine loss"), ("gain_pct", "Spine gain")]
    ):
        a = fig.add_axes([0.09 + i * 0.480, 0.487, 0.364, 0.24])
        a.set(
            xlim=(-0.28, 3.28),
            ylim=(-0.5, 23),
            yticks=[0, 5, 10, 15, 20],
            xticks=[0, 1, 2, 3],
            xticklabels=["Before", "After", "Before", "After"],
        )
        a.yaxis.grid(True, lw=0.6, c=LINE)
        a.tick_params(axis="both", length=0, labelsize=9, pad=5)
        a.set_title(
            title + "  (%)", loc="left", pad=18, fontsize=12, weight="bold", color=BLUE
        )
        for start, (arm, lab, c) in enumerate(
            [("Control", "Control", MUTED), ("PLX", "Depletion", TEAL)]
        ):
            m = d[d.arm == arm].pivot(index="mouse", columns="visit", values=k)[
                ["Pre", "Post"]
            ]
            xx = [2 * start, 2 * start + 1]
            for row in m.to_numpy():
                a.plot(xx, row, c=c, lw=1, alpha=0.46, marker="o", ms=3)
            a.plot(xx, m.mean(), lw=3, c=c, marker="o", ms=6)
            a.text(
                np.mean(xx),
                21.8,
                lab + "  ·  6 mice",
                color=c,
                fontsize=9.7,
                ha="center",
                weight="bold",
            )
        r = effect.loc[k]
        text(
            fig,
            0.09 + 0.48 * i,
            0.418,
            f"Change vs control   {r.diff_change_pp:+.2f} points     Holm p = {r.p_holm:.3f}",
            10.2,
            BLUE,
            True,
        )
    text(
        fig,
        0.05,
        0.365,
        INF
        + "  Heavy lines show means. The loss-minus-gain difference in changes was −1.47 points (adjusted p = 1).",
        9.4,
        MUTED,
    )
    fig.add_artist(
        plt.Line2D(
            [0.05, 0.95], [0.332, 0.332], transform=fig.transFigure, c=LINE, lw=1
        )
    )
    text(
        fig,
        0.05,
        0.294,
        "[IN-SILICO SIMULATION]    /    TWO EXPLANATIONS FOR THE SAME POST-TREATMENT LOSS",
        9.5,
        TEAL,
        True,
    )
    z = pd.read_csv(HERE / "results/same_observations.csv")
    z = z[z.arm == "PLX"].set_index("model")
    for i, (model, title) in enumerate(
        [
            ("failure_prevented", "Fewer contacts fail"),
            ("clearance_delayed", "Failed contacts persist"),
        ]
    ):
        r = z.loc[model]
        y = 0.197 - i * 0.073
        text(fig, 0.05, y, title, 11, BLUE, True)
        text(fig, 0.305, y, f"{100 * r.true_failure:.2f}% fail", 11, BLUE)
        text(fig, 0.475, y, "×", 11, MUTED)
        text(
            fig, 0.52, y, f"{100 * r.prob_cleared_given_failure:.1f}% cleared", 11, BLUE
        )
        text(fig, 0.743, y, "=", 11, MUTED)
        text(fig, 0.798, y, f"{100 * r.predicted_absence:.2f}% absent", 11, AMBER, True)
    text(
        fig,
        0.05,
        0.055,
        "Both examples assume all failed structures disappear in controls (9.13%). Neither example measures functioning synapses.",
        9.8,
        MUTED,
    )
    write(fig, "intervention")


if __name__ == "__main__":
    histories()
    forest()
    intervention()
