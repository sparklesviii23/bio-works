#!/usr/bin/env python3
"""
Generate all 5 publication figures (Fig1–Fig5) in dual light and dark themes at 300 DPI
directly from verified study tables, ODE simulations, 10k clinical trial, and hostile audits.
"""

import argparse
import json
import os
import warnings

import matplotlib as mpl
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

warnings.filterwarnings("ignore")

THEMES = {
    "light": {
        "fig_bg": "#FFFFFF", "ax_bg": "#FFFFFF", "text": "#202124", "subtext": "#5F6368",
        "spine": "#BDC1C6", "grid": "#E8EAED", "diag": "#9AA0A6", "marker_edge": "#FFFFFF",
        "legend_bg": "#FFFFFF", "legend_ec": "#DADCE0", "box_blue_bg": "#E8F0FE", "box_red_bg": "#FCE8E6",
        "blue": "#1A73E8", "crimson": "#D93025", "teal": "#00897B", "amber": "#E37400",
        "purple": "#7B61FF", "emerald": "#188038", "slate": "#5F6368", "muted": "#DADCE0",
    },
    "dark": {
        "fig_bg": "#0D1117", "ax_bg": "#161B22", "text": "#E6EDF3", "subtext": "#9BA4B0",
        "spine": "#30363D", "grid": "#262C36", "diag": "#6E7681", "marker_edge": "#0D1117",
        "legend_bg": "#161B22", "legend_ec": "#30363D", "box_blue_bg": "#13233A", "box_red_bg": "#33161B",
        "blue": "#58A6FF", "crimson": "#FF6B6B", "teal": "#2DD4BF", "amber": "#FBBF24",
        "purple": "#A78BFA", "emerald": "#34D399", "slate": "#8B949E", "muted": "#30363D",
    },
}


def apply_theme(name):
    T = THEMES[name]
    mpl.rcParams.update({
        "font.family": "sans-serif",
        "font.sans-serif": ["DejaVu Sans", "Arial", "Helvetica"],
        "font.size": 9.2, "axes.titlesize": 10.1, "axes.titleweight": "bold", "axes.titlepad": 8.5,
        "axes.labelsize": 9.1, "axes.labelcolor": T["text"], "axes.titlecolor": T["text"],
        "axes.facecolor": T["ax_bg"], "axes.edgecolor": T["spine"], "axes.linewidth": 0.85,
        "axes.spines.top": False, "axes.spines.right": False, "axes.grid": True, "axes.axisbelow": True,
        "grid.color": T["grid"], "grid.linewidth": 0.6, "grid.alpha": 0.75,
        "figure.facecolor": T["fig_bg"], "savefig.facecolor": T["fig_bg"], "text.color": T["text"],
        "xtick.color": T["subtext"], "ytick.color": T["subtext"], "xtick.labelsize": 8.2, "ytick.labelsize": 8.2,
        "legend.fontsize": 7.6, "legend.facecolor": T["legend_bg"], "legend.edgecolor": T["legend_ec"],
        "legend.framealpha": 0.94, "figure.dpi": 300, "savefig.dpi": 300, "savefig.bbox": "tight", "savefig.pad_inches": 0.16,
    })
    return T


def style_leg(leg, T):
    if leg is None: return
    leg.get_frame().set_linewidth(0.7)
    for t in leg.get_texts(): t.set_color(T["text"])


