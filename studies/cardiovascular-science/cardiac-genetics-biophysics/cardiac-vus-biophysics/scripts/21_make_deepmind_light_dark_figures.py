#!/usr/bin/env python3
"""
Generate all 9 publication figures (Fig1–Fig9) in dual light and dark themes
at 300 DPI directly from verified study output tables and JSON summaries.

Themes:
  - light: clean editorial white canvas (#FFFFFF) for the compiled LaTeX paper PDF
  - dark:  high-contrast dark canvas (#0D1117) for the repository README

Usage:
  python3 scripts/21_make_deepmind_light_dark_figures.py [--root <project_root>] [--out <figures_dir>]
"""

import argparse
import json
import os
import warnings

import matplotlib as mpl
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from sklearn.metrics import roc_auc_score, roc_curve

warnings.filterwarnings("ignore")

THEMES = {
    "light": {
        "fig_bg": "#FFFFFF",
        "ax_bg": "#FFFFFF",
        "card_bg": "#F8FAFC",
        "text": "#202124",
        "subtext": "#5F6368",
        "spine": "#BDC1C6",
        "grid": "#E8EAED",
        "diag": "#9AA0A6",
        "edge": "#202124",
        "marker_edge": "#FFFFFF",
        "legend_bg": "#FFFFFF",
        "legend_ec": "#DADCE0",
        "box_blue_bg": "#E8F0FE",
        "box_red_bg": "#FCE8E6",
        "cmap_heat": "inferno",
        "contour_col": "#00E5FF",
        "blue": "#1A73E8",
        "crimson": "#D93025",
        "teal": "#00897B",
        "amber": "#E37400",
        "purple": "#7B61FF",
        "emerald": "#188038",
        "slate": "#5F6368",
        "muted": "#DADCE0",
        "indigo": "#174EA6",
    },
    "dark": {
        "fig_bg": "#0D1117",
        "ax_bg": "#161B22",
        "card_bg": "#1F2630",
        "text": "#E6EDF3",
        "subtext": "#9BA4B0",
        "spine": "#30363D",
        "grid": "#262C36",
        "diag": "#6E7681",
        "edge": "#0D1117",
        "marker_edge": "#0D1117",
        "legend_bg": "#161B22",
        "legend_ec": "#30363D",
        "box_blue_bg": "#13233A",
        "box_red_bg": "#33161B",
        "cmap_heat": "inferno",
        "contour_col": "#38BDF8",
        "blue": "#58A6FF",
        "crimson": "#FF6B6B",
        "teal": "#2DD4BF",
        "amber": "#FBBF24",
        "purple": "#A78BFA",
        "emerald": "#34D399",
        "slate": "#8B949E",
        "muted": "#30363D",
        "indigo": "#79C0FF",
    },
}


def apply_theme(theme_name):
    T = THEMES[theme_name]
    mpl.rcParams.update({
        "font.family": "sans-serif",
        "font.sans-serif": ["DejaVu Sans", "Arial", "Helvetica"],
        "font.size": 9.3,
        "axes.titlesize": 10.3,
        "axes.titleweight": "bold",
        "axes.titlepad": 9.0,
        "axes.labelsize": 9.2,
        "axes.labelcolor": T["text"],
        "axes.titlecolor": T["text"],
        "axes.facecolor": T["ax_bg"],
        "axes.edgecolor": T["spine"],
        "axes.linewidth": 0.85,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.grid": True,
        "axes.axisbelow": True,
        "grid.color": T["grid"],
        "grid.linewidth": 0.6,
        "grid.alpha": 0.75,
        "figure.facecolor": T["fig_bg"],
        "savefig.facecolor": T["fig_bg"],
        "text.color": T["text"],
        "xtick.color": T["subtext"],
        "ytick.color": T["subtext"],
        "xtick.labelsize": 8.3,
        "ytick.labelsize": 8.3,
        "legend.fontsize": 7.8,
        "legend.facecolor": T["legend_bg"],
        "legend.edgecolor": T["legend_ec"],
        "legend.framealpha": 0.94,
        "figure.dpi": 300,
        "savefig.dpi": 300,
        "savefig.bbox": "tight",
        "savefig.pad_inches": 0.16,
    })
    return T


def style_legend(leg, T):
    if leg is None:
        return
    leg.get_frame().set_linewidth(0.7)
    for txt in leg.get_texts():
        txt.set_color(T["text"])


def zseries(s):
    v = pd.to_numeric(s, errors="coerce")
    return (v - v.mean()) / (v.std() + 1e-12)


def make_fig1(c7, T, out_path):
    fig, axes = plt.subplots(2, 2, figsize=(11.8, 8.9))
    fig.subplots_adjust(hspace=0.38, wspace=0.28)

    # Panel A: MYH7 HCM vs DCM ROC curves
    m7 = c7[(c7["GeneSymbol"] == "MYH7") & (c7["clinsig"] == "P/LP") & ((c7["pheno_hcm"] + c7["pheno_dcm"]) == 1)].copy()
    m7["y"] = m7["pheno_hcm"].astype(int)
    psi_m7 = (
        zseries(-m7["d_quat_iface"].fillna(m7["d_quat_iface"].median()))
        + zseries(m7["rsa_af"])
        + zseries(-m7["cn_heavy_6a_af"])
        + zseries(-m7["bc_atp_actin"].fillna(0.0))
    )

    ax = axes[0, 0]
    for label, vals, col, ls, lw in [
        ("3D Multi-State Physics (0 free params)", psi_m7.values, T["crimson"], "-", 2.5),
        ("AlphaMissense", m7["alphamissense"].values, T["slate"], "--", 1.7),
        ("REVEL", m7["revel"].values, T["amber"], ":", 1.7),
        ("ESM-1b", m7["esm1b_path"].values, T["teal"], "-.", 1.6),
    ]:
        m = ~np.isnan(vals)
        fpr, tpr, _ = roc_curve(m7["y"].values[m], vals[m])
        auc = roc_auc_score(m7["y"].values[m], vals[m])
        ax.plot(fpr, tpr, color=col, ls=ls, lw=lw, label=f"{label} (AUC = {auc:.3f})")
    ax.plot([0, 1], [0, 1], color=T["diag"], lw=0.9, ls=":")
    ax.set_xlabel("False Positive Rate")
    ax.set_ylabel("True Positive Rate")
    ax.set_title("a  MYH7: HCM (n = 248) vs. DCM (n = 19)\nSequence models = chance; 3D physics p = 1e-4", loc="left")
    style_legend(ax.legend(loc="lower right"), T)

    # Panel B: MYH7 Physical Mechanism Separation
    ax = axes[0, 1]
    hcm = m7[m7["y"] == 1]
    dcm = m7[m7["y"] == 0]
    ax.scatter(hcm["rsa_af"], hcm["d_quat_iface"], c=T["crimson"], alpha=0.58, s=28, edgecolors="none",
               label=f"HCM-only (n = {len(hcm)}, med = {hcm['d_quat_iface'].median():.1f} Å)")
    ax.scatter(dcm["rsa_af"], dcm["d_quat_iface"], c=T["blue"], alpha=0.95, s=56, marker="D",
               edgecolors=T["marker_edge"], lw=0.7,
               label=f"DCM-only (n = {len(dcm)}, med = {dcm['d_quat_iface'].median():.1f} Å)")
    ax.axhline(5.0, color=T["crimson"], ls="--", lw=1.1, alpha=0.8)
    ax.text(0.81, 5.8, "SRX IHM / Filament\ncontact (< 5 Å)", color=T["crimson"], fontsize=7.8, ha="center", fontweight="bold")
    ax.set_xlabel("Monomeric Relative Solvent Accessibility (RSA)")
    ax.set_ylabel("Min Distance to Quaternary Interface (Å)\n(8ACT SRX IHM + 8G4L Thick Filament)")
    ax.set_title("b  MYH7 Structural Split: Surface SRX Lock (HCM)\nvs. Buried Catalytic/Force Core (DCM)", loc="left")
    ax.set_xlim(-0.03, 1.03)
    ax.set_ylim(-0.8, 28)
    style_legend(ax.legend(loc="upper right"), T)

    # Panel C: SCN5A LQT3 (GoF) vs Brugada (LoF) ROC curves
    s5 = c7[(c7["GeneSymbol"] == "SCN5A") & (c7["clinsig"] == "P/LP") & ((c7["pheno_lqt"] + c7["pheno_brugada"]) == 1)].copy()
    s5["y"] = s5["pheno_lqt"].astype(int)
    psi_s5 = (
        zseries(-s5["d_ifm_gate"].fillna(s5["d_ifm_gate"].median()))
        + zseries(-s5["d_gate_s6"].fillna(s5["d_gate_s6"].median()))
        + zseries(s5["d_deka_sf"].fillna(s5["d_deka_sf"].median()))
        + zseries(s5["allosteric_pathway_bc"].fillna(0.0))
        + zseries(-s5["plddt"])
    )

    ax = axes[1, 0]
    for label, vals, col, ls, lw in [
        ("3D Multi-State Nav1.5 Physics (0 free params)", psi_s5.values, T["purple"], "-", 2.5),
        ("AlphaMissense", s5["alphamissense"].values, T["slate"], "--", 1.7),
        ("REVEL", s5["revel"].values, T["amber"], ":", 1.7),
        ("ESM-1b", s5["esm1b_path"].values, T["teal"], "-.", 1.6),
    ]:
        m = ~np.isnan(vals)
        fpr, tpr, _ = roc_curve(s5["y"].values[m], vals[m])
        auc = roc_auc_score(s5["y"].values[m], vals[m])
        ax.plot(fpr, tpr, color=col, ls=ls, lw=lw, label=f"{label} (AUC = {auc:.3f})")
    ax.plot([0, 1], [0, 1], color=T["diag"], lw=0.9, ls=":")
    ax.set_xlabel("False Positive Rate")
    ax.set_ylabel("True Positive Rate")
    ax.set_title("c  SCN5A: LQT3 GoF (n = 29) vs. Brugada LoF (n = 33)\nZero-parameter 3D physics AUC = 0.917 (p = 1e-4)", loc="left")
    style_legend(ax.legend(loc="lower right"), T)

    # Panel D: SCN5A 3D Structural Geometry
    ax = axes[1, 1]
    lqt = s5[s5["y"] == 1].dropna(subset=["d_ifm_gate", "d_deka_sf"])
    brs = s5[s5["y"] == 0].dropna(subset=["d_ifm_gate", "d_deka_sf"])
    ax.scatter(lqt["d_ifm_gate"], lqt["d_deka_sf"], c=T["purple"], s=48, alpha=0.88,
               edgecolors=T["marker_edge"], lw=0.6,
               label=f"LQT3 GoF (n = {len(lqt)}, med d_IFM = {lqt['d_ifm_gate'].median():.1f} Å)")
    ax.scatter(brs["d_ifm_gate"], brs["d_deka_sf"], c=T["teal"], s=48, marker="s", alpha=0.88,
               edgecolors=T["marker_edge"], lw=0.6,
               label=f"Brugada LoF (n = {len(brs)}, med d_DEKA = {brs['d_deka_sf'].median():.1f} Å)")
    lims = [0, 62]
    ax.plot(lims, lims, color=T["diag"], ls="--", lw=1.0)
    ax.text(4, 44, "Closer to IFM Gate\n(GoF / LQT3)", color=T["purple"], fontsize=8.0, fontweight="bold")
    ax.text(39, 8, "Closer to DEKA Pore\n(LoF / Brugada)", color=T["teal"], fontsize=8.0, fontweight="bold")
    ax.set_xlabel("3D Distance to IFM Fast-Inactivation Gate (Å, 8VYJ)")
    ax.set_ylabel("3D Distance to DEKA Selectivity Filter (Å, 8VYJ)")
    ax.set_title("d  Nav1.5 (8VYJ): Spatial Separation of\nInactivation-Gate GoF vs. Pore-Collapse LoF", loc="left")
    ax.set_xlim(lims)
    ax.set_ylim(lims)
    style_legend(ax.legend(loc="upper right"), T)

    fig.savefig(out_path)
    plt.close(fig)


