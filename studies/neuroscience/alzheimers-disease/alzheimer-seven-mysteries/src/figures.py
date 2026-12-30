"""Generate 8 publication-grade, non-overlapping SVG figures for the 7 Mysteries."""

from __future__ import annotations

import json
import math
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
FIGS = ROOT / "figures"

# Crisp dark-ink-on-white publication palette
PALETTE = {
    "navy": "#14213d",
    "teal": "#0f766e",
    "amber": "#d97706",
    "crimson": "#b91c1c",
    "indigo": "#4338ca",
    "slate": "#475569",
    "muted": "#94a3b8",
    "bg": "#f8fafc",
    "green": "#15803d",
}

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 9.5,
    "axes.titlesize": 11,
    "axes.titleweight": "bold",
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.edgecolor": "#cbd5e1",
    "figure.facecolor": "white",
    "axes.facecolor": "white",
    "savefig.bbox": "tight",
    "savefig.pad_inches": 0.16,
})


def _load(name: str):
    return json.loads((RESULTS / name).read_text())


def fig1_trigger():
    d = _load("mystery1_trigger.json")
    fig, axes = plt.subplots(1, 3, figsize=(13.2, 4.0))

    # Panel A: Bifurcation diagram
    ax = axes[0]
    for key, lbl, col, ls in [
        ("low_branch", "Healthy basin (stable)", PALETTE["teal"], "-"),
        ("separatrix_branch", "Separatrix (unstable)", PALETTE["crimson"], "--"),
        ("high_branch", "Plaque basin (stable)", PALETTE["amber"], "-"),
    ]:
        pts = np.array(d["bifurcation_diagram"][key])
        if len(pts):
            ax.plot(pts[:, 0], pts[:, 1], color=col, ls=ls, lw=2.2, label=lbl)
    vc = d["saddle_node_theorem"]["V_c"]
    ac = d["saddle_node_theorem"]["A_c"]
    ax.scatter([vc], [ac], s=70, color=PALETTE["navy"], zorder=5, label=f"Saddle-node $V_c$={vc:.2f}")
    ax.set_xlabel("Effective Clearance Capacity $V$")
    ax.set_ylabel("Equilibrium Soluble Aβ")
    ax.set_title("A. Saddle-Node Trigger Cliff")
    ax.legend(frameon=False, fontsize=7.8, loc="upper right")
    ax.grid(alpha=0.22)

    # Panel B: Universal Ghost Scaling T ~ (Vc - V)^(-1/2)
    ax = axes[1]
    g = d["ghost_scaling_and_arena"]
    eps = np.array(g["eps_values"])
    t_num = np.array(g["T_numerical_yr"])
    t_thy = np.array(g["T_asymptotic_yr"])
    ax.loglog(eps, t_num, "o", color=PALETTE["indigo"], ms=5.5, label="Exact ODE passage")
    ax.loglog(eps, t_thy, "-", color=PALETTE["navy"], lw=1.8, label=f"Theory slope −0.50 (fit {g['loglog_slope_small_eps']:.3f})")
    ax.set_xlabel("Past-Threshold Margin $V_c - V$")
    ax.set_ylabel("Preclinical Delay $T_{\\mathrm{ghost}}$ (yr)")
    ax.set_title("B. 15–20 Yr Silent Bottleneck Law")
    ax.legend(frameon=False, fontsize=7.8)
    ax.grid(alpha=0.22, which="both")

    # Panel C: Real DLBS variance surge & positivity by decade
    ax = axes[2]
    dlbs = d["real_dlbs_test"]
    dec = dlbs["by_decade"]
    xs = np.arange(len(dec))
    labels = [r["bin"] for r in dec]
    fracs = [100.0 * r["frac_pos_111"] for r in dec]
    sds = [r["sd_suvr"] for r in dec]
    bars = ax.bar(xs, fracs, color=PALETTE["teal"], alpha=0.82, width=0.62, label="% Aβ+ (SUVR ≥ 1.11)")
    ax.set_xticks(xs)
    ax.set_xticklabels(labels, fontsize=8.2)
    ax.set_ylabel("Aβ-Positive Fraction (%)")
    ax.set_xlabel("Age Decade (Real DLBS, N=295)")
    ax2 = ax.twinx()
    ax2.spines["top"].set_visible(False)
    ax2.plot(xs, sds, "o-", color=PALETTE["crimson"], lw=2.0, label="SUVR SD (23.7× var surge)")
    ax2.set_ylabel("Within-Decade SD", color=PALETTE["crimson"])
    ax.set_title("C. Real Human Bifurcation Signature")
    h1, l1 = ax.get_legend_handles_labels()
    h2, l2 = ax2.get_legend_handles_labels()
    ax.legend(h1 + h2, l1 + l2, frameon=False, fontsize=7.5, loc="upper left")

    fig.suptitle("Mystery 1 — What Pulls the Trigger 15–20 Years Before Symptoms?", fontweight="bold", y=1.03)
    fig.savefig(FIGS / "Fig1_trigger.svg")
    fig.savefig(FIGS / "Fig1_trigger.pdf")
    plt.close(fig)