def make_fig1(p1, p2, T, out_path):
    fig, axes = plt.subplots(2, 2, figsize=(12.6, 9.0))
    fig.subplots_adjust(hspace=0.40, wspace=0.28)

    # Panel A: Unsteady Navier-Stokes Systolic Pressure Waveforms (Theorem 1B!)
    ax = axes[0, 0]
    wf = p2["baseline_severe_as"]["waveforms"]
    t = np.array(wf["t_ms"])
    m = t <= 460
    ax.plot(t[m], np.array(wf["dP_SB"])[m], color=T["crimson"], lw=2.3, ls="--",
            label=f"Simplified Bernoulli 4v² (Mean = {p2['baseline_severe_as']['MG_SB_mmHg']:.1f} mmHg)")
    ax.plot(t[m], np.array(wf["dP_cath"])[m], color=T["blue"], lw=2.5,
            label=f"True Invasive Net ΔP (Mean = {p2['baseline_severe_as']['MG_cath_true_mmHg']:.1f} mmHg)")
    ax.plot(t[m], np.array(wf["dP_inert"])[m], color=T["amber"], lw=1.9, ls=":",
            label=f"Unsteady Inertia ρL·dv/dt (Peak +{p2['baseline_severe_as']['Peak_inert_mmHg']:.1f}, Mean {p2['baseline_severe_as']['MG_inert_mean_mmHg']:+.2f})")
    ax.axhline(0, color=T["diag"], lw=0.8)
    ax.set_xlabel("Time in Cardiac Cycle (ms)")
    ax.set_ylabel("Transvalvular Pressure Drop (mmHg)")
    ax.set_xlim(0, 460); ax.set_ylim(-24, 86)
    ax.set_title("a  Unsteady Navier–Stokes Ejection Waveforms (Thm 1B)\nInertia peaks +16 mmHg (7.2 ms lead) but cancels over systole", loc="left")
    style_leg(ax.legend(loc="upper right", fontsize=7.2), T)

    # Panel B: Exact 3-Way Borda-Carnot Energy Partition (Theorem 2A & 2B!)
    ax = axes[0, 1]
    r = np.linspace(0.01, 0.85, 200)
    pr = 2.0 * r * (1.0 - r) * 100.0
    loss = ((1.0 - r) ** 2) * 100.0
    ke = (r ** 2) * 100.0
    ax.plot(r, loss, color=T["blue"], lw=2.5, label="Irreversible Loss (1 − r)²  [Garcia ELCo]")
    ax.plot(r, pr, color=T["crimson"], lw=2.5, label="Static Pressure Recovery 2r(1 − r)  [Max 50% at r = 0.5]")
    ax.plot(r, ke, color=T["teal"], lw=2.0, ls="--", label="Remaining Aortic Kinetic Energy r²")
    ax.axvline(0.114, color=T["purple"], ls=":", lw=1.3)
    ax.text(0.125, 86, "Pre-TAVR\n(r ≈ 0.11)", color=T["purple"], fontsize=7.5, fontweight="bold")
    ax.axvline(0.32, color=T["amber"], ls=":", lw=1.3)
    ax.text(0.33, 66, "Post-TAVR\n(r ≈ 0.32–0.42)", color=T["amber"], fontsize=7.5, fontweight="bold")
    ax.scatter([0.5], [50.0], color=T["crimson"], s=52, zorder=6)
    ax.set_xlabel("Orifice-to-Aorta Area Ratio r = EOA / A_A")
    ax.set_ylabel("Share of Simplified Bernoulli Dynamic Head (%)")
    ax.set_xlim(0, 0.85); ax.set_ylim(0, 118)
    ax.set_title("b  Exact Three-Way Borda–Carnot Partition (Theorem 2)\n2r(1 − r) + (1 − r)² + r² = 1; recovery peaks at 50%", loc="left")
    style_leg(ax.legend(loc="upper right", fontsize=7.0), T)

    # Panel C: Ha et al. 2017 (PMC5397859) Exact 7-Flow-Rate In-Vitro Ground Truth Validation!
    ax = axes[1, 0]
    ha = p1["ha2017_invitro_4dflow"]
    rows = ha["rows"]
    Q = [x["Q_Lmin"] for x in rows]
    dPm = [x["dP_meas"] for x in rows]
    dPsb = [x["dP_SB_exact"] for x in rows]
    dPbc = [x["dP_borda_static_net"] for x in rows]
    dP4d = [x["dP_prod_4dflow"] for x in rows]
    ax.plot(Q, dPm, "o-", color=T["text"], lw=2.4, ms=6.5, label="Measured Irreversible ΔP (Ground Truth)")
    ax.plot(Q, dPsb, "s--", color=T["crimson"], lw=2.0, ms=5.5, label=f"Simplified Bernoulli 4v² (MAE = {ha['simplified_bernoulli']['mae_mmHg']:.2f} mmHg)")
    ax.plot(Q, dPbc, "D-", color=T["blue"], lw=2.2, ms=5.5, label=f"Borda–Carnot Net (MAE = {ha['borda_carnot_static']['mae_mmHg']:.2f} mmHg, 6.6×↓)")
    ax.plot(Q, dP4d, "^:", color=T["teal"], lw=1.8, ms=5.5, label=f"4D-Flow MRI Turbulence (MAE = {ha['mri_4d_turbulence_prod']['mae_mmHg']:.2f} mmHg)")
    ax.axhline(40.0, color=T["amber"], ls="--", lw=1.0)
    ax.annotate("False Severe\n(42.6 vs 28 mmHg)", xy=(6.53, 42.5), xytext=(4.45, 34.5),
                fontsize=7.3, color=T["crimson"], fontweight="bold", ha="center",
                arrowprops=dict(arrowstyle="->", color=T["crimson"], lw=1.0))
    ax.set_xlabel("Volumetric Flow Rate Q (L/min)")
    ax.set_ylabel("Trans-Stenotic Pressure Drop (mmHg)")
    ax.set_ylim(0, 60)
    ax.set_title("c  In-Vitro Ground-Truth Validation (Ha et al., PMC5397859)\nZero-parameter Borda–Carnot cuts error 6.6-fold", loc="left")
    style_leg(ax.legend(loc="upper left", fontsize=7.1), T)

    # Panel D: Abbas et al. 2021 (N = 808 Real Paired Cath vs Echo, PMC8649128)
    ax = axes[1, 1]
    ab = p1["abbas2021_808_paired_cath_echo"]
    sw28 = [x for x in ab["zero_param_borda_sweep"] if x["D_AA_cm"] == 2.8][0]
    cats = ["Pre-TAVR\n(AVA = 0.70 cm²)", "Post-TAVR\n(AVA = 1.95 cm²)"]
    echo_v = [ab["observed"]["pre_echo_mg"], ab["observed"]["post_echo_mg"]]
    cath_v = [ab["observed"]["pre_cath_mg"], ab["observed"]["post_cath_mg"]]
    pred_v = [sw28["pred_cath_pre_mmHg"], sw28["pred_cath_post_mmHg"]]
    x = np.arange(2); w = 0.25
    b1 = ax.bar(x - w, echo_v, w, color=T["crimson"], label="Observed Intraprocedural Echo MG")
    b2 = ax.bar(x, cath_v, w, color=T["text"], label="Observed Simultaneous Invasive Cath MG")
    b3 = ax.bar(x + w, pred_v, w, color=T["blue"], label="Zero-Param Physics Prediction (D_AA = 2.8 cm)")
    for bars, col in [(b1, T["crimson"]), (b2, T["text"]), (b3, T["blue"])]:
        for b in bars:
            ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 0.8, f"{b.get_height():.1f}",
                    ha="center", fontsize=7.8, fontweight="bold", color=col)
    ax.text(-0.08, 46.2, "Pre-TAVR Ratio: 1.14×\n(PR ≈ 20%)", ha="center", fontsize=7.4, fontweight="bold", color=T["subtext"])
    ax.text(1, 13.5, "Post-TAVR Amplification:\nObs 2.50× vs Pred 2.14×\n(PR jumps to 43%!)", ha="center", fontsize=7.4,
            fontweight="bold", color=T["crimson"], bbox=dict(boxstyle="round,pad=0.3", fc=T["box_red_bg"], ec=T["crimson"], lw=0.75))
    ax.set_xticks(x); ax.set_xticklabels(cats)
    ax.set_ylim(0, 56)
    ax.set_ylabel("Transvalvular Mean Gradient (mmHg)")
    ax.set_title("d  Paired Cath vs. Echo in 808 TAVR Patients (PMC8649128)\nTheorem 2B predicts the 2.5× post-TAVR PPM paradox", loc="left")
    style_leg(ax.legend(loc="upper right", fontsize=7.2), T)

    fig.savefig(out_path); plt.close(fig)