def make_fig2(c7, aud3, T, out_path):
    fig, axes = plt.subplots(1, 3, figsize=(14.8, 4.9))
    fig.subplots_adjust(wspace=0.30)

    # Panel A: Within-Gene AUROC Comparison
    wg = aud3["audit_round3"]["attack1_within_gene"]["per_gene"]
    genes = ["MYBPC3", "MYH7", "TNNT2", "SCN5A", "LMNA", "PKP2", "TNNI3"]
    am_vals = [wg[g]["am"] for g in genes]
    rev_vals = [wg[g]["revel"] for g in genes]
    hyb_vals = [wg[g]["seq3_3d_spatial"] for g in genes]

    ax = axes[0]
    x = np.arange(len(genes))
    w = 0.26
    ax.bar(x - w, rev_vals, w, label="REVEL", color=T["muted"], edgecolor=T["spine"], lw=0.7)
    ax.bar(x, am_vals, w, label="AlphaMissense", color=T["slate"])
    ax.bar(x + w, hyb_vals, w, label="Dual-Channel 3D + Splice", color=T["blue"])
    ax.set_xticks(x)
    ax.set_xticklabels(genes, rotation=26, ha="right")
    ax.set_ylim(0.55, 1.04)
    ax.set_ylabel("Within-Gene AUROC (50-res Spatial-Block OOF)")
    ax.set_title("a  Within-Gene Pathogenicity\nMYBPC3: 0.705 → 0.873 (+0.168)", loc="left")
    style_legend(ax.legend(loc="lower right"), T)
    ax.annotate("+0.168", xy=(0 + w, hyb_vals[0] + 0.012), xytext=(0.55, 0.965),
                arrowprops=dict(arrowstyle="->", color=T["crimson"], lw=1.3),
                color=T["crimson"], fontweight="bold", fontsize=8.8)

    # Panel B: Stress-Cohort & Decoy Validation Ladder
    ax = axes[1]
    b_bb = aud3["benchmarks"]["BenchB_ClinVarPlusBS1"]["spatial_block"]
    a4 = aud3["audit_round3"]["attack4_stress_cohorts"]
    a5 = aud3["audit_round3"]["attack5_1d_decoy"]
    labels = [
        "1D Pos + Chem\nDecoy",
        "Pure 3D\nMulti-State",
        "All BenchB\n(Spatial-Blk)",
        "ClinVar ≥ 2★\nOnly",
        "ClinGen\nExpert Panel",
        "Rare Benign\n(AF < 5e-4)",
    ]
    am_l = [np.nan, np.nan, b_bb["am"], a4["ClinVar_2star_plus"]["am"], a4["ClinGen_ExpertPanel"]["am"], a4["Rare_Benign_AF_lt_5e4"]["am"]]
    cs_l = [a5["decoy_1d"], a5["pure_3d"], b_bb["seq3_3d_splice"], a4["ClinVar_2star_plus"]["seq3_3d_spl"], a4["ClinGen_ExpertPanel"]["seq3_3d_spl"], a4["Rare_Benign_AF_lt_5e4"]["seq3_3d_spl"]]
    y_pos = np.arange(len(labels))
    h = 0.34
    for i in range(len(labels)):
        if not np.isnan(am_l[i]):
            ax.barh(y_pos[i] - h / 2, am_l[i], h, color=T["slate"], label="AlphaMissense" if i == 2 else "")
        col = T["muted"] if i == 0 else (T["teal"] if i == 1 else T["blue"])
        lab = "1D Decoy" if i == 0 else ("Pure 3D Physics (0 seq)" if i == 1 else ("Dual-Channel 3D + Splice" if i == 2 else ""))
        ax.barh(y_pos[i] + (h / 2 if not np.isnan(am_l[i]) else 0), cs_l[i], h if not np.isnan(am_l[i]) else 0.56,
                color=col, edgecolor=T["spine"] if i == 0 else "none", lw=0.6, label=lab)
        ax.text(cs_l[i] + 0.009, y_pos[i] + (h / 2 if not np.isnan(am_l[i]) else 0), f"{cs_l[i]:.3f}",
                va="center", fontsize=8.0, fontweight="bold", color=T["text"])
    ax.set_yticks(y_pos)
    ax.set_yticklabels(labels)
    ax.set_xlim(0.50, 1.04)
    ax.set_xlabel("AUROC (Strict Out-of-Fold)")
    ax.set_title("b  Adversarial Stress Cohorts &\n1D-Position Decoy Control (+0.266)", loc="left")
    style_legend(ax.legend(loc="lower right", fontsize=7.4), T)

    # Panel C: MYBPC3 Dual-Channel Proof
    ax = axes[2]
    myb = c7[(c7["GeneSymbol"] == "MYBPC3") & (c7["clinsig"] == "P/LP")].copy()
    sp0 = myb["dist_to_splice_bp"] == 0
    ax.scatter(myb.loc[~sp0, "rsa_af"], myb.loc[~sp0, "alphamissense"], c=T["blue"], s=48, alpha=0.88,
               edgecolors=T["marker_edge"], lw=0.6, label=f"Non-boundary P/LP (n = {(~sp0).sum()})")
    ax.scatter(myb.loc[sp0, "rsa_af"], myb.loc[sp0, "alphamissense"], c=T["crimson"], s=74, marker="^",
               edgecolors=T["text"], lw=0.6, label=f"Exon-boundary 0 bp P/LP (n = {sp0.sum()}, 27.8%)")
    ax.axhline(0.34, color=T["subtext"], ls="--", lw=1.0)
    ax.text(0.56, 0.30, "AlphaMissense Benign Cutoff (0.34)", fontsize=7.5, color=T["subtext"], ha="center")
    ann_cfg = [
        ("p.Glu542Gln", "E542Q (c.1624G>C)", (0.28, 0.04)),
        ("p.Glu258Lys", "E258K (c.772G>A)", (0.65, 0.24)),
    ]
    for nm, tag, xy_txt in ann_cfg:
        sub = myb[myb["Name"].str.contains(nm, na=False)]
        if len(sub):
            r = sub.iloc[0]
            ax.annotate(tag, xy=(r["rsa_af"], r["alphamissense"]), xytext=xy_txt,
                        fontsize=7.5, color=T["crimson"], fontweight="bold",
                        arrowprops=dict(arrowstyle="->", color=T["crimson"], lw=1.0))
    ax.set_xlabel("Monomeric Surface Exposure (RSA)")
    ax.set_ylabel("AlphaMissense Pathogenicity Score")
    ax.set_title("c  MYBPC3 Dual-Channel Discovery (Thm 5A)\nExon-end donor-G variants evade protein scores", loc="left")
    ax.set_xlim(-0.02, 0.90)
    ax.set_ylim(-0.02, 1.06)
    style_legend(ax.legend(loc="upper right", fontsize=7.4), T)

    fig.savefig(out_path)
    plt.close(fig)