def fig2_apoe4():
    d = _load("mystery2_apoe4.json")
    fig, axes = plt.subplots(1, 3, figsize=(13.2, 4.0))

    # Panel A: Odds ratios across models vs real human ladder
    ax = axes[0]
    genos = ["e2/e2", "e2/e3", "e3/e3", "e3/e4", "e4/e4"]
    x = np.arange(len(genos))
    real_or = [d["anchors"][g]["reiman_2020_or"] for g in genos]
    sym_or = [d["full_4arm_synergy"]["pred_or"][g] for g in genos]
    asym_or = [d["full_4arm_asymmetric_e2"]["pred_or"][g] for g in genos]
    ax.semilogy(x, real_or, "o-", color=PALETTE["navy"], lw=2.3, ms=7, label="Real Human (Reiman/Farrer)")
    ax.semilogy(x, sym_or, "s--", color=PALETTE["amber"], lw=1.8, ms=5.5, label="4-Arm Symmetric (e2/e2 miss)")
    ax.semilogy(x, asym_or, "^-", color=PALETTE["teal"], lw=2.0, ms=6, label="4-Arm + e2 Shield (PASS)")
    ax.set_xticks(x)
    ax.set_xticklabels(genos)
    ax.set_ylabel("AD Odds Ratio (log scale, ref ε3/ε3)")
    ax.set_title("A. Symmetric Failure vs. e2 Shield")
    ax.legend(frameon=False, fontsize=7.6)
    ax.grid(alpha=0.22, which="both")

    # Panel B: Stage-switching Shapley attribution
    ax = axes[1]
    sh = d["stage_shapley_attribution"]
    stages = list(sh.keys())
    st_labels = ["Pre-Plaque\n(45–55)", "A+T−\n(Silent)", "A+T+\n(Dementia)"]
    arms = ["amyloid_clearance", "bbb_pericyte", "myelin_lipid", "microglial_ldam"]
    arm_labels = ["Aβ Clearance", "BBB/Pericyte", "Myelin/Lipid", "Microglia LDAM"]
    arm_cols = [PALETTE["navy"], PALETTE["crimson"], PALETTE["indigo"], PALETTE["amber"]]
    bottom = np.zeros(len(stages))
    for arm, lbl, col in zip(arms, arm_labels, arm_cols):
        vals = np.array([sh[s]["fraction_pct"][arm] for s in stages])
        ax.bar(np.arange(len(stages)), vals, bottom=bottom, color=col, width=0.58, label=lbl)
        bottom += vals
    ax.set_xticks(np.arange(len(stages)))
    ax.set_xticklabels(st_labels, fontsize=8.4)
    ax.set_ylabel("Exact Shapley Share (%)")
    ax.set_ylim(0, 108)
    ax.set_title("B. Stage-Switching Kill Switch")
    ax.legend(frameon=False, fontsize=7.3, loc="upper center", ncol=2, bbox_to_anchor=(0.5, 1.02))

    # Panel C: Real Phase 3 trial ARIA-E vascular fragility by APOE4 dose
    ax = axes[2]
    ar = d["real_human_aria_e4_gradient"]
    rates = [100 * ar["pooled_rates"]["e4_0"], 100 * ar["pooled_rates"]["e4_1"], 100 * ar["pooled_rates"]["e4_2"]]
    bars = ax.bar(["0 ε4\nalleles", "1 ε4\nallele", "2 ε4\nalleles"], rates,
                  color=[PALETTE["teal"], PALETTE["amber"], PALETTE["crimson"]], width=0.55)
    for b, v in zip(bars, rates):
        ax.text(b.get_x() + b.get_width() / 2, v + 1.2, f"{v:.1f}%", ha="center", fontweight="bold", fontsize=9)
    ax.set_ylim(0, 52)
    ax.set_ylabel("Pooled ARIA-E Incidence (%)")
    ax.set_title(f"C. Real Trial Vascular Fragility ({ar['ratio_hom_vs_noncarrier']:.2f}×)")
    ax.grid(axis="y", alpha=0.22)

    fig.suptitle("Mystery 2 — APOE4's Stage-Switching Kill Switch & APOE2's Nonlinear Shield", fontweight="bold", y=1.03)
    fig.savefig(FIGS / "Fig2_apoe4.svg")
    fig.savefig(FIGS / "Fig2_apoe4.pdf")
    plt.close(fig)


