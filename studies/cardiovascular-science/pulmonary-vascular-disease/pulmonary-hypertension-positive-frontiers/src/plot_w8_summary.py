#!/usr/bin/env python3
"""
Generate analytical 4-panel summary figure for ActRIIA-Fc explicit-solvent 3D MD
(n=3 independent random seeds for WT and I83N+Y51S) and 21-window bidirectional Y51S FEP audit.
Reads directly from results/w8_1_*, w8_3_*, b3_converged_y51s_*, b3_y51s_stage_symmetry_audit.csv,
and b3_multiseed_md_summary.csv.
"""
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec

ROOT = Path(__file__).resolve().parents[1]
RES = ROOT / "results"
FIG = ROOT / "figures"
FIG.mkdir(parents=True, exist_ok=True)

cand = pd.read_csv(RES / "w8_1_interface_2site_candidates.csv")
md_single = pd.read_csv(RES / "w8_3_1ns_md_saltbridge_stability.csv").set_index("system")
md_rep = pd.read_csv(RES / "b3_multiseed_md_replicates.csv")
md_sum = pd.read_csv(RES / "b3_multiseed_md_summary.csv").set_index("system")
stage = pd.read_csv(RES / "b3_y51s_stage_symmetry_audit.csv").set_index("leg")
fep_b3 = pd.read_csv(RES / "b3_converged_y51s_fep_bar.csv")

C_ACTA = "#C0392B"
C_BMP10 = "#2471A3"
C_BMP9 = "#1E8449"
C_SLATE = "#334155"
C_BG = "#F8FAFC"
C_TEAL = "#0F766E"
C_AMBER = "#D97706"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "axes.edgecolor": "#CBD5E1",
    "axes.linewidth": 0.9,
    "grid.color": "#E2E8F0",
    "grid.linewidth": 0.7,
})

fig = plt.figure(figsize=(15.5, 10.6), dpi=180)
fig.patch.set_facecolor("white")
gs = gridspec.GridSpec(2, 2, figure=fig, left=0.075, right=0.975, top=0.875, bottom=0.072, hspace=0.36, wspace=0.23)
gs_d = gs[1, 1].subgridspec(2, 1, height_ratios=[1.35, 0.95], hspace=0.40)
ax_a = fig.add_subplot(gs[0, 0])
ax_b = fig.add_subplot(gs[0, 1])
ax_c = fig.add_subplot(gs[1, 0])
ax_d = fig.add_subplot(gs_d[0, 0])
ax_v = fig.add_subplot(gs_d[1, 0])

fig.suptitle(
    "Explicit-Solvent 3D Molecular Dynamics and Bidirectional FEP Audit of ActRIIA-Fc Variants",
    fontsize=15.6, fontweight="bold", color="#0F172A", y=0.968,
)
fig.text(
    0.5, 0.936,
    "TIP3P + 150 mM NaCl (AMBER14, OpenMM 8.6.1 OpenCL)  •  n = 3 independent seeds (9.0 ns) for WT & I83N+Y51S  •  21-window symmetric Y51S FEP",
    ha="center", va="center", fontsize=10.0, color="#475569",
)

# -------------------------------------------------------------------------
# PANEL A: Interface Contact Scan (TYR51 identification)
# -------------------------------------------------------------------------
ax = ax_a
ax.set_facecolor(C_BG)
spot_order = [51, 95, 84, 83]
sub_c = cand.set_index("res").loc[spot_order].reset_index()
labels_a = [
    f"{r['aa']}{int(r['res'])}" + ("\n(dQ = 0)" if int(r["res"]) == 51 else ("\n(Site 1)" if int(r["res"]) == 83 else ""))
    for _, r in sub_c.iterrows()
]
y = np.arange(len(spot_order))
h = 0.25