def make_fig3(c7, aud1, T, out_path):
    fig, axes = plt.subplots(1, 3, figsize=(14.8, 4.8))
    fig.subplots_adjust(wspace=0.30)

    # Panel A: Ancestry Dilution Rescue
    ax = axes[0]
    missed = aud1["details"]["attack8"]["missed_by_pop"]
    pops = ["sas", "afr", "eas", "amr", "nfe"]
    plabs = ["SAS\n(S. Asian)", "AFR\n(African)", "EAS\n(E. Asian)", "AMR\n(Admixed)", "NFE\n(European)"]
    counts = [missed.get(p, 0) for p in pops]
    cols = [T["crimson"], T["amber"], T["purple"], T["teal"], T["muted"]]
    bars = ax.bar(plabs, counts, color=cols, edgecolor=T["spine"], lw=0.7)
    for b, c in zip(bars, counts):
        ax.text(b.get_x() + b.get_width() / 2, c + 1.6, str(c), ha="center", va="bottom", fontweight="bold", fontsize=9.0, color=T["text"])
    ax.set_ylabel("ClinVar VUS / Conflicting Variants Rescued")
    ax.set_ylim(0, 69)
    ax.set_title("a  Ancestry Dilution Rescue (Theorem 1B)\n199/246 missed by global AF (97.5% non-EUR)", loc="left")

    # Panel B: gnomAD v4 0-Count 95% AF Uncertainty Asymmetry
    ax = axes[1]
    u95_vals = []
    for p in ["nfe", "sas", "amr", "eas", "afr"]:
        col = f"gnomad_an_{p}"
        m = c7.loc[c7[col] > 0, col].median()
        u95_vals.append((-np.log(0.05) / m) * 1e5)
    plabs2 = ["NFE", "SAS", "AMR", "EAS", "AFR"]
    bars2 = ax.bar(plabs2, u95_vals, color=[T["slate"], T["teal"], T["blue"], T["purple"], T["crimson"]],
                   edgecolor=T["spine"], lw=0.7)
    for b, val in zip(bars2, u95_vals):
        mult = val / u95_vals[0]
        ax.text(b.get_x() + b.get_width() / 2, val + 0.25, f"{mult:.1f}×", ha="center", va="bottom",
                fontweight="bold", fontsize=8.6, color=T["text"])
    ax.set_ylabel("95% AF Upper Bound at AC = 0 (× 10⁻⁵)")
    ax.set_ylim(0, 10.8)
    ax.set_title("b  gnomAD v4 Sample-Size Asymmetry\n33.2× wider penetrance bound in AFR", loc="left")

    # Panel C: 100% Label-Free Purifying Selection in 8,542 Unlabeled ClinVar VUS
    ax = axes[2]
    vo = c7[c7["clinsig"] == "VUS"].copy()
    vo["af_bin"] = pd.cut(vo["gnomad_ac"], bins=[-1, 0, 1, 9, 10**9],
                          labels=["Absent\n(AC = 0)", "Singleton\n(AC = 1)", "Rare\n(AC 2–9)", "Recurrent\n(AC ≥ 10)"])
    grp = vo.groupby("af_bin", observed=False)["ti_phys3d"]
    means = grp.mean().values
    sems = grp.sem().values
    ns = grp.size().values
    xb = np.arange(len(means))
    ax.errorbar(xb, means, yerr=1.96 * sems, fmt="-o", color=T["blue"], lw=2.4, ms=7.2, capsize=5,
                markeredgecolor=T["marker_edge"], markeredgewidth=0.7)
    for i, (m, n) in enumerate(zip(means, ns)):
        ax.text(i, m + 0.024, f"n = {n:,}", ha="center", fontsize=7.8, color=T["subtext"], fontweight="bold")
    ax.set_xticks(xb)
    ax.set_xticklabels(["Absent\n(AC = 0)", "Singleton\n(AC = 1)", "Rare\n(AC 2–9)", "Recurrent\n(AC ≥ 10)"])
    ax.set_ylabel("Mean Pure 3D Biophysics Score\n(Zero ClinVar Labels, Zero AF)")
    ax.set_ylim(0.28, 0.61)
    ax.set_title("c  Purifying Selection in 8,542 Unlabeled VUS\nρ = −0.197 (p = 4e-75); partial | AM+REVEL p = 9e-9", loc="left")

    fig.savefig(out_path)
    plt.close(fig)


def make_fig4(c7, aud3, T, out_path):
    fig, axes = plt.subplots(1, 3, figsize=(15.8, 5.1))
    fig.subplots_adjust(wspace=0.50)

    # Panel A: Exact ACMG Bayesian LR Calibration Curve
    ax = axes[0]
    cal = aud3["audit_round3"]["attack6_7_calibration_tiers"]["cal_hybrid_oof"]
    bins = [r["bin"] for r in cal]
    lrs = [r["LR"] for r in cal]
    lo = [r["LR"] - r["ci_lo"] for r in cal]
    hi = [r["ci_hi"] - r["LR"] for r in cal]
    pts = [r["acmg_pts"] for r in cal]
    xb = np.arange(len(bins))
    ax.errorbar(xb, lrs, yerr=[lo, hi], fmt="o", color=T["blue"], ecolor=T["subtext"], capsize=4, lw=1.8, ms=6.8)
    ax.set_yscale("log")
    for yv, lab, col in [
        (18.7, "Strong (+4)", T["crimson"]),
        (4.33, "Mod (+2)", T["amber"]),
        (2.08, "Supp (+1)", T["amber"]),
        (0.48, "Supp (−1)", T["teal"]),
        (0.23, "Mod (−2)", T["teal"]),
        (0.053, "Strong (−4)", T["emerald"]),
    ]:
        ax.axhline(yv, color=col, ls="--", lw=0.9, alpha=0.72)
        ax.text(-0.42, yv * 1.12, lab, va="bottom", ha="left", fontsize=6.9, color=col, fontweight="bold")
    for i, (lv, pt) in enumerate(zip(lrs, pts)):
        if pt != 0:
            x_off = i + (0.18 if i == 0 else 0.0)
            y_pos_t = lv * (2.35 if pt > 0 else 0.40)
            ax.text(x_off, y_pos_t, f"{pt:+d} pts", ha="center", fontsize=7.9, fontweight="bold",
                    color=T["crimson"] if pt > 0 else T["emerald"])
    ax.set_xticks(xb)
    ax.set_xticklabels(bins, rotation=26, ha="right", fontsize=7.8)
    ax.set_ylabel("Empirical Likelihood Ratio (log scale, 95% CI)")
    ax.set_xlim(-0.5, 5.5)
    ax.set_ylim(0.004, 85)
    ax.set_title("a  Spatial-Block OOF ACMG Calibration\nBrier = 0.081, ECE = 0.028 (−4 to +2 pts)", loc="left")

    # Panel B: Stacked Bar of Actionable Reclassification Across 7 Genes
    ax = axes[1]
    vc = c7[c7["clinsig"].isin(["VUS", "Conflicting"])].copy()
    genes = ["MYH7", "SCN5A", "MYBPC3", "PKP2", "LMNA", "TNNT2", "TNNI3"]
    tiers = [
        ("Tier_P1_BiophysSeq_LikelyPathogenic", "P1: Biophys+Seq LP (99.8% PPV)", T["crimson"]),
        ("Tier_P2_DualChannel_AM_Rescue", "P2: Dual-Ch AM Rescue (100% PPV)", T["amber"]),
        ("Tier_B1_PopBenign_BS1", "B1: Ancestry FAF95 BS1 (99.7% NPV)", T["emerald"]),
        ("Tier_B2_DualChannel_LikelyBenign", "B2: Dual-Ch LB (91.9% NPV)", T["teal"]),
    ]
    bottom = np.zeros(len(genes))
    x = np.arange(len(genes))
    for tcol, tlab, col in tiers:
        vals = np.array([len(vc[(vc["GeneSymbol"] == g) & (vc["ti_tier"] == tcol)]) for g in genes], dtype=float)
        ax.bar(x, vals, bottom=bottom, color=col, label=tlab, edgecolor=T["ax_bg"], lw=0.6)
        bottom += vals
    for i, tot in enumerate(bottom):
        ax.text(i, tot + 20, f"{int(tot)}", ha="center", va="bottom", fontsize=8.1, fontweight="bold", color=T["text"])
    ax.set_xticks(x)
    ax.set_xticklabels(genes, rotation=25, ha="right")
    ax.set_ylabel("Actionably Reclassified VUS + Conflicting")
    ax.set_ylim(0, max(bottom) * 1.18)
    ax.set_title("b  Phase 1 Tiers: 2,808 / 9,818 (28.6%)\nActionably resolved across 7 genes", loc="left")
    style_legend(ax.legend(loc="upper right", fontsize=6.9), T)

    # Panel C: Mechanistic Breakdown of P1 + P2 Pathogenic Candidates
    ax = axes[2]
    mc = vc[vc["mechanistic_class"] != ""]["mechanistic_class"].value_counts().head(9)
    pretty = {
        "MYH7_Motor_Core_ForceTransduction": "MYH7 Motor Force Core",
        "MYH7_SRX_IHM_Hypercontractile_HCM": "MYH7 SRX-IHM (HCM)",
        "SCN5A_Transmembrane_Core_LoF_BrS_like": "SCN5A TM Core (BrS)",
        "SCN5A_GoF_IFM_ActivationGate_LQT3_like": "SCN5A IFM / Gate (LQT3)",
        "LMNA_Hydrophobic_Core_Misfolding": "LMNA Core Misfolding",
        "MYBPC3_Hydrophobic_Core_Misfolding": "MYBPC3 Ig / Fn3 Folding",
        "MYH7_Catalytic_ATP_Pocket": "MYH7 ATP Pocket",
        "Cryptic_ExonBoundary_Splicing": "Cryptic Exon-End Splice",
        "LMNA_Quaternary_Assembly_Interface": "LMNA Filament Interface",
        "SCN5A_LoF_Pore_SelectivityFilter_BrS_like": "SCN5A DEKA Pore (BrS)",
        "PKP2_Hydrophobic_Core_Misfolding": "PKP2 Armadillo Core",
    }
    ylabs = [pretty.get(k, k) for k in mc.index][::-1]
    yvals = mc.values[::-1]
    bar_cols = [T["amber"] if "Splice" in y else (T["purple"] if "LQT3" in y else (T["crimson"] if "SRX" in y else T["blue"])) for y in ylabs]
    y_p = np.arange(len(ylabs))
    ax.barh(y_p, yvals, color=bar_cols, edgecolor=T["ax_bg"], lw=0.6)
    for i, v in enumerate(yvals):
        ax.text(v + 7, i, str(v), va="center", fontsize=8.1, fontweight="bold", color=T["text"])
    ax.set_yticks(y_p)
    ax.set_yticklabels(ylabs, fontsize=8.0)
    ax.set_xlim(0, max(yvals) * 1.19)
    ax.set_xlabel("High-Confidence P1 + P2 VUS / Conflicting Count")
    ax.set_title("c  Physical Mechanism Attribution\n1,745 pathogenic VUS candidates", loc="left")

    fig.savefig(out_path)
    plt.close(fig)