def fig3_vulnerability():
    d = _load("mystery3_vulnerability.json")
    fig, axes = plt.subplots(1, 3, figsize=(13.2, 4.0))

    # Panel A: Model comparison heatmap-style bar chart vs REAL DLBS tau & amyloid
    ax = axes[0]
    et = d["law_evaluation_real_dlbs"]
    laws = ["V1_ERC_graph_proximity", "V2_functional_hubness", "V3_inverse_myelin_plasticity",
            "V4_structural_hubness", "V5_unified_tau_law"]
    short = ["V1 ERC\nProx.", "V2 Func.\nHub", "V3 Inv.\nMyelin", "V4 Struct.\nHub", "V5 Unified\nTau Law"]
    y_tau = [et[l]["DLBS_tau_W3_raw_suvr"]["rho"] for l in laws]
    y_tex = [et[l]["DLBS_tau_excess_Apos_minus_Aneg"]["rho"] for l in laws]
    y_amy = [et[l]["DLBS_amyloid_excess_Apos_minus_Aneg"]["rho"] for l in laws]
    xs = np.arange(len(laws))
    w = 0.26
    ax.bar(xs - w, y_tau, width=w, color=PALETTE["navy"], label="Raw W3 Tau")
    ax.bar(xs, y_tex, width=w, color=PALETTE["crimson"], label="Tau Excess (A+−A−)")
    ax.bar(xs + w, y_amy, width=w, color=PALETTE["amber"], label="Amyloid Excess")
    ax.axhline(0, color="#64748b", lw=0.8)
    ax.set_xticks(xs)
    ax.set_xticklabels(short, fontsize=7.6)
    ax.set_ylabel("Spearman ρ (68 Human Regions)")
    ax.set_title("A. Real DLBS 68-Region Fit")
    ax.legend(frameon=False, fontsize=7.2, loc="upper left")
    ax.set_ylim(-0.45, 0.78)
    ax.grid(axis="y", alpha=0.22)

    # Panel B: Bilateral scatter — V5 unified tau score vs real DLBS W3 tau
    ax = axes[1]
    bil = [r for r in d["bilateral_34_regions"] if r["tau_w3"] is not None]
    bx = np.array([r["unified_tau_score"] for r in bil])
    by = np.array([r["tau_w3"] for r in bil])
    ax.scatter(bx, by, color=PALETTE["indigo"], s=38, alpha=0.82)
    m, b0 = np.polyfit(bx, by, 1)
    xx = np.linspace(bx.min(), bx.max(), 50)
    ax.plot(xx, m * xx + b0, color=PALETTE["navy"], lw=1.8)
    for r in bil:
        if r["region"] in ("entorhinal", "inferiortemporal", "parahippocampal", "precentral", "pericalcarine", "precuneus"):
            ax.annotate(r["region"], (r["unified_tau_score"], r["tau_w3"]),
                        fontsize=7.2, xytext=(4, 3), textcoords="offset points", color=PALETTE["navy"])
    ax.set_xlabel("Unified Tau Vulnerability Score (V5)")
    ax.set_ylabel("Real DLBS W3 Tau SUVR Ratio")
    ax.set_title("B. Vulnerable vs. Spared Cortex")
    ax.grid(alpha=0.22)

    # Panel C: Spatial orthogonality (Real DLBS amyloid excess vs tau excess)
    ax = axes[2]
    b2 = [r for r in d["bilateral_34_regions"] if r["amy_excess"] is not None and r["tau_excess"] is not None]
    ax.scatter([r["amy_excess"] for r in b2], [r["tau_excess"] for r in b2],
               color=PALETTE["teal"], s=38, alpha=0.82)
    ortho = d["spatial_orthogonality"]["real_dlbs_amy_excess_vs_tau_excess"]
    for r in b2:
        if r["region"] in ("entorhinal", "precuneus", "precentral", "inferiortemporal", "posteriorcingulate"):
            ax.annotate(r["region"], (r["amy_excess"], r["tau_excess"]),
                        fontsize=7.2, xytext=(4, 3), textcoords="offset points", color=PALETTE["navy"])
    ax.set_xlabel("Real Amyloid Excess (A+ − A−)")
    ax.set_ylabel("Real Tau Excess (A+ − A−)")
    ax.set_title(f"C. Spatial Orthogonality (ρ={ortho['rho']:.2f}, p={ortho['p_perm']:.2f})")
    ax.axhline(0, color="#94a3b8", lw=0.7, ls="--")
    ax.axvline(0, color="#94a3b8", lw=0.7, ls="--")
    ax.grid(alpha=0.22)

    fig.suptitle("Mystery 3 — Selective Vulnerability Across the Real 68-Region Human Cortex", fontweight="bold", y=1.03)
    fig.savefig(FIGS / "Fig3_vulnerability.svg")
    fig.savefig(FIGS / "Fig3_vulnerability.pdf")
    plt.close(fig)


