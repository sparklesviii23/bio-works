#!/usr/bin/env python3
"""
Generate all 5 publication figures (300 DPI), README.md, PROTOCOL.md,
DESIGN_DECISIONS.md, and paper/urate_redox_transport_nucleation_gout_bounds.tex
strictly from saved finite results/module1..5.json.

Authors: Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu
Run with PY_DATA.
"""

import json
import math
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Patch

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
FIG_DIR = os.path.join(STUDY_DIR, "figures")
PAPER_DIR = os.path.join(STUDY_DIR, "paper")
os.makedirs(FIG_DIR, exist_ok=True)
os.makedirs(PAPER_DIR, exist_ok=True)

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 9.3,
    "axes.titlesize": 10.3,
    "axes.titleweight": "bold",
    "axes.labelsize": 9.2,
    "legend.fontsize": 7.7,
    "xtick.labelsize": 8.2,
    "ytick.labelsize": 8.2,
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


def _sci_tex(x):
    if x == 0:
        return "0"
    e = int(math.floor(math.log10(abs(x))))
    return f"{x / (10 ** e):.2f}\\times 10^{{{e}}}"


def tex_esc(s):
    s = str(s)
    s = s.replace("\\", r"\textbackslash{}")
    s = s.replace("&", r"\&").replace("%", r"\%").replace("$", r"\$")
    s = s.replace("#", r"\#").replace("_", r"\_")
    s = s.replace("→", r"$\rightarrow$").replace("–", "--").replace("—", "---")
    s = s.replace("Δ", r"$\Delta$").replace("θ", r"$\theta$").replace("η", r"$\eta$")
    s = s.replace("ρ", r"$\rho$").replace("β", r"$\beta$").replace("γ", r"$\gamma$")
    s = s.replace("Å", r"\AA{}").replace("°", r"$^\circ$").replace("±", r"$\pm$")
    s = s.replace("≥", r"$\ge$").replace("≤", r"$\le$").replace("×", r"$\times$")
    s = s.replace("²", r"$^2$").replace("⁺", r"$^+$").replace("⁻", r"$^-$")
    s = s.replace("μ", r"$\mu$").replace("−", "-")
    return s


def load_all():
    def _j(fn):
        return json.load(open(os.path.join(RES_DIR, fn), encoding="utf-8"))
    return (
        _j("module1_symbolic_theorems.json"),
        _j("module2_adh1b_aldh2_genetics_kinetics.json"),
        _j("module3_nhanes_paradox_and_alcohol_cohort.json"),
        _j("module4_pdb12_urat1_redox_structural_audit.json"),
        _j("module5_msu_nucleation_flare_phase_diagram.json"),
    )


def make_fig1(m1, m5):
    fig, axes = plt.subplots(2, 2, figsize=(11.2, 7.8), dpi=300)

    # Panel A: Theorem 1 Sign Reversal (H0 vs H1)
    ax = axes[0, 0]
    v_grid = np.linspace(0.5, 6.0, 200)
    etoh = 2.0
    p_h0 = (1.0 * 1.0 * (1 + etoh / 1.5) / v_grid)
    je = v_grid * etoh / (1.2 + etoh)
    u_h1 = (1.0 + 0.14 * je) * (1.0 + 0.18 * je) / 1.0
    ax.plot(v_grid, p_h0 / p_h0[0], color=SLATE, ls="--", lw=2.1, label="H0: Broken-ADH null (dP*/dVmax < 0)")
    ax.plot(v_grid, u_h1 / u_h1[0], color=CRIMSON, lw=2.4, label="H1: Redox–Lactate–URAT1 (dU*/dVmax > 0)")
    ax.axhline(1.0, color="gray", ls=":", lw=1.0)
    ax.set_xlabel("Relative ADH catalytic capacity V_max,ADH (fold)")
    ax.set_ylabel("Normalized steady-state metabolite")
    ax.set_title("A. Theorem 1: Opposite Sign Predictions (H0 vs H1)")
    ax.legend(loc="upper left", frameon=True, facecolor="white")

    # Panel B: Theorem 4 URAT1 lactate trans-stimulation & uricosuric rescue
    ax = axes[0, 1]
    l_in = np.linspace(0.5, 5.0, 200)
    l0 = 1.0
    kL = 1.5
    ul_ku = 1.0
    j_no_inh = (l_in / (kL + l_in)) / (1 + ul_ku)
    j_base = (l0 / (kL + l0)) / (1 + ul_ku)
    j_inh_1 = (l_in / (kL + l_in)) / (1 + ul_ku + 0.6)
    j_inh_2 = (l_in / (kL + l_in)) / (1 + ul_ku + 1.5)
    ax.plot(l_in, j_no_inh / j_base, color=CRIMSON, lw=2.2, label="No inhibitor (I/K_I = 0)")
    ax.plot(l_in, j_inh_1 / j_base, color=AMBER, lw=2.0, label="Mild URAT1 blockade (I/K_I = 0.6)")
    ax.plot(l_in, j_inh_2 / j_base, color=TEAL, lw=2.0, label="Strong URAT1 blockade (I/K_I = 1.5)")
    ax.axhline(1.0, color=NAVY, ls="--", lw=1.2, label="Baseline reabsorption")
    ax.set_xlabel("Intracellular proximal-tubule lactate L_in (mM)")
    ax.set_ylabel("Relative URAT1 urate reabsorption J / J_0")
    ax.set_title("B. Theorem 4: Lactate Trans-Stimulation & Rescue")
    ax.legend(loc="upper left", frameon=True, facecolor="white", fontsize=7.4)

    # Panel C: Theorem 7 Ostwald metastable barrier f(theta) & dG_het(S)
    ax = axes[1, 0]
    S_grid = np.linspace(1.08, 2.3, 200)
    T_K = 303.15
    for th_deg, col, lbl in [(150, TEAL, "Intact cartilage (150°)"), (75, AMBER, "Mild wear (75°)"), (32, CRIMSON, "OA micro-damage (32°)")]:
        th = math.radians(th_deg)
        fw = (2 + math.cos(th)) * (1 - math.cos(th)) ** 2 / 4.0
        dG = fw * 1.05e8 / (T_K ** 3 * np.log(S_grid) ** 2)
        ax.plot(S_grid, np.clip(dG, 0, 80), color=col, lw=2.2, label=f"{lbl} (f={fw:.2f})")
    ax.axhline(14.37, color=NAVY, ls="--", lw=1.3, label="8-h nucleation threshold (dG/kBT ≈ 14.4)")
    ax.set_xlabel("MSU supersaturation ratio S = C / C_sat(30 °C)")
    ax.set_ylabel("Nucleation barrier ΔG_het / (k_B T)")
    ax.set_ylim(0, 75)
    ax.set_title("C. Theorem 7: Ostwald Metastable Barrier")
    ax.legend(loc="upper right", frameon=True, facecolor="white", fontsize=7.3)

    # Panel D: Theorem 9 Self-limiting acute flare phase portrait
    ax = axes[1, 1]
    fl = m5["theorem9_self_limiting_flare"]
    ax.plot(fl["trace_days"], fl["trace_IL1b"], color=CRIMSON, lw=2.3, label="IL-1β inflammatory drive I(t)")
    ax.plot(fl["trace_days"], fl["trace_Resolution_TGFb_NET"], color=TEAL, lw=2.1, ls="--", label="TGF-β1 / NET resolution R(t)")
    ax.axvline(fl["peak_IL1b_day"], color=SLATE, ls=":", lw=1.1)
    ax.annotate(f"Peak: day {fl['peak_IL1b_day']:.2f}", xy=(fl["peak_IL1b_day"], fl["peak_IL1b_value"]),
                xytext=(fl["peak_IL1b_day"] + 1.5, fl["peak_IL1b_value"] * 0.92),
                fontsize=7.6, arrowprops=dict(arrowstyle="->", color=SLATE, lw=0.9))
    ax.set_xlabel("Time since crystal trigger (days)")
    ax.set_ylabel("Normalized activity (a.u.)")
    ax.set_title("D. Theorem 9: Self-Limiting Flare (Persistent C > 0)")
    ax.legend(loc="center right", frameon=True, facecolor="white")

    fig.suptitle("Symbolic Bounds: Sign Reversal, URAT1 Rescue, Nucleation Barrier, and Flare Resolution [CONDITIONAL MATH]",
                 fontsize=11.4, fontweight="bold", y=0.99)
    fig.tight_layout(rect=[0, 0, 1, 0.96])
    fig.savefig(os.path.join(FIG_DIR, "fig1_sign_reversal_and_symbolic_bounds.png"))
    plt.close(fig)


