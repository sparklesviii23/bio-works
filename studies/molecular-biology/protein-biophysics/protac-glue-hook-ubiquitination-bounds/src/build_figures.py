#!/usr/bin/env python3
"""
Generates 5 publication-grade 4-panel figures (F1..F5 in .pdf, .svg, and .png formats)
directly from results/module1..4.json with colorblind-safe Okabe-Ito palettes and zero overlapping labels.
"""

import json
import math
import os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
FIG_DIR = os.path.join(STUDY_DIR, "figures")
CACHE_DIR = os.path.join(STUDY_DIR, ".cache_data")

# Okabe-Ito colorblind-safe palette
PAL = {
    "blue": "#0072B2",
    "orange": "#E69F00",
    "green": "#009E73",
    "red": "#D55E00",
    "purple": "#CC79A7",
    "sky": "#56B4E9",
    "navy": "#1B365D",
    "slate": "#5A6B7C",
    "gold": "#C59B08",
}

plt.rcParams.update({
    "font.family": "sans-serif",
    "font.size": 9.0,
    "axes.titlesize": 9.8,
    "axes.titleweight": "bold",
    "axes.labelsize": 8.8,
    "xtick.labelsize": 8.0,
    "ytick.labelsize": 8.0,
    "legend.fontsize": 7.6,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.grid": True,
    "grid.alpha": 0.22,
    "grid.linestyle": "--",
})


def load_res(name):
    return json.load(open(os.path.join(RES_DIR, name), encoding="utf-8"))


def save_all(fig, stem):
    os.makedirs(FIG_DIR, exist_ok=True)
    for ext in ("pdf", "svg", "png"):
        out = os.path.join(FIG_DIR, f"{stem}.{ext}")
        fig.savefig(out, dpi=220 if ext == "png" else None, bbox_inches="tight")
    plt.close(fig)
    print(f"  Saved {stem}.{{pdf,svg,png}}")


def badge(ax, letter):
    ax.text(
        -0.13, 1.07, f"({letter})",
        transform=ax.transAxes,
        fontsize=10.5, fontweight="bold", va="bottom", ha="left", color="#111827",
    )


def ternary_exact(Pt, Et, Kp, Ke, alpha, d):
    phi = (Kp + d) * (Ke + d) / d
    B = Pt + Et + phi / alpha
    return 0.5 * (B - np.sqrt(np.maximum(B * B - 4.0 * Pt * Et, 0.0)))


