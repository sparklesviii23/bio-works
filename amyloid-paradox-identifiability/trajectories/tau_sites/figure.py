"""Generate the analysis figure from the local data and fitted trajectories."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D

import candidates as c

INK = "#172F41"
MUTED = "#486075"
GRID = "#DEE6E9"
BLUE = "#2B61AC"
TEAL = "#00746D"
GOLD = "#C36A15"
PURPLE = "#805194"
CSET = [GOLD, TEAL, BLUE, PURPLE]
LABELS = ["Brief pulse", "Sustained rise", "Rise from 30 min", "Pre-existing state"]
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


def panel(ax, title, note, horizontal=False):
    ax.text(0, 1.18, title, weight="bold", size=15, transform=ax.transAxes)
    ax.text(0, 1.075, note, size=10.5, color=MUTED, transform=ax.transAxes)
    ax.grid(axis="x" if horizontal else "y", color=GRID, lw=0.85)
    ax.tick_params(pad=6)


def draw():
    f = plt.figure(figsize=(14.5, 10.6))
    f.text(
        0.056,
        0.95,
        "Which tau change could matter in the first hour?",
        fontsize=24,
        weight="bold",
    )
    f.text(
        0.056,
        0.91,
        "Ser262 is a candidate for vulnerability. Tyr29 changes rapidly. The human studies did not isolate the cause of the activity loss.",
        fontsize=13,
        color=MUTED,
    )
    a = f.add_axes([0.09, 0.537, 0.36, 0.25])
    b = f.add_axes([0.586, 0.537, 0.36, 0.25])
    d = f.add_axes([0.09, 0.139, 0.36, 0.25])
    e = f.add_axes([0.586, 0.139, 0.36, 0.25])
    panel(
        a,
        "A   Human neurons after amyloid exposure",
        "Each dot represents one tau isoform. Bars show approximate SEM.",
    )
    a.axhline(0, color=MUTED, lw=0.9)
    forms, _ = c.isoforms()
    data = {
        (r["state"], r["condition"]): float(r["sem"])
        for r in c.read("../human_factorial/neurons.csv")
        if r["figure"] == "B5BC"
    }
    for r in forms:
        form, x, y = r["form"], r["x"], r["loss"]
        col = TEAL if form in ("1N4R", "2N4R") else "#8095A3"
        err = np.hypot(data[form, "control"], data[form, "amyloid"])
        a.errorbar(
            x,
            y,
            xerr=r["se_x"],
            yerr=err,
            fmt="o",
            ms=7,
            lw=1.6,
            color=col,
            mec="white",
            mew=0.7,
        )
        if form in ("1N4R", "2N4R"):
            a.annotate(
                form,
                (x, y),
                xytext=(-58, 8) if form == "1N4R" else (23, -5),
                textcoords="offset points",
                weight="bold",
                color=col,
            )
    bound = float(c.read("results/priming.csv")[0]["predicted_min_2N4R_pp"])
    x2 = next(r["x"] for r in forms if r["form"] == "2N4R")
    a.scatter([x2], [bound], s=60, facecolor="white", edgecolor=GOLD, lw=2, marker="D")
    a.plot([x2, x2], [1.2, bound - 1], ls=":", c=GOLD)
    a.text(
        0.51,
        bound + 1,
        "Predicted drop for 2N4R\nunder a proportional model",
        size=10,
        color=GOLD,
        va="bottom",
    )
    a.set(
        xlim=(0, 11.8),
        ylim=(-10, 21),
        xlabel="Basal pSer262 signal relative to wild type (×)",
        ylabel="Drop in active neurons (pp)",
    )
    panel(
        b,
        "B   Soluble tau in human brain tissue",
        "Selected sites in postmortem tissue. Two donors per group.",
        True,
    )
    h = {r["site"]: r for r in c.read("horie.csv")}
    sites = ["S262", "S356", "S396", "T217", "T231", "T181", "S404"]
    for i, site in enumerate(sites):
        v = [float(h[site][k]) for k in ("control_pct", "AD_pct")]
        b.plot(v, [i, i], c="#A1B3BF", lw=2)
        b.scatter(v[0], i, s=51, facecolor="white", edgecolor=INK, lw=1.5, zorder=3)
        b.scatter(v[1], i, s=40, facecolor=TEAL, zorder=3)
    b.set(
        xscale="log",
        xlim=(0.004, 105),
        ylim=(6.55, -0.65),
        yticks=range(7),
        yticklabels=["p" + s for s in sites],
        xlabel="Phosphorylated at each site (%, log scale)",
    )
    b.set_xticks([0.01, 0.1, 1, 10, 100], ["0.01", "0.1", "1", "10", "100"])
    b.minorticks_off()
    b.legend(
        handles=[
            Line2D([], [], marker="o", mfc="white", mec=INK, ls="", label="Control"),
            Line2D([], [], marker="o", color=TEAL, ls="", label="Alzheimer’s"),
        ],
        fontsize=10,
        loc="upper right",
        borderaxespad=0.1,
        handletextpad=0.1,
    )
    panel(
        d,
        "C   Four simulated ways to fit the same loss",
        "Each curve was fitted to the 14.92 pp difference at 60 minutes.",
    )
    sc = c.read("results/scenarios.csv")
    for mode, col, lab in zip(c.PROFILES, CSET, LABELS):
        vals = [
            float(r["loss_now_pp"])
            for r in sc
            if r["mode"] == mode and int(r["reference"])
        ]
        d.plot(range(61), vals, color=col, lw=2.7, label=lab)
    d.plot(60, c.V["excess"], "o", color=INK, ms=7)
    d.axvline(10, ls=":", color=MUTED)
    d.set(
        xlabel="Minutes since amyloid exposure",
        ylabel="Tau-dependent activity loss (pp)",
        ylim=(0, 20),
        xlim=(0, 61),
        yticks=[0, 5, 10, 15, 20],
    )
    panel(
        e,
        "D   Switch off the induced change at 10 min",
        "Lines span model assumptions. Dots show reference scenarios.",
        True,
    )
    windows = c.read("results/windows.csv")
    for i, (mode, col) in enumerate(zip(c.PROFILES, CSET)):
        r = next(r for r in windows if r["mode"] == mode and r["minute"] == "10")
        y = float(r["rescue_pp"])
        lo, hi = float(r["min_rescue_pp"]), float(r["max_rescue_pp"])
        e.plot([lo, hi], [i, i], lw=6, alpha=0.38, color=col, solid_capstyle="round")
        e.scatter(y, i, s=68, c=col, zorder=4)
        left = hi > 12
        e.text(
            lo - 0.5 if left else hi + 0.5,
            i,
            f"{y:.1f}",
            va="center",
            ha="right" if left else "left",
            weight="bold",
            color=col,
        )
    e.set(
        yticks=range(4),
        yticklabels=LABELS,
        ylim=(3.55, -0.55),
        xlim=(-0.5, 15.8),
        xticks=[0, 3, 6, 9, 12, 15],
        xlabel="Activity loss prevented by 60 minutes (pp)",
    )
    for tick, col in zip(e.get_yticklabels(), CSET):
        tick.set_color(col)
        tick.set_fontweight("bold")
    f.text(
        0.057,
        0.048,
        "pp = percentage points. The brief pulse peaks at minute 1, as reported for pTyr29 in human cells. Its duration and the other curves are assumptions.",
        size=10,
        color=MUTED,
    )
    f.text(
        0.057,
        0.025,
        "Human data from Buchholz et al. (2025), Figs. 4–5, Horie et al. (2020), Table S1, and Williamson et al. (2002), Fig. 5. Activity is a calcium-imaging proxy.",
        size=10,
        color=MUTED,
    )
    f.savefig(c.HERE / "comparison.png", dpi=180)
    plt.close(f)


if __name__ == "__main__":
    draw()
