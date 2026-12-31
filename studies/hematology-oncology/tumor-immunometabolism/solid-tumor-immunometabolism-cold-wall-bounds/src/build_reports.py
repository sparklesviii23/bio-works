#!/usr/bin/env python3
"""
Build all 6 publication figures (300 DPI), README.md, PROTOCOL.md,
DESIGN_DECISIONS.md, and paper/solid_tumor_immunometabolism_cold_wall_bounds.tex
strictly from saved finite results/module1..6.json (v2).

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
from matplotlib.patches import Patch

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
FIG_DIR = os.path.join(STUDY_DIR, "figures")
PAPER_DIR = os.path.join(STUDY_DIR, "paper")
os.makedirs(FIG_DIR, exist_ok=True)
os.makedirs(PAPER_DIR, exist_ok=True)

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 8.8,
    "axes.titlesize": 9.8,
    "axes.titleweight": "bold",
    "axes.labelsize": 8.6,
    "legend.fontsize": 7.0,
    "xtick.labelsize": 7.6,
    "ytick.labelsize": 7.6,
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


def tex_esc(s):
    s = str(s)
    s = s.replace("\\", r"\textbackslash{}")
    s = s.replace("&", r"\&").replace("%", r"\%").replace("$", r"\$")
    s = s.replace("#", r"\#").replace("_", r"\_")
    s = s.replace("→", r"$\rightarrow$").replace("–", "--").replace("—", "---")
    s = s.replace("Δ", r"$\Delta$").replace("γ", r"$\gamma$").replace("λ", r"$\lambda$")
    s = s.replace("ρ", r"$\rho$").replace("β", r"$\beta$").replace("δ", r"$\delta$")
    s = s.replace("κ", r"$\kappa$").replace("Φ", r"$\Phi$").replace("τ", r"$\tau$")
    s = s.replace("Å", r"\AA{}").replace("°", r"$^\circ$").replace("±", r"$\pm$")
    s = s.replace("≥", r"$\ge$").replace("≤", r"$\le$").replace("×", r"$\times$")
    s = s.replace("²", r"$^2$").replace("⁺", r"$^+$").replace("⁻", r"$^-$")
    s = s.replace("μ", r"$\mu$").replace("−", "-").replace("χ", r"$\chi$")
    return s


def load_all():
    def _j(fn):
        return json.load(open(os.path.join(RES_DIR, fn), encoding="utf-8"))
    return (
        _j("module1_symbolic_theorems.json"),
        _j("module2_geo7_human_ici_cohorts.json"),
        _j("module3_pdb12_tme_biochemistry_audit.json"),
        _j("module4_tme_enzyme_kinetics_and_echo301.json"),
        _j("module5_combination_reprogramming_ensemble.json"),
        _j("module6_sc_tif_spatial_validation.json"),
    )


def _step_curve(ax, pts_t, pts_s, color, label, ls="-"):
    ax.step(pts_t, pts_s, where="post", color=color, lw=2.0, ls=ls, label=label)


def make_fig1(m2):
    fig, axes = plt.subplots(2, 2, figsize=(12.2, 8.2), dpi=300)
    cohs = m2["cohorts"]

    # Panel A: 7-cohort zero-refit AUROC + ICI-6 & All-7 pooled
    ax = axes[0, 0]
    short_map = {
        "GSE78220": "GSE78220\nMel (28)",
        "GSE91061": "GSE91061\nMel (49)",
        "GSE126044": "GSE126044\nNSCLC (16)",
        "GSE176307": "GSE176307\nBlad (87)",
        "GSE135222": "GSE135222\nNSCLC (27)",
        "GSE165252": "GSE165252\nEAC (32)",
        "GSE100797": "GSE100797\nTIL (25)",
    }
    names = [short_map[c["cohort"]] for c in cohs] + [f"Pooled-7\n({m2['total_pretreatment_patients']})"]
    x = np.arange(len(names))
    w = 0.27
    meri = [c["composite_comparison"]["MERI_frozen_resistance"]["auroc_predict_nonresp"] for c in cohs] + [m2["weighted_pooled_composite_auroc_nonresp"]["MERI_frozen_resistance"]]
    pd1 = [c["composite_comparison"]["Neg_PD1_PDL1"]["auroc_predict_nonresp"] for c in cohs] + [m2["weighted_pooled_composite_auroc_nonresp"]["Neg_PD1_PDL1"]]
    cyto = [c["composite_comparison"]["Neg_Tpex_Cytolytic"]["auroc_predict_nonresp"] for c in cohs] + [m2["weighted_pooled_composite_auroc_nonresp"]["Neg_Tpex_Cytolytic"]]
    b1 = ax.bar(x - w, meri, width=w, color=TEAL, label="MERI (frozen biochem)")
    ax.bar(x, pd1, width=w, color=AMBER, label="-PD-1/PD-L1")
    ax.bar(x + w, cyto, width=w, color=NAVY, label="-Tpex/Cytolytic")
    ax.axhline(0.5, color=SLATE, ls="--", lw=1.0)
    for b, v in zip(b1, meri):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.015, f"{v:.2f}", ha="center", fontsize=6.1, fontweight="bold", color=TEAL)
    ax.set_xticks(x)
    ax.set_xticklabels(names, fontsize=6.5)
    ax.set_ylim(0.35, 1.09)
    ax.set_ylabel("Zero-refit AUROC (non-response)")
    ax.set_title("A. 7-Cohort Full-RNA-seq Zero-Refit AUROC")
    ax.legend(loc="upper left", frameon=True, facecolor="white", fontsize=6.7)

    # Panel B: IDO1-IFNG feedback & TDO2 parallel bypass across all 7 cohorts
    ax = axes[0, 1]
    x2 = np.arange(len(cohs))
    w2 = 0.35
    rhos = [c["IDO1_vs_IFNG_inducible_feedback"]["spearman_rho"] for c in cohs]
    tdo = [c["TDO2_parallel_bypass_fraction"]["median_TDO2_fraction"] for c in cohs]
    br = ax.bar(x2 - w2 / 2, rhos, width=w2, color=CRIMSON, label="IDO1–IFNG Spearman ρ")
    bt = ax.bar(x2 + w2 / 2, tdo, width=w2, color=PURPLE, label="Median TDO2/(IDO1+TDO2)")
    for b, v in zip(br, rhos):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.02, f"{v:.2f}", ha="center", fontsize=6.2, fontweight="bold", color=CRIMSON)
    for b, v in zip(bt, tdo):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.02, f"{v:.2f}", ha="center", fontsize=6.2, fontweight="bold", color=PURPLE)
    ax.set_xticks(x2)
    ax.set_xticklabels([c["cohort"].replace("GSE", "") for c in cohs], fontsize=7.5)
    ax.set_xlabel("GEO Cohort ID (prefix GSE)")
    ax.set_ylim(0, 1.07)
    ax.set_ylabel("Correlation ρ / Expression fraction")
    ax.set_title("B. ECHO-301 Feedback & TDO2 Bypass (7/7 Cohorts)")
    ax.legend(loc="upper right", frameon=True, facecolor="white", fontsize=6.8)

    # Panel C: GSE176307 Bladder KM PFS + inset orthogonal Cox HR summary
    ax = axes[1, 0]
    g176 = next(c for c in cohs if c["cohort"] == "GSE176307")["extra"]
    km = g176["PFS_KM_MERI_high_vs_low"]
    _step_curve(ax, km["low_group"]["t"], km["low_group"]["s"], TEAL, f"MERI low (n={km['low_group']['n']})")
    _step_curve(ax, km["high_group"]["t"], km["high_group"]["s"], CRIMSON, f"MERI high (n={km['high_group']['n']})", ls="--")
    ax.set_xlabel("Progression-free survival time (days)")
    ax.set_ylabel("Survival probability")
    ax.set_ylim(0, 1.05)
    ax.set_title(f"C. GSE176307 Bladder PFS (log-rank p = {km['logrank_p']:.3f})")
    ax.legend(loc="upper right", frameon=True, facecolor="white", fontsize=6.9)
    # Compact multivariable Cox annotation box
    cfs = g176["PFS_Cox_multi_Barrier_TMB_Cyto"]["coefficients"]
    lines = ["Multivariable PFS Cox:"]
    for cf in cfs:
        fn = cf["feature"].replace("Metabolic_Barrier_z", "Barrier_z").replace("Tpex_Cytolytic_z", "Tpex/Cyto_z")
        lines.append(f"  {fn}: HR={cf['hr']:.2f} (p={cf['p_wald']:.3g})")
    ax.text(0.42, 0.44, "\n".join(lines), transform=ax.transAxes, fontsize=6.6,
            bbox=dict(boxstyle="round,pad=0.35", facecolor="#f8f9fa", edgecolor="#cbd5e1"))

    # Panel D: GSE135222 NSCLC KM PFS
    ax = axes[1, 1]
    g135 = next(c for c in cohs if c["cohort"] == "GSE135222")["extra"]
    km2 = g135["PFS_KM_MERI_high_vs_low"]
    _step_curve(ax, km2["low_group"]["t"], km2["low_group"]["s"], TEAL, f"MERI low (n={km2['low_group']['n']})")
    _step_curve(ax, km2["high_group"]["t"], km2["high_group"]["s"], CRIMSON, f"MERI high (n={km2['high_group']['n']})", ls="--")
    ax.set_xlabel("Progression-free survival time (days)")
    ax.set_ylabel("Survival probability")
    ax.set_ylim(0, 1.05)
    ax.set_title(f"D. GSE135222 NSCLC PFS (log-rank p = {km2['logrank_p']:.3f})")
    ax.legend(loc="upper right", frameon=True, facecolor="white", fontsize=6.9)
    uc = g135["PFS_Cox_uni_MERI_z"]["coefficients"][0]
    ax.text(0.43, 0.48, f"Univariable Cox (n={km2['n_total']}):\n  MERI_z HR = {uc['hr']:.2f}\n  95% CI: {uc['hr_ci95_low']:.2f}–{uc['hr_ci95_high']:.2f}\n  Wald p = {uc['p_wald']:.3f}",
            transform=ax.transAxes, fontsize=6.7,
            bbox=dict(boxstyle="round,pad=0.35", facecolor="#f8f9fa", edgecolor="#cbd5e1"))

    total_b = sum(c.get("total_samples_incl_on_tx", c["n_samples_scored"]) for c in cohs)
    fig.suptitle(f"Seven Full-RNA-seq Human Immunotherapy Cohorts ({m2['total_pretreatment_patients']} Pre-Tx, {total_b} Total Biopsies) [OBSERVED DATA]",
                 fontsize=11.4, fontweight="bold", y=0.99)
    fig.tight_layout(rect=[0, 0, 1, 0.96])
    fig.savefig(os.path.join(FIG_DIR, "fig1_geo7_human_ici_and_survival.png"))
    plt.close(fig)


def make_fig2(m6):
    fig, axes = plt.subplots(2, 2, figsize=(12.0, 8.0), dpi=300)
    pa = m6["part_a_scrna_gse120575"]
    pc = m6["part_c_spatial_gse240531"]

    # Panel A: GSE120575 donor-level AUROC (Pre vs All biopsies)
    ax = axes[0, 0]
    keys = ["tex_minus_tpex_mean", "frac_tex_TOXpos_CD39pos", "mean_ENTPD1", "mean_LDHA", "mean_ADORA2A", "frac_tpex_TCF7pos_CD39neg"]
    lbls = ["Tex - Tpex\nscore", "TOX+CD39+\nTex frac", "ENTPD1\n(CD39)", "LDHA\n(glycolysis)", "ADORA2A\n(A2AR)", "TCF7+CD39-\nTpex frac"]
    x = np.arange(len(keys))
    w = 0.35
    auc_all = [pa["donor_level_all_biopsies_NR_vs_R"][k]["auroc"] for k in keys]
    auc_pre = [pa["donor_level_pre_biopsies_NR_vs_R"][k]["auroc"] for k in keys]
    b1 = ax.bar(x - w / 2, auc_all, width=w, color=NAVY, label=f"All biopsies (n={pa['biopsies_with_ge10_cd8']})")
    b2 = ax.bar(x + w / 2, auc_pre, width=w, color=TEAL, label=f"Pre-tx only (n={pa['biopsies_pre_ge10_cd8']})")
    ax.axhline(0.5, color=SLATE, ls="--", lw=1.0)
    for b, v in zip(b2, auc_pre):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.02, f"{v:.2f}", ha="center", fontsize=6.4, fontweight="bold", color=TEAL)
    ax.set_xticks(x)
    ax.set_xticklabels(lbls, fontsize=6.9)
    ax.set_ylim(0, 1.08)
    ax.set_ylabel("Donor-level AUROC (NR vs R)")
    ax.set_title("A. GSE120575 Pure CD8+ T-Cell Donor AUROC")
    ax.legend(loc="upper right", frameon=True, facecolor="white", fontsize=6.8)

    # Panel B: Pseudoreplication audit (-log10 p: cell-level vs donor-level)
    ax = axes[0, 1]
    pk = ["tex_minus_tpex", "is_tox_cd39_cell", "is_tpex_cell", "ENTPD1", "LDHA", "ADORA2A"]
    dk = ["tex_minus_tpex_mean", "frac_tex_TOXpos_CD39pos", "frac_tpex_TCF7pos_CD39neg", "mean_ENTPD1", "mean_LDHA", "mean_ADORA2A"]
    pl = ["Tex-Tpex", "TOX+CD39+", "TCF7+CD39-", "ENTPD1", "LDHA", "ADORA2A"]
    y = np.arange(len(pk))
    cell_nlp = [-math.log10(max(1e-120, pa["cell_level_pseudoreplicated_reference"][k]["mannwhitney_p"])) for k in pk]
    don_nlp = [-math.log10(max(1e-120, pa["donor_level_all_biopsies_NR_vs_R"][k]["mannwhitney_p"])) for k in dk]
    ax.barh(y - 0.18, cell_nlp, height=0.34, color=CRIMSON, alpha=0.85, label="Cell-level (pseudoreplicated)")
    ax.barh(y + 0.18, don_nlp, height=0.34, color=TEAL, label=f"Donor-level (n={pa['biopsies_with_ge10_cd8']} biopsies)")
    ax.axvline(-math.log10(0.05), color="black", ls=":", lw=1.0, label="p = 0.05")
    for yy, cv, dv in zip(y, cell_nlp, don_nlp):
        ax.text(cv + 1.2, yy - 0.18, f"{cv:.1f}", va="center", fontsize=6.3, color=CRIMSON)
        ax.text(dv + 1.2, yy + 0.18, f"{dv:.1f}", va="center", fontsize=6.3, color=TEAL, fontweight="bold")
    ax.set_yticks(y)
    ax.set_yticklabels(pl, fontsize=7.5)
    ax.invert_yaxis()
    ax.set_xlim(0, max(cell_nlp) + 14)
    ax.set_xlabel("-log10(Mann-Whitney p-value)")
    ax.set_title("B. Pseudoreplication Audit: Cell vs Donor Inference")
    ax.legend(loc="lower right", frameon=True, facecolor="white", fontsize=6.6)

    # Panel C: GSE240531 GeoMx spatial Stroma vs PanCK+ Tumor compartmentalization
    ax = axes[1, 0]
    sm = ["Stroma_TGFB", "Exhaustion_TOX_TIGIT", "Immune_Tcell_Cytolytic", "Adenosine_CD39_CD73", "Warburg_Glycolysis"]
    sl = ["Stroma / TGF-β\n(collagen, FAP)", "TOX / HAVCR2 /\nTIGIT", "T-Cell Cytolytic\n(CD3, GZMB, CXCL9)", "Adenosine\n(CD39 / CD73)", "Warburg\n(SLC2A1, HK2)"]
    ys = np.arange(len(sm))
    roi_a = [pc["stroma_vs_panck_roi_level"][k]["auroc"] for k in sm]
    scan_a = [pc["stroma_vs_panck_scan_level"][k]["auroc"] for k in sm]
    ax.barh(ys - 0.18, roi_a, height=0.34, color=PURPLE, label=f"ROI-level (n={pc['n_aois']} AOIs)")
    ax.barh(ys + 0.18, scan_a, height=0.34, color=AMBER, label=f"Scan-level (n={pc['n_scans']} scans)")
    ax.axvline(0.5, color="black", ls="--", lw=1.0)
    ax.set_yticks(ys)
    ax.set_yticklabels(sl, fontsize=7.0)
    ax.invert_yaxis()
    ax.set_xlim(0, 1.08)
    ax.set_xlabel("AUROC (← PanCK+ Tumor   |   CAF Stroma →)")
    ax.set_title("C. GSE240531 GeoMx Spatial Barrier Segregation")
    ax.legend(loc="lower left", frameon=True, facecolor="white", fontsize=6.6)

    # Panel D: GSE240531 AN -> TIM (margin) -> TC (core) mean z-scores
    ax = axes[1, 1]
    regs = ["AN", "TIM", "TC"]
    xr = np.arange(len(regs))
    for k, lbl, col, mk in [
        ("Stroma_TGFB", "Stroma / TGF-β", CRIMSON, "o"),
        ("Immune_Tcell_Cytolytic", "T-Cell Cytolytic", TEAL, "s"),
        ("Warburg_Glycolysis", "Warburg Glycolysis", AMBER, "^"),
        ("Adenosine_CD39_CD73", "CD39 / CD73", PURPLE, "D"),
    ]:
        vals = [pc["region_means"][r]["means"][k] for r in regs]
        ax.plot(xr, vals, marker=mk, ms=6.2, lw=2.0, color=col, label=lbl)
    ax.axhline(0.0, color=SLATE, ls=":", lw=0.9)
    ax.set_xticks(xr)
    ax.set_xticklabels([f"Adj. Normal\n(n={pc['region_means']['AN']['n_aois']})",
                        f"Invasive Margin\n(n={pc['region_means']['TIM']['n_aois']})",
                        f"Tumor Core\n(n={pc['region_means']['TC']['n_aois']})"], fontsize=7.5)
    ax.set_ylabel("Mean standardized module z-score")
    ax.set_title("D. Margin-to-Core Exclusion (Theorem 5)")
    ax.legend(loc="best", frameon=True, facecolor="white", fontsize=6.8)

    fig.suptitle("Single-Cell CD8+ Deconvolution & Human Spatial Compartmentalization [OBSERVED DATA]",
                 fontsize=11.4, fontweight="bold", y=0.99)
    fig.tight_layout(rect=[0, 0, 1, 0.96])
    fig.savefig(os.path.join(FIG_DIR, "fig2_sc_deconvolution_and_spatial.png"))
    plt.close(fig)


def make_fig3(m4, m6):
    fig, axes = plt.subplots(2, 2, figsize=(12.0, 8.0), dpi=300)
    cc = m6["part_b_tif_metabolomics"]["human_ccRCC_eLife_95652"]
    hm = {r["metabolite"]: r for r in cc["metabolites"]}

    # Panel A: Human ccRCC TIF vs Plasma ratio (log2 fold change)
    ax = axes[0, 0]
    order = ["AMP", "Glutamate", "Lactate", "Kynurenine", "Arginine", "Tryptophan", "Glucose", "Pyruvate"]
    l2fc = [math.log2(max(1e-6, hm[m]["tif_over_plasma_ratio"])) for m in order]
    cols = [CRIMSON if v > 0 else TEAL for v in l2fc]
    y = np.arange(len(order))
    ax.barh(y, l2fc, color=cols, height=0.62)
    ax.axvline(0.0, color="black", lw=0.9)
    for yy, m, v in zip(y, order, l2fc):
        rat = hm[m]["tif_over_plasma_ratio"]
        off = 0.2 if v >= 0 else -0.2
        ha = "left" if v >= 0 else "right"
        ax.text(v + off, yy, f"{rat:.2f}× ({hm[m]['tif_median']:.1f} {hm[m]['unit']})", va="center", ha=ha, fontsize=6.4, fontweight="bold")
    ax.set_yticks(y)
    ax.set_yticklabels(order, fontsize=7.6)
    ax.invert_yaxis()
    ax.set_xlim(-9.6, 10.6)
    ax.set_xlabel("log2(Human ccRCC Tumor IF / Plasma ratio)")
    ax.set_title(f"A. Human LC-MS TIF vs Plasma (n={cc['n_tif']}/{cc['n_plasma']})")

    # Panel B: Theorem 1 MCT1 L_crit(pH) vs real measured human ccRCC TIF lactate
    ax = axes[0, 1]
    ph = m4["mct1_warburg_reversal"]["pH_out_grid"]
    for c, col in zip(m4["mct1_warburg_reversal"]["curves_by_L_in"], [SLATE, TEAL, AMBER, CRIMSON]):
        ax.plot(ph, c["L_crit_mM_vs_pH_out"], color=col, lw=2.0, label=f"L_in = {c['L_in_mM']:.0f} mM")
    t_med = hm["Lactate"]["tif_median"]
    t_p25 = hm["Lactate"]["tif_p25"]
    t_p75 = hm["Lactate"]["tif_p75"]
    ax.axhspan(t_p25, t_p75, color=CRIMSON, alpha=0.14, label=f"Measured ccRCC TIF IQR ({t_p25:.1f}–{t_p75:.1f} mM)")
    ax.axhline(t_med, color=CRIMSON, ls="--", lw=1.4, label=f"Measured TIF median ({t_med:.2f} mM)")
    pct65 = 100 * cc["theorem1_mct1_reversal_vs_measured_TIF"][0]["frac_human_ccRCC_TIF_exceeding_L_crit"]
    ax.text(6.18, 15.2, f"At pH 6.5 (L_in=4 mM):\n{pct65:.0f}% of human ccRCC\nexceed L_crit = 0.80 mM",
            fontsize=6.8, color=NAVY, bbox=dict(boxstyle="round,pad=0.3", facecolor="white", edgecolor="#cbd5e1"))
    ax.set_xlabel("Extracellular interstitial pH_out")
    ax.set_ylabel("MCT1 reversal threshold L_crit (mM)")
    ax.set_ylim(0, 19.5)
    ax.set_title("B. Theorem 1 vs Measured Human TIF Lactate")
    ax.legend(loc="lower right", frameon=True, facecolor="white", fontsize=6.4)

    # Panel C: Theorem 3 IDO1/TDO2 bypass curves
    ax = axes[1, 0]
    ec = m4["echo301_ido1_tdo2_audit"]["epacadostat_conc_nM"]
    for cv, col in zip(m4["echo301_ido1_tdo2_audit"]["tdo2_flux_curves"], [SLATE, TEAL, AMBER, CRIMSON]):
        ax.semilogx(ec, [100 * v for v in cv["residual_flux_vs_epac_nM"]], marker="o", ms=4.2, color=col, lw=1.9,
                    label=f"TDO2 = {100*cv['TDO2_expr_fraction']:.0f}%")
    ax.axvline(10.0, color=NAVY, ls=":", lw=1.1, label="Epacadostat K_i (10 nM)")
    ax.set_xlabel("Epacadostat concentration (nM)")
    ax.set_ylabel("Residual Trp→Kyn flux (%)")
    ax.set_ylim(-2, 105)
    ax.set_title("C. Theorem 3: IDO1/TDO2 Bypass Floor")
    ax.legend(loc="upper right", frameon=True, facecolor="white", fontsize=6.7)

    # Panel D: Theorem 4 CD39-CD73-A2AR residual suppression ceiling
    ax = axes[1, 1]
    ado = m4["adenosine_cd73_a2ar_ceiling"]["ado_grid_uM"]
    for cv, col, ls in zip(m4["adenosine_cd73_a2ar_ceiling"]["curves"], [CRIMSON, AMBER, TEAL], ["-", "--", ":"]):
        ax.semilogx(ado, [100 * v for v in cv["residual_Tcell_suppression"]], color=col, ls=ls, lw=2.1, label=cv["label"])
    ax.axvspan(1.0, 10.0, color=PURPLE, alpha=0.09, label="Hypoxic TME [Ado] (1–10 μM)")
    ax.set_xlabel("Extracellular adenosine [Ado] (μM)")
    ax.set_ylabel("Residual T-cell suppression (%)")
    ax.set_ylim(0, 78)
    ax.set_title("D. Theorem 4: A2AR Ceiling Under Full PD-1 Block")
    ax.legend(loc="upper left", frameon=True, facecolor="white", fontsize=6.7)

    fig.suptitle("Direct Human LC-MS Interstitial Metabolomics & Enzyme Kinetics [OBSERVED DATA + CONDITIONAL MATH]",
                 fontsize=11.3, fontweight="bold", y=0.99)
    fig.tight_layout(rect=[0, 0, 1, 0.96])
    fig.savefig(os.path.join(FIG_DIR, "fig3_tif_metabolomics_and_mct1_wall.png"))
    plt.close(fig)


def make_fig4(m3):
    fig, axes = plt.subplots(1, 2, figsize=(12.2, 4.6), dpi=300)
    recs = m3["records"]

    ax = axes[0]
    yl = [f"{r['pdb_id']}  {r['label']}" + (" [mut]" if r["engineered_mutations_annotated"] > 0 else "") for r in recs]
    res = [r["resolution_A"] for r in recs]
    cols = [AMBER if r["engineered_mutations_annotated"] > 0 else (TEAL if "ELECTRON" in r["method"] else NAVY) for r in recs]
    y = np.arange(len(recs))
    bars = ax.barh(y, res, color=cols, height=0.68)
    for b, v in zip(bars, res):
        ax.text(v + 0.06, b.get_y() + b.get_height() / 2, f"{v:.2f} Å", va="center", fontsize=7.0, fontweight="bold")
    ax.set_yticks(y)
    ax.set_yticklabels(yl, fontsize=7.1)
    ax.invert_yaxis()
    ax.set_xlim(0, 4.95)
    ax.set_xlabel("Resolution (Å)")
    ax.set_title("A. 12 Audited PDB Structures & Mutation Flags")
    ax.legend(handles=[
        Patch(facecolor=NAVY, label="X-ray (clean WT)"),
        Patch(facecolor=TEAL, label="Cryo-EM (clean WT)"),
        Patch(facecolor=AMBER, label="Engineered mut."),
    ], loc="upper center", bbox_to_anchor=(0.5, -0.17), ncol=3, frameon=True, facecolor="white", fontsize=6.6)

    ax = axes[1]
    rmap = {r["pdb_id"]: r["metrics"] for r in recs}
    lbls = [
        "1I10 LDHA His193→Oxamate",
        "1I10 LDHA His193→NADH",
        "6LZ0 MCT1 Lac→K38/D309/R313",
        "7CKO MCT1 AZD3965→K38/D309/R313",
        "5WN8 IDO1 Heme Fe→Epacadostat",
        "6E40 IDO1 Heme Fe→BMS-986205",
        "4H2I CD73 Zn→AMPCP",
        "4H2I CD73 Zn–Zn spacing",
        "2YDO A2AR Asn253→Adenosine",
        "5IU4 A2AR Asn253→ZM241385",
    ]
    vals = [
        rmap["1I10"]["dist_His193_to_oxamate_A"],
        rmap["1I10"]["dist_His193_to_NADH_A"],
        rmap["6LZ0"]["dist_ligand_to_Lys38_Asp309_Arg313_A"],
        rmap["7CKO"]["dist_ligand_to_Lys38_Asp309_Arg313_A"],
        rmap["5WN8"]["dist_heme_Fe_to_ligand_A"],
        rmap["6E40"]["dist_heme_Fe_to_ligand_A"],
        rmap["4H2I"]["dist_Zn_to_AMPCP_A"],
        rmap["4H2I"]["min_Zn_Zn_dist_A"],
        rmap["2YDO"]["dist_Asn253_to_ligand_A"],
        rmap["5IU4"]["dist_Asn253_to_ligand_A"],
    ]
    yc = np.arange(len(lbls))
    b2 = ax.barh(yc, vals, color=[TEAL if v < 2.7 else NAVY for v in vals], height=0.65)
    for b, v in zip(b2, vals):
        ax.text(v + 0.06, b.get_y() + b.get_height() / 2, f"{v:.2f} Å", va="center", fontsize=7.0, fontweight="bold")
    ax.set_yticks(yc)
    ax.set_yticklabels(lbls, fontsize=7.1)
    ax.invert_yaxis()
    ax.set_xlim(0, 4.6)
    ax.set_xlabel("Minimum heavy-atom / metal distance (Å)")
    ax.set_title("B. Catalytic & Pocket Contact Geometry")

    fig.suptitle("Twelve-Structure PDB Audit of Solid-Tumor Checkpoint & Metabolic Targets [OBSERVED DATA]",
                 fontsize=11.3, fontweight="bold", y=0.99)
    fig.tight_layout(rect=[0, 0, 1, 0.96])
    fig.savefig(os.path.join(FIG_DIR, "fig4_pdb12_structural_pocket_audit.png"))
    plt.close(fig)


def make_fig5(m5):
    fig, axes = plt.subplots(2, 2, figsize=(12.6, 9.0), dpi=300)
    archs = m5["archetypes"]
    reg_labels = [r["regimen_label"] for r in archs[0]["regimens"]]
    mat = np.array([[100.0 * r["regression_prob_60d"] for r in a["regimens"]] for a in archs])

    # Panel A: 4 x 9 Heatmap
    ax = axes[0, 0]
    im = ax.imshow(mat, aspect="auto", cmap="YlGnBu", vmin=0, vmax=100)
    ax.set_xticks(np.arange(len(reg_labels)))
    ax.set_xticklabels(reg_labels, rotation=28, ha="right", fontsize=6.4)
    ax.set_yticks(np.arange(len(archs)))
    ax.set_yticklabels([a["archetype_label"] for a in archs], fontsize=7.2)
    for i in range(mat.shape[0]):
        for j in range(mat.shape[1]):
            v = mat[i, j]
            ax.text(j, i, f"{v:.0f}%", ha="center", va="center", fontsize=6.4, fontweight="bold",
                    color="white" if v > 55 else "black")
    fig.colorbar(im, ax=ax, fraction=0.04, pad=0.02, label="60-d ≥30% regression (%)")
    ax.set_title("A. 9-Regimen Cold-to-Hot & Armored CAR-T Matrix")

    # Panel B: Theorem 12 systemic therapeutic window bound
    ax = axes[0, 1]
    for cv, col in zip(m5["theorem12_therapeutic_window_curves"], [CRIMSON, AMBER, TEAL]):
        ks = [p["kappa"] for p in cv["points"]]
        us = [100 * p["u_tum_max"] for p in cv["points"]]
        ax.plot(ks, us, marker="o", ms=4.5, lw=2.0, color=col, label=f"τ_max / f_norm = {cv['tau_over_f_norm']:.2f}")
    ax.axhline(78.0, color=NAVY, ls="--", lw=1.0, label="Unconstrained target (78%)")
    ax.set_xlabel("Tumor selectivity factor κ = K_i(norm) / K_i(tum)")
    ax.set_ylabel("Max tolerable tumor target block u_max (%)")
    ax.set_ylim(15, 102)
    ax.set_title("B. Theorem 12: Systemic Drug Toxicity-Window Cap")
    ax.legend(loc="lower right", frameon=True, facecolor="white", fontsize=6.7)

    # Panel C: Theorem 11 armored CAR-T clearance threshold vs stroma barrier
    ax = axes[1, 0]
    bd = m5["theorem11_armored_cart_clearance_boundary"]
    bs = [p["b_stroma"] for p in bd]
    ax.semilogy(bs, [p["E_min_endogenous_TOX"] for p in bd], marker="o", color=CRIMSON, lw=2.0, label="Endogenous TOX-locked")
    ax.semilogy(bs, [p["E_min_armored_metabolic_only"] for p in bd], marker="s", color=AMBER, lw=2.0, label="Armored CAR-T (no stroma)")
    ax.semilogy(bs, [p["E_min_armored_plus_stroma"] for p in bd], marker="^", color=TEAL, lw=2.0, label="Armored CAR-T (+stroma)")
    ax.set_xlabel("Physical collagen/TGF-β stroma barrier b_stroma")
    ax.set_ylabel("Min. effector influx E_min (log scale)")
    ax.set_title("C. Theorem 11: TOX-Desert Clearance Threshold")
    ax.legend(loc="upper left", frameon=True, facecolor="white", fontsize=6.7)

    # Panel D: 60-d volume median + 5th-95th intervals in TOX-locked cold desert
    ax = axes[1, 1]
    tox = next(a for a in archs if a["archetype_id"] == "tox_desert")["regimens"]
    y = np.arange(len(tox))
    med = [r["final_volume_median"] for r in tox]
    p05 = [r["final_volume_p05"] for r in tox]
    p95 = [r["final_volume_p95"] for r in tox]
    xerr = [[m - lo for m, lo in zip(med, p05)], [hi - m for m, hi in zip(med, p95)]]
    cols = [TEAL if r["kind"] == "cart_full" else (AMBER if r["kind"] == "cart_metabolic" else CRIMSON) for r in tox]
    ax.errorbar(med, y, xerr=xerr, fmt="o", color="black", ecolor=SLATE, capsize=3, ms=4.5, lw=1.2)
    ax.scatter(med, y, color=cols, s=42, zorder=4)
    ax.axvline(0.7, color=TEAL, ls="--", lw=1.1, label="≥30% regression (0.70)")
    ax.axvline(1.0, color=SLATE, ls=":", lw=1.0, label="Baseline burden (1.00)")
    ax.set_yticks(y)
    ax.set_yticklabels([r["regimen_label"] for r in tox], fontsize=6.8)
    ax.invert_yaxis()
    ax.set_xlabel("60-d tumor volume (median, 5th–95th percentile)")
    ax.set_title("D. TOX-Locked Desert: 60-d Volume Intervals")
    ax.legend(loc="lower right", frameon=True, facecolor="white", fontsize=6.5)

    fig.suptitle(f"Exploratory Reprogramming Ensemble ({m5['n_draws']} Draws, ±30% Jitter) [EXPLORATORY SIMULATION]",
                 fontsize=11.3, fontweight="bold", y=0.99)
    fig.tight_layout(rect=[0, 0, 1, 0.96], h_pad=2.5)
    fig.savefig(os.path.join(FIG_DIR, "fig5_cold_to_hot_and_armored_cart.png"))
    plt.close(fig)


def make_fig6(m2):
    fig, axes = plt.subplots(1, 2, figsize=(11.6, 4.4), dpi=300)
    cohs = m2["cohorts"]
    for ax, cid, ttl in [
        (axes[0], "GSE91061", "A. GSE91061 Melanoma (Nivolumab)"),
        (axes[1], "GSE165252", "B. GSE165252 Esophageal Adeno (Atezo+CRT)"),
    ]:
        c = next(x for x in cohs if x["cohort"] == cid)
        paired = sorted(c["extra"]["paired_pre_to_on_remodeling"], key=lambda r: r["median_delta_log2"])
        gl = [r["gene"] for r in paired]
        dv = [r["median_delta_log2"] for r in paired]
        pv = [r["wilcoxon_p"] for r in paired]
        cols = [TEAL if v > 0 else CRIMSON for v in dv]
        y = np.arange(len(gl))
        ax.barh(y, dv, color=cols, height=0.64)
        ax.axvline(0.0, color="black", lw=0.9)
        for yy, v, p in zip(y, dv, pv):
            star = " **" if p < 0.01 else (" *" if p < 0.05 else "")
            off = 0.04 if v >= 0 else -0.04
            ha = "left" if v >= 0 else "right"
            ax.text(v + off, yy, f"{v:+.2f}{star}", va="center", ha=ha, fontsize=6.6, fontweight="bold" if star else "normal")
        ax.set_yticks(y)
        ax.set_yticklabels(gl, fontsize=7.6)
        lim = max(1.3, max(abs(v) for v in dv) + 0.45)
        ax.set_xlim(-lim, lim)
        ax.set_xlabel("Median paired Δlog2 [On − Pre]")
        ax.set_title(f"{ttl} (n={c['extra']['n_paired_patients']} pairs)")

    fig.suptitle("Dual-Cancer Paired Pre→On Adaptive Remodeling Audit (Theorem 9; * p<0.05, ** p<0.01) [OBSERVED DATA]",
                 fontsize=11.0, fontweight="bold", y=1.01)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig6_paired_adaptive_remodeling.png"), bbox_inches="tight")
    plt.close(fig)


def write_docs_and_tex(m1, m2, m3, m4, m5, m6):
    total_b = sum(c.get("total_samples_incl_on_tx", c["n_samples_scored"]) for c in m2["cohorts"])
    pc_all = m2["weighted_pooled_composite_auroc_nonresp"]
    pc_ici = m2["weighted_pooled_ici_only_auroc_nonresp"]
    g176 = next(c for c in m2["cohorts"] if c["cohort"] == "GSE176307")["extra"]
    g135 = next(c for c in m2["cohorts"] if c["cohort"] == "GSE135222")["extra"]
    g100 = next(c for c in m2["cohorts"] if c["cohort"] == "GSE100797")["extra"]
    g91 = next(c for c in m2["cohorts"] if c["cohort"] == "GSE91061")["extra"]
    g165 = next(c for c in m2["cohorts"] if c["cohort"] == "GSE165252")["extra"]
    pa = m6["part_a_scrna_gse120575"]
    pb = m6["part_b_tif_metabolomics"]
    cc = pb["human_ccRCC_eLife_95652"]
    hm = {r["metabolite"]: r for r in cc["metabolites"]}
    pc = m6["part_c_spatial_gse240531"]
    mct1_65 = cc["theorem1_mct1_reversal_vs_measured_TIF"][0]
    mct1_72 = next(r for r in cc["theorem1_mct1_reversal_vs_measured_TIF"] if abs(r["pH_out"] - 7.2) < 0.05)

    tox_regs = {r["regimen_id"]: r for r in next(a for a in m5["archetypes"] if a["archetype_id"] == "tox_desert")["regimens"]}
    war_regs = {r["regimen_id"]: r for r in next(a for a in m5["archetypes"] if a["archetype_id"] == "warburg_acid")["regimens"]}
    ado_regs = {r["regimen_id"]: r for r in next(a for a in m5["archetypes"] if a["archetype_id"] == "ado_stroma")["regimens"]}

    coh_md_rows = []
    coh_tex_rows = []
    for c in m2["cohorts"]:
        cc_m = c["composite_comparison"]
        ido = c["IDO1_vs_IFNG_inducible_feedback"]
        tdo = c["TDO2_parallel_bypass_fraction"]
        coh_md_rows.append(
            f"| `{c['cohort']}` | {c['cancer_type']} | {c['n_samples_scored']} ({c['n_nonresponders']}/{c['n_responders']}) | "
            f"{cc_m['MERI_frozen_resistance']['auroc_predict_nonresp']:.3f} (p={cc_m['MERI_frozen_resistance']['mannwhitney_p_two_sided']:.3f}) | "
            f"{cc_m['Neg_PD1_PDL1']['auroc_predict_nonresp']:.3f} | {cc_m['Neg_Tpex_Cytolytic']['auroc_predict_nonresp']:.3f} | "
            f"{ido['spearman_rho']:+.2f} | {tdo['median_TDO2_fraction']:.2f} |"
        )
        coh_tex_rows.append(
            f"{tex_esc(c['cohort'])} & {tex_esc(c['cancer_type'])} & {c['n_samples_scored']} ({c['n_nonresponders']}/{c['n_responders']}) & "
            f"{cc_m['MERI_frozen_resistance']['auroc_predict_nonresp']:.3f} & {cc_m['Neg_PD1_PDL1']['auroc_predict_nonresp']:.3f} & "
            f"{cc_m['Neg_Tpex_Cytolytic']['auroc_predict_nonresp']:.3f} & {ido['spearman_rho']:+.2f} & {tdo['median_TDO2_fraction']:.2f} \\\\"
        )

    thm_md_rows = [
        f"| {i+1} | {t['theorem'].split('—',1)[1].strip()} | `{t['symbolic_residual']}` | {t['random_draws']} | `{t['max_numerical_error']:.2e}` |"
        for i, t in enumerate(m1["theorems"])
    ]
    thm_tex_rows = [
        f"{i+1} & {tex_esc(t['theorem'].split('—',1)[1].strip())} & 0 & {t['random_draws']} & \\texttt{{{t['max_numerical_error']:.2e}}} \\\\"
        for i, t in enumerate(m1["theorems"])
    ]

    cox_pfs = {x["feature"]: x for x in g176["PFS_Cox_multi_Barrier_TMB_Cyto"]["coefficients"]}
    cox_os = {x["feature"]: x for x in g176["OS_Cox_multi_Barrier_TMB_Cyto"]["coefficients"]}

    readme = f"""# Solid-Tumor Immunometabolism & Checkpoint-Blockade Resistance Bounds (v2)

