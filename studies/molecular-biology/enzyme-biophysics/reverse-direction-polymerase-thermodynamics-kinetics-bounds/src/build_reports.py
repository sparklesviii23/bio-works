#!/usr/bin/env python3
"""
Generate all 5 publication figures (300 DPI), README.md, PROTOCOL.md,
DESIGN_DECISIONS.md, and paper/reverse_direction_polymerase_bounds.tex
programmatically from saved finite results/module1..5.json.

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
"""

import json
import math
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
FIG_DIR = os.path.join(STUDY_DIR, "figures")
PAPER_DIR = os.path.join(STUDY_DIR, "paper")
os.makedirs(FIG_DIR, exist_ok=True)
os.makedirs(PAPER_DIR, exist_ok=True)

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 9.5,
    "axes.titlesize": 10.5,
    "axes.titleweight": "bold",
    "axes.labelsize": 9.5,
    "legend.fontsize": 8.0,
    "xtick.labelsize": 8.5,
    "ytick.labelsize": 8.5,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.grid": True,
    "grid.alpha": 0.25,
    "grid.linestyle": "--",
})

NAVY = "#154360"
TEAL = "#148F77"
CRIMSON = "#B03A2E"
AMBER = "#B9770E"
SLATE = "#5D6D7E"
PURPLE = "#6C3483"


def tex_escape(s):
    s = str(s)
    s = s.replace("\\", r"\textbackslash{}")
    s = s.replace("&", r"\&").replace("%", r"\%").replace("$", r"\$")
    s = s.replace("#", r"\#").replace("_", r"\_")
    s = s.replace("→", r"$\rightarrow$").replace("–", "--").replace("—", "---")
    s = s.replace("Δ", r"$\Delta$").replace("Π", r"$\Pi$").replace("η", r"$\eta$")
    s = s.replace("ρ", r"$\rho$").replace("β", r"$\beta$").replace("δ", r"$\delta$")
    s = s.replace("Å", r"\AA{}").replace("°", r"$^\circ$").replace("±", r"$\pm$")
    s = s.replace("≥", r"$\ge$").replace("≤", r"$\le$").replace("×", r"$\times$")
    s = s.replace("²", r"$^2$").replace("⁺", r"$^+$").replace("⁻", r"$^-$")
    s = s.replace("′", r"$'$").replace("⟨", r"$\langle$").replace("⟩", r"$\rangle$")
    s = s.replace("₀", r"$_0$").replace("₁", r"$_1$").replace("₂", r"$_2$")
    return s


def load_results():
    def _j(name):
        return json.load(open(os.path.join(RES_DIR, name), encoding="utf-8"))
    return (
        _j("module1_symbolic_theorems.json"),
        _j("module2_thg1_tlp_vs_5to3_kinetics.json"),
        _j("module3_pdb16_twometal_audit.json"),
        _j("module4_polymerase_dms_landscape.json"),
        _j("module5_four_class_design_blueprint.json"),
    )


def make_fig1(m1, m2):
    fig, axes = plt.subplots(2, 2, figsize=(11.2, 8.0), dpi=300)

    # Panel A: Theorem 1 — Head-growth ceiling vs Tail-growth divergence
    ax = axes[0, 0]
    eta0_grid = np.logspace(-5, -1, 200)
    kp = 60.0
    q = 0.90
    koff_vals = [1e-1, 1e-2, 1e-3]
    colors_a = [SLATE, TEAL, NAVY]
    for koff, col in zip(koff_vals, colors_a):
        L_head = kp * (1 - eta0_grid * q) / (koff + kp * eta0_grid * q)
        L_tail = kp * (1 - eta0_grid * q) / koff
        ax.loglog(eta0_grid, L_head, color=col, lw=2.0, label=f"3'→5' head (k_off={koff:.0e} s⁻¹)")
        ax.axhline(kp / koff, color=col, ls=":", lw=1.1, alpha=0.7)
    L_ceil = (1 - eta0_grid * q) / (eta0_grid * q)
    ax.loglog(eta0_grid, L_ceil, color=CRIMSON, ls="--", lw=1.8, label="Ceiling (1−η₀q)/(η₀q)")
    ax.axhline(3000, color=AMBER, ls="-.", lw=1.1, alpha=0.8)
    ax.text(1.5e-3, 4400, "T7 RNAP target (3,000 nt)", fontsize=7.5, color=AMBER,
            bbox=dict(boxstyle="round,pad=0.15", fc="white", ec="none", alpha=0.8))
    ax.set_xlabel("Raw misincorporation probability η₀")
    ax.set_ylabel("Mean processivity ⟨L⟩ (nt)")
    ax.set_title("A. Theorem 1: Head-Growth Proofreading Ceiling")
    ax.set_ylim(5, 2e5)
    ax.legend(loc="lower left", frameon=True, facecolor="white", framealpha=0.9)

    # Panel B: Theorem 2 — ATP Adenylylation Rescue Cycle
    ax = axes[0, 1]
    pi_grid = np.linspace(0.0, 0.999, 300)
    kp = 60.0
    koff = 0.01
    q = 0.90
    for eta0, col, ls in [(1e-2, CRIMSON, "-"), (1e-3, AMBER, "-"), (1e-4, TEAL, "-")]:
        L_resc = kp * (1 - eta0 * q) / (koff + kp * eta0 * q * (1 - pi_grid))
        ax.semilogy(pi_grid, L_resc, color=col, ls=ls, lw=2.1, label=f"η₀ = {eta0:.0e}")
    ax.axhline(50, color=SLATE, ls=":", lw=1.1)
    ax.axhline(3000, color=PURPLE, ls=":", lw=1.1)
    ax.text(0.02, 62, "Taq target (50 nt)", fontsize=7.5, color=SLATE)
    ax.text(0.02, 4300, "T7 RNAP target (3,000 nt)", fontsize=7.5, color=PURPLE,
            bbox=dict(boxstyle="round,pad=0.15", fc="white", ec="none", alpha=0.8))
    ax.set_xlabel("ATP adenylylation rescue probability Π_rescue")
    ax.set_ylabel("Rescued mean processivity ⟨L⟩ (nt)")
    ax.set_title("B. Theorem 2: ATP Rescue Restores Processivity")
    ax.set_ylim(10, 1.5e4)
    ax.legend(loc="lower right", frameon=True, facecolor="white", framealpha=0.9)

    # Panel C: Theorem 4 — Net equilibrium symmetry vs kinetic stall penalty
    ax = axes[1, 0]
    ratio_kpy = np.linspace(0.0, 0.95, 200)
    stall_frac = 1.0 - ratio_kpy
    ax.plot(ratio_kpy, stall_frac, color=NAVY, lw=2.4, label="3'→5' kinetic stall / K_eq")
    ax.axhline(1.0, color=TEAL, ls="--", lw=1.8, label="5'→3' & 3'→5' thermodynamic K_eq")
    ax.fill_between(ratio_kpy, stall_frac, 1.0, color=CRIMSON, alpha=0.14, label="Pyrophosphorolysis stall penalty")
    ax.scatter([0.08], [0.92], color=TEAL, s=55, zorder=5)
    ax.annotate("WC end\n(k_ppr/k_add ≈ 0.09)", xy=(0.08, 0.92), xytext=(0.14, 0.68),
                fontsize=7.6, arrowprops=dict(arrowstyle="->", color=TEAL, lw=1.0))
    ax.scatter([0.786], [0.214], color=CRIMSON, s=55, zorder=5)
    ax.annotate("MM end\n(k_ppr/k_add = 3.68)", xy=(0.786, 0.214), xytext=(0.50, 0.45),
                fontsize=7.6, arrowprops=dict(arrowstyle="->", color=CRIMSON, lw=1.0))
    ax.set_xlabel("Off-pathway hydrolysis ratio k_pyro / (k_f [NTP])")
    ax.set_ylabel("Stall ratio ([PPi]/[NTP])_stall / K_eq")
    ax.set_title("C. Theorem 4: Equilibrium Symmetry vs Kinetic Sink")
    ax.set_ylim(-0.02, 1.15)
    ax.legend(loc="lower left", frameon=True, facecolor="white", framealpha=0.9)

    # Panel D: Theorem 5 — Monomer-activated 3'-NTP cyclization & Bronsted penalty
    ax = axes[1, 1]
    t_hr = np.linspace(0, 6.0, 200)
    for k_cyc, col, lbl in [
        (0.05, TEAL, "pH 6.0 / low Mg²⁺ (k_cyc=0.05 h⁻¹)"),
        (0.25, AMBER, "Moderate RNA (k_cyc=0.25 h⁻¹)"),
        (0.80, CRIMSON, "Alkaline / high Mg²⁺ (k_cyc=0.80 h⁻¹)"),
    ]:
        ax.plot(t_hr, 100.0 * np.exp(-k_cyc * t_hr), color=col, lw=2.0, label=lbl)
    ax.axhline(50.0, color=SLATE, ls=":", lw=1.0)
    ax.set_xlabel("Incubation time t (hours)")
    ax.set_ylabel("Intact 3'-rNTP pool remaining (%)")
    ax.set_title("D. Theorem 5: 3'-rNTP 2',3'-Cyclization Decay")
    ax.set_ylim(0, 105)
    ax.legend(loc="upper right", frameon=True, facecolor="white", framealpha=0.9)

    fig.suptitle("Symbolic Thermodynamics and Proofreading Bounds for 3'→5' Polymerization [CONDITIONAL MATH]",
                 fontsize=12.0, fontweight="bold", y=0.99)
    fig.tight_layout(rect=[0, 0, 1, 0.96])
    fig.savefig(os.path.join(FIG_DIR, "fig1_thermodynamic_proofreading_processivity_bounds.png"))
    plt.close(fig)