def build_f1(m2, m4):
    fig, axes = plt.subplots(2, 2, figsize=(11.2, 8.2), constrained_layout=True)

    # (A) Exact 3-body Hook log-inversion symmetry & universal peak
    ax = axes[0, 0]
    badge(ax, "A")
    hp = m4["hook_duality_profiles"]
    styles = [
        ("MZ1_5T35", "MZ1 (5T35, alpha=17.6)", PAL["blue"], "-"),
        ("MacroPROTAC1_6SIS", "MacroPROTAC-1 (6SIS, alpha=20.0)", PAL["green"], "--"),
        ("dBET6_6BOY", "dBET6 (6BOY, alpha=0.6)", PAL["orange"], "-."),
        ("dBET23_6BN7", "dBET23 (6BN7, alpha=0.2)", PAL["red"], ":"),
    ]
    for key, lbl, col, ls in styles:
        prof = hp[key]
        d_arr = np.array(prof["d_grid_nM"])
        y_arr = 100.0 * np.array(prof["T_fraction_curve"])
        ax.plot(d_arr, y_arr, label=lbl, color=col, linestyle=ls, linewidth=2.0)
        ax.axvline(prof["d_star_nM"], color=col, alpha=0.28, linestyle="--", linewidth=1.0)
    ax.set_xscale("log")
    ax.set_xlabel("Free degrader concentration d (nM)")
    ax.set_ylabel("Ternary complex [PED] / Pt (%)")
    ax.set_title("Exact 3-Body Log-Inversion Symmetry & Universal Peak d*")
    ax.legend(loc="upper right", frameon=True, framealpha=0.92)
    ax.set_ylim(0, 92)

    # (B) Theorem 3 Unconditional High-Dose Conservation Collapse vs Exact Root
    ax = axes[0, 1]
    badge(ax, "B")
    Pt, Et, Kp, Ke, alpha = 80.0, 60.0, 20.0, 100.0, 15.0
    Dt_grid = np.logspace(2.2, 5.2, 90)
    T_exact_dt = []
    T_bound_tight = []
    T_bound_asymp = []
    for dt in Dt_grid:
        lo, hi = 0.0, float(dt)
        for _ in range(70):
            mid = 0.5 * (lo + hi)
            tv = ternary_exact(Pt, Et, Kp, Ke, alpha, mid)
            if mid + (Pt - tv) * mid / (Kp + mid) + (Et - tv) * mid / (Ke + mid) + tv < dt:
                lo = mid
            else:
                hi = mid
        dfree = 0.5 * (lo + hi)
        T_exact_dt.append(float(ternary_exact(Pt, Et, Kp, Ke, alpha, dfree)))
        excess = dt - Pt - Et
        T_bound_tight.append(float(alpha * Pt * Et / (Kp + Ke + excess)))
        T_bound_asymp.append(float(alpha * Pt * Et / excess))
    ax.plot(Dt_grid, T_exact_dt, color=PAL["navy"], lw=2.2, label="Exact 3-species equilibrium T(Dt)")
    ax.plot(Dt_grid, T_bound_tight, color=PAL["green"], lw=1.8, ls="--", label="Thm 3 tight bound: alpha*Pt*Et/(Kp+Ke+Dt-Pt-Et)")
    ax.plot(Dt_grid, np.minimum(T_bound_asymp, 120.0), color=PAL["red"], lw=1.5, ls=":", label="Thm 3 envelope: alpha*Pt*Et/(Dt-Pt-Et)")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_ylim(0.4, 130)
    ax.set_xlabel("Total degrader concentration Dt (nM)  [Dt > Pt + Et = 140 nM]")
    ax.set_ylabel("Ternary complex T (nM, log scale)")
    ax.set_title("Unconditional High-Dose Hook Decay (Theorem 3)")
    ax.legend(loc="upper right", frameon=True, framealpha=0.92)

    # (C) Empirical PROTAC-DB: DC50 vs Universal Geometric-Mean sqrt(Kp*Ke) (n=263)
    ax = axes[1, 0]
    badge(ax, "C")
    df_raw = pd.read_csv(os.path.join(CACHE_DIR, "protacdb_full.csv"), low_memory=False)
    from module2_tpd_datasets_and_validation import parse_positive_numeric
    dc = df_raw["DC50 (nM)"].map(parse_positive_numeric)
    kp = df_raw["Kd (nM, Protac to Target)"].map(parse_positive_numeric).fillna(
        df_raw["IC50 (nM, Protac to Target)"].map(parse_positive_numeric)
    )
    ke = df_raw["Kd (nM, Protac to E3)"].map(parse_positive_numeric).fillna(
        df_raw["IC50 (nM, Protac to E3)"].map(parse_positive_numeric)
    )
    dstar = np.sqrt(kp * ke)
    msk = dc.notna() & dstar.notna() & (dc > 0) & (dstar > 0)
    xv = np.log10(dstar[msk].to_numpy(dtype=float))
    yv = np.log10(dc[msk].to_numpy(dtype=float))
    ax.scatter(xv, yv, s=18, alpha=0.50, color=PAL["blue"], edgecolors="none", label=f"PROTAC-DB paired (n={len(xv)})")
    slope, intercept = np.polyfit(xv, yv, 1)
    xs = np.linspace(xv.min(), xv.max(), 60)
    c_info = m2["correlations_testing_theorems_2_and_6"]["log10_DC50_vs_log10_geom_mean_d_star"]
    c_bin = m2["correlations_testing_theorems_2_and_6"]["log10_DC50_vs_log10_Kd_target_exact"]
    ax.plot(
        xs, slope * xs + intercept, color=PAL["red"], lw=2.0,
        label=f"Linear trend (rho={c_info['spearman_rho']:.3f}, p=6.3e-18)",
    )
    ax.text(
        0.04, 0.06,
        f"Joint sqrt(Kp*Ke): rho = {c_info['spearman_rho']:.3f} (R^2 = {c_info['pearson_r']**2:.2f})\n"
        f"Target Kd alone:   rho = {c_bin['spearman_rho']:.3f} (R^2 = {c_bin['pearson_r']**2:.2f})",
        transform=ax.transAxes, fontsize=7.8,
        bbox={"boxstyle": "round,pad=0.3", "facecolor": "#F8FAFC", "edgecolor": "#CBD5E1"},
    )
    ax.set_xlabel("log10(d* = sqrt(Kp * Ke) [nM])")
    ax.set_ylabel("Observed cellular log10(DC50 [nM])")
    ax.set_title("Empirical Potency Scaling with Universal Peak d*")
    ax.legend(loc="upper left", frameon=True, framealpha=0.92)

    # (D) Theorem 8: Binary Occupancy Self-Antagonism & Scaffolding Rebound
    ax = axes[1, 1]
    badge(ax, "D")
    sc = m4["scaffolding_vs_catalytic_self_antagonism"]
    dg = np.array(sc["d_grid_nM"])
    ax.plot(dg, 100.0 * np.array(sc["occ_binary_frac"]), color=PAL["slate"], lw=1.9, ls="--", label="Binary warhead occupancy [PD]/Pt")
    ax.plot(dg, 100.0 * np.array(sc["occ_ternary_frac"]), color=PAL["green"], lw=2.0, label="Ternary degrader complex [PED]/Pt")
    ax.plot(dg, 100.0 * np.array(sc["catalytic_pocket_residual_signaling"]), color=PAL["blue"], lw=2.1, label="Catalytic pocket residual activity")
    ax.plot(dg, 100.0 * np.array(sc["distal_scaffolding_residual_signaling"]), color=PAL["red"], lw=2.3, label="Distal scaffolding residual activity")
    ax.set_xscale("log")
    ax.set_ylim(-2, 105)
    ax.set_xlabel("Free degrader concentration d (nM)")
    ax.set_ylabel("Occupancy or residual cellular output (%)")
    ax.set_title("Scaffolding Rebound Under High-Dose Binary Saturation (Thm 8)")
    ax.legend(loc="center left", frameon=True, framealpha=0.92)

    save_all(fig, "F1_hook_duality_and_universal_peak")