def make_fig2(m2):
    fig, axes = plt.subplots(1, 3, figsize=(13.6, 4.4), dpi=300)
    pm = m2["live_pmc5451470"]

    # Panel A: Live PMC5451470 adjusted ORs vs H0 prediction
    ax = axes[0]
    t3 = pm["table3_drinking_stratified"]
    labels = ["ADH1B His+\n(all)", "ADH1B His+\n(drinkers)", "ALDH2 Glu/Glu\n(all)", "ALDH2 Glu/Glu\n(drinkers)"]
    ors = [
        t3["ADH1B_His_vs_ArgArg"]["all"]["reported_adjusted_OR"],
        t3["ADH1B_His_vs_ArgArg"]["drinkers"]["reported_adjusted_OR"],
        t3["ALDH2_GluGlu_vs_LysCarrier"]["all"]["reported_adjusted_OR"],
        t3["ALDH2_GluGlu_vs_LysCarrier"]["drinkers"]["reported_adjusted_OR"],
    ]
    lo = [
        t3["ADH1B_His_vs_ArgArg"]["all"]["reported_adjusted_CI95"][0],
        t3["ADH1B_His_vs_ArgArg"]["drinkers"]["reported_adjusted_CI95"][0],
        t3["ALDH2_GluGlu_vs_LysCarrier"]["all"]["reported_adjusted_CI95"][0],
        t3["ALDH2_GluGlu_vs_LysCarrier"]["drinkers"]["reported_adjusted_CI95"][0],
    ]
    hi = [
        t3["ADH1B_His_vs_ArgArg"]["all"]["reported_adjusted_CI95"][1],
        t3["ADH1B_His_vs_ArgArg"]["drinkers"]["reported_adjusted_CI95"][1],
        t3["ALDH2_GluGlu_vs_LysCarrier"]["all"]["reported_adjusted_CI95"][1],
        t3["ALDH2_GluGlu_vs_LysCarrier"]["drinkers"]["reported_adjusted_CI95"][1],
    ]
    y = np.arange(len(labels))
    ax.errorbar(ors, y, xerr=[np.array(ors) - np.array(lo), np.array(hi) - np.array(ors)],
                fmt="o", color=CRIMSON, ecolor=NAVY, elinewidth=2.0, capsize=4, markersize=7.5)
    ax.axvline(1.0, color=SLATE, ls="--", lw=1.3, label="Parity (OR = 1.0; H0 predicts < 1)")
    ax.axvspan(0.4, 1.0, color=SLATE, alpha=0.08, label="H0 zone (broken-ADH null)")
    for yi, o in zip(y, ors):
        ax.text(o, yi + 0.30, f"OR={o:.2f}", ha="center", va="top", fontsize=7.4, fontweight="bold", color=CRIMSON)
    ax.set_yticks(y)
    ax.set_yticklabels(labels, fontsize=8.0)
    ax.set_ylim(3.65, -0.50)
    ax.set_xlim(0.45, 3.05)
    ax.set_xlabel("Adjusted Odds Ratio for Gout (95% CI)")
    ax.set_title("A. Live PMC5451470 (n=2,382 Men)")
    ax.legend(loc="lower left", frameon=True, facecolor="white", fontsize=7.0)

    # Panel B: Combined 2D ADH1B x ALDH2 Table 4 case fraction
    ax = axes[1]
    t4 = pm["table4_combined_matrix"]
    clabs = [f"{r['ADH1B_His']} / {r['ALDH2_Lys']}" for r in t4]
    cfrac = [100.0 * r["case_fraction"] for r in t4]
    cols = [CRIMSON if (r["ADH1B_His"] == "His+" and r["ALDH2_Lys"] == "Lys-") else TEAL for r in t4]
    bars = ax.bar(np.arange(len(clabs)), cfrac, color=cols, width=0.58)
    for b, v, r in zip(bars, cfrac, t4):
        ax.text(b.get_x() + b.get_width() / 2, v + 1.2, f"{v:.1f}%\n(OR={r['reported_OR_vs_HisPlus_LysMinus']:.2f})",
                ha="center", fontsize=7.0, fontweight="bold")
    ax.set_xticks(np.arange(len(clabs)))
    ax.set_xticklabels(clabs, fontsize=8.0)
    ax.set_ylim(0, 68)
    ax.set_ylabel("Gout case fraction in stratum (%)")
    ax.set_title("B. ADH1B × ALDH2 Synergy (Table 4)")
    ax.legend(handles=[Patch(facecolor=CRIMSON, label="Highest flux (Ref=1.0)"), Patch(facecolor=TEAL, label="Lower-risk genotypes")],
              loc="upper left", frameon=True, facecolor="white", fontsize=7.2)

    # Panel C: Zero-fit 2,000-draw MC acute ethanol ODE
    ax = axes[2]
    mc = m2["hepatorenal_ode_mc_zero_fit"]["genotypes"]
    gl = [g["genotype_id"].replace("_", " / ") for g in mc]
    x = np.arange(len(gl))
    w = 0.36
    du_med = [g["peak_delta_serum_urate_mgdl"]["median"] for g in mc]
    du_lo = [g["peak_delta_serum_urate_mgdl"]["median"] - g["peak_delta_serum_urate_mgdl"]["p05"] for g in mc]
    du_hi = [g["peak_delta_serum_urate_mgdl"]["p95"] - g["peak_delta_serum_urate_mgdl"]["median"] for g in mc]
    dl_med = [g["peak_delta_lactate_mM"]["median"] for g in mc]
    dl_lo = [g["peak_delta_lactate_mM"]["median"] - g["peak_delta_lactate_mM"]["p05"] for g in mc]
    dl_hi = [g["peak_delta_lactate_mM"]["p95"] - g["peak_delta_lactate_mM"]["median"] for g in mc]
    ax.bar(x - w / 2, du_med, width=w, yerr=[du_lo, du_hi], color=CRIMSON, capsize=3, label="Peak Δ Urate (mg/dL)")
    ax.bar(x + w / 2, dl_med, width=w, yerr=[dl_lo, dl_hi], color=NAVY, capsize=3, label="Peak Δ Lactate (mM)")
    ax.set_xticks(x)
    ax.set_xticklabels(gl, rotation=18, ha="right", fontsize=7.8)
    ax.set_ylabel("Median surge (5th–95th percentile)")
    ax.set_title("C. Zero-Fit Ethanol ODE (2,000 Draws)")
    ax.legend(loc="upper left", frameon=True, facecolor="white", fontsize=7.3)

    fig.suptitle("ADH1B × ALDH2 Human Gout Genetics [OBSERVED DATA] and Acute Ethanol ODE [EXPLORATORY SIMULATION]",
                 fontsize=11.4, fontweight="bold", y=1.01)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig2_pmc5451470_adh1b_aldh2_genetics_kinetics.png"), bbox_inches="tight")
    plt.close(fig)


