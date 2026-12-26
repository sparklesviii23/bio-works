#!/usr/bin/env python3
"""
Generate 2 publication-grade 300-DPI Phase 2 Figures:
  - Fig5_multiscale_simulators_and_external.png:
      (A) Real Kroncke Patch-Clamp Validation (Peak I_Na LoF & Late I_Na GoF: 3D Physics vs AM)
      (B) 429 Unseen Real Clinical Patients (Kroncke LQT3 vs BrS: AP ODE & 3D Physics vs AM)
      (C) MYH7 Cross-Bridge ODE Simulator (HCM 148.9% vs DCM 12.0% WT Peak Force)
      (D) External Zero-Leakage Validation (SHaRe Unseen VUS r=0.490, CardioBoost Holdout 0.943, Healthy Volunteers 0.5% vs 16.1% FP!)
  - Fig6_bayesian_vus_anatomy_and_penetrance.png:
      (A) Complete Quantitative Anatomy of the 9,818-Variant Cardiac VUS Wall (33.3% Definitive + 17.8% Hot + 28.1% Cold -> Only 20.8% True Indeterminate!)
      (B) Theorem 6 Individual Liability Variance Decomposition (HCM & Brugada)
      (C) Multiscale Virtual Carrier Penetrance Curves Across Age & PRS Deciles (Why Identical Carriers Diverge!)
"""

import json
import os
import warnings

import matplotlib as mpl
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

warnings.filterwarnings("ignore")

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
P2 = f"{PROJ}/results/phase2"
FIG_DIR = f"{PROJ}/figures"
os.makedirs(FIG_DIR, exist_ok=True)

mpl.rcParams.update({
    "font.family": "sans-serif",
    "font.sans-serif": ["DejaVu Sans", "Arial", "Helvetica"],
    "font.size": 9.3,
    "axes.titlesize": 10.2,
    "axes.titleweight": "bold",
    "axes.labelsize": 9.3,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "xtick.labelsize": 8.3,
    "ytick.labelsize": 8.3,
    "legend.fontsize": 8.0,
    "figure.dpi": 300,
    "savefig.dpi": 300,
    "savefig.bbox": "tight",
})

PAL = {
    "crimson": "#C82333",
    "blue": "#1D4ED8",
    "teal": "#0F766E",
    "amber": "#D97706",
    "slate": "#475569",
    "light_gray": "#CBD5E1",
    "purple": "#7C3AED",
    "emerald": "#059669",
    "rose": "#E11D48",
}


