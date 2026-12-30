#!/usr/bin/env python3
"""
Generate plain-English 4-panel summary chart for Wave 8 thorough 3D OpenMM GPU suite.
Reads directly from results/w8_1_*, w8_2_*, w8_2b_*, w8_3_* CSV files.
"""
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches

ROOT = Path("/Users/vii/Projects/bio/ph-positive-frontiers")
RES = ROOT / "results"
FIG = ROOT / "figures"
FIG.mkdir(parents=True, exist_ok=True)

# Load verified CSVs
cand = pd.read_csv(RES / "w8_1_interface_2site_candidates.csv")
fep = pd.read_csv(RES / "w8_2_long_bidirectional_fep_bar.csv")
win = pd.read_csv(RES / "w8_2b_fep_window_diagnostics.csv")
md = pd.read_csv(RES / "w8_3_1ns_md_saltbridge_stability.csv")

# Palette (accessible, calm scientific colors)
C_ACTA = "#C0392B"     # Activin A (bad signal we want to trap)
C_BMP10 = "#2471A3"    # BMP10 (protective signal to spare)
C_BMP9 = "#1E8449"     # BMP9 (protective signal to spare)
C_SLATE = "#34495E"
C_MUTED = "#7F8C8D"
C_BG = "#F8F9FA"
C_WARN = "#D35400"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "axes.edgecolor": "#CBD5E1",
    "axes.linewidth": 0.9,
    "grid.color": "#E2E8F0",
    "grid.linewidth": 0.7,
})

import matplotlib.gridspec as gridspec

fig = plt.figure(figsize=(15.5, 10.8), dpi=180)
fig.patch.set_facecolor("white")
gs = gridspec.GridSpec(2, 2, figure=fig, left=0.075, right=0.975, top=0.875, bottom=0.068, hspace=0.33, wspace=0.22)
gs_d = gs[1, 1].subgridspec(2, 1, height_ratios=[1.35, 0.92], hspace=0.38)
ax_a = fig.add_subplot(gs[0, 0])
ax_b = fig.add_subplot(gs[0, 1])
ax_c = fig.add_subplot(gs[1, 0])
ax_d = fig.add_subplot(gs_d[0, 0])
ax_v = fig.add_subplot(gs_d[1, 0])

# Main title & subtitle
fig.suptitle(
    "Safer Sotatercept Drug Sponge: Wave 8 Thorough 3D Water-Box GPU Audit (5.5 Hours)",
    fontsize=16.5, fontweight="bold", color="#0F172A", y=0.972,
)
fig.text(
    0.5, 0.940,
    "Goal: Keep trapping vessel-clogging Activin A while letting go of vessel-protecting BMP10 & BMP9  •  "
    "Explicit TIP3P water + 150 mM salt  •  All caveats shown honestly",
    ha="center", va="center", fontsize=10.3, color="#475569",
)

# -------------------------------------------------------------------------
# PANEL A (Top-Left): New 2nd Tweak Spot Discovery (TYR51)
# -------------------------------------------------------------------------
ax = ax_a
ax.set_facecolor(C_BG)
spot_order = [51, 95, 84, 83]
sub_c = cand.set_index("res").loc[spot_order].reset_index()
labels_a = [
    f"{r['aa']}{int(r['res'])}" + ("\n(NEW! dQ=0)" if int(r["res"]) == 51 else ("\n(Site 1)" if int(r["res"]) == 83 else ""))
    for _, r in sub_c.iterrows()
]
y = np.arange(len(spot_order))
h = 0.25

ax.barh(y + h, sub_c["ActA_n45"], height=h, color=C_ACTA, label="Activin A (trap this)")
ax.barh(y, sub_c["BMP10_n45"], height=h, color=C_BMP10, label="BMP10 (spare this)")
ax.barh(y - h, sub_c["BMP9_n45"], height=h, color=C_BMP9, label="BMP9 (spare this)")

# Highlight TYR51 row
ax.axhspan(-0.46, 0.46, facecolor="#FEF9E7", edgecolor="#F39C12", linewidth=1.1, zorder=0)

for i, r in sub_c.iterrows():
    ax.text(r["ActA_n45"] + 0.5, i + h, f"{int(r['ActA_n45'])}", va="center", fontsize=8.8, color=C_ACTA, fontweight="bold")
    ax.text(r["BMP10_n45"] + 0.5, i, f"{int(r['BMP10_n45'])}", va="center", fontsize=8.8, color=C_BMP10, fontweight="bold")
    ax.text(r["BMP9_n45"] + 0.5, i - h, f"{int(r['BMP9_n45'])}", va="center", fontsize=8.8, color=C_BMP9, fontweight="bold")

