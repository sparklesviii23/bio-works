#!/usr/bin/env python3
"""Quickly regenerate polished fig3_q4_bmp9_pareto_3d.png from saved CSVs (no GPU rerun)."""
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

ov_df = pd.read_csv(RES / "q4_interface_footprint_overlap.csv")
scr_df = pd.read_csv(RES / "q4_3site_openmm_gbn2_screen.csv")
md_win = pd.read_csv(RES / "q4_winner_explicit_tip3p_md.csv")
w8 = pd.read_csv(W8_MD)
md_all = pd.concat([
    w8[["system", "sim_ps", "mean_rmsd_A", "mean_contacts_4p5A", "mean_polar_3p5A", "sb_mean_A", "sb_pct_closed_lt4A"]],
    md_win[["system", "sim_ps", "mean_rmsd_A", "mean_contacts_4p5A", "mean_polar_3p5A", "sb_mean_A", "sb_pct_closed_lt4A"]],
], ignore_index=True)
winner_name = str(md_win["winner_variant"].iloc[0])

plt.rcParams.update({"font.family": "DejaVu Sans", "axes.edgecolor": "#CBD5E1", "grid.color": "#E2E8F0"})
fig = plt.figure(figsize=(15.6, 10.6), dpi=180)
fig.patch.set_facecolor("white")
gs = gridspec.GridSpec(2, 2, figure=fig, left=0.075, right=0.97, top=0.875, bottom=0.078, hspace=0.35, wspace=0.25)

fig.suptitle(
    "Three-Dimensional ActRIIA-BMP9 Epitope Overlap and F102A Explicit-Solvent MD",
    fontsize=16.0, fontweight="bold", color="#0F172A", y=0.968,
)
fig.text(
    0.5, 0.936,
    "5 crystal structures  •  19-variant 3rd-site GPU screen (AMBER14+GBn2)  •  Explicit TIP3P salty-water MD falsifies neutral F102A",
    ha="center", va="center", fontsize=10.1, color="#475569",
)

# Panel A
ax = fig.add_subplot(gs[0, 0])
ax.set_facecolor("#F8F9FA")
sub_o = ov_df[(ov_df["lig1"] == "ActivinA_7U5P") & (ov_df["lig2"] != "ActivinA_7U5P")].sort_values("cosine_sim", ascending=True)
yo = np.arange(len(sub_o))
w = 0.35
ax.barh(yo + w / 2, sub_o["cosine_sim"], height=w, color="#2471A3", label="Cosine Similarity (contact weights)")
ax.barh(yo - w / 2, sub_o["jaccard_overlap"], height=w, color="#1E8449", label="Jaccard Overlap (shared residues)")
for i, (_, r) in enumerate(sub_o.iterrows()):
    ax.text(r["cosine_sim"] + 0.015, i + w / 2, f"{r['cosine_sim']:.2f}", va="center", fontsize=8.0, fontweight="bold", color="#1E293B")
    ax.text(r["jaccard_overlap"] + 0.015, i - w / 2, f"{r['jaccard_overlap']:.2f}", va="center", fontsize=8.0, fontweight="bold", color="#1E293B")
ax.set_yticks(yo)
ax.set_yticklabels(sub_o["lig2"].str.replace("_", "\n"), fontsize=8.8, fontweight="bold", color="#1E293B")
ax.set_xlim(0, 1.12)
ax.set_xlabel("Binding Footprint Similarity to Activin A (1.0 = identical pocket)", fontsize=9.0, color="#334155")
ax.set_title("A. Receptor Footprint Overlap Across Five Crystal Complexes\n(BMP9 shares 77.8% of Activin A residues vs. 66.7% for BMP10)", fontsize=10.7, fontweight="bold", color="#0F172A", pad=9)
ax.grid(axis="x", linestyle="--", alpha=0.6); ax.set_axisbelow(True)
ax.legend(loc="lower right", fontsize=8.0, frameon=True, facecolor="white", edgecolor="#CBD5E1")
ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