def make_fig2(p1, p2, vv, T, out_path):
    fig, axes = plt.subplots(2, 2, figsize=(12.8, 9.1))
    fig.subplots_adjust(hspace=0.40, wspace=0.29)

    # Panel A: ValveValid (n=229 real pre-TAVI CT) LVOT/Annulus Ellipticity Histogram
    ax = axes[0, 0]
    ell = vv["ellipticity"].values
    ax.hist(ell, bins=24, color=T["blue"], alpha=0.75, edgecolor=T["ax_bg"], lw=0.6)
    ax.axvline(1.0, color=T["emerald"], ls="--", lw=1.6, label="Circular Assumption (ε = 1.00)")
    ax.axvline(np.median(ell), color=T["crimson"], ls="-", lw=2.0, label=f"Real Median ε = {np.median(ell):.3f} (−17.1% 2D Area)")
    ax.axvspan(1.0, 1.08, color=T["amber"], alpha=0.18, label=f"Near-Circular (≤ 1.08: {p1['valvevalid_402']['near_circular_pct_le_108']:.1f}%)")
    ax.set_xlabel("CT Annular / LVOT Ellipticity Ratio (d_LA / d_SA)")
    ax.set_ylabel("Number of Real Pre-TAVI Patients (n = 229)")
    ax.set_title("a  Real CT Annulus Ellipticity (ValveValid, Zenodo 11616538)\n2D circular echo underestimates true area by 17.1%", loc="left")
    style_leg(ax.legend(loc="upper right", fontsize=7.2), T)

    # Panel B: Pure Circular-Assumption Misclassification Curve on 229 Real ValveValid Patients
    ax = axes[0, 1]
    true_avas = np.linspace(0.95, 1.35, 41)
    ratio = vv["area_ratio_2d_over_true"].values
    false_sev = [100.0 * np.mean(a * ratio < 1.0) for a in true_avas]
    ax.plot(true_avas, false_sev, color=T["crimson"], lw=2.6, label="False Severe (< 1.0 cm²) from 2D Circular LVOT")
    ax.fill_between(true_avas, 0, false_sev, color=T["crimson"], alpha=0.10)
    for av, pct in [(1.10, p1["valvevalid_402"]["false_severe_pct_at_true_110"]),
                    (1.15, p1["valvevalid_402"]["false_severe_pct_at_true_115"]),
                    (1.20, p1["valvevalid_402"]["false_severe_pct_at_true_120"])]:
        ax.scatter([av], [pct], color=T["crimson"], s=48, zorder=5)
        ax.annotate(f"{pct:.1f}%", xy=(av, pct), xytext=(av + 0.025, pct + 3.5), fontsize=8.0, fontweight="bold", color=T["crimson"])
    ax.text(1.23, 22, f"Plus {p1['valvevalid_402']['false_lowflow_pct_at_svi40']:.1f}% of normal-flow\npatients (SVI = 40) falsely\nclassified as Low-Flow (< 35)!",
            fontsize=7.5, color=T["blue"], fontweight="bold", ha="center",
            bbox=dict(boxstyle="round,pad=0.35", fc=T["box_blue_bg"], ec=T["blue"], lw=0.75))
    ax.set_xlabel("True Anatomic Aortic Valve Area (cm²)")
    ax.set_ylabel("Patients Misclassified as Severe (< 1.0 cm²) (%)")
    ax.set_xlim(0.95, 1.36); ax.set_ylim(0, 105)
    ax.set_title("b  Discordant Misclassification Induced by Circular LVOT\n77.3% of moderate AVA = 1.15 cm² called Severe (Thm 4A)", loc="left")
    style_leg(ax.legend(loc="upper right", fontsize=7.2), T)

    # Panel C: NEDA (N = 8,162 Real Severe AS, PMC8751961) — Discordance, LVOT Area & AVR Undertreatment!
    ax = axes[1, 0]
    ng = p1["neda_8162_real_world_as"]["groups"]
    glabs = ["High-Grad\n(n = 5,601)", "Normal-Flow\nLG (n = 991)", "Classical\nLFLG (n = 611)", "Paradoxical\nLFLG (n = 959)"]
    avr_r = [g["avr_pct"] for g in ng]
    fem_r = [g["female_pct"] for g in ng]
    mg_v = [g["mg"] for g in ng]
    x = np.arange(4); w = 0.34
    b1 = ax.bar(x - w / 2, avr_r, w, color=T["blue"], label="AVR Intervention Rate (%)")
    b2 = ax.bar(x + w / 2, fem_r, w, color=T["purple"], label="Female Sex (%)")
    for b in b1:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 1.5, f"{b.get_height():.1f}%", ha="center", fontsize=7.6, fontweight="bold", color=T["blue"])
    for b in b2:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 1.5, f"{b.get_height():.1f}%", ha="center", fontsize=7.6, fontweight="bold", color=T["purple"])
    ax.text(3.0, 74, "2D LVOT Area:\n2.66 vs 3.63 cm²\n(−27% smaller!)", ha="center", fontsize=7.3, fontweight="bold",
            color=T["crimson"], bbox=dict(boxstyle="round,pad=0.28", fc=T["box_red_bg"], ec=T["crimson"], lw=0.75))
    ax.set_xticks(x); ax.set_xticklabels(glabs, fontsize=7.8)
    ax.set_ylim(0, 88)
    ax.set_ylabel("Percentage of Patients (%)")
    ax.set_title("c  NEDA Cohort (N = 8,162 Severe AS, PMC8751961)\n31.4% discordant; PLFLG female-enriched & 3.1× less AVR", loc="left")
    style_leg(ax.legend(loc="upper left", fontsize=7.2), T)

    # Panel D: Theorem 5A Exact Guideline Cutpoint Inconsistency 2D Phase Map!
    ax = axes[1, 1]
    ax.grid(False)
    cm = p2["guideline_cutpoint_map"]
    qg = np.array(cm["flow_grid_mLs"])
    ag = np.array(cm["eoa_grid_cm2"])
    mgg = np.array(cm["mg_grid_mmHg"])
    A_mesh, Q_mesh = np.meshgrid(ag, qg)
    # Shade regions cleanly
    ax.contourf(A_mesh, Q_mesh, np.clip(mgg, 0, 80), levels=np.linspace(0, 80, 17), cmap="inferno", alpha=0.88)
    cs = ax.contour(A_mesh, Q_mesh, mgg, levels=[20, 30, 40, 60], colors=["white", "white", "#38BDF8", "white"], linewidths=[0.9, 0.9, 2.5, 0.9])
    ax.clabel(cs, fmt="%d mmHg", fontsize=7.5, inline=True)
    ax.axvline(1.00, color="#34D399", ls="--", lw=2.3)
    ax.axhline(250.0, color="#FBBF24", ls=":", lw=1.6)
    ax.text(0.89, 210, "MANDATORY\nDISCORDANT\nWEDGE\n(AVA<1, MG<40)", color="white", fontsize=7.6, fontweight="bold", ha="center",
            bbox=dict(boxstyle="round,pad=0.3", fc="#0F172A", ec="#38BDF8", alpha=0.88))
    ax.text(1.18, 258, "Normal Flow Q = 250 mL/s\n(EOA 1.0 → 30.8 mmHg!)", color="#FBBF24", fontsize=7.2, fontweight="bold", ha="center",
            bbox=dict(boxstyle="round,pad=0.22", fc="#0F172A", ec="#FBBF24", alpha=0.85))
    ax.set_xlabel("Effective Orifice Area EOA (cm²)")
    ax.set_ylabel("Mean Systolic Flow Rate Q_mean (mL/s)")
    ax.set_xlim(0.55, 1.35); ax.set_ylim(120, 340)
    ax.set_title("d  Exact Cutpoint Inconsistency Phase Map (Theorem 5A)\nAt Q = 250 mL/s, 40 mmHg matches 0.88 cm², NOT 1.00 cm²", loc="left")

    fig.savefig(out_path); plt.close(fig)


