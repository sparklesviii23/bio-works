#!/usr/bin/env python3
"""Generate 5 publication-grade multi-panel figures (F1..F5 in PDF, SVG, and PNG).

Reads verified study JSON outputs from results/module1..module4 and writes:
  - figures/F1_thorneley_lowe_ratchet_and_hyperbaric_bounds.{pdf,svg,png}
  - figures/F2_isozyme_superadditive_waste_and_temperature.{pdf,svg,png}
  - figures/F3_pdb16_cofactor_invariance_and_fesii_gating.{pdf,svg,png}
  - figures/F4_uniprot15k_diazotroph_evolutionary_atlas.{pdf,svg,png}
  - figures/F5_aerobic_chloroplast_mitochondria_feasibility.{pdf,svg,png}
  - figures/F6_nifb_biogenesis_sasa_and_mitochondrial_rescue.{pdf,svg,png}

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
RESULTS_DIR = ROOT / "results"
FIG_DIR = ROOT / "figures"
FIG_DIR.mkdir(parents=True, exist_ok=True)

# Okabe-Ito colorblind-safe publication palette
COL_MO = "#0072B2"
COL_V = "#E69F00"
COL_FE = "#D55E00"
COL_TEAL = "#009E73"
COL_PURP = "#CC79A7"
COL_SLATE = "#334155"
COL_GRAY = "#94A3B8"

plt.rcParams.update({
    "font.family": "sans-serif",
    "font.sans-serif": ["DejaVu Sans", "Arial", "Helvetica"],
    "font.size": 9.0,
    "axes.titlesize": 10.0,
    "axes.titleweight": "bold",
    "axes.labelsize": 9.0,
    "xtick.labelsize": 8.0,
    "ytick.labelsize": 8.0,
    "legend.fontsize": 7.8,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "savefig.dpi": 220,
})


def save_all_formats(fig: plt.Figure, stem: str) -> None:
    for ext in ("pdf", "svg", "png"):
        fig.savefig(FIG_DIR / f"{stem}.{ext}", bbox_inches="tight")
    plt.close(fig)


def build_f1(m1: dict, m2: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.2, 4.3), constrained_layout=True)

    # Panel A: Theorem 1 Exact Triple-Product Surface ATP/N2 = 12 + 4*(1+a)*(1+b)*(1+c)
    ax = axes[0]
    early_grid = np.linspace(1.0, 3.6, 120)
    c_grid = np.linspace(0.0, 2.0, 120)
    EG, CG = np.meshgrid(early_grid, c_grid)
    ATP_Z = 12.0 + 4.0 * EG * (1.0 + CG)
    cf = ax.contourf(EG, CG, ATP_Z, levels=[16, 18, 20, 24, 28, 34, 42, 55], cmap="YlGnBu")
    cbar = fig.colorbar(cf, ax=ax, pad=0.02)
    cbar.set_label("MgATP per N$_2$ fixed (2 ATP / e$^-$)")

    iso_dec = m2["isozyme_thorneley_lowe_decomposition"]
    pts = [
        ("MoFe (1 atm)", iso_dec["MoFe"]["early_leak_product_1pa_1pb"], iso_dec["MoFe"]["c_branch_1atm"], COL_MO, (8, 8)),
        ("VFe (1 atm)", iso_dec["VFe"]["early_leak_product_1pa_1pb"], iso_dec["VFe"]["c_branch_1atm"], COL_V, (-55, 10)),
        ("FeFe (1 atm)", iso_dec["FeFe"]["early_leak_product_1pa_1pb"], iso_dec["FeFe"]["c_branch_1atm"], COL_FE, (-50, -16)),
        ("MoFe (50 atm)", 1.1265, 1.0 / (5.1 * 50.0), COL_TEAL, (8, -4)),
    ]
    for lbl, x, y, col, off in pts:
        ax.scatter([x], [y], s=58, color=col, edgecolor="white", linewidth=1.2, zorder=5)
        ax.annotate(lbl, (x, y), xytext=off, textcoords="offset points", fontsize=7.6, fontweight="bold",
                    color="#0F172A", bbox=dict(boxstyle="round,pad=0.18", fc="white", ec=col, alpha=0.9))
    ax.set_xlabel("Pre-$E_4$ leak factor $(1+a)(1+b)$")
    ax.set_ylabel("$E_4$ reductive-elim. leak $c = k_{L4}/k_{\\mathrm{commit}}$")
    ax.set_title("A. Thm. 1 Triple-Product Stoichiometry Landscape")

    # Panel B: Theorem 2 Hyperbaric p_N2 Titration & Simpson-Burris Floor
    ax = axes[1]
    p_dense = np.logspace(np.log10(0.03), np.log10(55.0), 200)
    for iso, col, ls in [("MoFe", COL_MO, "-"), ("VFe", COL_V, "--"), ("FeFe", COL_FE, "-.")]:
        ef = iso_dec[iso]["early_leak_product_1pa_1pb"]
        kr = iso_dec[iso]["kre_over_kHP_per_atm_PMID30183278"]
        y = ef * (1.0 + 1.0 / (kr * p_dense))
        ax.plot(p_dense, y, color=col, lw=2.2, ls=ls, label=f"{iso} Thm. 1–2 ($k_{{re}}/k_{{HP}}={kr}$)")

    ax.axhline(1.0, color="#0F172A", lw=1.3, ls=":", label="Obligate 1:1 H$_2$/N$_2$ ratchet floor")
    # Observed empirical points
    ax.scatter([50.0], [m2["simpson_burris_50atm_PMID6585956"]["H2_per_N2_observed"]], color=COL_MO, marker="*", s=110, zorder=6,
               label="Simpson & Burris 50 atm (1.13)")
    ax.scatter([3.35], [m2["dilworth_eady_hyperbaric_PMID8424785"]["VFe_limiting_H2_per_N2"]], color=COL_V, marker="D", s=52, zorder=6,
               label="Dilworth & Eady 3.35 atm VFe (3.50)")
    ax.scatter([1.0], [iso_dec["MoFe"]["H2_per_N2_1atm_observed"]], color=COL_MO, marker="o", s=50, zorder=6)
    ax.scatter([1.0], [iso_dec["VFe"]["H2_per_N2_1atm_observed"]], color=COL_V, marker="s", s=50, zorder=6)
    ax.errorbar([1.0], [m2["clean_FeFe_summary_PMC9310841"]["H2_per_N2_1atm_mean"]],
                yerr=[m2["clean_FeFe_summary_PMC9310841"]["H2_per_N2_1atm_sd"]],
                fmt="^", color=COL_FE, markersize=7, capsize=3, zorder=6, label="PMC9310841 FeFe 1 atm (4.90±0.42)")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_ylim(0.85, 35.0)
    ax.set_xlabel("Dinitrogen partial pressure $p_{\\mathrm{N}_2}$ (atm)")
    ax.set_ylabel("Evolved $\\mathrm{H}_2 / \\mathrm{N}_2$ molar ratio")
    ax.set_title("B. Thm. 2 Hyperbaric $p_{\\mathrm{N}_2}$ Saturation & Early Floor")
    ax.legend(loc="upper right", frameon=True, framealpha=0.92, fontsize=7.1)

    # Panel C: Theorem 4 Selective H2 Competitive Inhibition vs E2-Acetylene Invariance
    ax = axes[2]
    p_h2 = np.linspace(0.0, 1.5, 100)
    # Using canonical MoFe 1 atm N2 with k_rev / k_e = 1.8 atm^-1
    ef_mo = iso_dec["MoFe"]["early_leak_product_1pa_1pb"]
    c_mo_h2 = (1.0 / 5.1) * (1.0 + 1.8 * p_h2)
    f_nh3_h2 = 100.0 * 3.0 / (3.0 + ef_mo * (1.0 + c_mo_h2))
    f_c2h4_h2 = np.full_like(p_h2, 91.5)  # E2-intercepted C2H2 invariant to p_H2
    hd_flux_n2 = 100.0 * (2.0 * 1.8 * p_h2) / (1.0 + 1.8 * p_h2) * 0.42
    hd_flux_ar = np.zeros_like(p_h2)

    ax.plot(p_h2, f_nh3_h2, color=COL_MO, lw=2.2, label="N$_2 \\to 2\\,$NH$_3$ e$^-$ allocation ($E_4$ inhibited)")
    ax.plot(p_h2, f_c2h4_h2, color=COL_TEAL, lw=2.2, ls="--", label="C$_2$H$_2 \\to$ C$_2$H$_4$ e$^-$ allocation ($E_2$ invariant)")
    ax.plot(p_h2, hd_flux_n2, color=COL_PURP, lw=2.0, ls="-.", label="2 HD via D$_2$ reversal (+1 atm N$_2$)")
    ax.plot(p_h2, hd_flux_ar, color=COL_GRAY, lw=1.8, ls=":", label="HD under Ar ($p_{\\mathrm{N}_2}=0 \\Rightarrow 0$)")
    ax.set_ylim(-4, 103)
    ax.set_xlabel("Competing $p_{\\mathrm{H}_2}$ or $p_{\\mathrm{D}_2}$ partial pressure (atm)")
    ax.set_ylabel("Electron flux share (%)")
    ax.set_title("C. Thm. 4 Selective $E_4$ H$_2$ Inhibition & 2:1 HD Gate")
    ax.legend(loc="center right", frameon=True, framealpha=0.92, fontsize=7.1)

    save_all_formats(fig, "F1_thorneley_lowe_ratchet_and_hyperbaric_bounds")


def build_f2(m2: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.2, 4.3), constrained_layout=True)

    # Panel A: Theorem 3 Super-Additive Waste Amplification Decomposition
    ax = axes[0]
    iso_dec = m2["isozyme_thorneley_lowe_decomposition"]
    cats = ["MoFe\n(NifDK)", "VFe\n(VnfDGK)", "FeFe\n(AnfDGK)", "FeFe+5μM V\n(misincorp.)"]
    base_16 = np.array([16.0, 16.0, 16.0, 16.0])
    v_mis_r = m2["clean_FeFe_summary_PMC9310841"]["V_misincorporated_DJ2241_H2_per_N2"]  # 13.6
    # For V-misincorporated DJ2241, keep clean FeFe early factor 2.130 => c_mis = 13.6 / 2.130 - 1 = 5.385
    ef_fe = iso_dec["FeFe"]["early_leak_product_1pa_1pb"]
    a_fe = math.sqrt(ef_fe) - 1.0
    c_mis = v_mis_r / ef_fe - 1.0
    add_mis = 4.0 * (2 * a_fe + c_mis)
    cross_mis = 4.0 * ((v_mis_r - 1.0) - (2 * a_fe + c_mis))

    additive_atp = np.array([
        4.0 * iso_dec["MoFe"]["additive_single_stage_H2_waste"],
        4.0 * iso_dec["VFe"]["additive_single_stage_H2_waste"],
        4.0 * iso_dec["FeFe"]["additive_single_stage_H2_waste"],
        add_mis,
    ])
    cross_atp = np.array([
        iso_dec["MoFe"]["superadditive_cross_ATP_penalty"],
        iso_dec["VFe"]["superadditive_cross_ATP_penalty"],
        iso_dec["FeFe"]["superadditive_cross_ATP_penalty"],
        cross_mis,
    ])

    x = np.arange(len(cats))
    ax.bar(x, base_16, width=0.56, color=COL_SLATE, label="Obligate 16-MgATP ratchet floor")
    ax.bar(x, additive_atp, width=0.56, bottom=base_16, color=COL_MO, label="Additive stage leaks $4(a+b+c)$")
    ax.bar(x, cross_atp, width=0.56, bottom=base_16 + additive_atp, color=COL_FE,
           label="Thm. 3 super-additive epistasis $4(ab+ac+bc+abc)$")
    totals = base_16 + additive_atp + cross_atp
    for xi, tot, cr in zip(x, totals, cross_atp):
        pct_cr = 100.0 * cr / max(1e-9, tot - 16.0)
        ax.text(xi, tot + 1.1, f"{tot:.1f} ATP\n({pct_cr:.0f}% cross)", ha="center", va="bottom", fontsize=7.4, fontweight="bold")
    ax.set_xticks(x, cats)
    ax.set_ylim(0, 78)
    ax.set_ylabel("Total MgATP hydrolyzed per N$_2$ fixed")
    ax.set_title("A. Thm. 3 Super-Additive Isozyme ATP Amplification")
    ax.legend(loc="upper left", frameon=True, fontsize=7.1)

    # Panel B: PMC11913218 Active-Face Gatekeeper alpha-70Val Perturbation Volcano
    ax = axes[1]
    grows = m2["pmc11913218_gatekeeper_rows"]
    wt_mo_atps = [r["ATP_per_N2_2ATP_per_e"] for r in grows if r["isozyme"] == "MoFe" and r["mutation"] == "WT"]
    v70i = next(r for r in grows if "70VI" in r["mutation"])
    v70a = next(r for r in grows if "70VA" in r["mutation"])
    vfe_wt = next(r for r in grows if r["isozyme"] == "VFe")

    labels_b = [
        "MoFe WT\nhigh-flux\n(0.45 nm)",
        "MoFe WT\nstd-flux\n(0.45 nm)",
        "MoFe α-V70I\nnarrow gate\n(0.38 nm)",
        "MoFe α-V70A\nwide gate\n(0.55 nm)",
        "VFe WT\nCA11.70\n(0.45 nm)",
    ]
    atps_b = [
        min(wt_mo_atps),
        float(np.mean(wt_mo_atps[0:2])),
        v70i["ATP_per_N2_2ATP_per_e"],
        v70a["ATP_per_N2_2ATP_per_e"],
        vfe_wt["ATP_per_N2_2ATP_per_e"],
    ]
    cols_b = [COL_MO, "#3B82F6", COL_FE, "#EA580C", COL_V]

    xb = np.arange(len(labels_b))
    bars = ax.bar(xb, atps_b, width=0.54, color=cols_b, edgecolor="#0F172A", linewidth=0.7)
    ax.axhline(16.0, color="#0F172A", ls=":", lw=1.2, label="16-ATP theoretical floor")
    for b, val in zip(bars, atps_b):
        ax.text(b.get_x() + b.get_width() / 2, val + 1.6, f"{val:.1f}", ha="center", va="bottom", fontsize=7.8, fontweight="bold")
    ax.set_xticks(xb, labels_b, fontsize=7.4)
    ax.set_ylim(0, 116)
    ax.set_ylabel("Observed MgATP / N$_2$ (1 atm N$_2$, PMC11913218)")
    ax.set_title("B. $\\alpha$-70Val Gate Width Optimum vs. Hydride Loss")
    ax.legend(loc="upper left", frameon=True)

    # Panel C: PMC13812686 Temperature-Dependent (10-50 degC) MoFe vs VFe Turnover & N2/Ar Suppression
    ax = axes[2]
    trows = m2["temperature_arrhenius_PMC13812686"]["rows"]
    temps = [r["temp_C"] for r in trows]
    ax.errorbar(temps, [r["MoFe_TOF_e_Ar_s"] for r in trows], yerr=[r["MoFe_TOF_e_Ar_sd"] for r in trows],
                fmt="o-", color=COL_MO, lw=2.0, capsize=3, label="MoFe 1 atm Ar ($E_a=65.4$ kJ/mol)")
    ax.errorbar(temps, [r["MoFe_TOF_e_1atmN2_s"] for r in trows], yerr=[r["MoFe_TOF_e_1atmN2_sd"] for r in trows],
                fmt="o--", color=COL_MO, lw=1.7, mfc="white", capsize=3, label="MoFe 1 atm N$_2$ (N$_2$/Ar $\\approx 0.74$)")
    ax.errorbar(temps, [r["VFe_TOF_e_Ar_s"] for r in trows], yerr=[r["VFe_TOF_e_Ar_sd"] for r in trows],
                fmt="s-", color=COL_V, lw=2.0, capsize=3, label="VFe 1 atm Ar ($E_a=76.9$ kJ/mol)")
    ax.errorbar(temps, [r["VFe_TOF_e_1atmN2_s"] for r in trows], yerr=[r["VFe_TOF_e_1atmN2_sd"] for r in trows],
                fmt="s--", color=COL_V, lw=1.7, mfc="white", capsize=3, label="VFe 1 atm N$_2$ (50 °C uncoupled: 0.99)")
    ax.annotate("VFe 50 °C thermal\nN$_2$-uncoupling\n(N$_2$/Ar = 0.988)", xy=(50, 56.7), xytext=(31.5, 11.5),
                arrowprops=dict(arrowstyle="->", color=COL_FE, lw=1.2, connectionstyle="arc3,rad=-0.18"),
                fontsize=7.4, fontweight="bold", color=COL_FE,
                bbox=dict(boxstyle="round,pad=0.22", fc="white", ec=COL_FE, alpha=0.92))
    ax.set_xlabel("Assay temperature (°C, PMC13812686)")
    ax.set_ylabel("Total electron TOF ($\\mathrm{e}^-\\,\\mathrm{s}^{-1}$)")
    ax.set_title("C. Paired 10–50 °C MoFe vs. VFe Electron Flux")
    ax.legend(loc="upper left", frameon=True, fontsize=7.1)

    save_all_formats(fig, "F2_isozyme_superadditive_waste_and_temperature")


def build_f3(m3: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.4, 4.4), constrained_layout=True)

    # Panel A: 16-PDB Active-Site Core Invariance (Fe2-Fe6 & Interstitial C-Fe across all 16 structures)
    ax = axes[0]
    structs = m3["structures"]
    col_map = {"MoFe": COL_MO, "VFe": COL_V, "FeFe": COL_FE}
    yp = np.arange(len(structs))
    fe26 = [s["fe2_fe6_A"] for s in structs]
    cfe = [s["c_to_prism_fe_mean_A"] if s["c_to_prism_fe_mean_A"] is not None else np.nan for s in structs]
    pcols = [col_map[s["isozyme"]] for s in structs]

    ax.scatter(fe26, yp, c=pcols, s=52, marker="o", label="Fe2–Fe6 active face (Å)", zorder=4)
    ax.scatter(cfe, yp, c=pcols, s=46, marker="D", edgecolor="#0F172A", linewidth=0.6,
               label="Interstitial C/N–Fe prism mean (Å)", zorder=4)
    ax.axvline(2.58, color=COL_GRAY, ls="--", lw=1.0)
    ax.axvline(2.00, color=COL_GRAY, ls=":", lw=1.0)
    ax.set_yticks(yp, [f"{s['pdb']} ({s['isozyme']}, {s['resolution_A']:.2f}Å)" for s in structs], fontsize=7.2)
    ax.invert_yaxis()
    ax.set_xlim(1.82, 2.82)
    ax.set_xlabel("Atomic inter-nuclear distance (Å)")
    ax.set_title("A. 16-PDB Trigonal-Prismatic Core Invariance")
    ax.legend(loc="center", bbox_to_anchor=(0.45, 0.16), frameon=True, framealpha=0.95, fontsize=6.8)

    # Panel B: Theorem 10 Nucleotide- & FeSII-Gated [4Fe-4S] -> P-Cluster Marcus Tunneling Attenuation
    ax = axes[1]
    et_rows = sorted(m3["electron_transfer_gating_summary"], key=lambda x: x["sf4_to_p_edge_A"])
    r_curve = np.linspace(14.0, 41.0, 200)
    r0 = m3["reference_sf4_to_p_edge_A"]
    beta = m3["beta_ET_per_A"]
    log10_curve = -beta * (r_curve - r0) / math.log(10.0)
    ax.plot(r_curve, log10_curve, color=COL_SLATE, lw=1.8, ls="--", label="Marcus law $\\beta_{\\mathrm{ET}}=1.1\\,\\mathrm{\\AA}^{-1}$")

    coords_b = {
        "1N2C": (19.5, 0.7),
        "8OIE": (20.8, -0.5),
        "1G21": (22.0, -1.7),
        "4WZB": (23.2, -2.9),
        "2AFH": (24.5, -4.5),
        "8RHP": (20.5, -11.3),
    }
    for e in et_rows:
        col = COL_FE if e["pdb"] == "8RHP" else (COL_V if e["pdb"] == "2AFH" else (COL_TEAL if e["isozyme"] == "FeFe" else COL_MO))
        ax.scatter([e["sf4_to_p_edge_A"]], [e["marcus_log10_attenuation"]], s=64, color=col, edgecolor="white", lw=1.0, zorder=5)
        short_state = {
            "1N2C": "1N2C (MoFe ADP·AlF$_4^-$, 14.6 Å)",
            "8OIE": "8OIE (FeFe ADP·AlF$_3$, 14.7 Å)",
            "1G21": "1G21 (Leu127$\\Delta$, 14.9 Å)",
            "4WZB": "4WZB (MgAMPPCP, 15.0 Å)",
            "2AFH": "2AFH (nt-free, 19.9 Å: 325$\\times$ drop)",
            "8RHP": "8RHP (FeSII O$_2$-lock, 39.3 Å: $1.7\\times10^{-12}$)",
        }[e["pdb"]]
        ax.annotate(short_state, xy=(e["sf4_to_p_edge_A"], e["marcus_log10_attenuation"]),
                    xytext=coords_b[e["pdb"]], arrowprops=dict(arrowstyle="->", color=col, lw=0.9),
                    fontsize=7.1, fontweight="bold", color="#0F172A")
    ax.set_xlabel("[4Fe-4S] (NifH) to P-cluster (NifDK) edge distance $R$ (Å)")
    ax.set_ylabel("$\\log_{10}(k_{\\mathrm{ET}}(R) / k_{\\mathrm{ET,1N2C}})$")
    ax.set_ylim(-13.2, 1.6)
    ax.set_title("B. Thm. 10 Nucleotide & FeSII Tunneling Switch")
    ax.legend(loc="lower left", frameon=True, fontsize=7.3)

    # Panel C: Theorem 8 FeSII ("Shethna") Burst-Recovery Bifurcation & 8RHP Wedge Contacts
    ax = axes[2]
    phi_grid = np.linspace(0.0, 1.0, 100)
    # Show normalized cumulative cycle yield Y(phi)/Y(0) for 4 values of dimensionless damage index Xi = k_ox * O_burst * T_rec
    # With T_burst = 20 s, k_ox * O_burst = 0.02 s^-1 (d_0 = 0.40) and varying T_rec => Xi = 0.02 * T_rec
    d0 = 0.40
    kox_ob = 0.02
    tb = d0 / kox_ob  # 20 s
    curves_c = [
        (0.5, "Sub-critical $\\Xi=0.5$ (protection hurts)", COL_GRAY, ":"),
        (1.0, "Exact bifurcation $\\Xi=1.0$ (neutral)", COL_SLATE, "--"),
        (5.0, "Moderate burst $\\Xi=5.0$ ($T_{\\mathrm{rec}}=250$ s)", COL_MO, "-."),
        (36.0, "Physiological NifH $\\Xi=36$ ($T_{\\mathrm{rec}}=30$ min)", COL_TEAL, "-"),
    ]
    for xi_val, lbl, col, ls in curves_c:
        trec = xi_val / kox_ob
        y_phi = (1.0 - phi_grid) * tb + (1.0 - (1.0 - phi_grid) * d0) * trec
        y_0 = tb + (1.0 - d0) * trec
        ax.plot(phi_grid, y_phi / y_0, color=col, lw=2.1, ls=ls, label=lbl)

    r8 = next(s for s in structs if s["pdb"] == "8RHP")["fesii_occlusion"]
    box_txt = (
        f"PDB 8RHP FeSII Wedge:\n"
        f"• {r8['fesii_heavy_atoms_within_4p5A_of_NifH']} atoms <4.5 Å to NifH\n"
        f"• {r8['fesii_heavy_atoms_within_4p5A_of_NifDK']} atoms <4.5 Å to NifDK\n"
        f"• [2Fe-2S]–[4Fe-4S]: {r8['fesii_2Fe2S_to_NifH_4Fe4S_edge_A']:.1f} Å\n"
        f"• [2Fe-2S]–P-cluster: {r8['fesii_2Fe2S_to_P_cluster_edge_A']:.1f} Å"
    )
    ax.text(0.04, 0.56, box_txt, transform=ax.transAxes, fontsize=7.2,
            bbox=dict(boxstyle="round,pad=0.35", fc="#F8FAFC", ec=COL_TEAL, lw=1.0))
    ax.set_xlabel("FeSII conformational lock duty cycle $\\phi \\in [0, 1]$")
    ax.set_ylabel("Relative post-burst fixation output $Y(\\phi)/Y(0)$")
    ax.set_title("C. Thm. 8 FeSII Burst-Survival Bifurcation ($\\Xi = k_{\\mathrm{ox}}O_b T_{\\mathrm{rec}}$)")
    ax.legend(loc="upper left", frameon=True, fontsize=6.9)

    save_all_formats(fig, "F3_pdb16_cofactor_invariance_and_fesii_gating")


def build_f4(m4: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.4, 4.4), constrained_layout=True)

    # Panel A: 15,105-Protein UniProt Superfamily Hygiene Audit
    ax = axes[0]
    brk = m4["pf00148_superfamily_hygiene_breakdown"]
    n_nifh = m4["dataset_totals"]["n_nifh_ipr005977_proteins"]
    cat_mofe = brk.get("catalytic_MoFe_NifDK", 0) + brk.get("catalytic_unassigned_nitrogenase", 0)
    cat_alt = brk.get("catalytic_VFe_VnfDK", 0) + brk.get("catalytic_FeFe_AnfDK", 0) + brk.get("catalytic_alt_VFe_or_FeFe", 0)
    scaf = brk.get("cofactor_scaffold_NifEN", 0)
    non_nif = brk.get("non_nitrogenase_Bch_Chl_Nfl_homolog", 0)
    uncl = brk.get("unclassified_PF00148", 0)

    items_a = [
        ("Catalytic MoFe\n(NifD/NifK)", cat_mofe, COL_MO),
        ("Catalytic NifH\n(IPR005977)", n_nifh, COL_TEAL),
        ("Assembly Scaffold\n(NifE/NifN)", scaf, "#64748B"),
        ("Catalytic VFe/FeFe\n(VnfDK/AnfDK)", cat_alt, COL_V),
        ("Excluded Bch/Chl/Nfl\n(non-diazotrophic)", non_nif, COL_FE),
        ("Unassigned\nPF00148", uncl, COL_GRAY),
    ]
    ya = np.arange(len(items_a))
    vals_a = [v for _, v, _ in items_a]
    bars_a = ax.barh(ya, vals_a, color=[c for _, _, c in items_a], height=0.6)
    ax.set_yticks(ya, [k for k, _, _ in items_a], fontsize=7.8)
    ax.invert_yaxis()
    for b, val in zip(bars_a, vals_a):
        ax.text(val + 80, b.get_y() + b.get_height() / 2, f"{val:,}", va="center", fontsize=7.8, fontweight="bold")
    ax.set_xlim(0, max(vals_a) * 1.22)
    ax.set_xlabel("UniProtKB protein entries (total = 15,105)")
    ax.set_title("A. 15,105-Protein UniProt Superfamily Hygiene")

    # Panel B: O2-Protection Architecture Across 2,040 Verified Diazotroph Organisms
    ax = axes[1]
    gs = m4["guild_summary"]
    g_order = [
        ("aerobic_or_microaerobic", "Aerobic / microaer.\n(n=1,048)"),
        ("obligate_anaerobe", "Obligate anaerobe\n(n=654)"),
        ("cyanobacteria_heterocystous", "Heterocyst cyano.\n(n=142)"),
        ("cyanobacteria_non_heterocystous", "Non-het. cyano.\n(n=76)"),
    ]
    xb = np.arange(len(g_order))
    w = 0.26
    cyd_vals = [gs[k]["pct_with_CydA_bd_oxidase"] for k, _ in g_order]
    nifl_vals = [gs[k]["pct_with_NifL_O2_sensor"] for k, _ in g_order]
    fes_vals = [gs[k]["pct_with_FeSII_ShethnaII"] for k, _ in g_order]

    ax.bar(xb - w, cyd_vals, width=w, color=COL_TEAL, label="CydA $bd$-oxidase (OR=3.83, $p=1.2\\times10^{-38}$)")
    ax.bar(xb, nifl_vals, width=w, color=COL_MO, label="NifL O$_2$-sensor ($14.8\\%$ vs $0.15\\%$)")
    ax.bar(xb + w, fes_vals, width=w, color=COL_FE, label="FeSII Shethna II ($3.15\\%$ vs $0\\%$; $97\\%$ +CydA)")
    for xi, cv in zip(xb, cyd_vals):
        ax.text(xi - w, cv + 1.5, f"{cv:.1f}%", ha="center", va="bottom", fontsize=7.1, fontweight="bold")
    ax.set_xticks(xb, [lbl for _, lbl in g_order], fontsize=7.6)
    ax.set_ylim(0, 95)
    ax.set_ylabel("Diazotroph organisms encoding factor (%)")
    ax.set_title("B. Respiratory Scavenging vs. FeSII Auxiliary Clutch")
    ax.legend(loc="upper right", frameon=True, fontsize=7.0)

    # Panel C: Alternative High-ATP-Waste VFe/FeFe Retention Across O2 & Energy Guilds
    ax = axes[2]
    alt_vals = [gs[k]["pct_with_alt_VFe_or_FeFe"] for k, _ in g_order]
    cols_c = [COL_MO, COL_TEAL, COL_V, COL_FE]
    bars_c = ax.bar(xb, alt_vals, width=0.52, color=cols_c, edgecolor="#0F172A", lw=0.7)
    for b, val in zip(bars_c, alt_vals):
        ax.text(b.get_x() + b.get_width() / 2, val + 0.7, f"{val:.1f}%", ha="center", va="bottom", fontsize=8.0, fontweight="bold")

    ht_alt = m4["hypothesis_tests"]["alternative_VFe_FeFe_anaerobe_vs_aerobe"]
    ht_cy = m4["hypothesis_tests"]["alternative_VFe_FeFe_heterocyst_vs_nonheterocyst_cyanobacteria"]
    stat_txt = (
        f"Ecological ATP-Budget Selection:\n"
        f"• Anaerobe vs Aerobe: OR = {ht_alt['fisher_odds_ratio_anaerobe_vs_aerobe']:.2f}\n"
        f"  ($p = {ht_alt['fisher_two_sided_p_value']:.1e}$)\n"
        f"• Heterocyst vs Non-het. Cyano:\n"
        f"  {ht_cy['heterocyst_pct']:.1f}% vs {ht_cy['nonheterocyst_pct']:.1f}% ($p = {ht_cy['fisher_p_value']:.1e}$)"
    )
    ax.text(0.04, 0.71, stat_txt, transform=ax.transAxes, fontsize=7.3,
            bbox=dict(boxstyle="round,pad=0.32", fc="#FFFBEB", ec=COL_V, lw=1.0))
    ax.set_xticks(xb, [lbl for _, lbl in g_order], fontsize=7.6)
    ax.set_ylim(0, 31)
    ax.set_ylabel("Organisms encoding VFe or FeFe (%)")
    ax.set_title("C. High-ATP VFe/FeFe Depletion Under Aerobic Load")

    save_all_formats(fig, "F4_uniprot15k_diazotroph_evolutionary_atlas")


def build_f5(m1: dict, m4: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.4), constrained_layout=True)

    # Panel A: SymPy T7 3D Spherical Reaction-Diffusion Core O2 Depletion O(0)/O_ext vs Thiele Modulus phi
    ax = axes[0]
    phi = np.linspace(0.1, 14.0, 220)
    for bi, lbl, col, ls in [
        (1000.0, "Unarmored stroma/cytoplasm ($\\mathrm{Bi}\\to\\infty$)", COL_FE, "-"),
        (2.0, "Moderate envelope resistance ($\\mathrm{Bi}=2.0$)", COL_MO, "--"),
        (0.2, "Alginate/glycolipid barrier ($\\mathrm{Bi}=0.2$)", COL_TEAL, "-."),
    ]:
        ratio = (bi * phi) / (phi * np.cosh(phi) + (bi - 1.0) * np.sinh(phi))
        ax.plot(phi, ratio, color=col, lw=2.1, ls=ls, label=lbl)

    target_ratio = 0.10 / 250.0  # 100 nM / 250 uM = 4e-4
    ax.axhline(target_ratio, color="#0F172A", ls=":", lw=1.3, label="NifH survival $O_{\\mathrm{crit}}/O_{\\mathrm{air}} = 4\\times10^{-4}$")
    ax.axvline(10.9066, color=COL_FE, ls=":", lw=1.0)
    ax.annotate("$\\phi_{\\mathrm{crit}}=10.91$\n($\\mathrm{Da}=119.0$)", xy=(10.91, target_ratio), xytext=(6.6, 2.5e-5),
                arrowprops=dict(arrowstyle="->", color=COL_FE, lw=1.1), fontsize=7.5, fontweight="bold", color=COL_FE)
    ax.set_yscale("log")
    ax.set_ylim(1e-6, 1.5)
    ax.set_xlabel("Spherical Thiele modulus $\\phi = R\\sqrt{k_{\\mathrm{resp}} / D_{\\mathrm{O}_2}}$")
    ax.set_ylabel("Core oxygen ratio $O(0) / O_{\\mathrm{ext}}$")
    ax.set_title("A. 3D Spherical Reaction-Diffusion Core Anoxia (T7)")
    ax.legend(loc="upper right", frameon=True, fontsize=6.9)

    # Panel B: Theorem 6 & 7 Aerobic Bioengineering Phase Diagram: (O_ext - O_crit)/N_ext vs Scavenging P/O
    ax = axes[1]
    po_grid = np.linspace(0.01, 2.7, 200)
    # Self-powering boundary for MoFe (r_H2 = 1.352): kappa * ((O_ext - O_crit)/N_ext) = (6 + 2*r_H2) / po_scav
    # Wait: when V_resp >= V_min, self-powering AT V_min occurs when V_min/J_fix >= (6+2*r_H2)/po;
    # More importantly, plot required V_resp/J_fix vs po_scav or plot compartment (po_scav, available - required V_resp/J_fix)!
    # Let's plot x = Scavenging P/O coupling (po_scav), y = Available O2-scavenging ratio V_resp / J_fix,
    # overlaid with Theorem 6 air-saturation floor V_min/J_fix = 1.0 (at 250/500 uM, kappa=2) and Theorem 7 MoFe ATP self-powering curve!
    v_self_mofe = (6.0 + 2.0 * 1.352) / np.maximum(po_grid, 0.35)
    v_self_fefe = (6.0 + 2.0 * 4.896) / np.maximum(po_grid, 0.35)
    ax.axhline(1.0, color=COL_FE, lw=1.8, ls="--", label="Thm. 6 air O$_2$-protection floor ($V_{\\mathrm{resp}}/J_{\\mathrm{fix}} \\geq 1.0$)")
    ax.plot(po_grid[po_grid >= 0.8], v_self_mofe[po_grid >= 0.8], color=COL_MO, lw=2.0,
            label="Thm. 7 MoFe 100% ATP self-powering ($8.70 / \\mathrm{PO}$)")
    ax.plot(po_grid[po_grid >= 1.2], v_self_fefe[po_grid >= 1.2], color=COL_V, lw=1.7, ls="-.",
            label="Thm. 7 FeFe 100% ATP self-powering ($15.79 / \\mathrm{PO}$)")
    ax.fill_between(po_grid, 1.0, 10.5, where=(po_grid >= 1.0), color="#DCFCE7", alpha=0.55)

    comp_rows = m4["bioengineering_compartment_feasibility"]
    short_names = {
        "Daytime_Chloroplast_Stroma_PSII_Active": ("Daytime Chloroplast (PSII O$_2$, Infeasible)", COL_FE, (0.36, 0.12)),
        "Night_or_Root_NonPhotosynthetic_Plastid": ("Night / Root Plastid (Uncoupled, O$_2$-unsafe)", COL_V, (0.36, 1.95)),
        "Plant_Mitochondrial_Matrix_Aerobically_Respiring": ("Mitochondrial Matrix\n(ATP-Coupled Target)", COL_TEAL, (1.42, 4.95)),
        "Root_Nodule_Symbiosome_Leghemoglobin_Buffered": ("Nodule Symbiosome\n(Leghemoglobin)", COL_MO, (1.06, 2.75)),
        "Azotobacter_vinelandii_Coupled_CydAB_Alginate": ("A. vinelandii\n(CydAB + FeSII)", COL_PURP, (1.68, 7.55)),
    }
    for c in comp_rows:
        lbl, col, xy_txt = short_names[c["compartment"]]
        xp, yp_v = c["po_scavenging"], c["available_Vresp_over_Jfix"]
        ax.scatter([xp], [yp_v], s=68, color=col, edgecolor="#0F172A", lw=0.9, zorder=5)
        ax.annotate(lbl, xy=(xp, yp_v), xytext=xy_txt,
                    arrowprops=dict(arrowstyle="->", color=col, lw=1.0),
                    fontsize=7.0, fontweight="bold", color="#0F172A")

    ax.set_xlim(-0.15, 2.75)
    ax.set_ylim(-0.25, 9.6)
    ax.set_xlabel("Respiratory O$_2$-scavenging ATP coupling ($\\mathrm{P/O}_{\\mathrm{scav}}$)")
    ax.set_ylabel("Scavenging-to-fixation flux ratio $V_{\\mathrm{resp}} / J_{\\mathrm{fix}}$")
    ax.set_title("B. Thm. 6–7 Plant Organellar Feasibility Phase Space")
    ax.legend(loc="upper left", frameon=True, fontsize=6.7)

    # Panel C: Net External ATP Burden Across Compartments & Isozymes
    ax = axes[2]
    c_labels = ["Day\nPlastid", "Night\nPlastid", "Mito.\nMatrix", "Root\nNodule", "Azoto-\nbacter"]
    xc = np.arange(len(comp_rows))
    w = 0.25
    for idx_i, (iso, col) in enumerate([("MoFe", COL_MO), ("VFe", COL_V), ("FeFe", COL_FE)]):
        vals = [c["isozyme_feasibility"][iso]["net_external_ATP_at_avail_Vresp"] for c in comp_rows]
        ax.bar(xc + (idx_i - 1) * w, vals, width=w, color=col, label=f"{iso} remaining external ATP/N$_2$")
    ax.set_xticks(xc, c_labels, fontsize=7.8)
    ax.set_ylim(0, 36)
    ax.set_ylabel("Net uncompensated external MgATP / N$_2$")
    ax.set_title("C. Coupled Respiratory Recycling Eliminates ATP Deficit")
    ax.legend(loc="upper right", frameon=True, fontsize=7.2)

    save_all_formats(fig, "F5_aerobic_chloroplast_mitochondria_feasibility")


def build_f6(m5: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.4), constrained_layout=True)

    # Panel A: Exact 256-Ray Shrake-Rupley [Fe-S] Cluster SASA (probe = 1.40 A)
    ax = axes[0]
    sasa = m5["cluster_3d_sasa_audit"]
    items = [
        ("Open 3-Cluster NifB\n(7JMB: RS+AC1+AC2)", sasa["NifB_open_3cluster_7JMB_total_SASA_A2"], COL_FE),
        ("NifB RS-Cluster Alone\n(7JMB SF4_301)", sasa["NifB_7JMB_per_cluster_A2"]["RS_cluster_SF4"], "#EA580C"),
        ("NifB [8Fe-7S] Fusion\n(7BI7 Intermediate)", sasa["NifB_fusion_intermediate_7BI7_total_SASA_A2"], COL_V),
        ("Unprotected NifH\n(2AFH [4Fe-4S])", sasa["unprotected_NifH_4Fe4S_2AFH_SASA_A2"], COL_PURP),
        ("Closed-Plug Arch. NifB\n(6Y1X Resting)", sasa["NifB_closed_plug_resting_archaeal_6Y1X_total_SASA_A2"], COL_MO),
        ("Mature NifDK FeMo-co\n(3U7Q ICS)", sasa["mature_NifDK_FeMoco_3U7Q_SASA_A2"], COL_TEAL),
        ("Mature NifDK P-Cluster\n(3U7Q CLF)", sasa["mature_NifDK_Pcluster_3U7Q_SASA_A2"], COL_SLATE),
        ("FeSII-Locked NifH\n(8RHP [4Fe-4S])", sasa["FeSII_locked_NifH_4Fe4S_8RHP_SASA_A2"], "#047857"),
    ]
    ya = np.arange(len(items))
    vals_a = [v for _, v, _ in items]
    bars_a = ax.barh(ya, vals_a, color=[c for _, _, c in items], height=0.62, edgecolor="#0F172A", lw=0.6)
    ax.set_yticks(ya, [lbl for lbl, _, _ in items], fontsize=7.3)
    ax.invert_yaxis()
    for b, v in zip(bars_a, vals_a):
        ax.text(v + 1.4, b.get_y() + b.get_height() / 2, f"{v:.2f} Å²", va="center", fontsize=7.5, fontweight="bold")
    ax.set_xlim(0, 108)
    ax.set_xlabel("Shrake–Rupley 1.40 Å O$_2$/water-accessible SASA (Å$^2$)")
    ax.set_title("A. 3D Atomic [Fe-S] Exposure: NifB vs. NifDK & FeSII")

    # Panel B: 5,840-Protein UniProt Architecture & Live Yeast/Plant Mitochondrial Screen Success
    ax = axes[1]
    ug = m5["uniprot_nifb_nifen_genomics"]
    ac = ug["archaeal_compact_enrichment"]
    nb = ug["nifen_bypass_genomics"]
    eb = m5["europepmc_eukaryotic_mitochondrial_benchmarks"]
    ys = eb["yeast_28_ortholog_screen_PMC6911178"]
    ps = eb["tobacco_30_ortholog_organelle_screen_PMC9239050"]

    groups = [
        "UniProt Compact\nSAM-Only NifB\n(n=1,512)",
        "Natural NifEN-\nBypass Genomes\n(n=622)",
        "Yeast Mito.\nActive Screen\n(PMC6911178)",
        "Tobacco Organ.\nActive Screen\n(PMC9239050)",
    ]
    arch_pcts = [
        ac["archaea_compact_pct"],
        nb["compact_nifb_NifEN_bypass_pct"],
        100.0 * ys["archaeal_active"] / ys["archaeal_tested"],
        100.0 * ps["archaeal_active"] / ps["archaeal_tested"],
    ]
    bact_pcts = [
        ac["bacteria_compact_pct"],
        nb["fusion_nifb_NifEN_bypass_pct"],
        100.0 * ys["bacterial_active"] / ys["bacterial_tested"],
        100.0 * ps["bacterial_active"] / ps["bacterial_tested"],
    ]
    xb = np.arange(len(groups))
    w = 0.34
    b1 = ax.bar(xb - w / 2, arch_pcts, width=w, color=COL_TEAL, edgecolor="#0F172A", lw=0.6,
                label="Archaea / Compact SAM-only NifB (~308 aa)")
    b2 = ax.bar(xb + w / 2, bact_pcts, width=w, color=COL_FE, edgecolor="#0F172A", lw=0.6,
                label="Bacteria / SAM+NifX Fusion NifB (~474 aa)")
    for b, v in zip(b1, arch_pcts):
        ax.text(b.get_x() + b.get_width() / 2, v + 1.5, f"{v:.1f}%", ha="center", va="bottom", fontsize=7.1, fontweight="bold")
    for b, v in zip(b2, bact_pcts):
        ax.text(b.get_x() + b.get_width() / 2, v + 1.5, f"{v:.1f}%", ha="center", va="bottom", fontsize=7.1, fontweight="bold")

    p_notes = (
        "Exact Fisher Enrichment:\n"
        "• Arch vs Bact: OR=624.7 ($p=1.4\\times10^{-110}$)\n"
        "• NifEN-bypass: OR=23.4 ($p=5.3\\times10^{-12}$)\n"
        "• Organelle screens: $p=0.0079$ & $2.5\\times10^{-4}$"
    )
    ax.text(0.21, 0.58, p_notes, transform=ax.transAxes, fontsize=6.5,
            bbox=dict(boxstyle="round,pad=0.25", fc="#F8FAFC", ec=COL_TEAL, lw=0.9, alpha=0.95))
    ax.set_xticks(xb, groups, fontsize=7.2)
    ax.set_ylim(0, 134)
    ax.set_ylabel("Prevalence or functional reconstitution (%)")
    ax.set_title("B. Archaeal Minimal NifB Genomics & Screen Rescue")
    ax.legend(loc="upper left", frameon=True, fontsize=6.8)

    # Panel C: Theorems 9 & 10 Mitochondrial Holoenzyme Flux vs Matrix O_in
    ax = axes[2]
    mm = m5["mitochondrial_biogenesis_feasibility_model"]
    pws = mm["pathways"]
    j_target = mm["biophysical_parameters"]["J_fix_target_uM_s"]

    o_dense = np.logspace(-2.2, 1.4, 220)  # 0.006 uM to 25 uM
    bp = mm["biophysical_parameters"]
    k_ox_u = bp["k_ox_B_open_uM_s"] * (21.37 / 90.96)
    k_ox_en = bp["k_ox_B_open_uM_s"] * (47.19 / 90.96)

    def calc_j(stages_cfg):
        yt = np.ones_like(o_dense)
        for km, ko in stages_cfg:
            yt = yt * (km / (km + ko * o_dense))
        return (bp["k_cat_fix_s"] * bp["J_FeS_avail_uM_s"] * yt) / (bp["k_deg_s"] + bp["k_ox_DK_uM_s"] * o_dense)

    j_meso = calc_j([(0.006, k_ox_u), (0.0005, bp["k_ox_B_open_uM_s"]), (0.004, k_ox_en)])
    j_arch3 = calc_j([(0.006, k_ox_u), (0.0025, bp["k_ox_B_arch_uM_s"]), (0.004, k_ox_en)])
    j_arch2 = calc_j([(0.006, k_ox_u), (0.0025, bp["k_ox_B_arch_uM_s"])])

    ax.axvspan(0.2, 2.0, color="#DCFCE7", alpha=0.6, label="Respiring plant mito. matrix $O_{\\mathrm{in}}$ (0.2–2.0 μM)")
    ax.plot(o_dense, j_meso, color=COL_FE, lw=2.1, ls=":",
            label=f"3-Stage Mesophilic NifB ($O_{{\\max}}={pws['Mesophilic_Bacterial_3Stage_NifUS_NifBAv_NifEN']['exact_max_tolerable_O_in_uM']:.2f}$ μM)")
    ax.plot(o_dense, j_arch3, color=COL_MO, lw=2.1, ls="--",
            label=f"3-Stage Compact Arch. NifB ($O_{{\\max}}={pws['Compact_Archaeal_3Stage_NifUS_NifBMt_NifEN']['exact_max_tolerable_O_in_uM']:.2f}$ μM)")
    ax.plot(o_dense, j_arch2, color=COL_TEAL, lw=2.3, ls="-",
            label=f"2-Stage Arch. NifEN-Bypass ($O_{{\\max}}={pws['Compact_Archaeal_2Stage_NifEN_Bypass']['exact_max_tolerable_O_in_uM']:.2f}$ μM)")
    ax.axhline(j_target, color="#0F172A", lw=1.3, ls="-.", label=f"Target crop flux $J_{{\\mathrm{{fix,req}}}}={j_target:.1f}$ μM/s")

    ax.set_xscale("log")
    ax.set_ylim(0, 4.1)
    ax.set_xlabel("Residual mitochondrial matrix oxygen $O_{\\mathrm{in}}$ (μM)")
    ax.set_ylabel("Steady-state holo-NifDK fixation flux (μM N$_2$ s$^{-1}$)")
    ax.set_title("C. Thm. 9–10 Mitochondrial Biogenesis Rescue Window")
    ax.legend(loc="upper right", frameon=True, framealpha=0.93, fontsize=6.7)

    save_all_formats(fig, "F6_nifb_biogenesis_sasa_and_mitochondrial_rescue")


def main() -> None:
    m1 = json.loads((RESULTS_DIR / "module1_symbolic_theorems.json").read_text(encoding="utf-8"))
    m2 = json.loads((RESULTS_DIR / "module2_isozyme_kinetics_stoichiometry.json").read_text(encoding="utf-8"))
    m3 = json.loads((RESULTS_DIR / "module3_pdb_audit.json").read_text(encoding="utf-8"))
    m4 = json.loads((RESULTS_DIR / "module4_uniprot_diazotroph_atlas.json").read_text(encoding="utf-8"))
    m5 = json.loads((RESULTS_DIR / "module5_nifb_maturation_mitochondrial_rescue.json").read_text(encoding="utf-8"))

    build_f1(m1, m2)
    build_f2(m2)
    build_f3(m3)
    build_f4(m4)
    build_f5(m1, m4)
    build_f6(m5)
    print("[Figures] Built F1..F6 in PDF, SVG, and PNG formats.")


if __name__ == "__main__":
    main()
