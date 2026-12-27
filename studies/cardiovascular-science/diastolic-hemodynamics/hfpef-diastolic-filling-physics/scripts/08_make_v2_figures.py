#!/usr/bin/env python3
"""
Paper 3 v2 (HFpEF Diastolic Filling-Pressure Physics) — Script 08:
Generates 6 publication-grade DeepMind-styled figures in BOTH Light (paper)
and Dark (README) themes from verified Paper 3 v2 JSON/CSV outputs.
"""

import os
import json
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.patches as patches

ROOT = "/Users/vii/Documents/papers/project 1/hfpef-diastolic-filling-physics"
RES = os.path.join(ROOT, "results")
FIG_L = os.path.join(ROOT, "figures", "light")
FIG_D = os.path.join(ROOT, "figures", "dark")
os.makedirs(FIG_L, exist_ok=True)
os.makedirs(FIG_D, exist_ok=True)

with open(os.path.join(RES, "v2_4chamber_and_20k_results.json")) as f:
    r20 = json.load(f)
with open(os.path.join(RES, "hostile_audit_v2_16attacks.json")) as f:
    aud = json.load(f)
with open(os.path.join(RES, "echoxflow_v2_summary.json")) as f:
    exf = json.load(f)
df_exf = pd.read_csv(os.path.join(RES, "echoxflow_v2_expanded_cohort.csv"))
df_20k = pd.read_csv(os.path.join(RES, "virtual_20k_v2_8pheno_trial.csv"))

# Also grab manual-vs-pixel scatter points directly by re-reading summary? Let's load exact scatter from script 05 cache if needed,
# or render exact clinical distribution + summary stats from df_exf + exf!

PAL = {
    "light": {
        "bg": "#FFFFFF", "panel": "#F8FAFC", "text": "#1F2937", "sub": "#4B5563",
        "grid": "#E5E7EB", "spine": "#CBD5E1",
        "blue": "#1A73E8", "teal": "#00897B", "green": "#0F9D58",
        "amber": "#E37400", "red": "#D93025", "purple": "#7B1FA2", "slate": "#64748B",
        "gray_fill": "#FEF3C7",
    },
    "dark": {
        "bg": "#0D1117", "panel": "#161B22", "text": "#E6EDF3", "sub": "#8B949E",
        "grid": "#262C36", "spine": "#30363D",
        "blue": "#58A6FF", "teal": "#2DD4BF", "green": "#3FB950",
        "amber": "#F0883E", "red": "#F85149", "purple": "#BC8CFF", "slate": "#8B949E",
        "gray_fill": "#2D2212",
    },
}


def setup_rc(theme):
    c = PAL[theme]
    plt.rcParams.update({
        "figure.facecolor": c["bg"],
        "axes.facecolor": c["panel"],
        "axes.edgecolor": c["spine"],
        "axes.labelcolor": c["text"],
        "text.color": c["text"],
        "xtick.color": c["sub"],
        "ytick.color": c["sub"],
        "grid.color": c["grid"],
        "grid.linestyle": "--",
        "grid.linewidth": 0.65,
        "font.family": "sans-serif",
        "font.sans-serif": ["DejaVu Sans", "Arial", "Helvetica"],
        "axes.titlesize": 11.2,
        "axes.titleweight": "bold",
        "axes.labelsize": 9.8,
        "xtick.labelsize": 8.6,
        "ytick.labelsize": 8.6,
        "legend.fontsize": 8.4,
        "legend.frameon": True,
        "legend.facecolor": c["bg"],
        "legend.edgecolor": c["spine"],
    })


def save_fig(fig, name, theme):
    out_dir = FIG_L if theme == "light" else FIG_D
    fig.savefig(os.path.join(out_dir, f"{name}.png"), dpi=220, bbox_inches="tight", pad_inches=0.20)
    plt.close(fig)