def build_f2(m2, m4):
    fig, axes = plt.subplots(2, 2, figsize=(11.2, 8.2), constrained_layout=True)

    sweep = m4["covalent_asymmetry_24h_dose_sweep"]
    dt = np.array([r["Dt_nM"] for r in sweep])
    deg_rev = np.array([r["deg_pct_reversible"] for r in sweep])
    deg_tcov = np.array([r["deg_pct_target_covalent"] for r in sweep])
    deg_ecov = np.array([r["deg_pct_e3_covalent"] for r in sweep])
    ton_rev = np.array([r["ton_reversible"] for r in sweep])
    ton_tcov = np.array([r["ton_target_covalent"] for r in sweep])
    ton_ecov = np.array([r["ton_e3_covalent"] for r in sweep])

    # (A) 24h Degradation Dose-Response: Covalent-Target vs Covalent-E3 vs Reversible
    ax = axes[0, 0]
    badge(ax, "A")
    ax.plot(dt, deg_rev, color=PAL["blue"], lw=2.2, label="Reversible catalytic PROTAC (Hook collapse)")
    ax.plot(dt, deg_tcov, color=PAL["red"], lw=2.2, ls="-.", label="Irreversible target-covalent PROTAC")
    ax.plot(dt, deg_ecov, color=PAL["green"], lw=2.4, label="Covalent-E3 degrader (zero Hook effect)")
    ax.set_xscale("log")
    ax.set_ylim(-2, 104)
    ax.set_xlabel("Total degrader concentration Dt (nM)")
    ax.set_ylabel("24 h cellular target depletion (%)")
    ax.set_title("Covalent-Side Asymmetry: E3-Covalent Eliminates Hook Collapse")
    ax.legend(loc="lower right", frameon=True, framealpha=0.92)

    # (B) Catalytic Turnover Number (TON) vs Stoichiometric Trap TON = 1
    ax = axes[0, 1]
    badge(ax, "B")
    ax.plot(dt, ton_rev, color=PAL["blue"], lw=2.2, label="Reversible catalytic PROTAC (max TON=43.6)")
    ax.plot(dt, ton_ecov, color=PAL["green"], lw=2.2, label="Covalent-E3 degrader (max TON=20.6)")
    ax.plot(dt, ton_tcov, color=PAL["red"], lw=2.2, ls="-.", label="Target-covalent PROTAC (max TON=0.97 <= 1)")
    ax.axhline(1.0, color="#111827", lw=1.4, ls="--", label="Stoichiometric trap ceiling (TON = 1.0, Thm 5a)")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_ylim(1e-3, 100)
    ax.set_xlabel("Total degrader concentration Dt (nM)")
    ax.set_ylabel("24 h cumulative turnover number (TON = DeltaP / Dt)")
    ax.set_title("Target-Covalent Stoichiometric Trap vs E3-Covalent Catalysis")
    ax.legend(loc="upper right", frameon=True, framealpha=0.92)

    # (C) PRIDE PXD084368 Whole-Proteome E3 Competition Rescue Scatter
    ax = axes[1, 0]
    badge(ax, "C")
    pxd = m2["whole_proteome_e3_competition_PXD084368"]
    vs = pxd["volcano_subsample"]
    bx = np.array([r["l2fc_dtag"] for r in vs])
    by = np.array([r["l2fc_comp"] for r in vs])
    ax.scatter(bx, by, s=14, alpha=0.35, color=PAL["slate"], label="Background proteome (9,568 groups)")
    tops = pxd["top_depleted_and_rescued_proteins"]
    tx = np.array([r["log2FC_dTAG13_vs_untreated"] for r in tops])
    ty = np.array([r["log2FC_dTAG13_plus_lenalidomide_vs_untreated"] for r in tops])
    ax.scatter(tx, ty, s=42, color=PAL["red"], zorder=4, label="dTAG-13 depleted hits (FDR < 0.05)")
    lim = [-6.2, 2.0]
    ax.plot(lim, lim, color="#111827", ls="--", lw=1.1, label="No E3 rescue (y = x)")
    ax.axhline(0.0, color=PAL["green"], ls=":", lw=1.2, label="Complete rescue to untreated (y = 0)")
    ax.set_xlim(lim)
    ax.set_ylim(lim)
    ax.set_xlabel("log2FC (dTAG-13 PROTAC vs untreated)")
    ax.set_ylabel("log2FC (dTAG-13 + excess lenalidomide vs untreated)")
    ax.set_title(f"Whole-Proteome CRBN Competition Rescue (PXD084368, median {pxd['median_fractional_rescue_by_E3_competition']*100:.1f}%)")
    ax.legend(loc="lower right", frameon=True, framealpha=0.92)

    # (D) Top Depleted Proteins Paired Rescue Bars in PXD084368
    ax = axes[1, 1]
    badge(ax, "D")
    sub_tops = tops[:8][::-1]
    genes = [r["gene"].split(";")[0] for r in sub_tops]
    y_pos = np.arange(len(genes))
    v_dtag = [r["log2FC_dTAG13_vs_untreated"] for r in sub_tops]
    v_comp = [r["log2FC_dTAG13_plus_lenalidomide_vs_untreated"] for r in sub_tops]
    h = 0.36
    ax.barh(y_pos - h / 2, v_dtag, height=h, color=PAL["red"], label="dTAG-13 alone")
    ax.barh(y_pos + h / 2, v_comp, height=h, color=PAL["sky"], label="dTAG-13 + excess lenalidomide")
    ax.axvline(0.0, color="#111827", lw=0.9)
    ax.set_yticks(y_pos)
    ax.set_yticklabels(genes)
    ax.set_xlabel("Proteome abundance shift log2FC vs untreated (n=5/arm)")
    ax.set_title("CRBN Binding-Site Competition Attenuates PROTAC Depletion")
    ax.legend(loc="lower left", frameon=True, framealpha=0.92)

    save_all(fig, "F2_covalent_asymmetry_and_e3_competition")


