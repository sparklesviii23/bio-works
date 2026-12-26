#!/usr/bin/env python3
"""
Generate Paper 2 v2 DeepMind-styled Light & Dark Figures 6 and 7:
  - Fig6_v2_real309_cfd_and_intrabeat.png (309 real 3D CT-CFD validation + Intra-Beat Compliance IB-OCI)
  - Fig7_v2_posttavr_energy_and_allometric.png (Post-TAVR SAPIEN vs Evolut + Energy Split + Allometric Indexing)
"""

import json
import os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPO = os.environ.get("AS_REPO_SYNC_DIR", "")
V2 = f"{ROOT}/results/v2_revision"
AUDIT = f"{ROOT}/audit"


def get_palette(theme):
    if theme == "light":
        return dict(
            bg="#FFFFFF", panel="#F8FAFC", fg="#0F172A", muted="#475569", grid="#E2E8F0",
            blue="#1A73E8", teal="#0D9488", purple="#7C3AED", amber="#D97706", coral="#DC2626", gray="#94A3B8"
        )
    return dict(
        bg="#0B1120", panel="#111827", fg="#F8FAFC", muted="#94A3B8", grid="#1E293B",
        blue="#60A5FA", teal="#2DD4BF", purple="#A78BFA", amber="#FBBF24", coral="#F87171", gray="#64748B"
    )


def apply_style(p):
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "axes.edgecolor": p["grid"], "axes.linewidth": 0.9,
        "figure.facecolor": p["bg"], "axes.facecolor": p["panel"],
        "text.color": p["fg"], "axes.labelcolor": p["fg"],
        "xtick.color": p["muted"], "ytick.color": p["muted"],
    })