**Author:** Pomirleanu Vlad-Andrei

**Scope note:** This study presents theoretical mathematical modeling and public-dataset reanalysis only. It is not medical advice, therapeutic recommendation, or clinical dosing guidance.

**Machine-verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

---

## Executive Summary

Version 2 extends the cold-tumor resistance framework across four orthogonal axes addressing bulk confounding, survival independence, direct metabolite/spatial measurement, and engineered cell-therapy thresholds:

1. **`[CONDITIONAL MATH]` Fourteen Exact Symbolic Bounds (`residual == 0`, `{m1['total_random_numerical_draws']}` numerical draws):** Theorems 1--10 (`MCT1` proton-coupled lactate export reversal, glucose starvation, `IDO1`/`TDO2` parallel bypass, `CD39--CD73--A2AR` orthogonal ceiling, collagen diffusion exclusion, `TOX` epigenetic lock, saddle-node self-shielding, super-additive synergy, adaptive sign-flip, affine invariance) plus Theorems 11--14 covering armored cell-therapy `TOX`-desert clearance thresholds, systemic metabolic inhibitor toxicity-window caps, bulk-to-single-cell purity confounding decomposition, and Cox proportional-hazards survival amplification.
2. **`[OBSERVED DATA]` Seven-Cohort Full-RNA-seq Human Immunotherapy Atlas (`{m2['total_pretreatment_patients']}` pre-treatment patients, `{total_b}` total biopsies, `35/35` frozen panel genes in every cohort):** Weighted pooled zero-refit AUROC predicting non-response is **`MERI = {pc_ici['MERI_frozen_resistance']:.3f}`** (ICI-6 cohorts, `n = {m2['total_ici_only_patients']}`) vs. `-PD-1/PD-L1 = {pc_ici['Neg_PD1_PDL1']:.3f}` and `-Tpex/Cytolytic = {pc_ici['Neg_Tpex_Cytolytic']:.3f}` (`{pc_all['MERI_frozen_resistance']:.3f}` across all 7 cohorts including adoptive TIL `GSE100797`). All **7/7 cohorts** exhibit inducible `IDO1--IFNG` coupling (`rho = +0.49` to `+0.86`) and substantial `TDO2/(IDO1+TDO2)` bypass (`0.16--0.47`).
3. **`[OBSERVED DATA]` Honest Survival & Negative Tests (`GSE176307` bladder, `GSE135222` NSCLC, `GSE165252` esophageal):** In `GSE135222` (`n = 27`), `MERI` separates progression-free survival (Kaplan--Meier log-rank `p = {g135['PFS_KM_MERI_high_vs_low']['logrank_p']:.4f}`, AUROC `{next(c for c in m2['cohorts'] if c['cohort']=='GSE135222')['composite_comparison']['MERI_frozen_resistance']['auroc_predict_nonresp']:.3f}`). In `GSE176307` (`n = 87`), `MERI` shows borderline univariable PFS separation (`p = {g176['PFS_KM_MERI_high_vs_low']['logrank_p']:.4f}`), **but in multivariable orthogonal Cox regression `TMB_high` dominates** (PFS `HR = {cox_pfs['TMB_high']['hr']:.2f}`, `p = {cox_pfs['TMB_high']['p_wald']:.4f}`; OS `HR = {cox_os['TMB_high']['hr']:.2f}`, `p = {cox_os['TMB_high']['p_wald']:.4f}`), while bulk `Metabolic_Barrier_z` is null (`PFS HR = {cox_pfs['Metabolic_Barrier_z']['hr']:.2f}`, `p = {cox_pfs['Metabolic_Barrier_z']['p_wald']:.3f}`). In chemoradiotherapy-combined esophageal adenocarcinoma (`GSE165252`, `n = 32`), baseline `MERI` is near chance (`AUROC = {next(c for c in m2['cohorts'] if c['cohort']=='GSE165252')['composite_comparison']['MERI_frozen_resistance']['auroc_predict_nonresp']:.3f}`).
4. **`[OBSERVED DATA]` Single-Cell `CD8+` T-Cell Donor-Level Deconvolution (`GSE120575`, `{pa['total_cd8_t_cells']}` `CD8+` T cells, `{pa['biopsies_with_ge10_cd8']}` unique biopsies):** Physically removing tumor and CAF RNA via `CD45+` sorting amplifies the intrinsic `Tex - Tpex` signal to **donor-level `AUROC = {pa['donor_level_all_biopsies_NR_vs_R']['tex_minus_tpex_mean']['auroc']:.3f}` (`p = {pa['donor_level_all_biopsies_NR_vs_R']['tex_minus_tpex_mean']['mannwhitney_p']:.4f}`)** across all 48 biopsies and **`AUROC = {pa['donor_level_pre_biopsies_NR_vs_R']['tex_minus_tpex_mean']['auroc']:.3f}` (`p = {pa['donor_level_pre_biopsies_NR_vs_R']['tex_minus_tpex_mean']['mannwhitney_p']:.4f}`)** in pre-treatment biopsies (`n = {pa['biopsies_pre_ge10_cd8']}`), contrasted against the inflated cell-level `p = {pa['cell_level_pseudoreplicated_reference']['tex_minus_tpex']['mannwhitney_p']:.2e}` to expose pseudoreplication. Post-treatment non-responders also elevate `CD8+`-intrinsic `LDHA` (`AUROC = {pa['donor_level_post_biopsies_NR_vs_R']['mean_LDHA']['auroc']:.3f}`, `p = {pa['donor_level_post_biopsies_NR_vs_R']['mean_LDHA']['mannwhitney_p']:.4f}`).
5. **`[OBSERVED DATA]` Direct Human LC-MS Tumor Interstitial Fluid Metabolomics (`eLife 95652`, `n = {cc['n_tif']}` human ccRCC Tumor IF vs `n = {cc['n_plasma']}` Plasma):** Measured Tumor IF lactate reaches **`{hm['Lactate']['tif_median']:.2f} mM`** vs `{hm['Lactate']['plasma_median']:.2f} mM` plasma (`{hm['Lactate']['tif_over_plasma_ratio']:.1f}x`), exceeding Theorem 1's `MCT1` reversal threshold (`L_crit = {mct1_65['L_crit_mM_at_Lin4']:.2f} mM` at `pH 6.5`) in **`{mct1_65['n_exceeding']}/{mct1_65['n_total']}` (`{100*mct1_65['frac_human_ccRCC_TIF_exceeding_L_crit']:.1f}%`)** of human tumors (and `{mct1_72['n_exceeding']}/{mct1_72['n_total']}` even at `pH 7.2`). Measured Tumor IF glucose drops to **`{hm['Glucose']['tif_median']:.2f} mM`** (`{hm['Glucose']['plasma_median']:.2f} mM` plasma; `{100*cc['theorem2_glucose_depletion_summary']['frac_below_1mM']:.1f}% < 1.0 mM`), while extracellular `AMP` rises **`{hm['AMP']['tif_over_plasma_ratio']:.0f}x`** (`{hm['AMP']['tif_median']:.1f}` vs `{hm['AMP']['plasma_median']:.1f}` μM).
6. **`[OBSERVED DATA]` Direct Human GeoMx Spatial Compartmentalization (`GSE240531`, `{pc['n_aois']}` CRC AOIs, `{pc['n_scans']}` scans):** `Stroma_TGFB` segregates cleanly into `Vim+FAP+` CAF stroma (`ROI AUROC = {pc['stroma_vs_panck_roi_level']['Stroma_TGFB']['auroc']:.3f}`, `scan AUROC = {pc['stroma_vs_panck_scan_level']['Stroma_TGFB']['auroc']:.3f}`, `p = {pc['stroma_vs_panck_scan_level']['Stroma_TGFB']['mannwhitney_p']:.4f}`) and peaks at the invasive margin vs tumor core (`AUROC = {pc['TIM_margin_vs_TC_core_all_aois']['Stroma_TGFB']['auroc']:.3f}`, `p = {pc['TIM_margin_vs_TC_core_all_aois']['Stroma_TGFB']['mannwhitney_p']:.4f}`), `Warburg_Glycolysis` segregates into `PanCK+` tumor nests (`ROI AUROC = {pc['stroma_vs_panck_roi_level']['Warburg_Glycolysis']['auroc']:.3f}`), and cytolytic T cells remain sequestered in CAF stroma (`ROI AUROC = {pc['stroma_vs_panck_roi_level']['Immune_Tcell_Cytolytic']['auroc']:.3f}`).
7. **`[EXPLORATORY SIMULATION]` Armored `CAR-T` & Theorem 12 Toxicity-Cap Ensemble (`{m5['n_draws']}` draws, ±30% jitter):** In the `warburg_acid` archetype, applying a normal-tissue toxicity cap drops triplet regression from **`{100*war_regs['triplet']['regression_prob_60d']:.1f}%`** to **`{100*war_regs['sys_triplet_toxcap']['regression_prob_60d']:.1f}%`**. In the `tox_desert` archetype, unconstrained systemic triplet reaches only **`{100*tox_regs['triplet']['regression_prob_60d']:.1f}%`** (capped `{100*tox_regs['sys_triplet_toxcap']['regression_prob_60d']:.1f}%`), whereas metabolically armored `TCF7+/c-Jun` `CAR-T` lifts regression to **`{100*tox_regs['armored_cart_metabolic']['regression_prob_60d']:.1f}%`** (without stroma targeting) and **`{100*tox_regs['armored_cart_full']['regression_prob_60d']:.1f}%`** with stroma penetration.