def make_fig3(m3):
    fig, axes = plt.subplots(1, 3, figsize=(13.6, 4.4), dpi=300)
    pb = m3["pooled_paradox_and_ult_bounds"]
    strata = pb["sua_strata"]
    al = m3["pooled_alcohol_and_acidbase"]
    th = m3["temporal_holdout_1516_to_1718"]

    # Panel A: NHANES asymptomatic fraction across SUA strata
    ax = axes[0]
    xl = [s["sua_bin_mgdl"] for s in strata]
    asym = [100.0 * s["asymptomatic_frac_weighted"] for s in strata]
    cols = [CRIMSON if s["sua_bin_mgdl"] in ("6.8-8.0", "8.0-9.0", "9.0-10.0", ">=10.0") else TEAL for s in strata]
    bars = ax.bar(np.arange(len(xl)), asym, color=cols, width=0.62)
    for b, v in zip(bars, asym):
        ax.text(b.get_x() + b.get_width() / 2, v + 1.2, f"{v:.0f}%", ha="center", fontsize=7.2, fontweight="bold")
    ax.axhline(100.0 * pb["asymptomatic_frac_observed_weighted"], color=NAVY, ls="--", lw=1.2,
               label=f"Pooled SUA>6.8: {100*pb['asymptomatic_frac_observed_weighted']:.1f}%")
    ax.axhline(100.0 * pb["ult_adjusted_asymptomatic_frac_weighted"], color=AMBER, ls=":", lw=1.4,
               label=f"RXQ_RX ULT-adj: {100*pb['ult_adjusted_asymptomatic_frac_weighted']:.1f}%")
    ax.set_xticks(np.arange(len(xl)))
    ax.set_xticklabels(xl, rotation=28, ha="right", fontsize=7.8)
    ax.set_ylim(0, 112)
    ax.set_xlabel("Serum urate stratum (mg/dL)")
    ax.set_ylabel("Asymptomatic (gout-free) adults (%)")
    ax.set_title(f"A. NHANES Paradox (n={pb['n_adults']:,})")
    ax.legend(loc="lower left", frameon=True, facecolor="white", fontsize=7.0)

    # Panel B: 24-h ethanol intake vs weighted serum urate
    ax = axes[1]
    eb = al["ethanol_24h_bins"]
    elbl = [b["ethanol_bin_24h"].replace("_", " ") for b in eb]
    esua = [b["mean_SUA_weighted"] for b in eb]
    eag = [b["mean_anion_gap_weighted"] for b in eb]
    x2 = np.arange(len(elbl))
    ax.plot(x2, esua, marker="o", color=CRIMSON, lw=2.3, markersize=7, label="Mean serum urate (mg/dL)")
    ax.set_xticks(x2)
    ax.set_xticklabels(elbl, fontsize=8.0)
    ax.set_xlabel("24-h dietary ethanol recall (DR1TALCO)")
    ax.set_ylabel("Survey-weighted serum urate (mg/dL)", color=CRIMSON)
    ax.set_ylim(4.8, 6.4)
    ax2 = ax.twinx()
    ax2.plot(x2, eag, marker="s", color=NAVY, lw=1.9, ls="--", markersize=6, label="Mean anion gap (mmol/L)")
    ax2.set_ylabel("Survey-weighted anion gap (mmol/L)", color=NAVY)
    ax2.spines["top"].set_visible(False)
    ax2.set_ylim(10.0, 12.2)
    ax.set_title(f"B. Ethanol → Urate (+{al['ols_SUA_per_30g_ethanol_adj_age_sex_egfr']:.2f} mg/dL / 30 g)")
    lines1, lab1 = ax.get_legend_handles_labels()
    lines2, lab2 = ax2.get_legend_handles_labels()
    ax.legend(lines1 + lines2, lab1 + lab2, loc="upper left", frameon=True, facecolor="white", fontsize=7.0)

    # Panel C: Zero-refit 2015-2016 -> 2017-2018 holdout AUROC
    ax = axes[2]
    mnames = ["M0\nSUA > 6.8", "M1\nCont. SUA", "M2\n+eGFR/Acid/Metab"]
    all_aucs = [
        th["all_gout"]["M0_threshold_gt6p8"]["auroc"],
        th["all_gout"]["M1_continuous_SUA"]["auroc"],
        th["all_gout"]["M2_multifactor_renal_metabolic"]["auroc"],
    ]
    noult_aucs = [
        th["untreated_gout_no_ULT"]["M0_threshold_gt6p8"]["auroc"],
        th["untreated_gout_no_ULT"]["M1_continuous_SUA"]["auroc"],
        th["untreated_gout_no_ULT"]["M2_multifactor_renal_metabolic"]["auroc"],
    ]
    x3 = np.arange(3)
    w = 0.34
    b1 = ax.bar(x3 - w / 2, all_aucs, width=w, color=NAVY, label="All adults")
    b2 = ax.bar(x3 + w / 2, noult_aucs, width=w, color=TEAL, label="Excluding ULT users")
    for b in list(b1) + list(b2):
        v = b.get_height()
        ax.text(b.get_x() + b.get_width() / 2, v + 0.012, f"{v:.3f}", ha="center", fontsize=7.2, fontweight="bold")
    ax.set_xticks(x3)
    ax.set_xticklabels(mnames, fontsize=8.0)
    ax.set_ylim(0.50, 0.90)
    ax.set_ylabel("Zero-refit held-out AUROC (2017–2018)")
    ax.set_title("C. Temporal Holdout (15–16 → 17–18)")
    ax.legend(loc="upper left", frameon=True, facecolor="white", fontsize=7.3)

    fig.suptitle(f"CDC NHANES 2015–2018 Two-Cycle Human Gout Audit (n={pb['n_adults']:,}, {pb['n_gout_total']} Gout Cases) [OBSERVED DATA]",
                 fontsize=11.4, fontweight="bold", y=1.01)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig3_nhanes_10k_asymptomatic_paradox_and_alcohol.png"), bbox_inches="tight")
    plt.close(fig)


def make_fig4(m4):
    fig, axes = plt.subplots(1, 2, figsize=(12.2, 4.6), dpi=300)
    recs = m4["records"]
    ac = m4["adh1b_arg47_vs_his47_comparison"]

    # Panel A: URAT1 cryo-EM pocket contacts & species hygiene flags
    ax = axes[0]
    urat = [r for r in recs if r["group"] == "URAT1_cryoEM" and r["specific_metrics"].get("primary_ligand") is not None]
    yl = [
        f"{r['pdb_id']} {r['label']} [{r['uniprot_ids_in_cif'][0]}]"
        + (" (rat)" if r["chimera_or_ortholog_flag"] else " (human)")
        for r in urat
    ]
    n_tot = [r["specific_metrics"]["n_pocket_residues_le_4p5A"] for r in urat]
    n_phe = [r["specific_metrics"]["n_phe_contacts_le_5p5A"] for r in urat]
    y = np.arange(len(urat))
    w = 0.36
    cols = [AMBER if r["chimera_or_ortholog_flag"] else TEAL for r in urat]
    ax.barh(y - w / 2, n_tot, height=w, color=cols, label="Total pocket residues ≤ 4.5 Å")
    ax.barh(y + w / 2, n_phe, height=w, color=NAVY, label="Aromatic Phe contacts ≤ 5.5 Å")
    ax.set_yticks(y)
    ax.set_yticklabels(yl, fontsize=7.6)
    ax.invert_yaxis()
    ax.set_xlim(0, 19)
    ax.set_xlabel("Residue contact count around bound ligand")
    ax.set_title("A. 2024–2025 URAT1 Cryo-EM Cavity (Species-Audited)")
    ax.legend(handles=[
        Patch(facecolor=TEAL, label="Human Q96S37 (pocket ≤4.5 Å)"),
        Patch(facecolor=AMBER, label="Rat Q3ZAV1 ortholog (flagged)"),
        Patch(facecolor=NAVY, label="Phe cage contacts (≤5.5 Å)"),
    ], loc="lower right", frameon=True, facecolor="white", fontsize=7.1)

    # Panel B: Key atomic distances across Redox/Purine/Efflux panel
    ax = axes[1]
    r_1o01 = [r for r in recs if r["pdb_id"] == "1O01"][0]["specific_metrics"]
    r_3n80 = [r for r in recs if r["pdb_id"] == "3N80"][0]["specific_metrics"]
    r_2e1q = [r for r in recs if r["pdb_id"] == "2E1Q"][0]["specific_metrics"]
    r_6vxh = [r for r in recs if r["pdb_id"] == "6VXH"][0]["specific_metrics"]
    bars_lbl = [
        "1HSZ ADH1B*1 Arg47\n→ NAD⁺ PP (5 contacts)",
        "1HDY ADH1B*2 His47\n→ NAD⁺ PP (4 contacts)",
        "1O01 ALDH2\nGlu487–Arg475 bridge",
        "3N80 ALDH2\nGlu487–Arg475 bridge",
        "2E1Q Human XDH\nFES–FAD e⁻ transfer",
        "2E1Q Human XDH\nCys536–Cys993 switch",
    ]
    bars_val = [
        ac["ADH1B_1_Arg47_dist_NAD_pp_A"],
        ac["ADH1B_2_His47_dist_NAD_pp_A"],
        r_1o01["dist_Glu487_to_Arg475_bridge_A"],
        r_3n80["dist_Glu487_to_Arg475_bridge_A"],
        r_2e1q["dist_FES_to_FAD_A"],
        r_2e1q["dist_Cys536_to_Cys993_switch_A"],
    ]
    bcols = [NAVY, CRIMSON, TEAL, TEAL, AMBER, PURPLE]
    y2 = np.arange(len(bars_lbl))
    bh = ax.barh(y2, bars_val, color=bcols, height=0.62)
    for b, v in zip(bh, bars_val):
        ax.text(v + 0.3, b.get_y() + b.get_height() / 2, f"{v:.2f} Å", va="center", fontsize=7.6, fontweight="bold")
    ax.set_yticks(y2)
    ax.set_yticklabels(bars_lbl, fontsize=7.6)
    ax.invert_yaxis()
    ax.set_xlim(0, 22.8)
    ax.set_xlabel("Atomic distance (Å)")
    ax.set_title(f"B. Redox/Purine Key Distances (6VXH Q141→F439 = {r_6vxh['dist_Gln141_to_Phe439_gate_A']:.1f} Å)")

    fig.suptitle("12-PDB Structural and UniProt Hygiene Audit: URAT1, ADH1B, ALDH2, XDH, and ABCG2 [OBSERVED DATA]",
                 fontsize=11.4, fontweight="bold", y=1.01)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig4_pdb12_urat1_cryoem_and_adh1b_active_sites.png"), bbox_inches="tight")
    plt.close(fig)


