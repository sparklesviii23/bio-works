#!/usr/bin/env python3
"""
Paper 4 (Coronary Plaque Rupture & Wire-Free FFR) — Script 03:
Generates 5 DeepMind-styled Light & Dark figures for Paper 4.
"""

import os
import json
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.gridspec import GridSpec
from sklearn.metrics import roc_curve, roc_auc_score

ROOT = "/Users/vii/Documents/papers/project 1/coronary-plaque-rupture-ffr-physics"
RES_DIR = os.path.join(ROOT, "results")
LIGHT_DIR = os.path.join(ROOT, "figures", "light")
DARK_DIR = os.path.join(ROOT, "figures", "dark")
os.makedirs(LIGHT_DIR, exist_ok=True)
os.makedirs(DARK_DIR, exist_ok=True)


def get_palette(dark=False):
    if not dark:
        return {
            "bg": "#FFFFFF", "panel": "#F8FAFC", "text": "#0F172A", "muted": "#475569",
            "grid": "#E2E8F0", "spine": "#CBD5E1",
            "blue": "#1A56DB", "teal": "#0D9488", "coral": "#DC2626",
            "amber": "#D97706", "purple": "#7C3AED", "slate": "#64748B",
        }
    return {
        "bg": "#0B1120", "panel": "#111827", "text": "#F8FAFC", "muted": "#94A3B8",
        "grid": "#1E293B", "spine": "#334155",
        "blue": "#60A5FA", "teal": "#2DD4BF", "coral": "#F87171",
        "amber": "#FBBF24", "purple": "#A78BFA", "slate": "#94A3B8",
    }


def style_ax(ax, p):
    ax.set_facecolor(p["panel"])
    ax.tick_params(colors=p["text"], labelsize=8.5)
    ax.xaxis.label.set_color(p["text"])
    ax.yaxis.label.set_color(p["text"])
    ax.title.set_color(p["text"])
    for sp in ("top", "right"):
        ax.spines[sp].set_visible(False)
    for sp in ("left", "bottom"):
        ax.spines[sp].set_color(p["spine"])
        ax.spines[sp].set_linewidth(0.8)
    ax.grid(True, color=p["grid"], linewidth=0.6, alpha=0.8)


def save_both(fig_fn, name):
    for dark, outdir in [(False, LIGHT_DIR), (True, DARK_DIR)]:
        p = get_palette(dark)
        plt.rcParams["font.sans-serif"] = ["DejaVu Sans", "Arial", "Helvetica"]
        fig = fig_fn(p, dark)
        fig.patch.set_facecolor(p["bg"])
        out = os.path.join(outdir, f"{name}.png")
        fig.savefig(out, dpi=240, bbox_inches="tight", facecolor=p["bg"])
        plt.close(fig)
        print("Saved:", out)