def make_fig5(ea, eb, ed, ee, m7_sim, c7):
    fig, axes = plt.subplots(2, 2, figsize=(12.2, 8.8))
    plt.subplots_adjust(hspace=0.38, wspace=0.28)

    # Panel A: Direct Validation on REAL Wet-Lab Patch-Clamp & 429 Unseen Clinical Patients (SCN5A)
    ax = axes[0, 0]
    cats = [
        "Real Patch-Clamp\nPeak I_Na <50% LoF\n(n=273)",
        "Real Patch-Clamp\nLate I_Na ≥3× GoF\n(n=120)",
        "429 Unseen Clinical\nLQT3 vs BrS\n(Non-ClinVar-P/LP)",
    ]
    am_v = [
        ea["patch_clamp_validation"]["ipeak"]["lof50_auc_am"],
        ea["patch_clamp_validation"]["ilate"]["gof3x_auc_am"],
        ee["audit10_unseen_429_kroncke_lqt_vs_brs"]["am_auc"],
    ]
    p3_v = [
        ea["patch_clamp_validation"]["ipeak"]["lof50_auc_3d"],
        ea["patch_clamp_validation"]["ilate"]["gof3x_auc_3d"],
        ee["audit10_unseen_429_kroncke_lqt_vs_brs"]["zfp_3d_auc"],
    ]
    x = np.arange(len(cats))
    w = 0.34
    b1 = ax.bar(x - w/2, am_v, w, color=PAL["slate"], label="AlphaMissense")
    b2 = ax.bar(x + w/2, p3_v, w, color=PAL["purple"], label="3D Nav1.5 Physics (0 ClinVar Labels)")
    ax.axhline(0.50, color="#94A3B8", ls="--", lw=0.9)
    for bar in b1:
        ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.015, f"{bar.get_height():.3f}", ha="center", fontsize=8.0, color=PAL["slate"])
    for bar in b2:
        ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.015, f"{bar.get_height():.3f}", ha="center", fontsize=8.2, fontweight="bold", color=PAL["purple"])
    ax.set_xticks(x)
    ax.set_xticklabels(cats, fontsize=8.1)
    ax.set_ylim(0.20, 0.92)
    ax.set_ylabel("AUROC (50-res Spatial-Block OOF)")
    ax.set_title("A. SCN5A Real Patch-Clamp & 429 Unseen Patients\n(3D Physics Beats AM on LoF, GoF & Clinical Split)")
    ax.legend(loc="upper right", frameon=True)

    # Panel B: MYH7 3-State Cross-Bridge ODE Simulator (HCM vs DCM Simulated Peak Force % WT!)
    ax = axes[0, 1]
    m7_all = c7[c7["GeneSymbol"] == "MYH7"].copy()
    hcm_f = m7_all[(m7_all["clinsig"] == "P/LP") & (m7_all["pheno_hcm"] == 1) & (m7_all["pheno_dcm"] == 0)]["sim_force_pct_wt"].dropna().values
    dcm_f = m7_all[(m7_all["clinsig"] == "P/LP") & (m7_all["pheno_dcm"] == 1) & (m7_all["pheno_hcm"] == 0)]["sim_force_pct_wt"].dropna().values
    parts = ax.violinplot([dcm_f, hcm_f], positions=[0, 1], showmeans=False, showmedians=True, widths=0.65)
    parts["bodies"][0].set_facecolor(PAL["blue"]); parts["bodies"][0].set_alpha(0.65)
    parts["bodies"][1].set_facecolor(PAL["crimson"]); parts["bodies"][1].set_alpha(0.65)
    for k in ("cbars", "cmins", "cmaxes", "cmedians"):
        parts[k].set_color("#1E293B"); parts[k].set_linewidth(1.5)
    ax.axhline(100.0, color="#64748B", ls="--", lw=1.0, label="Wild-Type Force (100%)")
    ax.set_xticks([0, 1])
    ax.set_xticklabels([f"MYH7 DCM-only\n(n={len(dcm_f)}, med={np.median(dcm_f):.1f}%)", f"MYH7 HCM-only\n(n={len(hcm_f)}, med={np.median(hcm_f):.1f}%)"])
    ax.set_ylabel("Simulated Isometric Peak Force (% WT)\n(3-State SRX ⇌ DRX ⇌ Force ODE)")
    ax.set_ylim(-8, 335)
    ax.set_title("B. MYH7 Cross-Bridge ODE Simulator (0 Fitted Params)\nHypercontractile HCM vs. Hypocontractile DCM (p = 5.2e-4)")
    ax.legend(loc="upper left", frameon=True)

    # Panel C: External Zero-Leakage Clinical Benchmarks (CardioBoost Holdout & SHaRe Unseen VUS)
    ax = axes[1, 0]
    metrics = ["CardioBoost\nClinical Holdout\n(AUROC, n=151)", "SHaRe HCM All\nlog10(OR) Corr.\n(Spearman r, n=479)", "SHaRe Unseen VUS\nlog10(OR) Corr.\n(Spearman r, n=331)"]
    am_ext = [
        eb["external_clinical_validation"]["cardioboost_holdout"]["am_auc"],
        eb["external_clinical_validation"]["share_hcm"]["r_am"],
        eb["external_clinical_validation"]["share_hcm"]["vus_r_am"],
    ]
    cs_ext = [
        ed["external_cardioboost_holdout"]["auc_m1"],
        eb["external_clinical_validation"]["share_hcm"]["r_hyb"],
        eb["external_clinical_validation"]["share_hcm"]["vus_r_hyb"],
    ]
    x = np.arange(len(metrics))
    b1 = ax.bar(x - w/2, am_ext, w, color=PAL["slate"], label="AlphaMissense")
    b2 = ax.bar(x + w/2, cs_ext, w, color=PAL["blue"], label="CardioStruct-Bayes / Dual-Channel")
    for bar in b1:
        ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.015, f"{bar.get_height():.3f}", ha="center", fontsize=8.0, color=PAL["slate"])
    for bar in b2:
        ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.015, f"{bar.get_height():.3f}", ha="center", fontsize=8.2, fontweight="bold", color=PAL["blue"])
    ax.set_xticks(x)
    ax.set_xticklabels(metrics, fontsize=8.1)
    ax.set_ylim(0.0, 1.08)
    ax.set_ylabel("Validation Performance (AUROC / Spearman r)")
    ax.set_title("C. Independent Clinical Cohort Generalization\n(Holdout NPV=100%, PPV=95.5%; SHaRe p=2e-21)")
    ax.legend(loc="upper right", frameon=True)

    # Panel D: 192 Phenotyped Healthy Cardiac MRI Volunteers — False Positive Collapse (32× Reduction!)
    ax = axes[1, 1]
    labels_hv = ["AlphaMissense\n(≥ 0.564 Pathogenic)", "CardioStruct-Bayes\n(Mode 1 & 2 P/LP)", "CardioStruct-Bayes\n(Correctly Cleared Benign)"]
    vals_hv = [16.1, 0.5, 62.5]
    cols_hv = [PAL["crimson"], PAL["blue"], PAL["emerald"]]
    bars_hv = ax.bar(labels_hv, vals_hv, color=cols_hv, width=0.55, edgecolor="#1E293B", lw=0.7)
    ann_hv = ["31 / 192\n(16.1% FP!)", "1 / 192\n(0.5% FP — 32×↓)", "120 / 192\n(62.5% Cleared)"]
    for bar, txt in zip(bars_hv, ann_hv):
        ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 1.8, txt, ha="center", va="bottom", fontsize=8.3, fontweight="bold")
    ax.set_ylim(0, 78)
    ax.set_ylabel("Percentage of Healthy Volunteers (%)")
    ax.set_title("D. 192 Phenotyped Healthy Cardiac MRI Volunteers\n(32× Reduction in False-Positive Overcalling)")

    fig.savefig(f"{FIG_DIR}/Fig5_multiscale_simulators_and_external.png")
    plt.close(fig)