def build_f3(m2, m4):
    fig, axes = plt.subplots(2, 2, figsize=(11.2, 8.2), constrained_layout=True)

    # (A) Processive N-Ubiquitin Proofreading Selectivity Amplification
    ax = axes[0, 0]
    badge(ax, "A")
    pr = m4["processive_ubiquitin_proofreading_pairs"]
    n_arr = np.array([r["N_ubiquitins"] for r in pr])
    sjf_sel = np.array([r["SJF_selectivity_ratio_6683_over_6696"] for r in pr])
    at1_sel = np.array([r["AT1_BD2_over_BD1_selectivity_ratio"] for r in pr])
    ax.plot(n_arr, sjf_sel, marker="o", lw=2.2, color=PAL["blue"], label="SJF-6683 (38s) / SJF-6696 (8s) on p38delta")
    ax.plot(n_arr, at1_sel, marker="s", lw=2.2, color=PAL["purple"], label="AT1 BRD4-BD2 (26s) / BD1 (0.8s)")
    ax.axvline(4, color=PAL["green"], ls="--", lw=1.3, label="Canonical K48 Ub4 commitment (N = 4)")
    ax.set_yscale("log")
    ax.set_xticks(n_arr)
    ax.set_xlabel("Required ubiquitin chain length N before dissociation")
    ax.set_ylabel("Commitment selectivity ratio pUbN(alpha2) / pUbN(alpha1)")
    ax.set_title("Super-Linear Processive Ubiquitin Proofreading (Theorem 6)")
    ax.legend(loc="upper left", frameon=True, framealpha=0.92)

    # (B) Empirical PROTAC-DB: Ternary Residence Time t1/2 vs Cellular DC50 & Dmax
    ax = axes[0, 1]
    badge(ax, "B")
    df_raw = pd.read_csv(os.path.join(CACHE_DIR, "protacdb_full.csv"), low_memory=False)
    from module2_tpd_datasets_and_validation import parse_positive_numeric, parse_percentage
    th = df_raw["t1/2 (s, Ternary complex)"].map(parse_positive_numeric)
    dc = df_raw["DC50 (nM)"].map(parse_positive_numeric)
    dm = df_raw["Dmax (%)"].map(parse_percentage)
    m_dc = th.notna() & dc.notna()
    m_dm = th.notna() & dm.notna()
    ax.scatter(
        th[m_dc], dc[m_dc], color=PAL["blue"], s=36, alpha=0.85,
        label=f"DC50 vs ternary t1/2 (n={int(m_dc.sum())}, rho=-0.609, p=0.0026)",
    )
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlabel("Observed ternary complex residence half-life t1/2 (s)")
    ax.set_ylabel("Observed cellular DC50 (nM, log scale)", color=PAL["blue"])
    ax2 = ax.twinx()
    ax2.spines["top"].set_visible(False)
    ax2.scatter(
        th[m_dm], dm[m_dm], color=PAL["red"], marker="^", s=40, alpha=0.85,
        label=f"Dmax vs ternary t1/2 (n={int(m_dm.sum())}, rho=+0.492, p=0.0236)",
    )
    ax2.set_ylabel("Observed cellular Dmax (%)", color=PAL["red"])
    ax2.set_ylim(0, 108)
    ax.set_title("Observed Ternary Residence Time Governs Potency & Depth")
    h1, l1 = ax.get_legend_handles_labels()
    h2, l2 = ax2.get_legend_handles_labels()
    ax.legend(h1 + h2, l1 + l2, loc="lower left", frameon=True, framealpha=0.90, fontsize=7.1)

    # (C) Theorem 7: Sabatier Catalytic Degrader Off-Rate Volcano
    ax = axes[1, 0]
    badge(ax, "C")
    vc = m4["sabatier_volcano_curves"]
    cols_v = [PAL["blue"], PAL["green"], PAL["orange"], PAL["red"]]
    for (k_key, item), col in zip(vc.items(), cols_v):
        ag = np.array(item["alpha_grid"])
        vg = np.array(item["v_curve_per_s"]) * 60.0  # per minute
        ax.plot(
            ag, vg, color=col, lw=2.1,
            label=f"N_ub={item['N_ub']} (peak alpha*={item['alpha_opt_exact']:.1f})",
        )
        ax.scatter([item["alpha_opt_exact"]], [item["v_max_per_s"] * 60.0], color=col, s=36, zorder=5)
    ax.set_xscale("log")
    ax.set_xlabel("Ternary cooperativity alpha (product release k_rel = k_off / alpha)")
    ax.set_ylabel("Steady-state catalytic turnover flux (cycles / min)")
    ax.set_title("Sabatier Off-Rate Volcano & Hyper-Stabilization Trapping (Thm 7)")
    ax.legend(loc="upper right", frameon=True, framealpha=0.92)

    # (D) Fischer Lab CRBN Molecular-Glue Selectivity (PRIDE PXD072306)
    ax = axes[1, 1]
    badge(ax, "D")
    fl = m2["fischerlab_crbn_molecular_glue_proteomics_PXD072306"]["bait_and_neosubstrate_quantification"]
    order_g = ["KAT2A;KAT2B", "KAT2A", "SUPT20H", "ATXN7L2", "TADA2B", "MBIP", "GSPT1", "WIZ", "DDB1", "CRBN"]
    order_g = [g for g in order_g if g in fl][::-1]
    vals = [fl[g]["log2FC_glue_vs_control"] for g in order_g]
    bar_cols = [PAL["green"] if v > 4.0 else PAL["slate"] for v in vals]
    ax.barh(np.arange(len(order_g)), vals, color=bar_cols, height=0.62)
    ax.axvline(0.0, color="#111827", lw=0.9)
    ax.axvline(2.0, color=PAL["red"], ls="--", lw=1.0, label="Recruitment threshold (log2FC = 2.0)")
    ax.set_yticks(np.arange(len(order_g)))
    ax.set_yticklabels(order_g)
    ax.set_xlabel("Flag-CRBN-DDB1 enrichment log2FC (glue vs control, PXD072306)")
    ax.set_title("Fischer Lab CRBN Glue Recruits KAT2A/SAGA (99.76% Proteome Spared)")
    ax.legend(loc="lower right", frameon=True, framealpha=0.92)

    save_all(fig, "F3_ubiquitin_proofreading_and_sabatier_volcano")