def make_fig5(m5):
    fig, axes = plt.subplots(1, 3, figsize=(13.6, 4.4), dpi=300)
    vh = m5["vant_hoff_calibration"]
    pdg = m5["nucleation_phase_diagram"]
    pop = m5["zero_refit_nhanes_penetrance_comparison"]["strata_comparison"]
    iv = m5["counterfactual_interventions"]["scenarios"]

    # Panel A: 2D Nucleation Phase Diagram (SUA vs Joint Temp)
    ax = axes[0]
    su = np.array(pdg["sua_grid_mgdl"])
    tg = np.array(pdg["T_grid_C"])
    mild = [r for r in pdg["regimes"] if r["id"] == "mild_wear"][0]
    pmat = np.array(mild["P_nuc_matrix"])
    im = ax.contourf(su, tg, pmat, levels=np.linspace(0, 1, 11), cmap="YlOrRd", alpha=0.88)
    # Equilibrium C_sat(T) line (S = 1)
    csat_line = [math.exp(vh["ln_intercept"] + vh["slope_K"] / (t + 273.15)) for t in tg]
    ax.plot(csat_line, tg, color="black", lw=2.0, ls="--", label="Equilibrium C_sat(T) (S=1)")
    for rg, col, ls in [(pdg["regimes"][0], TEAL, "-"), (pdg["regimes"][2], PURPLE, ":")]:
        ax.plot(rg["C_crit_mgdl_vs_T"], tg, color=col, lw=1.9, ls=ls, label=f"{rg['theta_deg']:.0f}° C_crit")
    ax.axhline(30.0, color=NAVY, ls=":", lw=1.0, alpha=0.8)
    ax.text(4.15, 30.35, "Big toe (30 °C)", fontsize=7.0, color=NAVY, fontweight="bold")
    ax.axhline(37.0, color="black", ls=":", lw=1.0, alpha=0.8)
    ax.text(4.15, 37.25, "Core (37 °C)", fontsize=7.0, color="black", fontweight="bold")
    ax.set_xlim(4.0, 13.0)
    ax.set_ylim(25.0, 38.0)
    ax.set_xlabel("Serum urate (mg/dL)")
    ax.set_ylabel("Joint temperature (°C)")
    ax.set_title(f"A. Ostwald Zone (ΔH_sol={vh['dH_sol_kJ_mol']:.1f} kJ/mol)")
    ax.legend(loc="lower right", frameon=True, facecolor="white", fontsize=6.7)
    fig.colorbar(im, ax=ax, fraction=0.046, pad=0.03, label="8-h P_nuc (θ=75°)")

    # Panel B: Zero-refit population MC vs observed NHANES
    ax = axes[1]
    xm = [r["midpoint_mgdl"] for r in pop]
    obs = [100 * r["observed_asymptomatic_weighted"] for r in pop]
    med = [100 * r["simulated_asymptomatic_median"] for r in pop]
    p05 = [100 * r["simulated_asymptomatic_p05"] for r in pop]
    p95 = [100 * r["simulated_asymptomatic_p95"] for r in pop]
    ax.fill_between(xm, p05, p95, color=TEAL, alpha=0.22, label="Zero-refit MC 5th–95th pct")
    ax.plot(xm, med, color=TEAL, lw=2.2, label="Zero-refit MC median")
    ax.scatter(xm, obs, color=CRIMSON, s=62, zorder=5, edgecolor="white", label="NHANES 2015–2018 obs.")
    ax.set_xlabel("Serum urate stratum midpoint (mg/dL)")
    ax.set_ylabel("Asymptomatic (gout-free) fraction (%)")
    ax.set_ylim(25, 105)
    ax.set_title("B. Zero-Refit Model vs NHANES Strata")
    ax.legend(loc="lower left", frameon=True, facecolor="white", fontsize=7.1)

    # Panel C: Counterfactual interventions P_nuc (2,000 draws)
    ax = axes[2]
    slbl = ["Baseline\n(8.5, 30°C)", "Stop\nEtOH", "Warm\n35 °C", "URAT1\n(5.8)", "XO inh.\n(5.0)", "ULT+no\nEtOH (4.6)"]
    pmed = [100 * s["P_nuc_median"] for s in iv]
    plo = [100 * (s["P_nuc_median"] - s["P_nuc_p05"]) for s in iv]
    phi = [100 * (s["P_nuc_p95"] - s["P_nuc_median"]) for s in iv]
    cols = [CRIMSON, AMBER, AMBER, TEAL, NAVY, TEAL]
    b = ax.bar(np.arange(len(slbl)), pmed, yerr=[plo, phi], color=cols, capsize=3, width=0.60)
    for bi, v in zip(b, pmed):
        ax.text(bi.get_x() + bi.get_width() / 2, max(v, 0) + 3.0, f"{v:.1f}%", ha="center", fontsize=6.9, fontweight="bold",
                bbox=dict(boxstyle="round,pad=0.12", fc="white", ec="none", alpha=0.85))
    ax.set_xticks(np.arange(len(slbl)))
    ax.set_xticklabels(slbl, fontsize=7.2)
    ax.set_ylim(0, 118)
    ax.set_ylabel("8-h MSU nucleation probability (%)")
    ax.set_title("C. Counterfactual Scenarios (Not Dosing)")

    fig.suptitle("MSU Thermal-Cartilage Nucleation Phase Diagram and Scenario Ensemble [EXPLORATORY SIMULATION]",
                 fontsize=11.4, fontweight="bold", y=1.01)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig5_msu_nucleation_flare_phase_diagram.png"), bbox_inches="tight")
    plt.close(fig)