def make_fig1(theme):
    setup_rc(theme)
    c = PAL[theme]
    ode = r20["ode_4chamber"]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12.2, 4.8))
    fig.subplots_adjust(wspace=0.28)

    # Panel A: 3-state PCWP trajectory (Rest -> 1-min PLR -> 20W Exercise)
    x = np.array([0, 1, 2])
    labels_x = ["Rest\n(Baseline)", "1-Min PLR\n(No Bike, Thm 10)", "20W Exercise\n(Supine Ergometer)"]
    series = [
        ("Healthy_Lean", "Healthy Lean Control", c["green"], "o", "-"),
        ("Early_Euvolemic_HFpEF", "Early Euvolemic HFpEF", c["amber"], "s", "-"),
        ("Obese_Pericardial_HFpEF", "Obese Pericardial HFpEF", c["red"], "^", "-"),
        ("LA_Myopathy_AFib_HFpEF", "LA Myopathy / AFib HFpEF", c["purple"], "D", "-"),
        ("PreCapillary_PAH_NormalPCWP", "Pre-Capillary PAH (Normal PCWP)", c["blue"], "v", "--"),
        ("Primary_Severe_MR_NormalPCWP", "Primary Severe MR (Normal PCWP)", c["teal"], "P", "--"),
    ]
    for k, lbl, col, mk, ls in series:
        ys = [ode[k]["rest"]["PCWP_true_mmHg"], ode[k]["plr"]["PCWP_true_mmHg"], ode[k]["ex20w"]["PCWP_true_mmHg"]]
        ax1.plot(x, ys, marker=mk, linestyle=ls, color=col, linewidth=2.2, markersize=6.8, label=lbl)

    ax1.axhline(15.0, color=c["sub"], linestyle=":", linewidth=1.2)
    ax1.text(1.98, 14.3, "Rest HFpEF threshold (15 mmHg)", ha="right", va="top", fontsize=7.8, color=c["sub"])
    ax1.axhline(25.0, color=c["red"], linestyle=":", linewidth=1.2, alpha=0.8)
    ax1.text(1.98, 25.4, "Exercise HFpEF threshold (25 mmHg)", ha="right", va="bottom", fontsize=7.8, color=c["red"])
    ax1.set_xticks(x)
    ax1.set_xticklabels(labels_x)
    ax1.set_ylabel("True Coupled-ODE PCWP (mmHg)")
    ax1.set_ylim(4, 34.5)
    ax1.set_title("A. 4-Chamber ODE Hemodynamic Provocation Trajectories")
    ax1.grid(True, axis="y", alpha=0.6)
    ax1.legend(loc="upper left", ncol=2, fontsize=7.1, framealpha=0.94)

    # Panel B: Pericardial coupling & RAP/PCWP signature (Theorems 13 & 14)
    pkeys = ["Healthy_Lean", "Early_Euvolemic_HFpEF", "Primary_Severe_MR_NormalPCWP",
             "LA_Myopathy_AFib_HFpEF", "Obese_Pericardial_HFpEF", "PreCapillary_PAH_NormalPCWP"]
    plbls = ["Healthy\nLean", "Early\nHFpEF", "Primary\nMR", "LA Myo\nAFib", "Obese\nHFpEF", "Pre-Cap\nPAH"]
    p_peri = [ode[k]["rest"]["P_peri_mmHg"] for k in pkeys]
    rap_pcwp = [ode[k]["rest"]["RAP_over_PCWP"] for k in pkeys]
    cols = [c["green"], c["amber"], c["teal"], c["purple"], c["red"], c["blue"]]

    xi = np.arange(len(pkeys))
    bars = ax2.bar(xi - 0.18, p_peri, width=0.34, color=cols, alpha=0.88, label="Rest $P_{\\mathrm{peri}}$ (mmHg)")
    ax2_r = ax2.twinx()
    ax2_r.plot(xi + 0.18, rap_pcwp, color=c["text"], marker="o", linewidth=2.0, markersize=6.5, label="RAP / PCWP Ratio")
    ax2_r.axhline(1.0, color=c["blue"], linestyle="--", linewidth=1.1, alpha=0.75)
    ax2_r.text(0.1, 1.04, "RAP > PCWP (RV-dominant PAH, Thm 14)", fontsize=7.9, color=c["blue"])

    for i, (pp, rr) in enumerate(zip(p_peri, rap_pcwp)):
        ax2.text(i - 0.18, pp + 0.25, f"{pp:.1f}", ha="center", va="bottom", fontsize=7.8, color=c["text"])
        ax2_r.text(i + 0.18, rr + 0.045, f"{rr:.2f}", ha="center", va="bottom", fontsize=7.8, fontweight="bold", color=c["text"])

    ax2.set_xticks(xi)
    ax2.set_xticklabels(plbls, fontsize=8.3)
    ax2.set_ylabel("Resting Pericardial Pressure $P_{\\mathrm{peri}}$ (mmHg)")
    ax2_r.set_ylabel("Resting RAP / PCWP Ratio", color=c["text"])
    ax2.set_ylim(0, 12.2)
    ax2_r.set_ylim(0.3, 1.68)
    ax2.set_title("B. Exponential Pericardial Restraint vs. RV-Dominant PAH")
    ax2.grid(True, axis="y", alpha=0.55)
    h1, l1 = ax2.get_legend_handles_labels()
    h2, l2 = ax2_r.get_legend_handles_labels()
    ax2.legend(h1 + h2, l1 + l2, loc="upper left", fontsize=7.8, framealpha=0.92)

    save_fig(fig, "fig1_4chamber_ode_mechanisms", theme)