ax.barh(y + h, sub_c["ActA_n45"], height=h, color=C_ACTA, label="Activin A (7U5P)")
ax.barh(y, sub_c["BMP10_n45"], height=h, color=C_BMP10, label="BMP10 (7PPA)")
ax.barh(y - h, sub_c["BMP9_n45"], height=h, color=C_BMP9, label="BMP9 (4FAO)")
ax.axhspan(-0.46, 0.46, facecolor="#FEF9E7", edgecolor="#F39C12", linewidth=1.0, zorder=0)

for i, r in sub_c.iterrows():
    ax.text(r["ActA_n45"] + 0.45, i + h, f"{int(r['ActA_n45'])}", va="center", fontsize=8.5, color=C_ACTA, fontweight="bold")
    ax.text(r["BMP10_n45"] + 0.45, i, f"{int(r['BMP10_n45'])}", va="center", fontsize=8.5, color=C_BMP10, fontweight="bold")
    ax.text(r["BMP9_n45"] + 0.45, i - h, f"{int(r['BMP9_n45'])}", va="center", fontsize=8.5, color=C_BMP9, fontweight="bold")

ax.annotate(
    "0 Activin A contacts (6.15 A)\nvs. 9 BMP10 & 6 BMP9",
    xy=(10.5, 0.0), xytext=(15.5, 0.12),
    fontsize=8.2, color="#92400E", fontweight="bold",
    bbox=dict(boxstyle="round,pad=0.30", facecolor="#FFFBEB", edgecolor="#F59E0B", linewidth=0.9),
    arrowprops=dict(arrowstyle="->", color="#D97706", lw=1.1),
    va="center",
)

ax.set_yticks(y)
ax.set_yticklabels(labels_a, fontsize=9.6, fontweight="bold", color="#1E293B")
ax.set_xlim(0, 31.5)
ax.set_xlabel("Heavy-atom contacts within 4.5 A of ActRIIA residue", fontsize=9.6, color="#334155")
ax.set_title("A. Interface Contact Scan Across Three Ligands\n(Charge-neutral TYR51 selectively touches BMP10/BMP9)", fontsize=11.0, fontweight="bold", color="#0F172A", pad=9)
ax.grid(axis="x", linestyle="--", alpha=0.7)
ax.set_axisbelow(True)
ax.legend(loc="center right", bbox_to_anchor=(0.99, 0.56), fontsize=8.3, frameon=True, facecolor="white", edgecolor="#CBD5E1")
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

# -------------------------------------------------------------------------
# PANEL B: Multi-Seed Explicit-Solvent MD Contact & Polar Shifts
# -------------------------------------------------------------------------
ax = ax_b
ax.set_facecolor(C_BG)

lig_info = [
    ("ActA_7U5P", "Activin A (7U5P)", C_ACTA),
    ("BMP10_7PPA", "BMP10 (7PPA)", C_BMP10),
    ("BMP9_4FAO", "BMP9 (4FAO)", C_BMP9),
]
x = np.arange(2)
w = 0.25

