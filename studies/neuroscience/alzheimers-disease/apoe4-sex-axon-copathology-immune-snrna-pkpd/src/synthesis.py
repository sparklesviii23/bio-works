"""Aggregate all 8 problems into results/synthesis_verdicts.json and figures/P9_synthesis."""

from __future__ import annotations

import json
from typing import Dict

import matplotlib.pyplot as plt
import numpy as np

from src.common import PALETTE, RESULTS, save_fig, setup_mpl, write_json


def run() -> Dict[str, object]:
    setup_mpl()
    p1 = json.loads((RESULTS / "problem1_fl_apoe_domain.json").read_text())
    p2 = json.loads((RESULTS / "problem2_sex_biology.json").read_text())
    p3 = json.loads((RESULTS / "problem3_axon_transport_death.json").read_text())
    p4 = json.loads((RESULTS / "problem4_copathology_crossseeding.json").read_text())
    p5 = json.loads((RESULTS / "problem5_brain_body_axis.json").read_text())
    p6 = json.loads((RESULTS / "problem6_epigenetic_dna_clock.json").read_text())
    p7 = json.loads((RESULTS / "problem7_singlecell_validation.json").read_text())
    p8 = json.loads((RESULTS / "problem8_multitarget_pkpd.json").read_text())

    scorecard = [
        ("P1: FL APOE4", "N-term (H1A) vs. R61–E255 & 2L7B", f"WT E4−E3={p1['key_contrasts_eps12']['full_E4_minus_E3_kbt']:+.2f}; 2L7B artifact {p1['key_contrasts_eps12']['mutation_artifact_delta_2l7b_minus_wt_kbt']:+.2f} k_BT", "Partial"),
        ("P2: Sex Risk", "Longevity (H2A) vs. bio/tau (H2B/C)", f"H2A explains {p2['demographic_longevity_H2A']['pct_of_excess_above_50pct_explained_by_longevity']:.0f}% excess; RR={p2['demographic_longevity_H2A']['residual_female_to_male_bio_RR_needed']:.2f}", "Partial"),
        ("P3: Axon Death", "SARM1 vs. Necro vs. Ferro", f"L_crit(τ=1)={p3['critical_lengths_mm']['tau_1.0']:.1f} mm; long axons fail first", "Supported"),
        ("P4: Co-Pathology", "Epitaxy (H4A) vs. Proteostasis (H4B)", f"H4B RMSE={p4['model_fits']['H4B_pure_proteostasis']['rmse']*100:.1f}% vs. H4A {p4['model_fits']['H4A_pure_epitaxy']['rmse']*100:.1f}%", "Supported"),
        ("P5: Brain–Body", "T-cell, Insulin, Pulsatility", f"T-cell −{p5['sub5a_tcell_infiltration']['atrophy_rescue_by_tcell_depletion_pct']:.0f}%; GSK3β {p5['sub5b_insulin_gsk3b']['tau_phosphorylation_fold_jump_ir_02_vs_10']:.2f}×; BBB −{p5['sub5c_vascular_pulsatility']['bbb_leak_reduction_at_80_pct']:.0f}%", "Partial"),
        ("P6: DNA/Epi Clock", "Multi-hit (H6A) vs. Chromatin (H6B/C)", f"H6A k≈{p6['H6A_armitage_doll']['k_hits_fitted']:.1f}; c={p6['H6A_armitage_doll']['predicted_curvature_c_at_84p5']*1e4:.2f} vs obs {p6['observed_gompertz_curvature']['curvature_c']*1e4:.2f}", "Bounded"),
        ("P7: snRNA-seq", "Composition (H7A) vs. State (H7B)", f"{p7['pseudoreplication_audit']['n_surviving_pool_pseudobulk_p05']}/{p7['pseudoreplication_audit']['n_singlecell_hits_p01_d015']} SC hits survive 3v3 pool PB", "Mixed"),
        ("P8: PK/PD + TfR", "GSI mono vs. GSM+ABCA1 + TfR", f"TfR opt {p8['tfr_shuttle_model']['optimal_kd_nM']:.0f} nM ({p8['tfr_shuttle_model']['peak_brain_fold_vs_IgG']:.1f}× IgG); {p8['chembl_summary']['n_cns_mpo_ge_4']}/{p8['chembl_summary']['n_scored']} MPO≥4", "Supported"),
    ]

    # Plot P9_synthesis
    fig, axes = plt.subplots(1, 2, figsize=(11.2, 5.2), gridspec_kw={"width_ratios": [1.55, 1.0]})

    ax = axes[0]
    ax.axis("off")
    y_top = 0.94
    dy = 0.112
    status_color = {
        "Supported": PALETTE["teal"],
        "Partial": PALETTE["amber"],
        "Bounded": PALETTE["indigo"],
        "Mixed": PALETTE["slate"],
    }
    ax.text(0.0, 0.99, "8-Problem Cross-Scale Synthesis & Falsification Matrix", fontsize=10.5, fontweight="bold", va="top")
    for idx, (lbl, comp, metric, status) in enumerate(scorecard):
        yy = y_top - idx * dy
        col = status_color[status]
        ax.add_patch(plt.Rectangle((0.0, yy - 0.088), 0.99, 0.092, facecolor=PALETTE["bg"], edgecolor="#e2e8f0", lw=0.8, transform=ax.transAxes))
        ax.add_patch(plt.Rectangle((0.0, yy - 0.088), 0.014, 0.092, facecolor=col, transform=ax.transAxes))
        ax.text(0.025, yy - 0.024, lbl, fontsize=8.0, fontweight="bold", color=PALETTE["navy"], transform=ax.transAxes, va="center")
        ax.text(0.24, yy - 0.024, comp, fontsize=7.0, color=PALETTE["slate"], transform=ax.transAxes, va="center")
        ax.text(0.025, yy - 0.062, metric, fontsize=7.2, color="#1e293b", transform=ax.transAxes, va="center")
        ax.text(0.975, yy - 0.043, status, fontsize=7.3, fontweight="bold", color=col, ha="right", transform=ax.transAxes, va="center")

    # Right panel: Real public data counts across this study
    ax = axes[1]
    ds_labels = [
        "GSE138852 nuclei\n(real snRNA-seq)",
        "GSE5281+48350\n(real human bulk)",
        "DLBS cohort\n(real PET/MRI)",
        "ChEMBL Panel\n(live API)",
        "Cryo-EM & FL APOE\n(real PDB/AF)",
    ]
    ds_logs = [
        np.log10(p7["cohort_summary"]["n_cells_total"]),
        np.log10(414),
        np.log10(p2["dlbs_real_imaging"]["n_total"]),
        np.log10(max(p8["chembl_summary"]["n_scored"], 1)),
        np.log10(7),
    ]
    ds_raw = [
        f"{p7['cohort_summary']['n_cells_total']:,}",
        "414",
        f"{p2['dlbs_real_imaging']['n_total']}",
        f"{p8['chembl_summary']['n_scored']}",
        "7 structures",
    ]
    y_pos = np.arange(len(ds_labels))
    bars = ax.barh(y_pos, ds_logs, color=[PALETTE["crimson"], PALETTE["navy"], PALETTE["teal"], PALETTE["amber"], PALETTE["indigo"]], height=0.58)
    for b, raw_t in zip(bars, ds_raw):
        ax.text(b.get_width() + 0.07, b.get_y() + b.get_height() / 2, raw_t, va="center", fontsize=8.0, fontweight="bold")
    ax.set_yticks(y_pos)
    ax.set_yticklabels(ds_labels, fontsize=7.8)
    ax.invert_yaxis()
    ax.set_xlim(0, 5.1)
    ax.set_xlabel("log10(sample / entry count)")
    ax.set_title("Real Public Data Anchors Integrated")

    fig.tight_layout()
    save_fig(fig, "P9_synthesis")

    out = {
        "study": "alzheimer-apoe-sex-axon-immune-singlecell-pkpd",
        "n_problems": 8,
        "scorecard": [
            {"problem": a, "comparison": b, "headline_metric": c, "status": d}
            for a, b, c, d in scorecard
        ],
        "key_falsifications": [
            "H1A (N-term APOE 1-191 alone) fails to separate APOE4 from APOE3 at pH 5.0.",
            "H2A (longevity alone) accounts for part of the ~66.7% female AD share but leaves residual risk > 1.0.",
            "H4A (pure structural epitaxial cross-seeding) underperforms shared proteostasis collapse on human autopsy prevalences.",
            "H8A (unselective GSI / pan-LXR monotherapy) hits peripheral toxicity below 70% cascade suppression.",
            "Ultra-high-affinity TfR1 (K_d <= 2 nM) traps shuttle antibody in endothelial lysosomes and elevates reticulocyte risk.",
        ],
        "remaining_wet_lab_gates": [
            "Full-length WT APOE4 lipidated nanodisc cryo-EM / smFRET across pH 7.4 -> 5.0.",
            "Individual-donor sex-stratified snRNA-seq for USP11 / KDM6A and tau burden.",
            "Human projection-axon NMNAT2 turnover & SARM1 activation measurements.",
            "Atomistic umbrella-sampling heterotypic nucleation free energies for tau/TDP-43/aSyn.",
            "Spatial TCR-seq / proteomics linking CD8+ T cells to tau-bearing cortical microglia.",
            "Single-neuron 3D Hi-C / active LINE-1 longitudinal clocks across ages 50-95.",
            "Large-donor spatial transcriptomics resolving plaque-adjacent DAM vs. LDAM.",
            "In vivo human PopPK and safety evaluation of selective GSM + brain-penetrant efflux combinations and moderate-affinity TfR shuttles.",
        ],
    }
    write_json("synthesis_verdicts.json", out)
    return out


if __name__ == "__main__":
    res = run()
    print("SYNTHESIS DONE —", len(res["scorecard"]), "problems summarized.")