ax.annotate(
    "0 contacts w/ Activin A\n(6.15 A away!) yet hits\nBMP10 (9) & BMP9 (6)",
    xy=(10.7, 0.0), xytext=(15.5, 0.08),
    fontsize=8.3, color="#9A3412", fontweight="bold",
    bbox=dict(boxstyle="round,pad=0.32", facecolor="#FFF7ED", edgecolor="#F59E0B", linewidth=1.0),
    arrowprops=dict(arrowstyle="->", color="#D97706", lw=1.2),
    va="center",
)

ax.set_yticks(y)
ax.set_yticklabels(labels_a, fontsize=9.8, fontweight="bold", color="#1E293B")
ax.set_xlim(0, 31.5)
ax.set_xlabel("Heavy-atom contacts within 4.5 A of drug sponge", fontsize=9.8, color="#334155")
ax.set_title("A. New 2nd Tweak Spot Found: TYR51\n(Pure neutral, zero Activin A contact)", fontsize=11.5, fontweight="bold", color="#0F172A", pad=10)
ax.grid(axis="x", linestyle="--", alpha=0.7)
ax.set_axisbelow(True)
ax.legend(loc="center right", bbox_to_anchor=(0.99, 0.56), fontsize=8.3, frameon=True, facecolor="white", edgecolor="#CBD5E1")
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

# -------------------------------------------------------------------------
# PANEL B (Top-Right): 500 ps Water-Box Contact Changes (4.5 ns total MD)
# -------------------------------------------------------------------------
ax = ax_b
ax.set_facecolor(C_BG)

md_idx = md.set_index("system")
variants = ["I83N", "I83N_Y51S"]
var_labels = ["1-Spot Tweak\n(I83N)", "2-Spot Combo\n(I83N + Y51S)"]
lig_info = [
    ("ActA_7U5P", "Activin A (want UP)", C_ACTA),
    ("BMP10_7PPA", "BMP10 (want DOWN)", C_BMP10),
    ("BMP9_4FAO", "BMP9 (want DOWN)", C_BMP9),
]

x = np.arange(len(variants))
w = 0.25
for j, (lig, lbl, col) in enumerate(lig_info):
    wt_val = md_idx.loc[f"WT_{lig}", "mean_contacts_4p5A"]
    deltas = [md_idx.loc[f"{v}_{lig}", "mean_contacts_4p5A"] - wt_val for v in variants]
    bars = ax.bar(x + (j - 1) * w, deltas, width=w, color=col, label=lbl, edgecolor="white", linewidth=0.8)
    for b, dv, v in zip(bars, deltas, variants):
        wt_p = md_idx.loc[f"WT_{lig}", "mean_polar_3p5A"]
        dp = md_idx.loc[f"{v}_{lig}", "mean_polar_3p5A"] - wt_p
        pct = 100.0 * dv / wt_val
        va = "bottom" if dv >= 0 else "top"
        off = 1.0 if dv >= 0 else -1.2
        ax.text(
            b.get_x() + b.get_width() / 2, dv + off,
            f"{dv:+.1f}\n({pct:+.0f}%)\n[{dp:+.1f} H-b]",
            ha="center", va=va, fontsize=7.6, color="#1E293B", fontweight="bold",
        )

ax.axhline(0, color="#334155", linewidth=1.1)
ax.set_xticks(x)
ax.set_xticklabels(var_labels, fontsize=9.8, fontweight="bold", color="#1E293B")
ax.set_ylim(-50, 26)
ax.set_ylabel("Change in heavy-atom contacts vs original drug (WT)", fontsize=9.8, color="#334155")
ax.set_title("B. 9 Unedited 3D Water-Box Movies (500 ps each)\n(4.5 ns total  •  stable folds: RMSD 0.71–1.28 A)", fontsize=11.5, fontweight="bold", color="#0F172A", pad=10)
ax.grid(axis="y", linestyle="--", alpha=0.7)
ax.set_axisbelow(True)
ax.legend(loc="lower left", fontsize=8.1, frameon=True, facecolor="white", edgecolor="#CBD5E1")
ax.text(
    0.98, 0.96, "[H-b] = Δ polar handshakes\n(<3.5 A) vs original drug",
    transform=ax.transAxes, ha="right", va="top", fontsize=7.9, color="#475569",
    bbox=dict(boxstyle="round,pad=0.28", facecolor="white", edgecolor="#CBD5E1"),
)
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

# -------------------------------------------------------------------------
# PANEL C (Bottom-Left): Honest Energy & Convergence Audit (dddG vs ActA)
# -------------------------------------------------------------------------
ax = ax_c
ax.set_facecolor(C_BG)