def build_f4(m3):
    fig, axes = plt.subplots(2, 2, figsize=(11.4, 8.4), constrained_layout=True)
    structs = sorted(m3["structures"], key=lambda r: r["alpha_cooperativity"])

    mod_color = {
        "PROTAC_repulsive": PAL["red"],
        "PROTAC_moderate": PAL["orange"],
        "PROTAC_cooperative": PAL["blue"],
        "PROTAC_macrocyclic": PAL["sky"],
        "Covalent_E3_degrader": PAL["green"],
        "Molecular_glue_G_loop": PAL["purple"],
        "Molecular_glue_C2H2_ZF": PAL["navy"],
    }

    # (A) Neo-interface heavy-atom contacts <=4.5 A across 16 PDB complexes
    ax = axes[0, 0]
    badge(ax, "A")
    short_deg = {
        "5T35": "MZ1", "6BOY": "dBET6", "6BN7": "dBET23", "6SIS": "MacroPROTAC-1",
        "7ZNT": "AT7", "7KHH": "Cmpd-9", "6HAX": "PROTAC-2", "6HAY": "PROTAC-1",
        "6HR2": "ACBI1", "6ZHC": "PROTAC-6", "6W7O": "Cmpd-17", "5FQD": "Lenalidomide",
        "6H0F": "Pomalidomide", "6UML": "Thalidomide", "5HXB": "CC-885", "8G46": "MMH2 (Cov-E3)",
    }
    labels = [f"{r['pdb_id']} ({short_deg.get(r['pdb_id'], r['degrader'])})" for r in structs]
    cts = [r["neo_interface_heavy_contacts_4p5A"] for r in structs]
    cols = [mod_color.get(r["modality"], PAL["slate"]) for r in structs]
    y_idx = np.arange(len(structs))
    ax.barh(y_idx, cts, color=cols, height=0.68)
    ax.set_yticks(y_idx)
    ax.set_yticklabels(labels, fontsize=7.4)
    ax.set_xlabel("Target-E3 neo-interface heavy-atom contacts <= 4.5 A")
    ax.set_title("16-PDB Ternary & Molecular-Glue Neo-Interface Contact Density")

    # (B) Neo-Interface Atomic Efficiency (Contacts per Ligand Heavy Atom)
    ax = axes[0, 1]
    badge(ax, "B")
    effs = [r["neo_contacts_per_ligand_heavy_atom"] for r in structs]
    alphas = [r["alpha_cooperativity"] for r in structs]
    custom_offsets = {
        "6BN7": (5, 4),
        "6BOY": (5, 4),
        "6W7O": (5, 4),
        "6HAY": (-12, 7),
        "6ZHC": (-10, -11),
        "6HAX": (-14, 8),
        "5T35": (-26, 6),
        "6SIS": (-26, -10),
        "7ZNT": (-4, 8),
        "7KHH": (5, 2),
        "6HR2": (5, -9),
        "6UML": (-28, 3),
        "8G46": (5, 3),
        "5FQD": (5, 2),
        "6H0F": (5, 2),
        "5HXB": (-28, 4),
    }
    for r, ef, al in zip(structs, effs, alphas):
        ax.scatter(
            al, ef, s=52, color=mod_color.get(r["modality"], PAL["slate"]),
            edgecolors="#111827", linewidths=0.5, zorder=4,
        )
        dx, dy = custom_offsets.get(r["pdb_id"], (4, 3))
        ax.annotate(
            r["pdb_id"], (al, ef),
            textcoords="offset points", xytext=(dx, dy),
            fontsize=7.0, fontweight="bold",
        )
    st = m3["neo_interface_vs_cooperativity_statistics"]
    ax.axhline(
        st["mean_neo_contacts_per_ligand_heavy_atom_PROTACs"],
        color=PAL["blue"], ls="--", lw=1.2,
        label=f"PROTAC mean = {st['mean_neo_contacts_per_ligand_heavy_atom_PROTACs']:.2f} contacts/atom",
    )
    ax.axhline(
        st["mean_neo_contacts_per_ligand_heavy_atom_Glues_and_CovE3"],
        color=PAL["purple"], ls="-.", lw=1.2,
        label=f"Glue/Cov-E3 mean = {st['mean_neo_contacts_per_ligand_heavy_atom_Glues_and_CovE3']:.2f} ({st['glue_vs_protac_contact_efficiency_fold']:.1f}x, p={st['glue_vs_protac_contact_efficiency_mannwhitney_p']:.4f})",
    )
    ax.set_xscale("log")
    ax.set_ylim(0, 10.2)
    ax.set_xlabel("Experimental cooperativity alpha (log scale)")
    ax.set_ylabel("Neo-interface contacts per degrader heavy atom")
    ax.set_title("Molecular Glues Achieve 3.5x Higher Neo-Interface Atomic Efficiency")
    ax.legend(loc="upper left", frameon=True, framealpha=0.92, fontsize=7.2)

    # (C) Exposed Target Lysines in 20-65 A E2~Ub Reach Zone
    ax = axes[1, 0]
    badge(ax, "C")
    ub_lys = [r["ub_zone_exposed_lysines_20_65A"] for r in structs]
    res_lys = [r["resolved_target_lysines"] for r in structs]
    ax.barh(y_idx, res_lys, color="#CBD5E1", height=0.68, label="Resolved construct Lysines")
    ax.barh(y_idx, ub_lys, color=PAL["green"], height=0.68, label="Solvent-exposed Lysines in 20-65 A E2~Ub zone")
    ax.set_yticks(y_idx)
    ax.set_yticklabels([r["pdb_id"] for r in structs], fontsize=7.5)
    ax.set_xlabel("Target Lysine count in solved ternary complex")
    ax.set_title("Surface-Exposed Target Lysines Accessible to E2~Ub Transfer")
    ax.legend(loc="lower right", frameon=True, framealpha=0.92)

    # (D) Construct Truncation Audit vs Canonical UniProt Full-Length Target
    ax = axes[1, 1]
    badge(ax, "D")
    cov_pct = [100.0 * r["target_sequence_coverage_fraction"] for r in structs]
    c_bars = [PAL["orange"] if r["is_truncated_domain_construct"] else PAL["blue"] for r in structs]
    ax.barh(y_idx, cov_pct, color=c_bars, height=0.68)
    ax.axvline(50.0, color=PAL["red"], ls="--", lw=1.2, label="50% sequence coverage cutoff (14/16 truncated)")
    ax.set_yticks(y_idx)
    ax.set_yticklabels([f"{r['pdb_id']} ({r['target_gene'].split()[0]})" for r in structs], fontsize=7.3)
    ax.set_xlim(0, 100)
    ax.set_xlabel("Resolved target coverage of canonical UniProt sequence (%)")
    ax.set_title("Construct Truncation Audit: Median 8.1% Full-Length Coverage")
    ax.legend(loc="lower right", frameon=True, framealpha=0.92)

    save_all(fig, "F4_pdb16_ternary_structural_audit")


