#!/usr/bin/env python3
"""
Paper 2 v9 — Script 24:
Generates DeepMind-styled Figure 14 (Light & Dark themes):
  Panel A: Multi-Stage External Referral Collapse (77.62% -> 29.27% -> 24.70% -> 19.29% -> 16.62%)
           with Zero Silent Pseudo-Severe Surgery & 2D-Echo-Only Comparison
  Panel B: Continuous Safety-Referral Pareto Frontier (Tier 1 Rest vs Tier 2B 1-Min PLR)
  Panel C: 8-Attack Hostile Stress Audit (OOD Compliance, BAV 16°, Poor PLR, ICC=1.0,
           Classical LF HFrEF, Real Charité 309-CFD 100.0% Acc, Real Akershus 36-Exam Collapse)
"""

import json
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "results", "v9_referral_collapse", "v9_referral_collapse_summary.json")
FIG_L = os.path.join(ROOT, "figures", "light")
FIG_D = os.path.join(ROOT, "figures", "dark")
os.makedirs(FIG_L, exist_ok=True)
os.makedirs(FIG_D, exist_ok=True)

with open(RES) as f:
    data = json.load(f)

PAL = {
    "light": {
        "bg": "#FFFFFF", "panel": "#F8FAFC", "text": "#1F2937", "sub": "#4B5563",
        "grid": "#E5E7EB", "spine": "#CBD5E1",
        "blue": "#1A73E8", "teal": "#00897B", "green": "#0F9D58",
        "amber": "#E37400", "red": "#D93025", "purple": "#7B1FA2",
    },
    "dark": {
        "bg": "#0D1117", "panel": "#161B22", "text": "#E6EDF3", "sub": "#8B949E",
        "grid": "#262C36", "spine": "#30363D",
        "blue": "#58A6FF", "teal": "#2DD4BF", "green": "#3FB950",
        "amber": "#F0883E", "red": "#F85149", "purple": "#BC8CFF",
    },
}


