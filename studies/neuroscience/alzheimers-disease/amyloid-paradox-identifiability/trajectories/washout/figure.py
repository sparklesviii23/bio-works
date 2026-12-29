"""Static scientific figure. Only the indicated visit markers come from the CSF data."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

import model as m

INK = "#14323B"
TEAL = "#006E69"
RUST = "#A53F17"
GREY = "#657584"
PURPLE = "#724898"
plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 10.2,
        "text.color": INK,
        "axes.labelcolor": INK,
        "xtick.color": GREY,
        "ytick.color": GREY,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.spines.left": False,
        "axes.edgecolor": "#b3c5ca",
        "lines.linewidth": 2.35,
    }
)
fig, axes = plt.subplots(1, 2, figsize=(12.2, 5.75))
fig.subplots_adjust(left=0.06, right=0.968, top=0.715, bottom=0.24, wspace=0.22)
fig.text(
    0.06,
    0.918,
    "What a rise in total protofibrils can hide",
    fontsize=20,
    weight="bold",
)
fig.text(
    0.06,
    0.855,
    "Circles show reported group changes normalized to baseline. Every curve is a model scenario.",
    fontsize=11.4,
)
for ax in axes:
    ax.set_axisbelow(True)
    ax.grid(axis="y", color="#e1e9e9")
    ax.tick_params(length=0, pad=6)
    ax.axhline(1, color="#a4b2b5", linestyle=":", lw=1.6)
    ax.set_ylim(0, 2.2)
    ax.set_yticks([0, 0.5, 1, 1.5, 2], labels=["0", "0.5×", "1×", "1.5×", "2×"])
a, b = axes
a.set_title(
    "A   Same total, different free concentrations",
    loc="left",
    weight="bold",
    pad=16,
    fontsize=12,
)
t = np.linspace(0, 18, 500)
x, y, z = [c.path(t) for c in m.examples()]
a.plot(t, x["total"], color=INK, label="Total PF, release")
a.plot(t, z["total"], color=PURPLE, ls=(0, (2, 2)), lw=2, label="Total PF, no release")
a.plot(t, x["free"], color=RUST, label="Free PF, weak binding")
a.plot(t, y["free"], color=TEAL, label="Free PF, strong binding")
a.plot(t, x["placebo"], color=GREY, ls="--", lw=1.5, label="Placebo interpolation")
for vals, col in [(m.DRUG, INK), (m.PLACEBO, GREY)]:
    a.scatter(m.VISITS, vals, c=col, s=46, zorder=6, edgecolor="white", lw=0.9)
a.set_xlim(0, 18.5)
a.set_xticks(np.arange(0, 19, 3))
a.set_xlabel("Months from baseline", labelpad=8)
b.set_title(
    "B   A brief rise in a separate oligomer pool",
    loc="left",
    weight="bold",
    pad=16,
    fontsize=12,
)
s = np.linspace(0, 1.5, 601)
o = m.oligomers(s, 2.0)
no = m.oligomers(s, 0.0)
b.set_ylim(0.25, 1.4)
b.set_yticks([0.3, 0.5, 0.75, 1, 1.25], labels=["0.3×", "0.5×", "0.75×", "1×", "1.25×"])
b.plot(s, o["local_free"], color=RUST, label="Local free, with release")
b.plot(s, o["lagged_free"], color=PURPLE, ls="--", label="Delayed fluid signal")
b.plot(s, no["local_free"], color=TEAL, label="Local free, no release")
b.fill_between(s, 1, o["local_free"], where=o["local_free"] > 1, color="#FFD9BB")
b.annotate(
    "8.2% above baseline",
    xy=(0.26, 1.082),
    xytext=(0.5, 1.23),
    arrowprops={"arrowstyle": "->", "color": RUST, "connectionstyle": "arc3,rad=.15"},
    color=RUST,
)
b.set_xlim(0, 1.5)
b.set_xticks([0, 0.25, 0.5, 0.75, 1, 1.25, 1.5])
b.set_xlabel("Illustrative months from the binding step", labelpad=8)
for ax in axes:
    ax.legend(
        loc="upper left",
        bbox_to_anchor=(-0.01, -0.225),
        ncol=2,
        frameon=False,
        fontsize=9.1,
        handlelength=2.2,
        columnspacing=1.3,
        handletextpad=0.7,
        borderaxespad=0,
    )
fig.savefig(m.HERE / "results" / "washout.png", dpi=165, facecolor="white")
