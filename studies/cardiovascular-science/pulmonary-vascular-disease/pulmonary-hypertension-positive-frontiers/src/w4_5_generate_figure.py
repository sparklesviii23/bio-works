#!/usr/bin/env python3
"""
Generate a 6-panel publication-grade synthesis figure for Wave 4 (All 12 Untouched PH Subfields).
Saves to both /Users/vii/Projects/bio/ph-positive-frontiers/figures/wave4_untouched_subfields_atlas.png
and the conversation artifact directory so it can be embedded directly in the Wave 4 report.
"""

from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

RES = Path("/Users/vii/Projects/bio/ph-positive-frontiers/results")
FIG_DIR = Path("/Users/vii/Projects/bio/ph-positive-frontiers/figures")
ART_DIR = Path("/Users/vii/.gemini/antigravity/brain/cc568e2a-3acb-43bc-b1f4-e900faaf3882")
FIG_DIR.mkdir(parents=True, exist_ok=True)

plt.rcParams.update({
    "font.size": 9,
    "axes.titlesize": 10.5,
    "axes.titleweight": "bold",
    "axes.labelsize": 9,
    "figure.facecolor": "white",
    "axes.spines.top": False,
    "axes.spines.right": False,
})

fig, axes = plt.subplots(2, 3, figsize=(16.5, 9.8), dpi=200)
fig.suptitle(
    "Wave 4 — Expanding Beyond the 40 Topics: All 12 Untouched PH Subfields (Quantitative Physics, Human Omics & Health Economics)",
    fontsize=13, fontweight="bold", y=0.98
)

# Panel A — U4: PoPH Double-Hit ALK1 Collapse vs Selective I83D+K95I Trap
ax = axes[0, 0]
poph = pd.read_csv(RES / "w4_1a_poph_hiv_bmp_axis.csv")
keep = [
    "Healthy_Baseline", "Decompensated_PoPH_Untreated",
    "PoPH_plus_WT_Sotatercept_30nM", "PoPH_plus_Selective_I83D_K95I",
    "PoPH_plus_Selective_Rifaximin", "PoPH_plus_Selective_BMP9_Agon",
]
sub = poph[poph["regime"].isin(keep)].copy()
sub["short"] = ["Healthy", "PoPH\nUntreated", "PoPH +\nWT Sotat.", "PoPH +\nI83D+K95I", "PoPH + Sel\n+ Rifaximin", "PoPH + Sel\n+ BMP9"]
colors = ["#2b8cbe", "#fdae6b", "#d7301f", "#41ab5d", "#238b45", "#006d2c"]
bars = ax.bar(sub["short"], sub["S_ALK1_protective"], color=colors, edgecolor="#222", linewidth=0.7)
ax.axhline(0.25, color="#d7301f", linestyle="--", linewidth=1.2, label="HHT / Bleeding Collapse Floor (0.25)")
for b, val in zip(bars, sub["S_ALK1_protective"]):
    ax.text(b.get_x() + b.get_width()/2, val + 0.02, f"{val:.2f}", ha="center", va="bottom", fontsize=8, fontweight="bold")
ax.set_ylim(0, 0.96)
ax.set_ylabel("Endothelial ALK1–BMPR2 Signaling")
ax.set_title("A. U4 (PoPH): WT Trap Double-Hit vs I83D+K95I")
ax.legend(fontsize=7.5, loc="upper right", frameon=False)
ax.tick_params(axis="x", labelsize=7.5)

# Panel B — U12: High-Altitude HIF-2a Evolution & Belzutifan Safe Window
ax = axes[0, 1]
belz = pd.read_csv(RES / "w4_1c_belzutifan_therapeutic_window.csv")
for scen, col, lbl in [
    ("Andean_HAPH_4200m", "#e6550d", "Andean HAPH (4200m)"),
    ("Chuvash_VHL_SeaLevel", "#756bb1", "Chuvash VHL R200W"),
    ("Normoxic_PAH_Pseudohypoxia", "#3182bd", "Normoxic Pseudohypoxic PAH"),
]:
    s = belz[belz["scenario"] == scen]
    ax.plot(s["belzutifan_mg"], s["PVR_WU"], marker="o", linewidth=2, color=col, label=lbl)