def make_fig2(theme):
    setup_rc(theme)
    c = PAL[theme]
    grps = r20["trial_20k"]["intl_16group_validation"]["groups"]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12.6, 5.1))
    fig.subplots_adjust(wspace=0.30)

    # Panel A: Parity plot (Predicted vs Invasive Catheter PCWP across 16 international cohorts, N=1,841)
    pcwp = np.array([g["PCWP_true"] for g in grps])
    nag = np.array([g["Nagueh"] for g in grps])
    df2 = np.array([g["DFPI_v2"] for g in grps])
    ns = np.array([g["N"] for g in grps])
    is_non_mayo = np.array([not (g["study"].startswith("Obokata") or g["study"].startswith("Reddy")) for g in grps])

    ax1.plot([5, 22], [5, 22], color=c["sub"], linestyle="--", linewidth=1.3, label="Perfect Parity (y = x)")
    ax1.fill_between([5, 22], [3.5, 20.5], [6.5, 23.5], color=c["blue"], alpha=0.08, label="±1.5 mmHg Tolerance Band")
    sizes = 28 + 0.38 * ns
    ax1.scatter(pcwp, nag, s=sizes, color=c["red"], alpha=0.52, marker="x", linewidths=1.8,
                label=f"Classic Nagueh E/e' (MAE = {r20['trial_20k']['intl_16group_validation']['MAE_Nagueh']:.2f} mmHg)")
    ax1.scatter(pcwp[~is_non_mayo], df2[~is_non_mayo], s=sizes[~is_non_mayo], color=c["blue"], edgecolor=c["bg"],
                linewidth=0.9, alpha=0.92, zorder=4, label="D-FPI v2 — Mayo Cath Cohorts (9 grps, N=764)")
    ax1.scatter(pcwp[is_non_mayo], df2[is_non_mayo], s=sizes[is_non_mayo], color=c["teal"], marker="D",
                edgecolor=c["bg"], linewidth=0.9, alpha=0.95, zorder=5,
                label="D-FPI v2 — Non-Mayo External (7 grps, N=1,077)")

    ax1.set_xlim(5.5, 21.5)
    ax1.set_ylim(5.5, 21.5)
    ax1.set_xlabel("Invasive Catheter Mean PCWP (mmHg)")
    ax1.set_ylabel("Non-Invasive Predicted PCWP (mmHg)")
    ax1.set_title("A. 16 International Catheter Cohorts (N = 1,841): 2.41× MAE Drop")
    ax1.grid(True, alpha=0.55)
    ax1.legend(loc="upper left", fontsize=7.5, framealpha=0.94)
    ax1.text(0.97, 0.06,
             f"Overall Zero-Regression MAE:\nNagueh: 2.30 mmHg (wtd 2.38)\nD-FPI v2: 0.95 mmHg (wtd 1.09)\nNon-Mayo Ext (N=1,077): 1.86 → 1.39",
             transform=ax1.transAxes, ha="right", va="bottom", fontsize=7.9,
             bbox=dict(boxstyle="round,pad=0.4", facecolor=c["bg"], edgecolor=c["spine"], alpha=0.95))

    # Panel B: Signed error bar chart across all 16 groups
    short_names = [
        "Obokata'17 Ctrl", "Obokata'17 HFpEF", "Obokata'17 Ob-Ctrl", "Obokata'17 Lean-HF", "Obokata'17 Ob-HF",
        "Reddy'20 Ctrl", "Reddy'20 NoAF", "Reddy'20 ParoxAF", "Reddy'20 PermAF",
        "Inoue'21 EHJ-CVI*", "JAHA'21 Ctrl*", "JAHA'21 HFpEF*",
        "OPTICS'20 PAH-Dev*", "OPTICS'20 HF-Dev*", "OPTICS'20 PAH-Val*", "OPTICS'20 HF-Val*",
    ]
    y = np.arange(len(grps))[::-1]
    e_nag = [g["err_Nagueh"] for g in grps]
    e_v2 = [g["err_v2"] for g in grps]
    ax2.barh(y + 0.19, e_nag, height=0.35, color=c["red"], alpha=0.62, label="Classic Nagueh Bias")
    ax2.barh(y - 0.19, e_v2, height=0.35, color=c["blue"], alpha=0.92, label="D-FPI v2 Bias")
    ax2.axvline(0.0, color=c["text"], linewidth=1.0)
    ax2.set_yticks(y)
    ax2.set_yticklabels(short_names, fontsize=7.5)
    ax2.set_xlabel("Signed Error: Predicted − Catheter PCWP (mmHg)")
    ax2.set_xlim(-4.4, 5.8)
    ax2.set_title("B. Cohort-Level Signed Bias (* = Pure Non-Mayo External)")
    ax2.grid(True, axis="x", alpha=0.55)
    ax2.legend(loc="lower right", fontsize=8.0, framealpha=0.94)

    save_fig(fig, "fig2_intl_16group_validation", theme)