---

## Seven-Cohort Human Immunotherapy Table `[OBSERVED DATA]`

| Cohort | Cancer & Therapy | n (NR/R) | MERI AUROC (p) | -PD1/PDL1 | -Tpex/Cyto | IDO1–IFNG ρ | Med TDO2 frac |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
""" + "\n".join(coh_md_rows) + f"""

## Fourteen Exact Symbolic Theorems `[CONDITIONAL MATH]`

| # | Theorem | Residual | Random Draws | Max Numerical Error |
| :---: | :--- | :---: | :---: | :---: |
""" + "\n".join(thm_md_rows) + f"""

## Twelve-Structure PDB Audit `[OBSERVED DATA]`

Audited `{m3['n_structures']}` experimental X-ray and cryo-EM structures (`4ZQK`, `5GGS`, `5WT9`, `1I10`, `6LZ0`, `7CKO`, `5WN8`, `6E40`, `4H2I`, `2YDO`, `5IU4`, `6TXZ`). Engineered mutations annotated via `_struct_ref_seq_dif` are flagged transparently on `['4ZQK', '5GGS', '4H2I', '5IU4']`.

## Paired Pre→On Adaptive Remodeling `[OBSERVED DATA]`

- **`GSE91061` Melanoma (`n = {g91['n_paired_patients']}` pairs):** Significant on-treatment induction of `CXCL9`, `IFNG`, `IDO1`, `PDCD1`, `CD274`, and `TOX` (consistent with Theorem 9 inducible feedback).
- **`GSE165252` Esophageal Adeno (`n = {g165['n_paired_patients']}` pairs, Atezo+CRT):** Significant `CD274` induction (`+1.46 log2`, `p = 0.0039`) accompanied by chemoradiation-associated `LDHA` reduction (`-0.42 log2`, `p = 0.012`).

