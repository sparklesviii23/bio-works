"""Phase 6 Synthesis — Combine all 5 theoretical bypasses into verdicts JSON and summary figure."""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np

from src.common import PALETTE, RESULTS, save_fig, setup_mpl


def main():
    b1 = json.loads((RESULTS / "bypass1_aging_tiebreaker.json").read_text())
    b2 = json.loads((RESULTS / "bypass2_apoe2_lipid_physics.json").read_text())
    b3 = json.loads((RESULTS / "bypass3_phase3_deconvolution.json").read_text())
    b4 = json.loads((RESULTS / "bypass4_optical_vs_death.json").read_text())
    b5 = json.loads((RESULTS / "bypass5_premci_flicker.json").read_text())

    verdicts = {
        "suite": "alzheimer-theoretical-bypasses",
        "bypasses": [
            {"bypass": 1, "title": b1["title"], "verdicts": b1["verdicts"]},
            {"bypass": 2, "title": b2["title"], "verdicts": b2["verdicts"]},
            {"bypass": 3, "title": b3["title"], "verdicts": b3["verdicts"]},
            {"bypass": 4, "title": b4["title"], "verdicts": b4["verdicts"]},
            {"bypass": 5, "title": b5["title"], "verdicts": b5["verdicts"]},
        ],
    }
    (RESULTS / "bypasses_verdicts.json").write_text(json.dumps(verdicts, indent=2))

    # Visual 5-panel scorecard figure B6
    setup_mpl()
    fig, ax = plt.subplots(figsize=(11.8, 6.2))
    ax.axis("off")
    fig.suptitle("Five Theoretical Bypasses of Alzheimer's Wet-Lab & Trial Bottlenecks", fontsize=13.5, fontweight="bold", y=0.96)

    wf = b1["real_dlbs_longitudinal_feedback"]["wmh_feedback"]
    by_s = {s["label"]: s for s in b2["structures"]}
    h3 = b3["heterogeneity_falsification"]
    lp3 = b3["lp_partial_identification"]
    ap4 = b4["sign_reversal_tests"]["Abeta_pos"]
    bl4 = b4["negative_control_astrocyte_shielding"]["bright_and_large_top50"]["Abeta_pos"]
    cf5 = b5["connectome_flicker_sim"]
    pw5 = b5["scan_duration_power_theorem"]

    rows = [
        (
            "1. Aging-Clock\nTie-Breaker",
            PALETTE["teal"],
            f"Human curvature c={b1['extreme_age_curvature']['human_jorm_corrada']['curvature_c']:+.5f} (p={b1['extreme_age_curvature']['human_jorm_corrada']['p_c']:.3f})\n"
            f"Rejects pure Kramers (c=0) AND shallower than pure SR (−0.00138)\n"
            f"DLBS WMH RTM-safe feedback r={wf['r_w1_vs_dw23_rtm_safe_age_adj']:+.3f} (p={wf['p_w1_vs_dw23_rtm_safe_age_adj']:.1e}), Fano ×{b1['real_dlbs_longitudinal_feedback']['wmh_fano_fold_old_vs_young']:.1f}",
            "Coupled 2-stage clock;\n1× pulse rebounds (+0.10 yr)"
        ),
        (
            "2. APOE2 in\nLipid Particles",
            PALETTE["indigo"],
            f"SOLVED 1NFO PARADOX: 1NFO is D154A mutant (A154, no bridge!)\n"
            f"True WT APOE2 (1LE2, D154): ψ_lip={by_s['APOE2_WT_1LE2']['psi_lipid_mean_kbt_e']:+.3f} ({b2['multivalent_kd_fold_weaker_lipid_q05']['z=4']['APOE2_WT_1LE2']:.2f}× weaker vs E3)\n"
            f"1NFO (A154): ψ_lip={by_s['APOE2_D154A_1NFO']['psi_lipid_mean_kbt_e']:+.3f} ({b2['multivalent_kd_fold_weaker_lipid_q05']['z=4']['APOE2_D154A_1NFO']:.2f}×) | APOE3ch: {b2['multivalent_kd_fold_weaker_lipid_q05']['z=4']['APOE3ch_R136S_1NFN']:.2f}×",
            "Test 50–300 mM NaCl\nSPR slope on nanodiscs"
        ),
        (
            "3. Phase 3\nSubtype Bounds",
            PALETTE["amber"],
            f"Clarity E4 efficacy Q={h3['clarity_apoe4_efficacy']['cochran_Q']:.2f} (p={h3['clarity_apoe4_efficacy']['p_value_reject_homogeneity']:.3f}); ARIA-E χ²={h3['clarity_apoe4_aria_e']['chi2']:.1f} (p={h3['clarity_apoe4_aria_e']['p_value_reject_homogeneity']:.1e})\n"
            f"TRAILBLAZER implied High-Tau iADRS: {h3['trailblazer_tau_deconvolution']['implied_high_tau_slowing_equal_weight_pct']:.1f}% (vs 35.1% low/med)\n"
            f"LP: Eff {lp3['n_feasible_eff']}/9 @95% CI ({lp3['n_feasible_eff_1se_strict']}/9 @1SE) | ARIA {lp3['n_feasible_aria']}/9 (needs ≥2.8× S5!)",
            f"Banked N={b3['banked_sample_power']['n_banked_80pct_power']['contrast_56pp_S1_vs_S5']:,} hits 80%\npower (Clarity has 1,734!)"
        ),
        (
            "4. Day-1 Optical\nvs. Real Death",
            PALETTE["crimson"],
            f"SIGN REVERSAL refutes bleaching: Q4 bright > Q1 dim ({ap4['q4_vs_q1_pp']:+.1f} pp, p={ap4['fisher_q4_vs_q1_p']:.3f})\n"
            f"2-h BRIGHTENING predicts loss within SAME slice (CMH OR={ap4['cmh_within_slice_brightened']['common_or']:.2f}, p={ap4['cmh_within_slice_brightened']['p']:.1e})\n"
            f"Astrocyte rescue in Bright+Large Top 50%: −{bl4['reduction_pp']:.1f} pp (p={bl4['fisher_p']:.1e})",
            f"Core bright+brightening\nAβ+ loss = {b4['slice_drift_and_decomposition']['core_bright_and_brightening_loss_pct']:.1f}%"
        ),
        (
            "5. Pre-MCI\nNetwork Flicker",
            PALETTE["navy"],
            f"OU connectome calibrated to real ENIGMA FC (g={cf5['best_coupling_g']:.2f}, r={cf5['r_lyapunov_fc_vs_real_enigma']:.3f})\n"
            f"Top-5 Sentinel ROIs amplify pre-cliff ΔAC(1) by ×{cf5['ad_tau_degradation']['sentinel_amplification_ratio']:.2f} vs whole-brain\n"
            f"Honest DLBS nulls: 68-ROI eigdom p={b5['real_dlbs_instability']['spatial_susceptibility_68roi']['near_vs_far_cliff']['perm_p_two_sided']:.2f}, 3-wave vol p={b5['real_dlbs_instability']['longitudinal_3wave_memory_volatility']['mannwhitney_p_near_vs_far']:.2f}",
            f"20-min TR=0.8 s cuts N\nfrom {pw5['legacy_6min_tr2_n_per_arm']} → {pw5['fast_20min_tr08_n_per_arm']}/arm!"
        ),
    ]

    y_tops = np.linspace(0.87, 0.17, 5)
    h = 0.135
    for (title, col, mid, right), yt in zip(rows, y_tops):
        ax.add_patch(plt.Rectangle((0.02, yt - h), 0.18, h, facecolor=col, edgecolor="white", lw=2, transform=ax.transAxes))
        ax.text(0.11, yt - h / 2, title, ha="center", va="center", color="white", fontweight="bold", fontsize=9.2, transform=ax.transAxes)
        ax.add_patch(plt.Rectangle((0.205, yt - h), 0.565, h, facecolor="#f8fafc", edgecolor="#cbd5e1", lw=1, transform=ax.transAxes))
        ax.text(0.22, yt - h / 2, mid, ha="left", va="center", color="#0f172a", fontsize=8.0, linespacing=1.45, transform=ax.transAxes)
        ax.add_patch(plt.Rectangle((0.775, yt - h), 0.205, h, facecolor="#eef2ff", edgecolor="#94a3b8", lw=1, transform=ax.transAxes))
        ax.text(0.877, yt - h / 2, right, ha="center", va="center", color="#1e293b", fontsize=7.9, fontweight="bold", linespacing=1.35, transform=ax.transAxes)

    save_fig(fig, "B6_bypasses_synthesis")
    print("Wrote bypasses_verdicts.json and B6_bypasses_synthesis.{svg,pdf}")


if __name__ == "__main__":
    main()