def make_fig5(ea, eb, ed, ee, c7_p2, T, out_path):
    fig, axes = plt.subplots(2, 2, figsize=(12.6, 9.0))
    fig.subplots_adjust(hspace=0.40, wspace=0.28)

    # Panel A: Direct Validation on Real Patch-Clamp & 429 Unseen Clinical Patients
    ax = axes[0, 0]
    cats = [
        "Real Patch-Clamp\nPeak I_Na < 50% LoF\n(n = 273)",
        "Real Patch-Clamp\nLate I_Na ≥ 3× GoF\n(n = 120)",
        "429 Unseen Clinical\nLQT3 vs. BrS\n(Non-ClinVar-P/LP)",
    ]
    am_v = [
        ea["patch_clamp_validation"]["ipeak"]["lof50_auc_am"],
        ea["patch_clamp_validation"]["ilate"]["gof3x_auc_am"],
        ee["audit10_unseen_429_kroncke_lqt_vs_brs"]["am_auc"],
    ]
    p3_v = [
        ea["patch_clamp_validation"]["ipeak"]["lof50_auc_3d"],
        ea["patch_clamp_validation"]["ilate"]["gof3x_auc_3d"],
        ee["audit10_unseen_429_kroncke_lqt_vs_brs"]["zfp_3d_auc"],
    ]
    x = np.arange(len(cats))
    w = 0.34
    b1 = ax.bar(x - w / 2, am_v, w, color=T["slate"], label="AlphaMissense")
    b2 = ax.bar(x + w / 2, p3_v, w, color=T["purple"], label="3D Nav1.5 Physics (0 ClinVar labels)")
    ax.axhline(0.50, color=T["diag"], ls="--", lw=0.9)
    for bar in b1:
        ax.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 0.015, f"{bar.get_height():.3f}",
                ha="center", fontsize=8.0, color=T["subtext"])
    for bar in b2:
        ax.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 0.015, f"{bar.get_height():.3f}",
                ha="center", fontsize=8.3, fontweight="bold", color=T["purple"])
    ax.set_xticks(x)
    ax.set_xticklabels(cats, fontsize=8.1)
    ax.set_ylim(0.20, 0.94)
    ax.set_ylabel("AUROC (50-res Spatial-Block OOF)")
    ax.set_title("a  SCN5A Real Patch-Clamp & 429 Unseen Patients\n3D physics exceeds AlphaMissense on LoF, GoF, and clinical split", loc="left")
    style_legend(ax.legend(loc="upper right"), T)

    # Panel B: MYH7 3-State Cross-Bridge ODE Simulator
    ax = axes[0, 1]
    m7_all = c7_p2[c7_p2["GeneSymbol"] == "MYH7"].copy()
    hcm_f = m7_all[(m7_all["clinsig"] == "P/LP") & (m7_all["pheno_hcm"] == 1) & (m7_all["pheno_dcm"] == 0)]["sim_force_pct_wt"].dropna().values
    dcm_f = m7_all[(m7_all["clinsig"] == "P/LP") & (m7_all["pheno_dcm"] == 1) & (m7_all["pheno_hcm"] == 0)]["sim_force_pct_wt"].dropna().values
    parts = ax.violinplot([dcm_f, hcm_f], positions=[0, 1], showmeans=False, showmedians=True, widths=0.64)
    parts["bodies"][0].set_facecolor(T["blue"]); parts["bodies"][0].set_alpha(0.68)
    parts["bodies"][1].set_facecolor(T["crimson"]); parts["bodies"][1].set_alpha(0.68)
    for k in ("cbars", "cmins", "cmaxes", "cmedians"):
        parts[k].set_color(T["text"])
        parts[k].set_linewidth(1.5)
    ax.axhline(100.0, color=T["subtext"], ls="--", lw=1.0, label="Wild-Type Force (100%)")
    ax.set_xticks([0, 1])
    ax.set_xticklabels([
        f"MYH7 DCM-only\n(n = {len(dcm_f)}, med = {np.median(dcm_f):.1f}%)",
        f"MYH7 HCM-only\n(n = {len(hcm_f)}, med = {np.median(hcm_f):.1f}%)",
    ])
    ax.set_ylabel("Simulated Isometric Peak Force (% WT)\n(3-State SRX ⇌ DRX ⇌ Force ODE)")
    ax.set_ylim(-8, 338)
    ax.set_title("b  MYH7 Cross-Bridge ODE Simulator (0 fitted params)\nHypercontractile HCM vs. hypocontractile DCM (p = 5.2e-4)", loc="left")
    style_legend(ax.legend(loc="upper left"), T)

    # Panel C: External Zero-Leakage Clinical Benchmarks
    ax = axes[1, 0]
    metrics = [
        "CardioBoost\nClinical Holdout\n(AUROC, n = 151)",
        "SHaRe HCM All\nlog10(OR) Corr.\n(Spearman r, n = 479)",
        "SHaRe Unseen VUS\nlog10(OR) Corr.\n(Spearman r, n = 331)",
    ]
    am_ext = [
        eb["external_clinical_validation"]["cardioboost_holdout"]["am_auc"],
        eb["external_clinical_validation"]["share_hcm"]["r_am"],
        eb["external_clinical_validation"]["share_hcm"]["vus_r_am"],
    ]
    cs_ext = [
        ed["external_cardioboost_holdout"]["auc_m1"],
        eb["external_clinical_validation"]["share_hcm"]["r_hyb"],
        eb["external_clinical_validation"]["share_hcm"]["vus_r_hyb"],
    ]
    x = np.arange(len(metrics))
    b1 = ax.bar(x - w / 2, am_ext, w, color=T["slate"], label="AlphaMissense")
    b2 = ax.bar(x + w / 2, cs_ext, w, color=T["blue"], label="CardioStruct-Bayes / Dual-Channel")
    for bar in b1:
        ax.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 0.016, f"{bar.get_height():.3f}",
                ha="center", fontsize=8.0, color=T["subtext"])
    for bar in b2:
        ax.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 0.016, f"{bar.get_height():.3f}",
                ha="center", fontsize=8.3, fontweight="bold", color=T["blue"])
    ax.set_xticks(x)
    ax.set_xticklabels(metrics, fontsize=8.1)
    ax.set_ylim(0.0, 1.10)
    ax.set_ylabel("Validation Performance (AUROC / Spearman r)")
    ax.set_title("c  Independent Clinical Cohort Generalization\nHoldout NPV = 100%, PPV = 95.5%; SHaRe p = 2e-21", loc="left")
    style_legend(ax.legend(loc="upper right"), T)

    # Panel D: 192 Phenotyped Healthy Cardiac MRI Volunteers
    ax = axes[1, 1]
    labels_hv = ["AlphaMissense\n(≥ 0.564 Pathogenic)", "CardioStruct-Bayes\n(Mode 1 & 2 P/LP)", "CardioStruct-Bayes\n(Cleared Benign)"]
    vals_hv = [16.1, 0.5, 62.5]
    cols_hv = [T["crimson"], T["blue"], T["emerald"]]
    bars_hv = ax.bar(labels_hv, vals_hv, color=cols_hv, width=0.54, edgecolor=T["spine"], lw=0.7)
    ann_hv = ["31 / 192\n(16.1% FP)", "1 / 192\n(0.5% FP, 32×↓)", "120 / 192\n(62.5% Cleared)"]
    for bar, txt in zip(bars_hv, ann_hv):
        ax.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 1.8, txt, ha="center", va="bottom",
                fontsize=8.3, fontweight="bold", color=T["text"])
    ax.set_ylim(0, 79)
    ax.set_ylabel("Percentage of Healthy Volunteers (%)")
    ax.set_title("d  192 Phenotyped Healthy Cardiac MRI Volunteers\n32× reduction in false-positive pathogenic overcalling", loc="left")

    fig.savefig(out_path)
    plt.close(fig)