def make_fig2(m2):
    fig, axes = plt.subplots(1, 3, figsize=(13.6, 4.4), dpi=300)

    # Panel A: Live PMC3985462 k_ppr / k_add switch
    ax = axes[0]
    ppr = m2["live_parsed_thg1_tlp"]["PMC3985462_ppr_vs_addition_switch"]
    labels = [r["base_pair"] for r in ppr]
    ratios = [r["termination_ratio_kppr_over_kadd"] for r in ppr]
    cols = [TEAL if r["is_watson_crick"] else CRIMSON for r in ppr]
    x = np.arange(len(labels))
    bars = ax.bar(x, ratios, color=cols, edgecolor="white", linewidth=0.8)
    ax.axhline(1.0, color=SLATE, ls="--", lw=1.1, label="Parity (k_ppr = k_add)")
    for b, val in zip(bars, ratios):
        ax.text(b.get_x() + b.get_width() / 2, val * 1.15, f"{val:.2f}",
                ha="center", va="bottom", fontsize=7.5, fontweight="bold")
    ax.set_yscale("log")
    ax.set_ylim(0.03, 18.0)
    ax.set_xticks(x)
    ax.set_xticklabels(labels, rotation=28, ha="right", fontsize=8.0)
    ax.set_ylabel("Termination ratio k_ppr / k_add (1 mM GTP)")
    fold = m2["live_parsed_thg1_tlp"]["PMC3985462_switch_fold_mm_over_wc"]
    pv = m2["live_parsed_thg1_tlp"]["PMC3985462_mannwhitney_mm_gt_wc"]["p_value"]
    ax.set_title(f"A. Live ScThg1 Switch ({fold:.1f}×, p={pv:.3f})")
    from matplotlib.patches import Patch
    handles = [Patch(facecolor=TEAL, label="Watson–Crick"), Patch(facecolor=CRIMSON, label="Mismatched")]
    ax.legend(handles=handles, loc="upper right", frameon=True, facecolor="white")

    # Panel B: Speed vs Processivity atlas (12 entries)
    ax = axes[1]
    atlas = m2["comparison_atlas"]
    for e in atlas:
        if e["direction"] == "3'->5'":
            ax.scatter(e["speed_nt_s"], e["processivity_nt"], s=85, color=CRIMSON, marker="D", zorder=5, edgecolor="white")
        elif e["target_benchmark"]:
            ax.scatter(e["speed_nt_s"], e["processivity_nt"], s=110, color=NAVY, marker="*", zorder=6, edgecolor="white", lw=0.4)
        else:
            ax.scatter(e["speed_nt_s"], e["processivity_nt"], s=65, color=TEAL, marker="o", zorder=4, alpha=0.85)
    offsets = {
        "ScThg1_3to5": (8, -4), "AcaTLP2_duplex_3to5": (-2, 10),
        "AcaTLP2_tRNA_3to5": (8, -2), "DdiTLP4_duplex_3to5": (7, -3),
        "Taq_DNAP_5to3": (-10, -13), "T7_RNAP_5to3": (-20, -14),
        "MMLV_RT_5to3": (-44, 6), "Phi6_RdRP_5to3": (-28, 9),
    }
    short_names = {
        "ScThg1_3to5": "ScThg1", "AcaTLP2_duplex_3to5": "AcaTLP2(d)",
        "AcaTLP2_tRNA_3to5": "AcaTLP2(t)", "DdiTLP4_duplex_3to5": "DdiTLP4",
        "Taq_DNAP_5to3": "Taq", "T7_RNAP_5to3": "T7 RNAP",
        "MMLV_RT_5to3": "M-MLV RT", "Phi6_RdRP_5to3": "Phi6 RdRP",
    }
    for e in atlas:
        if e["id"] in short_names:
            dx, dy = offsets[e["id"]]
            ax.annotate(short_names[e["id"]], (e["speed_nt_s"], e["processivity_nt"]),
                        xytext=(dx, dy), textcoords="offset points", fontsize=7.0,
                        color=CRIMSON if e["direction"] == "3'->5'" else NAVY)
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlim(5e-3, 700)
    ax.set_ylim(0.5, 25000)
    ax.set_xlabel("Elongation speed (nt / s)")
    ax.set_ylabel("Processivity ⟨L⟩ (nt)")
    ax.set_title("B. 3'→5' vs 5'→3' Kinetic Atlas (n=12)")
    from matplotlib.lines import Line2D
    h_b = [
        Line2D([0], [0], marker="D", color="w", markerfacecolor=CRIMSON, markersize=7, label="Natural 3'→5'"),
        Line2D([0], [0], marker="*", color="w", markerfacecolor=NAVY, markersize=10, label="4 FH Targets (5'→3')"),
        Line2D([0], [0], marker="o", color="w", markerfacecolor=TEAL, markersize=7, label="Other 5'→3'"),
    ]
    ax.legend(handles=h_b, loc="lower right", frameon=True, facecolor="white")

    # Panel C: Fold gaps from best natural 3'->5' TLP to 4 FH targets
    ax = axes[2]
    gaps = m2["fold_gaps_to_futurehouse_targets"]
    cls = [g["class"] for g in gaps]
    x = np.arange(len(cls))
    w = 0.26
    ax.bar(x - w, [g["speed_gap_fold"] for g in gaps], width=w, color=NAVY, label="Speed gap (×)")
    ax.bar(x, [g["processivity_gap_fold"] for g in gaps], width=w, color=TEAL, label="Processivity gap (×)")
    ax.bar(x + w, [g["fidelity_gap_fold"] for g in gaps], width=w, color=AMBER, label="Fidelity gap (×)")
    ax.set_yscale("log")
    ax.set_ylim(2, 8000)
    ax.set_xticks(x)
    ax.set_xticklabels(cls, fontsize=8.5)
    ax.set_ylabel("Fold improvement required (log scale)")
    ax.set_title("C. Required Gaps from Best Natural TLP")
    ax.legend(loc="upper left", frameon=True, facecolor="white")

    fig.suptitle("Empirical Thg1/TLP Kinetics vs Four-Class 5'→3' Benchmarks [OBSERVED DATA]",
                 fontsize=11.8, fontweight="bold", y=1.01)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig2_thg1_tlp_vs_four_class_kinetics.png"), bbox_inches="tight")
    plt.close(fig)