# Panel B (clean non-overlapping labels!)
ax = fig.add_subplot(gs[0, 1])
ax.set_facecolor("#F8F9FA")
neut = scr_df[scr_df["dQ"] == 0]
chg = scr_df[scr_df["dQ"] != 0]
ax.scatter(neut["dddE_BMP10_vs_ActA"], neut["dddE_BMP9_vs_ActA"], s=92, color="#1E8449", edgecolor="white", lw=0.8, label="Charge-Neutral (dQ = 0)", zorder=5)
ax.scatter(chg["dddE_BMP10_vs_ActA"], chg["dddE_BMP9_vs_ActA"], s=92, color="#D97706", marker="^", edgecolor="white", lw=0.8, label="Charged (dQ ≠ 0, flagged)", zorder=5)
ax.axhline(0, color="#334155", lw=0.9, ls="--"); ax.axvline(0, color="#334155", lw=0.9, ls="--")
lpos = {
    "WT": (-1.2, -1.8, "right"),
    "I83N": (-2.4, 0.8, "right"),
    "I83N+Y51S": (3.8, 3.3, "left"),
    "+F102A": (3.3, 6.2, "left"),
    "+K75A": (4.0, 1.3, "left"),
    "+K75E": (-0.6, 8.2, "right"),
    "+K95I": (-19.0, -14.0, "left"),
}
for v, (tx, ty, ha) in lpos.items():
    rs = scr_df[scr_df["variant"] == v]
    if len(rs):
        r = rs.iloc[0]
        ax.annotate(
            v, (r["dddE_BMP10_vs_ActA"], r["dddE_BMP9_vs_ActA"]),
            xytext=(tx, ty), ha=ha, va="center",
            fontsize=7.3, fontweight="bold", color="#0F172A",
            arrowprops=dict(arrowstyle="-", color="#64748B", lw=0.7),
        )
ax.text(0.98, 0.06, "Note: Static GBn2 hits must\npass moving TIP3P water MD!\n(see Panel C →)", transform=ax.transAxes,
        ha="right", va="bottom", fontsize=7.3, color="#7C2D12", fontweight="bold",
        bbox=dict(boxstyle="round,pad=0.25", facecolor="#FFF7ED", edgecolor="#F97316", lw=0.9))
ax.set_xlim(-22, 9.0); ax.set_ylim(-18, 10.8)
ax.set_xlabel("BMP10 Selectivity vs Activin A  (ΔΔΔE, kcal/mol →)", fontsize=9.0, color="#334155")
ax.set_ylabel("BMP9 Selectivity vs Activin A  (ΔΔΔE, kcal/mol →)", fontsize=9.0, color="#334155")
ax.set_title("B. 19-Variant Third-Site Implicit-Solvent Screen (AMBER14+GBn2)\n(Static candidates including F102A and K75E prior to saline MD)", fontsize=10.7, fontweight="bold", color="#0F172A", pad=9)
ax.grid(True, linestyle="--", alpha=0.6); ax.set_axisbelow(True)
ax.legend(loc="upper left", fontsize=7.8, frameon=True, facecolor="white", edgecolor="#CBD5E1")
ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