def make_fig3(p2, T, out_path):
    fig, axes = plt.subplots(2, 2, figsize=(12.6, 9.0))
    fig.subplots_adjust(hspace=0.40, wspace=0.28)

    # Panel A: Small Aortic Root Sweep
    ax = axes[0, 0]
    sr = p2["small_root_sweep_as"]
    d = [x["D_AA_cm"] for x in sr]
    ax.plot(d, [x["MG_SB_mmHg"] for x in sr], "s--", color=T["crimson"], lw=2.2, label="Simplified Bernoulli MG (4v²)")
    ax.plot(d, [x["MG_cath_true_mmHg"] for x in sr], "o-", color=T["text"], lw=2.4, label="True Invasive Net Cath MG")
    ax.plot(d, [x["MG_corr_pred_mmHg"] for x in sr], "D:", color=T["blue"], lw=2.2, label="Physics-Corrected Net MG (UHVI)")
    ax.axvspan(2.2, 2.8, color=T["crimson"], alpha=0.09, label="Small Root Zone (< 2.8 cm)")
    ax.set_xlabel("Ascending Aorta / STJ Diameter D_AA (cm)")
    ax.set_ylabel("Transvalvular Mean Gradient (mmHg)")
    ax.set_title("a  Regime 1: Small Aortic Root Pressure Recovery\nAt D_AA = 2.2 cm, 4v² overestimates by +13.8 mmHg (+60%)", loc="left")
    style_leg(ax.legend(loc="lower right", fontsize=7.2), T)

    # Panel B: Hypertension & Arterial Stiffness Gradient Blunting (Theorem 6A)
    ax = axes[0, 1]
    hs = p2["hypertension_blunting_sweep"]
    sbp = [x["SBP_mmHg"] for x in hs]
    ax.plot(sbp, [x["MG_SB_mmHg"] for x in hs], "s-", color=T["crimson"], lw=2.3, label="Doppler Mean Gradient (4v²)")
    ax.plot(sbp, [x["MG_cath_true_mmHg"] for x in hs], "o-", color=T["blue"], lw=2.3, label="True Invasive Cath MG")
    ax.axhline(40.0, color=T["amber"], ls="--", lw=1.4, label="Severe AS Gradient Cutoff (40 mmHg)")
    ax.fill_between(sbp, 0, 40.0, color=T["amber"], alpha=0.08)
    ax.annotate("Same Severe Valve\n(EOA = 0.75 cm²)\nMasked < 40 mmHg!", xy=(161, 33.8), xytext=(126, 22),
                fontsize=7.6, color=T["crimson"], fontweight="bold",
                arrowprops=dict(arrowstyle="->", color=T["crimson"], lw=1.1))
    ax.set_xlabel("Systolic Blood Pressure SBP (mmHg)  [Rising R_s & Stiffness]")
    ax.set_ylabel("Transvalvular Mean Gradient (mmHg)")
    ax.set_ylim(18, 52)
    ax.set_title("b  Regime 2: Hypertension & Stiff Aorta Blunting (Thm 6A)\nRaising SBP 113 → 178 mmHg drops MG 45.8 → 29.2 mmHg", loc="left")
    style_leg(ax.legend(loc="upper right", fontsize=7.2), T)

    # Panel C: Eccentric / Bicuspid Jet Impingement Over-Correction (Theorem 3A)
    ax = axes[1, 0]
    ec = p2["eccentric_bav_sweep"]
    kap = [x["kappa_pr"] for x in ec]
    ax.plot(kap, [x["MG_cath_true_mmHg"] for x in ec], "o-", color=T["text"], lw=2.4, label="True Invasive Cath MG")
    ax.plot(kap, [x["MG_concentric_garcia_pred"] for x in ec], "s--", color=T["crimson"], lw=2.2, label="Concentric Garcia PR (Assumes κ = 1)")
    ax.plot(kap, [x["MG_corr_pred_mmHg"] for x in ec], "D:", color=T["blue"], lw=2.3, label="Eccentric-Damped UHVI (Tracks κ)")
    ax.invert_xaxis()
    ax.set_xlabel("Jet Pressure-Recovery Efficiency κ  (1.0 = Concentric → 0.0 = Wall-Impinging BAV)")
    ax.set_ylabel("Transvalvular Mean Gradient (mmHg)")
    ax.set_title("c  Regime 3: Eccentric Bicuspid Jet Over-Correction (Thm 3A)\nConcentric Garcia under-predicts cath MG by −8.9 mmHg", loc="left")
    style_leg(ax.legend(loc="lower right", fontsize=7.2), T)

    # Panel D: LF-LG Dobutamine Stress Echo — True-Severe vs Pseudo-Severe (Theorem 6B)
    ax = axes[1, 1]
    lt = p2["lflg_true_severe_dse"]
    lp = p2["lflg_pseudo_severe_dse"]
    ax.plot([x["Q_mean_mLs"] for x in lt], [x["eoa_mean_sys_cm2"] for x in lt], "o-", color=T["crimson"], lw=2.5,
            label="True-Severe Rigid Calcified Valve (α = 0)")
    ax.plot([x["Q_mean_mLs"] for x in lp], [x["eoa_mean_sys_cm2"] for x in lp], "s-", color=T["emerald"], lw=2.5,
            label="Pseudo-Severe Compliant Valve (α = 0.35)")
    ax.axhline(1.00, color=T["diag"], ls="--", lw=1.2, label="Severe AVA Threshold (1.00 cm²)")
    ax.scatter([lt[0]["Q_mean_mLs"]], [lt[0]["eoa_mean_sys_cm2"]], color=T["amber"], s=90, zorder=6)
    ax.annotate("Identical at Rest\n(Q ≈ 145 mL/s, EOA ≈ 0.82)", xy=(lt[0]["Q_mean_mLs"], 0.83), xytext=(155, 0.62),
                fontsize=7.5, fontweight="bold", color=T["amber"],
                arrowprops=dict(arrowstyle="->", color=T["amber"], lw=1.0))
    ax.set_xlabel("Mean Transvalvular Flow Rate Q_mean (mL/s)  [Dobutamine Ramp]")
    ax.set_ylabel("Effective Orifice Area EOA(Q) (cm²)")
    ax.set_ylim(0.55, 1.35)
    ax.set_title("d  Regime 4: LF-LG True vs. Pseudo-Severe Separation (Thm 6B)\nUnidentifiable at rest; cleanly separated under flow stress", loc="left")
    style_leg(ax.legend(loc="upper left", fontsize=7.2), T)

    fig.savefig(out_path); plt.close(fig)