def make_fig3(theme):
    setup_rc(theme)
    c = PAL[theme]
    bp = r20["trial_20k"]["by_phenotype"]
    esc = r20["trial_20k"]["hfpef_3tier_escalation"]
    a15 = aud["A15_A16_calibration_and_fixed_sensitivity"]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12.6, 5.0))
    fig.subplots_adjust(wspace=0.28)

    # Panel A: 8-Phenotype MAE Comparison (Nagueh vs v1 vs v2)
    porder = [
        ("NCD_Control", "NCD\nControl"),
        ("Early_Euvolemic_HFpEF", "Early\nHFpEF"),
        ("Overt_NonObese_HFpEF", "Overt\nHFpEF"),
        ("Obese_Pericardial_HFpEF", "Obese\nHFpEF"),
        ("LA_Myopathy_AFib_HFpEF", "LA Myo\nAFib"),
        ("MAC_Tethered_Control", "MAC\nControl"),
        ("PreCapillary_PAH", "Pre-Cap\nPAH*"),
        ("Primary_Severe_MR", "Primary\nMR*"),
    ]
    xi = np.arange(len(porder))
    w = 0.26
    m_nag = [bp[k]["Nagueh_MAE"] for k, _ in porder]
    m_v1 = [bp[k]["DFPI_v1_MAE"] for k, _ in porder]
    m_v2 = [bp[k]["DFPI_v2_MAE"] for k, _ in porder]

    ax1.bar(xi - w, m_nag, width=w, color=c["red"], alpha=0.72, label="Classic Nagueh E/e' (MAE 5.90)")
    ax1.bar(xi, m_v1, width=w, color=c["amber"], alpha=0.80, label="D-FPI v1 Ungated (MAE 2.63)")
    ax1.bar(xi + w, m_v2, width=w, color=c["blue"], alpha=0.95, label="D-FPI v2 Full Thm 1–14 (MAE 1.99)")
    for i in [5, 6, 7]:
        ax1.text(i + w, m_v2[i] + 0.28, f"{m_v2[i]:.2f}", ha="center", va="bottom",
                 fontsize=7.6, fontweight="bold", color=c["blue"])

    ax1.set_xticks(xi)
    ax1.set_xticklabels([lbl for _, lbl in porder], fontsize=8.0)
    ax1.set_ylabel("Resting PCWP MAE vs. Truth (mmHg)")
    ax1.set_ylim(0, 15.2)
    ax1.set_title("A. 20,000-Patient 8-Phenotype Trial (* = v2 Breakthroughs)")
    ax1.grid(True, axis="y", alpha=0.55)
    ax1.legend(loc="upper left", fontsize=7.8, framealpha=0.94)

    # Panel B: 3-Tier Clinical Escalation AUROC + Fixed-Sensitivity Specificity
    tiers = ["Classic\nRest E/e'", "D-FPI v1\n(Rest)", "D-FPI v2\n(Rest)",
             "Tier 1: Rest +\nIntraBeat (T11)", "Tier 2: 1-Min\nPLR (T10)", "Tier 3: 20W\nBike (T7B)"]
    aurocs = [
        esc["AUROC_Rest_Ee"], esc["AUROC_DFPI_v1"], esc["AUROC_DFPI_v2_Rest"],
        esc["AUROC_Tier1_Rest_IntraBeat"], esc["AUROC_Tier2_1min_PLR"], esc["AUROC_Tier3_20W_Exercise"],
    ]
    tcols = [c["red"], c["amber"], c["blue"], c["purple"], c["teal"], c["green"]]
    xt = np.arange(len(tiers))
    bars = ax2.bar(xt, aurocs, width=0.58, color=tcols, alpha=0.90)
    for b, val in zip(bars, aurocs):
        ax2.text(b.get_x() + b.get_width() / 2, val + 0.008, f"{val:.3f}",
                 ha="center", va="bottom", fontsize=8.4, fontweight="bold", color=c["text"])

    ax2.set_xticks(xt)
    ax2.set_xticklabels(tiers, fontsize=7.7)
    ax2.set_ylabel("All-HFpEF Detection AUROC (N = 20,000)")
    ax2.set_ylim(0.65, 1.035)
    ax2.set_title("B. 3-Tier Escalation Pathway (Rest → IntraBeat → PLR → 20W)")
    ax2.grid(True, axis="y", alpha=0.55)
    ax2.text(0.98, 0.05,
             f"Matched-Sensitivity Specificity:\n"
             f"• Rest PCWP≥15 @ 85% Sens:\n   E/e' {a15['Spec_at_85pct_Sens_Classic_Ee_Rest15']:.1f}% → D-FPI v2 {a15['Spec_at_85pct_Sens_DFPI_v2_Rest15']:.1f}%\n"
             f"• All HFpEF @ 90% Sens:\n   E/e' {a15['Spec_at_90pct_Sens_Classic_Ee_AllHFpEF']:.1f}% → 1-Min PLR {a15['Spec_at_90pct_Sens_Tier2_1min_PLR_AllHFpEF']:.1f}%",
             transform=ax2.transAxes, ha="right", va="bottom", fontsize=7.6,
             bbox=dict(boxstyle="round,pad=0.4", facecolor=c["bg"], edgecolor=c["spine"], alpha=0.95))

    save_fig(fig, "fig3_20k_8phenotype_and_escalation", theme)