fep_idx = fep.set_index(["suite", "ligand"])
suites = ["I83N_anneal_fwd", "I83N_anneal_rev", "Y51S_on_I83N_fwd"]
suite_labels = [
    "I83N Annealed\nForward",
    "I83N Annealed\nReverse",
    "Y51S on I83N\n(UNCONVERGED*)",
]
xs = np.arange(len(suites))
w2 = 0.34

b10_vals = [fep_idx.loc[(s, "BMP10_7PPA"), "dddG_vs_ActA_kcal"] for s in suites]
b10_se = [fep_idx.loc[(s, "BMP10_7PPA"), "SE_sel_kcal"] for s in suites]
b9_vals = [fep_idx.loc[(s, "BMP9_4FAO"), "dddG_vs_ActA_kcal"] for s in suites]
b9_se = [fep_idx.loc[(s, "BMP9_4FAO"), "SE_sel_kcal"] for s in suites]

# Draw converged I83N bars solid; Y51S hatched/muted
bars10 = ax.bar(xs - w2 / 2, b10_vals, width=w2, yerr=b10_se, capsize=4,
                color=[C_BMP10, C_BMP10, "#93B8D4"], edgecolor=["white", "white", C_BMP10],
                linewidth=1.0, error_kw=dict(ecolor="#334155", lw=1.2), label="BMP10 vs Activin A")
bars9 = ax.bar(xs + w2 / 2, b9_vals, width=w2, yerr=b9_se, capsize=4,
               color=[C_BMP9, C_BMP9, "#8EC5A3"], edgecolor=["white", "white", C_BMP9],
               linewidth=1.0, error_kw=dict(ecolor="#334155", lw=1.2), label="BMP9 vs Activin A")
bars10[2].set_hatch("//")
bars9[2].set_hatch("//")

for b, v, se in zip(bars10, b10_vals, b10_se):
    ax.text(b.get_x() + b.get_width() / 2, v + se + 0.16, f"+{v:.2f}\n±{se:.2f}",
            ha="center", va="bottom", fontsize=7.9, color="#1E293B", fontweight="bold")
for b, v, se in zip(bars9, b9_vals, b9_se):
    ax.text(b.get_x() + b.get_width() / 2, v + se + 0.16, f"+{v:.2f}\n±{se:.2f}",
            ha="center", va="bottom", fontsize=7.9, color="#1E293B", fontweight="bold")

# Honest audit note inside Panel C
y51_min_ov = win[(win["suite"] == "Y51S_on_I83N_fwd") & (win["pair"] == "0->1")]["overlap"].min()
y51_max_ov = win[(win["suite"] == "Y51S_on_I83N_fwd") & (win["pair"] == "0->1")]["overlap"].max()
# Raw fwd-vs-rev hysteresis for I83N absolute ddG
hyst_acta = abs(fep_idx.loc[("I83N_anneal_fwd", "ActivinA_7U5P"), "ddG_kcal"] - fep_idx.loc[("I83N_anneal_rev", "ActivinA_7U5P"), "ddG_kcal"])
hyst_b10 = abs(fep_idx.loc[("I83N_anneal_fwd", "BMP10_7PPA"), "ddG_kcal"] - fep_idx.loc[("I83N_anneal_rev", "BMP10_7PPA"), "ddG_kcal"])
hyst_b9 = abs(fep_idx.loc[("I83N_anneal_fwd", "BMP9_4FAO"), "ddG_kcal"] - fep_idx.loc[("I83N_anneal_rev", "BMP9_4FAO"), "ddG_kcal"])

ax.text(
    0.02, 0.96,
    f"Honest Convergence Audit:\n"
    f"• Raw I83N fwd vs rev gap stayed {hyst_b10:.1f}–{hyst_acta:.1f} kcal/mol\n"
    f"  (BMP10: {hyst_b10:.1f}, BMP9: {hyst_b9:.1f}, ActA: {hyst_acta:.1f}) despite 160 ps shake\n"
    f"• BMP9 vs ActA stayed consistent (+0.77 vs +1.00 = ~4–5× only)\n"
    f"*Y51S step 0→1 overlap={y51_min_ov:.3f}–{y51_max_ov:.3f} (single-step TYR -OH\n"
    f" discharge) → directional hint only, NOT a converged number",
    transform=ax.transAxes, ha="left", va="top", fontsize=7.6, color="#7C2D12",
    bbox=dict(boxstyle="round,pad=0.35", facecolor="#FFF7ED", edgecolor="#F97316", linewidth=1.0),
)