def make_fig4(p3, T, out_path):
    fig, axes = plt.subplots(1, 3, figsize=(16.2, 5.2))
    fig.subplots_adjust(wspace=0.34)

    # Panel A: 10k Noise-Realistic Diagnostic Trial (Accuracy, Sensitivity, Specificity)
    ax = axes[0]
    ms = p3["primary_elco_benchmark"]
    short = ["2D AVA < 1.0", "Bernoulli ≥ 40", "Concordant", "Garcia ELI", "Dim. Index", "UHVI 2D", "UHVI Hybrid"]
    acc = [m["accuracy_pct"] for m in ms]
    sens = [m["sensitivity_pct"] for m in ms]
    spec = [m["specificity_pct"] for m in ms]
    x = np.arange(len(ms)); w = 0.26
    ax.bar(x - w, acc, w, color=T["blue"], label="Accuracy (%)")
    ax.bar(x, sens, w, color=T["crimson"], label="Sensitivity (%)")
    ax.bar(x + w, spec, w, color=T["emerald"], label="Specificity (%)")
    ax.text(6 - w, acc[6] + 1.8, f"{acc[6]:.1f}%", ha="center", fontsize=7.4, fontweight="bold", color=T["blue"])
    ax.text(5 - w, acc[5] + 1.8, f"{acc[5]:.1f}%", ha="center", fontsize=7.4, fontweight="bold", color=T["blue"])
    ax.set_xticks(x); ax.set_xticklabels(short, rotation=26, ha="right", fontsize=7.8)
    ax.set_ylim(0, 114)
    ax.set_ylabel("Classification Performance (%)")
    ax.set_title("a  10,000-Patient Noise-Realistic Trial\nUHVI Hybrid 91.1% Acc (AUC 0.973) vs 58.5% 2D AVA", loc="left")
    style_leg(ax.legend(loc="lower left", fontsize=7.2), T)

    # Panel B: Invasive Catheter Gradient MAE Collapse
    ax = axes[1]
    cg = p3["cath_gradient_estimation"]
    cats = ["All Patients\n(N = 10,000)", "Small Aortic Root\n(D_AA < 2.8 cm, n = 2,817)"]
    sb_v = [cg["all_sb_mae_mmHg"], cg["small_root_sb_mae_mmHg"]]
    uh_v = [cg["all_uhvi_mae_mmHg"], cg["small_root_uhvi_mae_mmHg"]]
    x = np.arange(2); w = 0.34
    b1 = ax.bar(x - w / 2, sb_v, w, color=T["crimson"], label="Simplified Bernoulli 4v²")
    b2 = ax.bar(x + w / 2, uh_v, w, color=T["blue"], label="Physics-Corrected Net MG (UHVI)")
    for b, col in [(b1[0], T["crimson"]), (b1[1], T["crimson"]), (b2[0], T["blue"]), (b2[1], T["blue"])]:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 0.2, f"{b.get_height():.2f}", ha="center", fontsize=8.3, fontweight="bold", color=col)
    ax.text(0 + w / 2, 2.8, "4.1×↓", ha="center", fontsize=8.6, fontweight="bold", color=T["emerald"])
    ax.text(1 + w / 2, 2.8, "5.8×↓", ha="center", fontsize=8.6, fontweight="bold", color=T["emerald"])
    ax.set_xticks(x); ax.set_xticklabels(cats)
    ax.set_ylim(0, 10.2)
    ax.set_ylabel("Mean Absolute Error vs. Invasive Cath MG (mmHg)")
    ax.set_title("b  Invasive Catheter Gradient Error Collapse\nEliminates +6.2 mmHg systematic Doppler bias", loc="left")
    style_leg(ax.legend(loc="upper left", fontsize=7.3), T)

    # Panel C: Discordance Collapse + Zero-Circularity AUROC Check
    ax = axes[2]
    cats_c = ["Guideline Disc.", "UHVI Disc.", "2D AVA AUC", "Bernoulli AUC", "UHVI Hybrid AUC"]
    vals_c = [
        p3["std_discordance_pct_among_ava_lt1"],
        p3["uhvi_discordance_pct"],
        100.0 * p3["secondary_eoa90_benchmark"][0]["auroc"],
        100.0 * p3["secondary_eoa90_benchmark"][1]["auroc"],
        100.0 * p3["secondary_eoa90_benchmark"][-1]["auroc"],
    ]
    cols_c = [T["crimson"], T["emerald"], T["slate"], T["amber"], T["blue"]]
    xc = np.arange(len(cats_c))
    bars = ax.bar(xc, vals_c, color=cols_c, width=0.56)
    ax.axvline(1.5, color=T["diag"], ls=":", lw=1.2)
    for i, b in enumerate(bars):
        lbl = f"{b.get_height():.1f}%" if i < 2 else f"{b.get_height()/100:.3f}"
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 1.8, lbl, ha="center", fontsize=7.9, fontweight="bold", color=T["text"])
    ax.set_xticks(xc); ax.set_xticklabels(cats_c, rotation=24, ha="right", fontsize=7.8)
    ax.set_ylim(0, 112)
    ax.set_ylabel("Discordance (%) / Scaled AUROC (× 100)")
    ax.set_title("c  5.5× Discordance Drop & Zero-Circularity Check\nDiscordance 65.7% → 12.0%; Anatomic AUC = 0.967", loc="left")

    fig.savefig(out_path); plt.close(fig)