def make_fig4(theme):
    setup_rc(theme)
    c = PAL[theme]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12.6, 4.8))
    fig.subplots_adjust(wspace=0.30)

    # Panel A: Theorem 12 RR-Matched Index-Beat Contraction on Real Akershus Hospital Exams (n=21)
    sub = df_exf[df_exf["Ee_rr_matched_range"].notna()].sort_values("Ee_all_range", ascending=False).reset_index(drop=True)
    xi = np.arange(len(sub))
    ax1.bar(xi - 0.18, sub["Ee_all_range"], width=0.35, color=c["red"], alpha=0.68,
            label=f"All Non-Simultaneous Pairs (Median = {exf['theorem12_rr_matching']['median_all_pair_range']:.2f})")
    ax1.bar(xi + 0.18, sub["Ee_rr_matched_range"], width=0.35, color=c["teal"], alpha=0.92,
            label=f"RR-Matched Index Beats ≤60 ms (Median = {exf['theorem12_rr_matching']['median_rr_matched_range']:.2f})")
    ax1.set_xlabel("Real Akershus Hospital Patient Exam (Ordered by Raw Beat Spread)")
    ax1.set_ylabel("Intra-Exam E/e' Peak-to-Peak Range")
    ax1.set_title("A. Theorem 12: RR-Matching Cuts E/e' Spread (−21.3%)")
    ax1.grid(True, axis="y", alpha=0.55)
    ax1.legend(loc="upper right", fontsize=7.7, framealpha=0.94)
    ax1.text(0.98, 0.66,
             f"Manual Caliper vs. Clutter-Removed Pixel:\n"
             f"• Mitral E (n={exf['manual_vs_pixel_E']['n']}): r = {exf['manual_vs_pixel_E']['r']:.3f}, MAE = {exf['manual_vs_pixel_E']['MAE_cms']:.1f} cm/s\n"
             f"• Tissue e' (n={exf['manual_vs_pixel_eprime']['n']}): r = {exf['manual_vs_pixel_eprime']['r']:.3f}, MAE = {exf['manual_vs_pixel_eprime']['MAE_cms']:.2f} cm/s\n"
             f"• Beat-selection crosses E/e'=8: {exf['pct_single_beat_crosses_8']:.1f}% of exams",
             transform=ax1.transAxes, ha="right", va="top", fontsize=7.6,
             bbox=dict(boxstyle="round,pad=0.4", facecolor=c["bg"], edgecolor=c["spine"], alpha=0.95))

    # Panel B: Real-Hospital Septal vs Lateral e' Divergence & Clinical Gray-Zone Summary
    div_vals = df_exf["ep_div_pct"].dropna().values
    ee_vals = df_exf["Ee_med"].dropna().values
    ax2.hist(ee_vals, bins=np.linspace(2, 18, 13), color=c["blue"], alpha=0.78, edgecolor=c["bg"], linewidth=0.9)
    ax2.axvspan(8.0, 14.0, color=c["amber"], alpha=0.18, label="Guideline Gray Zone (E/e' 8–14)")
    ax2.axvline(8.0, color=c["amber"], linestyle="--", linewidth=1.4)
    ax2.axvline(14.0, color=c["red"], linestyle="--", linewidth=1.4, label="Elevated Threshold (E/e' > 14)")
    ax2.set_xlabel("Real Akershus Hospital Exam Median E/e'")
    ax2.set_ylabel("Number of Real Clinical Exams")
    ax2.set_title("B. Akershus E/e' Distribution & Annular Divergence")
    ax2.grid(True, axis="y", alpha=0.55)
    ax2.legend(loc="upper right", fontsize=7.8, framealpha=0.94)
    ax2.text(0.98, 0.56,
             f"Akershus Cohort (21 Exams, 183 Beats):\n"
             f"• Median E/e': {exf['Ee_median']:.2f} ({exf['pct_in_gray_8_14']:.1f}% gray zone)\n"
             f"• Septal–Lateral e' divergence:\n   Median {exf['median_ep_septal_lateral_div_pct']:.1f}%, {exf['pct_ep_div_gt_45pct']:.1f}% exceed 45% (Thm 4)\n"
             f"• Median Intra-Beat DCI: {exf['median_DCI_intrabeat_curvature']:.3f}\n"
             f"• HR drift >5 bpm between clips: {exf['pct_delta_hr_gt_5bpm']:.1f}%",
             transform=ax2.transAxes, ha="right", va="top", fontsize=7.6,
             bbox=dict(boxstyle="round,pad=0.4", facecolor=c["bg"], edgecolor=c["spine"], alpha=0.95))

    save_fig(fig, "fig4_echoxflow_v2_real_hospital_audit", theme)