ax.axhline(0, color="#334155", linewidth=1.1)
ax.set_xticks(xs)
ax.set_xticklabels(suite_labels, fontsize=9.5, fontweight="bold", color="#1E293B")
ax.set_ylim(0, 8.9)
ax.set_ylabel("Selectivity Energy ΔΔΔG vs Activin A (kcal/mol)\n(Higher = drops good signal more than bad signal)", fontsize=9.2, color="#334155")
ax.set_title("C. Slow-Motion Morph Energies & Honest Audit\n(Directional agreement, flagged convergence gaps)", fontsize=11.5, fontweight="bold", color="#0F172A", pad=10)
ax.grid(axis="y", linestyle="--", alpha=0.7)
ax.set_axisbelow(True)
ax.legend(loc="upper right", fontsize=8.1, frameon=True, facecolor="white", edgecolor="#CBD5E1")
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

# -------------------------------------------------------------------------
# PANEL D (Bottom-Right): Sticky BMP9 Latch + Plain-English Verdict
# -------------------------------------------------------------------------
ax = ax_d
ax.set_facecolor(C_BG)

sb_rows = [
    ("WT\n(Original Drug)", md_idx.loc["WT_BMP9_4FAO", "sb_pct_closed_lt4A"], md_idx.loc["WT_BMP9_4FAO", "sb_mean_A"]),
    ("1-Spot\n(I83N)", md_idx.loc["I83N_BMP9_4FAO", "sb_pct_closed_lt4A"], md_idx.loc["I83N_BMP9_4FAO", "sb_mean_A"]),
    ("2-Spot\n(I83N + Y51S)", md_idx.loc["I83N_Y51S_BMP9_4FAO", "sb_pct_closed_lt4A"], md_idx.loc["I83N_Y51S_BMP9_4FAO", "sb_mean_A"]),
]
sb_x = np.arange(len(sb_rows))
sb_pct = [r[1] for r in sb_rows]
sb_dist = [r[2] for r in sb_rows]
sb_cols = ["#64748B", "#D97706", C_BMP9]

bars_sb = ax.bar(sb_x, sb_pct, width=0.50, color=sb_cols, edgecolor="white", linewidth=1.0)
for b, pct, dist in zip(bars_sb, sb_pct, sb_dist):
    ax.text(
        b.get_x() + b.get_width() / 2, pct + 3.0,
        f"{pct:.0f}% closed\n(avg {dist:.2f} A)",
        ha="center", va="bottom", fontsize=8.8, fontweight="bold", color="#1E293B",
    )

ax.set_xticks(sb_x)
ax.set_xticklabels([r[0] for r in sb_rows], fontsize=9.3, fontweight="bold", color="#1E293B")
ax.set_ylim(0, 134)
ax.set_yticks([0, 25, 50, 75, 100])
ax.set_ylabel("% closed (<4.0 A)", fontsize=9.3, color="#334155")
ax.set_title("D. Sticky BMP9 Charged-Magnet Latch (ARG14–GLU33)\n& Final Plain-English Verdict", fontsize=11.5, fontweight="bold", color="#0F172A", pad=10)
ax.grid(axis="y", linestyle="--", alpha=0.7)
ax.set_axisbelow(True)
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

# Dedicated verdict panel underneath the bars (zero overlap!)
ax_v.axis("off")
verdict_txt = (
    "PLAIN-ENGLISH VERDICT AFTER 5.5 HOURS ON GPU:\n"
    "1. BEST LEAD YET FOR BMP10: 2-spot I83N + Y51S kept Activin A tighter\n"
    "   (+9.3 contacts, +2.4 H-bonds) while dropping 35.4 BMP10 contacts\n"
    "   (−17%) and 2.7 polar handshakes (−33%) in unedited 3D water movies.\n"
    "2. BMP9 IS STILL STUBBORN: The sticky internal magnet latch stayed\n"
    "   closed 90–100% of the time in ALL 3 versions (only −9.7 contacts).\n"
    "3. NEXT REAL STEP: Take I83N + Y51S (and I83N alone) to a real lab\n"
    "   binding plate (SPR/BLI) to measure exact Activin A / BMP9 / BMP10."
)
ax_v.text(
    0.5, 0.50, verdict_txt,
    transform=ax_v.transAxes, ha="center", va="center",
    fontsize=8.35, color="#0F172A", linespacing=1.42,
    bbox=dict(boxstyle="round,pad=0.55", facecolor="#ECFDF5", edgecolor="#10B981", linewidth=1.3),
)

fig.text(
    0.5, 0.015,
    "Source: OpenMM 8.6.1 AMBER14 + TIP3P GPU simulations (332.4 min total) on crystal structures 7U5P (Activin A), 7PPA (BMP10), and 4FAO (BMP9). "
    "Data: w8_1–w8_3 CSVs in ph-positive-frontiers/results/.",
    ha="center", va="center", fontsize=8.4, color="#64748B",
)

out_path = FIG / "w8_thorough_3d_drug_sponge.png"
fig.savefig(out_path, dpi=180, facecolor="white")
print("Saved:", out_path)
