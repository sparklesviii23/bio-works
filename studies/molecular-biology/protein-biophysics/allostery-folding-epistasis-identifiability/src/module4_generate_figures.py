#!/usr/bin/env python3
"""Module 4: Generate 5 Publication-Grade Multi-Panel Figures (PDF, SVG, PNG).

Reads verified JSON outputs from Modules 1-5 and produces:
  - figures/F1_gauge_nonidentifiability_and_mwc_sign_inversion.{pdf,svg,png}
  - figures/F2_ddpca_double_mutant_deconvolution.{pdf,svg,png}
  - figures/F3_kras_multi_effector_allostery_atlas.{pdf,svg,png}
  - figures/F4_gb1_thermometer_holdout_and_proteolysis.{pdf,svg,png}
  - figures/F5_pdb16_paired_conformational_audit.{pdf,svg,png}
  - figures/F6_contact_network_strain_allostery.{pdf,svg,png}

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
RES_DIR = ROOT / "results"
FIG_DIR = ROOT / "figures"

# Colorblind-safe Okabe-Ito palette
C_BLUE = "#0072B2"
C_ORANGE = "#D55E00"
C_GREEN = "#009E73"
C_PURPLE = "#CC79A7"
C_GOLD = "#E69F00"
C_SKY = "#56B4E9"
C_DARK = "#222222"
C_GRAY = "#7F7F7F"


def configure_style() -> None:
    plt.rcParams.update({
        "font.family": "sans-serif",
        "font.sans-serif": ["DejaVu Sans", "Arial", "Helvetica"],
        "font.size": 9.0,
        "axes.titlesize": 9.8,
        "axes.titleweight": "bold",
        "axes.titlepad": 10.0,
        "axes.labelsize": 9.0,
        "xtick.labelsize": 8.0,
        "ytick.labelsize": 8.0,
        "legend.fontsize": 7.6,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.linewidth": 0.9,
        "savefig.dpi": 300,
    })


def save_all(fig: plt.Figure, stem: str) -> None:
    FIG_DIR.mkdir(parents=True, exist_ok=True)
    for ext in ("pdf", "svg", "png"):
        fig.savefig(FIG_DIR / f"{stem}.{ext}", bbox_inches="tight", dpi=300)
    plt.close(fig)


def panel_tag(ax: plt.Axes, letter: str, x: float = -0.15, y: float = 1.11) -> None:
    ax.text(
        x, y, letter,
        transform=ax.transAxes,
        fontsize=12, fontweight="bold", va="top", ha="left", color=C_DARK,
    )


def make_f1() -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.6, 4.4))
    fig.subplots_adjust(wspace=0.35)

    # Panel A: Theorem 1 Full-Titration Gauge Equivalence
    ax = axes[0]
    panel_tag(ax, "A")
    L_grid = np.logspace(-2.5, 3.0, 300)
    Kd0, x0, a_mut = 1.0, 0.5, 8.0
    p_wt = L_grid / (L_grid + Kd0 * (1.0 + x0))
    p_fold_mut = L_grid / (L_grid + Kd0 * (1.0 + a_mut * x0))
    Kd_gauge = Kd0 * (1.0 + a_mut * x0) / (1.0 + x0)
    p_bind_mut = L_grid / (L_grid + Kd_gauge * (1.0 + x0))

    ax.semilogx(L_grid, p_wt, color=C_DARK, lw=2.0, label="Wild-type $(K_d, x_0)$")
    ax.semilogx(L_grid, p_fold_mut, color=C_ORANGE, lw=2.8, label="Pure distal folding $(K_d, a x_0)$")
    ax.semilogx(
        L_grid[::8], p_bind_mut[::8], "o", color=C_BLUE, ms=4.2,
        label="Pure binding $(K_d(1+ax_0)/(1+x_0), x_0)$",
    )
    ax.axhline(1.0, color=C_GRAY, ls=":", lw=1.0)
    ax.annotate(
        "Exact $B_{\\max}=1$ gauge overlap\n($\\det(J^\\top J) = 0$ across all $[L]$)",
        xy=(4.5, 0.50), xytext=(0.005, 0.72),
        arrowprops=dict(arrowstyle="->", color=C_DARK, lw=0.9),
        fontsize=7.6, bbox=dict(boxstyle="round,pad=0.25", fc="#F7F7F7", ec="#CCCCCC"),
    )
    ax.set_xlabel("Ligand concentration $[L] / K_d$")
    ax.set_ylabel("Equilibrium bound occupancy $p_{\\mathrm{bound}}([L])$")
    ax.set_title("Thm 1: Full-Titration Gauge Collapse")
    ax.set_ylim(-0.03, 1.09)
    ax.legend(loc="lower right", frameon=True, framealpha=0.93)

    # Panel B: Theorem 2 vs Theorems 4 & 5 Sign-Inversion Phase Separation
    ax = axes[1]
    panel_tag(ax, "B")
    u_grid = np.logspace(-2.5, 2.5, 400)
    a_v, b_v, c_v = 5.0, 6.0, 0.02
    om_fold = ((1.0 + a_v * b_v * u_grid) * (1.0 + u_grid)) / ((1.0 + a_v * u_grid) * (1.0 + b_v * u_grid))
    om_mwc = (
        (1.0 + a_v * b_v * u_grid) * (1.0 + u_grid) * (1.0 + c_v * a_v * u_grid) * (1.0 + c_v * b_v * u_grid)
    ) / (
        (1.0 + a_v * u_grid) * (1.0 + b_v * u_grid) * (1.0 + c_v * a_v * b_v * u_grid) * (1.0 + c_v * u_grid)
    )
    L_crit = 1.0 / np.sqrt(c_v * a_v * b_v)

    ax.semilogx(u_grid, np.log(om_fold), color=C_ORANGE, lw=2.3, label="3-state unfolding $\\ln\\Omega_{\\mathrm{fold}}(x) > 0$")
    ax.semilogx(u_grid, np.log(om_mwc), color=C_BLUE, lw=2.3, label="4-state MWC switch $\\ln\\Omega_{\\mathrm{MWC}}(L)$")
    ax.axhline(0.0, color=C_DARK, ls="--", lw=1.0)
    ax.axvline(L_crit, color=C_GREEN, ls=":", lw=1.6, label=f"Inversion $L_{{\\mathrm{{crit}}}}=(cab)^{{-1/2}}={L_crit:.2f}$")
    ax.fill_between(u_grid, np.log(om_mwc), 0.0, where=(np.log(om_mwc) < 0), color=C_SKY, alpha=0.22)
    ax.text(
        15.0, -0.27,
        "MWC T-floor\nsign inversion\n($\\Omega_{\\mathrm{MWC}} < 1$)",
        fontsize=7.5, color=C_BLUE, ha="center", va="center",
    )
    ax.set_xlabel("State ratio ($x = e^{\\Delta G_f/RT}$ or $L = [T]_0/[R]_0$)")
    ax.set_ylabel("Apparent double-mutant coupling $\\ln\\Omega$")
    ax.set_title("Thms 2, 4, 5: Sign-Inversion Separation")
    ax.set_ylim(-0.66, 0.78)
    ax.legend(loc="upper left", frameon=True, framealpha=0.93)

    # Panel C: Theorem 6 Switching Amplitude Supremum
    ax = axes[2]
    panel_tag(ax, "C")
    L_sw = np.logspace(-2.0, 3.0, 350)
    for s_val, col, lbl in [
        (0.10, C_BLUE, "$s=0.10$ ($1/s^2=100\\times$)"),
        (0.25, C_GREEN, "$s=0.25$ ($1/s^2=16\\times$)"),
        (0.50, C_PURPLE, "$s=0.50$ ($1/s^2=4\\times$)"),
    ]:
        amp = 1.0 / (1.0 + L_sw * (s_val**2)) - 1.0 / (1.0 + L_sw)
        sup_v = (1.0 - s_val) / (1.0 + s_val)
        ax.semilogx(L_sw, amp, color=col, lw=2.1, label=lbl)
        ax.plot([1.0 / s_val], [sup_v], "o", color=col, ms=6.0)
        ax.hlines(sup_v, 1e-2, 1.0 / s_val, colors=col, linestyles=":", lw=0.9)

    ax.set_xlabel("Basal conformational ratio $L = [T]_0/[R]_0$")
    ax.set_ylabel("Active-state switching amplitude $\\Delta p_R(L)$")
    ax.set_title("Thm 6: Switching Supremum at $L^\\star = 1/s$")
    ax.set_ylim(-0.02, 0.96)
    ax.legend(loc="upper right", frameon=True, framealpha=0.93)

    save_all(fig, "F1_gauge_nonidentifiability_and_mwc_sign_inversion")


def make_f2(m2: dict) -> None:
    grb2 = m2["ddpca_double_mutant_deconvolution"]["GRB2_SH3"]
    pdz3 = m2["ddpca_double_mutant_deconvolution"]["PSD95_PDZ3"]

    fig, axes = plt.subplots(2, 2, figsize=(12.8, 9.0))
    fig.subplots_adjust(wspace=0.28, hspace=0.38)

    # Panel A: Zero-refit double-mutant R2 comparison
    ax = axes[0, 0]
    panel_tag(ax, "A", x=-0.13, y=1.10)
    dom_labels = ["GRB2-SH3\n($n=32,258$ cycles)", "PSD95-PDZ3\n($n=6,459$ cycles)"]
    x_pos = np.arange(2)
    w = 0.24
    r2_lin = [
        grb2["zero_refit_double_mutant_holdout"]["r2_linear_additive_unclipped"],
        pdz3["zero_refit_double_mutant_holdout"]["r2_linear_additive_unclipped"],
    ]
    r2_dual = [
        grb2["zero_refit_double_mutant_holdout"]["r2_direct_theorem7_dual_readout_inversion"],
        pdz3["zero_refit_double_mutant_holdout"]["r2_direct_theorem7_dual_readout_inversion"],
    ]
    r2_3st = [
        grb2["zero_refit_double_mutant_holdout"]["r2_3state_thermodynamic_zero_refit"],
        pdz3["zero_refit_double_mutant_holdout"]["r2_3state_thermodynamic_zero_refit"],
    ]

    b1 = ax.bar(x_pos - w, r2_lin, width=w, color=C_GRAY, label="Linear additive fitness (no folding)")
    b2 = ax.bar(x_pos, r2_dual, width=w, color=C_SKY, label="Direct Thm 7 empirical dual-readout")
    b3 = ax.bar(x_pos + w, r2_3st, width=w, color=C_BLUE, label="Zero-refit 3-state thermodynamic")
    ax.axhline(0.0, color=C_DARK, lw=0.8)
    for bars in (b1, b2, b3):
        for bar in bars:
            yv = bar.get_height()
            offset = 0.025 if yv >= 0 else -0.075
            ax.text(bar.get_x() + bar.get_width() / 2, yv + offset, f"{yv:.2f}", ha="center", fontsize=7.8)
    ax.set_xticks(x_pos)
    ax.set_xticklabels(dom_labels)
    ax.set_ylim(-0.22, 1.22)
    ax.set_ylabel("Out-of-sample double-mutant $R^2$")
    ax.set_title("Zero-Refit Double-Mutant Binding Prediction")
    ax.legend(loc="upper left", frameon=True, framealpha=0.94)

    # Panel B: Collapse of apparent binding epistasis across spatial tiers
    ax = axes[0, 1]
    panel_tag(ax, "B", x=-0.13, y=1.10)
    tier_keys = [
        ("all_cycles", "All cycles"),
        ("distal_gt_10A_noncontact_gt_8A", "Distal $>10$ Å\n($d_{AB}\\geq 8$ Å)"),
        ("distal_destabilizing_gt_8A", "Distal destab.\n($\\Delta\\Delta G_f > 0.5$)"),
        ("direct_3D_contact_lt_8A", "3D contact\n($d_{AB} < 8$ Å)"),
    ]
    tx = np.arange(len(tier_keys))
    g_coll = [100.0 * grb2["spatial_epistasis_deconvolution_tiers"][k]["fake_folding_collapse_fraction_of_sig"] for k, _ in tier_keys]
    p_coll = [100.0 * pdz3["spatial_epistasis_deconvolution_tiers"][k]["fake_folding_collapse_fraction_of_sig"] for k, _ in tier_keys]
    b_g = ax.bar(tx - 0.18, g_coll, width=0.34, color=C_ORANGE, label="GRB2-SH3 (2VWF)")
    b_p = ax.bar(tx + 0.18, p_coll, width=0.34, color=C_GREEN, label="PSD95-PDZ3 (1BE9)")
    for bars in (b_g, b_p):
        for bar in bars:
            yv = bar.get_height()
            ax.text(bar.get_x() + bar.get_width() / 2, yv + 1.5, f"{yv:.1f}%", ha="center", fontsize=7.4)
    ax.set_xticks(tx)
    ax.set_xticklabels([lbl for _, lbl in tier_keys])
    ax.set_ylim(0, 98)
    ax.set_ylabel("Apparent $|z|>2$ epistasis collapsed (%)")
    ax.set_title("Thms 2 & 7: Fake Folding Epistasis Collapse")
    ax.legend(loc="upper left", frameon=True)

    # Panel C: Theorem 10 Single-Conc Cliff-to-Floor Arch vs Theorem 2 100% Omega_fold > 1
    ax = axes[1, 0]
    panel_tag(ax, "C", x=-0.13, y=1.10)
    q_labels = ["Q1\nFolded\nplateau", "Q2\nCliff\nonset", "Q3\nTransition\nzone", "Q4\nUnfolded\nfloor"]
    qx = np.arange(4)
    g_arch = [b["mean_raw_fitness_epistasis"] for b in grb2["theorem10_vs_theorem2_destabilizing_arch"]]
    p_arch = [b["mean_raw_fitness_epistasis"] for b in pdz3["theorem10_vs_theorem2_destabilizing_arch"]]
    ax.plot(qx, g_arch, "o-", color=C_ORANGE, lw=2.2, ms=6.5, label="GRB2-SH3 raw $\\varepsilon_{\\mathrm{fit}}$ ($100\\%\\ \\Omega_{\\mathrm{fold}}>1$)")
    ax.plot(qx, p_arch, "s-", color=C_GREEN, lw=2.2, ms=6.5, label="PSD95-PDZ3 raw $\\varepsilon_{\\mathrm{fit}}$ ($100\\%\\ \\Omega_{\\mathrm{fold}}>1$)")
    ax.axhline(0.0, color=C_DARK, ls="--", lw=1.0)
    ax.text(
        1.55, -0.21,
        "Synergistic cliff drop ($a b z^2 < 1 \\Rightarrow \\varepsilon_{\\mathrm{fit}} < 0$)",
        fontsize=7.5, color=C_DARK,
        bbox=dict(boxstyle="round,pad=0.22", fc="#F9F9F9", ec="#DDDDDD"),
    )
    ax.text(
        0.15, 0.25,
        "Unfolded assay floor\n($a b z^2 > 1 \\Rightarrow \\varepsilon_{\\mathrm{fit}} > 0$)",
        fontsize=7.5, color=C_DARK,
        bbox=dict(boxstyle="round,pad=0.22", fc="#F9F9F9", ec="#DDDDDD"),
    )
    ax.set_xticks(qx)
    ax.set_xticklabels(q_labels)
    ax.set_ylim(-0.27, 0.58)
    ax.set_ylabel("Mean single-conc. binding fitness epistasis")
    ax.set_title("Thm 10 Arch vs. Thm 2 Universal $\\Omega_{\\mathrm{fold}} > 1$")
    ax.legend(loc="upper left", frameon=True)

    # Panel D: 200x Permuted-3D-Distance Adversarial Null
    ax = axes[1, 1]
    panel_tag(ax, "D", x=-0.13, y=1.10)
    cats = [
        "GRB2-SH3\n$<8$ Å contact\nnull $z$-score",
        "PSD95-PDZ3\n$<8$ Å contact\n(sector tail)",
        "KRAS-RAF1\n3D decay\nnull $z$-score",
    ]
    z_vals = [
        grb2["adversarial_200x_permuted_3d_distance_null"]["null_z_score"],
        pdz3["adversarial_200x_permuted_3d_distance_null"]["null_z_score"],
        m2["kras_multi_effector_allostery_atlas"]["spatial_distance_decay_200x_null"]["null_z_score"],
    ]
    p_vals = [
        grb2["adversarial_200x_permuted_3d_distance_null"]["empirical_p_value"],
        pdz3["adversarial_200x_permuted_3d_distance_null"]["empirical_p_value"],
        m2["kras_multi_effector_allostery_atlas"]["spatial_distance_decay_200x_null"]["empirical_p_value"],
    ]
    cols = [C_ORANGE, C_GREEN, C_BLUE]
    bars = ax.bar(np.arange(3), z_vals, width=0.48, color=cols)
    ax.axhline(1.96, color=C_DARK, ls="--", lw=1.0, label="$z = 1.96$ ($p \\approx 0.05$ threshold)")
    for idx, bar in enumerate(bars):
        yv = bar.get_height()
        if idx == 1:
            ax.text(
                bar.get_x() + bar.get_width() / 2, 0.65,
                f"z={yv:.2f}\n(p={p_vals[idx]:.4f})",
                ha="center", va="center", fontsize=7.6, color="white", fontweight="bold",
            )
        else:
            ax.text(
                bar.get_x() + bar.get_width() / 2, yv + 0.25,
                f"z={yv:.2f}\n(p={p_vals[idx]:.4f})",
                ha="center", fontsize=7.6,
            )
    ax.set_xticks(np.arange(3))
    ax.set_xticklabels(cats)
    ax.set_ylim(0, 8.2)
    ax.set_ylabel("Enrichment $z$-score vs. $200\\times$ 3D-permuted null")
    ax.set_title("Adversarial $200\\times$ Permuted-3D-Distance Nulls")
    ax.legend(loc="upper right", frameon=True)

    save_all(fig, "F2_ddpca_double_mutant_deconvolution")


def make_f3(m2: dict) -> None:
    kras = m2["kras_multi_effector_allostery_atlas"]
    eff_tbl = kras["effector_deconvolution_table"]

    fig, axes = plt.subplots(1, 3, figsize=(14.6, 4.5))
    fig.subplots_adjust(wspace=0.35)

    # Panel A: Distal (>10 A) fake folding vs true allosteric mutations across 7 KRAS binders
    ax = axes[0]
    panel_tag(ax, "A")
    names = [e["assay"].replace("full length RAF1", "FL-RAF1").replace("DARPin ", "") for e in eff_tbl]
    fake_cnt = np.array([e["n_distal_gt_10A_fake_folding_only"] for e in eff_tbl])
    true_cnt = np.array([e["n_distal_gt_10A_true_allosteric"] for e in eff_tbl])
    fake_pct = [100.0 * e["fake_folding_fraction_distal_gt_10A"] for e in eff_tbl]
    yx = np.arange(len(names))

    ax.barh(yx - 0.18, fake_cnt, height=0.34, color=C_ORANGE, label="Fake folding-only hit ($>10$ Å)")
    ax.barh(yx + 0.18, true_cnt, height=0.34, color=C_BLUE, label="True deconvolved allosteric ($>10$ Å)")
    for idx in range(len(names)):
        ax.text(fake_cnt[idx] + 6, yx[idx] - 0.18, f"{fake_pct[idx]:.1f}% fake", va="center", fontsize=7.2, color=C_ORANGE)
    ax.set_yticks(yx)
    ax.set_yticklabels(names)
    ax.set_xlim(0, 480)
    ax.set_ylim(-0.6, 7.65)
    ax.set_xlabel("Number of distal ($>10$ Å) KRAS mutations")
    ax.set_title("KRAS 7-Binder Folding vs. Allostery")
    ax.legend(loc="upper right", frameon=True, framealpha=0.94)

    # Panel B: Multi-effector R-state vs T-state correlation & opposite-sign fraction
    ax = axes[1]
    panel_tag(ax, "B")
    sel = kras["mwc_state_selectivity_and_multistate_comparison"]
    metrics_lbl = [
        "RAF1 vs. K55\n(both GTP state)\nPearson $r$",
        "RAF1 vs. K27\n(GTP vs. GDP)\nPearson $r$",
        "RAF1 vs. K27\nopposite-sign\ndistal fraction",
    ]
    m_vals = [
        sel["pearson_r_RAF1_vs_GTP_DARPin_K55"],
        sel["pearson_r_RAF1_vs_GDP_DARPin_K27"],
        sel["opposite_sign_fraction_RAF1_R_vs_K27_T"],
    ]
    bars = ax.bar(np.arange(3), m_vals, width=0.46, color=[C_BLUE, C_PURPLE, C_GREEN])
    for bar in bars:
        yv = bar.get_height()
        ax.text(bar.get_x() + bar.get_width() / 2, yv + 0.03, f"{yv:.3f}", ha="center", fontsize=8.0)
    ax.set_xticks(np.arange(3))
    ax.set_xticklabels(metrics_lbl)
    ax.set_ylim(0, 0.94)
    ax.set_ylabel("Correlation or fraction at distal sites")
    ax.set_title("KRAS State Selectivity ($n=29,928$)")

    # Panel C: Positive 3D Proximity Law vs Honest Static Loop-Excursion Negative Test
    ax = axes[2]
    panel_tag(ax, "C")
    sp_pos = kras["spatial_distance_decay_200x_null"]
    sp_neg = kras["honest_negative_test_static_loop_excursion"]
    test_names = [
        "3D proximity to\nRAF1 interface\n($-d_{\\mathrm{RAF1}}$, $n=157$)",
        "Static $R\\leftrightarrow T$ loop\nexcursion at $>10$ Å\n($\\Delta\\mathrm{C}\\alpha$, $n=133$)",
    ]
    rhos = [
        sp_pos["spearman_rho_proximity_vs_allosteric_ddG"],
        sp_neg["spearman_rho_static_delta_ca_vs_allosteric_ddG"],
    ]
    p_strs = [
        f"p = {sp_pos['empirical_p_value']:.4f}\n(200x null z={sp_pos['null_z_score']:.2f})",
        f"p = {sp_neg['two_sided_p_value']:.4f}\n(rigid core struts)",
    ]
    bars = ax.bar([0, 1], rhos, width=0.44, color=[C_GREEN, C_GOLD])
    ax.axhline(0.0, color=C_DARK, lw=0.9)
    for idx, bar in enumerate(bars):
        yv = bar.get_height()
        y_txt = yv + 0.035 if yv >= 0 else yv - 0.145
        ax.text(bar.get_x() + bar.get_width() / 2, y_txt, f"$\\rho={yv:+.3f}$\n{p_strs[idx]}", ha="center", fontsize=7.6)
    ax.set_xticks([0, 1])
    ax.set_xticklabels(test_names)
    ax.set_ylim(-0.40, 0.58)
    ax.set_ylabel("Spearman $\\rho$ with $|\\Delta\\Delta G_{\\mathrm{bind,RAF1}}|$")
    ax.set_title("3D Proximity vs. Static Loop Excursion")

    save_all(fig, "F3_kras_multi_effector_allostery_atlas")


def make_f4(m2: dict) -> None:
    gb1 = m2["gb1_multi_background_thermometer_holdout"]
    tsu = m2["tsuboyama_cell_free_proteolysis_double_mutants"]

    fig, axes = plt.subplots(1, 3, figsize=(14.6, 4.5))
    fig.subplots_adjust(wspace=0.35)

    # Panel A: 4-Rung Zero-Refit Biophysical Holdout Ladder
    ax = axes[0]
    panel_tag(ax, "A")
    t3 = gb1["holdout_triples_nham3"]
    tall = gb1["holdout_all_147193_multi_mutants"]

    rungs = [
        "Rung 1:\n1-bg WT\nmult.",
        "Rung 2:\nLinear\npairwise",
        "Rung 3:\n3-state\n(0-pair)",
        "Rung 4:\n2-bg Boltz.\n+ contact",
    ]
    v3 = [
        t3["rung1_wt_single_bg_multiplicative_r2"],
        max(t3["rung2_linear_pairwise_no_sigmoid_r2"], -0.30),
        t3["rung3_cross_study_3state_zero_coupling_r2"],
        t3["rung4_two_bg_global_boltzmann_plus_contact_r2"],
    ]
    vall = [
        tall["rung1_wt_single_bg_multiplicative_r2"],
        max(tall["rung2_linear_pairwise_no_sigmoid_r2"], -0.30),
        tall["rung3_cross_study_3state_zero_coupling_r2"],
        tall["rung4_two_bg_global_boltzmann_plus_contact_r2"],
    ]
    rx = np.arange(4)
    ax.bar(rx - 0.17, v3, width=0.32, color=C_SKY, label="Held-out Triples ($n=26,019$)")
    ax.bar(rx + 0.17, vall, width=0.32, color=C_BLUE, label="All $N_{\\mathrm{ham}}\\geq 3$ ($n=147,193$)")
    ax.axhline(0.0, color=C_DARK, lw=0.9)
    ax.text(
        1.0, -0.38,
        "Linear $R^2$: -0.95 / -6.82",
        ha="center", fontsize=7.0, color=C_ORANGE, fontweight="bold",
        bbox=dict(boxstyle="round,pad=0.18", fc="white", ec=C_ORANGE, lw=0.8),
    )
    for idx in (0, 2, 3):
        ax.text(rx[idx] - 0.17, v3[idx] + 0.025, f"{v3[idx]:.2f}", ha="center", fontsize=7.2)
        ax.text(rx[idx] + 0.17, vall[idx] + 0.025, f"{vall[idx]:.2f}", ha="center", fontsize=7.2)
    ax.set_xticks(rx)
    ax.set_xticklabels(rungs)
    ax.set_ylim(-0.46, 0.90)
    ax.set_ylabel("Zero-refit out-of-background $R^2$")
    ax.set_title("GB1 ($n=149,361$) Holdout Ladder")
    ax.legend(loc="upper left", frameon=True)

    # Panel B: Theorem 8a Cryptic Folding Unmasking in Destabilized V54G Thermometer Background
    ax = axes[1]
    panel_tag(ax, "B")
    ex = gb1["theorem8a_cryptic_folding_unmasking_in_destabilized_V54G"]["top_unmasked_examples"]
    mut_lbls = [e["mutation"] for e in ex]
    r0_v = [e["r0_in_WT"] for e in ex]
    r1_v = [e["r1_in_V54G_thermometer"] for e in ex]
    ddgf_v = [e["olson2014_ddg_fold_kcal_mol"] for e in ex]
    mx = np.arange(len(ex))
    ax.bar(mx - 0.17, r0_v, width=0.32, color=C_GRAY, label="Ratio $r_0$ in hyper-stable WT")
    ax.bar(mx + 0.17, r1_v, width=0.32, color=C_ORANGE, label="Ratio $r_1$ in V54G thermometer")
    for idx in range(len(ex)):
        ax.text(mx[idx], max(r0_v[idx], r1_v[idx]) + 0.04, f"$\\Delta\\Delta G_f$\n{ddgf_v[idx]:+.2f}", ha="center", fontsize=6.8)
    ax.set_xticks(mx)
    ax.set_xticklabels(mut_lbls)
    ax.set_ylim(0, 1.62)
    ax.set_ylabel("Relative binding fitness ratio ($r_0$ vs. $r_1$)")
    ax.set_title("Thm 8: Cryptic Folding in V54G")
    ax.legend(loc="upper right", frameon=True)

    # Panel C: Tsuboyama et al. Science 2023 Cell-Free Proteolysis dG Additivity
    ax = axes[2]
    panel_tag(ax, "C")
    t_metrics = [
        ("Additive\n$R^2$", tsu["r2_additive_dG_fold"], C_GREEN),
        ("Pearson\n$r$", tsu["pearson_r_additive_dG_fold"], C_BLUE),
        ("$|\\Delta\\Delta\\Delta G_f|$\n$<0.5$ kcal", tsu["fraction_abs_dddG_lt_0p5_kcal_mol"], C_SKY),
        ("$|\\Delta\\Delta\\Delta G_f|$\n$<0.25$ kcal", tsu["fraction_abs_dddG_lt_0p25_kcal_mol"], C_PURPLE),
    ]
    bx = np.arange(len(t_metrics))
    bars = ax.bar(bx, [m[1] for m in t_metrics], width=0.48, color=[m[2] for m in t_metrics])
    for bar in bars:
        yv = bar.get_height()
        ax.text(bar.get_x() + bar.get_width() / 2, yv + 0.025, f"{yv:.3f}", ha="center", fontsize=7.8)
    ax.text(
        1.5, 0.28,
        f"Median $|\\Delta\\Delta\\Delta G_{{\\mathrm{{fold}}}}| = {tsu['median_abs_dddG_fold_kcal_mol']:.3f}$ kcal/mol\n"
        f"across {tsu['n_unique_domain_pair_grids']} grids ($n=269,516$)",
        ha="center", fontsize=7.5,
        bbox=dict(boxstyle="round,pad=0.28", fc="#F7F7F7", ec="#CCCCCC"),
    )
    ax.set_xticks(bx)
    ax.set_xticklabels([m[0] for m in t_metrics])
    ax.set_ylim(0, 1.13)
    ax.set_ylabel("Proteolytic double-mutant metric")
    ax.set_title("Proteolysis Additivity ($n=269,516$)")

    save_all(fig, "F4_gb1_thermometer_holdout_and_proteolysis")


def make_f5(m3: dict) -> None:
    pairs = m3["paired_conformational_systems"]
    kras_res = m3["dms_domain_residue_maps"]["KRAS"]["residues"]
    pdz3_res = m3["dms_domain_residue_maps"]["PSD95_PDZ3"]["residues"]

    fig, axes = plt.subplots(1, 3, figsize=(14.6, 4.5))
    fig.subplots_adjust(wspace=0.36)

    # Panel A: 16-PDB Paired R<->T Conformational Audit
    ax = axes[0]
    panel_tag(ax, "A", x=-0.22, y=1.11)
    sys_lbls = [
        f"{p['system_id'].replace('_BETA','').replace('_','-')}\n({p['r_pdb_id']}/{p['t_pdb_id']})"
        for p in pairs
    ]
    core_v = [p["core_ca_rmsd_A"] for p in pairs]
    glob_v = [p["global_ca_rmsd_A"] for p in pairs]
    p90_v = [p["p90_delta_ca_A"] for p in pairs]
    yx = np.arange(len(pairs))
    ax.barh(yx - 0.22, core_v, height=0.22, color=C_GREEN, label="Immobile-core RMSD (Å)")
    ax.barh(yx, glob_v, height=0.22, color=C_BLUE, label="Global $\\mathrm{C}\\alpha$ RMSD (Å)")
    ax.barh(yx + 0.22, p90_v, height=0.22, color=C_ORANGE, label="90th-pct $\\Delta\\mathrm{C}\\alpha$ (Å)")
    ax.set_yticks(yx)
    ax.set_yticklabels(sys_lbls, fontsize=7.4)
    ax.set_xscale("symlog", linthresh=2.0)
    ax.set_xlim(0, 26)
    ax.set_xticks([0, 0.5, 1, 2, 5, 10, 20])
    ax.set_xticklabels(["0", "0.5", "1", "2", "5", "10", "20"])
    ax.set_xlabel("Conformational displacement (Å)")
    ax.set_title("16-PDB Paired $R\\leftrightarrow T$ Structural Audit")
    ax.legend(loc="lower right", frameon=True, fontsize=7.2)

    # Panel B: KRAS (6GOD GMPPNP vs 4OBE GDP) Per-Residue Core-Anchored Delta-Calpha Profile
    ax = axes[1]
    panel_tag(ax, "B")
    kp = [r["uniprot_pos"] for r in kras_res]
    kd = [r["delta_ca_RT_A"] for r in kras_res]
    ax.plot(kp, kd, color=C_BLUE, lw=1.7)
    ax.axvspan(30, 38, color=C_ORANGE, alpha=0.18, label="Switch I (res 30-38)")
    ax.axvspan(58, 72, color=C_GREEN, alpha=0.18, label="Switch II (res 58-72, peak E63)")
    ax.annotate(
        "E63 (5.27 Å)",
        xy=(63, 5.27), xytext=(88, 4.55),
        arrowprops=dict(arrowstyle="->", color=C_DARK, lw=0.9),
        fontsize=7.8, fontweight="bold",
    )
    ax.set_xlabel("KRAS UniProt P01116 residue position")
    ax.set_ylabel("Core-anchored $R\\leftrightarrow T$ $\\Delta\\mathrm{C}\\alpha$ (Å)")
    ax.set_title("KRAS Active (6GOD) vs. Inactive (4OBE)")
    ax.set_ylim(0, 6.0)
    ax.legend(loc="upper right", frameon=True)

    # Panel C: PSD95-PDZ3 (1BE9 CRIPT-bound vs 1BFE apo) Spatial Shells
    ax = axes[2]
    panel_tag(ax, "C")
    po = np.array([r["ortho_dist_A"] for r in pdz3_res])
    pd_ca = np.array([r["delta_ca_RT_A"] for r in pdz3_res])
    m_ortho = po < 5.0
    m_shell = (po >= 5.0) & (po <= 10.0)
    m_dist = po > 10.0
    ax.scatter(po[m_ortho], pd_ca[m_ortho], color=C_ORANGE, s=26, alpha=0.85, label="Orthosteric $<5$ Å")
    ax.scatter(po[m_shell], pd_ca[m_shell], color=C_GOLD, s=26, alpha=0.85, label="Proximal $5$–$10$ Å")
    ax.scatter(po[m_dist], pd_ca[m_dist], color=C_BLUE, s=26, alpha=0.85, label="Distal $>10$ Å")
    ax.axvline(10.0, color=C_DARK, ls="--", lw=0.9)
    ax.set_xlabel("Heavy-atom distance to CRIPT peptide in 1BE9 (Å)")
    ax.set_ylabel("Core-anchored bound vs. apo $\\Delta\\mathrm{C}\\alpha$ (Å)")
    ax.set_title("PSD95-PDZ3 (1BE9/1BFE) Spatial Shells")
    ax.legend(loc="upper right", frameon=True)

    save_all(fig, "F5_pdb16_paired_conformational_audit")


def make_f6(m5: dict) -> None:
    kt = m5["kras_6partner_distal_gt10A_tracks"]
    ft = m5["faure2022_domain_non_orthosteric_gt5A_tracks"]

    fig, axes = plt.subplots(1, 3, figsize=(14.8, 4.7))
    fig.subplots_adjust(wspace=0.35)

    # Panel A: Theorems 10 & 11 Mechanical Relay Paradox & Bottleneck Dominance Curves
    ax = axes[0]
    panel_tag(ax, "A")
    k_loc = np.logspace(-1.5, 1.5, 300)
    k_sw = 1.0
    e_trans = (k_loc * k_sw) / (k_loc + k_sw)
    comp_norm = (1.0 / k_loc) / (1.0 / k_loc[0])

    ax.semilogx(k_loc, e_trans, color=C_BLUE, lw=2.5, label="Transmitted strain $E_{\\mathrm{trans}}(k_{\\mathrm{local}})$")
    ax.semilogx(k_loc, 1.0 / (1.0 + k_loc), color=C_ORANGE, lw=2.3, ls="--", label="Normalized loop compliance $(1+k_{\\mathrm{local}})^{-1}$")
    ax.axvspan(0.03, 0.25, color=C_ORANGE, alpha=0.12)
    ax.axvspan(3.0, 31.6, color=C_BLUE, alpha=0.12)
    ax.text(0.08, 0.52, "Floppy loop:\nhigh $\\Delta\\mathrm{C}\\alpha$,\n$E_{\\mathrm{trans}}\\to 0$", fontsize=7.3, color=C_ORANGE, ha="center")
    ax.text(10.5, 0.52, "Buried strut:\nlow $\\Delta\\mathrm{C}\\alpha$,\nmax $E_{\\mathrm{trans}}$", fontsize=7.3, color=C_BLUE, ha="center")
    ax.set_xlabel("Local 3D packing stiffness $k_{\\mathrm{local}} / k_{\\mathrm{switch}}$")
    ax.set_ylabel("Normalized energy or compliance")
    ax.set_title("Thm 10: Stiffness-Excursion Paradox")
    ax.set_ylim(-0.03, 1.16)
    ax.legend(loc="upper center", frameon=True, framealpha=0.94)

    # Panel B: Zero-Fit Spearman rho across all 9 protein-partner tracks
    ax = axes[1]
    panel_tag(ax, "B", x=-0.20, y=1.11)
    track_names = [f"KRAS-{t['partner'].replace('DARPin ', '')}" for t in kt] + [
        t["domain"] for t in ft
    ]
    r_dca = [t["spearman_rho_static_delta_ca"] for t in kt] + [t["spearman_rho_static_delta_ca"] for t in ft]
    r_euc = [t["spearman_rho_euclidean_proximity"] for t in kt] + [t["spearman_rho_euclidean_proximity"] for t in ft]
    r_gef = [t["spearman_rho_laplacian_effective_conductance_6GOD"] for t in kt] + [
        t["spearman_rho_laplacian_effective_conductance"] for t in ft
    ]
    yx = np.arange(len(track_names))
    ax.barh(yx - 0.24, r_dca, height=0.23, color=C_GOLD, label="Static $\\Delta\\mathrm{C}\\alpha$ (9/9 < 0)")
    ax.barh(yx, r_euc, height=0.23, color=C_GRAY, label="Euclidean $-d_{\\mathrm{Euc}}$")
    ax.barh(yx + 0.24, r_gef, height=0.23, color=C_BLUE, label="Zero-fit Laplacian $G_{\\mathrm{eff}}$")
    ax.axvline(0.0, color=C_DARK, lw=0.9)
    ax.set_yticks(yx)
    ax.set_yticklabels(track_names, fontsize=7.5)
    ax.set_xlim(-0.52, 0.78)
    ax.set_ylim(-2.15, 8.65)
    ax.set_xlabel("Zero-refit Spearman $\\rho$ with distal $|\\Delta\\Delta G_{\\mathrm{bind}}|$")
    ax.set_title("9-Track Zero-Fit Allostery Prediction")
    ax.legend(loc="lower right", frameon=True, fontsize=7.0, framealpha=0.94)

    # Panel C: Top-25% Distal Hotspot AUROC & 200x Degree-Preserving Rewiring Z-Scores (Thm 11 Multi-Lobe vs Single-Core)
    ax = axes[2]
    panel_tag(ax, "C")
    au_dca = [t["hotspot_top25pct_auroc_static_dca"] for t in kt] + [t["hotspot_top25pct_auroc_static_dca"] for t in ft]
    au_euc = [t["hotspot_top25pct_auroc_euclidean"] for t in kt] + [t["hotspot_top25pct_auroc_euclidean"] for t in ft]
    au_gef = [t["hotspot_top25pct_auroc_laplacian_geff"] for t in kt] + [t["hotspot_top25pct_auroc_laplacian_geff"] for t in ft]

    grp_labels = [
        "KRAS 6-partner\nmean AUROC\n(two-lobe, 168 aa)",
        "Compact 3-domain\nmean AUROC\n(single-core, 55-84 aa)",
    ]
    gx = np.arange(2)
    w = 0.24
    m_dca = [float(np.mean(au_dca[:6])), float(np.mean(au_dca[6:]))]
    m_euc = [float(np.mean(au_euc[:6])), float(np.mean(au_euc[6:]))]
    m_gef = [float(np.mean(au_gef[:6])), float(np.mean(au_gef[6:]))]

    b1 = ax.bar(gx - w, m_dca, width=w, color=C_GOLD, label="Static $\\Delta\\mathrm{C}\\alpha$")
    b2 = ax.bar(gx, m_euc, width=w, color=C_GRAY, label="Euclidean $-d_{\\mathrm{Euc}}$")
    b3 = ax.bar(gx + w, m_gef, width=w, color=C_BLUE, label="Zero-fit Laplacian $G_{\\mathrm{eff}}$")
    ax.axhline(0.50, color=C_DARK, ls="--", lw=0.9)
    for bars in (b1, b2, b3):
        for bar in bars:
            yv = bar.get_height()
            ax.text(bar.get_x() + bar.get_width() / 2, yv + 0.018, f"{yv:.2f}", ha="center", fontsize=7.5)
    mean_z_kras = float(np.mean([t["degree_preserving_rewire_200x_z_score"] for t in kt]))
    ax.text(
        0.0, 0.14,
        f"200x Rewire Null:\nmean z = +{mean_z_kras:.2f}\n(6/6 p <= 0.05)",
        ha="center", fontsize=7.1,
        bbox=dict(boxstyle="round,pad=0.22", fc="white", ec=C_BLUE, lw=0.8),
    )
    ax.text(
        1.0, 0.14,
        "Node Null p <= 0.01\n(diameter < 3 hops:\nlocal k_tert regime)",
        ha="center", fontsize=7.1,
        bbox=dict(boxstyle="round,pad=0.22", fc="white", ec=C_GREEN, lw=0.8),
    )
    ax.set_xticks(gx)
    ax.set_xticklabels(grp_labels)
    ax.set_ylim(0.0, 1.05)
    ax.set_ylabel("Distal top-quartile allosteric hotspot AUROC")
    ax.set_title("Hotspot AUROC & Thm 11 Topology Regime")
    ax.legend(loc="upper right", frameon=True, fontsize=7.2)

    save_all(fig, "F6_contact_network_strain_allostery")


def main() -> None:
    configure_style()
    m2 = json.loads((RES_DIR / "module2_dms_allostery_deconvolution.json").read_text(encoding="utf-8"))
    m3 = json.loads((RES_DIR / "module3_pdb_audit.json").read_text(encoding="utf-8"))
    m5 = json.loads((RES_DIR / "module5_contact_network_strain_allostery.json").read_text(encoding="utf-8"))
    make_f1()
    make_f2(m2)
    make_f3(m2)
    make_f4(m2)
    make_f5(m3)
    make_f6(m5)
    print("[Module 4] Generated 6 publication figures (F1..F6) in PDF, SVG, and PNG formats.")


if __name__ == "__main__":
    main()