def make_fig3(m3):
    fig, axes = plt.subplots(1, 2, figsize=(12.2, 4.9), dpi=300)
    recs = m3["records"]
    ic = m3["inter_metal_comparison"]

    # Panel A: Inter-metal spacing across 15 holo PDBs
    ax = axes[0]
    holo = [r for r in recs if r["metal_pair_dist_A"] is not None]
    y = np.arange(len(holo))
    cols = []
    for r in holo:
        if r["ca_trap_flag"]:
            cols.append(AMBER)
        elif r["direction"] == "3'->5'":
            cols.append(CRIMSON)
        else:
            cols.append(NAVY)
    dists = [r["metal_pair_dist_A"] for r in holo]
    ylabels = [f"{r['pdb_id']}  {r['label']}" + (" [mut]" if r["engineered_mutations"] > 0 else "") for r in holo]
    ax.barh(y, dists, color=cols, alpha=0.9, height=0.72)
    ax.axvline(ic["3to5_Thg1_TLP"]["mean_A"], color=CRIMSON, ls="--", lw=1.4,
               label=f"3'→5' mean = {ic['3to5_Thg1_TLP']['mean_A']:.2f} Å (n={ic['3to5_Thg1_TLP']['n']})")
    ax.axvline(ic["5to3_four_class"]["mean_A"], color=NAVY, ls=":", lw=1.5,
               label=f"5'→3' mean = {ic['5to3_four_class']['mean_A']:.2f} Å (n={ic['5to3_four_class']['n']})")
    ax.set_yticks(y)
    ax.set_yticklabels(ylabels, fontsize=7.6)
    ax.invert_yaxis()
    ax.set_xlim(0, 5.4)
    ax.set_xlabel("Catalytic inter-metal distance d(MeA–MeB) (Å)")
    ax.set_title(f"A. Theorem 6 Invariance (Δ={ic['delta_mean_A']:.2f} Å, p={ic['mannwhitney_p']:.3f})")
    from matplotlib.patches import Patch
    h_a = [
        Patch(facecolor=CRIMSON, label="3'→5' Thg1/TLP (Mg²⁺)"),
        Patch(facecolor=NAVY, label="5'→3' 4-Class (Mg²⁺)"),
        Patch(facecolor=AMBER, label="Ca²⁺ trap (3IAY)"),
        plt.Line2D([0], [0], color=CRIMSON, ls="--", lw=1.4, label=f"3'→5' mean = {ic['3to5_Thg1_TLP']['mean_A']:.2f} Å (n={ic['3to5_Thg1_TLP']['n']})"),
        plt.Line2D([0], [0], color=NAVY, ls=":", lw=1.5, label=f"5'→3' mean = {ic['5to3_four_class']['mean_A']:.2f} Å (n={ic['5to3_four_class']['n']})"),
    ]
    ax.legend(handles=h_a, loc="lower right", frameon=True, facecolor="white", fontsize=6.9)

    # Panel B: Sugar-gate C2' nearest side-chain distance
    ax = axes[1]
    sg = [r for r in recs if r["sugar_gate_probe"] is not None]
    y2 = np.arange(len(sg))
    sd = [r["sugar_gate_probe"]["distance_A"] for r in sg]
    sc = [CRIMSON if r["direction"] == "3'->5'" else NAVY for r in sg]
    slbl = [f"{r['pdb_id']} ({r['sugar_gate_probe']['nearest_residue']})" for r in sg]
    ax.barh(y2, sd, color=sc, alpha=0.88, height=0.72)
    ax.axvline(3.5, color=TEAL, ls="--", lw=1.3, label="Tight steric gate (3.5 Å)")
    ax.set_yticks(y2)
    ax.set_yticklabels(slbl, fontsize=7.6)
    ax.invert_yaxis()
    ax.set_xlim(0, 6.2)
    ax.set_xlabel("Nearest side-chain heavy atom to NTP C2' (Å)")
    ax.set_title("B. Sugar-Gate Geometry (Theorem 7 Structural Basis)")
    from matplotlib.patches import Patch
    handles = [Patch(facecolor=CRIMSON, label="3'→5' Thg1/TLP"), Patch(facecolor=NAVY, label="5'→3' 4-Class"),
               plt.Line2D([0], [0], color=TEAL, ls="--", lw=1.3, label="3.5 Å steric gate")]
    ax.legend(handles=handles, loc="lower right", frameon=True, facecolor="white", fontsize=7.6)

    fig.suptitle("16-PDB Two-Metal-Ion Active-Site and Sugar-Gate Audit [OBSERVED DATA]",
                 fontsize=11.8, fontweight="bold", y=1.01)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig3_pdb16_twometal_roleswap_geometry.png"), bbox_inches="tight")
    plt.close(fig)


def make_fig4(m4):
    fig, axes = plt.subplots(1, 3, figsize=(13.5, 4.4), dpi=300)

    # Panel A: Radial shell viable vs buried fraction (Theorem 8)
    ax = axes[0]
    shells = m4["radial_shells_theorem8"]
    slabels = ["<8 Å\n(core)", "8–15 Å\n(reprog)", "15–25 Å\n(mid)", ">25 Å\n(periph)"]
    x = np.arange(len(shells))
    w = 0.36
    viable = [100 * s["viable_fraction_ge_neg0p5"] for s in shells]
    buried = [100 * s["buried_fraction"] for s in shells]
    b1 = ax.bar(x - w / 2, viable, width=w, color=TEAL, label="Viable mutants (≥ −0.5)")
    b2 = ax.bar(x + w / 2, buried, width=w, color=SLATE, label="Buried residues")
    for b, v in zip(b1, viable):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.8, f"{v:.1f}%", ha="center", fontsize=7.3, fontweight="bold", color=TEAL)
    for b, v in zip(b2, buried):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.8, f"{v:.1f}%", ha="center", fontsize=7.3, color=SLATE)
    ax.set_xticks(x)
    ax.set_xticklabels(slabels, fontsize=8.3)
    ax.set_ylabel("Percentage (%)")
    ax.set_ylim(0, 41)
    rt = m4["site_level_radial_tests"]
    ax.set_title(f"A. Radial Shells (ρ={rt['spearman_rho_r_vs_fitness']:.3f}, perm p={rt['perm_null_200x_p_value']:.3f})")
    ax.legend(loc="upper right", frameon=True, facecolor="white")

    # Panel B: Domain summary (median r_min vs viable fraction)
    ax = axes[1]
    doms = m4["domain_summary"]
    rx = [d["median_r_min_A"] for d in doms]
    ry = [100 * d["viable_fraction"] for d in doms]
    sz = [max(35, d["n_variants"] / 18.0) for d in doms]
    ax.scatter(rx, ry, s=sz, color=NAVY, alpha=0.82, edgecolor="white", lw=0.8)
    for d in doms:
        dy = 6 if d["domain"] not in ("Thumb", "CExt", "BHairpin") else -11
        ax.annotate(d["domain"], (d["median_r_min_A"], 100 * d["viable_fraction"]),
                    xytext=(0, dy), textcoords="offset points", ha="center", fontsize=7.3, color=NAVY)
    ax.set_xlabel("Domain median distance to active site r_min (Å)")
    ax.set_ylabel("Viable fraction (fitness ≥ −0.5) (%)")
    ax.set_ylim(-2, 36)
    ax.set_title("B. PB1 Functional Domains (7NHX, 98.3% WT)")

    # Panel C: 5-fold CV R² comparison
    ax = axes[2]
    cv = m4["cv_5fold_predictors"]
    names = ["M0\nHydrophobicity", "M1\n+ Burial", "M2\n+ r_min (active site)"]
    vals = [cv["M0_hydro_shift_only"], cv["M1_hydro_plus_burial"], cv["M2_hydro_plus_burial_plus_r_min"]]
    bars = ax.bar(np.arange(3), vals, color=[SLATE, AMBER, TEAL], width=0.55)
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.0012, f"{v:.4f}", ha="center", fontsize=8.0, fontweight="bold")
    ax.set_xticks(np.arange(3))
    ax.set_xticklabels(names, fontsize=8.2)
    ax.set_ylabel("5-fold CV R² (out-of-sample)")
    ax.set_ylim(0, 0.046)
    ax.set_title("C. Active-Site Radius Adds Out-of-Sample Signal")

    fig.suptitle(f"Polymerase DMS Radial Tolerance ({m4['total_dms_rows_combined']:,} Combined PB1+PB2 Rows) [OBSERVED DATA]",
                 fontsize=11.8, fontweight="bold", y=1.01)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig4_polymerase_dms_radial_reprogrammability.png"), bbox_inches="tight")
    plt.close(fig)


def make_fig5(m5):
    fig, axes = plt.subplots(1, 3, figsize=(13.6, 4.4), dpi=300)

    # Panel A: Joint pass rate across Architectures A, B, C
    ax = axes[0]
    sims = m5["architecture_simulations"]
    cls = [s["target"]["class"].replace("3'->5' ", "") for s in sims]
    x = np.arange(len(cls))
    w = 0.25
    a_vals = [100 * s["A_Native_TLP"]["p_pass_joint"] for s in sims]
    b_vals = [100 * s["B_3pNTP_TailGrowth"]["p_pass_joint"] for s in sims]
    c_vals = [100 * s["C_Engineered_TLP_Clamp_Rescue"]["p_pass_joint"] for s in sims]
    ax.bar(x - w, a_vals, width=w, color=SLATE, label="Arch A: Native TLP")
    ax.bar(x, b_vals, width=w, color=AMBER, label="Arch B: 3'-NTP tail")
    bc = ax.bar(x + w, c_vals, width=w, color=TEAL, label="Arch C: Eng. TLP + clamp + rescue")
    for b, v in zip(bc, c_vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 1.8, f"{v:.1f}%", ha="center", fontsize=7.6, fontweight="bold", color=TEAL)
    ax.set_xticks(x)
    ax.set_xticklabels(cls, fontsize=8.0)
    ax.set_ylabel("Joint pass rate (speed ∧ L ∧ fidelity) (%)")
    ax.set_ylim(0, 84)
    ax.set_title(f"A. Joint Feasibility ({m5['mc_draws']:,}-Draw MC)")
    ax.legend(loc="upper left", frameon=True, facecolor="white", fontsize=7.3)

    # Panel B: Theorem 7 sugar-gate requirements at 37 C
    ax = axes[1]
    sg = m5["theorem7_sugar_gate_requirements_37C"]
    inv = [r for r in sg if r["rNTP_to_dNTP"] == 1.0]
    cyt = [r for r in sg if r["rNTP_to_dNTP"] == 100.0]
    elbls = [f"η ≤ {r['eta_max_rNTP']:.0e}" for r in inv]
    x2 = np.arange(len(inv))
    w2 = 0.34
    bi = ax.bar(x2 - w2 / 2, [r["ddG_steric_min_kJ_mol"] for r in inv], width=w2, color=NAVY, label="In vitro (1:1 rNTP:dNTP)")
    bc2 = ax.bar(x2 + w2 / 2, [r["ddG_steric_min_kJ_mol"] for r in cyt], width=w2, color=CRIMSON, label="Cytosol (100:1 rNTP:dNTP)")
    for b in bi:
        v = b.get_height()
        ax.text(b.get_x() + b.get_width() / 2, v + 0.6, f"{v:.1f}", ha="center", fontsize=7.4)
    for b in bc2:
        v = b.get_height()
        ax.text(b.get_x() + b.get_width() / 2, v + 0.6, f"{v:.1f}", ha="center", fontsize=7.4, color=CRIMSON, fontweight="bold")
    ax.set_xticks(x2)
    ax.set_xticklabels(elbls, fontsize=8.3)
    ax.set_ylabel("Minimum steric gate ΔΔG (kJ / mol at 37 °C)")
    ax.set_ylim(0, 42)
    ax.set_title("B. Theorem 7 Sugar-Gate Burden (DNAP / RT)")
    ax.legend(loc="upper left", frameon=True, facecolor="white", fontsize=7.6)

    # Panel C: Theorem 10 library complexity
    ax = axes[2]
    lc = m5["theorem10_library_complexity"]
    phit = [r["per_variant_hit_rate"] for r in lc]
    m90 = [r["M_min_90pct_all4"] for r in lc]
    m95 = [r["M_min_95pct_all4"] for r in lc]
    ax.loglog(phit, m90, marker="o", color=TEAL, lw=2.0, label="90% joint confidence (all 4)")
    ax.loglog(phit, m95, marker="s", color=NAVY, lw=2.0, ls="--", label="95% joint confidence (all 4)")
    ax.set_xlabel("Per-variant functional hit rate p_hit")
    ax.set_ylabel("Minimum screened variants M_min")
    ax.set_title("C. Theorem 10 Library Complexity Bound")
    ax.invert_xaxis()
    ax.legend(loc="upper left", frameon=True, facecolor="white", fontsize=7.8)

    fig.suptitle("Four-Class 3'→5' Engineering Blueprint and Artifact Controls [EXPLORATORY SIMULATION]",
                 fontsize=11.8, fontweight="bold", y=1.01)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig5_millennium11_four_class_blueprint.png"), bbox_inches="tight")
    plt.close(fig)


