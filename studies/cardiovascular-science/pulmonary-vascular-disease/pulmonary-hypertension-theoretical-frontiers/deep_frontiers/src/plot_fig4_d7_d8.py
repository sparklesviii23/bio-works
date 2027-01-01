#!/usr/bin/env python3
"""
Figure 4 — Deep Frontiers D7 & D8:
  - D7: K75E backfire in moving salty water + 2B0U Follistatin-ONLY epitope superiority over ActRIIA
  - D8: Real 60,790-nucleus bulk cell-type dilution + live OpenTargets MONDO_0015924 two-arm MR map
"""
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec

OUT = Path(__file__).resolve().parents[1]
RES = OUT / "results"
FIG = OUT / "figures"
W8_MD = Path(__file__).resolve().parents[3] / "pulmonary-hypertension-positive-frontiers/results/w8_3_1ns_md_saltbridge_stability.csv"
Q4_MD = Path(__file__).resolve().parents[2] / "open_frontiers/results/q4_winner_explicit_tip3p_md.csv"

ep = pd.read_csv(RES / "d7_scaffold_epitope_comparison.csv")
k75 = pd.read_csv(RES / "d7_k75e_explicit_tip3p_md.csv")
w8 = pd.read_csv(W8_MD)
q4 = pd.read_csv(Q4_MD)
sc = pd.read_csv(RES / "d8_real_snrna_celltype_dilution.csv")
mr = pd.read_csv(RES / "d8_cell_specific_pah_genetic_mr.csv")

md_all = pd.concat([
    w8[["system", "mean_contacts_4p5A", "mean_polar_3p5A", "sb_pct_closed_lt4A", "sb_mean_A"]],
    q4[["system", "mean_contacts_4p5A", "mean_polar_3p5A", "sb_pct_closed_lt4A", "sb_mean_A"]],
    k75[["system", "mean_contacts_4p5A", "mean_polar_3p5A", "sb_pct_closed_lt4A", "sb_mean_A"]],
], ignore_index=True).set_index("system")

plt.rcParams.update({"font.family": "DejaVu Sans", "axes.edgecolor": "#CBD5E1", "grid.color": "#E2E8F0"})
fig = plt.figure(figsize=(15.6, 10.6), dpi=180)
fig.patch.set_facecolor("white")
gs = gridspec.GridSpec(2, 2, figure=fig, left=0.075, right=0.97, top=0.875, bottom=0.080, hspace=0.36, wspace=0.28)

fig.suptitle(
    "K75E Explicit-Solvent Falsification, 2B0U Follistatin Geometry, and Bulk EC Dilution",
    fontsize=16.0, fontweight="bold", color="#0F172A", y=0.968,
)
fig.text(
    0.5, 0.936,
    "Explicit TIP3P salty-water MD falsifies K75E  •  Real 2B0U Follistatin crystal structure  •  60,790 real nuclei + live OpenTargets PAH genetics",
    ha="center", va="center", fontsize=9.9, color="#475569",
)

# Panel A: D7 ALL 5 ActRIIA designs in moving TIP3P water (shows F102A & K75E both fail BMP9!)
ax = fig.add_subplot(gs[0, 0])
ax.set_facecolor("#F8F9FA")
v_list = ["I83N", "I83N_Y51S", "WINNER3", "K75E"]
v_lbls = ["I83N\n(1-Spot)", "I83N+Y51S\n(Top ActRIIA)", "+F102A\n(Neutral Fail)", "+K75E\n(Fails BMP9)"]
xv = np.arange(len(v_list))
bw = 0.25
for j, (lig, lbl, col) in enumerate([
    ("ActA_7U5P", "Activin A (want UP)", "#C0392B"),
    ("BMP10_7PPA", "BMP10 (want DOWN)", "#2471A3"),
    ("BMP9_4FAO", "BMP9 (want DOWN)", "#1E8449"),
]):
    wt_c = md_all.loc[f"WT_{lig}", "mean_contacts_4p5A"]
    deltas = [md_all.loc[f"{v}_{lig}", "mean_contacts_4p5A"] - wt_c for v in v_list]
    bs = ax.bar(xv + (j - 1) * bw, deltas, width=bw, color=col, label=lbl, edgecolor="white")
    for b, dv in zip(bs, deltas):
        ax.text(b.get_x() + b.get_width() / 2, dv + (1.4 if dv >= 0 else -1.8), f"{dv:+.0f}",
                ha="center", va="bottom" if dv >= 0 else "top", fontsize=7.6, fontweight="bold", color="#0F172A")
