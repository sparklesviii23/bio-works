#!/usr/bin/env python3
"""
Generate 4-panel Wave 5 publication figure: REAL ATOMISTIC PHYSICS + REAL HUMAN DATA ONLY
(Zero hand-tuned toy numbers on any panel!)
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

plt.rcParams.update({
    "font.size": 9,
    "axes.titlesize": 10.5,
    "axes.titleweight": "bold",
    "axes.labelsize": 9,
    "figure.facecolor": "white",
    "axes.spines.top": False,
    "axes.spines.right": False,
})

fig, axes = plt.subplots(2, 2, figsize=(15.0, 10.2), dpi=200)
fig.suptitle(
    "Wave 5 — Down to the Atoms & Real Human Data (Zero Hand-Tuned Toy Parameters)",
    fontsize=13.5, fontweight="bold", y=0.98
)

# Panel A — Real Atomistic AMBER14 + GBn2 MD Selectivity Matrix (kcal/mol)
ax = axes[0, 0]
ddg = pd.read_csv(RES / "w5_1b_openmm_ddg_selectivity_matrix.csv").set_index("variant")
order = ["N84F", "I83D", "K95I", "I83D_K95I", "V74H_ctrl", "W79S_ctrl"]
sub = ddg.loc[order]
x = np.arange(len(order))
w = 0.27
b1 = ax.bar(x - w, sub["ActivinA_7U5P"], width=w, color="#2166ac", edgecolor="#222", lw=0.6, label="Activin A (7U5P) ddG")
b2 = ax.bar(x,     sub["BMP10_6MAC"],    width=w, color="#d73027", edgecolor="#222", lw=0.6, label="BMP10 (6MAC) ddG")
b3 = ax.bar(x + w, sub["BMP9_4FAO"],     width=w, color="#fdae61", edgecolor="#222", lw=0.6, label="BMP9 (4FAO) ddG")
ax.axhline(0, color="#333", lw=0.9)
for bars in [b1, b2, b3]:
    for b in bars:
        v = b.get_height()
        off = 0.8 if v >= 0 else -1.8
        ax.text(b.get_x() + b.get_width()/2, v + off, f"{v:+.1f}", ha="center", va="bottom" if v >= 0 else "top", fontsize=6.8)
ax.set_xticks(x)
ax.set_xticklabels(["N84F\n(Dual #1)", "I83D\n(Dual #2)", "K95I", "I83D+K95I\n(Max BMP10)", "V74H\n(Prior Fail)", "W79S\n(Prior Fail)"], fontsize=8)
ax.set_ylabel("AMBER14 + GBn2 MM-GBSA ddG (kcal/mol)\n(- tighter binding | + weakened binding)")
ax.set_title("A. Real Atomistic AMBER14 MD: ActRIIA Selectivity")
ax.set_ylim(-9, 43)
ax.legend(fontsize=7.8, loc="upper right", frameon=False)

# Panel B — Real Posted ClinicalTrials.gov Human Adverse Event Rates
ax = axes[0, 1]
ct_data = [
    ("ZENITH\nEpistaxis",     45.3,  7.0, "#d73027"),
    ("HYPERION\nEpistaxis",   31.2,  6.9, "#d73027"),
    ("ZENITH\nTelang.",       25.6,  3.5, "#f46d43"),
    ("HYPERION\nTelang.",     26.2, 11.2, "#f46d43"),
    ("LITESPARK-013\nBelz Anemia", 76.3, 0.0, "#756bb1"),
    ("LITESPARK-013\nBelz Hypoxia",22.4, 0.0, "#9e9ac8"),
    ("Walk-PHaSST\nSCD Crisis",    35.1, 13.5, "#3182bd"),
]
labels = [c[0] for c in ct_data]
trt = [c[1] for c in ct_data]
plc = [c[2] for c in ct_data]
cols = [c[3] for c in ct_data]
x = np.arange(len(labels))
w = 0.36
b_t = ax.bar(x - w/2, trt, width=w, color=cols, edgecolor="#222", lw=0.6, label="Active Drug Arm")
b_p = ax.bar(x + w/2, plc, width=w, color="#d9d9d9", edgecolor="#444", lw=0.6, label="Placebo Arm (0 = single-arm/active-ctrl)")
for b, v in zip(b_t, trt):
    ax.text(b.get_x() + b.get_width()/2, v + 1.2, f"{v:.1f}%", ha="center", va="bottom", fontsize=7.2, fontweight="bold")
for b, v in zip(b_p, plc):
    if v > 0:
        ax.text(b.get_x() + b.get_width()/2, v + 1.2, f"{v:.1f}%", ha="center", va="bottom", fontsize=6.8, color="#555")
ax.set_xticks(x)
ax.set_xticklabels(labels, fontsize=7.3)
ax.set_ylabel("Posted ClinicalTrials.gov Human AE Rate (%)")
ax.set_title("B. Real Posted Human Clinical Trial Safety Walls")
ax.set_ylim(0, 88)
ax.legend(fontsize=7.6, loc="upper left", frameon=False)

# Panel C — Real Human 5,260m Altitude Adaptation (GSE46480 n=98 paired) vs Failing Human RV (GSE240921)
ax = axes[1, 0]
alt = pd.read_csv(RES / "w5_6_gse46480_human_5260m_altitude.csv").set_index("gene")
rv = pd.read_csv(RES / "p2_rv_genomewide_discovery_replication.csv").set_index("gene")
genes = ["DNAJC19", "NFU1", "BOLA3", "MPC2", "CISD1", "BMPR2", "MPC1", "KDM3A", "IL6R"]
alt_t = [alt.loc[g, "paired_t"] if g in alt.index else 0 for g in genes]
rv_z = [rv.loc[g, "meta_Z"] if g in rv.index else 0 for g in genes]
x = np.arange(len(genes))
w = 0.36
b_a = ax.bar(x - w/2, alt_t, width=w, color="#1b9e77", edgecolor="#222", lw=0.6, label="Healthy Humans at 5,260m (GSE46480 paired t, n=98)")
b_r = ax.bar(x + w/2, rv_z,  width=w, color="#e7298a", edgecolor="#222", lw=0.6, label="Failing Human PH RV (GSE240921+345645 meta-Z)")
ax.axhline(0, color="#333", lw=0.9)
for b, v in zip(b_a, alt_t):
    ax.text(b.get_x() + b.get_width()/2, v + (0.5 if v >= 0 else -1.3), f"{v:+.1f}", ha="center", fontsize=6.8)
for b, v in zip(b_r, rv_z):
    ax.text(b.get_x() + b.get_width()/2, v + (0.5 if v >= 0 else -1.3), f"{v:+.1f}", ha="center", fontsize=6.8)
ax.set_xticks(x)
ax.set_xticklabels(genes, fontsize=8, fontweight="bold")
ax.set_ylabel("Empirical Human Test Statistic (paired t / meta-Z)")
ax.set_title("C. Real Human Discovery: Altitude Survival Genes Collapse in Failing RV")
ax.set_ylim(-13, 21)
ax.legend(fontsize=7.3, loc="upper right", frameon=False)

# Panel D — Real Human Cirrhosis Liver (GSE14323, n=41 vs 19 Normal) — True PoPH Transcriptomic Axis
ax = axes[1, 1]
cir = pd.read_csv(RES / "w5_4a_gse14323_human_cirrhosis_gdf2_bmp9.csv").set_index("gene")
c_genes = ["BMP10", "GDF2", "TLR4", "EDN1", "INHBB", "ENG", "TGFB1", "THBS1"]
pct = [cir.loc[g, "pct_of_normal_remaining"] for g in c_genes]
ts = [cir.loc[g, "welch_t"] for g in c_genes]
cols_d = ["#2166ac" if p < 100 else ("#969696" if p < 140 else "#cb181d") for p in pct]
bars = ax.barh(c_genes, pct, color=cols_d, edgecolor="#222", lw=0.7)
ax.axvline(100, color="#333", linestyle="--", lw=1.0, label="Healthy Liver Baseline (100%)")
for b, p, t in zip(bars, pct, ts):
    ax.text(p + 6, b.get_y() + b.get_height()/2, f"{p:.0f}% (t={t:+.1f})", va="center", fontsize=7.8, fontweight="bold")
ax.set_xlim(0, 480)
ax.set_xlabel("Human Cirrhotic Liver Expression (% of Healthy Normal, GSE14323)")
ax.set_title("D. Real Human Cirrhosis Liver (U4 PoPH): BMP10 Down; INHBB/ENG/THBS1 Surge")
ax.legend(fontsize=7.6, loc="lower right", frameon=False)

plt.tight_layout(rect=[0, 0, 1, 0.94])
for dst in [FIG_DIR / "wave5_atomistic_and_empirical_proofs.png", ART_DIR / "wave5_atomistic_and_empirical_proofs.png"]:
    fig.savefig(dst, dpi=200)
print("Saved Wave-5 figure cleanly!")