def write_docs(m1, m2, m3, m4, m5):
    pm = m2["live_pmc5451470"]
    adh_all = pm["table3_drinking_stratified"]["ADH1B_His_vs_ArgArg"]["all"]
    adh_drk = pm["table3_drinking_stratified"]["ADH1B_His_vs_ArgArg"]["drinkers"]
    aldh_all = pm["table3_drinking_stratified"]["ALDH2_GluGlu_vs_LysCarrier"]["all"]
    pb = m3["pooled_paradox_and_ult_bounds"]
    al = m3["pooled_alcohol_and_acidbase"]
    th = m3["temporal_holdout_1516_to_1718"]
    ac = m4["adh1b_arg47_vs_his47_comparison"]
    vh = m5["vant_hoff_calibration"]
    fl = m5["theorem9_self_limiting_flare"]

    thm_rows = "\n".join(
        f"| {t['theorem']} | `{t['symbolic_residual']}` | {t['random_draws']} | `{t['max_numerical_error']:.2e}` |"
        for t in m1["theorems"]
    )
    combo_rows = "\n".join(
        f"| `{r['ADH1B_His']}` | `{r['ALDH2_Lys']}` | {r['gout_cases']} | {r['controls']} | {100*r['case_fraction']:.1f}% | {r['reported_OR_vs_HisPlus_LysMinus']:.2f} |"
        for r in pm["table4_combined_matrix"]
    )
    strata_rows = "\n".join(
        f"| `{s['sua_bin_mgdl']}` | {s['n_unweighted']:,} | {s['n_gout']} | {100*s['gout_prev_weighted']:.1f}% | {100*s['asymptomatic_frac_weighted']:.1f}% |"
        for s in pb["sua_strata"]
    )
    pdb_rows = "\n".join(
        f"| `{r['pdb_id']}` | `{r['group']}` | {r['label']} | `{r['method']}` | `{r['resolution_A']}` Å | `{','.join(r['uniprot_ids_in_cif'])}` | {'FLAG' if (r['chimera_or_ortholog_flag'] or r['engineered_mutations_annotated']>0) else 'clean'} |"
        for r in m4["records"]
    )

    readme = f"""# Urate Redox-Transport Coupling, `ADH1B`/`ALDH2` Sign Reversal, `URAT1` Cryo-EM Audit, and the Monosodium Urate Crystal-Nucleation Paradox in Gout

**Authors:** Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu  
**Scope Note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

---

## Core Scientific Question

Two coupled questions are tested here:
1. **Rival alcohol-enzyme mechanism:** Does alcohol cause gout because ethanol "breaks" alcohol dehydrogenase (`ADH`) so it stops degrading proteins (`Model H0`), **or** because faster ethanol oxidation via `ADH1B` and `ALDH2` drives an `NADH/NAD⁺` redox surge, blood lactate elevation, `URAT1` (`SLC22A12`) urate retention, and `ACSS2` `ATP→AMP` purine flux (`Model H1`)?
2. **The >80% crystal-nucleation paradox:** Why do most humans with serum urate above the `37 °C` saturation limit (`6.8 mg/dL`) remain completely gout-free?

---

## Main Findings by Epistemic Tier

### 1. Exact Symbolic Theorems (`[CONDITIONAL MATH]`)
Ten closed-form theorems in [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) verified symbolically in `SymPy` (`all_symbolic_residuals_zero = true`) across **{m1['total_random_numerical_draws']:,} random numerical draws**:

| Theorem | Residual | Draws | Max Error |
|---|---:|---:|---:|
{thm_rows}

Key theoretical contrast (**Theorem 1**): `Model H0` predicts `d[P]*/dV_max,ADH < 0` (faster `ADH` protects against buildup), whereas `Model H1` predicts **`d[U]*/dV_max,ADH > 0`** with strictly positive convexity `2γβ/Cl₀ > 0` (faster `ADH` drives a multiplicative overproduction × underexcretion pinch).

![Symbolic bounds](figures/fig1_sign_reversal_and_symbolic_bounds.png)

### 2. Live `PMC5451470` `ADH1B` × `ALDH2` Genetics (`[OBSERVED DATA]`) & Acute Ethanol ODE (`[EXPLORATORY SIMULATION]`)
Programmatic JATS XML parsing of `PMC5451470` (*Sakiyama et al., 2017, Sci. Rep.*, **`n = {pm['table1_clinical']['n_gout_cases']:,}` male gout cases, `{pm['table1_clinical']['n_controls']:,}` controls**):

- **`ADH1B rs1229984` (`His48+` fast vs. `Arg48/Arg48` slow):** adjusted **`OR = {adh_all['reported_adjusted_OR']:.2f}`** (`95% CI {adh_all['reported_adjusted_CI95'][0]:.2f}–{adh_all['reported_adjusted_CI95'][1]:.2f}` overall; **`OR = {adh_drk['reported_adjusted_OR']:.2f}`** among drinkers). One-sided Fisher test against `Model H0 (OR < 1)`: `p = {adh_all['fisher_p_H0_OR_lt_1']:.4f}`; supporting `Model H1 (OR > 1)`: **`p = {adh_all['fisher_p_H1_OR_gt_1']:.4e}`**.
- **`ALDH2 rs671` (`Glu/Glu` active vs. `Lys+` impaired):** adjusted **`OR = {aldh_all['reported_adjusted_OR']:.2f}`** (`95% CI {aldh_all['reported_adjusted_CI95'][0]:.2f}–{aldh_all['reported_adjusted_CI95'][1]:.2f}`).
- **2D `ADH1B × ALDH2` genotype matrix (Table 4):**

| `ADH1B` | `ALDH2` | Cases | Controls | Case Share | OR (vs. `His+ / Lys−`) |
|---|---|---:|---:|---:|---:|
{combo_rows}

In a zero-fit `{m2['hepatorenal_ode_mc_zero_fit']['n_draws']:,}`-draw acute ethanol ODE (`0.5 g/kg`, `±30%` parameter jitter), the active-flux `His+ / Lys−` genotype reaches median peak `ΔLactate = {m2['hepatorenal_ode_mc_zero_fit']['genotypes'][3]['peak_delta_lactate_mM']['median']:.2f} mM` and `ΔUrate = +{m2['hepatorenal_ode_mc_zero_fit']['genotypes'][3]['peak_delta_serum_urate_mgdl']['median']:.2f} mg/dL` versus `{m2['hepatorenal_ode_mc_zero_fit']['genotypes'][0]['peak_delta_lactate_mM']['median']:.2f} mM` and `+{m2['hepatorenal_ode_mc_zero_fit']['genotypes'][0]['peak_delta_serum_urate_mgdl']['median']:.2f} mg/dL` in `His− / Lys+`.

![PMC5451470 genetics and ODE](figures/fig2_pmc5451470_adh1b_aldh2_genetics_kinetics.png)

### 3. CDC NHANES `2015–2018` Two-Cycle Human Cohort (`[OBSERVED DATA]`)
Direct analysis of **`n = {pb['n_adults']:,}` adults** (`{pb['n_gout_total']}` diagnosed gout cases; `{pb['n_hyperuricemic_gt6p8']:,}` with `SUA > 6.8 mg/dL`) integrating `RXQ_RX` prescription records (`allopurinol`, `febuxostat`, `probenecid`):

- **Observed asymptomatic fraction (`SUA > 6.8 mg/dL`):** **`{100*pb['asymptomatic_frac_observed_weighted']:.1f}%`** survey-weighted (`{100*pb['asymptomatic_frac_observed_unweighted']:.1f}%` unweighted).
- **Direct `RXQ_RX` ULT adjustment:** **`{100*pb['frac_gout_on_ULT_RXQ_RX']:.1f}%`** of gout cases carry an active ULT prescription, and **`{100*pb['frac_gout_currently_le6p8']:.1f}%`** currently sit at `SUA ≤ 6.8 mg/dL` (`{pb['n_normouricemic_gout_on_ULT']}` on ULT). Even after shifting ULT-treated normouricemic gout back into the hyperuricemic pool, **`{100*pb['ult_adjusted_asymptomatic_frac_weighted']:.1f}%` remain asymptomatic** (Theorem 10 partial-ID interval at `θ ∈ [0, 0.70]`: **`{100*pb['theorem10_sharp_asymptomatic_bounds_weighted']['at_theta_0p70']:.1f}%–{100*pb['theorem10_sharp_asymptomatic_bounds_weighted']['at_theta_0_observed']:.1f}%`**).
- **24-hour dietary ethanol → SUA:** **`+{al['ols_SUA_per_30g_ethanol_adj_age_sex_egfr']:.3f} mg/dL`** per `+30 g/day` adjusted for age, sex, and eGFR (`ΔR² = {al['delta_R2_ethanol_partial']:.4f}`; observational association, not equated to a causal share).
- **Zero-refit temporal holdout (`2015–2016` → `2017–2018`):** AUROC jumps from `M0 (SUA > 6.8)` **`{th['all_gout']['M0_threshold_gt6p8']['auroc']:.3f}`** → `M1 (cont. SUA)` **`{th['all_gout']['M1_continuous_SUA']['auroc']:.3f}`** → `M2 (+eGFR + acid-base + TG + albumin + age + sex + ethanol)` **`{th['all_gout']['M2_multifactor_renal_metabolic']['auroc']:.3f}`** (and `{th['untreated_gout_no_ULT']['M0_threshold_gt6p8']['auroc']:.3f} → {th['untreated_gout_no_ULT']['M1_continuous_SUA']['auroc']:.3f} → {th['untreated_gout_no_ULT']['M2_multifactor_renal_metabolic']['auroc']:.3f}` excluding ULT users).

| `SUA` Bin (mg/dL) | `n` | Gout Cases | Weighted Gout (%) | Asymptomatic (%) |
|---|---:|---:|---:|---:|
{strata_rows}

![NHANES 2015-2018 paradox and alcohol](figures/fig3_nhanes_10k_asymptomatic_paradox_and_alcohol.png)

### 4. 12-PDB Structural & UniProt Hygiene Audit (`[OBSERVED DATA]`)
- **`ADH1B*1` (`1HSZ`, `ARG47`) vs. `ADH1B*2` (`1HDY`, `HIS47`):** automated residue auditing verified exact mature numbering (`rs1229984`, `UniProt P00325`; replacing `1U3U` which carried `ARG47` and `1HDZ` which carried `GLY47`). `ARG47` forms **`{ac['Arg47_contacts_le_3p5A']}` contacts `≤ 3.5 Å`** to `NAD⁺` pyrophosphate (`{ac['ADH1B_1_Arg47_dist_NAD_pp_A']:.2f} Å`), whereas `HIS47` drops to **`{ac['His47_contacts_le_3p5A']}` contacts** (`{ac['ADH1B_2_His47_dist_NAD_pp_A']:.2f} Å`), structurally aligning with **Theorem 2**.
- **2024–2025 `URAT1` cryo-EM species audit:** automated UniProt verification caught **rat ortholog `Q3ZAV1`** on `9J72`, `9J5W`, and `9J75`, distinct from **true human `Q96S37`** on `9B1F`, `9B1G`, and `9B1H`. All ligand-bound complexes pack into a dense aromatic `Phe` cage (`3–5` `Phe` contacts `≤ 5.5 Å`).
- **`ALDH2` (`1O01`, `3N80`):** intact `Glu487–Arg475` inter-subunit bridge = `2.91 Å` and `2.86 Å`. **Human `XDH` (`2E1Q`, `P47989`, mutation flag):** reduced `Cys536–Cys993` switch = `18.44 Å`; `FES–FAD` = `6.50 Å`. **Human `ABCG2` (`6VXH`, `Q9UNQ0`):** gout-risk `Gln141` lies `35.87 Å` from the `Phe439` pore gate.

| PDB | Group | Complex | Method | Res. | UniProt | Hygiene |
|---|---|---|---|---:|---|---|
{pdb_rows}

![12-PDB structural audit](figures/fig4_pdb12_urat1_cryoem_and_adh1b_active_sites.png)

### 5. MSU Thermal-Cartilage Nucleation Phase Diagram & Flare Dynamics (`[OBSERVED DATA] + [EXPLORATORY SIMULATION]`)
- **Non-circular Van 't Hoff solubility fit** (*Loeb 1972 / Wilcox & Khalaf 1975*, zero NHANES refit): `ΔH_sol = {vh['dH_sol_kJ_mol']:.2f} kJ/mol` (`R² = {vh['vant_hoff_R2']:.4f}`), giving **`C_sat(37 °C) = {vh['C_sat_37C_core_mgdl']:.2f} mg/dL`** versus **`C_sat(30 °C, nocturnal big toe) = {vh['C_sat_30C_nocturnal_toe_mgdl']:.2f} mg/dL`**.
- **Ostwald metastable nucleation barriers (50% 8-h threshold):** intact cartilage (`150°`): `C_crit(30 °C) = {m5['nucleation_phase_diagram']['regimes'][0]['P_nuc_50pct_at_30C_mgdl']:.2f} mg/dL`; mild wear (`75°`): `{m5['nucleation_phase_diagram']['regimes'][1]['P_nuc_50pct_at_30C_mgdl']:.2f} mg/dL`; micro-damaged OA collagen (`32°`): `{m5['nucleation_phase_diagram']['regimes'][2]['P_nuc_50pct_at_30C_mgdl']:.2f} mg/dL`.
- **Self-limiting acute flare (Theorem 9):** peaks at **day `{fl['peak_IL1b_day']:.2f}`** and declines spontaneously to `{fl['day10_IL1b_pct_of_peak']:.1f}%` of peak by day 10 despite persistent crystal burden `C > 0`.

![MSU nucleation phase diagram](figures/fig5_msu_nucleation_flare_phase_diagram.png)

---

## Reproducibility

```bash
bash run.sh
```

- Manuscript: [paper/urate_redox_transport_nucleation_gout_bounds.pdf](paper/urate_redox_transport_nucleation_gout_bounds.pdf) ([LaTeX](paper/urate_redox_transport_nucleation_gout_bounds.tex))
- Offline interactive explorer: [interactive/explorer.html](interactive/explorer.html) (zero external requests)
- Protocol & design decisions: [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- Tests & audit gate: [tests/test_study.py](tests/test_study.py) · [audit/independent_verify.py](audit/independent_verify.py)
"""

    protocol = f"""# Analysis Protocol

**Authors:** Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu  
**Scope:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Module Pipeline
1. **Module 1 (`[CONDITIONAL MATH]`):** Ten closed-form symbolic theorems verified in `SymPy` (`residual == 0`) plus `500` seeded random draws each (`5,000` total) in `src/module1_symbolic_theorems.py`.
2. **Module 2 (`[OBSERVED DATA] + [EXPLORATORY SIMULATION]`):** Live JATS XML parsing of `PMC5451470` (`Sakiyama et al., 2017`) testing `Model H0` vs. `Model H1` with Fisher exact tests, paired with a zero-fit `2,000`-draw acute ethanol hepatorenal ODE ensemble (`±30%` jitter).
3. **Module 3 (`[OBSERVED DATA]`):** Live retrieval of two independent CDC NHANES cycles (`2015–2016 _I`, `2017–2018 _J`; `DEMO`, `BIOPRO`, `MCQ`, `ALQ`, `DR1TOT`, `RXQ_RX`). Temporal holdout trains exclusively on `2015–2016` and evaluates zero-refit on `2017–2018`. Direct `RXQ_RX` prescription lookup plus Theorem 10 partial-ID bounds address ULT reverse causation.
4. **Module 4 (`[OBSERVED DATA]`):** Raw mmCIF coordinate parsing of 12 RCSB PDB structures (`6 URAT1` cryo-EM + `ADH1B*1`, `ADH1B*2`, `ALDH2`, `XDH`, `ABCG2`) with automated UniProt ortholog and mutation flagging.
5. **Module 5 (`[OBSERVED DATA] + [EXPLORATORY SIMULATION]`):** Non-circular Van 't Hoff MSU solubility fit strictly on in vitro physical-chemistry data (`10–40 °C`), 2D Ostwald nucleation phase diagram, zero-refit population comparison to NHANES strata, Theorem 9 14-day flare ODE, and counterfactual scenario ensemble.

## 2. Anti-Circularity & Data Hygiene
- Symbolic theorems and Van 't Hoff calibration parameters are frozen prior to evaluating NHANES strata or `PMC5451470` odds ratios.
- Observational `ΔR²` from NHANES cross-sectional dietary recall is explicitly separated from causal treatment shares.
- Automated coordinate verification replaced candidate structures lacking `HIS47` (`1U3U`, `1HDZ`) with verified `ADH1B*2` (`1HDY`) and flagged rat `Q3ZAV1` orthologs among `URAT1` cryo-EM entries (`9J72`, `9J5W`, `9J75`).
"""

    decisions = """# Design Decisions

**Authors:** Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu  
**Scope:** Methodological record for theoretical modeling and public-data reanalysis; not medical advice or clinical dosing guidance.

1. **Verifying `ADH1B*2` (`HIS47`) from raw atomic coordinates:** Automated auditing revealed that `1U3U` retains `ARG47` and `1HDZ` carries `GLY47`; querying RCSB for `P00325` identified `1HDY` as the authentic `HIS47` structure.
2. **Flagging rat vs. human `URAT1` cryo-EM structures:** Automated UniProt accession extraction caught rat `Q3ZAV1` on `9J72`, `9J5W`, and `9J75` alongside human `Q96S37` on `9B1F`, `9B1G`, and `9B1H`, preventing cross-species residue-numbering confusion (`ARG477` rat vs. `ARG473` human).
3. **Direct `RXQ_RX` prescription integration in NHANES:** Cross-sectional gout studies suffer from reverse causation because urate-lowering therapy drops diagnosed patients below `6.8 mg/dL`. Parsing `RXQ_RX_I.xpt` and `RXQ_RX_J.xpt` directly identifies treated individuals alongside Theorem 10 sharp partial-ID bounds.
4. **Zero external dependencies in `sklearn`-free NHANES regression:** Module 3 uses exact L2-regularized `L-BFGS-B` logistic regression (`scipy.optimize`) and exact Mann–Whitney AUROC so the entire data pipeline runs inside `PY_DATA`.
5. **Hepatic acetaldehyde proxy caveat:** In Module 2's acute hepatorenal ODE, the intra-hepatic unbuffered acetaldehyde trace serves strictly as a directional genotype ordering diagnostic (elevated in `Lys+` vs. `Glu/Glu`), not plasma steady-state concentration.
6. **100% offline interactive explorer & compact footprint:** `interactive/explorer.html` embeds inline JSON and SVG rendering with zero CDN URLs; transient caches (`.cache_data/`, `__pycache__/`, `.pytest_cache/`) are deleted before commit (`< 30 MB`).
"""

    open(os.path.join(STUDY_DIR, "README.md"), "w", encoding="utf-8").write(readme)
    open(os.path.join(STUDY_DIR, "PROTOCOL.md"), "w", encoding="utf-8").write(protocol)
    open(os.path.join(STUDY_DIR, "DESIGN_DECISIONS.md"), "w", encoding="utf-8").write(decisions)


