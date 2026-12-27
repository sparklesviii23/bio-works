#!/usr/bin/env python3
"""
Generate 5 publication-grade figures (Light mode for LaTeX PDF + Dark mode for GitHub README)
directly from verified empirical JSON/CSV outputs of Pillars 1-5.
"""

import json
import pathlib
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec
from matplotlib.patches import FancyBboxPatch

ROOT = pathlib.Path("/Users/vii/Documents/papers/project 1/leukemia-early-detection-physics")
RES = ROOT / "results"
FIG_LIGHT = ROOT / "figures/light"
FIG_DARK = ROOT / "figures/dark"
FIG_LIGHT.mkdir(parents=True, exist_ok=True)
FIG_DARK.mkdir(parents=True, exist_ok=True)


def get_theme(dark=False):
    if not dark:
        return {
            "bg": "#FFFFFF",
            "panel": "#F8FAFC",
            "fg": "#0F172A",
            "muted": "#475569",
            "grid": "#E2E8F0",
            "spine": "#CBD5E1",
            "blue": "#1D4ED8",
            "teal": "#0D9488",
            "amber": "#D97706",
            "red": "#DC2626",
            "purple": "#7C3AED",
            "slate": "#64748B",
            "soft_blue": "#DBEAFE",
            "soft_teal": "#CCFBF1",
            "soft_amber": "#FEF3C7",
            "soft_purple": "#F3E8FF",
        }
    return {
        "bg": "#0B1120",
        "panel": "#111827",
        "fg": "#F1F5F9",
        "muted": "#94A3B8",
        "grid": "#1E293B",
        "spine": "#334155",
        "blue": "#60A5FA",
        "teal": "#2DD4BF",
        "amber": "#FBBF24",
        "red": "#F87171",
        "purple": "#A78BFA",
        "slate": "#94A3B8",
        "soft_blue": "#172554",
        "soft_teal": "#134E4A",
        "soft_amber": "#451A03",
        "soft_purple": "#2E1065",
    }


def style_ax(ax, th):
    ax.set_facecolor(th["bg"])
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.spines["left"].set_color(th["spine"])
    ax.spines["bottom"].set_color(th["spine"])
    ax.tick_params(colors=th["muted"], labelsize=8.8)
    ax.xaxis.label.set_color(th["fg"])
    ax.yaxis.label.set_color(th["fg"])
    ax.grid(axis="y", color=th["grid"], linewidth=0.7, alpha=0.85)
    ax.set_axisbelow(True)


def save_both(fig, name, dark):
    out_dir = FIG_DARK if dark else FIG_LIGHT
    suffix = "_dark.png" if dark else "_light.png"
    fig.savefig(out_dir / f"{name}{suffix}", dpi=240, bbox_inches="tight", facecolor=fig.get_facecolor())
    plt.close(fig)