def make_fig5(aud, T, out_path):
    fig, axes = plt.subplots(2, 2, figsize=(12.6, 9.0))
    fig.subplots_adjust(hspace=0.40, wspace=0.28)

    # Panel A: Attack #1 — Singularity Noise Explosion (Theorem 7A vs 7B)
    ax = axes[0, 0]
    a1 = aud["attack1_elco_singularity_noise"]
    rs = [x["r_true"] for x in a1]
    ax.plot(rs, [x["cv_naive_elco_pct"] for x in a1], "s-", color=T["crimson"], lw=2.4, label="Naive Concentric ELCo (Unprotected)")
    ax.plot(rs, [x["cv_damped_guarded_elco_pct"] for x in a1], "D-", color=T["blue"], lw=2.4, label="Singularity-Guarded Damped ELCo (UHVI)")
    ax.plot(rs, [x["cv_di_pct"] for x in a1], "o--", color=T["emerald"], lw=2.2, label="Dimensionless Index DI (Diameter-Immune)")
    ax.set_xlabel("Orifice-to-Aorta Area Ratio r = EOA / A_A")
    ax.set_ylabel("Relative Estimation Noise CV (%) under 5% Diameter Error")
    ax.set_ylim(0, 60)
    ax.set_title("a  Audit #1: ELCo Singularity Noise Explosion (Thm 7)\nNaive ELCo explodes to 52.8% CV; guarded caps at 10.1%", loc="left")
    style_leg(ax.legend(loc="upper left", fontsize=7.2), T)

    # Panel B: Attacks #2 & #3 — Killed Blind Scalar Scaling & Concentric BAV Failure
    ax = axes[0, 1]
    a2 = aud["attack2_blind_scalar_ellipticity_killed"]
    a3 = aud["attack3_eccentric_bav_concentric_failure"]
    cats = ["Blind Scalar ×1.214\n(True AVA 0.90)\n[KILLED]", "Direct 3D/CT\nLVOT Area\n(True AVA 0.90)",
            "Concentric Garcia\n(Eccentric BAV)\n[OVER-CORRECTS]", "Eccentric-Damped\nUHVI\n(Eccentric BAV)"]
    vals = [a2["blind_scalar_fn_at_true090_pct"], a2["direct_3d_ct_fn_at_true090_pct"],
            a3["concentric_garcia_fn_pct"], a3["eccentric_damped_uhvi_fn_pct"]]
    cols = [T["crimson"], T["emerald"], T["amber"], T["blue"]]
    xb = np.arange(4)
    bars = ax.bar(xb, vals, color=cols, width=0.56)
    ax.axvline(1.5, color=T["diag"], ls=":", lw=1.2)
    for b in bars:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 0.8, f"{b.get_height():.1f}%", ha="center", fontsize=8.2, fontweight="bold", color=T["text"])
    ax.set_xticks(xb); ax.set_xticklabels(cats, fontsize=7.3)
    ax.set_ylim(0, 32)
    ax.set_ylabel("False-Negative Severe AS Miss Rate (%)")
    ax.set_title("b  Audits #2 & #3: Blind Scaling Killed & BAV Misses Cut\n3D/CT & eccentric damping protect true severe patients", loc="left")

    # Panel C: Attack #5 — Resting Unidentifiability of Pseudo-Severe LF-LG AS (Theorem 6B)
    ax = axes[1, 0]
    a5 = aud["attack5_pseudo_severe_unidentifiability"]
    cats5 = ["Resting EOA\n(Single Flow)", "Resting MG\n(Single Flow)", "Dobutamine Stress\nEOA_proj (250 mL/s)"]
    v5 = [a5["resting_eoa_auroc"], a5["resting_mg_auroc"], a5["dse_eoa_proj250_auroc"]]
    c5 = [T["slate"], T["slate"], T["emerald"]]
    bars5 = ax.bar(cats5, v5, color=c5, width=0.52)
    ax.axhline(0.50, color=T["crimson"], ls="--", lw=1.1, label="Random Chance (0.500)")
    for b in bars5:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 0.02, f"{b.get_height():.3f}", ha="center", fontsize=8.4, fontweight="bold", color=T["text"])
    ax.set_ylim(0, 1.12)
    ax.set_ylabel("AUROC Separating True- vs. Pseudo-Severe LF-LG (n = 2,000)")
    ax.set_title("c  Audit #5: Resting Single-Flow Impossibility (Thm 6B)\nResting echo = 0.495; 2-flow DSE jumps to 0.984", loc="left")
    style_leg(ax.legend(loc="upper left", fontsize=7.3), T)

    # Panel D: Attack #6 — Invasive Catheter Positioning Paradox (Fernandes 2023 Spatial Decay)
    ax = axes[1, 1]
    a6 = aud["attack6_catheter_positioning_paradox"]
    sp = a6["spatial_profile"]
    xs = [x["catheter_dist_mm"] for x in sp]
    ax.plot(xs, [x["tav_err_pct"] for x in sp], "o-", color=T["blue"], lw=2.3, label="Tricuspid Valve (PRecDist = 55 mm)")
    ax.plot(xs, [x["bav_err_pct"] for x in sp], "s-", color=T["crimson"], lw=2.4, label="Bicuspid Valve (PRecDist = 104 mm, Fernandes 2023)")
    ax.axvline(50.0, color=T["amber"], ls="--", lw=1.2, label="Conventional 50 mm Catheter Landmark")
    ax.set_xlabel("Catheter Measurement Distance Downstream of Aortic Valve (mm)")
    ax.set_ylabel("Invasive Overestimation of Net Pressure Drop (%)")
    ax.set_ylim(0, 29)
    ax.set_title("d  Audit #6: The Invasive Catheter Positioning Paradox\nPremature placement (< 75 mm) biases even gold-standard cath", loc="left")
    style_leg(ax.legend(loc="upper right", fontsize=7.2), T)

    fig.savefig(out_path); plt.close(fig)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    ap.add_argument("--out", default=None)
    args = ap.parse_args()

    root = args.root
    out_base = args.out or os.path.join(root, "figures")
    p1 = json.load(open(f"{root}/results/phase1_real_cohorts_summary.json"))
    p2 = json.load(open(f"{root}/results/phase2_pulsatile_simulator_summary.json"))
    p3 = json.load(open(f"{root}/results/phase3_diagnostic_trial_summary.json"))
    aud = json.load(open(f"{root}/audit/hostile_audit_as_hemodynamics.json"))
    vv = pd.read_csv(f"{root}/results/valvevalid_paired_ellipticity.tsv", sep="\t")

    for theme in ("light", "dark"):
        T = apply_theme(theme)
        tdir = os.path.join(out_base, theme)
        os.makedirs(tdir, exist_ok=True)
        make_fig1(p1, p2, T, os.path.join(tdir, "Fig1_unsteady_bernoulli_and_invitro.png"))
        make_fig2(p1, p2, vv, T, os.path.join(tdir, "Fig2_valvevalid_ellipticity_and_neda.png"))
        make_fig3(p2, T, os.path.join(tdir, "Fig3_four_failure_regimes_ode.png"))
        make_fig4(p3, T, os.path.join(tdir, "Fig4_uhvi_diagnostic_trial_10k.png"))
        make_fig5(aud, T, os.path.join(tdir, "Fig5_hostile_audit_and_boundaries.png"))
        print(f"Generated all 5 {theme}-theme figures in {tdir}/")


if __name__ == "__main__":
    main()
