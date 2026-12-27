#!/usr/bin/env python3
"""
Generate Figure 6 (Light & Dark): Within-Person Branch Shifts, Multi-Driver Stacking,
and Retrospective Prediction Audit (merging v1-v8 findings into the unified manuscript).
"""

import pathlib
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec

DST = pathlib.Path("/Users/vii/Projects/bio/bio-works/studies/hematology-oncology/myeloid-malignancies/aml-latency-identifiability/figures")


def make_f6(dark=False):
    if not dark:
        bg, panel, fg, muted, grid, spine = "#FFFFFF", "#F8FAFC", "#0F172A", "#475569", "#E2E8F0", "#CBD5E1"
        teal, navy, rust, amber, slate = "#0D7C66", "#1E3A5F", "#B84A27", "#D97706", "#64748B"
    else:
        bg, panel, fg, muted, grid, spine = "#0B1120", "#111827", "#F1F5F9", "#94A3B8", "#1E293B", "#334155"
        teal, navy, rust, amber, slate = "#2DD4BF", "#60A5FA", "#F87171", "#FBBF24", "#94A3B8"

    fig = plt.figure(figsize=(14.6, 4.7), facecolor=bg)
    gs = gridspec.GridSpec(1, 3, width_ratios=[1.15, 1.15, 1.1], wspace=0.35)

    def style(ax):
        ax.set_facecolor(bg)
        ax.spines["top"].set_visible(False)
        ax.spines["right"].set_visible(False)
        ax.spines["left"].set_color(spine)
        ax.spines["bottom"].set_color(spine)
        ax.tick_params(colors=muted, labelsize=8.8)
        ax.xaxis.label.set_color(fg)
        ax.yaxis.label.set_color(fg)
        ax.grid(axis="y", color=grid, linewidth=0.7)
        ax.set_axisbelow(True)

    # Panel A: Childhood Acquisition vs. Multi-Driver Stacking in UKCTOCS (47 cases vs 46 controls)
    ax = fig.add_subplot(gs[0])
    style(ax)
    cats = ["Inferred Driver\nby Age 20\n(p = 0.405)", "Multiple Drivers\non One Lineage\n(p = 5.96×10⁻⁸)"]
    cases = [32 / 47 * 100.0, 29 / 47 * 100.0]
    ctrls = [26 / 46 * 100.0, 4 / 46 * 100.0]
    x = np.arange(len(cats))
    bw = 0.34
    ax.bar(x - bw/2, cases, bw, color=rust, alpha=0.92, label="Pre-AML Cases (n = 47)")
    ax.bar(x + bw/2, ctrls, bw, color=teal, alpha=0.92, label="Matched Controls (n = 46)")
    for i in range(2):
        ax.text(x[i] - bw/2, cases[i] + 2.0, f"{cases[i]:.1f}%", ha="center", fontsize=8.8, fontweight="bold", color=rust)
        ax.text(x[i] + bw/2, ctrls[i] + 2.0, f"{ctrls[i]:.1f}%", ha="center", fontsize=8.8, fontweight="bold", color=teal)
    ax.set_xticks(x)
    ax.set_xticklabels(cats, fontsize=8.8)
    ax.set_ylim(0, 92)
    ax.set_ylabel("Share of Individuals (%)", fontsize=9.2, fontweight="bold")
    ax.set_title("A. Childhood Origin vs. Multi-Driver Stacking", fontsize=10.2, fontweight="bold", color=fg, pad=10, loc="left")
    ax.legend(loc="upper right", frameon=True, facecolor=panel, edgecolor=spine, fontsize=7.8, labelcolor=fg)

    # Panel B: Within-Person Single-Cell Branch Ratios (Log Scale)
    ax = fig.add_subplot(gs[1])
    style(ax)
    labels_b = [
        "Miles Study\n(IDH1+ / ASXL1\n629× Shift)",
        "GR006 Blood\n(TP53 2-hit / JAK2\n4.66× in 0.7 yr)",
        "SEER Ratio\n(60–64 vs 20–24\n7.18× > 3.25× Cap)",
    ]
    ratios = [629.0, 4.66, 7.18]
    cols_b = [rust, navy, teal]
    x = np.arange(len(labels_b))
    ax.bar(x, ratios, width=0.52, color=cols_b, alpha=0.92)
    ax.axhline(3.25, color=amber, linestyle="--", linewidth=1.6, label="Non-Expanding 2-Hit Cap (3.25×)")
    for i, r in enumerate(ratios):
        ax.text(x[i], r * 1.18, f"{r:.2f}×" if r < 100 else f"{r:.0f}×", ha="center", fontsize=9.0, fontweight="bold", color=cols_b[i])
    ax.set_yscale("log")
    ax.set_ylim(1, 2200)
    ax.set_xticks(x)
    ax.set_xticklabels(labels_b, fontsize=8.2)
    ax.set_ylabel("Relative Fold Change / Incidence Ratio (Log)", fontsize=9.0, fontweight="bold")
    ax.set_title("B. Clonal Takeover & Expansion Lower Bound", fontsize=10.2, fontweight="bold", color=fg, pad=10, loc="left")
    ax.legend(loc="upper right", frameon=True, facecolor=panel, edgecolor=spine, fontsize=7.6, labelcolor=fg)

    # Panel C: Masked Retrospective Prediction Challenges (Honest Replication Record)
    ax = fig.add_subplot(gs[2])
    style(ax)
    ch_labels = [
        "PT-1 Trial\n5-Yr Count Model",
        "PT-1 Trial\nClinical Baseline",
        "Clinical RNA\nSeries 1 (15/18)",
        "Clinical RNA\nSeries 2 (1/5)",
    ]
    ch_vals = [0.837, 0.654, 15/18, 1/5]
    ch_cols = [teal, slate, navy, rust]
    y = np.arange(len(ch_labels))[::-1]
    ax.axvline(0.50, color=muted, linestyle="--", linewidth=1.1)
    ax.barh(y, ch_vals, height=0.55, color=ch_cols, alpha=0.92)
    for yi, v, c in zip(y, ch_vals, ch_cols):
        ax.text(v + 0.02, yi, f"{v:.3f}" if v > 0.25 else f"{v:.2f} (reversed)", va="center", fontsize=8.3, fontweight="bold", color=c)
    ax.set_yticks(y)
    ax.set_yticklabels(ch_labels, fontsize=8.3)
    ax.set_xlim(0, 1.12)
    ax.set_xlabel("AUROC / Directional Agreement Fraction", fontsize=9.0, fontweight="bold")
    ax.set_title("C. Retrospective Forecast & Replication Limits", fontsize=10.2, fontweight="bold", color=fg, pad=10, loc="left")
    ax.grid(axis="x", color=grid, linewidth=0.7)
    ax.grid(axis="y", visible=False)

    fig.suptitle("Within-Person Clonal Dominance, Multi-Driver Stacking, and Retrospective Validation Limits",
                 fontsize=12.6, fontweight="bold", color=fg, y=1.03)
    out = (DST / "dark" / "f6_dark.png") if dark else (DST / "light" / "f6_light.png")
    fig.savefig(out, dpi=240, bbox_inches="tight", facecolor=bg)
    plt.close(fig)


if __name__ == "__main__":
    make_f6(False)
    make_f6(True)
    print("Generated f6_light.png and f6_dark.png cleanly.")