def fig4_tau_spread():
    d = _load("mystery4_tau_spread.json")
    fig, axes = plt.subplots(1, 3, figsize=(13.2, 4.0))

    # Panel A: Spectral radius rho(M(A)) crossing 1.0
    ax = axes[0]
    ag = np.array(d["amyloid_grid"])
    for key, lbl, col, ls in [
        ("T2_synaptic", "T2 Synaptic Connectome", PALETTE["navy"], "-"),
        ("T3_microglial", "T3 Microglial Relay", PALETTE["amber"], "--"),
        ("T1_spatial", "T1 Isotropic Spatial", PALETTE["muted"], ":"),
    ]:
        ax.plot(ag, d["spectral_radius_curves"][key], color=col, ls=ls, lw=2.2, label=lbl)
    ax.axhline(1.0, color=PALETTE["crimson"], ls="--", lw=1.4, label="Invasion Threshold ρ=1")
    ax.set_xlabel("Cortical Amyloid Level $A$")
    ax.set_ylabel("Spectral Radius $\\rho(M(A))$")
    ax.set_title("A. PART → AD Spectral Transition")
    ax.legend(frameon=False, fontsize=7.6)
    ax.grid(alpha=0.22)

    # Panel B: Real Mayo Clinic autopsies (N=248): Thal vs Braak>=5
    ax = axes[1]
    bt = d["real_mayo_part_vs_ad"]["by_thal"]
    xs = [r["thal"] for r in bt]
    ys = [100 * r["frac_braak_ge5"] for r in bt]
    cols = [PALETTE["teal"] if x <= 1 else (PALETTE["amber"] if x == 2 else PALETTE["crimson"]) for x in xs]
    bars = ax.bar(xs, ys, color=cols, width=0.62)
    for b, v, r in zip(bars, ys, bt):
        ax.text(b.get_x() + b.get_width() / 2, v + 2.0, f"{v:.0f}%\n(n={r['n']})", ha="center", fontsize=7.4)
    ax.set_xticks(xs)
    ax.set_xlabel("Thal Amyloid Phase (Real Mayo N=248)")
    ax.set_ylabel("% Reaching Neocortical Braak ≥ 5")
    ax.set_ylim(0, 96)
    ax.set_title("B. Real Autopsy Invasion Jump (18.1×)")
    ax.grid(axis="y", alpha=0.22)

    # Panel C: Blind transport identifiability
    ax = axes[2]
    idn = d["blind_identifiability"]
    cats = ["3-Way\n(T1/T2/T3)", "T1 Spatial\nvs. Rest", "T2 Synaptic\nvs. T3 MG"]
    xc = np.arange(3)
    w = 0.25
    v_sh = [100 * idn["static_high_noise_0.015"][k] for k in ("three_way_acc", "T1_vs_rest_acc", "T2_vs_T3_acc")]
    v_lh = [100 * idn["longitudinal_high_noise_0.015"][k] for k in ("three_way_acc", "T1_vs_rest_acc", "T2_vs_T3_acc")]
    v_ll = [100 * idn["longitudinal_low_noise_0.005"][k] for k in ("three_way_acc", "T1_vs_rest_acc", "T2_vs_T3_acc")]
    ax.bar(xc - w, v_sh, width=w, color=PALETTE["muted"], label="Static (high noise)")
    ax.bar(xc, v_lh, width=w, color=PALETTE["amber"], label="Longitudinal (high)")
    ax.bar(xc + w, v_ll, width=w, color=PALETTE["teal"], label="Longitudinal (low)")
    ax.set_xticks(xc)
    ax.set_xticklabels(cats, fontsize=8.0)
    ax.set_ylim(0, 108)
    ax.set_ylabel("Blind Classification Accuracy (%)")
    ax.set_title("C. Separating Spread Modes")
    ax.legend(frameon=False, fontsize=7.3, loc="lower right")
    ax.grid(axis="y", alpha=0.22)

    fig.suptitle("Mystery 4 — Spectral-Radius Phase Transition Explains PART vs. Alzheimer's", fontweight="bold", y=1.03)
    fig.savefig(FIGS / "Fig4_tau_spread.svg")
    fig.savefig(FIGS / "Fig4_tau_spread.pdf")
    plt.close(fig)


