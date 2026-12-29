"""One-page visual summary of the conditional week-27 test."""

import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

from pathways import GAP, HIGH, LOW

out = Path(__file__).resolve().parent / "results"
r = json.loads((out / "summary.json").read_text())["reference"]
ink, direct, tau = "#172e37", "#006e66", "#a34421"
rows = [
    ("Large protofibrils", "large", direct),
    ("Small protofibrils", "small", direct),
    ("Rat spine attachment, IC₅₀ 8.2 nM", "attachment_8.2", direct),
    ("Crosslinked Aβ42, 8–12 units", "high", direct),
    ("Crosslinked Aβ42, 2–3 units", "low", direct),
    ("Total tau, immediate growth arrest", "tau_instant_stock_0", tau),
    ("Total tau, plaque-driven", "tau_plaque_stock_0", tau),
    ("New events, plaque-driven", "tau_plaque_events_28", tau),
    ("New events, free amyloid-driven", "tau_small_events_28", tau),
    ("Soluble tau, free amyloid-driven", "tau_small_soluble_28", tau),
]
fig = plt.figure(figsize=(12, 7.15), facecolor="white")
fig.text(
    0.032,
    0.93,
    "Which mechanisms can reach the week 27 gap?",
    fontsize=20,
    color=ink,
    weight="bold",
)
fig.text(
    0.032,
    0.875,
    "Each calculation gives one pathway all of the placebo group’s worsening. Dots are simulated CDR-SB differences.",
    fontsize=12,
    color=ink,
)
ax = fig.add_axes([0.372, 0.19, 0.456, 0.586])
ax.set_xlim(-0.01, 0.57)
ax.set_ylim(-0.3, 11.55)
ax.axvspan(LOW[1], HIGH[1], color="#fff3cd")
ax.axvline(GAP[1], color=ink, linewidth=1.6)
ax.text(
    GAP[1],
    11.95,
    "Trial mean  0.172",
    ha="center",
    fontsize=11,
    color=ink,
    weight="bold",
)
for x, txt in (
    (-0.425, "ASSUMED SOURCE OF INJURY"),
    (0.592, "GAP"),
    (0.69, "SHARE NEEDED"),
):
    ax.text(
        x,
        11.95,
        txt,
        fontsize=9.3,
        color=ink,
        ha="left" if x < 0 else "center",
        weight="bold",
    )
ticks = np.arange(0, 0.6, 0.1)
ax.set_xticks(ticks)
ax.tick_params(axis="x", colors="#53656d", length=0, labelsize=10, pad=6)
ax.grid(axis="x", color="#daDFdf", linewidth=0.75)
ax.set_yticks([])
ax.spines[:].set_visible(False)
for y, txt, c in [
    (11, "DIRECT AMYLOID EFFECT", direct),
    (4.95, "TAU-MEDIATED EFFECT", tau),
]:
    ax.text(-0.425, y, txt, va="center", fontsize=10, color=c, weight="bold")
for i, (txt, key, c) in enumerate(rows):
    y = 10 - i - (1.07 if i >= 5 else 0)
    x = r[key]["cap27"]
    ax.text(-0.425, y, txt, fontsize=11.2, va="center", color=ink)
    ax.plot([0, x], [y, y], color=c, alpha=0.72, linewidth=2, solid_capstyle="round")
    ax.scatter([x], [y], s=83, color=c, edgecolor="white", linewidth=1, zorder=3)
    ax.text(
        0.592,
        y,
        f"{x:.3f}",
        va="center",
        ha="center",
        fontsize=11.2,
        weight="bold",
        color=c,
    )
    frac = r[key]["fraction27"]
    ax.text(
        0.69,
        y,
        f"{frac:.1%}" if frac <= 1 else ">100%",
        va="center",
        ha="center",
        fontsize=11,
        color=ink,
    )
fig.text(
    0.032,
    0.087,
    "Shading shows the trial’s marginal 95% interval (0.049–0.294). Over 100% means the model misses the mean even at full share.",
    color=ink,
    fontsize=10.4,
)
fig.text(
    0.032,
    0.046,
    "Free amyloid uses small protofibrils. Event and soluble pathways include a 28-day lag. No clinical side-effect penalty is assumed.",
    color=ink,
    fontsize=10.4,
)
fig.savefig(out / "week27.png", dpi=154)
