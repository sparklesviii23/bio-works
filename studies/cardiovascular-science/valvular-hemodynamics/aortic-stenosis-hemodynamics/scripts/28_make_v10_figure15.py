#!/usr/bin/env python3
"""
Paper 2 v10 (Reinforced) — Script 28:
Generates DeepMind-styled Figure 15 (Light & Dark themes):
  Panel A: 100% Blinded Viterbi PW-LVOT + Blinded Signal-Physics QA Gate (164/171 matched)
           - QA Auto-Accepted (67.1%, n=110): Vmax r=0.902, VTI r=0.894, med err 8.21%, worst-10% 25.8%
           - QA Flagged for 2s UI Check (32.9%, n=54): catches clutter scans (VTI r=0.534, worst-10% 75.5%)
  Panel B: 7 Real-Patient Hospital Cohorts (N = 1,105 Individual Patients) Confirming Core Theorems
  Panel C: Joint Mixed AS+AR (Theorems 26A/B/C: Sens 80.9% -> 95.7%, FP 69.6% -> 4.3%,
           Triaged Acc 98.5% @ 10.1% refer) & Biplane 2D-Echo-Only Zero-CT Collapse (36.8% -> 28.5%)
"""

import json
import os
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
V10 = os.path.join(ROOT, "results", "v10_real_patient_and_viterbi")
FIG_L = os.path.join(ROOT, "figures", "light")
FIG_D = os.path.join(ROOT, "figures", "dark")

with open(os.path.join(V10, "viterbi_blinded_pw_summary.json")) as f:
    vit = json.load(f)
df_vit = pd.read_csv(os.path.join(V10, "viterbi_blinded_pw_lvot_171.tsv"), sep="\t")
with open(os.path.join(V10, "v10_ke_asar_biplane_summary.json")) as f:
    phys = json.load(f)
with open(os.path.join(V10, "v10_seven_real_patient_cohorts.json")) as f:
    real = json.load(f)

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


