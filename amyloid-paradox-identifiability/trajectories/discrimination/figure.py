"""Static scientific figure. All plotted numbers come from the analysis CSVs."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D

from compare import HERE, MAIN, read

ink = "#192f44"
direct = "#007d76"
events = "#cb5818"
soluble = "#795199"
grey = "#657687"


def num(rows, field):
    return np.array([float(r[field]) for r in rows])


def draw():
    plt.rcParams.update(
        {
            "font.family": "DejaVu Sans",
            "font.size": 10.5,
            "axes.spines.top": False,
            "axes.spines.right": False,
            "axes.spines.left": False,
            "text.color": ink,
            "xtick.color": ink,
            "ytick.color": ink,
            "axes.edgecolor": "#b9c9d0",
            "axes.labelcolor": ink,
            "xtick.major.size": 0,
            "ytick.major.size": 0,
            "xtick.major.pad": 7,
            "ytick.major.pad": 6,
        }
    )
    fig, axes = plt.subplots(2, 2, figsize=(13.2, 9.5))
    fig.subplots_adjust(
        left=0.081, right=0.974, bottom=0.14, top=0.794, wspace=0.22, hspace=0.61
    )
    title = "Which changes in injury predict slower decline?"
    fig.text(0.045, 0.946, title, weight="bold", fontsize=21)
    fig.text(
        0.045,
        0.91,
        "Positive CDR-SB differences mean less worsening with treatment. Each model uses the same week 79 clinical result.",
        fontsize=11.4,
    )
    titles = [
        "A    Lecanemab in Clarity AD",
        "B    Lecanemab in Study 201 at week 27",
        "C    Bepranemab at week 80",
        "D    Diranersen at week 76",
    ]
    for ax, ttl in zip(axes.flat, titles):
        ax.set_title(ttl, fontsize=13.1, loc="left", weight="bold", pad=12, color=ink)
        ax.grid(axis="y", color="#e2e8eb", lw=0.8)
        ax.axhline(0, color="#9ba9b2", lw=1)
        ax.set_axisbelow(True)
        ax.set_ylabel("CDR-SB difference", labelpad=7)
    a, b, c, d = axes.flat
    obs = {
        "fmt": "o",
        "capthick": 1.3,
        "capsize": 3.4,
        "lw": 1.4,
        "ms": 6.2,
        "color": ink,
        "mec": "white",
        "mew": 1,
        "zorder": 5,
    }
    timeline = [r for r in read("timing.csv") if r["scenario"] == MAIN]
    study = [r for r in read("clinical201.csv") if r["week"] == "27"]
    doses = np.arange(5)
    models = [
        ("direct", direct, "-", "s", "Direct injury"),
        ("events", events, (0, (3, 3)), "^", "New tau events"),
        ("soluble", soluble, "dotted", "D", "Soluble tau"),
        ("level", grey, "dashdot", "x", "Rapid score reversal"),
    ]
    legend = [Line2D([], [], marker="o", color=ink, ls="", label="Trial estimate")]
    for j, (key, color, ls, marker, lab) in enumerate(models):
        r = [v for v in timeline if v["model"] == key]
        s = [v for v in study if v["model"] == key]
        x = num(r, "week")
        a.plot(x, num(r, "pred"), c=color, ls=ls, lw=2.2 if j != 3 else 1.6)
        b.plot(
            doses + (j - 1) * 0.115,
            num(s, "pred"),
            marker=marker,
            color=color,
            ms=6.7,
            ls="",
        )
        legend.append(Line2D([], [], c=color, marker=marker, ls=ls, label=lab, lw=2))
    r = timeline[:6]
    y = num(r, "observed")
    a.errorbar(x, y, yerr=[y - num(r, "low"), num(r, "high") - y], **obs)
    a.set(xticks=x, xlabel="Week", ylim=(-0.095, 0.712), xlim=(8, 84))
    a.annotate(
        "Calibration",
        xy=(79, 0.451),
        xytext=(37, 0.644),
        color=grey,
        fontsize=9.6,
        arrowprops={"arrowstyle": "->", "color": grey, "shrinkB": 6},
    )
    s = study[:5]
    b.errorbar(doses - 0.23, num(s, "observed"), yerr=1.96 * num(s, "gap_se"), **obs)
    b.set(
        xticks=doses,
        xticklabels=["2.5 / 2", "5 / 4", "5 / 2", "10 / 4", "10 / 2"],
        xlabel="Dose (mg/kg) / weeks between active infusions",
        ylim=(-0.68, 0.56),
        xlim=(-0.5, 4.52),
    )
    fig.legend(
        handles=legend,
        loc="center left",
        bbox_to_anchor=(0.037, 0.867),
        ncol=5,
        frameon=False,
        handlelength=2.6,
    )
    tests = [r for r in read("together.csv") if r["scenario"] == MAIN]
    y = num(tests[::2], "observed")
    points = np.array([0, 1])
    c.errorbar(
        points - 0.08,
        y,
        yerr=[y - num(tests[::2], "low"), num(tests[::2], "high") - y],
        **obs,
    )
    c.vlines(
        points + 0.08,
        num(tests[::2], "predicted"),
        num(tests[1::2], "predicted"),
        colors=events,
        lw=7,
    )
    c.set(
        xticks=points,
        xticklabels=["45 mg/kg", "90 mg/kg"],
        xlim=(-0.49, 1.52),
        ylim=(-0.85, 0.79),
        xlabel="TOGETHER dose group",
    )
    c.text(
        0.5,
        0.91,
        "Orange assumes 33–58% fewer toxic tau events",
        color=events,
        ha="center",
        fontsize=9.7,
        transform=c.transAxes,
    )
    cases = [
        r for r in read("transfer.csv") if r["study"] == "CELIA" and r["week"] == "76"
    ]
    xx = np.arange(3)
    d.errorbar(
        xx - 0.115, num(cases, "observed"), yerr=1.96 * num(cases, "approx_se"), **obs
    )
    d.plot(xx + 0.055, num(cases, "linear"), "D", color=soluble, label="Linear", ms=7)
    d.plot(
        xx + 0.19,
        num(cases, "saturating_2pct"),
        "D",
        color=soluble,
        mfc="white",
        mew=1.5,
        label="Saturating",
        ms=6,
    )
    d.set(
        xticks=xx,
        xticklabels=["60 / 24", "115 / 24", "115 / 12"],
        ylim=(-0.61, 2.1),
        xlim=(-0.44, 2.48),
        xlabel="CELIA dose (mg) / weeks between injections",
    )
    d.legend(
        loc="upper left",
        frameon=False,
        fontsize=9.5,
        ncol=2,
        handletextpad=0.2,
        columnspacing=0.8,
    )
    fig.text(
        0.046,
        0.060,
        "Whiskers show published 95% intervals in A and C and approximate intervals from arm standard errors in B and D.",
        fontsize=10,
        color=grey,
    )
    fig.text(
        0.046,
        0.035,
        "C tests a tau PET assumption. D tests two mappings from total CSF tau. These proxies may miss the toxic species. CELIA is conference evidence.",
        fontsize=10,
        color=grey,
    )
    fig.savefig(HERE / "comparison.png", dpi=154)
    plt.close(fig)


if __name__ == "__main__":
    draw()