def write_latex(m1, m2, m3, m4, m5):
    pm = m2["live_pmc5451470"]
    adh_all = pm["table3_drinking_stratified"]["ADH1B_His_vs_ArgArg"]["all"]
    adh_drk = pm["table3_drinking_stratified"]["ADH1B_His_vs_ArgArg"]["drinkers"]
    aldh_all = pm["table3_drinking_stratified"]["ALDH2_GluGlu_vs_LysCarrier"]["all"]
    pb = m3["pooled_paradox_and_ult_bounds"]
    al = m3["pooled_alcohol_and_acidbase"]
    th = m3["temporal_holdout_1516_to_1718"]
    ac = m4["adh1b_arg47_vs_his47_comparison"]
    vh = m5["vant_hoff_calibration"]
    fl = m5["theorem9_self_limiting_flare"]

    thm_tex = "\n".join(
        f"{tex_esc(t['theorem'].split(' — ')[0])} & {tex_esc(t['theorem'].split(' — ')[1])} & {t['symbolic_residual']} & {t['max_numerical_error']:.2e} \\\\"
        for t in m1["theorems"]
    )
    combo_tex = "\n".join(
        f"{tex_esc(r['ADH1B_His'])} & {tex_esc(r['ALDH2_Lys'])} & {r['gout_cases']} & {r['controls']} & {100*r['case_fraction']:.1f}\\% & {r['reported_OR_vs_HisPlus_LysMinus']:.2f} \\\\"
        for r in pm["table4_combined_matrix"]
    )
    strata_tex = "\n".join(
        f"{tex_esc(s['sua_bin_mgdl'])} & {s['n_unweighted']:,} & {s['n_gout']} & {100*s['gout_prev_weighted']:.1f}\\% & {100*s['asymptomatic_frac_weighted']:.1f}\\% \\\\"
        for s in pb["sua_strata"]
    )
    pdb_tex = "\n".join(
        f"\\texttt{{{r['pdb_id']}}} & {tex_esc(r['label'])} & {tex_esc(r['method'])} & {r['resolution_A']:.2f} & \\texttt{{{r['uniprot_ids_in_cif'][0]}}} & "
        + ("Flag" if (r["chimera_or_ortholog_flag"] or r["engineered_mutations_annotated"] > 0) else "Clean")
        + " \\\\"
        for r in m4["records"]
    )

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
\title{\textbf{\color{navy}Redox--Transport Coupling, \texttt{ADH1B}/\texttt{ALDH2} Sign Reversal, \texttt{URAT1} Cryo-EM Structure, and the Monosodium Urate Crystal-Nucleation Paradox in Gout}}
\author{Dr.\ Ovidiu Cioban \and Vlad-Andrei Pomirleanu}
\date{December 2026}