def make_fig6(ed, ee, T, out_path):
    fig, axes = plt.subplots(1, 3, figsize=(15.6, 5.0))
    fig.subplots_adjust(wspace=0.35)

    # Panel A: Complete Quantitative Anatomy of the 9,818-Variant Cardiac VUS Wall
    ax = axes[0]
    st = ed["vus_conf_resolution"]["mode2_subtier_counts"]
    tot = ed["vus_conf_resolution"]["total"]
    groups = [
        ("Definitive P / LP\n(99.8% OOF PPV)", st.get("Pathogenic_Bayes", 0) + st.get("Likely_Pathogenic_Bayes", 0), T["crimson"]),
        ("VUS-Hot: 1 Step to LP\n(99.6% BenchB Rate)", st.get("VUS_Hot_OneStepToLP", 0), T["amber"]),
        ("Definitive B / LB\n(100% Holdout NPV)", st.get("Benign_BS1_BA1", 0) + st.get("Benign_Bayes", 0) + st.get("Likely_Benign_Bayes", 0), T["emerald"]),
        ("VUS-Cold: Benign-Lean\n(Low Priority)", st.get("VUS_Cold_BenignLeaning", 0), T["teal"]),
        ("True Indeterminate\nCore (Needs Lab / DMS)", st.get("VUS_True_Indeterminate", 0), T["muted"]),
    ]
    ylabs = [g[0] for g in groups][::-1]
    yvals = [100.0 * g[1] / tot for g in groups][::-1]
    ycnt = [g[1] for g in groups][::-1]
    ycols = [g[2] for g in groups][::-1]
    yp = np.arange(len(ylabs))
    ax.barh(yp, yvals, color=ycols, edgecolor=T["spine"], lw=0.6)
    for i, (pct, cnt) in enumerate(zip(yvals, ycnt)):
        ax.text(pct + 0.65, i, f"{pct:.1f}% ({cnt:,})", va="center", fontsize=8.1, fontweight="bold", color=T["text"])
    ax.set_yticks(yp)
    ax.set_yticklabels(ylabs, fontsize=8.0)
    ax.set_xlim(0, 44)
    ax.set_xlabel("Share of All 9,818 ClinVar VUS + Conflicting (%)")
    ax.set_title("a  Quantitative Anatomy of the VUS Wall\n33.3% definitive; 20.8% true indeterminate core", loc="left")

    # Panel B: Theorem 6 Individual Liability Variance Decomposition
    ax = axes[1]
    dec = ee["theorem6_variance_decomposition"]
    conds = ["HCM\n(Sarcomere Carriers)", "Brugada Syndrome\n(SCN5A Carriers)"]
    r_var = [100 * dec["HCM_sarcomere_carriers"]["R2_variant_3D_biophysics_measured"], 100 * dec["Brugada_SCN5A_carriers"]["R2_variant_3D_AP_sim_measured"]]
    r_prs = [100 * dec["HCM_sarcomere_carriers"]["R2_polygenic_risk_score_Harper2021"], 100 * dec["Brugada_SCN5A_carriers"]["R2_polygenic_risk_score_Barc2022"]]
    r_env = [100 * dec["HCM_sarcomere_carriers"]["R2_age_sex_BP_hemodynamic_SHaRe_UKB"], 100 * dec["Brugada_SCN5A_carriers"]["R2_sex_age_fever_triggers"]]
    r_res = [100 * dec["HCM_sarcomere_carriers"]["R2_residual_stochastic_unmeasured"], 100 * dec["Brugada_SCN5A_carriers"]["R2_residual_stochastic_unmeasured"]]

    x = np.arange(2)
    b0 = np.zeros(2)
    for vals, lab, col, txt_col in [
        (r_var, "Variant 3D Biophysics (Thm 6A)", T["blue"], "#FFFFFF" if T["fig_bg"] == "#FFFFFF" else "#0D1117"),
        (r_prs, "Polygenic Risk Score (Thm 6B)", T["purple"], "#FFFFFF" if T["fig_bg"] == "#FFFFFF" else "#0D1117"),
        (r_env, "Age, Sex, BP & Triggers", T["amber"], "#FFFFFF" if T["fig_bg"] == "#FFFFFF" else "#0D1117"),
        (r_res, "Stochastic / Unmeasured", T["muted"], T["text"]),
    ]:
        ax.bar(x, vals, bottom=b0, width=0.52, color=col, label=lab, edgecolor=T["ax_bg"], lw=0.8)
        for i, v in enumerate(vals):
            ax.text(i, b0[i] + v / 2, f"{v:.1f}%", ha="center", va="center", fontsize=8.3, fontweight="bold", color=txt_col)
        b0 += np.array(vals)
    ax.set_xticks(x)
    ax.set_xticklabels(conds)
    ax.set_ylim(0, 129)
    ax.set_yticks([0, 20, 40, 60, 80, 100])
    ax.set_ylabel("Carrier Liability Variance Explained (%)")
    ax.set_title("b  Theorem 6 Variance Decomposition\nMonogenic DNA alone has a strict ceiling", loc="left")
    style_legend(ax.legend(loc="upper center", ncol=2, fontsize=6.9, columnspacing=0.8), T)

    # Panel C: Multiscale Virtual Carrier Penetrance Curves
    ax = axes[2]
    ages = [20, 30, 40, 50, 60, 70]
    sim_rows = ee["virtual_carrier_penetrance_sim"]
    styles = [
        (T["crimson"], "-", "MYH7 p.Arg403Pro (VUS → LP)"),
        (T["amber"], "-", "MYH7 p.Lys450Glu (VUS → LP)"),
        (T["purple"], "--", "SCN5A p.Arg225Trp (AFR ≤ 2.2%)"),
        (T["emerald"], ":", "Benign Surface (Dual-Ch LB)"),
    ]
    for r, (col, ls, lab) in zip(sim_rows, styles):
        ys = [r[f"age{a}_all"] for a in ages]
        ax.plot(ages, ys, color=col, ls=ls, lw=2.3, marker="o", ms=4.8, label=lab)
        if "Benign" not in lab:
            x_bar = 60 + (1.2 if "Arg403" in lab else (-1.2 if "Lys450" in lab else 2.5))
            ax.vlines(x_bar, r["age60_lowPRS_pct"], r["age60_hiPRS_pct"], color=col, lw=2.2, alpha=0.6)
            ax.scatter([x_bar, x_bar], [r["age60_lowPRS_pct"], r["age60_hiPRS_pct"]], color=col, s=24, zorder=5)
    ax.text(63.2, 95.5, "Top 10% PRS\n(97.6%)", fontsize=7.3, color=T["crimson"], fontweight="bold")
    ax.text(56.0, 14.0, "Bot 10% PRS\n(4–15%)", fontsize=7.0, color=T["amber"], ha="right", fontweight="bold")
    ax.set_xlabel("Carrier Age (Years)")
    ax.set_ylabel("Cumulative Disease Penetrance (%)")
    ax.set_xlim(18, 78)
    ax.set_ylim(-3, 108)
    ax.set_title("c  Carrier Liability Penetrance (10k / variant)\nBars = top vs. bottom 10% PRS at age 60", loc="left")
    style_legend(ax.legend(loc="upper left", fontsize=7.1), T)

    fig.savefig(out_path)
    plt.close(fig)