ax.axvspan(20, 60, color="#a1d99b", alpha=0.25, label="Safe Low-Dose Window (20–60 mg)")
ax.set_xlabel("Belzutifan Dose (mg QD)")
ax.set_ylabel("Pulmonary Vascular Resistance (WU)")
ax.set_title("B. U12 (HIF-2α/EPAS1): Belzutifan PVR Rescue")
ax.legend(fontsize=7.5, loc="upper right", frameon=False)

# Panel C — U6: SSc-PAH vs IPAH Intrinsic RV Fibrosis + Real Human GSE33463 Type-I IFN
ax = axes[0, 2]
ssc_rv = pd.read_csv(RES / "w4_2d_ssc_intrinsic_rv_coupling.csv")
for pheno, col, ls, lbl in [
    ("IPAH_Matched_Load", "#2b8cbe", "-", "IPAH (Normal RV Stiffness)"),
    ("SSc_PAH_Intrinsic_Fibrosis", "#de2d26", "-", "SSc-PAH (Intrinsic RV Fibrosis)"),
    ("SSc_PAH_plus_RV_AntiFibrotic", "#31a354", "--", "SSc-PAH + RV Anti-Fibrotic"),
]:
    s = ssc_rv[ssc_rv["phenotype"] == pheno]
    ax.plot(s["PVR_WU"], s["Ees_Ea"], marker="s", linewidth=2, linestyle=ls, color=col, label=lbl)
ax.axhline(0.70, color="#636363", linestyle=":", linewidth=1.2, label="RV Uncoupling Floor (Ees/Ea=0.70)")
ax.text(6.3, 0.22, "GSE33463 (n=140):\nType-I IFN t=+4.35 vs Ctrl\nt=+2.73 vs IPAH", fontsize=7.5,
        bbox=dict(boxstyle="round,pad=0.3", facecolor="#fff7ec", edgecolor="#d7301f", alpha=0.9))
ax.set_xlabel("Pulmonary Vascular Resistance (WU)")
ax.set_ylabel("RV–PA Coupling (Ees / Ea)")
ax.set_title("C. U6 (SSc-PAH): Intrinsic RV Uncoupling at Equal PVR")
ax.legend(fontsize=7.2, loc="upper right", frameon=False)

# Panel D — U13: Reverse Potts Shunt Pareto + Tricuspid TEER Afterload Unmasking
ax = axes[1, 0]
potts = pd.read_csv(RES / "w4_3d_reverse_potts_pareto.csv")
ax2 = ax.twinx()
ax2.spines["top"].set_visible(False)
l1, = ax.plot(potts["shunt_fraction"]*100, potts["mPAP_mmHg"], color="#d95f02", marker="o", lw=2, label="mPAP (mmHg)")
l2, = ax2.plot(potts["shunt_fraction"]*100, potts["SaO2_lower_body_pct"], color="#1b9e77", marker="^", lw=2, label="Lower-Body SaO2 (%)")
l3, = ax2.plot(potts["shunt_fraction"]*100, potts["SaO2_cerebral_coronary_pct"], color="#386cb0", linestyle="--", lw=1.8, label="Cerebral/Coronary SaO2 (98% Inv.)")
ax.axvspan(22, 30, color="#c7e9c0", alpha=0.35, label="Pareto Sweet Spot (22–30%)")
ax.set_xlabel("Post-Ductal Shunt Fraction (%)")
ax.set_ylabel("Mean PA Pressure (mmHg)", color="#d95f02")
ax2.set_ylabel("Arterial Oxygen Saturation (%)", color="#1b9e77")
ax2.set_ylim(68, 102)
ax.set_title("D. U13 (Potts Shunt): RV Unloading vs Lower SaO2")
lines = [l1, l2, l3]
ax.legend(lines, [l.get_label() for l in lines], fontsize=7.2, loc="lower left", frameon=False)