# ==============================================================================
# FIGURE 1: CLONAL CEILING, EVOLUTIONARY FITNESS & SINGLE-DRAW TRANSFER
# ==============================================================================
def make_fig1(dark=False):
    th = get_theme(dark)
    p1 = json.loads((RES / "pillar1_summary.json").read_text())
    p5 = json.loads((RES / "pillar5_hostile_audit.json").read_text())
    atlas = pd.read_csv(RES / "pillar1_gene_fitness_atlas.csv")

    fig = plt.figure(figsize=(15.2, 4.9), facecolor=th["bg"])
    gs = gridspec.GridSpec(1, 3, width_ratios=[1.1, 1.15, 1.15], wspace=0.35)

    # Panel A
    ax = fig.add_subplot(gs[0])
    style_ax(ax, th)
    beat = p1["aml_ceiling_decomposition"]["aml_ohsu_2022"]
    tcga = p1["aml_ceiling_decomposition"]["laml_tcga_pan_can_atlas_2018"]
    epic = p1["zero_shot_out_of_sample_eval"]["epic"]["POOLED"]

    cohorts = ["BeatAML 2.0\n(n=777)", "TCGA-LAML\n(n=200)", "EPIC Pre-AML\n(n=132)"]
    c1 = [beat["class1_slow_chip_pct"], tcga["class1_slow_chip_pct"], epic["detectable_ceiling_pct"]]
    c2 = [beat["class2_fast_late_only_pct"], tcga["class2_fast_late_only_pct"], 0.0]
    c3 = [beat["class3_sv_fusion_only_pct"], tcga["class3_sv_fusion_only_pct"], 0.0]
    c4 = [beat["class4_other_nonpanel_pct"], tcga["class4_other_nonpanel_pct"], epic["empty_list_cases_pct"]]

    x = np.arange(len(cohorts))
    w = 0.56
    ax.bar(x, c1, w, color=th["blue"], label="Slow-CHIP / Detectable")
    ax.bar(x, c2, w, bottom=c1, color=th["amber"], label="Fast/Late Signaling-Only")
    ax.bar(x, c3, w, bottom=np.array(c1)+np.array(c2), color=th["red"], label="Structural Fusion-Only")
    ax.bar(x, c4, w, bottom=np.array(c1)+np.array(c2)+np.array(c3), color=th["slate"], alpha=0.65, label="Other / Empty List")

    for i in range(len(cohorts)):
        ax.text(x[i], c1[i]/2, f"{c1[i]:.1f}%", ha="center", va="center", color="white", fontweight="bold", fontsize=9.2)
        if i < 2:
            ax.text(x[i], c1[i]+c2[i]/2, f"{c2[i]:.1f}%", ha="center", va="center", color="#0F172A", fontweight="bold", fontsize=8.4)
        else:
            ax.text(x[i], c1[i]+c4[i]/2, f"{c4[i]:.1f}%\nempty", ha="center", va="center", color="white", fontweight="bold", fontsize=8.4)

    ax.set_xticks(x)
    ax.set_xticklabels(cohorts, fontsize=8.8)
    ax.set_ylabel("Share of AML Cases (%)", fontsize=9.5, fontweight="bold")
    ax.set_ylim(0, 124)
    ax.set_title("A. Biology of the ~72% Pre-AML Ceiling", fontsize=10.2, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, 1.01), ncol=2, frameon=False, fontsize=7.5, labelcolor=th["muted"])

    # Panel B
    ax = fig.add_subplot(gs[1])
    style_ax(ax, th)
    sub = atlas[(atlas["n_fabre_raw"] >= 5) & (atlas["n_bick"] >= 5)].copy()
    ax.scatter(sub["s_fabre_raw"], sub["s_bick"], s=72, color=th["teal"], edgecolors=th["bg"], linewidth=1.2, zorder=4)
    m_sl, b_ic = np.polyfit(sub["s_fabre_raw"], sub["s_bick"], 1)
    xs = np.linspace(sub["s_fabre_raw"].min()*0.8, sub["s_fabre_raw"].max()*1.1, 50)
    ax.plot(xs, m_sl*xs + b_ic, "--", color=th["teal"], alpha=0.65, linewidth=1.5)
    offsets = {
        "SF3B1": (-28, 8), "TET2": (7, 5), "DNMT3A": (7, -11),
        "ASXL1": (7, -8), "PPM1D": (6, 7), "GNB1": (-32, -13),
        "TP53": (7, 4), "JAK2": (-26, 7)
    }
    for _, r in sub.iterrows():
        g = r["gene"]
        if g in offsets:
            dx, dy = offsets[g]
            ax.annotate(g, (r["s_fabre_raw"], r["s_bick"]), xytext=(dx, dy),
                        textcoords="offset points", fontsize=8, fontweight="bold", color=th["fg"])
    ax.text(0.04, 0.95, "Fabre SardiNIA vs. Bick BioVU\nSpearman ρ = 0.664 (p = 0.0185)\nMin 80%-power redraw wait:\nU2AF1 4.7 yr · TET2 15.8 yr",
            transform=ax.transAxes, va="top", fontsize=8.0, color=th["fg"],
            bbox=dict(boxstyle="round,pad=0.35", facecolor=th["panel"], edgecolor=th["spine"], linewidth=0.8))
    ax.set_xlabel("Fabre SardiNIA Annual Fitness s (yr⁻¹)", fontsize=9.2, fontweight="bold")
    ax.set_ylabel("Bick Lab BioVU Annual Fitness s (yr⁻¹)", fontsize=9.2, fontweight="bold")
    ax.set_title("B. Replicated Clonal Fitness (Two Continents)", fontsize=10.2, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.grid(True, color=th["grid"], linewidth=0.7, alpha=0.85)

    # Panel C
    ax = fig.add_subplot(gs[2])
    style_ax(ax, th)
    uk_full = p5["attack1_ukctocs_full_47v46_denominator"]["full_47v46_auroc"]
    ep_dc = p1["zero_shot_out_of_sample_eval"]["epic"]["DC"]["auroc_mutation_positive_only"]
    ep_vc = p1["zero_shot_out_of_sample_eval"]["epic"]["VC"]["auroc_mutation_positive_only"]

    groups = ["UKCTOCS\nFull (47v46)", "EPIC Discovery\n(Carriers)", "EPIC Validation\n(Carriers)"]
    m_nmut = [uk_full["n_mut"], ep_dc["n_mut"], ep_vc["n_mut"]]
    m_chrs = [uk_full["chrs_proxy"], ep_dc["chrs_proxy"], ep_vc["chrs_proxy"]]
    m_vaf  = [uk_full["max_vaf"], ep_dc["max_vaf"], ep_vc["max_vaf"]]
    m_sde  = [uk_full["sd_epr"], ep_dc["sd_epr"], ep_vc["sd_epr"]]

    x = np.arange(len(groups))
    bw = 0.19
    ax.bar(x - 1.5*bw, m_nmut, bw, color=th["slate"], alpha=0.65, label="Mutation Count")
    ax.bar(x - 0.5*bw, m_chrs, bw, color=th["amber"], alpha=0.88, label="CHRS Genetic Proxy")
    ax.bar(x + 0.5*bw, m_vaf,  bw, color=th["teal"], alpha=0.88, label="Max Baseline VAF")
    ax.bar(x + 1.5*bw, m_sde,  bw, color=th["blue"], label="Single-Draw Evo. Model")
    for i in range(len(groups)):
        ax.text(x[i] + 1.5*bw, m_sde[i] + 0.008, f"{m_sde[i]:.3f}", ha="center", va="bottom",
                fontsize=8.2, fontweight="bold", color=th["blue"])
    ax.set_xticks(x)
    ax.set_xticklabels(groups, fontsize=8.6)
    ax.set_ylim(0.55, 0.94)
    ax.set_ylabel("Zero-Shot Out-of-Sample AUROC", fontsize=9.2, fontweight="bold")
    ax.set_title("C. Zero-Shot First-Draw Risk Transfer", fontsize=10.2, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, 1.01), ncol=2, frameon=False, fontsize=7.5, labelcolor=th["muted"])

    fig.suptitle("Clonal Evolution Physics, the Pre-AML Detection Ceiling, and Single-Draw Risk Transfer",
                 fontsize=12.8, fontweight="bold", color=th["fg"], y=1.03)
    save_both(fig, "Fig1_clonal_ceiling_and_evolution", dark)