for j, (lig, lbl, col) in enumerate(lig_info):
    # I83N (n = 1 seed 9100 vs WT seed 9100)
    wt_1 = float(md_single.loc[f"WT_{lig}", "mean_contacts_4p5A"])
    d_i83n = float(md_single.loc[f"I83N_{lig}", "mean_contacts_4p5A"]) - wt_1
    dp_i83n = float(md_single.loc[f"I83N_{lig}", "mean_polar_3p5A"]) - float(md_single.loc[f"WT_{lig}", "mean_polar_3p5A"])

    # I83N+Y51S (n = 3 seeds 9100, 9200, 9300 vs WT n = 3 seeds)
    wt_m = float(md_sum.loc[f"WT_{lig}", "mean_contacts_4p5A"])
    wt_se = float(md_sum.loc[f"WT_{lig}", "sem_contacts_4p5A"])
    mut_m = float(md_sum.loc[f"I83N_Y51S_{lig}", "mean_contacts_4p5A"])
    mut_se = float(md_sum.loc[f"I83N_Y51S_{lig}", "sem_contacts_4p5A"])
    d_2 = mut_m - wt_m
    se_2 = float(np.sqrt(wt_se ** 2 + mut_se ** 2))
    p_c = float(md_sum.loc[f"I83N_Y51S_{lig}", "welch_p_contacts_vs_WT"])
    dp_2 = float(md_sum.loc[f"I83N_Y51S_{lig}", "delta_polar_vs_WT"])
    p_pol = float(md_sum.loc[f"I83N_Y51S_{lig}", "welch_p_polar_vs_WT"])

    b1 = ax.bar(x[0] + (j - 1) * w, d_i83n, width=w * 0.94, color=col, alpha=0.58,
                edgecolor=col, hatch="//", linewidth=0.9)
    b2 = ax.bar(x[1] + (j - 1) * w, d_2, width=w * 0.94, yerr=se_2, capsize=3.5,
                color=col, edgecolor="white", linewidth=0.8, label=lbl,
                error_kw=dict(ecolor="#0F172A", lw=1.1))

    off1 = 1.0 if d_i83n >= 0 else -1.1
    va1 = "bottom" if d_i83n >= 0 else "top"
    ax.text(x[0] + (j - 1) * w, d_i83n + off1, f"{d_i83n:+.1f}\n[{dp_i83n:+.1f} Hb]",
            ha="center", va=va1, fontsize=7.2, color="#1E293B", fontweight="bold")

    off2 = se_2 + 1.0 if d_2 >= 0 else -(se_2 + 1.0)
    va2 = "bottom" if d_2 >= 0 else "top"
    star = "*" if p_pol < 0.05 else ""
    ax.text(x[1] + (j - 1) * w, d_2 + off2,
            f"{d_2:+.1f}±{se_2:.1f}\n(p={p_c:.2f})\n[{dp_2:+.1f} Hb{star}]",
            ha="center", va=va2, fontsize=7.0, color="#0F172A", fontweight="bold")

ax.axhline(0, color="#334155", linewidth=1.0)
ax.set_xticks(x)
ax.set_xticklabels(["I83N\n(n = 1 seed, hatched)", "I83N + Y51S\n(n = 3 seeds, 1.5 ns/complex)"], fontsize=9.4, fontweight="bold", color="#1E293B")
ax.set_ylim(-33, 30)
ax.set_ylabel("Heavy-atom contact change vs. WT (< 4.5 A)", fontsize=9.5, color="#334155")
ax.set_title("B. Replicate Explicit-Solvent MD Interface Shifts\n(Across-seed SEM error bars; Welch two-sample p-values)", fontsize=11.0, fontweight="bold", color="#0F172A", pad=9)
ax.grid(axis="y", linestyle="--", alpha=0.7)
ax.set_axisbelow(True)
ax.legend(loc="lower left", fontsize=8.0, frameon=True, facecolor="white", edgecolor="#CBD5E1")
ax.text(
    0.98, 0.96, "*Activin A polar H-bonds:\n+2.00±0.43 (p = 0.011, n = 3)",
    transform=ax.transAxes, ha="right", va="top", fontsize=7.7, color="#065F46",
    bbox=dict(boxstyle="round,pad=0.26", facecolor="#ECFDF5", edgecolor="#10B981", lw=0.9),
)
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

# -------------------------------------------------------------------------
# PANEL C: 21-Window Bidirectional Y51S FEP Stage-Closure Audit
# -------------------------------------------------------------------------
ax = ax_c
ax.set_facecolor(C_BG)

legs = ["Free_ActRIIA", "ActivinA_7U5P", "BMP10_7PPA", "BMP9_4FAO"]
leg_labels = ["Free\nActRIIA", "Activin A\n(7U5P)", "BMP10\n(7PPA)", "BMP9\n(4FAO)"]
xl = np.arange(len(legs))
wb = 0.20

vals_tyr = [abs(float(stage.loc[l, "tyr_elec_diff"])) for l in legs]
vals_lj = [abs(float(stage.loc[l, "lj_diff"])) for l in legs]
vals_ser = [abs(float(stage.loc[l, "ser_elec_diff"])) for l in legs]
vals_tot = [abs(float(stage.loc[l, "total_closure_err"])) for l in legs]