# Panel E — U9: Gene Therapy Lung-to-Liver Selectivity vs Safe BMPR2 Restoration
ax = axes[1, 1]
gt = pd.read_csv(RES / "w4_4b_gene_therapy_delivery_physics.csv")
gt["short"] = ["MC3\nLNP", "DOTAP\nSORT", "PECAM1\nLNP", "PV1-EC\nLNP v2", "AAV9\nWT", "AAV-\nBI30", "AAV-EC\nDeTarg", "Inhaled\nmRNA"]
c_map = {"FEASIBLE_THERAPEUTIC_WINDOW": "#238b45", "HEPATIC_SINK_TOXICITY": "#fe9929", "HEPATOTOXICITY_AND_CARPA": "#cb181d"}
bar_c = [c_map.get(v, "#888") for v in gt["verdict"]]
bars = ax.bar(gt["short"], gt["max_safe_BMPR2_pct"], color=bar_c, edgecolor="#222", lw=0.7)
ax.axhline(80.0, color="#238b45", linestyle="--", lw=1.2, label="80% BMPR2 Rescue Target")
for b, val, sel in zip(bars, gt["max_safe_BMPR2_pct"], gt["lung_to_liver_selectivity"]):
    ax.text(b.get_x() + b.get_width()/2, val + 1.2, f"{val:.0f}%\n({sel:.1f}x)", ha="center", va="bottom", fontsize=6.8)
ax.set_ylim(40, 112)
ax.set_ylabel("Max Safe BMPR2 Expression (% WT)")
ax.set_title("E. U9 (GeneTx): Lung:Liver Selectivity Floor")
ax.legend(fontsize=7.5, loc="upper left", frameon=False)
ax.tick_params(axis="x", labelsize=7.2)

# Panel F — U14: Global LMIC Two-Stage Bayesian AI Screening Cascade
ax = axes[1, 2]
scr = pd.read_csv(RES / "w4_4c_lmic_two_stage_screening.csv")
settings = ["Community_Dyspnea_1pct", "HighRisk_SSc_HIV_Schisto_8pct", "Tertiary_Cardiopulm_25pct"]
x = np.arange(len(settings))
w = 0.26
for i, (st, col, lbl) in enumerate([
    ("Single_Stage_AI_ECG_to_RHC", "#bdbdbd", "AI-ECG Only"),
    ("Single_Stage_AI_Echo_to_RHC", "#6baed6", "AI-Echo Only"),
    ("Two_Stage_AI_ECG_then_Echo_to_RHC", "#08519c", "2-Stage Cascade (LR+=138)"),
]):
    vals = [scr[(scr["setting"] == s) & (scr["strategy"] == st)]["PPV_pct"].values[0] for s in settings]
    bars = ax.bar(x + (i - 1) * w, vals, width=w, color=col, edgecolor="#222", lw=0.6, label=lbl)
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width()/2, v + 1.5, f"{v:.0f}%", ha="center", va="bottom", fontsize=7.2, fontweight="bold")
ax.set_xticks(x)
ax.set_xticklabels(["Community\n(1% prev)", "SSc/HIV/Schisto\n(8% prev)", "Tertiary\n(25% prev)"], fontsize=8)
ax.set_ylim(0, 112)
ax.set_ylabel("Positive Predictive Value (PPV %)")
ax.set_title("F. U14 (LMIC AI Cascade): Breaking 99.8% Spec Wall")
ax.legend(fontsize=7.3, loc="upper left", frameon=False)

plt.tight_layout(rect=[0, 0, 1, 0.94])
for dst in [FIG_DIR / "wave4_untouched_subfields_atlas.png", ART_DIR / "wave4_untouched_subfields_atlas.png"]:
    fig.savefig(dst, dpi=200)
print("Saved figure to:", FIG_DIR / "wave4_untouched_subfields_atlas.png", "and", ART_DIR / "wave4_untouched_subfields_atlas.png")