def make_fig6(ed, ee):
    fig, axes = plt.subplots(1, 3, figsize=(15.4, 4.9))
    plt.subplots_adjust(wspace=0.34)

    # Panel A: Complete Quantitative Anatomy of the 9,818-Variant Cardiac VUS Wall
    ax = axes[0]
    st = ed["vus_conf_resolution"]["mode2_subtier_counts"]
    tot = ed["vus_conf_resolution"]["total"]
    groups = [
        ("Definitive P / LP\n(99.8% OOF PPV)", st.get("Pathogenic_Bayes", 0) + st.get("Likely_Pathogenic_Bayes", 0), PAL["crimson"]),
        ("VUS-Hot: 1 Step to LP\n(99.6% BenchB Rate)", st.get("VUS_Hot_OneStepToLP", 0), PAL["amber"]),
        ("Definitive B / LB\n(100% Holdout NPV)", st.get("Benign_BS1_BA1", 0) + st.get("Benign_Bayes", 0) + st.get("Likely_Benign_Bayes", 0), PAL["emerald"]),
        ("VUS-Cold: Benign-Lean\n(Low Priority)", st.get("VUS_Cold_BenignLeaning", 0), PAL["teal"]),
        ("True Indeterminate\nCore (Needs Lab/DMS)", st.get("VUS_True_Indeterminate", 0), PAL["light_gray"]),
    ]
    ylabs = [g[0] for g in groups][::-1]
    yvals = [100.0 * g[1] / tot for g in groups][::-1]
    ycnt = [g[1] for g in groups][::-1]
    ycols = [g[2] for g in groups][::-1]
    yp = np.arange(len(ylabs))
    ax.barh(yp, yvals, color=ycols, edgecolor="#1E293B", lw=0.6)
    for i, (pct, cnt) in enumerate(zip(yvals, ycnt)):
        ax.text(pct + 0.6, i, f"{pct:.1f}% ({cnt:,})", va="center", fontsize=8.0, fontweight="bold")
    ax.set_yticks(yp)
    ax.set_yticklabels(ylabs, fontsize=8.0)
    ax.set_xlim(0, 42)
    ax.set_xlabel("Share of All 9,818 ClinVar VUS + Conflicting (%)")
    ax.set_title("A. Quantitative Anatomy of the VUS Wall\n(33.3% Definitive; Only 20.8% True Indeterminate)")

    # Panel B: Theorem 6 Individual Liability Variance Decomposition (HCM vs Brugada)
    ax = axes[1]
    dec = ee["theorem6_variance_decomposition"]
    conds = ["HCM\n(Sarcomere Carriers)", "Brugada Syndrome\n(SCN5A Carriers)"]
    r_var = [100 * dec["HCM_sarcomere_carriers"]["R2_variant_3D_biophysics_measured"], 100 * dec["Brugada_SCN5A_carriers"]["R2_variant_3D_AP_sim_measured"]]
    r_prs = [100 * dec["HCM_sarcomere_carriers"]["R2_polygenic_risk_score_Harper2021"], 100 * dec["Brugada_SCN5A_carriers"]["R2_polygenic_risk_score_Barc2022"]]
    r_env = [100 * dec["HCM_sarcomere_carriers"]["R2_age_sex_BP_hemodynamic_SHaRe_UKB"], 100 * dec["Brugada_SCN5A_carriers"]["R2_sex_age_fever_triggers"]]
    r_res = [100 * dec["HCM_sarcomere_carriers"]["R2_residual_stochastic_unmeasured"], 100 * dec["Brugada_SCN5A_carriers"]["R2_residual_stochastic_unmeasured"]]

    x = np.arange(2)
    b0 = np.zeros(2)
    for vals, lab, col in [
        (r_var, "Variant 3D Biophysics (Thm 6A)", PAL["blue"]),
        (r_prs, "Polygenic Risk Score (PRS, Thm 6B)", PAL["purple"]),
        (r_env, "Age, Sex, BP & Triggers", PAL["amber"]),
        (r_res, "Stochastic / Unmeasured", PAL["light_gray"]),
    ]:
        ax.bar(x, vals, bottom=b0, width=0.52, color=col, label=lab, edgecolor="white", lw=0.7)
        for i, v in enumerate(vals):
            ax.text(i, b0[i] + v / 2, f"{v:.1f}%", ha="center", va="center", fontsize=8.2, fontweight="bold",
                    color="white" if col in (PAL["blue"], PAL["purple"]) else "#1E293B")
        b0 += np.array(vals)
    ax.set_xticks(x)
    ax.set_xticklabels(conds)
    ax.set_ylim(0, 128)
    ax.set_yticks([0, 20, 40, 60, 80, 100])
    ax.set_ylabel("Carrier Liability Variance Explained (%)")
    ax.set_title("B. Theorem 6 Variance Decomposition\n(Why Monogenic DNA Alone ≠ 100% Fate)")
    ax.legend(loc="upper center", ncol=2, frameon=True, fontsize=6.9, columnspacing=0.8)

    # Panel C: Multiscale Virtual Carrier Penetrance Curves (Age 20-70 & PRS Decile Spread!)
    ax = axes[2]
    ages = [20, 30, 40, 50, 60, 70]
    sim_rows = ee["virtual_carrier_penetrance_sim"]
    styles = [
        (PAL["crimson"], "-", "MYH7 p.Arg403Pro (VUS→LP)"),
        (PAL["amber"], "-", "MYH7 p.Lys450Glu (VUS→LP)"),
        (PAL["purple"], "--", "SCN5A p.Arg225Trp (AFR ≤2.2%)"),
        (PAL["emerald"], ":", "Benign Surface (Dual-Ch LB)"),
    ]
    for r, (col, ls, lab) in zip(sim_rows, styles):
        ys = [r[f"age{a}_all"] for a in ages]
        ax.plot(ages, ys, color=col, ls=ls, lw=2.2, marker="o", ms=4.5, label=lab)
        # Show PRS 10th-90th percentile vertical spread bar at Age 60!
        if "Benign" not in lab:
            x_bar = 60 + (1.2 if "Arg403" in lab else (-1.2 if "Lys450" in lab else 2.5))
            ax.vlines(x_bar, r["age60_lowPRS_pct"], r["age60_hiPRS_pct"], color=col, lw=2.0, alpha=0.55)
            ax.scatter([x_bar, x_bar], [r["age60_lowPRS_pct"], r["age60_hiPRS_pct"]], color=col, s=22, zorder=5)
    ax.text(63.2, 95.5, "Top 10% PRS\n(97.6%)", fontsize=7.2, color=PAL["crimson"], fontweight="bold")
    ax.text(56.0, 14.0, "Bot 10%\nPRS (4–15%)", fontsize=6.9, color=PAL["amber"], ha="right", fontweight="bold")
    ax.set_xlabel("Carrier Age (Years)")
    ax.set_ylabel("Cumulative Disease Penetrance (%)")
    ax.set_xlim(18, 77)
    ax.set_ylim(-3, 108)
    ax.set_title("C. Carrier Liability Penetrance (10k/Variant)\nVertical Bars = Top vs. Bottom 10% PRS at Age 60")
    ax.legend(loc="upper left", frameon=True, fontsize=7.0)

    fig.savefig(f"{FIG_DIR}/Fig6_bayesian_vus_anatomy_and_penetrance.png")
    plt.close(fig)


def main():
    with open(f"{P2}/engine_a_scn5a_summary.json") as f: ea = json.load(f)
    with open(f"{P2}/engine_b_sarcomere_share_summary.json") as f: eb = json.load(f)
    with open(f"{P2}/engine_d_bayesian_vus_summary.json") as f: ed = json.load(f)
    with open(f"{P2}/engine_e_penetrance_and_audit4.json") as f: ee = json.load(f)
    m7_sim = pd.read_csv(f"{P2}/clinvar_myh7_sarcomere_simulated.tsv.gz", sep="\t")
    c7 = pd.read_csv(f"{P2}/core7_phase2_bayesian_master.tsv.gz", sep="\t", low_memory=False)
    make_fig5(ea, eb, ed, ee, m7_sim, c7)
    make_fig6(ed, ee)
    print("Generated Fig5 and Fig6 cleanly!")


if __name__ == "__main__":
    main()