# Panel C (show exact BMP9 0 label explicitly!)
ax = fig.add_subplot(gs[1, 0])
ax.set_facecolor("#F8F9FA")
md_idx = md_all.set_index("system")
v_list = ["WT", "I83N", "I83N_Y51S", "WINNER3"]
v_lbls = ["WT\n(Original)", "I83N\n(1-Spot)", "I83N+Y51S\n(BEST!)", f"3-Spot\n({winner_name} FAILS)"]
xv = np.arange(len(v_list))
bw = 0.25
for j, (lig, lbl, col) in enumerate([("ActA_7U5P", "Activin A (want UP)", "#C0392B"), ("BMP10_7PPA", "BMP10 (want DOWN)", "#2471A3"), ("BMP9_4FAO", "BMP9 (want DOWN)", "#1E8449")]):
    wt_c = md_idx.loc[f"WT_{lig}", "mean_contacts_4p5A"]
    deltas = [md_idx.loc[f"{v}_{lig}", "mean_contacts_4p5A"] - wt_c for v in v_list]
    bs = ax.bar(xv + (j - 1) * bw, deltas, width=bw, color=col, label=lbl, edgecolor="white")
    for b, dv, vn in zip(bs, deltas, v_list):
        if vn == "WT":
            continue
        ax.text(b.get_x() + b.get_width() / 2, dv + (1.4 if dv >= 0 else -1.8), f"{dv:+.0f}",
                ha="center", va="bottom" if dv >= 0 else "top", fontsize=7.7, fontweight="bold", color="#1E293B")
ax.axhline(0, color="#334155", lw=1.0)
ax.set_xticks(xv); ax.set_xticklabels(v_lbls, fontsize=8.5, fontweight="bold", color="#1E293B")
ax.set_ylim(-50, 26)
ax.set_ylabel("Δ Heavy-Atom Contacts vs WT (explicit TIP3P water)", fontsize=8.9, color="#334155")
ax.set_title("C. Explicit Saline MD: F102A Fails vs. I83N+Y51S\n(BMP9 unchanged at +0.4 contacts; Activin A drops −8.9)", fontsize=10.7, fontweight="bold", color="#0F172A", pad=9)
ax.grid(axis="y", linestyle="--", alpha=0.6); ax.set_axisbelow(True)
ax.legend(loc="lower left", fontsize=7.8, frameon=True, facecolor="white", edgecolor="#CBD5E1")
ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

# Panel D
ax = fig.add_subplot(gs[1, 1])
ax.set_facecolor("#F8F9FA")
sb_pcts = [md_idx.loc[f"{v}_BMP9_4FAO", "sb_pct_closed_lt4A"] for v in v_list]
sb_dists = [md_idx.loc[f"{v}_BMP9_4FAO", "sb_mean_A"] for v in v_list]
b_sb = ax.bar(xv, sb_pcts, width=0.52, color=["#64748B", "#D97706", "#2471A3", "#C0392B"], edgecolor="white")
for b, p, d in zip(b_sb, sb_pcts, sb_dists):
    ax.text(b.get_x() + b.get_width() / 2, p + 2.5, f"{p:.0f}% closed\n({d:.2f} A)", ha="center", va="bottom", fontsize=8.5, fontweight="bold", color="#0F172A")
ax.set_xticks(xv); ax.set_xticklabels(v_lbls, fontsize=8.5, fontweight="bold", color="#1E293B")
ax.set_ylim(0, 128)
ax.set_ylabel("% Time BMP9 ARG14–GLU33 Latch Closed (<4.0 A)", fontsize=8.9, color="#334155")
ax.set_title("D. Persistent BMP9 ARG14-GLU33 Salt-Bridge Closure\n(86.7-100% closed across 1-, 2-, and 3-site ActRIIA variants)", fontsize=10.7, fontweight="bold", color="#0F172A", pad=9)
ax.grid(axis="y", linestyle="--", alpha=0.6); ax.set_axisbelow(True)
ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

fig.text(
    0.5, 0.016,
    "Formal proof: q4_pareto_selectivity_dominance_criterion (PHOpenFrontiers.lean)  •  OpenMM 8.6.1 GPU (22.0 min)  •  "
    "Data: open_frontiers/results/q4_*.csv",
    ha="center", va="center", fontsize=8.3, color="#64748B",
)
out_png = FIG / "fig3_q4_bmp9_pareto_3d.png"
fig.savefig(out_png, dpi=180, facecolor="white")
print("Polished:", out_png)