ax.axhline(0, color="#334155", lw=1.0)
ax.set_xticks(xv); ax.set_xticklabels(v_lbls, fontsize=8.4, fontweight="bold", color="#1E293B")
ax.set_ylim(-48, 36)
ax.set_ylabel("Δ Heavy-Atom Contacts vs WT (moving TIP3P water)", fontsize=8.8, color="#334155")
ax.set_title("A. Explicit Saline MD: K75E Increases BMP9 Contacts (+23.4)\n(Contradicts implicit GBn2 +8.3 kcal/mol prediction)", fontsize=10.5, fontweight="bold", color="#0F172A", pad=9)
ax.grid(axis="y", ls="--", alpha=0.6); ax.set_axisbelow(True)
ax.legend(loc="lower left", fontsize=7.7, frameon=True, facecolor="white", edgecolor="#CBD5E1")
ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

# Panel B: D7 Alternative Scaffold Epitope Proof (2B0U Follistatin-ONLY vs 7U5P ActRIIA)
ax = fig.add_subplot(gs[0, 1])
ax.set_facecolor("#F8F9FA")
sub_e = ep.iloc[[0, 2, 3]].reset_index(drop=True)
xe = np.arange(len(sub_e))
bwe = 0.34
b10 = ax.bar(xe - bwe / 2, sub_e["pct_identical_to_BMP10"], width=bwe, color="#2471A3", label="% Identical to BMP10")
b9 = ax.bar(xe + bwe / 2, sub_e["pct_identical_to_BMP9"], width=bwe, color="#1E8449", label="% Identical to BMP9")
for b, v in zip(b10, sub_e["pct_identical_to_BMP10"]):
    ax.text(b.get_x() + b.get_width() / 2, v + 1.2, f"{v:.1f}%", ha="center", fontsize=8.2, fontweight="bold", color="#0F172A")
for b, v in zip(b9, sub_e["pct_identical_to_BMP9"]):
    ax.text(b.get_x() + b.get_width() / 2, v + 1.2, f"{v:.1f}%", ha="center", fontsize=8.2, fontweight="bold", color="#0F172A")
ax.set_xticks(xe)
ax.set_xticklabels([
    f"ActRIIA Knuckle\n(Sotatercept, {int(sub_e.loc[0,'n_activinA_residues'])} res)",
    f"Follistatin-ONLY\n(Wrist Face, {int(sub_e.loc[1,'n_activinA_residues'])} res!)",
    f"Full Activin A\n({int(sub_e.loc[2,'n_activinA_residues'])} res)",
], fontsize=8.1, fontweight="bold", color="#1E293B")
ax.set_ylim(0, 62)
ax.set_ylabel("% Sequence Identity to Activin A (Lower = Easier to Spare!)", fontsize=8.7, color="#334155")
ax.set_title("B. 2B0U Follistatin-Only Wrist Epitope vs. ActRIIA\n(32 vs. 18 residues; 31.2% identity to BMP9 and BMP10)", fontsize=10.5, fontweight="bold", color="#0F172A", pad=9)
ax.grid(axis="y", ls="--", alpha=0.6); ax.set_axisbelow(True)
ax.legend(loc="upper right", fontsize=7.9, frameon=True, facecolor="white", edgecolor="#CBD5E1")
ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

# Panel C: D8 Real Bulk Cell-Type Dilution (60,790 real nuclei)
ax = fig.add_subplot(gs[1, 0])
ax.set_facecolor("#F8F9FA")
sc_top = sc[sc["top_celltype"] == "EC"].head(9).iloc[::-1].reset_index(drop=True)
ysc = np.arange(len(sc_top))
ax.barh(ysc, sc_top["signal_dilution_pct_in_bulk"], height=0.66, color="#D97706", edgecolor="white")
for i, r in sc_top.iterrows():
    ax.text(r["signal_dilution_pct_in_bulk"] + 1.2, i, f"{r['signal_dilution_pct_in_bulk']:.0f}% washed out ({r['EC_enrichment_vs_bulk']:.1f}× EC)",
            va="center", fontsize=7.3, fontweight="bold", color="#0F172A")