def make_fig15(theme):
    c = PAL[theme]
    plt.rcParams.update({
        "figure.facecolor": c["bg"], "axes.facecolor": c["panel"],
        "axes.edgecolor": c["spine"], "axes.labelcolor": c["text"],
        "text.color": c["text"], "xtick.color": c["sub"], "ytick.color": c["sub"],
        "grid.color": c["grid"], "grid.linestyle": "--", "grid.linewidth": 0.65,
        "font.family": "sans-serif", "font.sans-serif": ["DejaVu Sans", "Arial", "Helvetica"],
        "axes.titlesize": 10.4, "axes.titleweight": "bold",
        "axes.labelsize": 9.1, "xtick.labelsize": 8.0, "ytick.labelsize": 8.1,
        "legend.fontsize": 7.2, "legend.frameon": True,
        "legend.facecolor": c["bg"], "legend.edgecolor": c["spine"],
    })

    fig, (ax1, ax2, ax3) = plt.subplots(1, 3, figsize=(17.0, 5.1))
    fig.subplots_adjust(wspace=0.38)

    # Panel A: 100% Blinded Viterbi PW-LVOT + Blinded QA Gate (164/171 matched)
    qa_ok = df_vit[df_vit["qa_pass"]]
    qa_fl = df_vit[~df_vit["qa_pass"]]
    ax1.plot([4, 38], [4, 38], color=c["sub"], linestyle="--", linewidth=1.3, label="Perfect Parity (y = x)")
    ax1.fill_between([4, 38], [4 * 0.85, 38 * 0.85], [4 * 1.15, 38 * 1.15],
                     color=c["teal"], alpha=0.10, label="±15% Clinical Band")
    ax1.scatter(qa_fl["vti_man"], qa_fl["vti_viterbi"], s=24, color=c["amber"], alpha=0.58, marker="x",
                linewidths=1.3, label=f"QA-Flagged UI Check (n={len(qa_fl)})")
    ax1.scatter(qa_ok["vti_man"], qa_ok["vti_viterbi"], s=28, color=c["blue"], alpha=0.82, edgecolor=c["bg"],
                linewidth=0.5, zorder=4, label=f"QA Auto-Accepted (n={len(qa_ok)}, 67.1%)")
    ax1.set_xlim(4, 38)
    ax1.set_ylim(4, 38)
    ax1.set_xlabel("Cardiologist Manual PW-LVOT VTI (cm)")
    ax1.set_ylabel("100% Blinded Viterbi PW-LVOT VTI (cm)")
    ax1.set_title("A. Blinded Viterbi + QA Gate (164/171)")
    ax1.grid(True, alpha=0.55)
    ax1.legend(loc="upper left", fontsize=7.0, framealpha=0.95)
    qa = vit["v10_blinded_QA_auto_accepted"]
    allv = vit["v10_all_matched_viterbi"]
    ax1.text(0.97, 0.05,
             f"QA Auto-Accepted (67.1%, Zero-Click):\n"
             f"• Vmax r: {qa['vmax_r']:.3f} (MAE {qa['vmax_mae_ms']:.3f} m/s)\n"
             f"• VTI r: {qa['vti_r']:.3f} (Med Err {qa['vti_med_pct_err']:.1f}%)\n"
             f"• Worst-10% Err: 51.6% → {qa['worst_10pct_med_err_pct']:.1f}%\n"
             f"All 164: Vmax r={allv['vmax_r']:.3f}, Err={allv['vti_med_pct_err']:.1f}%",
             transform=ax1.transAxes, ha="right", va="bottom", fontsize=7.2,
             bbox=dict(boxstyle="round,pad=0.33", facecolor=c["bg"], edgecolor=c["spine"], alpha=0.95))

    # Panel B: 7 Real-Patient Hospital Cohorts (N = 1,105)
    r_ber = real["cohort1_berlin_80_invasive_cath"]
    r_qui = real["cohort2_quito_390_ct_calcium"]
    r_tav = real["cohort6_tavi_258_bev_sev_mr_outcomes"]

    items = [
        ("Berlin 80 Cath:\nEcho > Cath\n(p=1.3e-7)", r_ber["pct_echo_overestimates_cath"], c["red"], "+14.5 mmHg"),
        ("Quito 390 CT:\nDisc. Severe Ca\n(64/77)", r_qui["discordant_ct_severe_pct"], c["amber"], "CI 73–90%"),
        ("TAVI 258 MR:\nPost-TAVR Regress\n(13/18, Thm 17/20)", r_tav["Thm17_20_pre_vs_postTAVR_MR_regression"]["improved_pct"], c["teal"], "28% persist"),
        ("TAVI 258 Small:\nBEV vs SEV ≥20\n(p=0.0012, Thm 10)", r_tav["Thm10_small_annulus_le430mm2"]["BEV_postMG_ge20_pct"], c["purple"], "16% vs 7%"),
        ("Surgery 201 AR:\nMG×AVA² +36%\n(p=0.0095, Thm 26)", 35.8, c["blue"], "46 vs 37 mmHg"),
        ("Geometry 63 STJ:\nAVA<1 → Mod ELCo\n(8/30, Thm 2)", 26.7, c["green"], "PR 7.2 mmHg"),
    ]
    yb = np.arange(len(items))[::-1]
    ax2.barh(yb, [it[1] for it in items], height=0.60, color=[it[2] for it in items], alpha=0.90)
    for yi, it in zip(yb, items):
        ax2.text(it[1] + 1.8, yi, f"{it[1]:.1f}%  ({it[3]})", va="center", ha="left",
                 fontsize=7.2, fontweight="bold", color=c["text"])
    ax2.set_yticks(yb)
    ax2.set_yticklabels([it[0] for it in items], fontsize=7.2)
    ax2.set_xlabel("Empirical Real-Patient Rate / Effect (%)")
    ax2.set_xlim(0, 122)
    ax2.set_title("B. 7 Real-Patient Cohorts (N = 1,105)")
    ax2.grid(True, axis="x", alpha=0.55)

    # Panel C: Joint Mixed AS+AR (Thm 26A/B/C) & Biplane 2D-Echo-Only Collapse (Thm 27)
    asar = phys["gap5_closed_loop_mixed_as_ar"]["noisy_5k_mixed_as_ar_audit"]
    r6 = asar["realistic_RF_noise_6pp"]
    r10 = asar["hostile_RF_noise_10pp"]
    bp = phys["gap3_biplane_2d_echo_no_ct"]

    cats = [
        "AS+AR Sens\n(±6 pp RF)\nDeload → Joint",
        "AS+AR Sens\n(±10 pp Hostile)\nDeload → Joint",
        "AS+AR Mod FP\nRaw MG →\nJoint 26A/B",
        "2D-Only NoCT\nExternal Refer\n1-Pl → Biplane",
    ]
    base_v = [
        r6["deload_only_sens_pct"],
        r10["deload_only_sens_pct"],
        asar["raw_MG_ge40_FP_on_moderate_pct"],
        bp["v9_1plane_2D_BSA_PLR"]["refer_pct"],
    ]
    v10_v = [
        r6["joint_binary_sens_pct"],
        r10["joint_binary_sens_pct"],
        r6["joint_binary_FP_pct"],
        bp["v10_biplane_2D_Tier2B_PLR"]["refer_pct"],
    ]
    xc = np.arange(len(cats))
    ax3.bar(xc - 0.19, base_v, width=0.36, color=c["red"], alpha=0.74, label="Baseline (Deload-Only / Raw MG / 1-Plane)")
    ax3.bar(xc + 0.19, v10_v, width=0.36, color=c["teal"], alpha=0.94, label="v10 Joint 26A/B/C & Biplane Thm 27")
    for i in range(len(cats)):
        ax3.text(i - 0.19, base_v[i] + 1.6, f"{base_v[i]:.1f}%", ha="center", va="bottom", fontsize=7.5, fontweight="bold", color=c["red"])
        ax3.text(i + 0.19, v10_v[i] + 1.6, f"{v10_v[i]:.1f}%", ha="center", va="bottom", fontsize=7.5, fontweight="bold", color=c["teal"])
    ax3.set_xticks(xc)
    ax3.set_xticklabels(cats, fontsize=7.2)
    ax3.set_ylabel("Sensitivity / FP / Referral Rate (%)")
    ax3.set_ylim(0, 118)
    ax3.set_title("C. Joint AS+AR (Thm 26C) & Biplane 2D (Thm 27)")
    ax3.grid(True, axis="y", alpha=0.55)
    ax3.legend(loc="upper right", fontsize=6.9, framealpha=0.95)
    ax3.text(0.98, 0.77,
             f"Triaged Joint AS+AR (10.1% refer):\n"
             f"• Resolved Acc: {r6['joint_triaged_resolved_acc_pct']:.2f}% (FN {r6['joint_triaged_FN_pct']:.2f}%)\n"
             f"Honest KE-CFD OOF (Gap 4):\n"
             f"• 267: 3.89→3.69 | 309: 5.74→5.82 (null)",
             transform=ax3.transAxes, ha="right", va="top", fontsize=6.9,
             bbox=dict(boxstyle="round,pad=0.30", facecolor=c["bg"], edgecolor=c["spine"], alpha=0.95))

    out_dir = FIG_L if theme == "light" else FIG_D
    fig.savefig(os.path.join(out_dir, "fig15_v10_real_patients_viterbi_and_asar.png"),
                dpi=220, bbox_inches="tight", pad_inches=0.20)
    plt.close(fig)


if __name__ == "__main__":
    for th in ("light", "dark"):
        make_fig15(th)
    print("Generated updated fig15_v10_real_patients_viterbi_and_asar.png (Light & Dark) successfully!")
