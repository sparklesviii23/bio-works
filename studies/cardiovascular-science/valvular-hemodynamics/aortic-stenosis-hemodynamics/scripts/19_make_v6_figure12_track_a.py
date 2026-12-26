#!/usr/bin/env python3
"""
Generate DeepMind Light & Dark Figure 12:
Track A Complete Solutions — Dual-Valve Severe AS + MR Virtual TAVR Lab (Theorem 17)
and 3-Leaflet Independent FSI Post-TAVR HALT Early Detection (Theorem 18, Attacks #25-#28).
"""

import os
import json
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = "/Users/vii/Documents/papers/project 1/aortic-stenosis-hemodynamics"
REPO = "/Users/vii/Projects/bio/bio-works/studies/cardiovascular-science/valvular-hemodynamics/aortic-stenosis-hemodynamics"
V6_DIR = os.path.join(ROOT, "results", "v6_track_a")


def make_fig12(theme="light"):
    with open(os.path.join(V6_DIR, "track_a_dual_valve_and_halt_summary.json")) as f:
        d = json.load(f)
    a1 = d["track_a1_dual_valve_as_mr"]
    a2 = d["track_a2_3leaflet_posttavr_halt"]

    if theme == "dark":
        bg, panel_bg, fg, muted, grid = "#0d1117", "#161b22", "#e6edf3", "#8b949e", "#30363d"
        c_teal, c_blue, c_orange, c_red, c_purple = "#2dd4bf", "#58a6ff", "#f0883e", "#f85149", "#bc8cff"
    else:
        bg, panel_bg, fg, muted, grid = "#ffffff", "#f8fafc", "#0f172a", "#475569", "#e2e8f0"
        c_teal, c_blue, c_orange, c_red, c_purple = "#0d9488", "#1d4ed8", "#d97706", "#dc2626", "#7c3aed"

    plt.rcParams.update({"font.family": "DejaVu Sans", "axes.edgecolor": grid, "xtick.color": muted, "ytick.color": muted, "text.color": fg})
    fig, axes = plt.subplots(2, 2, figsize=(13.8, 9.2), dpi=220, facecolor=bg)
    fig.suptitle(
        "Figure 12. Track A Structural Valve Solutions: Dual-Valve AS+MR Unloading (Thm 17) & Silent 3-Leaflet HALT (Thm 18)",
        fontsize=12.4, fontweight="bold", color=fg, y=0.975,
    )

    # Panel A: Dual-Valve AS+MR Virtual TAVR ODE (Pre vs Post RVol)
    ax = axes[0, 0]
    ax.set_facecolor(panel_bg)
    ax.grid(True, axis="y", color=grid, lw=0.6, ls="--", alpha=0.7)
    oc = a1["ode_cases"]
    groups = ["Functional MR\n(Normotensive)", "Organic / MAC MR\n(Thm 17A √-Ceiling)", "Functional MR +\nStiff Aorta (No Rx)", "Functional MR +\nPost-TAVR BP Rx"]
    pre_v = [oc["functional_mr_pre"]["RVol_MR_mL"], oc["organic_mr_pre"]["RVol_MR_mL"],
             oc["functional_mr_htn_pre"]["RVol_MR_mL"], oc["functional_mr_htn_pre"]["RVol_MR_mL"]]
    post_v = [oc["functional_mr_post_tavr"]["RVol_MR_mL"], oc["organic_mr_post_tavr"]["RVol_MR_mL"],
              oc["functional_mr_htn_post_uncontrolled"]["RVol_MR_mL"], oc["functional_mr_htn_post_bp_treated"]["RVol_MR_mL"]]
    drops = [a1["rvol_drops_pct"]["functional_normotensive"], a1["rvol_drops_pct"]["organic_structural_thm17a"],
             a1["rvol_drops_pct"]["functional_stiff_aorta_uncontrolled"], a1["rvol_drops_pct"]["functional_stiff_aorta_bp_rescued"]]
    x = np.arange(4)
    w = 0.34
    ax.bar(x - w / 2, pre_v, w, color=c_blue, alpha=0.88, label="Pre-TAVR MR Regurgitant Volume (mL)")
    p_cols = [c_teal, c_red, c_orange, c_teal]
    bars_p = ax.bar(x + w / 2, post_v, w, color=p_cols, alpha=0.92, label="Post-TAVR RVol (Teal = Regressed, Red/Orange = Persists)")
    for i, (pv, dr) in enumerate(zip(post_v, drops)):
        ax.text(x[i] + w / 2, pv + 1.4, f"{pv:.1f} mL\n(−{dr:.1f}%)", ha="center", va="bottom", fontsize=7.6, fontweight="bold", color=fg)
    ax.axhline(30.0, color=c_red, lw=1.1, ls="--", alpha=0.8, label="Significant Residual MR Threshold (30 mL)")
    ax.set_xticks(x)
    ax.set_xticklabels(groups, fontsize=7.9, color=fg)
    ax.set_ylim(0, 86)
    ax.set_ylabel("Mitral Regurgitant Volume RVol (mL)", fontsize=9.1, color=fg)
    ax.set_title("A. Dual-Valve AS+MR Virtual TAVR & BP Unloading Rescue (Thm 17)", fontsize=10.2, fontweight="bold", color=fg, pad=8)
    ax.legend(loc="upper left", fontsize=7.4, frameon=True, facecolor=bg, edgecolor=grid)

    # Panel B: Attack #25 — Pre-TAVR MR Persistence Prediction (N=2,000 AMTRAC-Calibrated Trial)
    ax = axes[0, 1]
    ax.set_facecolor(panel_bg)
    ax.grid(True, axis="y", color=grid, lw=0.6, ls="--", alpha=0.7)
    t25 = a1["attack25_2000pt_trial"]
    m_lbls = ["Baseline EROA\nOnly", "Pressure-Only\nUnloading\n(Blind to MAC/AFib)", "Full Physics\nUHVI-MR\n(EROA + MAC + Φv)"]
    m_vals = [t25["auroc_baseline_eroa_only"], t25["auroc_pressure_only"], t25["auroc_uhvi_mr"]]
    m_cols = [c_orange, c_purple, c_teal]
    bars = ax.bar(range(3), m_vals, color=m_cols, width=0.52, alpha=0.92)
    for bar, v in zip(bars, m_vals):
        ax.text(bar.get_x() + bar.get_width() / 2, v + 0.008, f"{v:.3f}", ha="center", va="bottom", fontsize=8.8, fontweight="bold", color=fg)
    ax.set_xticks(range(3))
    ax.set_xticklabels(m_lbls, fontsize=8.4, color=fg)
    ax.set_ylim(0.72, 1.00)
    ax.set_ylabel("Pre-TAVR MR Persistence AUROC (N = 2,000)", fontsize=9.1, color=fg)
    ax.set_title("B. Attack #25: Predicting Post-TAVR MR Persistence Before Surgery", fontsize=10.2, fontweight="bold", color=fg, pad=8)
    pm = t25["persistence_by_mechanism_pct"]
    ax.text(0.04, 0.94,
            f"Persistence by Etiology (AMTRAC-Calibrated):\n• Organic / MAC (Thm 17A): {pm['organic_mac']:.1f}%\n• Atrial AFib (Boundary): {pm['atrial_afib']:.1f}%\n• Ventricular Functional: {pm['ventricular_functional']:.1f}%",
            transform=ax.transAxes, ha="left", va="top", fontsize=7.6, color=fg,
            bbox=dict(boxstyle="round,pad=0.4", facecolor=bg, edgecolor=c_teal, alpha=0.92))

    # Panel C: 3-Leaflet FSI HALT Stages + High-Flow Confounder (Attack #28)
    ax = axes[1, 0]
    ax.set_facecolor(panel_bg)
    ax.grid(True, axis="y", color=grid, lw=0.6, ls="--", alpha=0.7)
    st = a2["ode_3leaflet_stages"]
    s_keys = ["Stage0_Healthy_3of3", "Stage1_Silent_1Leaflet_HALT", "Stage2_1p5Leaflet_Restricted_HALT", "Confounder_Healthy_HighFlow_Anemia"]
    s_lbls = ["Healthy 3/3\nMobile Valve", "Silent 1-Leaflet\nHALT (<20 mmHg!)", "1.5-Leaflet\nRestricted HALT", "Clot-Free 3/3 +\nHigh Flow / Anemia"]
    mg_e = [st[k]["MG_echo_SB_mmHg"] for k in s_keys]
    mg_n = [st[k]["MG_cath_net_mmHg"] for k in s_keys]
    dis = [st[k]["DI"] * 100.0 for k in s_keys]  # DI * 100 for easy reading
    x_s = np.arange(4)
    w_s = 0.26
    b_e = ax.bar(x_s - w_s, mg_e, w_s, color=c_blue, label="Echo MG (4v², mmHg)")
    b_n = ax.bar(x_s, mg_n, w_s, color=c_red, label="True Net Energy Loss MG (mmHg)")
    b_d = ax.bar(x_s + w_s, dis, w_s, color=c_teal, label="Dimensionless Index DI × 100 (Flow-Immune)")
    for i in range(4):
        ax.text(x_s[i] - w_s, mg_e[i] + 0.8, f"{mg_e[i]:.1f}", ha="center", va="bottom", fontsize=7.4, fontweight="bold", color=fg)
        ax.text(x_s[i], mg_n[i] + 0.8, f"{mg_n[i]:.1f}", ha="center", va="bottom", fontsize=7.4, fontweight="bold", color=c_red)
        ax.text(x_s[i] + w_s, dis[i] + 0.8, f"{dis[i]/100:.2f}", ha="center", va="bottom", fontsize=7.4, fontweight="bold", color=c_teal)
    ax.axhline(20.0, color=c_orange, lw=1.1, ls="--", alpha=0.85, label="Guideline 20 mmHg HALT Alarm (Misses Stage 1, False-Alarms High Flow!)")
    ax.set_xticks(x_s)
    ax.set_xticklabels(s_lbls, fontsize=7.9, color=fg)
    ax.set_ylim(0, 62)
    ax.set_ylabel("Gradient (mmHg) or DI × 100", fontsize=9.1, color=fg)
    ax.set_title("C. 3-Leaflet FSI HALT: Eccentric Loss Doubles While MG Stays <20 mmHg", fontsize=10.2, fontweight="bold", color=fg, pad=8)
    ax.legend(loc="upper left", fontsize=7.2, frameon=True, facecolor=bg, edgecolor=grid)

    # Panel D: Attacks #26-#28 — N=2,000 Silent HALT Screening Under Hostile Inter-Visit Noise
    ax = axes[1, 1]
    ax.set_facecolor(panel_bg)
    ax.grid(True, axis="y", color=grid, lw=0.6, ls="--", alpha=0.7)
    ht = a2["attacks26_28_2000pt_halt_trial"]
    h_lbls = ["Guideline\nMG ≥ 20\n(Cross-Sec)", "Single-Visit\nMPR-OCI\n[EXCLUDED]", "Naive ΔMG\n≥ +5 mmHg\n[HIGH-FLOW FP]", "Longitudinal\nΔDI ≥ 12%\n(Flow-Immune)", "Discharge-Ref\nUHVI-HALT\n(Flow-Norm)"]
    h_aucs = [ht["guideline_mg20_auroc"], ht["single_visit_mpr_oci_auroc_EXCLUDED"],
              ht["naive_delta_mg_auroc"], ht["longitudinal_delta_di_auroc"], ht["uhvi_halt_auroc"]]
    h_cols = [c_red, c_orange, c_purple, c_blue, c_teal]
    bars_h = ax.bar(range(5), h_aucs, color=h_cols, width=0.56, alpha=0.92)
    notes = [f"Sens {ht['guideline_mg20_sens_pct']:.0f}%\nHF-FP {ht['guideline_mg20_highflow_fp_pct']:.0f}%",
             "Buried in\n3% noise",
             f"HF-FP\n{ht['naive_delta_mg5_highflow_fp_pct']:.1f}%!",
             f"Sens {ht['longitudinal_delta_di12_sens_pct']:.0f}%\nHF-FP {ht['longitudinal_delta_di12_highflow_fp_pct']:.1f}%",
             f"Sens {ht['uhvi_halt_sens_at_95spec_pct']:.0f}%\nHF-FP {ht['uhvi_halt_highflow_fp_pct']:.1f}%"]
    for bar, v, nt in zip(bars_h, h_aucs, notes):
        ax.text(bar.get_x() + bar.get_width() / 2, v + 0.01, f"{v:.3f}\n({nt})", ha="center", va="bottom", fontsize=7.1, fontweight="bold", color=fg)
    ax.set_xticks(range(5))
    ax.set_xticklabels(h_lbls, fontsize=7.6, color=fg)
    ax.set_ylim(0.50, 1.12)
    ax.set_ylabel("Silent Early HALT Detection AUROC (N = 2,000)", fontsize=9.1, color=fg)
    ax.set_title("D. Attacks #26–#28: Hostile Inter-Visit Noise & High-Flow Audit (Thm 18)", fontsize=10.2, fontweight="bold", color=fg, pad=8)

    plt.tight_layout(rect=[0, 0, 1, 0.945])
    for base in [ROOT, REPO]:
        out_dir = os.path.join(base, "figures", theme)
        os.makedirs(out_dir, exist_ok=True)
        fp = os.path.join(out_dir, "Fig12_v6_track_a_dual_valve_and_halt.png")
        fig.savefig(fp, dpi=220, facecolor=bg)
        print("Saved:", fp)
    plt.close(fig)


if __name__ == "__main__":
    make_fig12("light")
    make_fig12("dark")