ax.set_yticks(ysc); ax.set_yticklabels(sc_top["gene"], fontsize=8.4, fontweight="bold", color="#1E293B")
ax.set_xlim(0, 122)
ax.set_xlabel("% of True EC Signal Lost in Bulk Tissue (EC = 8.3% of nuclei)", fontsize=8.7, color="#334155")
ax.set_title("C. Bulk-Tissue Endothelial Signal Dilution (60,790 Nuclei)\n(EC = 8.3% of tissue; ESR2, ID1, KLF2, ACVRL1 diluted 67-74%)", fontsize=10.5, fontweight="bold", color="#0F172A", pad=9)
ax.grid(axis="x", ls="--", alpha=0.6); ax.set_axisbelow(True)
ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

# Panel D: D8 Two-Arm MR Status (GTEx v11 SuSiE PIP vs Live OpenTargets PAH)
ax = fig.add_subplot(gs[1, 1])
ax.set_facecolor("#F8F9FA")
scol = {
    "FULL_2ARM_ANCHOR": "#7D3C98",
    "EXPOSURE_READY_NOVEL_DARK_TARGET": "#1E8449",
    "KNOWN_PAH_GENE_NEEDS_CELL_EQTL": "#2471A3",
    "NEEDS_SC_EQTL_AND_PAH_GWAS": "#94A3B8",
}
for _, r in mr.iterrows():
    ax.scatter(r["max_vasc_pip"], r["OT_PAH_genetic"], s=92, color=scol[r["two_arm_mr_status"]], edgecolor="white", lw=0.8, zorder=4)
lbl_mr = {
    "SNAP25": (-0.03, 0.08, "right"),
    "TMEM38A": (-0.03, 0.16, "right"),
    "PRX": (-0.02, 0.08, "right"),
    "RPS20": (0.01, 0.13, "left"),
    "ANKRD10": (-0.01, 0.21, "center"),
    "ACVRL1": (0.03, 0.0, "left"),
    "BMPR2": (0.03, -0.02, "left"),
}
for g, (dx, dy, ha) in lbl_mr.items():
    rs = mr[mr["gene"] == g]
    if len(rs):
        r = rs.iloc[0]
        ax.annotate(g, (r["max_vasc_pip"], r["OT_PAH_genetic"]),
                    xytext=(r["max_vasc_pip"] + dx, r["OT_PAH_genetic"] + dy),
                    ha=ha, fontsize=7.6, fontweight="bold", color="#0F172A",
                    arrowprops=dict(arrowstyle="-", color="#64748B", lw=0.7))
ax.axvline(0.40, color="#1E8449", ls="--", lw=1.0)
ax.text(0.68, 0.52, "PREVIOUSLY UNASSOCIATED LOCI:\nStrong DNA switch (PIP ≥ 0.4)\n+ ZERO prior OpenTargets PAH\n→ Prime for PAH GWAS MR!",
        fontsize=7.3, fontweight="bold", color="#14532D", ha="center",
        bbox=dict(boxstyle="round,pad=0.28", facecolor="#ECFDF5", edgecolor="#10B981"))
ax.set_xlim(-0.06, 1.09); ax.set_ylim(-0.08, 1.06)
ax.set_xlabel("GTEx v11 Vascular Causal Switch Probability (max PIP)", fontsize=8.8, color="#334155")
ax.set_ylabel("Live OpenTargets PAH Genetic Score (MONDO_0015924)", fontsize=8.7, color="#334155")
ax.set_title("D. GTEx v11 SuSiE PIP vs. OpenTargets PAH Genetic Score\n(ACVRL1 anchors both; SNAP25/TMEM38A/PRX previously unassociated)", fontsize=10.5, fontweight="bold", color="#0F172A", pad=9)
ax.grid(True, ls="--", alpha=0.6); ax.set_axisbelow(True)
ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

fig.text(
    0.5, 0.016,
    "Formal Lean 4 proofs: d7_alternative_scaffold_lower_overlap_margin & d8_celltype_dilution_attenuates_bulk_signal  •  deep_frontiers/results/d7–d8*.csv",
    ha="center", va="center", fontsize=8.1, color="#64748B",
)
out_png = FIG / "fig4_d7_d8_k75e_scaffold_cell_mr.png"
fig.savefig(out_png, dpi=180, facecolor="white")
print("Saved:", out_png)