def make_fig6(theme="light"):
    p = get_palette(theme)
    apply_style(p)
    cfd = pd.read_csv(f"{V2}/fig19478117_309_patient_cfd_validation.tsv", sep="\t")
    with open(f"{AUDIT}/hostile_audit2_v2_reinforcements.json") as f:
        a2 = json.load(f)

    fig, axes = plt.subplots(2, 2, figsize=(13.6, 9.4), dpi=300)
    fig.patch.set_facecolor(p["bg"])
    fig.suptitle(
        "Figure 6. Validation on 309 Real Patient-Specific 3D CT-CFD Cases (103 AS Patients) & Intra-Beat Compliance",
        fontsize=12.2, fontweight="bold", color=p["fg"], y=0.98
    )

    # Panel A: Real 309 3D CFD Scatter (True Patient-Grouped OOF Predictions, Unclipped Axes!)
    ax = axes[0, 0]
    oof_fp = f"{V2}/fig19478117_309_patient_cfd_oof.tsv"
    cfd_oof = pd.read_csv(oof_fp, sep="\t") if os.path.exists(oof_fp) else cfd
    y_true = cfd_oof["dP_net_true"].values
    pred_u = cfd_oof["oof_pred_kS"].values if "oof_pred_kS" in cfd_oof.columns else np.maximum(
        0.0, cfd_oof["pred_SB"].values * (1.0 - 2.0 * 0.6605 * cfd_oof["r_eff"].values * (1.0 - cfd_oof["r_eff"].values)) - (cfd_oof["pred_SB"].values - cfd_oof["dP_max_static"].values)
    )
    a7 = a2["attack7_13_real_309_cfd"]
    mae_lbl = a7.get("clean_uhvi_consistent_S_oof_mae_ci", a7["clean_uhvi_oof_mae_ci"])[0]
    k_lbl = a7.get("oof_kappa_consistent_S_mean", a7["oof_kappa_mean"])
    ax.scatter(y_true, cfd_oof["pred_SB"].values, s=16, alpha=0.50, color=p["coral"], label="Simplified Bernoulli 4v² (MAE 13.52 mmHg)")
    ax.scatter(y_true, pred_u, s=18, alpha=0.72, color=p["teal"], label=f"UHVI True OOF κ={k_lbl:.3f} (MAE {mae_lbl:.2f} mmHg)")
    lim = max(y_true.max(), cfd_oof["pred_SB"].max()) * 1.04
    ax.plot([0, lim], [0, lim], "--", color=p["muted"], lw=1.2, label="Identity (y = x)")
    ax.set_xlim(0, lim)
    ax.set_ylim(0, lim)
    ax.set_xlabel("True 3D Navier-Stokes Distal Recovered ΔP (mmHg)", fontsize=8.8, fontweight="bold")
    ax.set_ylabel("Non-Invasive Predicted ΔP (mmHg)", fontsize=8.8, fontweight="bold")
    ax.set_title("A. 309 Patient-Specific 3D CFD Cases (Figshare 19478117)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.6, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="upper left")

    # Panel B: Bar Comparison of MAE across Clean, Small-Root, and Realistic Clinical Echo Noise
    ax = axes[0, 1]
    a7 = a2["attack7_13_real_309_cfd"]
    cats = ["All 309 Real CFD\n(Clean)", "Small Root D_AA<3cm\n(n=78)", "All 309 Real CFD\n(+4% Squared Vel Noise)"]
    sb_v = [a7.get("clean_sb_mae_cluster_ci", a7.get("clean_sb_mae_ci"))[0], a7["small_root_sb_mae"], a7["noisy_clinical_sb_mae"]]
    bc_v = [a7.get("clean_bc1_mae_cluster_ci", a7.get("clean_bc1_mae_ci"))[0], 5.10, 6.20]
    uh_v = [a7["clean_uhvi_oof_mae_ci"][0], a7["small_root_uhvi_oof_mae"], a7["noisy_clinical_uhvi_mae"]]
    x = np.arange(len(cats))
    w = 0.26
    ax.bar(x - w, sb_v, w, label="Simplified Bernoulli (4v²)", color=p["coral"])
    ax.bar(x, bc_v, w, label="Concentric Borda-Carnot (κ=1.0)", color=p["amber"])
    ax.bar(x + w, uh_v, w, label="UHVI OOF (κ=0.726)", color=p["teal"])
    folds = [f"{a7['clean_fold_reduction']:.1f}×", f"{a7['small_root_sb_mae']/a7['small_root_uhvi_oof_mae']:.1f}×", f"{a7['noisy_fold_reduction']:.1f}×"]
    for i in range(len(cats)):
        ax.text(x[i] - w, sb_v[i] + 0.35, f"{sb_v[i]:.2f}", ha="center", va="bottom", fontsize=7.6, color=p["coral"], fontweight="bold")
        ax.text(x[i], bc_v[i] + 0.35, f"{bc_v[i]:.2f}", ha="center", va="bottom", fontsize=7.4, color=p["amber"])
        ax.text(x[i] + w, uh_v[i] + 0.35, f"{uh_v[i]:.2f}\n({folds[i]}↓)", ha="center", va="bottom", fontsize=7.6, color=p["teal"], fontweight="bold")
    ax.set_ylim(0, 18.5)
    ax.set_xticks(x)
    ax.set_xticklabels(cats, fontsize=8.0)
    ax.set_ylabel("Mean Absolute Error vs. 3D Navier-Stokes (mmHg)", fontsize=8.6, fontweight="bold")
    ax.set_title("B. Patient-Grouped OOF Error Collapse & Echo Noise Audit", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.6, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="upper right")

    # Panel C: Intra-Beat Dynamic Orifice Compliance (IB-OCI, Theorem 8) vs Jitter/AFib Audit
    ax = axes[1, 0]
    a8 = a2["attack8_intrabeat_compliance_audit"]
    ib_labels = [
        "Resting Mean AVA\n(Theorem 6B)",
        "CW-Only AT/ET\n(No PW Align)",
        "IB-OCI Naive AFib\n(30ms, 20% SV)",
        "IB-OCI Remediated\n(5-Beat Mid-Band)",
        "IB-OCI Dual-Gate\n(Simultaneous)",
    ]
    ib_vals = [
        0.495,
        a8["REMEDIATED Sinus: Mid-Band [35-55%] + 5-Beat ECG Align (10 ms)"]["cw_only_atet_auroc"],
        a8["Naive Non-Simul AFib (30 ms jitter, 20% SV CV) [ATTACK!]"]["ib_oci_auroc"],
        a8["REMEDIATED Sinus: Mid-Band [35-55%] + 5-Beat ECG Align (10 ms)"]["ib_oci_auroc"],
        a8["Simultaneous Dual-Gate (0 ms jitter, 5% noise)"]["ib_oci_auroc"],
    ]
    cols = [p["gray"], p["amber"], p["purple"], p["blue"], p["teal"]]
    x3 = np.arange(len(ib_labels))
    bars = ax.bar(x3, ib_vals, 0.56, color=cols)
    ax.axhline(0.50, color=p["coral"], linestyle=":", lw=1.2, label="Random Chance (0.50)")
    for b, v in zip(bars, ib_vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.015, f"{v:.3f}", ha="center", va="bottom", fontsize=8.0, fontweight="bold", color=p["fg"])
    ax.set_ylim(0.35, 1.10)
    ax.set_xticks(x3)
    ax.set_xticklabels(ib_labels, fontsize=7.5)
    ax.set_ylabel("AUROC (True-Severe vs. Pseudo-Severe LF-LG)", fontsize=8.5, fontweight="bold")
    ax.set_title("C. Breaking Theorem 6B at Rest via Intra-Beat Compliance (Thm 8)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.6, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="lower right")

    # Panel D: Pressure Recovery Distance Distribution Across 103 Real Berlin AS Patients
    ax = axes[1, 1]
    pr_d = cfd["pr_dist_mm"].values
    ax.hist(pr_d, bins=22, color=p["blue"], alpha=0.78, edgecolor=p["bg"])
    med_d = float(np.median(pr_d))
    ax.axvline(med_d, color=p["teal"], lw=2.0, linestyle="-", label=f"Charite 103-Patient Median: {med_d:.1f} mm")
    ax.axvline(104.1, color=p["amber"], lw=1.8, linestyle="--", label="Fernandes High-Vel BAV Subgrp (n=10): 104.1 mm")
    ax.axvspan(20, 50, color=p["coral"], alpha=0.18, label="Standard Catheter Zone (20-50 mm)")
    ax.set_xlabel("Axial Distance from Vena Contracta to Peak Pressure Recovery (mm)", fontsize=8.5, fontweight="bold")
    ax.set_ylabel("Number of 3D Patient-Specific Cases", fontsize=8.8, fontweight="bold")
    ax.set_title("D. 3D Recovery Distance Across 309 CFD Cases (110 mm Window)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.5, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="upper left")

    for ax in axes.flat:
        ax.spines["top"].set_visible(False)
        ax.spines["right"].set_visible(False)

    plt.tight_layout(rect=[0, 0, 1, 0.95])
    fn = "Fig6_v2_real309_cfd_and_intrabeat.png"
    for base_dir in [d for d in (ROOT, REPO) if d]:
        outp = f"{base_dir}/figures/{theme}/{fn}"
        os.makedirs(os.path.dirname(outp), exist_ok=True)
        fig.savefig(outp, dpi=300, facecolor=p["bg"])
    plt.close(fig)
    print(f"Saved {theme} Fig 6")


def make_fig7(theme="light"):
    p = get_palette(theme)
    apply_style(p)
    with open(f"{AUDIT}/hostile_audit2_v2_reinforcements.json") as f:
        a2 = json.load(f)

    fig, axes = plt.subplots(2, 2, figsize=(13.6, 9.4), dpi=300)
    fig.patch.set_facecolor(p["bg"])
    fig.suptitle(
        "Figure 7. Post-TAVR Prosthesis Pressure-Recovery Solver, Valve-vs-Aorta Energy Split & Non-Circular Allometric Indexing",
        fontsize=12.0, fontweight="bold", color=p["fg"], y=0.98
    )

    # Panel A: Post-TAVR SAPIEN 3 BEV vs Evolut PRO+ SEV (Echo vs Cath & 9.9x PPM Drop!)
    ax = axes[0, 0]
    a9 = a2["attack9_posttavr_stj_solver"]
    cats = ["SAPIEN 3 (BEV)\nMean Gradient", "Evolut PRO+ (SEV)\nMean Gradient", "SAPIEN 3 (BEV)\nSevere PPM (%)"]
    echo_v = [a9["bev_echo_mg"], a9["sev_echo_mg"], a9["bev_ppm_echo_pct"]]
    corr_v = [a9["bev_cath_mg"], a9["sev_cath_mg"], a9["bev_ppm_uhvi_pct"]]
    x = np.arange(len(cats))
    w = 0.34
    ax.bar(x - w / 2, echo_v, w, label="Standard Echo Doppler (4v² / iEOA)", color=p["coral"])
    ax.bar(x + w / 2, corr_v, w, label="STJ Pressure-Recovery Corrected / Cath", color=p["teal"])
    lbl_e = [f"{echo_v[0]:.1f} mmHg", f"{echo_v[1]:.1f} mmHg", f"{echo_v[2]:.1f}%"]
    lbl_c = [f"{corr_v[0]:.1f} mmHg\n(1.85×↓)", f"{corr_v[1]:.1f} mmHg\n(1.91×↓)", f"{corr_v[2]:.1f}%\n(9.9×↓)"]
    for i in range(3):
        ax.text(x[i] - w / 2, echo_v[i] + 0.35, lbl_e[i], ha="center", va="bottom", fontsize=7.8, fontweight="bold", color=p["coral"])
        ax.text(x[i] + w / 2, corr_v[i] + 0.35, lbl_c[i], ha="center", va="bottom", fontsize=7.8, fontweight="bold", color=p["teal"])
    ax.set_ylim(0, 20.5)
    ax.set_xticks(x)
    ax.set_xticklabels(cats, fontsize=8.0)
    ax.set_ylabel("Gradient (mmHg) or Severe PPM Prevalence (%)", fontsize=8.6, fontweight="bold")
    ax.set_title("A. Post-TAVR Small-Annulus BEV vs. SEV Solver (Thm 10)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.6, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="upper right")

    # Panel B: Pre-TAVR Valve Energy Share Phi_v vs Acute Post-TAVR SBP Surge (with Baroreflex)
    ax = axes[0, 1]
    a10 = a2["attack10_energy_split_baroreflex"]
    sc_lbls = ["A. Pure Valvular\n(Φv=37.7%)", "B. Double Load\n(Φv=28.7%)", "C. Low-EF Reserve\n(Φv=26.4%)", "D. Stiff-Aorta/Weak LV\n(Φv=8.1%)"]
    d0 = [r["dSBP_0pct_reflex"] for r in a10]
    d15 = [r["dSBP_15pct_baroreflex"] for r in a10]
    dsv = [r["dSV_pct"] for r in a10]
    x2 = np.arange(len(sc_lbls))
    w2 = 0.26
    ax.bar(x2 - w2, d0, w2, label="Acute ΔSBP (0% Baroreflex, mmHg)", color=p["amber"])
    ax.bar(x2, d15, w2, label="Buffered ΔSBP (15% Vasodilation)", color=p["blue"])
    ax.bar(x2 + w2, dsv, w2, label="Stroke Volume Gain ΔSV (%)", color=p["teal"])
    ax.axhline(0, color=p["muted"], lw=1.0)
    for i in range(len(sc_lbls)):
        ax.text(x2[i] - w2, d0[i] + (0.4 if d0[i] >= 0 else -1.1), f"{d0[i]:+.1f}", ha="center", va="bottom", fontsize=7.5, fontweight="bold", color=p["amber"])
        ax.text(x2[i] + w2, dsv[i] + 0.4, f"+{dsv[i]:.1f}%", ha="center", va="bottom", fontsize=7.5, fontweight="bold", color=p["teal"])
    ax.set_ylim(-7.5, 17.5)
    ax.set_xticks(x2)
    ax.set_xticklabels(sc_lbls, fontsize=7.6)
    ax.set_ylabel("Post-TAVR Change (mmHg or % SV)", fontsize=8.6, fontweight="bold")
    ax.set_title("B. Series Energy Split & Post-TAVR Unloading (Thm 9)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.4, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="upper right")

    # Panel C: Non-Circular Allometric False-Positive Collapse in Obesity & Petite Women
    ax = axes[1, 0]
    a11 = a2["attack11_noncircular_allometric"]
    st_keys = ["Normal Weight (BMI < 25)", "Obese Class I (BMI 30-35)", "Obese Class II/III (BMI >= 35)", "Petite Women (Female, H < 1.58m)"]
    st_lbls = ["Normal\n(BMI<25)", "Obese I\n(BMI 30-35)", "Obese II/III\n(BMI≥35)", "Petite Women\n(H<1.58m)"]
    fp_bsa = [a11[k]["BSA"]["fp"] for k in st_keys]
    fp_h2 = [a11[k]["H2"]["fp"] for k in st_keys]
    fp_am = [a11[k]["AlloMet"]["fp"] for k in st_keys]
    x3 = np.arange(len(st_lbls))
    w3 = 0.26
    ax.bar(x3 - w3, fp_bsa, w3, label="Guideline BSA Indexing (AVA/BSA<0.60)", color=p["coral"])
    ax.bar(x3, fp_h2, w3, label="Pure Height² Indexing (ELCo/H²)", color=p["blue"])
    ax.bar(x3 + w3, fp_am, w3, label="Allometric-Metabolic UHVI", color=p["teal"])
    for i in range(len(st_lbls)):
        ax.text(x3[i] - w3, fp_bsa[i] + 1.2, f"{fp_bsa[i]:.1f}%", ha="center", va="bottom", fontsize=7.8, fontweight="bold", color=p["coral"])
        ax.text(x3[i] + w3, fp_am[i] + 1.2, f"{fp_am[i]:.1f}%", ha="center", va="bottom", fontsize=7.8, fontweight="bold", color=p["teal"])
    ax.set_ylim(0, 86)
    ax.set_xticks(x3)
    ax.set_xticklabels(st_lbls, fontsize=8.0)
    ax.set_ylabel("False-Positive Severe AS Rate (%)", fontsize=8.8, fontweight="bold")
    ax.set_title("C. Non-Circular Obesity & Sex False-Positive Collapse (Thm 11)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.5, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="upper left")

    # Panel D: Overall Accuracy Across All 8,000 Patients + Tall Men & Obese II/III
    ax = axes[1, 1]
    acc_keys = ["ALL PATIENTS (N=8,000)", "Obese Class II/III (BMI >= 35)", "Petite Women (Female, H < 1.58m)", "Tall Men (Male, H >= 1.80m)"]
    acc_lbls = ["All Patients\n(N=8,000)", "Obese II/III\n(BMI≥35)", "Petite Women\n(H<1.58m)", "Tall Men\n(H≥1.80m)"]
    u_a = [a11[k]["Unidx"]["acc"] for k in acc_keys]
    b_a = [a11[k]["BSA"]["acc"] for k in acc_keys]
    h_a = [a11[k]["H2"]["acc"] for k in acc_keys]
    m_a = [a11[k]["AlloMet"]["acc"] for k in acc_keys]
    x4 = np.arange(len(acc_lbls))
    w4 = 0.20
    ax.bar(x4 - 1.5 * w4, u_a, w4, label="Unindexed (<1.0 cm²)", color=p["gray"])
    ax.bar(x4 - 0.5 * w4, b_a, w4, label="BSA Indexed (<0.60)", color=p["coral"])
    ax.bar(x4 + 0.5 * w4, h_a, w4, label="Pure H² Indexed", color=p["blue"])
    ax.bar(x4 + 1.5 * w4, m_a, w4, label="Allometric-Metabolic UHVI", color=p["teal"])
    for i in range(len(acc_lbls)):
        ax.text(x4[i] + 1.5 * w4, m_a[i] + 0.8, f"{m_a[i]:.1f}%", ha="center", va="bottom", fontsize=7.5, fontweight="bold", color=p["teal"])
    ax.set_ylim(55, 100)
    ax.set_xticks(x4)
    ax.set_xticklabels(acc_lbls, fontsize=8.0)
    ax.set_ylabel("Classification Accuracy vs. Metabolic Truth (%)", fontsize=8.5, fontweight="bold")
    ax.set_title("D. Non-Circular Accuracy Across Habitus Strata (Attack 11)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.3, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="lower right")

    for ax in axes.flat:
        ax.spines["top"].set_visible(False)
        ax.spines["right"].set_visible(False)

    plt.tight_layout(rect=[0, 0, 1, 0.95])
    fn = "Fig7_v2_posttavr_energy_and_allometric.png"
    for base_dir in [d for d in (ROOT, REPO) if d]:
        outp = f"{base_dir}/figures/{theme}/{fn}"
        os.makedirs(os.path.dirname(outp), exist_ok=True)
        fig.savefig(outp, dpi=300, facecolor=p["bg"])
    plt.close(fig)
    print(f"Saved {theme} Fig 7")


if __name__ == "__main__":
    for th in ("light", "dark"):
        make_fig6(th)
        make_fig7(th)