def make_fig1(res):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.6, 4.7))
        gs = GridSpec(1, 3, width_ratios=[1.15, 1.05, 1.05], wspace=0.33)
        sw = res["glagov_sweep"]
        ds = [r["DS_pct"] for r in sw]

        # Panel A: Theorem 3B Glagov Paradox — Cap Stress PEAKS at <50% DS while FFR > 0.80!
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        ax1.axvspan(25, 50, color=p["amber"], alpha=0.16, label="Silent <50% zone")
        ax1.plot(ds, [r["sigma_TCFA_58um_kPa"] for r in sw], color=p["coral"], lw=2.3, marker="o", ms=4.5, label="TCFA cap (58 μm)")
        ax1.plot(ds, [r["sigma_Stable_180um_kPa"] for r in sw], color=p["teal"], lw=2.0, ls="--", marker="s", ms=4, label="Stable cap (180 μm)")
        ax1.axhline(300.0, color=p["text"], lw=1.2, ls=":", label="Rupture cliff (300 kPa)")
        ax1.set_title("A. Theorem 3B: Glagov <50% Rupture Paradox", fontsize=9.8, fontweight="bold", pad=8)
        ax1.set_xlabel("Angiographic Diameter Stenosis (%)", fontsize=8.8)
        ax1.set_ylabel("Peak Fibrous-Cap Stress $\\sigma_{\\max}$ (kPa)", fontsize=8.8)
        ax1.legend(frameon=False, fontsize=7.4, loc="upper right")

        # Panel B: FFR vs %DS and WSS Cubic Surge (Theorem 6)
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        l1 = ax2.plot(ds, [r["FFR"] for r in sw], color=p["blue"], lw=2.3, marker="o", ms=4.5, label="Hyperemic FFR")
        l2 = ax2.plot(ds, [r["iFR"] for r in sw], color=p["purple"], lw=2.0, ls="--", marker="^", ms=4, label="Wave-free iFR")
        ax2.axhline(0.80, color=p["coral"], lw=1.1, ls=":", label="FFR = 0.80 cutoff")
        ax2.axvline(50.0, color=p["muted"], lw=1.0, ls=":")
        ax2.set_ylim(0.35, 1.05)
        ax2.set_title("B. Flow Ischemia (FFR/iFR) vs. Stenosis", fontsize=9.8, fontweight="bold", pad=8)
        ax2.set_xlabel("Angiographic Diameter Stenosis (%)", fontsize=8.8)
        ax2.set_ylabel("Trans-Stenotic Pressure Ratio", fontsize=8.8)
        ax2.legend(frameon=False, fontsize=7.5, loc="lower left")

        # Panel C: Theorem 2 High-IMR Diabetic False-Negative FFR Sweep
        ax3 = fig.add_subplot(gs[0, 2])
        style_ax(ax3, p)
        isw = res["imr_sweep"]
        imrs = [r["IMR"] for r in isw]
        ax3.axvspan(25, 52, color=p["purple"], alpha=0.14, label="CMD zone (IMR ≥ 25)")
        ax3.plot(imrs, [r["FFR"] for r in isw], color=p["coral"], lw=2.3, marker="o", ms=4.5, label="Invasive FFR (68% DS)")
        ax3.plot(imrs, [r["iFR"] for r in isw], color=p["teal"], lw=2.1, ls="--", marker="s", ms=4, label="Resting iFR")
        ax3.axhline(0.80, color=p["coral"], lw=1.1, ls=":", label="FFR 0.80 deferral line")
        ax3.set_ylim(0.35, 0.92)
        ax3.set_title("C. Theorem 2: High-IMR Masks Severe Stenosis", fontsize=9.8, fontweight="bold", pad=8)
        ax3.set_xlabel("Microvascular Resistance IMR (units)", fontsize=8.8)
        ax3.set_ylabel("Pressure Ratio (Fixed 68% Stenosis)", fontsize=8.8)
        ax3.legend(frameon=True, facecolor=p["bg"], edgecolor=p["spine"], framealpha=0.88, fontsize=7.2, loc="lower right")

        fig.suptitle("First-Principles Mechanics of the <50% Plaque Rupture & High-IMR Paradoxes",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def make_fig2(res):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.2, 4.6))
        gs = GridSpec(1, 2, width_ratios=[1.25, 1.0], wspace=0.28)
        ck = res["cook_discordance_groups"]

        # Panel A: Direct Zero-Parameter Validation on Cook/Davies PMC5743106 (567 real vessels)
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        lbls = [g["group"].replace(" (", "\n(") for g in ck]
        x = np.arange(len(lbls))
        w = 0.20
        ax1.bar(x - 1.5*w, [g["FFR_obs"] for g in ck], width=w, color=p["blue"], alpha=0.92, label="Published Invasive FFR")
        ax1.bar(x - 0.5*w, [g["FFR_pred"] for g in ck], width=w, color=p["teal"], alpha=0.92, label="Physics FFR_phys")
        ax1.bar(x + 0.5*w, [g["iFR_obs"] for g in ck], width=w, color=p["purple"], alpha=0.85, label="Published Invasive iFR")
        ax1.bar(x + 1.5*w, [g["iFR_pred"] for g in ck], width=w, color=p["amber"], alpha=0.85, label="Physics iFR_phys")
        ax1.axhline(0.80, color=p["coral"], ls=":", lw=1.1)
        ax1.axhline(0.89, color=p["purple"], ls="--", lw=1.0, alpha=0.7)
        ax1.set_xticks(x); ax1.set_xticklabels(lbls, fontsize=7.6)
        ax1.set_ylim(0.40, 1.12)
        ax1.set_title("A. Real Clinical Concordance/Discordance (PMC5743106, N=567)", fontsize=9.8, fontweight="bold", pad=8)
        ax1.set_ylabel("Trans-Stenotic Pressure Ratio", fontsize=8.8)
        ax1.legend(frameon=True, facecolor=p["bg"], edgecolor=p["spine"], framealpha=0.90, fontsize=7.2, loc="upper right", ncol=2)

        # Panel B: Real Diabetic vs Non-Diabetic OCT Cap Stress (Reith PMC5709861) & COMBINE OCT-FFR
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        ca = res["clinical_anchors"]
        cats = ["COMBINE\nNon-TCFA\n(FFR>0.80)", "COMBINE\nTCFA<65μm\n(FFR>0.80)", "PMC5743106\nFFR+/iFR−\n(DM %)", "PMC5743106\nFFR−/iFR+\n(DM %)"]
        vals = [
            ca["COMBINE_OCT_FFR_Kedhi_2021"]["MACE_18mo_nonTCFA_pct"],
            ca["COMBINE_OCT_FFR_Kedhi_2021"]["MACE_18mo_TCFA_pct"],
            ca["PMC5743106_Cook_2017"]["FFR_pos_iFR_neg_DM_pct"],
            ca["PMC5743106_Cook_2017"]["FFR_neg_iFR_pos_DM_pct"],
        ]
        cols = [p["teal"], p["coral"], p["blue"], p["purple"]]
        x2 = np.arange(len(cats))
        bars = ax2.bar(x2, vals, color=cols, width=0.56, alpha=0.90)
        for b, v in zip(bars, vals):
            ax2.text(b.get_x() + b.get_width()/2, v + 1.2, f"{v:.1f}%", ha="center", fontsize=8.2, fontweight="bold", color=p["text"])
        ax2.set_ylim(0, 50)
        ax2.set_xticks(x2); ax2.set_xticklabels(cats, fontsize=7.6)
        ax2.set_title("B. Clinical Proof: 4.3× TCFA MACE & 3.1× DM Masking", fontsize=9.8, fontweight="bold", pad=8)
        ax2.set_ylabel("Event / Diabetes Prevalence (%)", fontsize=8.8)

        fig.suptitle("Validation Against Published Invasive FFR/iFR, Diabetic OCT, and COMBINE Cohorts",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def make_fig3(res, df):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.8, 4.8))
        gs = GridSpec(1, 3, width_ratios=[1.05, 1.05, 1.1], wspace=0.31)
        sub = df.sample(1500, random_state=19)

        # Panel A: Dual-Axis Phase Space (Wire-Free FFR vs Cap Rupture Index CRI)
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        cmap = {
            "Stable_Mild_LT50": p["teal"], "Silent_TCFA_LT50": p["coral"],
            "Obstructive_Stable": p["blue"], "Obstructive_TCFA": p["purple"],
            "HighIMR_Masked_Stenosis": p["amber"],
        }
        for ph, col in cmap.items():
            s = sub[sub["pheno"] == ph]
            ax1.scatter(s["FFR_wire_true"], s["CRI_true"].clip(0, 2.5), s=10, alpha=0.45, color=col,
                        label=ph.replace("_", " ").replace("LT50", "<50%"))
        ax1.axvline(0.80, color=p["blue"], ls="--", lw=1.3)
        ax1.axhline(1.00, color=p["coral"], ls="--", lw=1.3)
        ax1.text(0.83, 1.95, "SILENT KILLER\nFFR>0.80 & CRI≥1", fontsize=7.4, fontweight="bold", color=p["coral"],
                 bbox=dict(boxstyle="round,pad=0.22", fc=p["bg"], ec="none", alpha=0.82))
        ax1.set_xlim(0.42, 1.02); ax1.set_ylim(0.1, 2.4)
        ax1.set_title("A. Dual-Axis Risk Space (FFR × Cap Stress)", fontsize=9.8, fontweight="bold", pad=8)
        ax1.set_xlabel("Invasive Wire FFR", fontsize=8.8)
        ax1.set_ylabel("Cap Rupture Index CRI ($\\sigma_{\\max}/300\\,\\mathrm{kPa}$)", fontsize=8.8)
        ax1.legend(frameon=True, facecolor=p["bg"], edgecolor=p["spine"], framealpha=0.88, fontsize=6.4, loc="lower left", markerscale=1.4)

        # Panel B: Wire-Free FFR_phys vs True Invasive FFR (Non-CMD + CMD-corrected)
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        wf = res["wirefree_FFR_performance"]
        ax2.plot([0.4, 1.0], [0.4, 1.0], color=p["muted"], ls=":", lw=1.1)
        ax2.scatter(sub["FFR_wire_true"], sub["FFR_wirefree_cmd"], color=p["blue"], s=9, alpha=0.42,
                    label=f"CMD-aware (MAE={wf['all_vessels_CMD_corrected_MAE']:.3f}, r={wf['all_vessels_CMD_corrected_r']:.3f})")
        ax2.axhline(0.80, color=p["coral"], ls="--", lw=0.9, alpha=0.7)
        ax2.axvline(0.80, color=p["coral"], ls="--", lw=0.9, alpha=0.7)
        ax2.set_xlim(0.42, 1.02); ax2.set_ylim(0.42, 1.02)
        ax2.set_title("B. Wire-Free CoroPhys FFR vs. Invasive Wire", fontsize=9.8, fontweight="bold", pad=8)
        ax2.set_xlabel("True Invasive Wire FFR", fontsize=8.8)
        ax2.set_ylabel("Wire-Free Physics $\\mathrm{FFR}_{\\mathrm{phys}}$", fontsize=8.8)
        ax2.legend(frameon=True, facecolor=p["bg"], edgecolor=p["spine"], framealpha=0.88, fontsize=7.0, loc="upper left")

        # Panel C: Composite High-Risk Detection ROC (Ischemia OR Rupture-Prone)
        ax3 = fig.add_subplot(gs[0, 2])
        style_ax(ax3, p)
        y_hr = df["high_risk_true"].values
        for sc, lbl, col, ls in [
            (df["DS_cta"], f"Angio %DS alone ({roc_auc_score(y_hr, df['DS_cta']):.3f})", p["slate"], ":"),
            (-df["FFR_wire_true"], f"Invasive Wire FFR alone ({roc_auc_score(y_hr, -df['FFR_wire_true']):.3f})", p["coral"], "--"),
            (df["dual_cta_score"], f"CoroPhys Dual-Axis CTA ({roc_auc_score(y_hr, df['dual_cta_score']):.3f})", p["blue"], "-"),
            (df["dual_oct_score"], f"CoroPhys Dual-Axis OCT ({roc_auc_score(y_hr, df['dual_oct_score']):.3f})", p["teal"], "-"),
        ]:
            fpr, tpr, _ = roc_curve(y_hr, sc)
            ax3.plot(fpr, tpr, color=col, ls=ls, lw=2.0, label=lbl)
        ax3.plot([0, 1], [0, 1], color=p["muted"], lw=0.8, ls=":")
        ax3.set_title("C. High-Risk Culprit ROC (N=10,000 Vessels)", fontsize=9.8, fontweight="bold", pad=8)
        ax3.set_xlabel("False Positive Rate", fontsize=8.8)
        ax3.set_ylabel("True Positive Rate", fontsize=8.8)
        ax3.legend(frameon=False, fontsize=7.0, loc="lower right")

        fig.suptitle("10,000-Vessel Virtual Catheterization & OCT Benchmark: Breaking the Single-Axis FFR Blindspot",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def make_fig4(aud):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.8, 4.7))
        gs = GridSpec(1, 3, width_ratios=[1.1, 1.05, 1.15], wspace=0.33)

        # Panel A: Theorem 7 CTA 500 μm Resolution Wall & Staged OCT Triage (Attack 4)
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        a4 = aud["attack4_cta_500um_resolution_wall_and_staged_oct"]
        lbl1 = ["Direct CT\nVoxel HU", "CTA HRP\nSurrogate", "Staged\nCTA→OCT", "Direct\nOCT 10μm"]
        v1 = [a4["AUROC_direct_CT_voxel_attenuation"], a4["AUROC_CRI_CTA_HRP_surrogate"],
              a4["staged_CTA_to_OCT_AUROC"], a4["AUROC_CRI_OCT_direct_10um"]]
        c1 = [p["coral"], p["amber"], p["blue"], p["teal"]]
        b1 = ax1.bar(np.arange(4), v1, color=c1, width=0.56, alpha=0.90)
        for b, v in zip(b1, v1):
            ax1.text(b.get_x() + b.get_width()/2, v + 0.015, f"{v:.3f}", ha="center", fontsize=8.0, color=p["text"])
        ax1.set_ylim(0.45, 1.06)
        ax1.set_xticks(np.arange(4)); ax1.set_xticklabels(lbl1, fontsize=7.8)
        ax1.set_title("A. Theorem 7: CTA 500 μm Wall → Staged OCT", fontsize=9.6, fontweight="bold", pad=8)
        ax1.set_ylabel("Rupture-Prone Plaque AUROC", fontsize=8.6)

        # Panel B: Hostile Audit Failure Modes & Remediations (Tandem, Calcium Blooming, High-IMR)
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        a1 = aud["attack1_high_imr_masking"]
        a3 = aud["attack3_tandem_serial_crosstalk"]
        a5 = aud["attack5_heavy_calcium_cta_blooming"]
        cats = ["High-IMR\nWire Misses", "Tandem Prox\nPre-Stent Miss", "Calcified CTA\nBlooming FP"]
        bef = [a1["wire_FFR_false_negative_pct"], a3["apparent_pre_stent_misses_severe_prox_pct"], a5["raw_bloomed_CTA_FFR_false_positive_pct"]]
        aft = [round(100.0 - a1["rescued_by_iFR_or_CFR_pct"], 1), a3["CoroPhys_decoupled_misses_severe_prox_pct"], a5["calcium_flagged_debloomed_FP_pct"]]
        x2 = np.arange(3); w = 0.34
        bb = ax2.bar(x2 - w/2, bef, width=w, color=p["coral"], alpha=0.88, label="Naive / Unremediated")
        ba = ax2.bar(x2 + w/2, aft, width=w, color=p["teal"], alpha=0.90, label="Remediated CoroPhys")
        for b, v in zip(bb, bef):
            ax2.text(b.get_x() + b.get_width()/2, v + 1.8, f"{v:.1f}%", ha="center", fontsize=7.6, color=p["text"])
        for b, v in zip(ba, aft):
            ax2.text(b.get_x() + b.get_width()/2, v + 1.8, f"{v:.1f}%", ha="center", fontsize=7.6, color=p["text"])
        ax2.set_ylim(0, 108)
        ax2.set_xticks(x2); ax2.set_xticklabels(cats, fontsize=7.8)
        ax2.set_title("B. Hostile Audit Failures & Remediations", fontsize=9.6, fontweight="bold", pad=8)
        ax2.set_ylabel("Error / False Rate (%)", fontsize=8.6)
        ax2.legend(frameon=False, fontsize=7.4, loc="upper right")

        # Panel C: Hypertensive Surge Pushing Borderline 70 μm Cap Past 300 kPa Cliff (Attack 7)
        ax3 = fig.add_subplot(gs[0, 2])
        style_ax(ax3, p)
        a7 = aud["attack7_hypertensive_surge_rupture_trigger"]
        sbps = [120, 150, 185]
        sigs = [a7["SBP_120_kPa"], a7["SBP_150_kPa"], a7["SBP_185_kPa"]]
        ax3.plot(sbps, sigs, color=p["coral"], lw=2.4, marker="o", ms=7, label="Borderline 70 μm cap (42% DS)")
        ax3.axhline(300.0, color=p["text"], ls=":", lw=1.3, label="300 kPa rupture cliff")
        ax3.fill_between([115, 192], 300, 495, color=p["coral"], alpha=0.12)
        for sx, sy in zip(sbps, sigs):
            ax3.annotate(f"{sy:.0f} kPa", (sx, sy), xytext=(0, 9), textcoords="offset points", ha="center", fontsize=8.0, fontweight="bold", color=p["text"])
        ax3.set_xlim(113, 194); ax3.set_ylim(220, 495)
        ax3.set_title("C. Acute BP Surge Triggers Silent Plaque Rupture", fontsize=9.6, fontweight="bold", pad=8)
        ax3.set_xlabel("Systolic Blood Pressure (mmHg)", fontsize=8.6)
        ax3.set_ylabel("Peak Fibrous-Cap Stress (kPa)", fontsize=8.6)
        ax3.legend(frameon=False, fontsize=7.4, loc="lower right")

        fig.suptitle("Eight-Attack Hostile Audit: Resolution Wall, Tandem Crosstalk, Calcium Blooming & BP Surge",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def main():
    res = json.load(open(os.path.join(RES_DIR, "coronary_physics_and_trial_results.json")))
    aud = json.load(open(os.path.join(RES_DIR, "hostile_audit_paper4.json")))
    df = pd.read_csv(os.path.join(RES_DIR, "virtual_10k_coronary_trial.csv"))
    save_both(make_fig1(res), "Fig1_glagov_rupture_paradox_and_imr_masking")
    save_both(make_fig2(res), "Fig2_real_clinical_discordance_and_combine_anchors")
    save_both(make_fig3(res, df), "Fig3_corophys_dual_axis_10k_benchmark")
    save_both(make_fig4(aud), "Fig4_hostile_audit_cta_wall_tandem_and_bp_surge")
    print("ALL 4 LIGHT + 4 DARK PAPER 4 FIGURES GENERATED.")


if __name__ == "__main__":
    main()
