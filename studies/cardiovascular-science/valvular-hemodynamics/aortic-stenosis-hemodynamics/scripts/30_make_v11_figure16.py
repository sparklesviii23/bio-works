#!/usr/bin/env python3
"""
Paper 2 v11 — Script 29:
Generate DeepMind-Styled Figure 16 (Light & Dark):
  (a) Exact 4-Regime Mathematical Identifiability Partition (N=5,466 Discordant)
      & Continuous Burden/Posterior (Dissolving the 0.99 vs 1.01 cm^2 Cliff)
  (b) Real-Patient Outcomes & Organ Damage Validation (TAVI 258 Multivariable
      OR=3.66, MRI 81 Fibrosis/LVMI/Calcium, Surgical AVR 201 Zva_net/SVI)
  (c) 4-State Safety-Guarded Bayes Regret Collapse (63%-72%, 0/587 Pseudo-Sev)
      & Real EchoXFlow Baseline-Truncation Discovery (385 Hospital Traces)
"""

import json
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.gridspec import GridSpec

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "results", "v11_discordant_identifiability", "v11_discordant_identifiability_summary.json")
with open(RES) as f:
    D = json.load(f)


def make_fig(theme="light"):
    dark = theme == "dark"
    bg = "#0E1117" if dark else "#FFFFFF"
    panel = "#161B22" if dark else "#F8FAFC"
    fg = "#E6EDF3" if dark else "#0F172A"
    sub = "#9BA6B2" if dark else "#475569"
    grid = "#26303D" if dark else "#E2E8F0"

    c_teal = "#2DD4BF" if dark else "#0D9488"
    c_blue = "#60A5FA" if dark else "#2563EB"
    c_amber = "#FBBF24" if dark else "#D97706"
    c_coral = "#F87171" if dark else "#DC2626"
    c_purple = "#A78BFA" if dark else "#7C3AED"
    c_slate = "#64748B" if dark else "#94A3B8"

    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "axes.edgecolor": grid,
        "axes.linewidth": 0.9,
        "xtick.color": sub,
        "ytick.color": sub,
        "text.color": fg,
    })

    fig = plt.figure(figsize=(16.5, 5.6), facecolor=bg, dpi=300)
    gs = GridSpec(1, 3, figure=fig, wspace=0.28, left=0.05, right=0.985, top=0.84, bottom=0.14)

    # -------------------------------------------------------------------------
    # PANEL A: 4-Regime Mathematical Identifiability Partition (N=5,466 Discordant)
    # -------------------------------------------------------------------------
    ax1 = fig.add_subplot(gs[0, 0])
    ax1.set_facecolor(panel)

    part = D["part2_discordant_5466_identifiability_and_burden"]["exact_4_regime_identifiability_partition_Thm31"]
    labels = [
        "Regime I\nRest Echo\n(No Extra Test)",
        "Regime II\nRoutine 2-Win\n+ Burden",
        "Regime III\n1-Min PLR /\nWaveform",
        "Regime IVa\nNo Reserve\n(CT-AVC/DSE)",
        "Regime IVb\nTrue Borderline\n(Watch/CT)",
    ]
    pcts = [
        part["Regime_I_rest_echo_identifiable"]["pct_of_discordant"],
        part["Regime_II_routine_echo_repeat_and_continuous_burden"]["pct_of_discordant"],
        part["Regime_III_low_flow_compliance_broken_by_PLR_or_CV_OCI"]["pct_of_discordant"],
        part["Regime_IVa_no_flow_reserve_subbucket"]["pct_of_discordant"],
        part["Regime_IVb_true_borderline_burden_subbucket"]["pct_of_discordant"],
    ]
    floors = [
        part["Regime_I_rest_echo_identifiable"]["bayes_info_error_floor_pct"],
        part["Regime_II_routine_echo_repeat_and_continuous_burden"]["bayes_info_error_floor_pct"],
        part["Regime_III_low_flow_compliance_broken_by_PLR_or_CV_OCI"]["bayes_info_error_floor_pct"],
        part["Regime_IVa_no_flow_reserve_subbucket"]["bayes_info_error_floor_pct"],
        part["Regime_IVb_true_borderline_burden_subbucket"]["bayes_info_error_floor_pct"],
    ]
    cols = [c_teal, c_blue, c_purple, c_coral, c_amber]

    x = np.arange(len(labels))
    bars = ax1.bar(x, pcts, color=cols, width=0.62, edgecolor=bg, linewidth=0.8, zorder=3)
    for b, p, fl in zip(bars, pcts, floors):
        ax1.text(b.get_x() + b.get_width() / 2, p + 1.2, f"{p:.1f}%\n(err {fl:.1f}%)",
                 ha="center", va="bottom", fontsize=7.6, fontweight="bold", color=fg)

    ax1.axvline(2.5, color=c_coral, linestyle="--", linewidth=1.3, zorder=4)
    ax1.text(1.48, 52.0, "Echo-Identifiable: 76.1%\n(4,157 / 5,466)", ha="center", va="top",
             fontsize=8.1, fontweight="bold", color=c_teal,
             bbox=dict(boxstyle="round,pad=0.3", fc=bg, ec=c_teal, alpha=0.94))
    ax1.text(3.5, 44.0, "Irreducible\n24.0%\n(Thm 31A)", ha="center", va="top",
             fontsize=8.0, fontweight="bold", color=c_coral,
             bbox=dict(boxstyle="round,pad=0.3", fc=bg, ec=c_coral, alpha=0.94))

    ax1.set_xticks(x)
    ax1.set_xticklabels(labels, fontsize=7.4)
    ax1.set_ylabel("Share of Discordant AS Patients (%)", fontsize=9.0, fontweight="bold", color=fg)
    ax1.set_ylim(0, 68)
    ax1.grid(axis="y", color=grid, linestyle=":", linewidth=0.7, zorder=0)
    ax1.set_title("a  4-Regime Identifiability Partition (N = 5,466)\nPosterior AUROC 0.968 · ECE 0.017 · 0.99 vs 1.01 W diff 4.1%",
                  fontsize=9.3, fontweight="bold", loc="left", pad=10, color=fg)

    # -------------------------------------------------------------------------
    # PANEL B: Real-Patient Clinical Burden & Outcomes (TAVI 258 + MRI 81 + SURG 201)
    # -------------------------------------------------------------------------
    ax2 = fig.add_subplot(gs[0, 1])
    ax2.set_facecolor(panel)

    tavi = D["part3_real_patient_7_cohorts_clinical_burden"]["tavi_258_real_outcomes_and_attack44"]
    mri = D["part3_real_patient_7_cohorts_clinical_burden"]["cardiac_mri_81_organ_damage"]
    surg = D["part3_real_patient_7_cohorts_clinical_burden"]["surgery_201_coupled_afterload_outcomes"]

    # Clean grouped comparison of real clinical metrics (scaled to 0-100 visual index: % for TAVI, |rho|*100 for MRI, AUROC*100 for Surgery)
    cats = [
        "TAVI Death\n(p=0.035)",
        "TAVI ADHF\n(p=0.029)",
        "TAVI MACCE\n(adj OR 3.66)",
        "MRI LVMI\n(|rho| x100)",
        "MRI CT-Ca\n(|rho| x100)",
        "AVR Post-HF\n(AUROC x100)",
    ]
    v_std = [
        tavi["death_pct_disc_vs_hg"][1],
        tavi["adhf_pct_disc_vs_hg"][1],
        tavi["macce_pct_disc_vs_hg"][1],
        abs(mri["lvmi"]["rho_AVA_2D_TTE"][0]) * 100.0,
        abs(mri["ct_calcium"]["rho_AVA_2D_TTE"][0]) * 100.0,
        surg["post_hf_AUROC"]["raw_MG_inverted"] * 100.0,
    ]
    v_new = [
        tavi["death_pct_disc_vs_hg"][0],
        tavi["adhf_pct_disc_vs_hg"][0],
        tavi["macce_pct_disc_vs_hg"][0],
        abs(mri["lvmi"]["rho_continuous_FVB"][0]) * 100.0,
        abs(mri["ct_calcium"]["rho_continuous_FVB"][0]) * 100.0,
        surg["post_hf_AUROC"]["Zva_net_coupled_burden"] * 100.0,
    ]
    x2 = np.arange(len(cats))
    w = 0.36
    b1 = ax2.bar(x2 - w / 2, v_std, width=w, color=c_slate, label="Concordant HG / 2D AVA / Raw MG", zorder=3)
    b2 = ax2.bar(x2 + w / 2, v_new, width=w, color=[c_coral, c_coral, c_coral, c_teal, c_teal, c_blue],
                 label="Discordant Risk / Continuous FVB / Zva_net", zorder=3)

    for b, val in zip(b1, v_std):
        ax2.text(b.get_x() + b.get_width() / 2, val + 1.2, f"{val:.1f}", ha="center", va="bottom", fontsize=7.0, color=sub)
    for b, val in zip(b2, v_new):
        ax2.text(b.get_x() + b.get_width() / 2, val + 1.2, f"{val:.1f}", ha="center", va="bottom", fontsize=7.3, fontweight="bold", color=fg)

    ax2.axvline(2.5, color=grid, linestyle="-", linewidth=1.2, zorder=2)
    ax2.text(1.0, 74.0, "TAVI 258 (PMC7895360)\nDiscordant vs HG (%)", ha="center", va="top",
             fontsize=7.4, fontweight="bold", color=c_coral,
             bbox=dict(boxstyle="round,pad=0.25", fc=bg, ec=c_coral, alpha=0.94))
    ax2.text(4.0, 76.5, "MRI 81 & AVR 188\nFVB & Zva_net vs 2D", ha="center", va="top",
             fontsize=7.4, fontweight="bold", color=c_teal,
             bbox=dict(boxstyle="round,pad=0.25", fc=bg, ec=c_teal, alpha=0.94))

    ax2.set_xticks(x2)
    ax2.set_xticklabels(cats, fontsize=7.2)
    ax2.set_ylabel("Event Rate (%)  |  |rho| or AUROC (x100)", fontsize=8.8, fontweight="bold", color=fg)
    ax2.set_ylim(0, 92)
    ax2.grid(axis="y", color=grid, linestyle=":", linewidth=0.7, zorder=0)
    ax2.legend(loc="upper center", ncol=1, fontsize=6.9, frameon=True, facecolor=bg, edgecolor=grid)
    ax2.set_title("b  Real-Hospital Outcomes & Organ Damage\nDiscordant MACCE OR 3.66 · MRI FVB 2x 2D AVA",
                  fontsize=9.3, fontweight="bold", loc="left", pad=10, color=fg)

    # -------------------------------------------------------------------------
    # PANEL C: 4-State Bayes Regret Collapse (Attack #46) + EchoXFlow Truncation
    # -------------------------------------------------------------------------
    ax3 = fig.add_subplot(gs[0, 2])
    ax3.set_facecolor(panel)

    a46 = D["part4_round11_hostile_audit"]["Attack46_loss_ratio_sweep_1to5"]
    ratios = [1, 2, 3, 4, 5]
    reg_cliff = [a46[f"ratio_{r}to1"]["regret_binary_cliff"] for r in ratios]
    reg_bayes = [a46[f"ratio_{r}to1"]["regret_bayes"] for r in ratios]
    pct_red = [a46[f"ratio_{r}to1"]["pct_reduction"] for r in ratios]

    ax3.plot(ratios, reg_cliff, "-o", color=c_coral, linewidth=2.2, markersize=6, label="Binary 1.00 cm² Cliff (High Pseudo-Sev Harm)", zorder=4)
    ax3.plot(ratios, reg_bayes, "-s", color=c_teal, linewidth=2.4, markersize=6, label="4-State Safety-Guarded Bayes (0/587 Pseudo-Sev)", zorder=5)
    ax3.fill_between(ratios, reg_bayes, reg_cliff, color=c_teal, alpha=0.14, zorder=2)

    for r, rb, rc, pr in zip(ratios, reg_bayes, reg_cliff, pct_red):
        ax3.text(r, (rb + rc) / 2, f"-{pr:.0f}%", ha="center", va="center",
                 fontsize=7.6, fontweight="bold", color=c_teal,
                 bbox=dict(boxstyle="round,pad=0.18", fc=bg, ec="none", alpha=0.8))

    # Inset callout for Real EchoXFlow Baseline-Truncation Discovery (Attack #43)
    ax3.text(
        0.97, 0.05,
        "Real EchoXFlow (385 Hospital Traces):\n"
        "• Manual CW full-foot = 0/162 (med 54% Vmax)\n"
        "• Fake compliance on rigid valve: +11.8% MPR / +51.8% CV\n"
        "• Automated zero-foot tracking is physically mandatory",
        transform=ax3.transAxes, ha="right", va="bottom", fontsize=7.0, color=fg,
        bbox=dict(boxstyle="round,pad=0.35", fc=bg, ec=c_amber, alpha=0.94),
    )

    ax3.set_xticks(ratios)
    ax3.set_xticklabels([f"{r}:1" for r in ratios], fontsize=8.0)
    ax3.set_xlabel("Clinical Harm Ratio (Missed Severe FN : Premature FP)", fontsize=8.6, fontweight="bold", color=fg)
    ax3.set_ylabel("Realized Clinical Regret per Patient", fontsize=8.8, fontweight="bold", color=fg)
    ax3.set_ylim(0.0, 0.44)
    ax3.grid(True, color=grid, linestyle=":", linewidth=0.7, zorder=0)
    ax3.legend(loc="upper left", fontsize=7.1, frameon=True, facecolor=bg, edgecolor=grid)
    ax3.set_title("c  Bayes-Optimal Regret & Waveform Audit\n63%-72% Regret Drop · 0/587 Silent Pseudo-Severe",
                  fontsize=9.3, fontweight="bold", loc="left", pad=10, color=fg)

    fig.suptitle(
        "Figure 16  |  v11 Discordant Grading Lockdown: Continuous Burden, Real-Patient Outcomes (N = 1,105) & Exact Identifiability Limits",
        fontsize=11.0, fontweight="bold", y=0.965, color=fg,
    )

    for folder in [
        os.path.join(ROOT, "figures", theme),
        os.path.join(ROOT, "paper", f"figures_{theme}"),
    ]:
        os.makedirs(folder, exist_ok=True)
        out_p = os.path.join(folder, "fig16_v11_discordant_identifiability_and_real_burden.png")
        fig.savefig(out_p, dpi=300, facecolor=bg)
    plt.close(fig)


if __name__ == "__main__":
    make_fig("light")
    make_fig("dark")
    print("GENERATED_FIG16_LIGHT_AND_DARK_OK")