def make_fig5(theme):
    setup_rc(theme)
    c = PAL[theme]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12.6, 5.0))
    fig.subplots_adjust(wspace=0.28)

    # Panel A: Hostile Stress-Test False-Positive Collapse across Major Confounders
    cats = ["MAC Tether\n(A02, n=1,398)", "Primary MR\n(A05, n=1,618)",
            "Pre-Cap PAH\nRest (A06)", "Pre-Cap PAH\n+PLR (A06)", "Tachy Fusion\n(A07)"]
    fp_base = [
        aud["A02_mac_tethering"]["classic_Ee_FP_pct"],
        aud["A05_primary_severe_mr_deloading"]["classic_Ee_FP_pct"],
        aud["A06_precapillary_pah_gate"]["DFPI_v1_ungated_FP_pct"],
        aud["A06_precapillary_pah_gate"]["DFPI_v1_ungated_FP_pct"],
        aud["A07_tachycardia_fusion"]["raw_FP_pct"],
    ]
    fp_v2 = [
        aud["A02_mac_tethering"]["DFPI_v2_FP_pct"],
        aud["A05_primary_severe_mr_deloading"]["DFPI_v2_MR_FP_pct"],
        aud["A06_precapillary_pah_gate"]["DFPI_v2_gated_FP_pct"],
        aud["A06_precapillary_pah_gate"]["DFPI_v2_PLR_FP_pct"],
        aud["A07_tachycardia_fusion"]["fusion_safe_FP_pct"],
    ]
    xi = np.arange(len(cats))
    ax1.bar(xi - 0.19, fp_base, width=0.36, color=c["red"], alpha=0.74, label="Baseline (Classic E/e' or Ungated v1)")
    ax1.bar(xi + 0.19, fp_v2, width=0.36, color=c["teal"], alpha=0.94, label="D-FPI v2 Physics-Guarded (Thm 4/9/14)")
    for i, (b0, b1) in enumerate(zip(fp_base, fp_v2)):
        ax1.text(i - 0.19, b0 + 1.4, f"{b0:.1f}%", ha="center", va="bottom", fontsize=7.8, color=c["red"], fontweight="bold")
        ax1.text(i + 0.19, b1 + 1.4, f"{b1:.1f}%", ha="center", va="bottom", fontsize=7.8, color=c["teal"], fontweight="bold")

    ax1.set_xticks(xi)
    ax1.set_xticklabels(cats, fontsize=8.0)
    ax1.set_ylabel("False-Positive Rate (%)")
    ax1.set_ylim(0, 84)
    ax1.set_title("A. 16-Attack Hostile Audit: Confounder False-Positive Collapse")
    ax1.grid(True, axis="y", alpha=0.55)
    ax1.legend(loc="upper right", fontsize=7.8, framealpha=0.94)

    # Panel B: OOD Power-Law/Fung Misspecification (A09), Triple Confounder (A13), & Calibration (A15)
    metrics = ["OOD Power-Law\nMAE (mmHg)\n(n=5,000)", "Triple Confounder\nObese+AF+MR\nMAE (mmHg)",
               "OOD Power-Law\nAUROC\n(×10)", "Calibration\nBrier Score\n(×10)"]
    base_m = [
        aud["A09_ood_constitutive_misspecification_powerlaw_fung"]["Nagueh_OOD_MAE"],
        aud["A13_triple_confounder_obese_afib_mr"]["Nagueh_MAE"],
        aud["A09_ood_constitutive_misspecification_powerlaw_fung"]["Nagueh_OOD_AUROC"] * 10.0,
        aud["A15_A16_calibration_and_fixed_sensitivity"]["Brier_Classic_Ee"] * 10.0,
    ]
    v2_m = [
        aud["A09_ood_constitutive_misspecification_powerlaw_fung"]["DFPI_v2_OOD_MAE"],
        aud["A13_triple_confounder_obese_afib_mr"]["DFPI_v2_MAE"],
        aud["A09_ood_constitutive_misspecification_powerlaw_fung"]["DFPI_v2_OOD_AUROC"] * 10.0,
        aud["A15_A16_calibration_and_fixed_sensitivity"]["Brier_DFPI_v2"] * 10.0,
    ]
    xm = np.arange(len(metrics))
    ax2.bar(xm - 0.19, base_m, width=0.36, color=c["red"], alpha=0.72, label="Classic Nagueh E/e'")
    ax2.bar(xm + 0.19, v2_m, width=0.36, color=c["blue"], alpha=0.94, label="D-FPI v2")
    raw_lbls_b = ["2.64", "5.86", "0.881", "0.224"]
    raw_lbls_v = ["1.71", "2.42", "0.959", "0.079"]
    for i in range(len(metrics)):
        ax2.text(i - 0.19, base_m[i] + 0.22, raw_lbls_b[i], ha="center", va="bottom", fontsize=7.9, color=c["red"], fontweight="bold")
        ax2.text(i + 0.19, v2_m[i] + 0.22, raw_lbls_v[i], ha="center", va="bottom", fontsize=7.9, color=c["blue"], fontweight="bold")

    ax2.set_xticks(xm)
    ax2.set_xticklabels(metrics, fontsize=7.9)
    ax2.set_ylabel("Metric Value (Scaled for Joint Comparison)")
    ax2.set_ylim(0, 14.2)
    ax2.set_title("B. OOD Constitutive Physics, Triple Confounder & Calibration")
    ax2.grid(True, axis="y", alpha=0.55)
    ax2.legend(loc="upper left", fontsize=7.8, framealpha=0.94)
    ax2.text(0.98, 0.97,
             "Explicit Clinical Safety Gates:\n"
             "• A08 Constrictive Pericarditis:\n   Annulus Reversus → CMR/CT\n"
             "• A10 Mitral Stenosis (MVA <2 cm²):\n   Excluded by design\n"
             "• A13 Triple Confounder Sens: 97.2%",
             transform=ax2.transAxes, ha="right", va="top", fontsize=7.4,
             bbox=dict(boxstyle="round,pad=0.35", facecolor=c["bg"], edgecolor=c["spine"], alpha=0.95))

    save_fig(fig, "fig5_hostile_audit_16_attacks", theme)