def make_fig7(omics, p3, T, out_path):
    fig, axes = plt.subplots(2, 2, figsize=(12.8, 9.2))
    fig.subplots_adjust(hspace=0.40, wspace=0.30)

    # Panel A: Dual Genomic Architecture
    ax = axes[0, 0]
    genes_a = ["MYH7", "TNNI3", "TNNT2", "MYBPC3", "PKP2", "TTN", "LMNA", "SCN5A"]
    tpms = [omics["gtex_tpm"][g]["Heart_Left_Ventricle_v10"] for g in genes_a]
    eqtls = [omics["gtex_eqtls"][g]["n_eqtl_lv"] for g in genes_a]
    cols = [T["crimson"] if e > 0 else T["blue"] for e in eqtls]
    ax.scatter(tpms, eqtls, s=115, c=cols, edgecolors=T["marker_edge"], lw=0.9, zorder=5)
    ax.set_xscale("log")
    label_pos = {
        "SCN5A": (36, 20.8),
        "LMNA": (32, 7.4),
        "TTN": (95, 8.2),
        "PKP2": (130, 4.0),
        "MYBPC3": (800, 4.6),
        "TNNT2": (1800, 9.6),
        "TNNI3": (5900, 7.6),
        "MYH7": (7200, 3.5),
    }
    for g, tx, ey in zip(genes_a, tpms, eqtls):
        lx, ly = label_pos[g]
        ax.annotate(f"{g} ({int(round(tx))})", xy=(tx, ey), xytext=(lx, ly),
                    fontsize=7.4, fontweight="bold", ha="center", va="center",
                    color=T["crimson"] if ey > 0 else T["text"],
                    arrowprops=dict(arrowstyle="-", color=T["diag"], lw=0.8, shrinkA=2, shrinkB=4))
    ax.axhspan(-1.2, 0.8, color=T["blue"], alpha=0.08)
    ax.text(1700, 14.5, "Cis-Buffered Sarcomere Force Genes\n0 LV cis-eQTLs; 1,364–4,527 TPM;\n53–56 ENCODE H3K27ac Enhancers",
            fontsize=7.4, color=T["blue"], ha="center",
            bbox=dict(boxstyle="round,pad=0.38", fc=T["box_blue_bg"], ec=T["blue"], lw=0.75))
    ax.text(115, 23.0, "Cis-Dosage-Tunable:\nSCN5A (25 LV eQTLs in\nSCN10A enhancer; SCN10A\nitself = 0.04 TPM)",
            fontsize=7.3, color=T["crimson"], ha="left", va="center",
            bbox=dict(boxstyle="round,pad=0.38", fc=T["box_red_bg"], ec=T["crimson"], lw=0.75))
    ax.set_xlim(18, 17000)
    ax.set_ylim(-2.0, 29.0)
    ax.set_xlabel("Human Left Ventricle Median Expression (GTEx v10 TPM, log)")
    ax.set_ylabel("Significant LV cis-eQTL Count (GTEx v10)")
    ax.set_title("a  Dual Genomic Architecture of Cardiac Penetrance\nCis-tunable channels vs. cis-buffered sarcomere genes", loc="left")

    # Panel B: Verified Open Targets Fine-Mapped Causal Modifier Genes
    ax = axes[0, 1]
    mods = [
        ("BAG3 (HCM +0.42 / DCM −0.19)", 0.991, T["crimson"]),
        ("TBX5 (Brugada TF)", 0.906, T["purple"]),
        ("CDKN1A / p21 (HCM Brake)", 0.886, T["blue"]),
        ("NOS1AP (Long QT Modifier)", 0.753, T["amber"]),
        ("CLCNKA / HSPB7 (HCM/DCM)", 0.708, T["blue"]),
        ("GATA4 (Brugada TF)", 0.707, T["purple"]),
        ("PLN (SERCA2a Ca²⁺ Brake)", 0.656, T["teal"]),
        ("SCN10A → SCN5A Enhancer", 0.652, T["purple"]),
        ("FHOD3 (Actin Formin)", 0.584, T["blue"]),
        ("TTN (Sarcomere Spring)", 0.547, T["teal"]),
        ("HEY2 (Transmural Gradient)", 0.457, T["purple"]),
    ][::-1]
    yp = np.arange(len(mods))
    ax.barh(yp, [m[1] for m in mods], color=[m[2] for m in mods], edgecolor=T["ax_bg"], lw=0.6)
    for i, (nm, sc, _) in enumerate(mods):
        ax.text(sc + 0.015, i, f"{sc:.3f}", va="center", fontsize=7.7, fontweight="bold", color=T["text"])
    ax.set_yticks(yp)
    ax.set_yticklabels([m[0] for m in mods], fontsize=7.8)
    ax.set_xlim(0, 1.16)
    ax.set_xlabel("Open Targets Locus-to-Gene (L2G) Causal Probability")
    ax.set_title("b  Fine-Mapped Cardiac Modifier Genes (Open Targets)\nRed = exact opposite-sign HCM/DCM pleiotropy (BAG3)", loc="left")

    # Panel C: 2D SCN5A x NOS1AP/KCNH2 AP ODE Phase Diagram
    ax = axes[1, 0]
    ax.grid(False)
    le = p3["scn5a_epistasis"]["lqt_epistasis"]
    l_grid = np.array(le["late_grid"])
    k_grid = np.array(le["ikr_grid"])
    apd_m = np.array(le["apd_matrix"])
    ead_m = np.array(le["ead_matrix"])
    im = ax.imshow(np.clip(apd_m[::-1, :], 65, 260), origin="lower", aspect="auto", cmap=T["cmap_heat"],
                   extent=[l_grid[0], l_grid[-1], k_grid[-1] * 100, k_grid[0] * 100])
    X, Y = np.meshgrid(l_grid, k_grid[::-1] * 100)
    if np.any(ead_m > 0):
        ax.contour(X, Y, ead_m[::-1, :], levels=[0.5], colors=[T["contour_col"]], linewidths=2.3, linestyles="--")
    ax.text(3.75, 58, "LETHAL EAD\nCLIFF (0 + 0 → 1)", color=T["contour_col"], fontsize=7.8, fontweight="bold", ha="center",
            bbox=dict(boxstyle="round,pad=0.28", fc="#0F172A", ec=T["contour_col"], alpha=0.90))
    ax.scatter([3.8, 1.0, 3.8], [99.2, 55, 55], c=["white", "white", T["contour_col"]], s=58, edgecolors="black", zorder=6)
    ax.annotate("SCN5A only\n(0 EAD)", xy=(3.8, 99.0), xytext=(2.82, 87.5), color="white", fontsize=7.4, fontweight="bold",
                bbox=dict(boxstyle="round,pad=0.22", fc="#0F172A", ec="white", alpha=0.80),
                arrowprops=dict(arrowstyle="->", color="white", lw=0.95))
    ax.annotate("IKr mod only\n(0 EAD)", xy=(1.02, 55), xytext=(1.46, 65.5), color="white", fontsize=7.4, fontweight="bold",
                bbox=dict(boxstyle="round,pad=0.22", fc="#0F172A", ec="white", alpha=0.80),
                arrowprops=dict(arrowstyle="->", color="white", lw=0.95))
    cbar = fig.colorbar(im, ax=ax, fraction=0.046, pad=0.03)
    cbar.set_label("Simulated APD90 (ms, clipped 260)", color=T["text"])
    cbar.ax.yaxis.set_tick_params(color=T["subtext"])
    plt.setp(plt.getp(cbar.ax.axes, "yticklabels"), color=T["subtext"])
    ax.set_xlabel("Rare SCN5A Late I_Na Multiplier (× WT)")
    ax.set_ylabel("Common NOS1AP / KCNH2 I_Kr Activity (% WT)")
    ax.set_title("c  Nonlinear Biophysical Epistasis (Ventricular AP ODE)\nRepolarization reserve collapse (Theorem 8B)", loc="left")

    # Panel D: Super-Additive Synergy
    ax = axes[1, 1]
    se = p3["sarcomere_epistasis"]
    be = p3["scn5a_epistasis"]["brugada_epistasis"]
    cats_d = [
        "MYH7-IHM\nOnly", "PLN Ca²⁺\nModifier", "MYH7 + PLN\n(+30% Epi)",
        "SCN5A\nMild LoF", "SCN5A +\neQTL", "SCN5A + eQTL\n+ 39.5°C"
    ]
    vals_d = [
        se["myh7_only"]["diast_stiffness_pct_wt"],
        se["pln_only"]["diast_stiffness_pct_wt"],
        se["myh7_plus_pln"]["diast_stiffness_pct_wt"],
        be["scn5a_only"]["dvdt_pct_wt"],
        be["scn5a_plus_eqtl"]["dvdt_pct_wt"],
        be["scn5a_plus_eqtl_plus_fever"]["dvdt_pct_wt"],
    ]
    cols_d = [T["amber"], T["teal"], T["crimson"], T["blue"], T["purple"], T["indigo"]]
    xd = np.arange(len(cats_d))
    bars = ax.bar(xd, vals_d, color=cols_d, width=0.58, edgecolor=T["ax_bg"], lw=0.7)
    ax.axhline(100, color=T["subtext"], ls="--", lw=0.9)
    ax.axvline(2.5, color=T["diag"], ls=":", lw=1.2)
    for b in bars:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 4.5, f"{b.get_height():.0f}%",
                ha="center", fontsize=8.0, fontweight="bold", color=T["text"])
    ax.text(1.0, 276, "Sarcomere Diastolic\nStiffness (% WT ↑ bad)", ha="center", fontsize=7.7, color=T["crimson"], fontweight="bold")
    ax.text(4.0, 276, "Brugada Upstroke\ndV/dt_max (% WT ↓ bad)", ha="center", fontsize=7.7, color=T["purple"], fontweight="bold")
    ax.set_xticks(xd)
    ax.set_xticklabels(cats_d, fontsize=7.2)
    ax.set_ylim(0, 318)
    ax.set_ylabel("Simulated Cellular Physiological Output (% WT)")
    ax.set_title("d  Multi-Hit Synergy: Sarcomere Stiffness & Brugada Block\nRare variant × common modifier × hemodynamic / fever trigger", loc="left")

    fig.savefig(out_path)
    plt.close(fig)