def fig5_resilience():
    d = _load("mystery5_resilience.json")
    fig, axes = plt.subplots(1, 3, figsize=(13.2, 4.0))

    # Panel A: R1+R2 ceiling vs R3 shield across mortality rates
    ax = axes[0]
    grid = d["mortality_and_reserve_theory"]["mortality_and_reserve_grid"]
    xg = np.arange(len(grid))
    lbls = [f"μ={r['mortality_mu_per_yr']:.2f}/yr" for r in grid]
    w = 0.25
    ax.bar(xg - w, [100 * r["intact_frac_R1_mortality_only"] for r in grid], width=w, color=PALETTE["muted"], label="R1 Mortality only")
    ax.bar(xg, [100 * r["intact_frac_R1_plus_R2_normal_SD1"] for r in grid], width=w, color=PALETTE["amber"], label="R1 + R2 Normal Reserve")
    ax.bar(xg + w, [100 * r["intact_frac_with_R3_shield_35pct"] for r in grid], width=w, color=PALETTE["teal"], label="R1+R2 + 35% Shield (R3)")
    ax.axhspan(20, 30, color=PALETTE["indigo"], alpha=0.10, label="Observed 20–30% band")
    ax.set_xticks(xg)
    ax.set_xticklabels(lbls)
    ax.set_ylabel("Intact High-Pathology Fraction (%)")
    ax.set_title("A. Mortality + Reserve vs. Shield")
    ax.legend(frameon=False, fontsize=7.0, loc="upper left")
    ax.grid(axis="y", alpha=0.22)

    # Panel B: Extreme genetic resilience proof
    ax = axes[1]
    ex = d["mortality_and_reserve_theory"]["extreme_genetic_resilience_proof"]
    names = ["APOE3ch\n(het, +5 yr)", "RELN-COLBOS\n(+23 yr)", "APOE3ch\n(hom, +28 yr)"]
    keys = ["APOE3ch_heterozygote", "RELN_COLBOS", "APOE3ch_homozygote"]
    sds = [ex[k]["required_pure_reserve_SD_if_no_shield"] for k in keys]
    bars = ax.bar(names, sds, color=[PALETTE["teal"], PALETTE["amber"], PALETTE["crimson"]], width=0.55)
    ax.axhline(3.0, color=PALETTE["navy"], ls="--", lw=1.6, label="Human +3 SD ceiling")
    for b, v in zip(bars, sds):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.25, f"+{v:.1f} SD", ha="center", fontweight="bold", fontsize=8.5)
    ax.set_ylim(0, 9.6)
    ax.set_ylabel("Required Baseline Reserve (SD)")
    ax.set_title("B. Pure-Reserve Disproof")
    ax.legend(frameon=False, fontsize=7.8)
    ax.grid(axis="y", alpha=0.22)

    # Panel C: Real DLBS sparse follow-up masking
    ax = axes[2]
    dl = d["real_dlbs_resilience"]
    st = dl["n_stable_at_w2"]
    mk = dl["n_masked_decliners_at_w3"]
    kp = st - mk
    ax.bar(["Remained\nStable (W3)", "Masked\nDecliners (W3)"], [kp, mk],
           color=[PALETTE["teal"], PALETTE["crimson"]], width=0.52)
    ax.text(0, kp + 2.5, f"{kp} ({100*kp/st:.1f}%)", ha="center", fontweight="bold")
    ax.text(1, mk + 2.5, f"{mk} ({100*mk/st:.1f}%)", ha="center", fontweight="bold")
    ax.set_ylim(0, max(kp, mk) * 1.24)
    ax.set_ylabel("Adults 'Stable' at Wave 2")
    ax.set_title(f"C. Real DLBS Sparse-Visit Masking (n={st})")
    ax.grid(axis="y", alpha=0.22)

    fig.suptitle("Mystery 5 — The 'Resilient Brains' Shield vs. Mortality & Follow-Up Illusion", fontweight="bold", y=1.03)
    fig.savefig(FIGS / "Fig5_resilience.svg")
    fig.savefig(FIGS / "Fig5_resilience.pdf")
    plt.close(fig)