def build_f5(m2):
    fig, axes = plt.subplots(2, 2, figsize=(11.2, 8.2), constrained_layout=True)
    df_raw = pd.read_csv(os.path.join(CACHE_DIR, "protacdb_full.csv"), low_memory=False)

    # (A) Beyond-Rule-of-5 MW vs TPSA across 15,502 PROTAC-DB records
    ax = axes[0, 0]
    badge(ax, "A")
    mw = pd.to_numeric(df_raw["Molecular Weight"], errors="coerce")
    tpsa = pd.to_numeric(df_raw["Topological Polar Surface Area"], errors="coerce")
    e3 = df_raw["E3 ligase"].astype(str)
    for ename, col, al in [("CRBN", PAL["blue"], 0.18), ("VHL", PAL["green"], 0.22), ("cIAP1", PAL["orange"], 0.55), ("DCAF16", PAL["red"], 0.85)]:
        m = (e3 == ename) & mw.notna() & tpsa.notna()
        ax.scatter(mw[m], tpsa[m], s=10 if ename in ("CRBN", "VHL") else 24, alpha=al, color=col, label=f"{ename} (n={int(m.sum()):,})")
    ax.axvline(700.0, color="#111827", ls="--", lw=1.0, label="bRo5 MW = 700 Da (93.8% above)")
    ax.axhline(140.0, color=PAL["red"], ls=":", lw=1.1, label="TPSA = 140 A^2 (91.8% above)")
    ax.set_xlim(350, 1750)
    ax.set_ylim(40, 420)
    ax.set_xlabel("Molecular Weight (Da)")
    ax.set_ylabel("Topological Polar Surface Area (A^2)")
    ax.set_title("PROTAC-DB (15,502 Records) Beyond-Rule-of-5 Chemical Space")
    ax.legend(loc="upper left", frameon=True, framealpha=0.92, fontsize=7.2)

    # (B) E3 Ligase Family Cellular Potency Stratification
    ax = axes[0, 1]
    badge(ax, "B")
    e3s = m2["e3_family_stratification"]
    fams = ["CRBN", "VHL", "IAP_family", "Other_E3", "Covalent_E3", "MDM2"]
    fams = [f for f in fams if f in e3s]
    meds = [e3s[f]["median_dc50_nM"] for f in fams]
    q25 = [e3s[f]["iqr_dc50_nM"][0] for f in fams]
    q75 = [e3s[f]["iqr_dc50_nM"][1] for f in fams]
    x_i = np.arange(len(fams))
    yerr_low = np.maximum(np.array(meds) - np.array(q25), 0.0)
    yerr_hi = np.maximum(np.array(q75) - np.array(meds), 0.0)
    ax.bar(x_i, meds, color=[PAL["blue"], PAL["green"], PAL["orange"], PAL["slate"], PAL["purple"], PAL["red"]][:len(fams)], width=0.58, alpha=0.88)
    ax.errorbar(x_i, meds, yerr=[yerr_low, yerr_hi], fmt="none", ecolor="#111827", capsize=4, lw=1.2)
    ax.set_yscale("log")
    ax.set_xticks(x_i)
    ax.set_xticklabels([f.replace("_family", "").replace("_", "\n") for f in fams])
    ax.set_ylabel("Cellular DC50 median & IQR (nM, log scale)")
    ax.set_title("Cellular Potency Stratification Across E3 Ligase Families")

    # (C) Caco-2 Passive Permeability vs Active Efflux Ratio (B2A / A2B)
    ax = axes[1, 0]
    badge(ax, "C")
    from module2_tpd_datasets_and_validation import parse_positive_numeric
    a2b = df_raw["Caco-2 A2B Papp (nm/s, Permeability)"].map(parse_positive_numeric)
    b2a = df_raw["Caco-2 B2A Papp (nm/s, Permeability)"].map(parse_positive_numeric)
    mp = a2b.notna() & b2a.notna() & (a2b > 0) & (b2a > 0)
    eff = (b2a[mp] / a2b[mp]).to_numpy(dtype=float)
    ax.scatter(a2b[mp], eff, s=36, color=PAL["purple"], alpha=0.8, edgecolors="#111827", linewidths=0.5)
    ax.axhline(2.0, color=PAL["red"], ls="--", lw=1.2, label="Active efflux threshold B2A/A2B = 2.0 (59.6% above)")
    ax.axhline(float(np.median(eff)), color=PAL["navy"], ls=":", lw=1.3, label=f"Median efflux ratio = {np.median(eff):.2f}x (n={len(eff)})")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlabel("Caco-2 apical-to-basolateral Papp A2B (nm/s)")
    ax.set_ylabel("Caco-2 efflux ratio (Papp B2A / Papp A2B)")
    ax.set_title("Permeability & Transporter Efflux Shift Cellular Hook Onset")
    ax.legend(loc="upper right", frameon=True, framealpha=0.92, fontsize=7.3)

    # (D) Out-of-Scaffold GroupKFold Generalization vs 1,000-Permutation Null Red-Team
    ax = axes[1, 1]
    badge(ax, "D")
    ho = m2["out_of_scaffold_holdout_and_permutation_redteam"]
    models = ["Permuted\nNull (95%)", "Ridge\n(GroupKFold)", "GradBoost\n(GroupKFold)", "RandomForest\n(GroupKFold)"]
    rhos = [
        ho["permutation_null_95pct_abs_rho"],
        ho["ridge_oof_spearman_rho"],
        ho["gbr_oof_spearman_rho"],
        ho["random_forest_oof_spearman_rho"],
    ]
    bcols = [PAL["slate"], PAL["sky"], PAL["green"], PAL["blue"]]
    bars = ax.bar(np.arange(len(models)), rhos, color=bcols, width=0.55)
    for b, val in zip(bars, rhos):
        ax.text(b.get_x() + b.get_width() / 2.0, val + 0.012, f"{val:.3f}", ha="center", va="bottom", fontsize=8.0, fontweight="bold")
    ax.set_ylim(0, 0.50)
    ax.set_xticks(np.arange(len(models)))
    ax.set_xticklabels(models)
    ax.set_ylabel("Out-of-scaffold Spearman rho (pDC50)")
    ax.set_title(f"Disjoint-Target Holdout ({ho['n_clean_records']:,} PROTACs, {ho['n_unique_uniprot_scaffolds']} Scaffolds, p=0.001)")

    save_all(fig, "F5_protacdb_atlas_permeability_and_redteam")