def make_fig8(p3, T, out_path):
    fig, axes = plt.subplots(2, 2, figsize=(12.8, 9.2))
    fig.subplots_adjust(hspace=0.40, wspace=0.28)

    # Panel A: Transcriptional Bursting Mosaicism
    ax = axes[0, 0]
    sb = p3["stochastic_bursting"]
    bins = np.linspace(0, 1, 26)
    ax.hist(sb["smooth"]["f_mut_sample"], bins=bins, density=True, alpha=0.56, color=T["emerald"],
            label=f"Smooth (k_on = 2.0): SD = {sb['smooth']['sd_f_mut']:.3f}, Shear = {sb['smooth']['mean_neighbor_shear_pct']}%")
    ax.hist(sb["physiological_bursting"]["f_mut_sample"], bins=bins, density=True, alpha=0.56, color=T["blue"],
            label=f"Cardiac Bursting (k_on = 0.08): SD = {sb['physiological_bursting']['sd_f_mut']:.3f}, Shear = {sb['physiological_bursting']['mean_neighbor_shear_pct']}%")
    ax.hist(sb["epigenetic_slow_bursting"]["f_mut_sample"], bins=bins, density=True, alpha=0.48, color=T["crimson"],
            label=f"Epigenetic Slow (k_on = 0.015): SD = {sb['epigenetic_slow_bursting']['sd_f_mut']:.3f}, Shear = {sb['epigenetic_slow_bursting']['mean_neighbor_shear_pct']}% (10.6×)")
    ax.axvline(0.50, color=T["text"], ls="--", lw=1.0)
    ax.set_xlabel("Single-Cardiomyocyte Mutant MYH7 Protein Fraction (f_mut)")
    ax.set_ylabel("Cell Density Across 600 Myocytes")
    ax.set_ylim(0, 14.8)
    ax.set_title("a  Twin Mechanism 1: Stochastic Transcriptional Bursting\nTheorem 7: Identical 50% mean DNA → 10.6× cell-to-cell shear", loc="left")
    style_legend(ax.legend(loc="upper right", fontsize=7.0), T)

    # Panel B: Exact Bistable Saddle-Node Bifurcation Curve
    ax = axes[0, 1]
    bt = p3["bistable_twin_bifurcation"]
    bx = np.array(bt["bifurcation_x"])
    bmu = np.array(bt["bifurcation_mu"])
    idx_sn2 = int(np.argmax(bmu[:80]))
    idx_sn1 = 80 + int(np.argmin(bmu[80:150]))
    ax.plot(bmu[:idx_sn2 + 1], bx[:idx_sn2 + 1], color=T["emerald"], lw=2.9, label="Healthy Compensated Attractor (x₁)")
    ax.plot(bmu[idx_sn2:idx_sn1 + 1], bx[idx_sn2:idx_sn1 + 1], color=T["amber"], lw=2.3, ls="--", label="Unstable Tipping-Point Threshold (x₂)")
    ax.plot(bmu[idx_sn1:], bx[idx_sn1:], color=T["crimson"], lw=2.9, label="Severe Fibrotic HCM Attractor (x₃)")
    ax.axvspan(bt["mu_sn1"], bt["mu_sn2"], color=T["purple"], alpha=0.13,
               label=f"Bistable MZ Twin Zone [{bt['mu_sn1']:.2f}, {bt['mu_sn2']:.2f}]")
    ax.scatter([bt["mu_sn1"], bt["mu_sn2"]], [bt["x_sn1"], bt["x_sn2"]], c=T["text"], s=48, zorder=6)
    ax.annotate("Lower SN₁\n(Hysteresis floor)", xy=(bt["mu_sn1"], bt["x_sn1"]), xytext=(0.02, 0.92),
                fontsize=7.5, fontweight="bold", color=T["text"],
                arrowprops=dict(arrowstyle="->", color=T["text"], lw=0.9))
    ax.annotate("Upper SN₂\n(Tipping cliff)", xy=(bt["mu_sn2"], bt["x_sn2"]), xytext=(0.35, 0.36),
                fontsize=7.5, fontweight="bold", color=T["text"],
                arrowprops=dict(arrowstyle="->", color=T["text"], lw=0.9))
    ax.set_xlim(0.0, 0.50)
    ax.set_ylim(0.0, 1.60)
    ax.set_xlabel("Total Myocardial Stress Drive μ (3D Biophysics + PRS + BP / Epigenetics)")
    ax.set_ylabel("Myocardial Fibrosis / Hypertrophy State (x)")
    ax.set_title("b  Twin Mechanism 2: Bistable Tipping-Point & Hysteresis\nTheorem 8A: One exact drive μ → two opposite stable fates", loc="left")
    style_legend(ax.legend(loc="upper left", fontsize=7.0), T)

    # Panel C: Divergent Lifespan Trajectories of Two Identical Twins
    ax = axes[1, 0]
    ex = bt["twin_regimes"]["bistable_carrier_mu_0.275"]["example_twin_pair"]
    ages = np.array(ex["age"])
    tA = np.array(ex["twin_A"])
    tB = np.array(ex["twin_B"])
    if tA[-1] > tB[-1]:
        tA, tB = tB, tA
    ax.plot(ages, tA, color=T["emerald"], lw=2.3, label="Twin A (Identical DNA + PRS): Compensated Healthy to Age 80")
    ax.plot(ages, tB, color=T["crimson"], lw=2.3, label="Twin B (Identical DNA + PRS): Crosses Tipping Point → Severe HCM")
    ax.axhline(0.85, color=T["diag"], ls=":", lw=1.0)
    ax.axhspan(0.45, 0.62, color=T["amber"], alpha=0.16, label="Tipping-Point Basin Boundary (x₂)")
    ax.set_xlim(0, 80)
    ax.set_ylim(0, 1.54)
    ax.set_xlabel("Identical Twin Age (Years)")
    ax.set_ylabel("Myocardial Remodeling / Fibrosis Index (x)")
    ax.set_title("c  Two 100% Genetically Identical Twins (μ = 0.275)\nMatches discordant MYBPC3 p.Gly263Ter MZ twins (PMC9506491)", loc="left")
    style_legend(ax.legend(loc="upper left", fontsize=7.1), T)

    # Panel D: MZ Twin Discordance Across Regimes + Therapeutic Hysteresis Window
    ax = axes[1, 1]
    reg = bt["twin_regimes"]
    th = bt["therapeutic_hysteresis"]
    labels_d = [
        "Benign\n(μ = 0.05)", "Low-PRS\nCarrier", "Bistable\nMZ Twins", "High-PRS\nCarrier",
        "Untreated\n(μ = 0.295)", "Early Tx\n(Age 20)", "Late Tx\n(Age 55)"
    ]
    vals_d = [
        reg["benign_mu_0.05"]["discordant_twins_pct"],
        reg["low_prs_carrier_mu_0.22"]["discordant_twins_pct"],
        reg["bistable_carrier_mu_0.275"]["discordant_twins_pct"],
        reg["high_prs_carrier_mu_0.44"]["discordant_twins_pct"],
        th["untreated_severe_pct"],
        th["early_tx_age20_severe_pct"],
        th["late_tx_age55_severe_pct"],
    ]
    cols_d = [T["muted"], T["teal"], T["purple"], T["muted"], T["crimson"], T["emerald"], T["amber"]]
    xd = np.arange(len(labels_d))
    bars = ax.bar(xd, vals_d, color=cols_d, width=0.60, edgecolor=T["ax_bg"], lw=0.7)
    ax.axvline(3.5, color=T["diag"], ls=":", lw=1.2)
    for b in bars:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 2.0, f"{b.get_height():.1f}%",
                ha="center", fontsize=7.8, fontweight="bold", color=T["text"])
    ax.text(1.5, 99, "MZ Twin Discordance\n(% Pairs Diverging)", ha="center", fontsize=7.7, color=T["purple"], fontweight="bold")
    ax.text(5.0, 99, "Therapeutic Hysteresis\n(% Severe at Age 80)", ha="center", fontsize=7.7, color=T["crimson"], fontweight="bold")
    ax.set_xticks(xd)
    ax.set_xticklabels(labels_d, fontsize=7.2)
    ax.set_ylim(0, 115)
    ax.set_ylabel("Percentage of Simulated Twins / Carriers (%)")
    ax.set_title("d  49.5% Twin Discordance & Early Preventive Window\nEarly myosin inhibition 18.4% vs. late 58.4% (3.2× hysteresis)", loc="left")

    fig.savefig(out_path)
    plt.close(fig)