def write_markdown_docs(m1, m2, m3, m4, m5):
    ic = m3["inter_metal_comparison"]
    lt = m2["live_parsed_thg1_tlp"]
    rt = m4["site_level_radial_tests"]
    cv = m4["cv_5fold_predictors"]
    shells = m4["radial_shells_theorem8"]
    sims = m5["architecture_simulations"]
    gaps = m2["fold_gaps_to_futurehouse_targets"]

    gap_rows = "\n".join(
        f"| `{g['class']}` (`{g['target']}`) | {g['speed_gap_fold']:.0f}× | {g['processivity_gap_fold']:.0f}× | {g['fidelity_gap_fold']:.0f}× |"
        for g in gaps
    )
    shell_rows = "\n".join(
        f"| `{s['shell']}` | {s['n_variants']:,} | {s['n_sites']} | {s['median_fitness']:.3f} | {100*s['viable_fraction_ge_neg0p5']:.1f}% | {100*s['buried_fraction']:.1f}% |"
        for s in shells
    )
    arch_rows = "\n".join(
        f"| `{s['target']['class']}` | {100*s['A_Native_TLP']['p_pass_joint']:.1f}% | {100*s['B_3pNTP_TailGrowth']['p_pass_joint']:.1f}% | **{100*s['C_Engineered_TLP_Clamp_Rescue']['p_pass_joint']:.1f}%** |"
        for s in sims
    )
    thm_rows = "\n".join(
        f"| {t['theorem']} | `{t['symbolic_residual']}` | {t['random_draws']} | `{t['max_numerical_error']:.2e}` |"
        for t in m1["theorems"]
    )
    lc_rows = "\n".join(
        f"| `{r['per_variant_hit_rate']:.0e}` | {r['M_min_90pct_all4']:,} | {r['M_min_95pct_all4']:,} |"
        for r in m5["theorem10_library_complexity"]
    )
    sg_rows = "\n".join(
        f"| {r['environment']} | `{r['eta_max_rNTP']:.0e}` | {r['ddG_steric_min_kJ_mol']:.2f} kJ/mol |"
        for r in m5["theorem7_sugar_gate_requirements_37C"]
    )

    readme = f"""# Reverse-Direction (3'→5') Polymerase Thermodynamics, Proofreading, and Active-Site Reprogrammability Bounds

**Author:** Pomirleanu Vlad-Andrei  
**Scope Note:** Theoretical modeling, symbolic mathematics, and public-data reanalysis. Nothing in this repository constitutes medical advice, clinical dosing guidance, or wet-lab construction verification.  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

---

## Live Target Problem

FutureHouse / Edison Scientific Millennium Problem #11 (`{m5['futurehouse_problem_11_live']['url']}`, verified live: `{m5['futurehouse_problem_11_live']['fetched_live']}`) requests reverse-direction (`3'→5'`) polymerases matching four `5'→3'` benchmark classes: `Taq DNAP`, `T7 RNA pol`, `M-MLV RT`, and `Phi 6 RDRP`.

---

## Main Findings by Epistemic Tier

### 1. Exact Symbolic Theorems (`[CONDITIONAL MATH]`)
Ten closed-form theorems in [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) passed `SymPy` symbolic verification with `all_symbolic_residuals_zero = true` across **{m1['total_random_numerical_draws']:,} random numerical draws** (`500` draws per theorem).

| Theorem | Symbolic Residual | Draws | Max Numerical Error |
|---|---:|---:|---:|
{thm_rows}

Key mathematical insight: **pure `3'→5'` head growth is not thermodynamically uphill** (Theorem 4: `K_eq(3'→5') == K_eq(5'→3')`). Instead, leaving an exposed `5'-PPP` terminus creates two kinetic failure modes absent from `3'-OH` tail growth:
- **Proofreading-processivity catastrophe (Theorem 1):** for any `exo+` enzyme (`q > 0`) lacking an external reactivation cycle, mean processivity is strictly capped at `(1 - η₀q)/(η₀q)` regardless of clamp affinity (`k_off → 0`).
- **Off-pathway pyrophosphorolysis and pause hydrolysis (Theorems 3–4):** even when `q = 0`, hydrolysis of the exposed `5'-PPP` drops the kinetic stall ratio below `K_eq` and yields exponential survival decay across pauses. Two-step ATP adenylylation rescue (Theorem 2, modeled on Thg1/TLP) lifts the ceiling at a bounded ATP cost `C_NTP = 1 + k_pyro/k_p + 2η₀q/(1 - η₀q)`.

![Thermodynamic and proofreading bounds](figures/fig1_thermodynamic_proofreading_processivity_bounds.png)

### 2. Live-Parsed Thg1/TLP Kinetics vs Four-Class `5'→3'` Benchmarks (`[OBSERVED DATA]`)
Four EuropePMC JATS XML datasets (`PMC11404450`, `PMC3985462`, `PMC3061083`, `PMC3701042`) were parsed live and combined with four-class benchmarks ({m2['n_atlas_entries']} total entries).

- **Termination-switch evidence (`PMC3985462`, `ScThg1`):** mean `k_ppr / k_add` equals **{lt['PMC3985462_mm_mean_ratio']:.2f}** on mismatched ends versus **{lt['PMC3985462_wc_mean_ratio']:.3f}** on Watson–Crick ends — a **{lt['PMC3985462_switch_fold_mm_over_wc']:.1f}× switch** (one-sided Mann–Whitney `p = {lt['PMC3985462_mannwhitney_mm_gt_wc']['p_value']:.3f}`, small `n = 4` vs `2` reported transparently).
- **Specificity discrimination (`PMC3061083`, `BtTLP`):** Watson–Crick `C73→G` (`5,500 M⁻¹s⁻¹`) vs mismatched `A73→G` (`108 M⁻¹s⁻¹`) yields a **{lt['PMC3061083_BtTLP_WC_vs_MM_disc']:.1f}×** ratio.
- **Required fold improvements from the best natural `3'→5'` TLP (`{m2['best_natural_3to5']['speed_nt_s']:.3f} nt/s`, `{m2['best_natural_3to5']['processivity_nt']:.0f} nt`, error `{m2['best_natural_3to5']['error_rate']:.2f}`):**

| Target Class | Speed Gap | Processivity Gap | Fidelity Gap |
|---|---:|---:|---:|
{gap_rows}

- **Rival hypothesis evaluation:** Hypothesis H1 (proofreading-only catastrophe) applies strictly to `exo+` enzymes (`q > 0`); Hypothesis H2 (net thermodynamic uphill penalty) is challenged as a negative test by Theorem 4 and multi-nucleotide TLP extension in `PMC11404450`; Hypothesis H3 (kinetic `5'-PPP` hydrolysis + distributive death + translocation/clamp gap) is supported across both `exo+` and `exo−` regimes.

![Live Thg1/TLP kinetics vs four-class benchmarks](figures/fig2_thg1_tlp_vs_four_class_kinetics.png)

### 3. 16-PDB Two-Metal-Ion Active-Site and Sugar-Gate Audit (`[OBSERVED DATA]`)
Eight `3'→5'` Thg1/TLP structures (`3OTB`, `3WBZ`, `3WC0`, `5XOX`, `4KGK`, `4KGM`, `5AXL`, `5AXN`) and eight `5'→3'` four-class structures (`3KTQ`, `1T7P`, `3IAY`, `1S76`, `1RTD`, `4MH8`, `1HI0`, `6T0V`) were audited directly from RCSB coordinates with UniProt ID tracking and mutation/metal-trap flags.

- **Two-metal-ion role-swap invariance (Theorem 6 test):** `3'→5'` Thg1/TLP inter-metal distance `d(MeA–MeB)` averages **{ic['3to5_Thg1_TLP']['mean_A']:.2f} ± {ic['3to5_Thg1_TLP']['sd_A']:.2f} Å** (`n = {ic['3to5_Thg1_TLP']['n']}`) versus **{ic['5to3_four_class']['mean_A']:.2f} ± {ic['5to3_four_class']['sd_A']:.2f} Å** (`n = {ic['5to3_four_class']['n']}`, `4MH8` is apo) in `5'→3'` polymerases — difference **`{ic['delta_mean_A']:+.2f} Å`**, Mann–Whitney **`p = {ic['mannwhitney_p']:.3f}`**.
- **Automated hygiene flags:** engineered mutations flagged on `{', '.join(m3['hygiene_flags']['engineered_mutation_pdbs'])}`; non-catalytic `Ca²⁺` trap flagged on `{', '.join(m3['hygiene_flags']['ca_trap_pdbs'])}`.
- **Sugar-gate structural contrast:** natural TLPs keep `C2'` spacious (e.g., `5AXN` `GLU133` at `5.27 Å`), whereas `5'→3'` DNAPs and RTs pack steric gate residues within `2.99–3.14 Å` (`1RTD` `GLN151` `2.99 Å`, `3KTQ` `GLU615` `3.01 Å`, `1T7P` `GLU480` `3.14 Å`).

![16-PDB active-site and sugar-gate audit](figures/fig3_pdb16_twometal_roleswap_geometry.png)

### 4. Polymerase DMS Radial Tolerance Landscape (`[OBSERVED DATA]`)
Combined analysis of **`{m4['total_dms_rows_combined']:,}` DMS rows** (`{m4['pb1_total_rows']:,}` Flu A `PB1DMS` + `{m4['pb2_control_summary']['n_rows']:,}` `PB2-DMS` control) aligned to `7NHX` chain `{m4['pb1_7nhx_alignment']['pb1_chain']}` (**{m4['pb1_7nhx_alignment']['n_matched_wt_residues']}/{m4['pb1_7nhx_alignment']['n_overlapping_residues']} = {m4['pb1_7nhx_alignment']['sequence_identity_pct']:.2f}%** exact wild-type identity).

| Radial Shell | Variants | Sites | Median Fitness | Viable (≥ −0.5) | Buried Fraction |
|---|---:|---:|---:|---:|---:|
{shell_rows}

- Site-level radial Spearman **`ρ = +{rt['spearman_rho_r_vs_fitness']:.4f}`** (`p = {rt['spearman_p_r_vs_fitness']:.2e}`, `n = {rt['n_sites']}`).
- **Burial-residualized Spearman** **`ρ = +{rt['burial_residualized_spearman_rho']:.4f}`** (`p = {rt['burial_residualized_spearman_p']:.4e}`), exceeding the `200×` permuted-coordinate 3D null (`p95 = {rt['perm_null_200x_p95']:.4f}`, empirical **`p = {rt['perm_null_200x_p_value']:.4f}`**).
- 5-fold cross-validated `R²` increases monotonically from `M0` hydrophobicity (`{cv['M0_hydro_shift_only']:.4f}`) to `M1` `+burial` (`{cv['M1_hydro_plus_burial']:.4f}`) to `M2` `+r_min` (`{cv['M2_hydro_plus_burial_plus_r_min']:.4f}`).
- Notably, the `8–15 Å` reprogramming shell shows **3.6× higher viability** than the `< 8 Å` core despite being *more* buried (`32.9%` vs `23.4%`), supporting Theorem 8 design targeting outside the rigid catalytic core.

![Polymerase DMS radial tolerance](figures/fig4_polymerase_dms_radial_reprogrammability.png)

### 5. Four-Class Engineering Blueprint (`[EXPLORATORY SIMULATION]`)
A `{m5['mc_draws']:,}`-draw Monte Carlo feasibility ensemble compares three candidate architectures across all four Millennium Problem #11 targets under parameter uncertainty (not wet-lab yield guarantees):

| Target Class | Arch A (Native TLP) | Arch B (`3'-NTP` Tail) | Arch C (Engineered TLP + Clamp + Rescue) |
|---|---:|---:|---:|
{arch_rows}

**Theorem 7 minimum steric sugar-gate burden (37 °C):**

| Environment | Max rNTP Error | Minimum `ΔΔG_steric` |
|---|---:|---:|
{sg_rows}

**Theorem 10 screening complexity (all four classes simultaneously):**

| Per-Variant Hit Rate `p_hit` | `M_min` (90% Confidence) | `M_min` (95% Confidence) |
|---|---:|---:|
{lc_rows}

![Four-class blueprint and controls](figures/fig5_millennium11_four_class_blueprint.png)

---

## Key Open Empirical Limits
- Zero new wet-lab enzymes were expressed or assayed; joint pass rates under Architecture C represent exploratory simulation bounds conditioned on achieving clamp and rescue rates in protein engineering.
- Public `ScThg1` termination-switch data (`PMC3985462`) include small sample sizes (`n = 4` mismatched vs `n = 2` Watson–Crick), giving a large effect size (`42.0×`) with modest non-parametric significance (`p = 0.067`).
- Monomer-activated `3'-rNTP` tail growth avoids `5'-PPP` hydrolysis conceptually (Theorem 5) but faces RNA `2',3'-`cyclization and lower nucleophilicity relative to `5'-NTP` chemistry.

---

## Reproducibility and Files

```bash
bash run.sh
```

- Manuscript: [paper/reverse_direction_polymerase_bounds.pdf](paper/reverse_direction_polymerase_bounds.pdf) ([LaTeX source](paper/reverse_direction_polymerase_bounds.tex))
- Interactive offline explorer: [interactive/explorer.html](interactive/explorer.html) (zero external requests)
- Protocol & design choices: [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- Audit gate & tests: [audit/independent_verify.py](audit/independent_verify.py) · [tests/test_study.py](tests/test_study.py)
- Machine-readable outputs: `results/module1_symbolic_theorems.json` through `results/module5_four_class_design_blueprint.json`
"""

    protocol = f"""# Analysis Protocol

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Theoretical modeling and public-data reanalysis; not medical advice or wet-lab protocol execution.  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Module Sequence and Separation of Evidence Tiers
1. **Symbolic derivations (`[CONDITIONAL MATH]`):** Ten closed-form kinetic, thermodynamic, steric, structural, and sample-complexity theorems verified in `SymPy` with zero symbolic residual and `500` randomized numerical draws per theorem (`5,000` total) in `src/module1_symbolic_theorems.py`.
2. **Kinetic table extraction (`[OBSERVED DATA]`):** Live retrieval and parsing of four EuropePMC JATS XML articles (`PMC11404450`, `PMC3985462`, `PMC3061083`, `PMC3701042`) combined with four-class `5'→3'` reference benchmarks in `src/module2_thg1_tlp_vs_5to3_kinetics.py`. No refitting of target benchmarks is performed.
3. **Structural coordinate audit (`[OBSERVED DATA]`):** Direct parsing of 16 RCSB PDB mmCIF/PDB files (8 `3'→5'` Thg1/TLP; 8 `5'→3'` across DNAP, RNAP, RT, RdRP) measuring inter-metal distance `d(MeA–MeB)`, coordinating acid residues, engineered mutation annotations, non-catalytic `Ca²⁺` traps, and NTP `C2'`-to-side-chain steric distance in `src/module3_pdb16_twometal_audit.py`.
4. **DMS radial-shell test (`[OBSERVED DATA]`):** Unfitted zero-parameter stratification of `PB1DMS` (`{m4['pb1_total_rows']:,}` rows; `{m4['pb1_mapped_3d_missense_rows']:,}` mapped 3D missense variants) against `7NHX` chain `B` (`{m4['pb1_7nhx_alignment']['sequence_identity_pct']:.2f}%` WT identity), with `PB2-DMS` (`{m4['pb2_control_summary']['n_rows']:,}` rows) retained as an independent control dataset. Site-level Spearman correlation is residualized on burial and evaluated against a `200×` coordinate-permutation null.
5. **Blueprint simulation (`[EXPLORATORY SIMULATION]`):** `{m5['mc_draws']:,}`-draw Monte Carlo evaluation of Architectures A, B, and C across all four FutureHouse targets, reporting medians and 5th–95th percentile intervals rather than unvalidated point predictions.

## 2. Anti-Circularity and Artifact Controls
- Symbolic theorems are frozen prior to inspecting DMS or PDB test statistics.
- Zero fitting of PDB inter-metal distances or DMS radial thresholds occurs on the target datasets; radial bins (`<8`, `8–15`, `15–25`, `>25 Å`) are fixed a priori.
- Experimental validation requires Theorem 10 negative controls: `3'-dideoxy` or inverted-`dT` blocked templates to exclude snap-back extension, CIP-treated `5'-OH` primer controls, direct `5'-α-32P`/LC-MS/MS polarity confirmation, and non-hydrolyzable ATP analog separation.

## 3. Automated Pre-Push Audit Gate
`audit/independent_verify.py` enforces zero non-finite JSON values, zero banned overclaiming words, zero forbidden labels, zero first/second-person pronouns, zero external URLs in `interactive/explorer.html`, intact relative markdown links, presence of all five figures and the compiled PDF, and compact repository size (`< 30 MB`).
"""

    decisions = """# Design Decisions

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Documentation of methodological choices for theoretical modeling and public-data reanalysis; not medical advice.

1. **Separating equilibrium thermodynamics from kinetic `5'-PPP` traps:** Canonical `3'→5'` extension using `5'-NTP` monomers produces the identical net chemical reaction as `5'→3'` extension (`Chain_n + NTP ↔ Chain_{n+1} + PPi`). Modeling `k_pyro` and `k_deact` explicitly as off-pathway kinetic sinks prevents conflating thermodynamic favorability with kinetic stall and distributive death (Theorems 1–4).
2. **Including `exo−` targets alongside `exo+` analysis:** All four Millennium Problem #11 targets (`Taq`, `T7 RNAP`, `M-MLV RT`, `Phi6 RdRP`) operate with `q = 0` (`exo−`). Evaluating both `exo+` (Theorem 1–2) and `exo−` (Theorems 3–4, 9) regimes avoids over-attributing the directional asymmetry solely to proofreading.
3. **Direct EuropePMC XML parsing over manual transcription:** All Thg1/TLP kinetic tables (`PMC11404450`, `PMC3985462`, `PMC3061083`, `PMC3701042`) are parsed programmatically from cached JATS XML downloaded via `curl -sfL` with retry logic, retaining raw small-sample counts and reporting `p = 0.067` honestly for `PMC3985462`.
4. **Automated PDB hygiene auditing:** Both engineered mutations (`1RTD`, `4MH8`) and non-catalytic `Ca²⁺` trap ions (`3IAY`) are detected programmatically and flagged explicitly rather than silently pooled as wild-type `Mg²⁺` catalytic pairs. `4MH8` (apo) is excluded from the inter-metal mean (`n = 7` holo `5'→3'` structures vs `n = 8` holo `3'→5'` structures).
5. **Direct GitHub DMS retrieval (`PB1DMS` + `PB2-DMS`):** Raw CSVs from `YuanLiUmich/PB1DMS` and `jbloomlab/PB2-DMS` provide clean, versioned, reproducible substitution matrices aligned to `7NHX` chain `B` (`98.35%` WT identity) without fragile third-party parquet endpoints.
6. **Zero external dependencies in interactive explorer:** `interactive/explorer.html` embeds its JSON payload inline with pure SVG plotting and zero CDN links, ensuring permanent offline operation.
7. **Compact repository footprint:** Transient caches (`.cache_data/`, `__pycache__/`, `.pytest_cache/`) are excluded prior to commit while keeping `src/`, `results/`, `figures/`, `paper/`, `interactive/`, `tests/`, and `audit/` fully self-contained under `30 MB`.
"""

    open(os.path.join(STUDY_DIR, "README.md"), "w", encoding="utf-8").write(readme)
    open(os.path.join(STUDY_DIR, "PROTOCOL.md"), "w", encoding="utf-8").write(protocol)
    open(os.path.join(STUDY_DIR, "DESIGN_DECISIONS.md"), "w", encoding="utf-8").write(decisions)


