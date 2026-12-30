"""Phase 9 Synthesis — Unify Problems 1-8 into nanoscale_verdicts.json and P9 synthesis figure."""

from __future__ import annotations

import json

import matplotlib.pyplot as plt
import numpy as np

from src.common import PALETTE, RESULTS, save_fig, setup_mpl


def main():
    ps = [json.loads((RESULTS / fn).read_text()) for fn in (
        "p1_tau_strain_selection.json", "p2_tau_llps_cliff.json", "p3_endosomal_apoe4_ph.json",
        "p4_microglial_chokepoint.json", "p5_mam_collision.json", "p6_gsecretase_markov.json",
        "p7_tripartite_astrocyte.json", "p8_tau_endosomal_escape.json",
    )]
    verdicts = {"suite": "alzheimer-nanoscale-biophysics", "problems": [{"problem": p["problem"], "title": p["title"], "verdict": p["verdict"]} for p in ps]}
    (RESULTS / "nanoscale_verdicts.json").write_text(json.dumps(verdicts, indent=2))

    p1, p2, p3, p4, p5, p6, p7, p8 = ps
    setup_mpl()
    fig, ax = plt.subplots(figsize=(12.2, 8.6))
    ax.axis("off")
    fig.suptitle("Eight Open Nanoscale & Lab-Based Problems of Alzheimer's Disease — Complete Scorecard", fontsize=13.2, fontweight="bold", y=0.97)

    rows = [
        ("1. Tau Cryo-EM\nStrain Selection", PALETTE["crimson"],
         f"4 real human folds (5O3L, 6GX5, 6NWP, 6TJO): axial frustration +30.3 to +45.6 k_BT/layer\n"
         f"H1A naked packing FALSIFIED (CBD>AD); K311/317/321 neutralization rescues AD most ({p1['strains']['AD_PHF_5O3L']['ddg_ptm_kbt']:+.2f} k_BT)",
         "H1B SUPPORTED"),
        ("2. Tau / RBP\nLLPS Cliff", PALETTE["purple"],
         f"Dropping [ATP] 4→0.5 mM jumps nucleation ×{p2['atp_nucleation_cliff_by_nc']['nc=2']['fold_jump_5mM_to_0p5mM']:.1f}–{p2['atp_nucleation_cliff_by_nc']['nc=4']['fold_jump_5mM_to_0p5mM']:.1f} (n_c=2–4)\n"
         f"300 mM salt dissolves H2A (φ=0.00) but H2B persists (φ={p2['high_salt_300mM_test']['H2B_phos_lowATP_hydro_phi_dense']:.2f}); real GEO TARDBP d=−0.60",
         "H2B SUPPORTED"),
        ("3. Endosomal\nAPOE4 pH Switch", PALETTE["indigo"],
         f"7 real PDBs (pH 7.4→5.0): WT APOE2 (1LE2) ΔE=+{next(s for s in p3['structures'] if s['label']=='APOE2_WT_1LE2')['delta_e_int_7p4_to_5p0']:.2f} k_BT — >2× MORE acid-stable\n"
         f"than D154A (+1.12), APOE3 (+1.22), APOE4 (+1.22)! Distal +1 control Δψ={p3['competing_hypotheses']['H3A_global_charge_alone']['distal_plus1_dpsi_pH5p5']:+.4f}",
         "E2 >2× stable;\n22kDa E3≈E4 honest"),
        ("4. Microglial\nChokepoint", PALETTE["teal"],
         f"At J_in=0.60: TREM2 agonist ALONE (H4B) backfires into LDAM choke (I*={p4['high_load_J0p60']['H4B_TREM2_Agonist_Only']['I']:.2f}, net={p4['high_load_J0p60']['H4B_TREM2_Agonist_Only']['net_benefit']:+.2f})\n"
         f"Efflux+TREM2 (H4C) stays un-choked (I*={p4['high_load_J0p60']['H4C_Efflux_Boost_Plus_TREM2']['I']:.2f}, net={p4['high_load_J0p60']['H4C_Efflux_Boost_Plus_TREM2']['net_benefit']:+.2f}); GSE48350 TREM2–TYROBP r={p4['real_human_geo_microglia']['GSE48350']['r_TREM2_TYROBP_in_AD']['r']:.2f}",
         "H4C WINS;\nH4B BACKFIRES"),
        ("5. MAM 20-nm\nCollision Site", PALETTE["amber"],
         f"Optimal ATP peaks at w={p5['optimal_tether_nm']:.1f} nm; tightening 22→12 nm crashes ATP (0.95→0.49), opens mPTP\n"
         f"(0.14→0.69), flips PS+ (0.27→0.45), doubles Aβ42/40 (0.101→0.194); {p5['n_pairs_showing_atp_drop']}/9 sweep pairs robust",
         "H5A SUPPORTED"),
        ("6. γ-Secretase\nMarkov Clock", PALETTE["navy"],
         f"6 real PSEN1 FAD mutants (12 ratios): H6A (ε-only) FALSIFIED (RMSE={p6['hypotheses']['H6A_epsilon_only']['rmse_log']:.2f}, AIC=+{p6['hypotheses']['H6A_epsilon_only']['aic']:.1f})\n"
         f"H6B (E–S stability ΔΔG_ES) wins (RMSE={p6['hypotheses']['H6B_ES_destab_only']['rmse_log']:.2f}, AIC={p6['hypotheses']['H6B_ES_destab_only']['aic']:.1f}); GSM (−1.8 k_BT) → {p6['gsm_rescue_minus1p8_kbt']['benign_37_38_frac']*100:.1f}% benign",
         "H6B WINS\n(ΔAIC=−29.5)"),
        ("7. Tripartite\nAstrocyte Switch", PALETTE["green"],
         f"Real Edinburgh Aβ+ rescue −{p7['real_data_anchors']['edinburgh_astro_contact']['Abeta_pos']['reduction_pp']:.1f} pp (p={p7['real_data_anchors']['edinburgh_astro_contact']['Abeta_pos']['fisher_p']:.1e}) vs Aβ− n.s. (p=0.305)\n"
         f"TBOA EAAT1/2 block refutes passive shield (H7A); metabolic flip to C3+ occurs at stress s={p7['flip_stress_threshold']:.2f}",
         "H7B SUPPORTED"),
        ("8. Endosomal\nTau Escape", PALETTE["slate"],
         f"Helfrich pore rupture vs LRP1 uptake peaks at L={p8['aged_peak_L_nm']:.0f} nm (aged) vs {p8['young_peak_L_nm']:.0f} nm (young)\n"
         f"Monomer escape=0.00% vs peak={p8['aged_peak_escape_pct']:.1f}%; ESCRT aging ×{p8['aging_amplification_factor']:.2f}; robust {p8['n_pairs_in_40_to_260nm_window']}/25 pairs",
         "H8B SUPPORTED"),
    ]

    y_tops = np.linspace(0.91, 0.14, 8)
    h = 0.095
    for (title, col, mid, right), yt in zip(rows, y_tops):
        ax.add_patch(plt.Rectangle((0.015, yt - h), 0.175, h, facecolor=col, edgecolor="white", lw=1.8, transform=ax.transAxes))
        ax.text(0.102, yt - h / 2, title, ha="center", va="center", color="white", fontweight="bold", fontsize=8.4, transform=ax.transAxes)
        ax.add_patch(plt.Rectangle((0.195, yt - h), 0.615, h, facecolor="#f8fafc", edgecolor="#cbd5e1", lw=0.9, transform=ax.transAxes))
        ax.text(0.208, yt - h / 2, mid, ha="left", va="center", color="#0f172a", fontsize=7.6, linespacing=1.38, transform=ax.transAxes)
        ax.add_patch(plt.Rectangle((0.815, yt - h), 0.17, h, facecolor="#eef2ff", edgecolor="#94a3b8", lw=0.9, transform=ax.transAxes))
        ax.text(0.90, yt - h / 2, right, ha="center", va="center", color="#1e293b", fontsize=7.6, fontweight="bold", linespacing=1.25, transform=ax.transAxes)

    save_fig(fig, "P9_nanoscale_synthesis")
    print("Wrote nanoscale_verdicts.json and P9_nanoscale_synthesis.{svg,pdf}")


if __name__ == "__main__":
    main()