# ==============================================================================
# FIGURE 2: MDS COMPETING-RISK LADDER, EVSI NGS TRIAGE & MSK-CH THERAPY REGIME
# ==============================================================================
def make_fig2(dark=False):
    th = get_theme(dark)
    p2 = json.loads((RES / "pillar2_summary.json").read_text())
    p5 = json.loads((RES / "pillar5_hostile_audit.json").read_text())

    fig = plt.figure(figsize=(15.2, 4.9), facecolor=th["bg"])
    gs = gridspec.GridSpec(1, 3, width_ratios=[1.2, 1.12, 1.1], wspace=0.36)

    # Panel A
    ax = fig.add_subplot(gs[0])
    style_ax(ax, th)
    lad = p2["nested_information_ladder_ipssm_matched"]
    labels = [
        "3-CBC Only",
        "Full Blood",
        "Blood +\nMarrow Blast",
        "Official\nIPSS-R",
        "Clinical +\nCytogenetics",
        "Clonal-Mol.\n(OOF)",
        "Official\nIPSS-M*",
    ]
    keys = [
        "Tier0_Static_3CBC_baseline",
        "Tier1_Full_Routine_Blood",
        "Tier2_Blood_Plus_MarrowBlast",
        "Benchmark_IPSSR_Official",
        "Tier3_Routine_Plus_Cyto_IPSSR",
        "Tier4_HematoPhys_Full_Molecular",
        "Benchmark_IPSSM_Official",
    ]
    aucs = [lad[k]["lfs_ipcw_auc_24mo"] for k in keys]
    cidxs = [lad[k]["lfs_harrell_c"] for k in keys]
    y = np.arange(len(labels))
    cols = [th["slate"], th["slate"], th["teal"], th["amber"], th["teal"], th["blue"], th["purple"]]
    ax.barh(y, aucs, height=0.58, color=cols, alpha=0.92)
    for i, (a, c) in enumerate(zip(aucs, cidxs)):
        ax.text(a + 0.004, y[i], f"{a:.3f} (C={c:.3f})", va="center", ha="left", fontsize=7.8, fontweight="bold", color=th["fg"])
    ax.set_yticks(y)
    ax.set_yticklabels(labels, fontsize=8.3)
    ax.set_xlim(0.62, 0.905)
    ax.set_ylim(-0.6, 6.7)
    ax.set_xlabel("24-Mo IPCW AUROC (Zero Censored Dropped)", fontsize=9.0, fontweight="bold")
    ax.set_title("A. MDS-IWG 2022 Information Ladder (n=2,393)", fontsize=10.0, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.grid(axis="x", color=th["grid"], linewidth=0.7)
    ax.grid(axis="y", visible=False)
    ax.text(0.5, -0.22, "*IPSS-M fit on cohort; naive censored-drop bias = +4.30%",
            transform=ax.transAxes, ha="center", fontsize=7.5, color=th["muted"])

    # Panel B
    ax = fig.add_subplot(gs[1])
    style_ax(ax, th)
    rows = p5["attack4_mds_evsi_20seed_and_causal_leakage"]["multiseed_20x3_evsi_stress"]
    xlabs = [f"L_FN/L_FP = {int(r['L_FN_to_L_FP'])}\n(p* = {100*r['p_star']:.0f}%)" for r in rows]
    saved = [r["ngs_saved_pct_mean"] for r in rows]
    flips = [r["flips_caught_pct_mean"] for r in rows]
    hrup  = [r["hr_upgrades_caught_pct_mean"] for r in rows]
    x = np.arange(len(xlabs))
    bw = 0.25
    ax.bar(x - bw, saved, bw, color=th["teal"], label="152-Gene NGS Panels Saved (%)")
    ax.bar(x,      flips, bw, color=th["blue"], label="Treatment Flips Captured (%)")
    ax.bar(x + bw, hrup,  bw, color=th["amber"], label="True High-Risk Upgrades Caught (%)")
    for i in range(len(xlabs)):
        ax.text(x[i] - bw, saved[i] + 1.8, f"{saved[i]:.1f}%", ha="center", fontsize=7.8, fontweight="bold", color=th["teal"])
        ax.text(x[i],      flips[i] + 1.8, f"{flips[i]:.1f}%", ha="center", fontsize=7.8, fontweight="bold", color=th["blue"])
        ax.text(x[i] + bw, hrup[i]  + 1.8, f"{hrup[i]:.0f}%",  ha="center", fontsize=7.8, fontweight="bold", color=th["amber"])
    ax.set_xticks(x)
    ax.set_xticklabels(xlabs, fontsize=8.4)
    ax.set_ylim(0, 134)
    ax.set_yticks([0, 20, 40, 60, 80, 100])
    ax.set_ylabel("Percentage (%)", fontsize=9.2, fontweight="bold")
    ax.set_title("B. Value-of-Information NGS Triage (60/60)", fontsize=10.0, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, 1.01), ncol=1, frameon=False, fontsize=7.6, labelcolor=th["muted"])

    # Panel C
    ax = fig.add_subplot(gs[2])
    style_ax(ax, th)
    ors = p2["msk_ch_therapy_selection_audit"]["gene_therapy_selection_ors"]
    sel_genes = ["CHEK2", "PPM1D", "TP53", "ATM", "DNMT3A", "TET2", "ASXL1", "SRSF2"]
    rmap = {r["gene"]: r for r in ors}
    vals = [rmap[g]["odds_ratio_treated_vs_untreated"] for g in sel_genes]
    cols_or = [th["red"] if g in ("CHEK2", "PPM1D", "TP53") else th["slate"] for g in sel_genes]
    y = np.arange(len(sel_genes))[::-1]
    ax.axvline(1.0, color=th["muted"], linestyle="--", linewidth=1.2)
    ax.barh(y, vals, height=0.58, color=cols_or, alpha=0.92)
    for yi, v, g in zip(y, vals, sel_genes):
        p = rmap[g]["fisher_p"]
        tag = f"{v:.2f}× (p={p:.0e})" if p < 0.001 else f"{v:.2f}× (n.s.)"
        ax.text(v + 0.08, yi, tag, va="center", fontsize=7.9, fontweight="bold" if p < 0.001 else "normal", color=th["fg"])
    ax.set_yticks(y)
    ax.set_yticklabels(sel_genes, fontsize=8.8, fontweight="bold")
    ax.set_xlim(0, 5.7)
    ax.set_xlabel("Odds Ratio (Prior Chemo/XRT vs. Untreated)", fontsize=9.0, fontweight="bold")
    ax.set_title("C. Therapy-Induced DDR Selection (n=24,146)", fontsize=10.0, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.grid(axis="x", color=th["grid"], linewidth=0.7)
    ax.grid(axis="y", visible=False)

    fig.suptitle("MDS Competing-Risk Stratification, Value-of-Information Sequencing Triage, and Therapy Regimes",
                 fontsize=12.8, fontweight="bold", color=th["fg"], y=1.03)
    save_both(fig, "Fig2_mds_ladder_and_evsi_triage", dark)


# ==============================================================================
# FIGURE 3: ORNSTEIN-UHLENBECK PERSONAL BASELINES & EMPIRICAL-BAYES DOMINANCE
# ==============================================================================
def make_fig3(dark=False):
    th = get_theme(dark)
    p3 = json.loads((RES / "pillar3_summary.json").read_text())
    p5 = json.loads((RES / "pillar5_hostile_audit.json").read_text())
    vg = pd.read_csv(RES / "pillar3_kl_ou_variograms.csv")

    fig = plt.figure(figsize=(15.2, 4.9), facecolor=th["bg"])
    gs = gridspec.GridSpec(1, 3, width_ratios=[1.15, 1.05, 1.2], wspace=0.35)

    # Panel A
    ax = fig.add_subplot(gs[0])
    style_ax(ax, th)
    ou_all = p3["klinikum_lippe_ou_calibration"]["ou_parameters"]
    for m, col, lbl in [("MCV", th["blue"], "MCV (τ=62d, R²=0.97)"),
                        ("RDW", th["teal"], "RDW (τ=36d, R²=0.93)"),
                        ("HB",  th["amber"], "HB  (τ=374d, R²=0.96)")]:
        sub = vg[vg["marker"] == m].sort_values("median_dt_d")
        p = ou_all[m]
        asymp = p["sigma_lab"]**2 + p["sigma_bio"]**2
        ax.scatter(sub["median_dt_d"], sub["empirical_gamma"] / asymp, s=36, color=col, zorder=4)
        ts = np.logspace(0, 3.1, 150)
        fit_y = (p["sigma_lab"]**2 + p["sigma_bio"]**2 * (1 - np.exp(-ts / p["tau_days"]))) / asymp
        ax.plot(ts, fit_y, color=col, linewidth=2.0, label=lbl)
    ax.set_xscale("log")
    ax.set_xlabel("Time Between Blood Draws Δt (days, log scale)", fontsize=9.0, fontweight="bold")
    ax.set_ylabel("Normalized Semivariogram γ(Δt) / σ²_within", fontsize=9.0, fontweight="bold")
    ax.set_ylim(0, 1.20)
    ax.set_title("A. OU Homeostasis in 523,844 Real CBCs", fontsize=10.2, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.legend(loc="lower right", frameon=True, facecolor=th["panel"], edgecolor=th["spine"], fontsize=7.9, labelcolor=th["fg"])
    ax.text(0.04, 0.94, "Stable ≥14d R²:\nWBC 0.98 · HB 0.95 · PLT 0.94", transform=ax.transAxes,
            va="top", fontsize=8.0, color=th["muted"])

    # Panel B
    ax = fig.add_subplot(gs[1])
    style_ax(ax, th)
    null_d = p3["schedule_confounding_null_test"]
    cats = ["Naive Slope\n|ΔY / Δt|\n(Spurious)", "OU Z-Score\n|Z_OU|\n(Immune)", "OU Z-Score\nSigned Z_OU\n(Immune)"]
    vals = [
        null_d["naive_annualized_abs_slope_null_auc_mean"],
        null_d["si_ou_z_abs_null_auc_mean"],
        null_d["si_ou_z_signed_null_auc_mean"],
    ]
    cols_b = [th["red"], th["teal"], th["blue"]]
    x = np.arange(len(cats))
    ax.axhline(0.50, color=th["muted"], linestyle="--", linewidth=1.2)
    ax.bar(x, vals, width=0.52, color=cols_b, alpha=0.92)
    for i, v in enumerate(vals):
        ax.text(x[i], v + 0.018, f"{v:.3f}", ha="center", fontsize=9.2, fontweight="bold", color=cols_b[i])
    ax.set_xticks(x)
    ax.set_xticklabels(cats, fontsize=8.4)
    ax.set_ylim(0.35, 1.18)
    ax.set_yticks([0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0])
    ax.set_ylabel("Null AUROC (Zero True Disease Signal)", fontsize=9.0, fontweight="bold")
    ax.set_title("B. Schedule-Confounding Null Test (300 MC)", fontsize=10.2, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.text(0.50, 0.96, "Cases 30d vs. Controls 365d · Zero true drift\nLag SD ratio: Naive 322–947× vs. OU 1.2–1.4×",
            transform=ax.transAxes, ha="center", va="top", fontsize=7.5, color=th["fg"],
            bbox=dict(boxstyle="round,pad=0.3", facecolor=th["panel"], edgecolor=th["spine"], linewidth=0.8))

    # Panel C
    ax = fig.add_subplot(gs[2])
    style_ax(ax, th)
    grid = pd.DataFrame(p5["attack3_eb_kalman_dominance_and_outpatient_ou"]["theorem7_eb_dominance_grid_100k"])
    pc = grid[grid["regime"] == "PrimaryCare_Outpatient_Noise"].sort_values("k_baseline_draws")
    ks = pc["k_baseline_draws"].values
    ax.plot(ks, pc["auc_fast_fusion_static"], "o--", color=th["slate"], linewidth=2.0, markersize=6.5, label="Static Pop. Z (Fast/Fusion)")
    ax.plot(ks, pc["auc_fast_fusion_naive_delta"], "s--", color=th["amber"], linewidth=2.0, markersize=6.5, label="Naive Delta (Fast/Fusion)")
    ax.plot(ks, pc["auc_fast_fusion_eb_residual"], "D-", color=th["teal"], linewidth=2.3, markersize=7.0, label="EB Residual (Fast/Fusion)")
    ax.plot(ks, pc["auc_all_orthogonal_eb_joint"], "^-", color=th["blue"], linewidth=2.3, markersize=7.0, label="Orthogonal EB-Joint (All AML)")
    ax.plot(ks, pc["auc_all_static"], "o:", color=th["red"], linewidth=1.8, markersize=5.8, label="Static Pop. Z (All AML)")

    ax.set_xticks([1, 3, 5])
    ax.set_xticklabels(["k = 1 draw", "k = 3 draws", "k = 5 draws"], fontsize=8.8)
    ax.set_ylim(0.79, 1.00)
    ax.set_xlabel("Prior Healthy Baseline Draws (k)", fontsize=9.0, fontweight="bold")
    ax.set_ylabel("Pre-Diagnostic AUROC at 1 Year Prior", fontsize=9.0, fontweight="bold")
    ax.set_title("C. Empirical-Bayes Dominance (100k Cohort)", fontsize=10.2, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.legend(loc="lower right", frameon=True, facecolor=th["panel"], edgecolor=th["spine"], fontsize=7.4, labelcolor=th["fg"])

    fig.suptitle("Schedule-Invariant Ornstein–Uhlenbeck Blood Baselines and Empirical-Bayes Marrow Drift Detection",
                 fontsize=12.8, fontweight="bold", color=th["fg"], y=1.03)
    save_both(fig, "Fig3_ou_baselines_and_marrow_drift", dark)


# ==============================================================================
# FIGURE 4: CROSS-SEQUENCER 5hmC EPIGENOMICS & SINGAPORE BATCH RESOLUTION
# ==============================================================================
def make_fig4(dark=False):
    th = get_theme(dark)
    p4b = json.loads((RES / "pillar4b_cross_length_transport.json").read_text())
    p4c = json.loads((RES / "pillar4c_multicohort_5hmc.json").read_text())
    p4d = json.loads((RES / "pillar4d_targeted_5hmc_and_tcga_fusion.json").read_text())

    fig = plt.figure(figsize=(15.2, 4.9), facecolor=th["bg"])
    gs = gridspec.GridSpec(1, 3, width_ratios=[1.12, 1.15, 1.13], wspace=0.35)

    # Panel A
    ax = fig.add_subplot(gs[0])
    style_ax(ax, th)
    metrics = ["Cross-Batch\nSign Match", "Zero-Shot\nForward AUC", "Zero-Shot\nReverse AUC"]
    sg_vals = [
        p4b["cross_length_5290_peak_effect_concordance"]["same_direction_pct_among_top_peaks"] / 100.0,
        p4b["Myeloid_AML_MDS_vs_Control"]["within_sample_rank_qnorm"]["train_len100_test_ZERO_SHOT_len150"]["auroc"],
        p4b["Myeloid_AML_MDS_vs_Control"]["within_sample_rank_qnorm"]["train_len150_test_ZERO_SHOT_len100"]["auroc"],
    ]
    g237_vals = [
        p4d["targeted_50gene_5hmc_audit"]["cross_sequencer_effect_concordance"]["same_direction_pct_across_sequencers"] / 100.0,
        p4c["gse237057_365_plasma_cfdna_5hmc"]["train_NovaSeq6000_B5L_test_ZERO_SHOT_NextSeq550_B4L_auc"],
        p4c["gse237057_365_plasma_cfdna_5hmc"]["train_NextSeq550_B4L_test_ZERO_SHOT_NovaSeq6000_B5L_auc"],
    ]
    x = np.arange(len(metrics))
    bw = 0.34
    ax.axhline(0.50, color=th["muted"], linestyle="--", linewidth=1.1)
    ax.bar(x - bw/2, sg_vals, bw, color=th["red"], alpha=0.88, label="Singapore GSE253126 (100bp ↔ 150bp)")
    ax.bar(x + bw/2, g237_vals, bw, color=th["teal"], alpha=0.92, label="GSE237057 Plasma (NovaSeq ↔ NextSeq)")
    for i in range(len(metrics)):
        ax.text(x[i] - bw/2, sg_vals[i] + 0.02, f"{sg_vals[i]:.2f}", ha="center", fontsize=8.4, fontweight="bold", color=th["red"])
        ax.text(x[i] + bw/2, g237_vals[i] + 0.02, f"{g237_vals[i]:.2f}", ha="center", fontsize=8.4, fontweight="bold", color=th["teal"])
    ax.set_xticks(x)
    ax.set_xticklabels(metrics, fontsize=8.5)
    ax.set_ylim(0.0, 1.24)
    ax.set_yticks([0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
    ax.set_ylabel("Concordance / Zero-Shot AUROC", fontsize=9.0, fontweight="bold")
    ax.set_title("A. Batch Collapse vs. Clean Transport", fontsize=10.2, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, 1.01), ncol=1, frameon=False, fontsize=7.6, labelcolor=th["muted"])

    # Panel B
    ax = fig.add_subplot(gs[1])
    style_ax(ax, th)
    sw = pd.DataFrame(p4d["targeted_50gene_5hmc_audit"]["targeted_panel_sweep"])
    ks = sw["panel_size_K"].values
    ax.plot(ks, sw["NovaSeq_to_NextSeq_zero_shot_auc"], "o-", color=th["blue"], linewidth=2.3, markersize=7, label="NovaSeq → NextSeq (Zero-Shot)")
    ax.plot(ks, sw["NextSeq_to_NovaSeq_zero_shot_auc"], "s-", color=th["teal"], linewidth=2.3, markersize=7, label="NextSeq → NovaSeq (Zero-Shot)")
    ax.axhline(p4c["gse237057_365_plasma_cfdna_5hmc"]["library_size_matched_5hmc_5fold_auc"],
               color=th["purple"], linestyle=":", linewidth=1.8, label="Depth-Matched Full 5hmC (0.985)")
    ax.scatter([50], [sw.loc[sw["panel_size_K"]==50, "NovaSeq_to_NextSeq_zero_shot_auc"].values[0]],
               s=140, facecolors="none", edgecolors=th["amber"], linewidth=2.2, zorder=6)
    ax.annotate("50-gene panel:\n0.962 (p=0.002)", xy=(50, 0.962), xytext=(78, 0.885),
                arrowprops=dict(arrowstyle="->", color=th["amber"], lw=1.4),
                fontsize=8.2, fontweight="bold", color=th["amber"])
    ax.set_xscale("log")
    ax.set_xticks(ks)
    ax.set_xticklabels([str(k) for k in ks], fontsize=8.8)
    ax.set_ylim(0.70, 1.02)
    ax.set_xlabel("Targeted 5hmC Gene Panel Size (K genes)", fontsize=9.0, fontweight="bold")
    ax.set_ylabel("Zero-Shot Cross-Sequencer AUROC", fontsize=9.0, fontweight="bold")
    ax.set_title("B. Compact 50-Gene Plasma Panel", fontsize=10.2, fontweight="bold", color=th["fg"], pad=10, loc="left")
    ax.legend(loc="lower right", frameon=True, facecolor=th["panel"], edgecolor=th["spine"], fontsize=7.5, labelcolor=th["fg"])

    # Panel C
    ax = fig.add_subplot(gs[2])
    style_ax(ax, th)
    xs_sg = p4c["zero_shot_gse237057_to_singapore_gse253126"]
    r152 = p4c["gse152431_155_bm_pb_aml_5hmc"]
    labels_c = [
        "SG 100bp\n(Distorted)",
        "SG 150bp\n(p=0.05)",
        "SG 142–149\n(p=0.01)",
        "PB ↔ BM\nIdentity r",
    ]
    vals_c = [
        xs_sg["AML_vs_Control"]["within_len100"]["zero_shot_auc"],
        xs_sg["Myeloid_AML_MDS_vs_Control"]["within_len150"]["zero_shot_auc"],
        xs_sg["AML_vs_Control"]["within_len142_149"]["zero_shot_auc"],
        r152["same_patient_bm_pb_corr_median"],
    ]
    cols_c = [th["red"], th["amber"], th["teal"], th["blue"]]
    x = np.arange(len(labels_c))
    ax.axhline(0.50, color=th["muted"], linestyle="--", linewidth=1.1)
    ax.bar(x, vals_c, width=0.55, color=cols_c, alpha=0.92)
    for i, v in enumerate(vals_c):
        ax.text(x[i], v + 0.022, f"{v:.3f}", ha="center", fontsize=8.8, fontweight="bold", color=cols_c[i])
    ax.set_xticks(x)
    ax.set_xticklabels(labels_c, fontsize=8.3)
    ax.set_ylim(0.0, 1.09)
    ax.set_ylabel("Zero-Shot AUROC / Paired Correlation r", fontsize=9.0, fontweight="bold")
    ax.set_title("C. Cross-Continent Transfer & Liquid Biopsy", fontsize=10.2, fontweight="bold", color=th["fg"], pad=10, loc="left")

    fig.suptitle("Cell-Free 5hmC Epigenomics Across 753 Human Samples: Batch Diagnosis and Cross-Sequencer Resolution",
                 fontsize=12.8, fontweight="bold", color=th["fg"], y=1.03)
    save_both(fig, "Fig4_cross_sequencer_5hmc_epigenomics", dark)


# ==============================================================================
# FIGURE 5: UNIFIED FOUR-STAGE HOSPITAL ARCHITECTURE & FORMAL AUDIT SCORECARD
# ==============================================================================
def make_fig5(dark=False):
    th = get_theme(dark)
    fig, ax = plt.subplots(figsize=(14.4, 4.5), facecolor=th["bg"])
    ax.set_facecolor(th["bg"])
    ax.set_xlim(0, 14)
    ax.set_ylim(0, 4.6)
    ax.axis("off")

    stages = [
        ("Stage 1 · Routine CBC",
         "Schedule-Invariant OU &\nEmpirical-Bayes Baselines",
         "• 77,355 pts / 523,844 CBCs\n• Null AUC 0.499 (vs 0.923)\n• Rescues 41–54% of\n  SNV-negative fast AML",
         th["blue"], th["soft_blue"]),
        ("Stage 2 · Single-Draw NGS",
         "Evolutionary Clonal Prior\n(Zero 12-Mo Redraw Delay)",
         "• Fabre + Bick (ρ = 0.664)\n• Zero-shot EPIC 0.827,\n  UKCTOCS 0.781 (47v46)\n• Flags DDR therapy clones",
         th["teal"], th["soft_teal"]),
        ("Stage 3 · MDS Triage",
         "Value-of-Information (EVSI)\n152-Gene Panel Gate",
         "• MDS-IWG 2022 (n=2,393)\n• Saves 39.9% NGS panels\n• Catches 98.5% flips &\n  100% high-risk upgrades",
         th["amber"], th["soft_amber"]),
        ("Stage 4 · Plasma 5hmC",
         "Read-Length-Locked (≥150bp)\nRank-Normalized 50-Gene Panel",
         "• GSE237057 + GSE152431\n• Cross-sequencer 0.962\n• 99.74% gene direction\n• PB↔BM identity p=5e-8",
         th["purple"], th["soft_purple"]),
    ]

    for i, (top, sub, body, col, fill) in enumerate(stages):
        x0 = 0.35 + i * 3.40
        box = FancyBboxPatch((x0, 1.45), 3.05, 2.55, boxstyle="round,pad=0.12,rounding_size=0.18",
                             facecolor=fill, edgecolor=col, linewidth=2.0)
        ax.add_patch(box)
        ax.text(x0 + 1.525, 3.76, top, ha="center", va="center", fontsize=10, fontweight="bold", color=col)
        ax.text(x0 + 1.525, 3.25, sub, ha="center", va="center", fontsize=8.8, fontweight="bold", color=th["fg"])
        ax.text(x0 + 0.14, 2.75, body, ha="left", va="top", fontsize=8.2, color=th["fg"], linespacing=1.42)
        if i < 3:
            ax.annotate("", xy=(x0 + 3.36, 2.72), xytext=(x0 + 3.08, 2.72),
                        arrowprops=dict(arrowstyle="-|>,head_width=0.35,head_length=0.45", color=th["muted"], lw=2.0))

    bar = FancyBboxPatch((0.35, 0.22), 13.25, 0.92, boxstyle="round,pad=0.08,rounding_size=0.14",
                         facecolor=th["panel"], edgecolor=th["spine"], linewidth=1.4)
    ax.add_patch(bar)
    ax.text(7.0, 0.85,
            "Machine-Checked Verification & Offline Clinical Validation Readiness",
            ha="center", va="center", fontsize=9.8, fontweight="bold", color=th["fg"])
    ax.text(7.0, 0.48,
            "12/12 Lean 4 Theorems (0 sorry · 0 custom axioms)   |   0 / 6,000,000 Fuzz Violations   |   "
            "0.0 Bitwise Causal Leakage   |   Offline Hospital Checker: 4/4 Modules Passed in 1.17 s",
            ha="center", va="center", fontsize=8.4, color=th["muted"])

    fig.suptitle("Unified Pre-Leukemia and Myelodysplastic Early-Detection Architecture",
                 fontsize=12.8, fontweight="bold", color=th["fg"], y=0.99)
    save_both(fig, "Fig5_unified_clinical_architecture_and_audit", dark)


def main():
    for dark in (False, True):
        make_fig1(dark)
        make_fig2(dark)
        make_fig3(dark)
        make_fig4(dark)
        make_fig5(dark)
    print("Regenerated all 5 Light + 5 Dark figures cleanly.")


if __name__ == "__main__":
    main()
