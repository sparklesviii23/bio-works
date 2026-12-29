"""Plot the measured biopsy features separately from the constrained overlaps."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D


def render(here, ledger, rows, totals):
    colors = ("#00796F", "#506483")
    text, faint = "#172F46", "#DCE6EC"
    plt.rcParams.update(
        {
            "font.family": "DejaVu Sans",
            "font.size": 10.2,
            "axes.labelcolor": text,
            "axes.labelpad": 8,
            "text.color": text,
            "axes.edgecolor": faint,
            "axes.axisbelow": True,
            "xtick.color": "#425C70",
            "ytick.color": text,
            "xtick.major.size": 0,
            "ytick.major.size": 0,
            "axes.spines.top": False,
            "axes.spines.right": False,
            "axes.spines.left": False,
            "pdf.fonttype": 42,
        }
    )
    fig = plt.figure(figsize=(12, 5.75))
    fig.text(
        0.037,
        0.917,
        "Vessel injury accompanies signs of plaque removal in CAA-ri",
        fontsize=18,
        weight="bold",
    )
    fig.text(0.037, 0.845, "Human brain biopsies", weight="bold", fontsize=11.5)
    for x, label, col in zip(
        [0.264, 0.60],
        ["CAA-related inflammation (25)", "Other cerebral amyloid angiopathy (59)"],
        colors,
    ):
        fig.add_artist(Line2D([x], [0.851], marker="o", ms=9, color=col, transform=fig.transFigure))
        fig.text(x + 0.014, 0.845, label, fontsize=11.2)
    axes = [fig.add_axes([0.19, 0.25, 0.268, 0.42]), fig.add_axes([0.683, 0.25, 0.268, 0.42])]
    for ax, left, title, tag in zip(
        axes,
        [0.037, 0.51],
        ["Individual findings", "How often can findings coincide?"],
        ["[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY]", "[INFERRED PHYSICAL BOUND]"],
    ):
        ax.set_xlim(-2, 102)
        ax.set_xticks([0, 20, 40, 60, 80, 100])
        ax.set_xlabel("Share of biopsies (%)")
        ax.grid(axis="x", lw=0.8, color=faint)
        fig.text(left, 0.748, title, weight="bold", fontsize=13.2)
        fig.text(left, 0.708, tag, fontsize=8.5, color="#455E70")
    left, right = axes
    left.set_ylim(-0.5, 2.5)
    left.set_yticks([2, 1, 0], ["Plaque removal\nmorphology", "Vessel injury", "Capillary amyloid"])
    for y, k in zip([2, 1, 0], ["clear", "vessel", "cap"]):
        for i, col in enumerate(colors):
            names = ["ri_" + k] if i == 0 else ["control1_" + k, "control2_" + k]
            a, n, _ = totals(ledger, *names)
            x = 100 * a / n
            yy = y + (0.16 if i == 0 else -0.16)
            left.plot(x, yy, color=col, marker="o", ms=8)
            left.text(
                x - 4 if x > 60 else x + 4,
                yy,
                f"{a}/{n}",
                ha="right" if x > 60 else "left",
                va="center",
                color=col,
                weight="bold",
            )
    bounds = {r["key"]: r for r in rows}
    right.set_ylim(-0.53, 1.52)
    right.set_yticks(
        [1, 0], ["Plaque removal signs\nand vessel injury", "Both findings and\ncapillary amyloid"]
    )
    n = totals(ledger, "ri_clear")[2]
    m = totals(ledger, "control1_clear", "control2_clear")[2]
    for y, k in [(1, "clear_vessel"), (0, "clear_vessel_cap")]:
        ri = bounds["overlap_" + k]
        delta = bounds["gap_" + k]
        intervals = [
            (ri["low"], ri["high"], n),
            (
                round((ri["high"] / n - delta["high"]) * m),
                round((ri["low"] / n - delta["low"]) * m),
                m,
            ),
        ]
        for i, ((a, b, N), col) in enumerate(zip(intervals, colors)):
            yy = y + (0.13 if i == 0 else -0.23)
            lo, hi = 100 * a / N, 100 * b / N
            right.plot([lo, hi], [yy, yy], color=col, marker="|", mew=2, ms=12, lw=3)
            right.text(
                (lo + hi) / 2,
                yy + 0.09,
                f"{a}–{b} of {N}",
                ha="center",
                va="bottom",
                fontsize=10,
                color=col,
                weight="bold",
            )
    fig.add_artist(Line2D([0.037, 0.958], [0.121, 0.121], color=faint, transform=fig.transFigure))
    fig.text(
        0.037,
        0.076,
        "[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY]  Norton et al., Table 2. Four comparison biopsies lacked capillary assessment.",
        fontsize=9.3,
    )
    fig.text(
        0.037,
        0.032,
        "[INFERRED PHYSICAL BOUND]  Bars span all overlaps allowed by the counts. They do not measure timing, flow or sampling uncertainty.",
        fontsize=9.3,
    )
    fig.savefig(here / "pathology.png", dpi=210)
    fig.savefig(here / "pathology.pdf")
    plt.close(fig)
