#!/usr/bin/env python3
"""
Generate Paper 2 v3 DeepMind-styled Light & Dark Figures 8 and 9:
  - Fig8_v3_real309_wss_and_fsi_hysteresis.png (309 real 3D CT-CFD WSS + 2nd-Order FSI Leaflet Hysteresis)
  - Fig9_v3_coronary_sevr_and_suicide_lv.png (Weissler Coronary SEVR + Tandem AS/SAM Suicide-LV Solver)
"""

import json
import os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

ROOT = "/Users/vii/Documents/papers/project 1/aortic-stenosis-hemodynamics"
REPO = "/Users/vii/Projects/bio/bio-works/studies/cardiovascular-science/valvular-hemodynamics/aortic-stenosis-hemodynamics"
V3 = f"{ROOT}/results/v3_frontiers"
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


def make_fig8(theme="light"):
    p = get_palette(theme)
    apply_style(p)
    df_w = pd.read_csv(f"{V3}/real309_wss_validation.tsv", sep="\t")
    with open(f"{V3}/v3_four_frontiers_summary.json") as f:
        v3 = json.load(f)
    with open(f"{AUDIT}/hostile_audit3_v3_frontiers.json") as f:
        a3 = json.load(f)

    fig, axes = plt.subplots(2, 2, figsize=(13.6, 9.4), dpi=300)
    fig.patch.set_facecolor(p["bg"])
    fig.suptitle(
        "Figure 8. 309 Real 3D CT-CFD Wall Shear Stress (UHVI-WSS) & 2nd-Order FSI Leaflet Hysteresis",
        fontsize=12.2, fontweight="bold", color=p["fg"], y=0.98
    )

    # Panel A: 309 Real 3D Aortas True WSS vs UHVI-WSS OOF & Laminar Poiseuille
    ax = axes[0, 0]
    y_t = df_w["wss_aao_peak_Pa"].values
    ax.scatter(y_t, df_w["wss_poiseuille_Pa"].values, s=14, alpha=0.55, color=p["coral"], label="Laminar Poiseuille Pipe (MAE 30.99 Pa)")
    ax.scatter(y_t, df_w["oof_uhvi_2p_Pa"].values, s=18, alpha=0.72, color=p["teal"], label="UHVI-WSS OOF (MAE 5.79 Pa, r=0.924, ρ=0.938)")
    ax.plot([0, 125], [0, 125], "--", color=p["muted"], lw=1.2, label="Identity (y = x)")
    ax.set_xlim(0, 120)
    ax.set_ylim(0, 120)
    ax.set_xlabel("True 3D Navier-Stokes Peak Ascending Aorta WSS (Pa)", fontsize=8.6, fontweight="bold")
    ax.set_ylabel("Non-Invasive Predicted Peak WSS (Pa)", fontsize=8.6, fontweight="bold")
    ax.set_title("A. 309 Real 3D CT-CFD Aortas (103 Berlin AS Patients)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.5, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="upper left")

    # Panel B: Detecting Extreme Aortopathy WSS >= 30 Pa (All 309 have D_AA < 45 mm!)
    ax = axes[0, 1]
    a14 = a3["attack14_309_wss_clinical_noise"]
    m_w = v3["frontier1_real_309_wss"]["models"]
    cats = ["Aortic Diameter\n(All < 45 mm)", "Laminar Poiseuille\n(Pipe Formula)", "UHVI-WSS OOF\n(+Clinical Noise)", "UHVI-WSS OOF\n(Clean Inputs)"]
    aucs = [a14["diameter_only_auroc30"], m_w["Laminar_Poiseuille_Pipe"]["auroc_wss_ge30"], a14["noisy_echo_auroc30"], a14["clean_oof_auroc30"]]
    cols = [p["coral"], p["amber"], p["blue"], p["teal"]]
    x = np.arange(len(cats))
    bars = ax.bar(x, aucs, 0.56, color=cols)
    ax.axhline(0.50, color=p["coral"], linestyle=":", lw=1.2, label="Random Chance (0.50)")
    for b, v in zip(bars, aucs):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.015, f"{v:.3f}", ha="center", va="bottom", fontsize=8.4, fontweight="bold", color=p["fg"])
    ax.set_ylim(0.35, 1.08)
    ax.set_xticks(x)
    ax.set_xticklabels(cats, fontsize=8.0)
    ax.set_ylabel("AUROC for Extreme Wall Shear Stress (≥ 30 Pa)", fontsize=8.6, fontweight="bold")
    ax.set_title("B. Surgical Diameter Blindness vs. UHVI-WSS (Thm 12)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.6, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="lower right")

    # Panel C: True 2nd-Order FSI Leaflet Dynamics (Upstroke vs Downstroke vs Symmetric Average, Thm 13)
    ax = axes[1, 0]
    f2 = v3["frontier2_fsi_leaflet_dynamics"]
    groups = ["Rigid Calcified\n(k = 1500)", "Flexible Moderate\n(k = 75, c = 0.45)", "Flexible Heavy Lag\n(k = 65, c = 2.80)"]
    up_v = [f2["rigid"]["ib_oci_upstroke_pct"], f2["flexible_mod_damping"]["ib_oci_upstroke_pct"], f2["flexible_heavy_damping"]["ib_oci_upstroke_pct"]]
    dn_v = [f2["rigid"]["ib_oci_downstroke_pct"], f2["flexible_mod_damping"]["ib_oci_downstroke_pct"], f2["flexible_heavy_damping"]["ib_oci_downstroke_pct"]]
    sy_v = [f2["rigid"]["ib_oci_symmetric_pct"], f2["flexible_mod_damping"]["ib_oci_symmetric_pct"], f2["flexible_heavy_damping"]["ib_oci_symmetric_pct"]]
    x3 = np.arange(len(groups))
    w3 = 0.25
    ax.bar(x3 - w3, up_v, w3, label="Upstroke-Only IB-OCI (Lag Biased)", color=p["amber"])
    ax.bar(x3, dn_v, w3, label="Downstroke-Only IB-OCI (Opposite Bias)", color=p["purple"])
    ax.bar(x3 + w3, sy_v, w3, label="Symmetric Sym-IB-OCI (Lag Cancelled)", color=p["teal"])
    for i in range(3):
        ax.text(x3[i] + w3, sy_v[i] + 0.6, f"+{sy_v[i]:.1f}%", ha="center", va="bottom", fontsize=8.0, fontweight="bold", color=p["teal"])
    ax.set_ylim(0, 29.0)
    ax.set_xticks(x3)
    ax.set_xticklabels(groups, fontsize=8.0)
    ax.set_ylabel("Intra-Beat Dynamic Orifice Expansion (%)", fontsize=8.6, fontweight="bold")
    ax.set_title("C. 2nd-Order FSI Viscous Hysteresis Cancellation (Thm 13)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.3, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="upper left")

    # Panel D: FSI Sym-IB-OCI Respiratory LVOT Drift & Noise Audit (Attack #15)
    ax = axes[1, 1]
    a15 = a3["attack15_fsi_respiratory_audit"]
    r_lbls = ["Single-Beat\nNon-Simultaneous\n(±5% Resp, 8.5% SD)", "5-Beat Breath-Hold\nECG-Aligned\n(3.8% SD)", "10-Beat Breath-Hold /\nSimultaneous Dual-Gate\n(2.2% SD)"]
    r_vals = list(a15.values())
    r_cols = [p["amber"], p["blue"], p["teal"]]
    x4 = np.arange(len(r_lbls))
    bars4 = ax.bar(x4, r_vals, 0.52, color=r_cols)
    for b, v in zip(bars4, r_vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.008, f"{v:.4f}", ha="center", va="bottom", fontsize=8.4, fontweight="bold", color=p["fg"])
    ax.set_ylim(0.75, 1.05)
    ax.set_xticks(x4)
    ax.set_xticklabels(r_lbls, fontsize=7.8)
    ax.set_ylabel("FSI Sym-IB-OCI AUROC (Rigid vs. Flexible LF-LG)", fontsize=8.5, fontweight="bold")
    ax.set_title("D. FSI Respiratory Drift & Noise Audit (Attack #15)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)

    for ax in axes.flat:
        ax.spines["top"].set_visible(False)
        ax.spines["right"].set_visible(False)

    plt.tight_layout(rect=[0, 0, 1, 0.95])
    fn = "Fig8_v3_real309_wss_and_fsi_hysteresis.png"
    for base_dir in (ROOT, REPO):
        outp = f"{base_dir}/figures/{theme}/{fn}"
        os.makedirs(os.path.dirname(outp), exist_ok=True)
        fig.savefig(outp, dpi=300, facecolor=p["bg"])
    plt.close(fig)
    print(f"Saved {theme} Fig 8")


def make_fig9(theme="light"):
    p = get_palette(theme)
    apply_style(p)
    with open(f"{AUDIT}/hostile_audit3_v3_frontiers.json") as f:
        a3 = json.load(f)

    fig, axes = plt.subplots(2, 2, figsize=(13.6, 9.4), dpi=300)
    fig.patch.set_facecolor(p["bg"])
    fig.suptitle(
        "Figure 9. Weissler Coronary Ischemia Engine (UHVI-SEVR) & Tandem AS + Dynamic SAM ('Suicide LV') Solver",
        fontsize=12.0, fontweight="bold", color=p["fg"], y=0.98
    )

    # Panel A: 2D Heatmap of Weissler-Law Buckberg SEVR (EOA x HR at stiff aorta + LVEDP=20)
    ax = axes[0, 0]
    a16 = a3["attack16_weissler_coronary_sevr"]
    mat = np.array(a16["sevr_matrix"])
    eoas = a16["grid_eoas"]
    hrs = a16["grid_hrs"]
    im = ax.imshow(mat, aspect="auto", cmap="RdYlGn", vmin=0.40, vmax=1.35, origin="lower")
    for i in range(len(eoas)):
        for j in range(len(hrs)):
            val = mat[i, j]
            txt_c = "#0F172A" if val > 0.62 else "#FFFFFF"
            ax.text(j, i, f"{val:.2f}", ha="center", va="center", fontsize=8.5, fontweight="bold", color=txt_c)
    ax.set_xticks(np.arange(len(hrs)))
    ax.set_xticklabels([f"{h}" for h in hrs], fontsize=8.4)
    ax.set_yticks(np.arange(len(eoas)))
    ax.set_yticklabels([f"{e:.2f}" for e in eoas], fontsize=8.4)
    ax.set_xlabel("Heart Rate (bpm) — Weissler Diastolic Compression", fontsize=8.6, fontweight="bold")
    ax.set_ylabel("Valve EOA (cm²) [Stiff Aorta, LVEDP 20]", fontsize=8.6, fontweight="bold")
    ax.set_title("A. Buckberg Subendocardial Viability Ratio SEVR (Thm 14)", fontsize=10, fontweight="bold", loc="left", pad=8)
    cb = fig.colorbar(im, ax=ax, fraction=0.046, pad=0.04)
    cb.set_label("SEVR = DPTI / SPTI (<0.50 Ischemic)", fontsize=7.8, color=p["fg"])

    # Panel B: Simplified Bernoulli (4v^2) SEVR Bias vs UHVI-SEVR Accuracy
    ax = axes[0, 1]
    cases = a16["cases"]
    c_lbls = ["Mild AS\n(HR 68)", "Severe Rest\n(HR 68)", "Severe Ex.\n(HR 108)", "Mod+Stiff\n(HR 110)", "Crit+Stiff\n(HR 115)"]
    s_true = [c["SEVR_true"] for c in cases]
    s_sb = [c["SEVR_SB"] for c in cases]
    s_uh = [c["SEVR_UHVI"] for c in cases]
    x2 = np.arange(len(c_lbls))
    w2 = 0.25
    ax.bar(x2 - w2, s_true, w2, label="True Invasive SEVR", color=p["blue"])
    ax.bar(x2, s_uh, w2, label="UHVI-SEVR (Error ≤ 0.010)", color=p["teal"])
    ax.bar(x2 + w2, s_sb, w2, label="Simplified 4v² SEVR (Biased Low)", color=p["coral"])
    ax.axhline(0.50, color=p["amber"], linestyle="--", lw=1.4, label="Buckberg Ischemia Zone (<0.50)")
    for i in range(len(c_lbls)):
        ax.text(x2[i] + w2, s_sb[i] + 0.03, f"{cases[i]['sb_bias']:+.2f}", ha="center", va="bottom", fontsize=7.2, color=p["coral"], fontweight="bold")
    ax.set_ylim(0, 2.08)
    ax.set_xticks(x2)
    ax.set_xticklabels(c_lbls, fontsize=7.8)
    ax.set_ylabel("Subendocardial Viability Ratio (DPTI / SPTI)", fontsize=8.5, fontweight="bold")
    ax.set_title("B. Bernoulli SEVR Downward Bias vs. UHVI-SEVR (Attack #16)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.3, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="upper right")

    # Panel C: Tandem Fixed-AS + Venturi SAM & Post-TAVR Rescue (Theorem 15, Attack #17B)
    ax = axes[1, 0]
    a17 = a3["attack17b_venturi_suicide_lv_remediated"]
    st_lbls = ["Pure AS\nPre-TAVR", "Tandem AS+SAM\nPre-TAVR", "Tandem Post-TAVR\n(Unrescued SAM)", "Post-TAVR Rescue\n(Fluid+BB+Phenyl)"]
    val_mg = [a17["pure_as_pre"]["MG_valve"], a17["tandem_pre"]["MG_valve"], a17["tandem_post_suicide_lv"]["MG_valve"], a17["tandem_post_rescued"]["MG_valve"]]
    sam_pk = [a17["pure_as_pre"]["Peak_sam"], a17["tandem_pre"]["Peak_sam"], a17["tandem_post_suicide_lv"]["Peak_sam"], a17["tandem_post_rescued"]["Peak_sam"]]
    vmin_v = [a17["pure_as_pre"]["V_min_mL"], a17["tandem_pre"]["V_min_mL"], a17["tandem_post_suicide_lv"]["V_min_mL"], a17["tandem_post_rescued"]["V_min_mL"]]
    x3 = np.arange(len(st_lbls))
    w3 = 0.26
    ax.bar(x3 - w3, val_mg, w3, label="Fixed Valve Mean Gradient (mmHg)", color=p["blue"])
    ax.bar(x3, sam_pk, w3, label="Dynamic Venturi SAM Peak (mmHg)", color=p["coral"])
    ax.bar(x3 + w3, vmin_v, w3, label="Min LV Cavity Volume V_min (mL)", color=p["teal"])
    for i in range(4):
        ax.text(x3[i], sam_pk[i] + 1.2, f"{sam_pk[i]:.1f}", ha="center", va="bottom", fontsize=7.8, fontweight="bold", color=p["coral"])
        ax.text(x3[i] + w3, vmin_v[i] + 1.2, f"{vmin_v[i]:.0f}", ha="center", va="bottom", fontsize=7.5, color=p["teal"])
    ax.set_ylim(0, 78)
    ax.set_xticks(x3)
    ax.set_xticklabels(st_lbls, fontsize=7.8)
    ax.set_ylabel("Gradient (mmHg) or Min LV Volume (mL)", fontsize=8.5, fontweight="bold")
    ax.set_title("C. Tandem AS+SAM Unmasking & 99.3% Rescue (Thm 15)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.3, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="upper right")

    # Panel D: Pre-TAVR Non-Invasive Latent Suicide-LV Screening AUROC (+6% Noise)
    ax = axes[1, 1]
    sc_lbls = ["CW-Only EL-SAR\n(Buried by AS)\n[EXCLUDED]", "CW Peak Gradient\nOnly\n(Blinded by AS)", "Subvalvular PW\nLVOT Velocity\n(Separated Jet)"]
    sc_vals = [0.5400, a17["pre_tavr_cw_peak_auroc"], a17["pre_tavr_subvalvular_pw_auroc"]]
    sc_cols = [p["coral"], p["amber"], p["teal"]]
    x4 = np.arange(len(sc_lbls))
    bars4 = ax.bar(x4, sc_vals, 0.50, color=sc_cols)
    ax.axhline(0.50, color=p["coral"], linestyle=":", lw=1.2, label="Random Chance (0.50)")
    for b, v in zip(bars4, sc_vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.015, f"{v:.3f}", ha="center", va="bottom", fontsize=8.8, fontweight="bold", color=p["fg"])
    ax.set_ylim(0.35, 1.08)
    ax.set_xticks(x4)
    ax.set_xticklabels(sc_lbls, fontsize=8.0)
    ax.set_ylabel("Pre-TAVR Latent SAM Screening AUROC (+6% Noise)", fontsize=8.4, fontweight="bold")
    ax.set_title("D. Why CW Echo Misses Latent SAM & PW Fixes It (Attack #17B)", fontsize=10, fontweight="bold", loc="left", pad=8)
    ax.grid(axis="y", color=p["grid"], linestyle="--", alpha=0.55)
    ax.legend(fontsize=7.5, frameon=True, facecolor=p["bg"], edgecolor=p["grid"], framealpha=0.92, loc="lower right")

    for ax in axes.flat:
        if ax != axes[0, 0]:
            ax.spines["top"].set_visible(False)
            ax.spines["right"].set_visible(False)

    plt.tight_layout(rect=[0, 0, 1, 0.95])
    fn = "Fig9_v3_coronary_sevr_and_suicide_lv.png"
    for base_dir in (ROOT, REPO):
        outp = f"{base_dir}/figures/{theme}/{fn}"
        os.makedirs(os.path.dirname(outp), exist_ok=True)
        fig.savefig(outp, dpi=300, facecolor=p["bg"])
    plt.close(fig)
    print(f"Saved {theme} Fig 9")


if __name__ == "__main__":
    for th in ("light", "dark"):
        make_fig8(th)
        make_fig9(th)