ax.bar(xl - 1.5 * wb, vals_tyr, width=wb * 0.92, color="#0F766E", label="|TYR elec diff|")
ax.bar(xl - 0.5 * wb, vals_lj, width=wb * 0.92, color="#D97706", label="|Soft-core LJ diff|")
ax.bar(xl + 0.5 * wb, vals_ser, width=wb * 0.92, color="#2563EB", label="|SER elec diff|")
b_tot = ax.bar(xl + 1.5 * wb, vals_tot, width=wb * 0.92, color="#B91C1C", label="|Total leg closure err|")

for i, (vt, vl, vs, vtot) in enumerate(zip(vals_tyr, vals_lj, vals_ser, vals_tot)):
    ax.text(xl[i] - 1.5 * wb, vt + 0.14, f"{vt:.2f}", ha="center", va="bottom", fontsize=7.0, color="#0F766E", fontweight="bold")
    ax.text(xl[i] - 0.5 * wb, vl + 0.14, f"{vl:.2f}", ha="center", va="bottom", fontsize=7.0, color="#92400E", fontweight="bold")
    ax.text(xl[i] + 0.5 * wb, vs + 0.14, f"{vs:.2f}", ha="center", va="bottom", fontsize=7.0, color="#1D4ED8", fontweight="bold")
    ax.text(xl[i] + 1.5 * wb, vtot + 0.14, f"{vtot:.2f}", ha="center", va="bottom", fontsize=7.2, color="#991B1B", fontweight="bold")

ax.axhline(1.0, color="#0F766E", ls="--", lw=1.0, alpha=0.8, label="1.0 kcal/mol closure target")
ax.set_xticks(xl)
ax.set_xticklabels(leg_labels, fontsize=9.3, fontweight="bold", color="#1E293B")
ax.set_ylim(0, 9.2)
ax.set_ylabel("|Forward + Reverse| closure error (kcal/mol)", fontsize=9.5, color="#334155")
ax.set_title("C. 21-Window Symmetric Y51S FEP Stage-Closure Audit\n(Staged electrostatics close; buried LJ/hydration retains hysteresis)", fontsize=11.0, fontweight="bold", color="#0F172A", pad=9)
ax.grid(axis="y", linestyle="--", alpha=0.7)
ax.set_axisbelow(True)
ax.legend(loc="upper left", fontsize=7.7, ncol=2, frameon=True, facecolor="white", edgecolor="#CBD5E1")

# Add honest min overlap footnote inside Panel C
ax.text(
    0.02, 0.72,
    "Min window overlap (fwd / rev):\n"
    "• Free: 0.29 / 0.39   • ActA: 0.44 / 0.31\n"
    "• BMP10: 0.48 / 0.40  • BMP9: 0.22 / 0.12\n"
    "BMP10 ddG flips: +5.59 (fwd) vs -4.79 (rev)",
    transform=ax.transAxes, ha="left", va="top", fontsize=7.2, color="#7C2D12",
    bbox=dict(boxstyle="round,pad=0.28", facecolor="#FFF7ED", edgecolor="#F97316", lw=0.9),
)
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

# -------------------------------------------------------------------------
# PANEL D: BMP9 ARG14-GLU33 Salt-Bridge Occupancy + Concise Summary
# -------------------------------------------------------------------------
ax = ax_d
ax.set_facecolor(C_BG)