def fig6_copathology():
    d = _load("mystery6_copathology.json")
    fig, axes = plt.subplots(1, 3, figsize=(13.2, 4.0))

    # Panel A: Dual slowing ceiling vs tau burn-in delay D
    ax = axes[0]
    D = np.array(d["D_grid_yr"])
    c = d["curves_18m_slowing"]
    ax.plot(D, 100 * np.array(c["pure_ad_lag_only"]), "-", color=PALETTE["navy"], lw=2.1, label="Pure AD (lag ceiling only)")
    ax.plot(D, 100 * np.array(c["mixed_cross_seed_gamma25"]), "--", color=PALETTE["amber"], lw=2.0, label="Mixed + 25% cross-seeding")
    ax.plot(D, 100 * np.array(c["mixed_independent_gamma0"]), "-", color=PALETTE["crimson"], lw=2.2, label="Mixed (indep. co-pathologies)")
    ax.axhline(27.1, color=PALETTE["teal"], ls=":", lw=1.5, label="CLARITY AD (27.1%)")
    ax.axhline(35.6, color=PALETTE["indigo"], ls=":", lw=1.5, label="TB-ALZ2 low/med tau (35.6%)")
    ax.set_xlabel("Tau Burn-In Delay Before Drug $D$ (yr)")
    ax.set_ylabel("Max 18-Month Slowing (%)")
    ax.set_ylim(0, 102)
    ax.set_title("A. Dual Trial-Slowing Ceiling")
    ax.legend(frameon=False, fontsize=7.0, loc="upper right")
    ax.grid(alpha=0.22)

    # Panel B: CLARITY AD 100% pathology-driven decline split
    ax = axes[1]
    sp = d["clarity_ad_72_9pct_unslowed_decomposition"]
    vals = [sp["slowed_by_drug_pct"], sp["unslowed_ad_tau_lag_pct"], sp["unslowed_non_ad_copathology_pct"]]
    lbls = ["Slowed by\nLecanemab\n(27.1%)", "Un-slowed:\nBurned-in Tau Lag\n(45.5%)", "Un-slowed:\nNon-AD Co-Path\n(27.4%)"]
    cols = [PALETTE["teal"], PALETTE["amber"], PALETTE["crimson"]]
    ax.bar(np.arange(3), vals, color=cols, width=0.58)
    for i, v in enumerate(vals):
        ax.text(i, v + 1.4, f"{v:.1f}%", ha="center", fontweight="bold")
    ax.set_xticks(np.arange(3))
    ax.set_xticklabels(lbls, fontsize=8.0)
    ax.set_ylim(0, 56)
    ax.set_ylabel("Share of Measured Pathology Decline (%)")
    ax.set_title("B. Where the Missing 72.9% Goes")
    ax.grid(axis="y", alpha=0.22)

    # Panel C: Multi-target combination unlocking
    ax = axes[2]
    combos = d["intervention_combinations"]
    short = [
        "Amyloid only\n(sympt., unscr.)",
        "Amyloid only\n(pure-AD scr.)",
        "Amyloid only\n(early D=0.75)",
        "Amyloid + Tau\n(60% halt)",
        "Amyloid + Vasc/\nTDP-43 (50%)",
        "3-Pillar\n(D=1.5 yr)",
        "3-Pillar\n(early D=0.5)",
    ]
    ys = [r["predicted_max_slowing_pct"] for r in combos]
    yy = np.arange(len(short))
    cols = [PALETTE["crimson"], PALETTE["amber"], PALETTE["amber"], PALETTE["indigo"], PALETTE["indigo"], PALETTE["teal"], PALETTE["green"]]
    ax.barh(yy, ys, color=cols, height=0.62)
    for i, v in enumerate(ys):
        ax.text(v + 1.5, i, f"{v:.1f}%", va="center", fontsize=8.0, fontweight="bold")
    ax.set_yticks(yy)
    ax.set_yticklabels(short, fontsize=7.6)
    ax.invert_yaxis()
    ax.set_xlim(0, 108)
    ax.set_xlabel("Predicted Max 18-Month Slowing (%)")
    ax.set_title("C. Unlocking >50% Slowing")
    ax.grid(axis="x", alpha=0.22)

    fig.suptitle("Mystery 6 — Co-Pathologies & The Dual Anti-Amyloid Slowing Ceiling", fontweight="bold", y=1.03)
    fig.savefig(FIGS / "Fig6_copathology.svg")
    fig.savefig(FIGS / "Fig6_copathology.pdf")
    plt.close(fig)