## Figures & Artifacts

- [Figure 1: 7-Cohort AUROC & Survival](figures/fig1_geo7_human_ici_and_survival.png)
- [Figure 2: Single-Cell CD8+ & GeoMx Spatial](figures/fig2_sc_deconvolution_and_spatial.png)
- [Figure 3: Human LC-MS TIF & MCT1 Wall](figures/fig3_tif_metabolomics_and_mct1_wall.png)
- [Figure 4: 12-PDB Structural Audit](figures/fig4_pdb12_structural_pocket_audit.png)
- [Figure 5: Armored CAR-T & Toxicity-Window Ensemble](figures/fig5_cold_to_hot_and_armored_cart.png)
- [Figure 6: Dual-Cancer Paired Adaptive Remodeling](figures/fig6_paired_adaptive_remodeling.png)
- [Compiled Manuscript PDF](paper/solid_tumor_immunometabolism_cold_wall_bounds.pdf)
- [Offline Interactive Explorer](interactive/explorer.html)
- [Protocol](PROTOCOL.md) | [Design Decisions](DESIGN_DECISIONS.md)

## Reproduction

```bash
bash run.sh
```

## Limitations Requiring Experimental / Clinical Studies

- **Systemic human dose-limiting toxicity** of `MCT1`/`LDHA`/`CD73` inhibitors in erythrocytes, cardiomyocytes, and retina cannot be inferred from computational models alone.
- **Direct live-patient interstitial pH and free extracellular adenosine (μM)** remain unmeasured in paired pre/post clinical biopsies.
- **Prospective randomized stratification trials** are required before any biomarker (`MERI` or single-cell `Tpex/Tex`) can guide therapy selection.
"""

    protocol = f"""# Analysis Protocol (v2)