def make_fig6(theme):
    setup_rc(theme)
    c = PAL[theme]
    fig, ax = plt.subplots(figsize=(12.4, 5.4))
    ax.set_xlim(0, 100)
    ax.set_ylim(0, 56)
    ax.axis("off")
    fig.patch.set_facecolor(c["bg"])
    ax.set_facecolor(c["bg"])

    def box(x, y, w, h, title, body, edge, fill=None):
        fc = fill if fill else c["panel"]
        rect = patches.FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.6,rounding_size=1.4",
                                      linewidth=1.6, edgecolor=edge, facecolor=fc)
        ax.add_patch(rect)
        ax.text(x + w / 2, y + h - 2.3, title, ha="center", va="top", fontsize=9.0, fontweight="bold", color=edge)
        ax.text(x + w / 2, y + h / 2 - 1.4, body, ha="center", va="center", fontsize=7.9, color=c["text"], linespacing=1.32)

    def arrow(x1, y1, x2, y2, col=None):
        ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                    arrowprops=dict(arrowstyle="-|>,head_length=0.6,head_width=0.35", lw=1.6, color=col or c["sub"]))

    ax.text(50, 54.0, "Unified Diastolic Filling-Pressure Architecture (Theorems 1–14) & Prospective Cath-Lab Workflow",
            ha="center", va="top", fontsize=11.4, fontweight="bold", color=c["text"])

    # Row 1: Step 1 (Safety Gates) -> Step 2 (Physics De-Confounders) -> Step 3 (D-FPI v2 Core)
    box(2, 34, 28, 16, "1. Structural Safety Gates",
        "• Mitral Stenosis (MVA <2.0 cm², ΔP≥5)\n   → Exclude (A10)\n• Constrictive Pericarditis (Annulus\n   Reversus + >25% resp E) → CMR/CT (A08)",
        c["red"])
    box(35, 34, 30, 16, "2. Four Physics De-Confounders",
        "• Thm 9: Primary MR $E_{\\mathrm{fwd}} = E(1 - \\mathrm{RF})$\n• Thm 4: MAC Untethered $e'_{\\mathrm{eff}}$ Guard\n• Thm 12: RR-Matched Index Beats (≤60 ms)\n• Thm 14: Pre-Cap PAH LA-Load Gate $\\Gamma_{\\mathrm{LA}}$",
        c["purple"])
    box(70, 34, 28, 16, "3. Zero-Regression D-FPI v2",
        "$P_{\\mathrm{kin}}(4E_{\\mathrm{fwd}}^2) + P_{\\mathrm{stiff}}(1/\\mathrm{DT}^2)$\n$+ P_{\\mathrm{LA}}(\\mathrm{LAS}\\geq 15\\%) + \\Gamma_{\\mathrm{LA}}P_{\\mathrm{ext}}(\\mathrm{RAP})$\n$+ \\Gamma_{\\mathrm{TR}}P_{\\mathrm{tr}} + P_{\\mathrm{intra}}(T_{E-e'}, \\mathrm{DCI})$\n16-Cohort MAE: 0.95 mmHg | r = 0.865",
        c["blue"])

    arrow(30.8, 42, 34.2, 42)
    arrow(65.8, 42, 69.2, 42)

    # Row 2: Clinical Branches
    arrow(84, 33.2, 16, 24.8, c["green"])
    arrow(84, 33.2, 50, 24.8, c["amber"])
    arrow(84, 33.2, 84, 24.8, c["red"])

    box(2, 5, 28, 18.5, "Clear Low Pressure (< 12 mmHg)",
        "• Check Tier 1 Intra-Beat Wave:\n   $T_{E-e'} < 10$ ms & DCI < 1.15\n• If low risk + normal LA strain:\n   HFpEF unlikely (NPV >96%)\n• Primary MR / PAH safely cleared",
        c["green"])
    box(35, 5, 30, 18.5, "Equivocal / Euvolemic (12–15 mmHg)",
        "• Tier 1: Rest Intra-Beat (AUROC 0.975)\n• Tier 2: 1-Min Bedside PLR (Thm 10)\n   No bicycle needed! (AUROC 0.978,\n   Spec 93.3% @ 90% Sens, PAH FP 5.4%)\n• Tier 3: 20W Ergometer (AUROC 0.983)",
        c["amber"])
    box(70, 5, 28, 18.5, "Elevated PCWP (≥ 15 mmHg)",
        "• High-confidence Post-Capillary\n   Filling Pressure Elevation\n   (Spec 92.3% @ 85% Sens vs 52.6% E/e')\n• Target for Prospective Clinical\n   Paired RHC + Echo Validation",
        c["red"])

    save_fig(fig, "fig6_clinical_decision_architecture", theme)


def main():
    for th in ("light", "dark"):
        make_fig1(th)
        make_fig2(th)
        make_fig3(th)
        make_fig4(th)
        make_fig5(th)
        make_fig6(th)
    print("Generated all 6 Paper 3 v2 figures in Light and Dark themes successfully!")


if __name__ == "__main__":
    main()