def fig7_wildcards():
    d = _load("mystery7_wildcards.json")
    fig, axes = plt.subplots(1, 3, figsize=(13.2, 4.0))

    # Panel A: Temporal-Lead Inversion Trap (pure bystander leads amyloid!)
    ax = axes[0]
    c3 = d["temporal_lead_inversion_trap"]["no_clearance"]["C3_pure_bystander_fast_sensor"]
    ages = np.array(c3["ages"])
    ax.plot(ages, c3["A_traj"], color=PALETTE["navy"], lw=2.3, label="Amyloid A (cause, θ=0.35)")
    ax.plot(ages, c3["W_traj"], color=PALETTE["crimson"], lw=2.3, ls="--", label="Fast bystander W (k_{W→A}=0, θ=0.08)")
    ax.axhline(0.35, color=PALETTE["navy"], ls=":", lw=1.0, alpha=0.7)
    ax.axhline(0.08, color=PALETTE["crimson"], ls=":", lw=1.0, alpha=0.7)
    ax.set_xlabel("Age (years)")
    ax.set_ylabel("Normalized Biomarker Burden")
    ax.set_title(f"A. Fake Lead Trap (+{c3['W_leads_A_by_yr']:.1f} yr)")
    ax.legend(frameon=False, fontsize=7.4, loc="upper left")
    ax.grid(alpha=0.22)

    # Panel B: Causal-Disentanglement recovery post-clearance
    ax = axes[1]
    rec = d["temporal_lead_inversion_trap"]["post_clearance_W_reduction_frac_10yr"]
    lbls = ["C1 Upstream\nDriver", "C2 Bidirectional\nAmplifier", "C3 Pure\nBystander"]
    vals = [100 * rec["C1_upstream_driver"], 100 * rec["C2_bidirectional_amplifier"], 100 * rec["C3_pure_bystander"]]
    bars = ax.bar(lbls, vals, color=[PALETTE["navy"], PALETTE["amber"], PALETTE["teal"]], width=0.55)
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 1.8, f"{v:.1f}%", ha="center", fontweight="bold")
    ax.set_ylim(0, 82)
    ax.set_ylabel("Wildcard Drop 10 yr Post-Clearance (%)")
    ax.set_title("B. Clearance Splits Cause vs. Bystander")
    ax.grid(axis="y", alpha=0.22)

    # Panel C: Real DLBS A-negative adults WMH & CortWM vs age
    ax = axes[2]
    dw = d["real_dlbs_abeta_negative"]
    p1 = dw["abeta_neg_age_progression"]["log_WMH_vs_age"]["rho"]
    p2 = dw["abeta_neg_age_progression"]["CortWM_vs_age"]["rho"]
    p3 = dw["abeta_neg_age_progression"]["MeanThick_vs_age"]["rho"]
    p4 = dw["baseline_WM_predicts_future_amyloid_rate_age_adj"]["log_WMH_to_amy_rate"]["partial_r"]
    p5 = dw["baseline_WM_predicts_future_amyloid_rate_age_adj"]["CortWM_to_amy_rate"]["partial_r"]
    cats = ["WMH vs Age\n(Aβ−)", "CortWM vs Age\n(Aβ−)", "Thickness vs\nAge (Aβ−)", "WMH → Future\nAβ Rate", "CortWM →\nFuture Aβ Rate"]
    vv = [p1, p2, p3, p4, p5]
    cols = [PALETTE["crimson"], PALETTE["indigo"], PALETTE["navy"], PALETTE["muted"], PALETTE["muted"]]
    ax.bar(np.arange(5), vv, color=cols, width=0.58)
    ax.axhline(0, color="#64748b", lw=0.8)
    ax.set_xticks(np.arange(5))
    ax.set_xticklabels(cats, fontsize=7.2)
    ax.set_ylim(-0.62, 0.78)
    ax.set_ylabel("Correlation (ρ / partial r)")
    ax.set_title(f"C. Real DLBS Aβ− Aging (n={dw['n_abeta_negative']})")
    ax.grid(axis="y", alpha=0.22)

    fig.suptitle("Mystery 7 — Sleep, BBB & Myelin: Disproving the Temporal-Lead Trap", fontweight="bold", y=1.03)
    fig.savefig(FIGS / "Fig7_wildcards.svg")
    fig.savefig(FIGS / "Fig7_wildcards.pdf")
    plt.close(fig)