def build_f6(m5):
    fig, axes = plt.subplots(2, 2, figsize=(11.4, 8.4), constrained_layout=True)

    # (A) Biophysical Caco-2 Active Efflux Calibration & Chameleonic Window
    ax = axes[0, 0]
    badge(ax, "A")
    df_raw = pd.read_csv(os.path.join(CACHE_DIR, "protacdb_full.csv"), low_memory=False)
    from module5_efflux_permeability_cellular_rescue import engineer_transport_features
    from module2_tpd_datasets_and_validation import parse_positive_numeric
    dfd = engineer_transport_features(df_raw)
    dfd["a2b"] = dfd["Caco-2 A2B Papp (nm/s, Permeability)"].map(parse_positive_numeric)
    dfd["b2a"] = dfd["Caco-2 B2A Papp (nm/s, Permeability)"].map(parse_positive_numeric)
    dfd["reff"] = dfd["b2a"] / dfd["a2b"]
    t_feats = [
        "Hydrogen Bond Donor Count", "Topological Polar Surface Area",
        "Rotatable Bond Count", "Ring Count", "Molecular Weight",
        "XLogP3", "chameleonic_folding_index",
    ]
    sub_c = dfd.dropna(subset=["reff", "a2b"] + t_feats).copy()
    is_cham = (sub_c["Hydrogen Bond Donor Count"] <= 3) & (sub_c["Rotatable Bond Count"] <= 16)
    ax.scatter(
        sub_c.loc[~is_cham, "Ring Count"] / np.maximum(1.0, sub_c.loc[~is_cham, "Rotatable Bond Count"]),
        sub_c.loc[~is_cham, "reff"],
        s=44, color=PAL["red"], alpha=0.82, edgecolors="#111827", linewidths=0.5,
        label=f"Non-chameleonic (n={int((~is_cham).sum())}, med={sub_c.loc[~is_cham,'reff'].median():.1f}x)",
    )
    ax.scatter(
        sub_c.loc[is_cham, "Ring Count"] / np.maximum(1.0, sub_c.loc[is_cham, "Rotatable Bond Count"]),
        sub_c.loc[is_cham, "reff"],
        s=50, color=PAL["green"], marker="D", alpha=0.90, edgecolors="#111827", linewidths=0.5,
        label=f"Chameleonic HBD<=3, Nrot<=16 (n={int(is_cham.sum())}, med={sub_c.loc[is_cham,'reff'].median():.2f}x)",
    )
    ax.axhline(2.0, color="#111827", ls="--", lw=1.1, label="P-gp efflux threshold R_eff = 2.0")
    cal = m5["caco2_pampa_biophysical_calibration"]
    ax.text(
        0.04, 0.06,
        f"5-fold CV log10(R_eff): rho = {cal['cv5_spearman_rho_log10_Reff']:.3f} (p = 7.2e-11)\n"
        f"Chameleonic efflux reduction: {cal['chameleonic_window_in_caco2_HBD_le_3_Nrot_le_16']['fold_efflux_reduction']:.1f}x (p = 4.3e-4)",
        transform=ax.transAxes, fontsize=7.6,
        bbox={"boxstyle": "round,pad=0.3", "facecolor": "#F8FAFC", "edgecolor": "#CBD5E1"},
    )
    ax.set_yscale("log")
    ax.set_ylim(0.2, 800)
    ax.set_xlabel("Scaffold cyclic pre-organization ratio (Rings / Rotatable Bonds)")
    ax.set_ylabel("Observed Caco-2 efflux ratio R_eff = B2A / A2B")
    ax.set_title("Biophysical Caco-2 Efflux Calibration & Chameleonic Rescue (Thm 10)")
    ax.legend(loc="upper right", frameon=True, framealpha=0.92, fontsize=7.2)

    # (B) Closing the Biochemical-to-Cellular DC50 Gap (Caco-2-Disjoint Cohort, n=257)
    ax = axes[0, 1]
    badge(ax, "B")
    cd = m5["paired_biochem_plus_transport_dc50_rescue"]["caco2_disjoint_paired"]
    stages = [
        "Binary Target\nKp Alone",
        "Biochemical\nsqrt(Kp*Ke)\n(Thm 2)",
        "Disjoint-Target\nGroupKFold\nJoint",
        "Zero-Refit\nsqrt(Kp*Ke)*R_eff\n(Thm 9a)",
    ]
    r2_vals = [
        100.0 * cd["binary_Kp_only_pearson_r2"],
        100.0 * cd["biochem_sqrt_KpKe_only_pearson_r2"],
        100.0 * cd["groupkfold5_joint_biochem_plus_transport_pearson_r2"],
        100.0 * cd["zero_refit_dstar_times_Reff_caco2_pearson_r2"],
    ]
    rho_vals = [
        cd["binary_Kp_only_spearman_rho"],
        cd["biochem_sqrt_KpKe_only_spearman_rho"],
        cd["groupkfold5_joint_biochem_plus_transport_spearman_rho"],
        cd["zero_refit_dstar_times_Reff_caco2_spearman_rho"],
    ]
    bcols = [PAL["slate"], PAL["sky"], PAL["blue"], PAL["green"]]
    bars = ax.bar(np.arange(len(stages)), r2_vals, color=bcols, width=0.56)
    for b, r2v, rhv in zip(bars, r2_vals, rho_vals):
        ax.text(
            b.get_x() + b.get_width() / 2.0, r2v + 0.8,
            f"R^2={r2v:.1f}%\n(rho={rhv:.3f})",
            ha="center", va="bottom", fontsize=7.5, fontweight="bold",
        )
    ax.set_ylim(0, 46.5)
    ax.set_xticks(np.arange(len(stages)))
    ax.set_xticklabels(stages, fontsize=7.7)
    ax.set_ylabel("Explained cellular log10(DC50) variance R^2 (%)")
    ax.set_title(f"Efflux Shift Closes Cellular DC50 Gap (Caco-2-Disjoint n={cd['n_records']})")

    # (C) 194-Disjoint-Scaffold Ablation Benchmark (n=2,441 PROTACs)
    ax = axes[1, 0]
    badge(ax, "C")
    ab = m5["scaffold_disjoint_194_ablation_benchmark"]
    ab_names = [
        "1000x Perm\nNull (95%)",
        "E3 Class\nOnly (2)",
        "Basic MW +\nLogP (3)",
        "Full Transport\n+ Linker (21)",
        "Thm 9-10 Efflux &\nChameleonic (5)",
    ]
    ab_rhos = [
        ab["permutation_1000_null_95pct_abs_rho"],
        ab["E3_class_only"]["oof_spearman_rho"],
        ab["Basic_MW_LogP_only"]["oof_spearman_rho"],
        ab["Full_Theorem9_10_Transport_Linker_E3"]["oof_spearman_rho"],
        ab["Chameleonic_Efflux_Caco2_Index_only"]["oof_spearman_rho"],
    ]
    ab_cols = [PAL["slate"], PAL["orange"], PAL["sky"], PAL["blue"], PAL["green"]]
    bars_c = ax.bar(np.arange(len(ab_names)), ab_rhos, color=ab_cols, width=0.56)
    for b, val in zip(bars_c, ab_rhos):
        ax.text(
            b.get_x() + b.get_width() / 2.0, val + 0.012,
            f"{val:.3f}", ha="center", va="bottom", fontsize=7.9, fontweight="bold",
        )
    ax.set_ylim(0, 0.54)
    ax.set_xticks(np.arange(len(ab_names)))
    ax.set_xticklabels(ab_names, fontsize=7.5)
    ax.set_ylabel("5-fold Disjoint-Target GroupKFold Spearman rho")
    ax.set_title(f"194-Disjoint-Scaffold Feature Ablation (n={ab['n_compounds']:,}, p=4.2e-131)")

    # (D) Theorem 9c Solubility-Efflux Clipping Wall & Chameleonic Cellular Rescue (n=3,984)
    ax = axes[1, 1]
    badge(ax, "D")
    cl = m5["bRo5_solubility_efflux_clipping_and_chameleonic_rescue"]
    qs = cl["zero_refit_clipping_wall_quartiles"]
    ch = cl["theorem10_chameleonic_regime_cellular_validation"]
    cats = [
        "Clip Wall Q1\n(Low Barrier)",
        "Clip Wall Q2\n(Moderate)",
        "Clip Wall Q3\n(High Barrier)",
        "Chameleonic\n(HBD<=3,Nrot<=16)",
        "Non-Chameleonic\n(Exposed bRo5)",
    ]
    c_rates = [
        100.0 * qs[0]["collapse_rate_Dmax_lt_50pct"],
        100.0 * qs[1]["collapse_rate_Dmax_lt_50pct"],
        100.0 * qs[2]["collapse_rate_Dmax_lt_50pct"],
        100.0 * ch["collapse_rate_chameleonic"],
        100.0 * ch["collapse_rate_non_chameleonic"],
    ]
    med_depths = [
        qs[0]["median_deg_depth_pct"],
        qs[1]["median_deg_depth_pct"],
        qs[2]["median_deg_depth_pct"],
        ch["median_deg_depth_chameleonic_pct"],
        ch["median_deg_depth_non_chameleonic_pct"],
    ]
    d_cols = [PAL["sky"], PAL["blue"], PAL["red"], PAL["green"], PAL["orange"]]
    bars_d = ax.bar(np.arange(len(cats)), c_rates, color=d_cols, width=0.56)
    for b, cr, md in zip(bars_d, c_rates, med_depths):
        ax.text(
            b.get_x() + b.get_width() / 2.0, cr + 1.0,
            f"{cr:.1f}%\n(Dmax {md:.0f}%)",
            ha="center", va="bottom", fontsize=7.2, fontweight="bold",
        )
    ax.set_ylim(0, 60)
    ax.set_xticks(np.arange(len(cats)))
    ax.set_xticklabels(cats, fontsize=7.2)
    ax.set_ylabel("Cellular Dmax < 50% collapse rate (%)")
    ax.set_title("bRo5 Solubility-Efflux Clipping Wall & Chameleonic Dmax Rescue (n=3,984)")

    save_all(fig, "F6_efflux_chameleonic_rescue_and_clipping_wall")


def main():
    import sys
    sys.path.insert(0, os.path.dirname(__file__))
    m2 = load_res("module2_tpd_datasets_and_validation.json")
    m3 = load_res("module3_pdb_audit.json")
    m4 = load_res("module4_kinetic_and_covalent_regimes.json")
    m5 = load_res("module5_efflux_permeability_cellular_rescue.json")
    print("[Figures] Rendering F1..F6 in PDF, SVG, and PNG formats...")
    build_f1(m2, m4)
    build_f2(m2, m4)
    build_f3(m2, m4)
    build_f4(m3)
    build_f5(m2)
    build_f6(m5)
    print("[Figures] Complete.")


if __name__ == "__main__":
    main()