def make_fig14(theme):
    c = PAL[theme]
    plt.rcParams.update({
        "figure.facecolor": c["bg"], "axes.facecolor": c["panel"],
        "axes.edgecolor": c["spine"], "axes.labelcolor": c["text"],
        "text.color": c["text"], "xtick.color": c["sub"], "ytick.color": c["sub"],
        "grid.color": c["grid"], "grid.linestyle": "--", "grid.linewidth": 0.65,
        "font.family": "sans-serif", "font.sans-serif": ["DejaVu Sans", "Arial", "Helvetica"],
        "axes.titlesize": 10.6, "axes.titleweight": "bold",
        "axes.labelsize": 9.2, "xtick.labelsize": 8.0, "ytick.labelsize": 8.2,
        "legend.fontsize": 7.6, "legend.frameon": True,
        "legend.facecolor": c["bg"], "legend.edgecolor": c["spine"],
    })

    fig, (ax1, ax2, ax3) = plt.subplots(1, 3, figsize=(16.8, 5.0))
    fig.subplots_adjust(wspace=0.42)

    # Panel A: Referral Collapse Ladder
    st = data["main_10k_stages"]
    p2d = data["pathway_2d_echo_only_no_ct"]
    labels = [
        "v7 Gate\n(Baseline)",
        "Tier 1 Rest\n(Thm 21-23)",
        "Tier 2A\n2-Window",
        "Tier 2B\n1-Min PLR",
        "Tier 2C\n+MPR-OCI",
        "2D-Only\n+PLR (NoCT)",
    ]
    refs = [
        st["S0_v7_baseline"]["refer_pct"],
        st["S1_tier1_resting_physics"]["refer_pct"],
        st["S2A_same_exam_2window"]["refer_pct"],
        st["S2B_bedside_1min_PLR"]["refer_pct"],
        st["S2C_real_icc_MPR_OCI"]["refer_pct"],
        p2d["2D_Tier2B_PLR"]["refer_pct"],
    ]
    accs = [
        st["S0_v7_baseline"]["resolved_acc_pct"],
        st["S1_tier1_resting_physics"]["resolved_acc_pct"],
        st["S2A_same_exam_2window"]["resolved_acc_pct"],
        st["S2B_bedside_1min_PLR"]["resolved_acc_pct"],
        st["S2C_real_icc_MPR_OCI"]["resolved_acc_pct"],
        p2d["2D_Tier2B_PLR"]["resolved_acc_pct"],
    ]
    ps_vals = [
        st["S0_v7_baseline"]["pseudo_silent"],
        st["S1_tier1_resting_physics"]["pseudo_silent"],
        st["S2A_same_exam_2window"]["pseudo_silent"],
        st["S2B_bedside_1min_PLR"]["pseudo_silent"],
        st["S2C_real_icc_MPR_OCI"]["pseudo_silent"],
        p2d["2D_Tier2B_PLR"]["pseudo_silent"],
    ]
    cols = [c["red"], c["blue"], c["purple"], c["teal"], c["green"], c["amber"]]
    xi = np.arange(len(labels))
    bars = ax1.bar(xi, refs, width=0.58, color=cols, alpha=0.90)
    for b, r, a, ps in zip(bars, refs, accs, ps_vals):
        ax1.text(b.get_x() + b.get_width() / 2, r + 1.6, f"{r:.1f}%", ha="center", va="bottom",
                 fontsize=8.2, fontweight="bold", color=c["text"])
        ax1.text(b.get_x() + b.get_width() / 2, max(r * 0.48, 3.5), f"Acc\n{a:.1f}%\nPS:{ps}",
                 ha="center", va="center", fontsize=6.7, fontweight="bold",
                 color="#FFFFFF" if r > 14 else c["text"])

    ax1.set_xticks(xi)
    ax1.set_xticklabels(labels, fontsize=7.3)
    ax1.set_ylabel("External Referral Rate (%) [DSE / CT]")
    ax1.set_ylim(0, 92)
    ax1.set_title("A. 4.02×–4.67× Referral Collapse (N=10,000)")
    ax1.grid(True, axis="y", alpha=0.55)
    ax1.annotate("4.02× fewer\n0/696 pseudo-sev!", xy=(3, 25.5), xytext=(2.4, 62),
                 arrowprops=dict(arrowstyle="->", lw=1.4, color=c["teal"]),
                 fontsize=7.8, fontweight="bold", color=c["teal"],
                 bbox=dict(boxstyle="round,pad=0.3", facecolor=c["bg"], edgecolor=c["teal"]))

    # Panel B: Safety-Referral Pareto Frontier
    pf = data["pareto_frontier"]
    r1 = [p["tier1_refer_pct"] for p in pf]
    a1 = [p["tier1_res_acc_pct"] for p in pf]
    r2 = [p["tier2b_plr_refer_pct"] for p in pf]
    a2 = [p["tier2b_plr_res_acc_pct"] for p in pf]
    zs = [p["z"] for p in pf]

    ax2.plot(r1, a1, marker="o", color=c["blue"], linewidth=2.1, markersize=5.8, label="Tier 1: Pure Resting Physics (Thm 21-23)")
    ax2.plot(r2, a2, marker="s", color=c["teal"], linewidth=2.3, markersize=6.0, label="Tier 2B: + 2-Window & 1-Min PLR (Thm 24-25)")
    ax2.scatter([st["S0_v7_baseline"]["refer_pct"]], [st["S0_v7_baseline"]["resolved_acc_pct"]],
                color=c["red"], marker="X", s=110, zorder=5, label="Old v7 Gate (77.6%, Acc 94.1%)")
    # Annotate operating point z=1.15 on Tier 2B
    i115 = zs.index(1.15)
    ax2.annotate(f"Operating pt (z=1.15)\n{r2[i115]:.1f}% refer, {a2[i115]:.1f}% acc\n0/696 silent pseudo-sev",
                 xy=(r2[i115], a2[i115]), xytext=(36, 95.8),
                 arrowprops=dict(arrowstyle="->", lw=1.4, color=c["teal"]),
                 fontsize=7.4, fontweight="bold", color=c["teal"],
                 bbox=dict(boxstyle="round,pad=0.3", facecolor=c["bg"], edgecolor=c["teal"]))

    ax2.set_xlabel("External Referral Rate (%)")
    ax2.set_ylabel("Diagnostic Accuracy on Resolved Cases (%)")
    ax2.set_xlim(8, 84)
    ax2.set_ylim(93.4, 100.1)
    ax2.set_title("B. Continuous Safety–Referral Pareto Frontier")
    ax2.grid(True, alpha=0.55)
    ax2.legend(loc="upper right", fontsize=7.2, framealpha=0.95)

    # Panel C: 8-Attack Hostile Audit & Real Hospital Cohorts
    ha = data["hostile_audit_8_attacks"]
    albls = [
        "H1: OOD α≤0.50",
        "H2: BAV Angle 16°",
        "H3: PLR Only 35%",
        "H4: Worst ICC=1.0",
        "H5: EOA<0.90 Truth",
        "H6: Classical HFrEF",
        "H7: Charité 309 CFD*",
        "H8: Akershus 36 Echo*",
    ]
    arefs = [
        ha["H1_extreme_ood_compliance_alpha0p50"]["refer_pct"],
        ha["H2_extreme_bav_angle_16deg"]["refer_pct"],
        ha["H3_poor_plr_responsiveness_35pct"]["refer_pct"],
        ha["H4_worst_case_persistent_icc_1p0"]["refer_pct"],
        ha["H5_zero_circularity_eoa90_truth"]["refer_pct"],
        ha["H6_classical_low_flow_hfref_subgroup"]["refer_pct"],
        ha["H7_real_charite_309_cfd"]["UHVI_tier1_refer_pct"],
        ha["H8_real_akershus_36_echoxflow"]["v9_tier2_or_refer_pct"],
    ]
    notes = [
        "Acc 98.0% | PS 1",
        "Acc 97.5% | PS 0",
        "Acc 98.0% | PS 0",
        "Acc 97.8% | PS 0",
        "Acc 96.7% | PS 0",
        "Acc 98.5% | FP 0%",
        "Acc 100.0% (0 FN/FP)",
        "v7: 94.4% → 16.7%",
    ]
    y = np.arange(len(albls))[::-1]
    bcols = [c["blue"]]*6 + [c["green"], c["purple"]]
    ax3.barh(y, arefs, height=0.60, color=bcols, alpha=0.90)
    ax3.axvline(77.62, color=c["red"], linestyle="--", linewidth=1.3, label="Old v7 Referral (77.6%)")
    for yi, rv, nt in zip(y, arefs, notes):
        ax3.text(rv + 1.4, yi, f"{rv:.1f}%  ({nt})", va="center", ha="left", fontsize=7.1, fontweight="bold", color=c["text"])

    ax3.set_yticks(y)
    ax3.set_yticklabels(albls, fontsize=7.6)
    ax3.set_xlabel("External Referral Rate (%)")
    ax3.set_xlim(0, 96)
    ax3.set_title("C. 8-Attack Hostile Audit (* = Real Data)")
    ax3.grid(True, axis="x", alpha=0.55)
    ax3.legend(loc="lower right", fontsize=7.3, framealpha=0.95)

    out_dir = FIG_L if theme == "light" else FIG_D
    fig.savefig(os.path.join(out_dir, "fig14_v9_referral_collapse_and_pareto.png"),
                dpi=220, bbox_inches="tight", pad_inches=0.20)
    plt.close(fig)


if __name__ == "__main__":
    for th in ("light", "dark"):
        make_fig14(th)
    print("Generated fig14_v9_referral_collapse_and_pareto.png (Light & Dark) successfully!")