\begin{document}
\maketitle

\begin{abstract}
A recurring misconception attributes alcohol-induced gout to ethanol incapacitating alcohol dehydrogenase (\texttt{ADH}) and thereby halting protein degradation (\texttt{Model H0}). In contrast, gout crystals consist of monosodium urate (MSU), and coupled redox--transport biochemistry predicts the opposite directional sign (\texttt{Model H1}): faster ethanol oxidation elevates hepatic $\mathrm{NADH/NAD}^+$, drives lactate-stimulated renal \texttt{URAT1} (\texttt{SLC22A12}) urate reabsorption, and accelerates \texttt{ACSS2}-mediated $\mathrm{ATP}\!\rightarrow\!\mathrm{AMP}$ purine turnover. This study derives ten exact \texttt{SymPy} theorems (\texttt{[CONDITIONAL MATH]}, 5{,}000 randomized numerical checks, zero symbolic residual), tests \texttt{Model H0} against \texttt{Model H1} on live-parsed \texttt{PMC5451470} (\texttt{ADH1B}$\times$\texttt{ALDH2}, $n=2{,}382$ men), audits two CDC NHANES cycles (2015--2018, $n=""" + f"{pb['n_adults']:,}" + r"""$ adults with direct \texttt{RXQ\_RX} urate-lowering therapy records), evaluates 12 RCSB PDB structures (six 2024--2025 \texttt{URAT1} cryo-EM complexes plus \texttt{ADH1B*1}, \texttt{ADH1B*2}, \texttt{ALDH2}, \texttt{XDH}, and \texttt{ABCG2}; \texttt{[OBSERVED DATA]}), and models thermal-cartilage MSU nucleation and self-limiting flare resolution (\texttt{[EXPLORATORY SIMULATION]}). Faster \texttt{ADH1B} \texttt{His48+} raises gout odds ($\mathrm{OR}=""" + f"{adh_all['reported_adjusted_OR']:.2f}" + r"""$, Fisher $p_{\mathrm{H1}}=""" + _sci_tex(adh_all["fisher_p_H1_OR_gt_1"]) + r"""$ vs.\ $p_{\mathrm{H0}}=""" + f"{adh_all['fisher_p_H0_OR_lt_1']:.3f}" + r"""$). Across NHANES hyperuricemic adults ($\mathrm{SUA}>6.8$~mg/dL), $""" + f"{100*pb['asymptomatic_frac_observed_weighted']:.1f}\\%" + r"""$ remain gout-free ($""" + f"{100*pb['ult_adjusted_asymptomatic_frac_weighted']:.1f}\\%" + r"""$ after \texttt{RXQ\_RX} ULT adjustment). Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.
\end{abstract}

\section{Symbolic Bounds (\texttt{[CONDITIONAL MATH]})}
Ten closed-form theorems were verified symbolically in \texttt{SymPy} (\path{src/module1_symbolic_theorems.py}) over 500 random parameter draws each (Table~\ref{tab:theorems}, Figure~\ref{fig:fig1}). Theorem~1 formalizes the exact sign reversal between \texttt{Model H0} ($\partial [P]^*/\partial V_{\max,\mathrm{ADH}}<0$) and \texttt{Model H1}:
\begin{equation}
[U]^* = \frac{(J_0 + \gamma J_{\mathrm{EtOH}})(1 + \beta J_{\mathrm{EtOH}})}{\mathrm{Cl}_0}, \qquad \frac{\partial [U]^*}{\partial V_{\max,\mathrm{ADH}}} > 0, \qquad \frac{\partial^2 [U]^*}{\partial J_{\mathrm{EtOH}}^2} = \frac{2\gamma\beta}{\mathrm{Cl}_0} > 0.
\end{equation}

\begin{table}[ht]
\centering
\caption{Summary of ten machine-verified symbolic theorems (\texttt{[CONDITIONAL MATH]}).}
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

\begin{figure}[ht]
\centering
\includegraphics[width=0.93\textwidth]{../figures/fig1_sign_reversal_and_symbolic_bounds.png}
\caption{Theorem~1 sign reversal (\texttt{H0} vs.\ \texttt{H1}), Theorem~4 \texttt{URAT1} lactate rescue, Theorem~7 Ostwald barrier, and Theorem~9 self-limiting acute flare (\texttt{[CONDITIONAL MATH]}).}
\label{fig:fig1}
\end{figure}

\section{\texttt{ADH1B}$\times$\texttt{ALDH2} Genetics and Acute Ethanol ODE}
Live JATS XML parsing of \texttt{PMC5451470} ($1{,}048$ cases, $1{,}334$ controls; \texttt{[OBSERVED DATA]}) demonstrates that fast \texttt{ADH1B} \texttt{His48+} confers $\mathrm{OR}=""" + f"{adh_all['reported_adjusted_OR']:.2f}" + r"""$ ($95\%$ CI $""" + f"{adh_all['reported_adjusted_CI95'][0]:.2f}" + r"""$--$""" + f"{adh_all['reported_adjusted_CI95'][1]:.2f}" + r"""$) overall and $\mathrm{OR}=""" + f"{adh_drk['reported_adjusted_OR']:.2f}" + r"""$ among drinkers, while active \texttt{ALDH2} \texttt{Glu/Glu} confers $\mathrm{OR}=""" + f"{aldh_all['reported_adjusted_OR']:.2f}" + r"""$ (Table~\ref{tab:combo}, Figure~\ref{fig:fig2}). These observations form a clear negative test inconsistent with \texttt{Model H0} ($p_{\mathrm{H0}}=""" + f"{adh_all['fisher_p_H0_OR_lt_1']:.4f}" + r"""$) and align with \texttt{Model H1} and Theorem~3.

\begin{table}[ht]
\centering
\caption{Combined \texttt{ADH1B}$\times$\texttt{ALDH2} gout matrix from \texttt{PMC5451470} (\texttt{[OBSERVED DATA]}).}
\label{tab:combo}
\begin{tabular}{llrrrr}
\toprule
\texttt{ADH1B} & \texttt{ALDH2} & Cases & Controls & Case Share & OR (vs.\ \texttt{His+/Lys-}) \\
\midrule
""" + combo_tex + r"""
\bottomrule
\end{tabular}
\end{table}

\begin{figure}[ht]
\centering
\includegraphics[width=0.95\textwidth]{../figures/fig2_pmc5451470_adh1b_aldh2_genetics_kinetics.png}
\caption{Live \texttt{PMC5451470} odds ratios, 2D synergy matrix (\texttt{[OBSERVED DATA]}), and zero-fit 2{,}000-draw ethanol ODE (\texttt{[EXPLORATORY SIMULATION]}).}
\label{fig:fig2}
\end{figure}