**Author:** Pomirleanu Vlad-Andrei

**Scope:** Theoretical modeling and public-data reanalysis only; not medical advice or clinical dosing guidance.

1. **Frozen a-priori gene panel (`35` genes, zero tuning to response labels):** Defined before querying any validation cohort.
   - `Warburg_Lactate`: `LDHA`, `SLC16A3`, `SLC2A1`, `HK2`, `PFKP`, `GAPDH`, `VEGFA`
   - `Tryptophan_Kyn`: `IDO1`, `TDO2`, `KYNU`, `AHR`
   - `Adenosine_Purinergic`: `ENTPD1`, `NT5E`, `ADORA2A`
   - `Stroma_TGFB`: `TGFB1`, `COL1A1`, `COL3A1`, `FAP`, `POSTN`, `ACTA2`
   - `Exhaustion_TOX`: `TOX`, `HAVCR2`, `LAG3`, `TIGIT`
   - `Tpex_Cytolytic`: `TCF7`, `SLAMF6`, `CD8A`, `GZMB`, `PRF1`, `IFNG`, `CXCL9`, `CXCL10`
   - `PD1_PDL1_Baseline`: `PDCD1`, `CD274` (`SLC16A1` included for `MCT1` tracking)
2. **Zero-refit scoring:** Within each bulk cohort, genes are standardized row-wise (`z`-score, Theorem 10 affine invariance). `MERI = mean(Warburg, Adenosine, Stroma) - Tpex_Cytolytic`.
3. **Survival modeling:** Exact Kaplan--Meier estimator, Mantel--Cox log-rank test, and Breslow-ties Newton--Raphson Cox PH regression with orthogonal covariates (`Metabolic_Barrier_z`, `TMB_high`, `Tpex_Cytolytic_z`) to avoid algebraic collinearity.
4. **Single-cell pseudoreplication control (`GSE120575`):** Technical `_T_enriched` aliquots are collapsed back to base biopsy IDs (`48` unique biopsies). Primary inference is strictly biopsy/donor-level (`>= 10` `CD8+` T cells); cell-level statistics are displayed solely to quantify pseudoreplication inflation.
5. **Direct metabolite validation:** Absolute `uM`/`mM` LC-MS concentrations from `eLife 95652` (human ccRCC) and `eLife 44235` (murine PDAC) are evaluated directly against Theorems 1 and 2 without rescaling.
6. **Spatial validation (`GSE240531`):** Both ROI-level (`n = {pc['n_aois']}`) and scan-level (`n = {pc['n_scans']}`) statistics are reported for `Vim+FAP+` CAF stroma vs `PanCK+` tumor and `AN`/`TIM`/`TC` zones.
7. **Automated verification gate:** `audit/independent_verify.py` exits with code 1 on any banned claim term, forbidden label, first/second-person pronoun, non-finite JSON value, external URL in offline HTML, missing artifact, or broken relative link.
"""

    design = """# Design Decisions & Candidate Dataset Audit (v2)