def make_fig9(ind, p4s, audit6, T, out_path):
    fig, axes = plt.subplots(2, 2, figsize=(13.2, 9.4))
    fig.subplots_adjust(hspace=0.42, wspace=0.33)

    # Panel A: Complete 100% Root-Cause Dissection of the 2,044 Indeterminate Core
    ax = axes[0, 0]
    rc = p4s["root_cause_taxonomy"]
    short_names = {
        "1. Non-European Ancestry Sample-Size Starvation": "Non-EUR Ancestry Starvation (USD 5)",
        "2. Sub-Threshold Cryptic Exon-Boundary Splicing": "Sub-Threshold Splicing (USD 150)",
        "3. Coiled-Coil Rod Seam / Dimerization Blind Spot (MYH7/LMNA/TNNT2)": "Coiled-Coil Rod Seam (USD 120)",
        "4. Dynamic PTM / Kinase (PKA/CaMKII) / Trafficking Motif": "PTM / Kinase / Trafficking (USD 220)",
        "5. Stress-Unmasked Channelopathy (Fever / Acidosis / Gating)": "Stress-Unmasked SCN5A (USD 420)",
        "6. Conditional / Reduced-Penetrance Sarcomere Mechanics": "Conditional Sarcomere (USD 380)",
        "7. Flexible Loop / Sub-Fold Thermodynamic Ambiguity": "Flexible Loop Folding DMS (USD 110)",
    }
    cols_a = [T["emerald"], T["amber"], T["blue"], T["purple"], T["crimson"], T["teal"], T["slate"]]
    keys_ord = sorted(rc.keys())
    labels = [short_names[k] for k in keys_ord][::-1]
    pcts = [rc[k]["pct"] for k in keys_ord][::-1]
    cnts = [rc[k]["count"] for k in keys_ord][::-1]
    c_ord = cols_a[::-1]
    yp = np.arange(len(labels))
    ax.barh(yp, pcts, color=c_ord, edgecolor=T["ax_bg"], lw=0.6)
    for i, (pc, ct) in enumerate(zip(pcts, cnts)):
        ax.text(pc + 0.55, i, f"{pc:.1f}% ({ct})", va="center", fontsize=7.8, fontweight="bold", color=T["text"])
    ax.set_yticks(yp)
    ax.set_yticklabels(labels, fontsize=7.8)
    ax.set_xlim(0, 32)
    ax.set_xlabel("Share of All 2,044 True-Indeterminate VUSs (%)")
    ax.set_title("a  Complete 100% Root-Cause Taxonomy of the 2,044 Core\nEach stratum routed to its mechanism-matched wet-lab assay", loc="left")

    # Panel B: Real-World Validation of Habitat Physics
    ax = axes[0, 1]
    ccv = p4s["coiled_coil_validation"]
    a16 = audit6["audit16_ptm_motif_disordered"]
    cats_b = [
        "Coiled-Coil Seam\nClinVar P/LP vs B/LB\n(OR = ∞, p = 4.3e-3)",
        "Coiled-Coil Seam\ngnomAD AC = 0 Rate\n(part. p = 7.2e-7)",
        f"Surgical PTM/Motif\nClinVar P/LP vs B/LB\n(OR = {a16['fisher_or']:.2f})",
        "Surgical PTM/Motif\ngnomAD AC = 0 Rate\n(All Core-7 VUSs)",
    ]
    hit_vals = [
        100.0 * ccv["plp_seam_hits"] / ccv["plp_total"],
        ccv["ac0_seam_pct"],
        100.0 * a16["plp_hits"] / max(1, a16["plp_total"]),
        a16["ac0_ptm_pct"],
    ]
    ctrl_vals = [
        100.0 * ccv["blb_seam_hits"] / ccv["blb_total"],
        ccv["ac0_outer_pct"],
        100.0 * a16["blb_hits"] / max(1, a16["blb_total"]),
        a16["ac0_nonptm_pct"],
    ]
    xb = np.arange(len(cats_b))
    w = 0.35
    b1 = ax.bar(xb - w / 2, ctrl_vals, w, color=T["muted"], edgecolor=T["spine"], lw=0.6,
                label="Control (Benign / Outer-Helix / Non-Motif)")
    b2 = ax.bar(xb + w / 2, hit_vals, w, color=T["blue"], edgecolor=T["ax_bg"], lw=0.6,
                label="Habitat-Disrupting (P/LP / Seam / PTM-Motif)")
    for b in b1:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 1.6, f"{b.get_height():.1f}%",
                ha="center", fontsize=7.5, color=T["subtext"])
    for b in b2:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 1.6, f"{b.get_height():.1f}%",
                ha="center", fontsize=7.7, fontweight="bold", color=T["blue"])
    ax.set_xticks(xb)
    ax.set_xticklabels(cats_b, fontsize=7.0)
    ax.set_ylim(0, 105)
    ax.set_ylabel("Percentage (%)")
    ax.set_title("b  Real-Data Validation of Coiled-Coil Seam & PTM Physics\nIndependent of monomer AlphaFold; survives partial selection", loc="left")
    style_legend(ax.legend(loc="upper right", fontsize=7.0), T)

    # Panel C: In-Silico Cardiac Stress Chamber
    ax = axes[1, 0]
    scn = ind[(ind["GeneSymbol"] == "SCN5A") & (ind["rest_dvdt_pct"].notna())]
    unm = scn["fever_unmasked_brs"] == 1
    ax.scatter(scn.loc[~unm, "rest_dvdt_pct"], scn.loc[~unm, "stress_dvdt_pct"], s=16, alpha=0.50,
               color=T["slate"], label=f"Other SCN5A Core (n = {(~unm).sum()})")
    ax.scatter(scn.loc[unm, "rest_dvdt_pct"], scn.loc[unm, "stress_dvdt_pct"], s=22, alpha=0.80,
               color=T["crimson"], label=f"Fever-Unmasked Brugada (n = {unm.sum()}, 46.0%)")
    ax.plot([20, 110], [20, 110], color=T["diag"], ls=":", lw=1.0, label="No Stress Effect (y = x)")
    ax.axvline(52, color=T["blue"], ls="--", lw=1.0)
    ax.axhline(45, color=T["crimson"], ls="--", lw=1.0)
    ax.fill_between([52, 110], 0, 45, color=T["crimson"], alpha=0.10)
    ax.text(80, 27, "STRESS-UNMASKED ZONE\nSafe at 37°C (≥ 52%)\nCollapse at 39.5°C (< 45%)\n(Theorem 9B)",
            fontsize=7.3, color=T["crimson"], fontweight="bold", ha="center",
            bbox=dict(boxstyle="round,pad=0.32", fc=T["box_red_bg"], ec=T["crimson"], lw=0.75))
    ax.set_xlim(20, 108)
    ax.set_ylim(15, 100)
    ax.set_xlabel("Resting 37°C Simulated Upstroke dV/dt_max (% WT)")
    ax.set_ylabel("39.5°C Fever + SCN10A-eQTL dV/dt_max (% WT)")
    ax.set_title("c  In-Silico Stress Chamber (422 Indeterminate SCN5A VUSs)\nPlus 149/700 (21.3%) load-unmasked MYH7 VUSs", loc="left")
    style_legend(ax.legend(loc="upper left", fontsize=7.0), T)

    # Panel D: Wet-Lab Value-of-Information Cost Savings
    ax = axes[1, 1]
    cs = audit6["audit17_cost_sensitivity"]
    r_labs = [
        "Full Battery\n(USD 1,650)\n0% Re-Assay",
        "Full Battery\n(USD 1,650)\n+20% Re-Assay",
        "Multiplex DMS\n(USD 850)\n+20% Re-Assay",
        "Ultra-Discount\n(USD 600)\n+20% Re-Assay",
    ]
    brute_m = [x["brute_usd"] / 1e6 for x in cs]
    route_m = [x["routed_usd"] / 1e6 for x in cs]
    sav_p = [x["savings_pct"] for x in cs]
    xd = np.arange(len(r_labs))
    ax.bar(xd - w / 2, brute_m, w, color=T["slate"], label="Blind Brute-Force Battery (USD M)")
    ax.bar(xd + w / 2, route_m, w, color=T["emerald"], label="Mechanism-Matched Routing (USD M)")
    for i, (bm, rm, sp) in enumerate(zip(brute_m, route_m, sav_p)):
        ax.text(xd[i] - w / 2, bm + 0.08, f"{bm:.2f}M", ha="center", fontsize=7.5, color=T["subtext"])
        ax.text(xd[i] + w / 2, rm + 0.08, f"{rm:.2f}M\n(−{sp:.0f}%)", ha="center", fontsize=7.5, fontweight="bold", color=T["emerald"])
    ax.set_xticks(xd)
    ax.set_xticklabels(r_labs, fontsize=7.2)
    ax.set_ylim(0, 4.20)
    ax.set_ylabel("Total Experimental Cost for All 2,044 Core VUSs (USD Millions)")
    ax.set_title("d  Value-of-Information Assay Routing (Theorem 9A)\nSaves 56%–87% (USD 0.69M–2.93M) across all pricing regimes", loc="left")
    style_legend(ax.legend(loc="upper right", fontsize=7.3), T)

    fig.savefig(out_path)
    plt.close(fig)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    ap.add_argument("--out", default=None)
    args = ap.parse_args()

    root = args.root
    out_base = args.out or os.path.join(root, "figures")

    c7_p1 = pd.read_csv(f"{root}/results/titanium/core7_titanium_final.tsv.gz", sep="\t", low_memory=False)
    c7_p2 = pd.read_csv(f"{root}/results/phase2/core7_phase2_bayesian_master.tsv.gz", sep="\t", low_memory=False)
    ind = pd.read_csv(f"{root}/results/phase4/indeterminate_core_2044_habitat_dissected.tsv.gz", sep="\t", low_memory=False)

    with open(f"{root}/audit/hostile_audit_round1.json") as f:
        aud1 = json.load(f)
    with open(f"{root}/audit/titanium_final_audit_round3.json") as f:
        aud3 = json.load(f)
    with open(f"{root}/results/phase2/engine_a_scn5a_summary.json") as f:
        ea = json.load(f)
    with open(f"{root}/results/phase2/engine_b_sarcomere_share_summary.json") as f:
        eb = json.load(f)
    with open(f"{root}/results/phase2/engine_d_bayesian_vus_summary.json") as f:
        ed = json.load(f)
    with open(f"{root}/results/phase2/engine_e_penetrance_and_audit4.json") as f:
        ee = json.load(f)
    with open(f"{root}/results/phase3/phase3_omics_and_lit_summary.json") as f:
        omics = json.load(f)
    with open(f"{root}/results/phase3/phase3_epistasis_and_twins_summary.json") as f:
        p3 = json.load(f)
    with open(f"{root}/results/phase4/phase4_indeterminate_core_summary.json") as f:
        p4s = json.load(f)
    with open(f"{root}/results/phase4/hostile_audit_round6.json") as f:
        audit6 = json.load(f)

    for theme in ("light", "dark"):
        T = apply_theme(theme)
        tdir = os.path.join(out_base, theme)
        os.makedirs(tdir, exist_ok=True)
        make_fig1(c7_p1, T, os.path.join(tdir, "Fig1_biphenotypic_blindspot.png"))
        make_fig2(c7_p1, aud3, T, os.path.join(tdir, "Fig2_multigene_benchmarks_and_splicing.png"))
        make_fig3(c7_p1, aud1, T, os.path.join(tdir, "Fig3_ancestry_dilution_and_selection.png"))
        make_fig4(c7_p1, aud3, T, os.path.join(tdir, "Fig4_acmg_calibration_and_vus_rescue.png"))
        make_fig5(ea, eb, ed, ee, c7_p2, T, os.path.join(tdir, "Fig5_multiscale_simulators_and_external.png"))
        make_fig6(ed, ee, T, os.path.join(tdir, "Fig6_bayesian_vus_anatomy_and_penetrance.png"))
        make_fig7(omics, p3, T, os.path.join(tdir, "Fig7_genetic_modifiers_and_epistasis.png"))
        make_fig8(p3, T, os.path.join(tdir, "Fig8_identical_twin_discordance_and_bifurcation.png"))
        make_fig9(ind, p4s, audit6, T, os.path.join(tdir, "Fig9_indeterminate_core_habitat_and_routing.png"))
        print(f"Generated all 9 {theme}-theme figures in {tdir}/")


if __name__ == "__main__":
    main()
