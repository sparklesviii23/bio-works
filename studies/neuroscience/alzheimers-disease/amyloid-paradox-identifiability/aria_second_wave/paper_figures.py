"""Generate two vector figures from the bounds table and the local JS solver.

Run after node analyze.js. Requires matplotlib and Node.js, without npm packages.
"""
import csv
import json
from pathlib import Path
import subprocess

import matplotlib as mpl
mpl.use("pdf")
import matplotlib.pyplot as plt

HERE = Path(__file__).resolve().parent
RESULTS = HERE / "results"
TEAL, AMBER, PURPLE = "#087471", "#A55506", "#735991"
INK, EDGE = "#203543", "#B6C5CB"
mpl.rcParams.update({
    "font.size": 8.25, "axes.labelsize": 8.5, "axes.labelpad": 3.5,
    "text.color": INK, "axes.labelcolor": INK,
    "xtick.color": INK, "ytick.color": INK, "axes.edgecolor": EDGE,
    "xtick.major.size": 0, "ytick.major.size": 0,
    "axes.spines.top": False, "axes.spines.right": False,
    "axes.spines.left": False, "axes.linewidth": .65,
    "axes.axisbelow": True, "axes.grid": True, "axes.grid.axis": "y",
    "grid.color": "#DDE5E7", "grid.linewidth": .55,
    "lines.linewidth": 1.65, "pdf.fonttype": 42,
})


def save(fig, name):
    fig.savefig(RESULTS / f"{name}.pdf", metadata={"CreationDate": None})
    plt.close(fig)


def bounds():
    with (RESULTS / "matched_replay_bounds.csv").open() as f:
        rows = list(csv.DictReader(f))

    def pct(field):
        return [100 * float(r[field]) for r in rows]

    x = pct("a")
    i = next(i for i, a in enumerate(x) if abs(a - 300/19) < 1e-6)
    fig, ax = plt.subplots(figsize=(6.4, 2.25))
    fig.subplots_adjust(left=.095, right=.97, top=.97, bottom=.212)
    ax.set(xlim=(0, 50.3), ylim=(-2, 63), xticks=range(0, 51, 10),
           yticks=range(0, 61, 10), xlabel="Assumed early share of the total drive, $a$ (%)",
           ylabel="Replay ARIA-E risk (%)")
    ax.axvline(x[i], color=PURPLE, lw=1, ls=(0, (3, 2)))
    ax.text(x[i] - 1, 28, "$a = 3/19$", ha="right", va="center", color=PURPLE)
    for field, label, y, color, fill, precision in [
        ("case", "Prior ARIA-E", 39, AMBER, "#F6D7AC", 1),
        ("noEvent", "Previously event-free", 14, TEAL, "#A7DDD7", 2),
    ]:
        lo, hi = pct(field + "Lower"), pct(field + "Upper")
        ax.fill_between(x, lo, hi, color=fill, lw=0)
        for v in [lo, hi]:
            ax.plot(x, v, color=color, lw=1)
        ax.plot([x[i], x[i]], [lo[i], hi[i]], "o-", color=color, ms=3, lw=1.5)
        ax.text(x[i]+1, y+1.6, label, weight="bold", color=color, va="bottom", bbox={"facecolor":"white", "pad":0.4, "edgecolor":"none"})
        ax.text(x[i]+1, y, f"{lo[i]:.{precision}f}–{hi[i]:.{precision}f}%",
                color=color, va="top", bbox={"facecolor":"white", "pad":0.4, "edgecolor":"none"})
    save(fig, "bounds")


def peaks():
    # Invoke the same solver used by the browser. The no-adaptation setting
    # fits both peak means by varying only drainage and wall recovery.
    script = """
        const sim = require('./micro/micro.js');
        const fit = require('./micro/contrasts.js').matchPeaks();
        console.log(JSON.stringify([{}, fit.options].map(opt => {
          const points = sim(opt).slice(0,53);
          const peak = points.reduce((a,b) => a.edema >= b.edema ? a : b);
          return {mean: points.map(p=>p.edema), peak};
        })));
    """
    data = json.loads(subprocess.check_output(["node", "-e", script], cwd=HERE))
    fig, (a, b) = plt.subplots(1, 2, figsize=(6.4, 2.3))
    fig.subplots_adjust(left=.093, right=.968, top=.817, bottom=.215, wspace=.34)
    for item, name, color, line in zip(data, ["Acquired protection", "No acquired protection"],
                                       [TEAL, AMBER], ["-", (0, (3.3, 1.7))]):
        p = item["peak"]
        a.plot(range(53), item["mean"], color=color, ls=line, label=name)
        a.plot(p["week"], p["edema"], "o", ms=3, color=color)
        b.plot(p["radii"], p["profile"], color=color, ls=line)
    a.set(xlim=(0, 52), ylim=(0, 1.95), xticks=[0, 13, 26, 39, 52],
          yticks=[0, .5, 1, 1.5], ylabel="Mean excess fluid (%)", xlabel="Weeks since first exposure")
    b.set(xlim=(0, 200), ylim=(0, 6), xticks=range(0, 201, 50),
          yticks=range(0, 7, 2), ylabel="Local excess fluid (%)", xlabel="Distance from vessel wall (µm)")
    b.text(196, 5.85, "At each mean peak", ha="right", va="top", color=PURPLE)
    fig.legend(loc="upper center", ncols=2, frameon=False, handlelength=2.8, columnspacing=2.8)
    save(fig, "peaks")


if __name__ == "__main__":
    bounds()
    peaks()