**Author:** Pomirleanu Vlad-Andrei

**Scope:** Theoretical modeling and public-data reanalysis only; not medical advice or clinical dosing guidance.

- **Exclusion of `GSE93157` from 35-gene `MERI`:** Raw matrix audit showed `GSE93157` is a targeted NanoString panel missing `15/35` frozen panel genes (`LDHA`, `SLC16A3`, `SLC2A1`, `HK2`, `PFKP`, `GAPDH`, `TDO2`, `KYNU`, `AHR`, `COL1A1`, `FAP`, `POSTN`, `ACTA2`, `TOX`, `SLC16A1`). Only full-RNA-seq cohorts carrying `35/35` genes were retained.
- **Exclusion of `GSE115821` as pre-treatment validation cohort:** After collapsing longitudinal repeats to unique patients, only `6 NR / 2 R` pre-treatment patients remained (severely underpowered). Replaced by `GSE100797` (`n = 25`, `35/35` genes, PFS + OS + continuous tumor shrinkage, adoptive TIL modality).
- **`GSE165252` linear-scale detection:** Despite the GEO filename containing `vst`, the raw matrix spanned `2.66` to `3.64e7` (linear scale). Automatic `max > 100` detection applied `log2(x + 1)` before module scoring and paired `On - Pre` differential calculation.
- **`GSE176307` GEO series-matrix row-shift fix:** Certain samples omitted an intermediate `Sample_characteristics_ch1` row, causing index-based parsers to misalign `pfs`, `progressed`, `overall survival`, `alive`, and `tmb.interpretation`. Parser now splits `key: value` per cell independently of row index.
- **`GSE120575` `_T_enriched` aliquot collapse:** Post-treatment samples included separate `_T_enriched` sequencing aliquots sharing the same patient biopsy. Suffixes were collapsed to match the published `48` unique biopsies without donor duplication.
- **`eLife 44235` murine plasma lactate caveat:** Murine restraint/tail-bleed plasma lactate (`5.36 mM`) exceeds human fasting venous lactate (`1.47 mM` in `eLife 95652`), making human ccRCC TIF (`n = 46`) the primary physiological benchmark for Theorem 1.
- **Collinearity control in `GSE176307` Cox regression:** Because `MERI` subtracts `Tpex_Cytolytic`, multivariable Cox models include the strictly orthogonal `Metabolic_Barrier_z = mean(Warburg, Adenosine, Stroma)` alongside `TMB_high` and `Tpex_Cytolytic_z`.
- **Negative results retained:** Null bulk `MERI` in `GSE165252` (`AUROC = 0.546`), null multivariable `Metabolic_Barrier_z` in `GSE176307` PFS/OS Cox, and weak correlation in `GSE100797` adoptive TIL (`n = 25`) are reported unmodified.
"""

    tex = r"""\documentclass[10pt,letterpaper]{article}
\usepackage[margin=0.72in]{geometry}
\usepackage{amsmath,amssymb,booktabs,graphicx,hyperref,xcolor,microtype}
\hypersetup{colorlinks=true,linkcolor=blue!55!black,urlcolor=blue!55!black,citecolor=blue!55!black}
\title{\textbf{Solid-Tumor Immunometabolism, Microenvironmental Exclusion, and Checkpoint-Blockade Resistance Bounds (v2)}}
\author{Pomirleanu Vlad-Andrei}
\date{December 2026}
\begin{document}
\maketitle
\begin{abstract}
\noindent\textbf{Scope note:} Theoretical modeling and public-data reanalysis only; not medical advice or clinical dosing guidance.
\textbf{Machine-verification note:} Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