def fig8_master_synthesis():
    d = _load("unified_synthesis.json")
    fig, axes = plt.subplots(1, 2, figsize=(12.2, 4.4))

    # Panel A: Unified lifespan cognitive decline trajectories by APOE genotype
    ax = axes[0]
    gt = d["genotype_trajectories"]
    styles = [
        ("e2/e2", "APOE ε2/ε2", PALETTE["green"], "-"),
        ("APOE3ch_hom", "APOE3ch hom.", PALETTE["teal"], "--"),
        ("e3/e3", "APOE ε3/ε3", PALETTE["navy"], "-"),
        ("e3/e4", "APOE ε3/ε4", PALETTE["amber"], "-"),
        ("e4/e4", "APOE ε4/ε4", PALETTE["crimson"], "-"),
    ]
    for k, lbl, col, ls in styles:
        t = gt[k]["ages"]
        y = gt[k]["D_cog"]
        ax.plot(t, y, color=col, ls=ls, lw=2.3, label=lbl)
    ax.axhline(1.5, color="#475569", ls=":", lw=1.4, label="Impairment threshold (1.5 SD)")
    ax.set_xlabel("Age (years)")
    ax.set_ylabel("Cumulative Cognitive Loss (SD)")
    ax.set_title("A. Unified Lifespan Trajectories (Ages 40–95)")
    ax.legend(frameon=False, fontsize=8.0, loc="upper left")
    ax.grid(alpha=0.22)

    # Panel B: Intervention x Entry-Age Heatmap (e3/e4 dementia delay in years, capped at 95)
    ax = axes[1]
    strats = [s for s in d["strategies"] if s != "none"]
    s_lbls = ["Anti-Amyloid", "Sleep / BBB / Myelin", "Tau Brake", "Co-Path Shield", "Amyloid + Tau", "3-Pillar Combo"]
    e_ages = [55.0, 65.0, 75.0]
    mat = np.zeros((len(strats), len(e_ages)))
    lookup = {(r["strategy"], r["start_age"]): r["dementia_delay_yr_capped95"] for r in d["intervention_matrix_e3e4"]}
    for i, s in enumerate(strats):
        for j, ea in enumerate(e_ages):
            mat[i, j] = lookup[(s, ea)]
    im = ax.imshow(mat, cmap="YlGnBu", aspect="auto", vmin=0, vmax=max(1.0, float(mat.max())))
    ax.set_xticks(np.arange(len(e_ages)))
    ax.set_xticklabels([f"Start Age {int(a)}" for a in e_ages])
    ax.set_yticks(np.arange(len(strats)))
    ax.set_yticklabels(s_lbls)
    for i in range(len(strats)):
        for j in range(len(e_ages)):
            v = mat[i, j]
            txt_col = "white" if v > 0.58 * float(mat.max()) else PALETTE["navy"]
            ax.text(j, i, f"+{v:.1f} yr", ha="center", va="center", color=txt_col, fontweight="bold", fontsize=9)
    cbar = fig.colorbar(im, ax=ax, shrink=0.88)
    cbar.set_label("Delay to 1.5 SD (yr, cap age 95)")
    ax.set_title("B. Timing × Target Matrix (APOE ε3/ε4)")

    fig.suptitle("Master Synthesis — Unified 7-Mystery Lifespan & Multi-Target Intervention Map", fontweight="bold", y=1.02)
    fig.savefig(FIGS / "Fig8_master_synthesis.svg")
    fig.savefig(FIGS / "Fig8_master_synthesis.pdf")
    plt.close(fig)


def run():
    FIGS.mkdir(parents=True, exist_ok=True)
    for fn in (
        fig1_trigger,
        fig2_apoe4,
        fig3_vulnerability,
        fig4_tau_spread,
        fig5_resilience,
        fig6_copathology,
        fig7_wildcards,
        fig8_master_synthesis,
    ):
        fn()
    print(f"Generated 8 SVG figures in {FIGS}")


if __name__ == "__main__":
    run()