sb_labels = ["WT\n(n = 3 seeds)", "I83N\n(n = 1 seed)", "I83N + Y51S\n(n = 3 seeds)"]
sb_pct = [
    float(md_sum.loc["WT_BMP9_4FAO", "sb_pct_closed_lt4A"]),
    float(md_single.loc["I83N_BMP9_4FAO", "sb_pct_closed_lt4A"]),
    float(md_sum.loc["I83N_Y51S_BMP9_4FAO", "sb_pct_closed_lt4A"]),
]
sb_err = [
    float(md_sum.loc["WT_BMP9_4FAO", "sb_pct_sem_lt4A"]),
    0.0,
    float(md_sum.loc["I83N_Y51S_BMP9_4FAO", "sb_pct_sem_lt4A"]),
]
sb_dist = [
    float(md_sum.loc["WT_BMP9_4FAO", "sb_mean_A"]),
    float(md_single.loc["I83N_BMP9_4FAO", "sb_mean_A"]),
    float(md_sum.loc["I83N_Y51S_BMP9_4FAO", "sb_mean_A"]),
]
sb_cols = ["#64748B", "#D97706", C_BMP9]
sb_x = np.arange(3)

bars_sb = ax.bar(sb_x, sb_pct, width=0.48, yerr=sb_err, capsize=4, color=sb_cols,
                 edgecolor="white", linewidth=1.0, error_kw=dict(ecolor="#0F172A", lw=1.1))
bars_sb[1].set_hatch("//")
for b, pct, err, dist in zip(bars_sb, sb_pct, sb_err, sb_dist):
    err_txt = f"±{err:.0f}%" if err > 0 else ""
    ax.text(
        b.get_x() + b.get_width() / 2, pct + err + 3.0,
        f"{pct:.1f}%{err_txt}\n(avg {dist:.2f} A)",
        ha="center", va="bottom", fontsize=8.0, fontweight="bold", color="#1E293B",
    )

ax.set_xticks(sb_x)
ax.set_xticklabels(sb_labels, fontsize=9.0, fontweight="bold", color="#1E293B")
ax.set_ylim(0, 134)
ax.set_yticks([0, 25, 50, 75, 100])
ax.set_ylabel("% closed (< 4.0 A)", fontsize=9.2, color="#334155")
ax.set_title("D. BMP9 Internal Salt Bridge (ARG14–GLU33)\n& Summary of Replicated Evidence", fontsize=11.0, fontweight="bold", color="#0F172A", pad=9)
ax.grid(axis="y", linestyle="--", alpha=0.7)
ax.set_axisbelow(True)
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

ax_v.axis("off")
summary_txt = (
    "SUMMARY AFTER 3-SEED REPLICATION (9.0 ns) & 21-WINDOW FEP:\n"
    "1. Activin A polar H-bonds replicate across seeds: +2.00 ± 0.43 (p = 0.011);\n"
    "   contact shift is +8.5 ± 10.2 (p = 0.471).\n"
    "2. Earlier single-seed BMP10 drop (-35.4) weakens to -12.7 ± 12.0 (p = 0.351);\n"
    "   BMP9 shifts are -9.4 ± 8.8 (p = 0.343), salt bridge 90% vs. 78 ± 17%.\n"
    "3. Staged FEP closes TYR electrostatics (<1.0 kcal/mol) & Activin A (-0.63),\n"
    "   but buried BMP10/BMP9 LJ swaps retain +7.49 / +3.72 kcal/mol hysteresis.\n"
    "4. Computational metrics alone cannot certify BMP9/10 sparing; SPR is required."
)
ax_v.text(
    0.5, 0.50, summary_txt,
    transform=ax_v.transAxes, ha="center", va="center",
    fontsize=7.9, color="#0F172A", linespacing=1.40,
    bbox=dict(boxstyle="round,pad=0.50", facecolor="#F0FDF4", edgecolor="#0F766E", linewidth=1.2),
)

fig.text(
    0.5, 0.016,
    "Data: w8_1_interface_2site_candidates.csv, w8_3_1ns_md_saltbridge_stability.csv, b3_converged_y51s_fep_bar.csv, b3_y51s_stage_symmetry_audit.csv, "
    "b3_multiseed_md_summary.csv (OpenMM 8.6.1, 7U5P / 7PPA / 4FAO).",
    ha="center", va="center", fontsize=8.0, color="#64748B",
)

out_path = FIG / "w8_thorough_3d_drug_sponge.png"
fig.savefig(out_path, dpi=180, facecolor="white")
print("Saved:", out_path)