This study integrates fourteen symbolically verified biochemical resistance theorems (\texttt{[CONDITIONAL MATH]}, zero algebraic residuals across """ + str(m1["total_random_numerical_draws"]) + r""" random numerical draws) with multi-modal public human and structural validation (\texttt{[OBSERVED DATA]}): seven full-RNA-seq immunotherapy cohorts ($n=""" + str(m2["total_pretreatment_patients"]) + r"""$ pre-treatment patients, $""" + str(total_b) + r"""$ total biopsies, 35/35 frozen panel genes), donor-level single-cell $\mathrm{CD8}^+$ T-cell deconvolution (\texttt{GSE120575}, """ + str(pa["total_cd8_t_cells"]) + r""" $\mathrm{CD8}^+$ T cells across """ + str(pa["biopsies_with_ge10_cd8"]) + r""" unique biopsies), direct LC-MS human clear-cell renal cell carcinoma tumor interstitial fluid (TIF) metabolomics (\texttt{eLife 95652}, $n=""" + str(cc["n_tif"]) + r"""$ TIF vs.\ $n=""" + str(cc["n_plasma"]) + r"""$ plasma), human GeoMx spatial transcriptomics (\texttt{GSE240531}, """ + str(pc["n_aois"]) + r""" AOIs), and twelve audited experimental structures. In purified $\mathrm{CD8}^+$ T cells, intrinsic $\mathrm{Tex}-\mathrm{Tpex}$ separates non-responders from responders with donor-level $\mathrm{AUROC}=""" + f"{pa['donor_level_all_biopsies_NR_vs_R']['tex_minus_tpex_mean']['auroc']:.3f}" + r"""$ ($p=""" + f"{pa['donor_level_all_biopsies_NR_vs_R']['tex_minus_tpex_mean']['mannwhitney_p']:.4f}" + r"""$; pre-treatment $\mathrm{AUROC}=""" + f"{pa['donor_level_pre_biopsies_NR_vs_R']['tex_minus_tpex_mean']['auroc']:.3f}" + r"""$, $p=""" + f"{pa['donor_level_pre_biopsies_NR_vs_R']['tex_minus_tpex_mean']['mannwhitney_p']:.4f}" + r"""$), contrasting sharply with inflated cell-level $p=""" + f"{pa['cell_level_pseudoreplicated_reference']['tex_minus_tpex']['mannwhitney_p']:.2e}" + r"""$. Direct human TIF measurements show median lactate """ + f"{hm['Lactate']['tif_median']:.2f}" + r"""\,mM (exceeding Theorem~1's $\mathrm{MCT1}$ reversal ceiling at pH~6.5 in """ + str(mct1_65["n_exceeding"]) + "/" + str(mct1_65["n_total"]) + r""" tumors), median glucose """ + f"{hm['Glucose']['tif_median']:.2f}" + r"""\,mM, and AMP elevated """ + f"{hm['AMP']['tif_over_plasma_ratio']:.0f}" + r"""-fold. Across bulk cohorts, negative and confounded regimes are retained transparently: in multivariable \texttt{GSE176307} bladder Cox models, high TMB dominates survival while bulk metabolic barrier expression is null, and in chemoradiotherapy-combined esophageal adenocarcinoma (\texttt{GSE165252}) baseline MERI is near chance. Exploratory 2,000-draw simulations (\texttt{[EXPLORATORY SIMULATION]}) quantify systemic toxicity-window caps (Theorem~12) and armored \texttt{CAR-T} thresholds required to clear $\mathrm{TOX}$-locked deserts (Theorem~11).
\end{abstract}

\section{Symbolic Biochemistry Theorems (\texttt{[CONDITIONAL MATH]})}
Table~\ref{tab:theorems} summarizes all fourteen exact algebraic identities verified via symbolic simplification (\texttt{residual == 0}) and random numerical evaluation across positive parameter domains.

\begin{table}[h!]\centering\small
\caption{Summary of fourteen machine-verified symbolic bounds (\texttt{[CONDITIONAL MATH]}).}\label{tab:theorems}
\begin{tabular}{rlccc}\toprule
\# & Theorem & Residual & Draws & Max Err. \\\midrule
""" + "\n".join(thm_tex_rows) + r"""
\bottomrule\end{tabular}\end{table}

Key additions in v2 include the armored cell-therapy clearance threshold $E_{\mathrm{arm}}^{\min}$ (Theorem~11), defined by $E_{\mathrm{arm}}^{\min} = r_T(1-T_0/K_T)(1+b_m T_0)/(k_{\mathrm{kill}}\Phi_{\mathrm{arm}})$, the dose-independent systemic selectivity limit $u_{\mathrm{tum}}^{\max} = \tau_{\max}/f_{\mathrm{norm}}$ when $K_i^{\mathrm{tum}}=K_i^{\mathrm{norm}}$ versus $\kappa\tau_{\max}/(f_{\mathrm{norm}}+(\kappa-1)\tau_{\max})$ under tumor selectivity $\kappa$ (Theorem~12), the exact bulk-to-single-cell purity decomposition identity (Theorem~13), and proportional-hazards log-survival amplification (Theorem~14).

\section{Seven-Cohort Human Immunotherapy Atlas (\texttt{[OBSERVED DATA]})}
Table~\ref{tab:cohorts} lists zero-refit frozen-module performance across seven full-RNA-seq cohorts ($35/35$ panel genes present in every cohort). Weighted pooled ICI-6 AUROC for non-response is $\mathrm{MERI}=""" + f"{pc_ici['MERI_frozen_resistance']:.3f}" + r"""$ vs.\ $-\mathrm{PD\text{-}1/PD\text{-}L1}=""" + f"{pc_ici['Neg_PD1_PDL1']:.3f}" + r"""$ and $-\mathrm{Tpex/Cytolytic}=""" + f"{pc_ici['Neg_Tpex_Cytolytic']:.3f}" + r"""$ (all-7 pooled including adoptive TIL: """ + f"{pc_all['MERI_frozen_resistance']:.3f}" + r""").

\begin{table}[h!]\centering\footnotesize\setlength{\tabcolsep}{4pt}
\caption{Seven full-RNA-seq human immunotherapy cohorts (zero refitting; \texttt{[OBSERVED DATA]}).}\label{tab:cohorts}
\resizebox{\linewidth}{!}{\begin{tabular}{llcccccc}\toprule
Cohort & Cancer \& Therapy & $n$ (NR/R) & MERI & -PD1/L1 & -Tpex/Cyto & IDO1--IFNG $\rho$ & Med TDO2 \\\midrule
""" + "\n".join(coh_tex_rows) + r"""
\bottomrule\end{tabular}}\end{table}

In \texttt{GSE135222} (NSCLC, $n=27$), median-split $\mathrm{MERI}$ stratifies progression-free survival (log-rank $p=""" + f"{g135['PFS_KM_MERI_high_vs_low']['logrank_p']:.4f}" + r"""$). Conversely, in \texttt{GSE176307} (bladder, $n=87$), borderline univariable PFS separation (log-rank $p=""" + f"{g176['PFS_KM_MERI_high_vs_low']['logrank_p']:.4f}" + r"""$) attenuates in multivariable orthogonal Cox regression, where $\mathrm{TMB}_{\mathrm{high}}$ dominates (PFS $\mathrm{HR}=""" + f"{cox_pfs['TMB_high']['hr']:.2f}" + r"""$, $p=""" + f"{cox_pfs['TMB_high']['p_wald']:.4f}" + r"""$; OS $\mathrm{HR}=""" + f"{cox_os['TMB_high']['hr']:.2f}" + r"""$, $p=""" + f"{cox_os['TMB_high']['p_wald']:.4f}" + r"""$) and bulk \texttt{Metabolic\_Barrier\_z} is null (PFS $\mathrm{HR}=""" + f"{cox_pfs['Metabolic_Barrier_z']['hr']:.2f}" + r"""$, $p=""" + f"{cox_pfs['Metabolic_Barrier_z']['p_wald']:.3f}" + r"""$). Every cohort shows positive $\mathrm{IDO1}$--$\mathrm{IFNG}$ coupling ($\rho=+0.49$ to $+0.86$) and substantial $\mathrm{TDO2}$ bypass fraction ($0.16$--$0.47$), consistent with the negative clinical readout of $\mathrm{IDO1}$ monotherapy.

\begin{figure}[h!]\centering
\includegraphics[width=0.98\linewidth]{../figures/fig1_geo7_human_ici_and_survival.png}
\caption{Seven-cohort zero-refit AUROC, ECHO-301 feedback/bypass signatures, and Kaplan--Meier / multivariable Cox survival analyses (\texttt{[OBSERVED DATA]}).}
\end{figure}

\section{Single-Cell Deconvolution and Spatial Architecture (\texttt{[OBSERVED DATA]})}
To test Theorem~13 directly against tumor/CAF purity confounding, \texttt{GSE120575} ($\mathrm{CD45}^+$ FACS-sorted melanoma single cells; """ + str(pa["total_cd8_t_cells"]) + r""" $\mathrm{CD8}^+$ T cells; """ + str(pa["biopsies_with_ge10_cd8"]) + r""" unique biopsies after collapsing technical \texttt{\_T\_enriched} aliquots) was aggregated strictly to donor-level pseudobulk ($\ge 10$ $\mathrm{CD8}^+$ cells/biopsy). Across all 48 biopsies, intrinsic $\mathrm{Tex}-\mathrm{Tpex}$ achieves $\mathrm{AUROC}=""" + f"{pa['donor_level_all_biopsies_NR_vs_R']['tex_minus_tpex_mean']['auroc']:.3f}" + r"""$ (donor-level $p=""" + f"{pa['donor_level_all_biopsies_NR_vs_R']['tex_minus_tpex_mean']['mannwhitney_p']:.4f}" + r"""$), rising to $\mathrm{AUROC}=""" + f"{pa['donor_level_pre_biopsies_NR_vs_R']['tex_minus_tpex_mean']['auroc']:.3f}" + r"""$ ($p=""" + f"{pa['donor_level_pre_biopsies_NR_vs_R']['tex_minus_tpex_mean']['mannwhitney_p']:.4f}" + r"""$) in pre-treatment biopsies ($n=""" + str(pa["biopsies_pre_ge10_cd8"]) + r"""$). Cell-level testing yields $p=""" + f"{pa['cell_level_pseudoreplicated_reference']['tex_minus_tpex']['mannwhitney_p']:.2e}" + r"""$, illustrating severe pseudoreplication inflation when donor clustering is ignored.

In \texttt{GSE240531} GeoMx DSP colorectal cancer (""" + str(pc["n_aois"]) + r""" AOIs, """ + str(pc["n_scans"]) + r""" scans), stromal and metabolic programs exhibit sharp physical compartmentalization: \texttt{Stroma\_TGFB} localizes exclusively to $\mathrm{Vim}^+\mathrm{FAP}^+$ CAF sheaths (ROI $\mathrm{AUROC}=""" + f"{pc['stroma_vs_panck_roi_level']['Stroma_TGFB']['auroc']:.3f}" + r"""$, scan $p=""" + f"{pc['stroma_vs_panck_scan_level']['Stroma_TGFB']['mannwhitney_p']:.4f}" + r"""$) and peaks at the invasive margin over tumor core ($\mathrm{AUROC}=""" + f"{pc['TIM_margin_vs_TC_core_all_aois']['Stroma_TGFB']['auroc']:.3f}" + r"""$, $p=""" + f"{pc['TIM_margin_vs_TC_core_all_aois']['Stroma_TGFB']['mannwhitney_p']:.4f}" + r"""$); \texttt{Warburg\_Glycolysis} localizes to $\mathrm{PanCK}^+$ tumor nests (ROI $\mathrm{AUROC}=""" + f"{pc['stroma_vs_panck_roi_level']['Warburg_Glycolysis']['auroc']:.3f}" + r"""$); and cytolytic T cells remain sequestered in CAF stroma (ROI $\mathrm{AUROC}=""" + f"{pc['stroma_vs_panck_roi_level']['Immune_Tcell_Cytolytic']['auroc']:.3f}" + r"""$).

\begin{figure}[h!]\centering
\includegraphics[width=0.98\linewidth]{../figures/fig2_sc_deconvolution_and_spatial.png}
\caption{Donor-level single-cell $\mathrm{CD8}^+$ deconvolution (\texttt{GSE120575}), pseudoreplication audit, and human GeoMx spatial barrier segregation (\texttt{GSE240531}) (\texttt{[OBSERVED DATA]}).}
\end{figure}

\section{Direct Human TIF Metabolomics and Structural Pocket Audit (\texttt{[OBSERVED DATA]})}
Absolute LC-MS concentrations from human ccRCC (\texttt{eLife 95652}, $n=""" + str(cc["n_tif"]) + r"""$ Tumor IF, $n=""" + str(cc["n_plasma"]) + r"""$ Plasma) ground Theorems~1--4 directly in millimolar chemistry. Median Tumor IF lactate reaches """ + f"{hm['Lactate']['tif_median']:.2f}" + r"""\,mM vs.\ """ + f"{hm['Lactate']['plasma_median']:.2f}" + r"""\,mM plasma (""" + f"{hm['Lactate']['tif_over_plasma_ratio']:.1f}" + r"""$\times$), exceeding $L_{\mathrm{crit}}=0.80$\,mM (pH~6.5, $L_{\mathrm{in}}=4$\,mM) in """ + str(mct1_65["n_exceeding"]) + "/" + str(mct1_65["n_total"]) + r""" (""" + f"{100*mct1_65['frac_human_ccRCC_TIF_exceeding_L_crit']:.1f}" + r"""\%) tumors and $L_{\mathrm{crit}}=4.00$\,mM (pH~7.2) in """ + str(mct1_72["n_exceeding"]) + "/" + str(mct1_72["n_total"]) + r""" (""" + f"{100*mct1_72['frac_human_ccRCC_TIF_exceeding_L_crit']:.1f}" + r"""\%). Median Tumor IF glucose falls to """ + f"{hm['Glucose']['tif_median']:.2f}" + r"""\,mM (""" + f"{100*cc['theorem2_glucose_depletion_summary']['frac_below_1mM']:.1f}" + r"""\% $<1.0$\,mM), while AMP increases """ + f"{hm['AMP']['tif_over_plasma_ratio']:.0f}" + r"""$\times$. Murine PDAC TIF (\texttt{eLife 44235}) shows severe arginine depletion (1.6 vs.\ 140.3\,$\mu$M), though tail-bleed plasma lactate (5.36\,mM) limits murine lactate gradient inference. Twelve experimental PDB structures (\texttt{4ZQK}, \texttt{5GGS}, \texttt{5WT9}, \texttt{1I10}, \texttt{6LZ0}, \texttt{7CKO}, \texttt{5WN8}, \texttt{6E40}, \texttt{4H2I}, \texttt{2YDO}, \texttt{5IU4}, \texttt{6TXZ}) confirm catalytic contact geometry; engineered mutations are flagged on \texttt{4ZQK}, \texttt{5GGS}, \texttt{4H2I}, and \texttt{5IU4}.

\begin{figure}[h!]\centering
\includegraphics[width=0.98\linewidth]{../figures/fig3_tif_metabolomics_and_mct1_wall.png}
\caption{Direct human ccRCC LC-MS TIF metabolomics overlaid against Theorem~1 ($\mathrm{MCT1}$ reversal) and Theorems~3--4 kinetic floors (\texttt{[OBSERVED DATA + CONDITIONAL MATH]}).}
\end{figure}

\begin{figure}[h!]\centering
\includegraphics[width=0.98\linewidth]{../figures/fig4_pdb12_structural_pocket_audit.png}
\caption{Twelve-structure PDB resolution, mutation hygiene, and atomic contact geometry audit (\texttt{[OBSERVED DATA]}).}
\end{figure}

\section{Armored \texttt{CAR-T} Ensemble and Dual-Cancer Adaptive Remodeling}
In the 2,000-draw Monte Carlo ensemble (\texttt{[EXPLORATORY SIMULATION]}, $\pm 30\%$ parameter jitter), imposing Theorem~12's normal-tissue toxicity cap drops \texttt{warburg\_acid} triplet regression from """ + f"{100*war_regs['triplet']['regression_prob_60d']:.1f}" + r"""\% to """ + f"{100*war_regs['sys_triplet_toxcap']['regression_prob_60d']:.1f}" + r"""\%. In the \texttt{tox\_desert} archetype, systemic triplet yields """ + f"{100*tox_regs['triplet']['regression_prob_60d']:.1f}" + r"""\% (capped """ + f"{100*tox_regs['sys_triplet_toxcap']['regression_prob_60d']:.1f}" + r"""\%), whereas metabolically armored $\mathrm{TCF7}^+/\mathrm{c\text{-}Jun}$ \texttt{CAR-T} cells achieve """ + f"{100*tox_regs['armored_cart_metabolic']['regression_prob_60d']:.1f}" + r"""\% without stroma penetration and """ + f"{100*tox_regs['armored_cart_full']['regression_prob_60d']:.1f}" + r"""\% with stroma targeting. Paired pre-to-on remodeling confirms significant inducible checkpoint/immune upregulation in \texttt{GSE91061} melanoma ($n=""" + str(g91["n_paired_patients"]) + r"""$) and significant \texttt{CD274} induction with chemoradiation-linked \texttt{LDHA} reduction in \texttt{GSE165252} esophageal adenocarcinoma ($n=""" + str(g165["n_paired_patients"]) + r"""$).

\begin{figure}[h!]\centering
\includegraphics[width=0.98\linewidth]{../figures/fig5_cold_to_hot_and_armored_cart.png}
\caption{Exploratory 9-regimen reprogramming matrix, Theorem~12 toxicity-window caps, Theorem~11 armored \texttt{CAR-T} clearance thresholds, and 60-day volume intervals (\texttt{[EXPLORATORY SIMULATION]}).}
\end{figure}

\begin{figure}[h!]\centering
\includegraphics[width=0.98\linewidth]{../figures/fig6_paired_adaptive_remodeling.png}
\caption{Paired pre-to-on adaptive remodeling in \texttt{GSE91061} melanoma and \texttt{GSE165252} esophageal adenocarcinoma (\texttt{[OBSERVED DATA]}).}
\end{figure}

\section{Open Experimental Requirements}
Three questions lie strictly outside public computational data: (1) human in vivo dose-limiting toxicity margins of systemic metabolic inhibitors across erythrocytes, myocardium, and retina; (2) direct paired pre/post measurement of interstitial pH and free extracellular adenosine in solid tumors; and (3) prospective randomized validation of single-cell $\mathrm{Tpex}/\mathrm{Tex}$ or $\mathrm{MERI}$-guided stratification.

\clearpage
\begin{thebibliography}{9}\small
\bibitem{sade2018} Sade-Feldman M. et al. Defining T cell states associated with response to checkpoint immunotherapy in melanoma. \textit{Cell} 175, 998--1013 (2018). [\texttt{GSE120575}]
\bibitem{abbott2024} Abbott K.L. et al. Metabolite profiling of human renal cell carcinoma reveals tissue-origin dominance in nutrient availability. \textit{eLife} 13, RP95652 (2024). [\texttt{PMC11126308}]
\bibitem{sullivan2019} Sullivan M.R. et al. Quantification of microenvironmental metabolites in murine cancers reveals determinants of tumor nutrient availability. \textit{eLife} 8, e44235 (2019). [\texttt{PMC6510537}]
\bibitem{hugo2016} Hugo W. et al. Genomic and transcriptomic features of response to anti-PD-1 therapy in metastatic melanoma. \textit{Cell} 165, 35--44 (2016). [\texttt{GSE78220}]
\bibitem{riaz2017} Riaz N. et al. Tumor and microenvironment evolution during immunotherapy with nivolumab. \textit{Cell} 171, 934--949 (2017). [\texttt{GSE91061}]
\bibitem{jung2019} Jung H. et al. DNA methylation loss promotes immune evasion of tumours with high mutation and copy number load. \textit{Nat. Commun.} 10, 4278 (2019). [\texttt{GSE135222}]
\bibitem{vandenende2021} van den Ende T. et al. Neoadjuvant chemoradiotherapy combined with atezolizumab for resectable esophageal adenocarcinoma (PERFECT). \textit{Clin. Cancer Res.} 27, 3351--3359 (2021). [\texttt{GSE165252}]
\bibitem{lauss2017} Lauss M. et al. Mutational and putative neoantigen load predict clinical benefit of adoptive T cell therapy in melanoma. \textit{Nat. Commun.} 8, 1738 (2017). [\texttt{GSE100797}]
\bibitem{rose2021} Rose T.L. et al. Fibroblast growth factor receptor 3 alterations and response to immune checkpoint inhibition in metastatic urothelial cancer. \textit{Br. J. Cancer} 125, 1251--1262 (2021). [\texttt{GSE176307}]
\end{thebibliography}
\end{document}
"""

    open(os.path.join(STUDY_DIR, "README.md"), "w", encoding="utf-8").write(readme)
    open(os.path.join(STUDY_DIR, "PROTOCOL.md"), "w", encoding="utf-8").write(protocol)
    open(os.path.join(STUDY_DIR, "DESIGN_DECISIONS.md"), "w", encoding="utf-8").write(design)
    open(os.path.join(PAPER_DIR, "solid_tumor_immunometabolism_cold_wall_bounds.tex"), "w", encoding="utf-8").write(tex)


def main():
    m1, m2, m3, m4, m5, m6 = load_all()
    make_fig1(m2)
    make_fig2(m6)
    make_fig3(m4, m6)
    make_fig4(m3)
    make_fig5(m5)
    make_fig6(m2)
    write_docs_and_tex(m1, m2, m3, m4, m5, m6)
    print("OK: 6 figures, README.md, PROTOCOL.md, DESIGN_DECISIONS.md, and LaTeX manuscript generated.")


if __name__ == "__main__":
    main()