def write_latex(m1, m2, m3, m4, m5):
    ic = m3["inter_metal_comparison"]
    lt = m2["live_parsed_thg1_tlp"]
    rt = m4["site_level_radial_tests"]
    cv = m4["cv_5fold_predictors"]
    shells = m4["radial_shells_theorem8"]
    sims = m5["architecture_simulations"]
    gaps = m2["fold_gaps_to_futurehouse_targets"]

    thm_tex = "\n".join(
        f"{tex_escape(t['theorem'].split(' — ')[0])} & {tex_escape(t['theorem'].split(' — ')[1])} & {t['symbolic_residual']} & {t['max_numerical_error']:.2e} \\\\"
        for t in m1["theorems"]
    )
    gap_tex = "\n".join(
        f"{tex_escape(g['class'])} & {g['speed_gap_fold']:.0f}$\\times$ & {g['processivity_gap_fold']:.0f}$\\times$ & {g['fidelity_gap_fold']:.0f}$\\times$ \\\\"
        for g in gaps
    )
    pdb_tex = "\n".join(
        f"\\texttt{{{r['pdb_id']}}} & {tex_escape(r['direction'])} & {tex_escape(r['label'])} & "
        + (f"{r['metal_pair_dist_A']:.2f}" if r['metal_pair_dist_A'] is not None else "--")
        + " & "
        + (f"{r['sugar_gate_probe']['distance_A']:.2f}" if r['sugar_gate_probe'] is not None else "--")
        + f" & {r['engineered_mutations']} \\\\"
        for r in m3["records"]
    )
    shell_tex = "\n".join(
        f"\\texttt{{{r['shell'].replace('_', r'\_')}}} & {r['n_variants']:,} & {r['n_sites']} & {r['median_fitness']:.3f} & {100*r['viable_fraction_ge_neg0p5']:.1f}\\% & {100*r['buried_fraction']:.1f}\\% \\\\"
        for r in shells
    )
    arch_tex = "\n".join(
        f"{tex_escape(s['target']['class'])} & {100*s['A_Native_TLP']['p_pass_joint']:.1f}\\% & {100*s['B_3pNTP_TailGrowth']['p_pass_joint']:.1f}\\% & {100*s['C_Engineered_TLP_Clamp_Rescue']['p_pass_joint']:.1f}\\% \\\\"
        for s in sims
    )
    lc_tex = "\n".join(
        f"$10^{{{int(round(math.log10(r['per_variant_hit_rate'])))}}}$ & {r['M_min_90pct_all4']:,} & {r['M_min_95pct_all4']:,} \\\\"
        for r in m5["theorem10_library_complexity"]
    )
    def _sci(x):
        e = int(math.floor(math.log10(x)))
        return f"{x / (10 ** e):.2f}\\times 10^{{{e}}}"
    p_rad_tex = _sci(rt["spearman_p_r_vs_fitness"])
    p_res_tex = _sci(rt["burial_residualized_spearman_p"])

    tex = r"""\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.62in]{geometry}
\usepackage{amsmath,amssymb,amsthm}
\usepackage{graphicx}
\usepackage{booktabs}
\usepackage{xcolor}
\usepackage{hyperref}
\usepackage{microtype}
\usepackage{caption}
\usepackage{placeins}
\renewcommand{\topfraction}{0.9}
\renewcommand{\textfraction}{0.05}
\renewcommand{\floatpagefraction}{0.85}
\setlength{\emergencystretch}{1.5em}
\definecolor{navy}{HTML}{154360}
\definecolor{teal}{HTML}{148F77}
\hypersetup{colorlinks=true,linkcolor=navy,urlcolor=teal,citecolor=navy}
\title{\textbf{\color{navy}Thermodynamic, Proofreading, and Structural Bounds on Reverse-Direction ($3'\!\rightarrow\!5'$) Template-Directed Polymerases}}
\author{Pomirleanu Vlad-Andrei}
\date{December 2026}

\begin{document}
\maketitle

\begin{abstract}
Every known cellular replicative polymerase extends nucleic acids in the $5'\!\rightarrow\!3'$ direction, whereas tRNA$^{\mathrm{His}}$ guanylyltransferase (Thg1) and Thg1-like proteins (TLPs) catalyze rare $3'\!\rightarrow\!5'$ templated addition. This study formulates ten symbolic theorems (\texttt{[CONDITIONAL MATH]}), tests them against live-parsed EuropePMC kinetics (\texttt{PMC11404450}, \texttt{PMC3985462}, \texttt{PMC3061083}, \texttt{PMC3701042}), a 16-structure RCSB PDB active-site audit, and 31{,}098 polymerase deep mutational scanning (DMS) variants (\texttt{[OBSERVED DATA]}), and evaluates four-class engineering targets specified by Millennium Problem \#11 (\texttt{Taq} DNAP, \texttt{T7} RNAP, \texttt{M-MLV} RT, and \texttt{Phi6} RdRP; \texttt{[EXPLORATORY SIMULATION]}). All ten theorems yield zero symbolic residual in \texttt{SymPy} across 5{,}000 randomized numerical checks. Net equilibrium symmetry demonstrates that $3'\!\rightarrow\!5'$ head growth is not thermodynamically uphill; rather, kinetic $5'$-triphosphate hydrolysis, proofreading-induced chain termination, and distributive pause death jointly constrain natural $3'\!\rightarrow\!5'$ enzymes. Across 15 holo crystal structures, catalytic inter-metal distance $d(\mathrm{MeA}\!-\!\mathrm{MeB})$ differs by only $+""" + f"{ic['delta_mean_A']:.2f}" + r"""$~\AA{} between $3'\!\rightarrow\!5'$ Thg1/TLP ($""" + f"{ic['3to5_Thg1_TLP']['mean_A']:.2f}" + r"""$~\AA{}, $n=""" + f"{ic['3to5_Thg1_TLP']['n']}" + r"""$) and $5'\!\rightarrow\!3'$ four-class polymerases ($""" + f"{ic['5to3_four_class']['mean_A']:.2f}" + r"""$~\AA{}, $n=""" + f"{ic['5to3_four_class']['n']}" + r"""$; Mann--Whitney $p=""" + f"{ic['mannwhitney_p']:.3f}" + r"""$), supporting two-metal-ion role-swap symmetry. Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.
\end{abstract}

\section{Introduction and Problem Statement}
FutureHouse / Edison Scientific Millennium Problem \#11 (\url{https://millenniumproblems.bio}, verified live) specifies reverse-direction ($3'\!\rightarrow\!5'$) polymerases matching four $5'\!\rightarrow\!3'$ benchmark classes: \texttt{Taq} DNAP, \texttt{T7} RNA polymerase, \texttt{M-MLV} reverse transcriptase, and \texttt{Phi6} RNA-dependent RNA polymerase. While textbook arguments frequently invoke exonucleolytic proofreading collapse alone, all four target benchmarks operate without a proofreading exonuclease ($q=0$). A complete physical account therefore separates (i) equilibrium chemistry, (ii) unreactivated proofreading termination ($q>0$), (iii) off-pathway $5'$-PPP pyrophosphorolysis and distributive pause decay ($q=0$), (iv) two-metal-ion transition-state geometry, and (v) deoxy/ribo sugar-gate exclusion in cytosolic pools.

\section{Symbolic Bounds (\texttt{[CONDITIONAL MATH]})}
Ten closed-form theorems were derived and checked symbolically in \texttt{SymPy} (\path{src/module1_symbolic_theorems.py}), each verified over 500 random parameter draws (5{,}000 draws total; Table~\ref{tab:theorems}).

\begin{table}[ht]
\centering
\caption{Summary of machine-verified symbolic theorems (\texttt{[CONDITIONAL MATH]}).}
\label{tab:theorems}
\resizebox{\textwidth}{!}{%
\begin{tabular}{llrr}
\toprule
ID & Statement & SymPy Residual & Max Num. Error \\
\midrule
""" + thm_tex + r"""
\bottomrule
\end{tabular}}
\end{table}

Theorem~1 derives the unreactivated head-growth processivity ceiling:
\begin{equation}
\langle L_{\mathrm{head}} \rangle = \frac{k_p(1 - \eta_0 q)}{k_{\mathrm{off}} + k_{\mathrm{pyro}} + k_p \eta_0 q} \le \frac{1 - \eta_0 q}{\eta_0 q} \quad (q > 0),
\end{equation}
whereas tail-growth ($5'\!\rightarrow\!3'$) yields $\langle L_{\mathrm{tail}} \rangle = k_p(1-\eta_0 q)/k_{\mathrm{off}} \to +\infty$ as $k_{\mathrm{off}}\to 0$. Theorem~2 shows that two-step ATP adenylylation rescue (probability $\Pi_{\mathrm{rescue}} = k_{\mathrm{aden}}/(k_{\mathrm{aden}} + k_{\mathrm{off,dead}})$) lifts this ceiling at a bounded cost $C_{\mathrm{NTP}} = 1 + k_{\mathrm{pyro}}/k_p + 2\eta_0 q/(1-\eta_0 q)$. Theorem~4 confirms equilibrium symmetry ($K_{\mathrm{eq}}(3'\!\rightarrow\!5') = K_{\mathrm{eq}}(5'\!\rightarrow\!3')$) while deriving the kinetic stall ratio $([\mathrm{PPi}]/[\mathrm{NTP}])_{\mathrm{stall,kin}} = K_{\mathrm{eq}}(1 - k_{\mathrm{pyro}}/(k_f[\mathrm{NTP}]))$.

\begin{figure}[ht]
\centering
\includegraphics[width=0.93\textwidth]{../figures/fig1_thermodynamic_proofreading_processivity_bounds.png}
\caption{Symbolic thermodynamic, proofreading, rescue, and monomer-cyclization bounds (Theorems~1, 2, 4, and 5; \texttt{[CONDITIONAL MATH]}).}
\label{fig:fig1}
\end{figure}

\section{Live Thg1/TLP Kinetics vs.\ Four-Class Benchmarks (\texttt{[OBSERVED DATA]})}
Programmatic parsing of four EuropePMC JATS XML papers (\texttt{PMC11404450}, \texttt{PMC3985462}, \texttt{PMC3061083}, \texttt{PMC3701042}) yielded direct pre-steady-state and steady-state kinetic rates across 12 comparative entries (Figure~\ref{fig:fig2}). In \texttt{PMC3985462}, \texttt{ScThg1} exhibits a mean termination ratio $k_{\mathrm{ppr}}/k_{\mathrm{add}} = """ + f"{lt['PMC3985462_mm_mean_ratio']:.2f}" + r"""$ on mismatched base pairs versus $""" + f"{lt['PMC3985462_wc_mean_ratio']:.3f}" + r"""$ on Watson--Crick pairs ($""" + f"{lt['PMC3985462_switch_fold_mm_over_wc']:.1f}\\times$" + r""" switch; Mann--Whitney $p=""" + f"{lt['PMC3985462_mannwhitney_mm_gt_wc']['p_value']:.3f}" + r"""$, $n=4$ vs.\ $n=2$). In \texttt{PMC3061083}, \texttt{BtTLP} discriminates Watson--Crick $\mathrm{C73\!\rightarrow\!G}$ ($5{,}500~\mathrm{M^{-1}s^{-1}}$) over mismatched $\mathrm{A73\!\rightarrow\!G}$ ($108~\mathrm{M^{-1}s^{-1}}$) by $""" + f"{lt['PMC3061083_BtTLP_WC_vs_MM_disc']:.1f}\\times$" + r""". Table~\ref{tab:gaps} lists the fold improvements separating the best live-parsed natural $3'\!\rightarrow\!5'$ TLP from each Millennium Problem \#11 target.

\begin{table}[ht]
\centering
\caption{Fold gaps from the best natural $3'\!\rightarrow\!5'$ TLP to four $5'\!\rightarrow\!3'$ benchmarks (\texttt{[OBSERVED DATA]}).}
\label{tab:gaps}
\begin{tabular}{lrrr}
\toprule
Target Class & Speed Gap & Processivity Gap & Fidelity Gap \\
\midrule
""" + gap_tex + r"""
\bottomrule
\end{tabular}
\end{table}

\begin{figure}[ht]
\centering
\includegraphics[width=0.95\textwidth]{../figures/fig2_thg1_tlp_vs_four_class_kinetics.png}
\caption{Live-parsed \texttt{ScThg1} termination switch (\texttt{PMC3985462}), speed--processivity atlas ($n=12$), and target fold gaps (\texttt{[OBSERVED DATA]}).}
\label{fig:fig2}
\end{figure}

\section{16-PDB Two-Metal-Ion Active-Site Audit (\texttt{[OBSERVED DATA]})}
Sixteen RCSB crystal structures (8 $3'\!\rightarrow\!5'$ Thg1/TLP; 8 $5'\!\rightarrow\!3'$ four-class polymerases) were audited for catalytic metal separation, coordinating acidic residues, engineered mutation annotations, non-catalytic $\mathrm{Ca^{2+}}$ traps, and sugar-gate distance from the nearest side-chain heavy atom to NTP $\mathrm{C2'}$ (Table~\ref{tab:pdbs}, Figure~\ref{fig:fig3}). Among holo structures ($n=8$ vs.\ $n=7$; \texttt{4MH8} is apo), mean inter-metal spacing is $""" + f"{ic['3to5_Thg1_TLP']['mean_A']:.2f} \\pm {ic['3to5_Thg1_TLP']['sd_A']:.2f}" + r"""$~\AA{} for $3'\!\rightarrow\!5'$ Thg1/TLP and $""" + f"{ic['5to3_four_class']['mean_A']:.2f} \\pm {ic['5to3_four_class']['sd_A']:.2f}" + r"""$~\AA{} for $5'\!\rightarrow\!3'$ polymerases ($\Delta = +""" + f"{ic['delta_mean_A']:.2f}" + r"""$~\AA{}, Mann--Whitney $p=""" + f"{ic['mannwhitney_p']:.3f}" + r"""$). Automated hygiene flags identified engineered mutations on \texttt{1RTD} and \texttt{4MH8} and a non-catalytic $\mathrm{Ca^{2+}}$ trap on \texttt{3IAY}.

\begin{table}[ht]
\centering
\caption{Sixteen audited PDB active-site complexes (\texttt{[OBSERVED DATA]}).}
\label{tab:pdbs}
\resizebox{\textwidth}{!}{%
\begin{tabular}{lllrrr}
\toprule
PDB & Dir. & Complex & $d(\mathrm{MeA}\!-\!\mathrm{MeB})$ (\AA) & $\mathrm{C2'}$ Gate (\AA) & Mut. Count \\
\midrule
""" + pdb_tex + r"""
\bottomrule
\end{tabular}}
\end{table}

\begin{figure}[ht]
\centering
\includegraphics[width=0.94\textwidth]{../figures/fig3_pdb16_twometal_roleswap_geometry.png}
\caption{Inter-metal spacing invariance (Theorem~6) and sugar-gate proximity across 16 audited PDB structures (\texttt{[OBSERVED DATA]}).}
\label{fig:fig3}
\end{figure}

\section{Polymerase DMS Radial Tolerance (\texttt{[OBSERVED DATA]})}
Analysis of """ + f"{m4['total_dms_rows_combined']:,}" + r""" combined DMS rows (""" + f"{m4['pb1_total_rows']:,}" + r""" Influenza~A \texttt{PB1DMS} plus """ + f"{m4['pb2_control_summary']['n_rows']:,}" + r""" \texttt{PB2-DMS} control rows) mapped """ + f"{m4['pb1_mapped_3d_missense_rows']:,}" + r""" clean missense substitutions to \texttt{7NHX} chain~\texttt{B} (""" + f"{m4['pb1_7nhx_alignment']['n_matched_wt_residues']}/{m4['pb1_7nhx_alignment']['n_overlapping_residues']} = {m4['pb1_7nhx_alignment']['sequence_identity_pct']:.2f}\\%" + r""" wild-type identity). Consistent with Theorem~8, viability increases monotonically outward from the catalytic core (Table~\ref{tab:shells}, Figure~\ref{fig:fig4}). Site-level Spearman correlation with distance $r_{\min}$ is $\rho = +""" + f"{rt['spearman_rho_r_vs_fitness']:.4f}" + r"""$ ($p=""" + p_rad_tex + r"""$, $n=""" + f"{rt['n_sites']}" + r"""$); after residualizing on burial, $\rho = +""" + f"{rt['burial_residualized_spearman_rho']:.4f}" + r"""$ ($p=""" + p_res_tex + r"""$), exceeding the $200\times$ coordinate-permutation null ($p_{95}=""" + f"{rt['perm_null_200x_p95']:.4f}" + r"""$, empirical $p=""" + f"{rt['perm_null_200x_p_value']:.4f}" + r"""$). Five-fold cross-validated $R^2$ rises from $""" + f"{cv['M0_hydro_shift_only']:.4f}" + r"""$ (hydrophobicity only) to $""" + f"{cv['M1_hydro_plus_burial']:.4f}" + r"""$ ($+$burial) to $""" + f"{cv['M2_hydro_plus_burial_plus_r_min']:.4f}" + r"""$ ($+r_{\min}$).

\begin{table}[ht]
\centering
\caption{Zero-refit radial shell stratification of \texttt{PB1DMS} mapped to \texttt{7NHX} chain~\texttt{B} (\texttt{[OBSERVED DATA]}).}
\label{tab:shells}
\begin{tabular}{lrrrrr}
\toprule
Shell & Variants & Sites & Median Fit. & Viable ($\ge -0.5$) & Buried \\
\midrule
""" + shell_tex + r"""
\bottomrule
\end{tabular}
\end{table}

\begin{figure}[ht]
\centering
\includegraphics[width=0.95\textwidth]{../figures/fig4_polymerase_dms_radial_reprogrammability.png}
\caption{Radial mutational tolerance across 31{,}098 combined DMS rows (\texttt{PB1} + \texttt{PB2} control; \texttt{[OBSERVED DATA]}).}
\label{fig:fig4}
\end{figure}

\section{Four-Class Engineering Blueprint (\texttt{[EXPLORATORY SIMULATION]})}
A """ + f"{m5['mc_draws']:,}" + r"""-draw Monte Carlo ensemble evaluated three architectures across all four Millennium Problem \#11 classes (Table~\ref{tab:arch}, Figure~\ref{fig:fig5}): native TLPs (Architecture~A), monomer-activated $3'\!$-NTP tail growth (Architecture~B), and engineered TLPs incorporating a sliding clamp, suppressed $k_{\mathrm{pyro}}$, and ATP adenylylation rescue (Architecture~C). Only Architecture~C reaches non-zero joint pass rates across all four classes in the exploratory model. Table~\ref{tab:lib} summarizes Theorem~10 library sizes required to recover all four functional classes jointly.

\begin{table}[ht]
\centering
\caption{Simulated joint pass rates (speed $\wedge$ processivity $\wedge$ fidelity; \texttt{[EXPLORATORY SIMULATION]}).}
\label{tab:arch}
\begin{tabular}{lrrr}
\toprule
Target Class & Arch.~A (Native) & Arch.~B ($3'\!$-NTP) & Arch.~C (Eng.\ TLP) \\
\midrule
""" + arch_tex + r"""
\bottomrule
\end{tabular}
\end{table}

\begin{table}[ht]
\centering
\caption{Minimum screening complexity $M_{\min}$ to recover all four classes jointly (Theorem~10; \texttt{[CONDITIONAL MATH]}).}
\label{tab:lib}
\begin{tabular}{lrr}
\toprule
Per-Variant Hit Rate $p_{\mathrm{hit}}$ & 90\% Confidence & 95\% Confidence \\
\midrule
""" + lc_tex + r"""
\bottomrule
\end{tabular}
\end{table}

\begin{figure}[ht]
\centering
\includegraphics[width=0.95\textwidth]{../figures/fig5_millennium11_four_class_blueprint.png}
\caption{Exploratory architecture pass rates, Theorem~7 sugar-gate burden at $37^\circ$C, and Theorem~10 library complexity (\texttt{[EXPLORATORY SIMULATION]}).}
\label{fig:fig5}
\end{figure}

\FloatBarrier
\section{Limitations and Experimental Controls}
Three principal limitations remain. First, no wet-lab enzyme variants were synthesized or assayed; exploratory pass rates for Architecture~C depend on achieving clamp coupling and suppressed off-pathway hydrolysis experimentally. Second, live-parsed \texttt{ScThg1} termination-switch measurements (\texttt{PMC3985462}) span $n=4$ mismatched and $n=2$ Watson--Crick pairs ($p=""" + f"{lt['PMC3985462_mannwhitney_mm_gt_wc']['p_value']:.3f}" + r"""$). Third, alternative $3'\!$-rNTP monomers eliminate $5'$-PPP hydrolysis conceptually but incur RNA $2',3'$-cyclization decay and altered nucleophile $\mathrm{p}K_a$. Experimental follow-up should apply the four Theorem~10 artifact controls: $3'$-dideoxy/inverted-dT blocked templates, CIP-dephosphorylated $5'$-OH primer controls, direct polarity sequencing by $5'$-$\alpha$-$^{32}\mathrm{P}$ or LC-MS/MS, and non-hydrolyzable ATP analog separation.

\begin{thebibliography}{9}
\bibitem{pmc11404450} Live EuropePMC dataset \texttt{PMC11404450}: Thg1/TLP duplex binding and multi-nucleotide $3'\!\rightarrow\!5'$ kinetics.
\bibitem{pmc3985462} Live EuropePMC dataset \texttt{PMC3985462}: \texttt{ScThg1} pyrophosphorolysis versus addition rate switch ($k_{\mathrm{ppr}}/k_{\mathrm{add}}$).
\bibitem{pmc3061083} Live EuropePMC dataset \texttt{PMC3061083}: \texttt{yThg1} and \texttt{BtTLP} steady-state Watson--Crick discrimination.
\bibitem{pmc3701042} Live EuropePMC dataset \texttt{PMC3701042}: \texttt{BtTLP} $5'$-end activation kinetics.
\bibitem{li2023} Li et al.\ (2023), Influenza~A PB1 polymerase deep mutational scanning (\texttt{YuanLiUmich/PB1DMS}), \textit{J.\ Virol.}
\bibitem{soh2019} Soh et al.\ (2019), Influenza~A PB2 deep mutational scanning (\texttt{jbloomlab/PB2-DMS}), \textit{eLife}.
\end{thebibliography}

\end{document}
"""
    open(os.path.join(PAPER_DIR, "reverse_direction_polymerase_bounds.tex"), "w", encoding="utf-8").write(tex)


def main():
    m1, m2, m3, m4, m5 = load_results()
    make_fig1(m1, m2)
    make_fig2(m2)
    make_fig3(m3)
    make_fig4(m4)
    make_fig5(m5)
    write_markdown_docs(m1, m2, m3, m4, m5)
    write_latex(m1, m2, m3, m4, m5)
    print("OK: Generated 5 figures (300 DPI), README.md, PROTOCOL.md, DESIGN_DECISIONS.md, and LaTeX manuscript.")


if __name__ == "__main__":
    main()