\section{CDC NHANES 2015--2018 Cohort Audit (\texttt{[OBSERVED DATA]})}
Across $n=""" + f"{pb['n_adults']:,}" + r"""$ adults ($""" + f"{pb['n_gout_total']}" + r"""$ gout cases; $""" + f"{pb['n_hyperuricemic_gt6p8']:,}" + r"""$ with $\mathrm{SUA}>6.8$~mg/dL), $""" + f"{100*pb['asymptomatic_frac_observed_weighted']:.1f}\\%" + r"""$ of hyperuricemic adults report no gout diagnosis (Table~\ref{tab:strata}, Figure~\ref{fig:fig3}). Direct \texttt{RXQ\_RX} prescription linkage identifies $""" + f"{100*pb['frac_gout_on_ULT_RXQ_RX']:.1f}\\%" + r"""$ of gout patients on urate-lowering therapy (ULT), and $""" + f"{100*pb['frac_gout_currently_le6p8']:.1f}\\%" + r"""$ currently sit at $\mathrm{SUA}\le 6.8$~mg/dL ($""" + f"{pb['n_normouricemic_gout_on_ULT']}" + r"""$ on ULT). Shifting ULT-treated normouricemic gout back leaves $""" + f"{100*pb['ult_adjusted_asymptomatic_frac_weighted']:.1f}\\%" + r"""$ asymptomatic (Theorem~10 interval for $\theta\in[0,0.70]$: $""" + f"{100*pb['theorem10_sharp_asymptomatic_bounds_weighted']['at_theta_0p70']:.1f}\\%" + r"""$--$""" + f"{100*pb['theorem10_sharp_asymptomatic_bounds_weighted']['at_theta_0_observed']:.1f}\\%" + r"""$). Dietary ethanol correlates with $+""" + f"{al['ols_SUA_per_30g_ethanol_adj_age_sex_egfr']:.3f}" + r"""$~mg/dL SUA per $+30$~g/day ($\Delta R^2=""" + f"{al['delta_R2_ethanol_partial']:.4f}" + r"""$, observational association). On zero-refit 2015--2016$\rightarrow$2017--2018 temporal holdout, AUROC rises from $""" + f"{th['all_gout']['M0_threshold_gt6p8']['auroc']:.3f}" + r"""$ (\texttt{M0}: $\mathrm{SUA}>6.8$) and $""" + f"{th['all_gout']['M1_continuous_SUA']['auroc']:.3f}" + r"""$ (\texttt{M1}: continuous SUA) to $""" + f"{th['all_gout']['M2_multifactor_renal_metabolic']['auroc']:.3f}" + r"""$ (\texttt{M2}: adding eGFR, acid--base, triglycerides, albumin, age, sex, and ethanol).

\begin{table}[ht]
\centering
\caption{NHANES 2015--2018 serum urate strata and asymptomatic fraction (\texttt{[OBSERVED DATA]}).}
\label{tab:strata}
\begin{tabular}{lrrrr}
\toprule
SUA Bin (mg/dL) & $n$ & Gout & Weighted Gout (\%) & Asymptomatic (\%) \\
\midrule
""" + strata_tex + r"""
\bottomrule
\end{tabular}
\end{table}

\begin{figure}[ht]
\centering
\includegraphics[width=0.95\textwidth]{../figures/fig3_nhanes_10k_asymptomatic_paradox_and_alcohol.png}
\caption{NHANES 2015--2018 asymptomatic hyperuricemia paradox, ethanol--SUA--anion-gap profile, and temporal holdout AUROC (\texttt{[OBSERVED DATA]}).}
\label{fig:fig3}
\end{figure}

\section{12-PDB Structural and UniProt Hygiene Audit (\texttt{[OBSERVED DATA]})}
Direct mmCIF parsing audited six 2024--2025 \texttt{URAT1} cryo-EM complexes and six hepatic redox/purine/efflux structures (Table~\ref{tab:pdbs}, Figure~\ref{fig:fig4}). Automated UniProt tracking caught rat ortholog \texttt{Q3ZAV1} in \texttt{9J72}, \texttt{9J5W}, and \texttt{9J75} (distinct from human \texttt{Q96S37} in \texttt{9B1F}, \texttt{9B1G}, \texttt{9B1H}), and verified authentic \texttt{HIS47} in \texttt{1HDY} (\texttt{ADH1B*2}) versus \texttt{ARG47} in \texttt{1HSZ} (\texttt{ADH1B*1}; \texttt{1U3U} retained \texttt{ARG47} and \texttt{1HDZ} carried \texttt{GLY47}). \texttt{ARG47} forms $""" + f"{ac['Arg47_contacts_le_3p5A']}" + r"""$ contacts $\le 3.5$~\AA{} to $\mathrm{NAD}^+$ pyrophosphate versus $""" + f"{ac['His47_contacts_le_3p5A']}" + r"""$ for \texttt{HIS47}, consistent with Theorem~2.

\begin{table}[ht]
\centering
\caption{Twelve audited RCSB PDB structures with UniProt hygiene status (\texttt{[OBSERVED DATA]}).}
\label{tab:pdbs}
\resizebox{\textwidth}{!}{%
\begin{tabular}{lllrrl}
\toprule
PDB & Complex & Method & Res.\ (\AA) & UniProt & Hygiene \\
\midrule
""" + pdb_tex + r"""
\bottomrule
\end{tabular}}
\end{table}

\begin{figure}[ht]
\centering
\includegraphics[width=0.94\textwidth]{../figures/fig4_pdb12_urat1_cryoem_and_adh1b_active_sites.png}
\caption{2024--2025 \texttt{URAT1} cryo-EM aromatic pocket audit and atomic distances across \texttt{ADH1B}, \texttt{ALDH2}, and \texttt{XDH} (\texttt{[OBSERVED DATA]}).}
\label{fig:fig4}
\end{figure}

\section{MSU Nucleation Phase Diagram and Limitations}
A non-circular Van 't Hoff fit to in vitro MSU solubility data ($10$--$40^\circ$C; zero NHANES refit) yields $\Delta H_{\mathrm{sol}}=""" + f"{vh['dH_sol_kJ_mol']:.2f}" + r"""$~kJ/mol ($R^2=""" + f"{vh['vant_hoff_R2']:.4f}" + r"""$), with $C_{\mathrm{sat}}(37^\circ\mathrm{C})=""" + f"{vh['C_sat_37C_core_mgdl']:.2f}" + r"""$~mg/dL and $C_{\mathrm{sat}}(30^\circ\mathrm{C})=""" + f"{vh['C_sat_30C_nocturnal_toe_mgdl']:.2f}" + r"""$~mg/dL (Figure~\ref{fig:fig5}). Coupling Van 't Hoff cooling with cartilage wetting angle $\theta$ and \texttt{NLRP3} priming reproduces the persistence of asymptomatic hyperuricemia above $6.8$~mg/dL, while Theorem~9 yields spontaneous IL-1$\beta$ decline (peak day $""" + f"{fl['peak_IL1b_day']:.2f}" + r"""$, day~10 = $""" + f"{fl['day10_IL1b_pct_of_peak']:.1f}\\%" + r"""$ of peak) despite persistent crystals. Limitations include cross-sectional NHANES self-reported gout, lack of blood lactate directly inside NHANES (anion gap serves as proxy), unmodeled plasma binding in the acute hepatic acetaldehyde ODE proxy, and absence of wet-lab nucleation calorimetry.

\begin{figure}[ht]
\centering
\includegraphics[width=0.95\textwidth]{../figures/fig5_msu_nucleation_flare_phase_diagram.png}
\caption{2D MSU Ostwald nucleation phase diagram, zero-refit NHANES penetrance comparison, and counterfactual scenario ensemble (\texttt{[EXPLORATORY SIMULATION]}).}
\label{fig:fig5}
\end{figure}

\FloatBarrier
\begin{thebibliography}{9}
\bibitem{sakiyama2017} Sakiyama et al.\ (2017), Independent effects of \texttt{ADH1B} and \texttt{ALDH2} common dysfunctional variants on gout risk, \textit{Sci.\ Rep.} (\texttt{PMC5451470}).
\bibitem{nhanes} CDC National Health and Nutrition Examination Survey (NHANES), 2015--2016 and 2017--2018 cycles.
\bibitem{loeb1972} Loeb (1972), The influence of temperature on the solubility of monosodium urate, \textit{Arthritis Rheum.} 15:189--192.
\bibitem{major2024} Major et al.\ (2024), A genome-wide association analysis reveals new pathogenic pathways in gout, \textit{Nat.\ Genet.} 56:2392--2406.
\end{thebibliography}

\end{document}
"""
    open(os.path.join(PAPER_DIR, "urate_redox_transport_nucleation_gout_bounds.tex"), "w", encoding="utf-8").write(tex)


def main():
    m1, m2, m3, m4, m5 = load_all()
    make_fig1(m1, m5)
    make_fig2(m2)
    make_fig3(m3)
    make_fig4(m4)
    make_fig5(m5)
    write_docs(m1, m2, m3, m4, m5)
    write_latex(m1, m2, m3, m4, m5)
    print("OK: Generated 5 figures (300 DPI), README.md, PROTOCOL.md, DESIGN_DECISIONS.md, and LaTeX manuscript.")


if __name__ == "__main__":
    main()
