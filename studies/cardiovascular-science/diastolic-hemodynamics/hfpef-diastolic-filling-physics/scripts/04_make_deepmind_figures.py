#!/usr/bin/env python3
"""
Paper 3 (HFpEF Diastolic Filling-Pressure Physics) — Script 04:
Generates 5 publication-grade DeepMind-styled Light (for PDF manuscript) and
Dark (for GitHub README) figures from real Akershus EchoXFlow data, published
Mayo Clinic invasive cohorts (N=764), coupled viscoelastic ODE simulations,
10,000-patient diagnostic trial, and 8-attack hostile audit results.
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

ROOT = "/Users/vii/Documents/papers/project 1/hfpef-diastolic-filling-physics"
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
            "amber": "#D97706", "purple": "#7C3AED", "slate": "#64748B", "green": "#059669",
        }
    return {
        "bg": "#0B1120", "panel": "#111827", "text": "#F8FAFC", "muted": "#94A3B8",
        "grid": "#1E293B", "spine": "#334155",
        "blue": "#60A5FA", "teal": "#2DD4BF", "coral": "#F87171",
        "amber": "#FBBF24", "purple": "#A78BFA", "slate": "#94A3B8", "green": "#34D399",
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


def load_all():
    ode = json.load(open(os.path.join(RES_DIR, "diastolic_ode_and_dfpi_results.json")))
    aud = json.load(open(os.path.join(RES_DIR, "hostile_audit_paper3.json")))
    df10k = pd.read_csv(os.path.join(RES_DIR, "virtual_10k_diastolic_trial.csv"))
    df_ex = pd.read_csv(os.path.join(RES_DIR, "echoxflow_real_diastolic_cohort.csv"))
    ex_sum = json.load(open(os.path.join(RES_DIR, "echoxflow_real_diastolic_summary.json")))
    return ode, aud, df10k, df_ex, ex_sum


def make_fig1(ode):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.5, 4.7))
        gs = GridSpec(1, 3, width_ratios=[1.1, 1.05, 1.15], wspace=0.30)

        # Panel A: Theorem 1 Pericardial Restraint Sweep
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        sw = ode["trial_metrics"]["restraint_sweep"]
        px = [r["P_ext_mmHg"] for r in sw]
        ax1.plot(px, [r["PCWP_true_mmHg"] for r in sw], color=p["text"], lw=2.3, marker="o", ms=4, label="True invasive PCWP")
        ax1.plot(px, [r["DFPI_mmHg"] for r in sw], color=p["teal"], lw=2.2, ls="-", marker="s", ms=3.8, label="Physics D-FPI")
        ax1.plot(px, [r["Nagueh_PCWP_mmHg"] for r in sw], color=p["coral"], lw=2.1, ls="--", marker="^", ms=4, label="Classic E/e' (Nagueh)")
        ax1.axhline(15.0, color=p["amber"], lw=1.1, ls=":", label="HFpEF rest threshold (15 mmHg)")
        ax1.set_title("A. Theorem 1: Pericardial Restraint Blindness", fontsize=10, fontweight="bold", pad=8)
        ax1.set_xlabel("External Pericardial / RA Pressure $P_{\\mathrm{ext}}$ (mmHg)", fontsize=8.8)
        ax1.set_ylabel("Filling Pressure (mmHg)", fontsize=8.8)
        ax1.legend(frameon=False, fontsize=7.5, loc="upper left")

        # Panel B: Real Published Mayo Clinic 9-Group Validation (N=764)
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        grps = ode["trial_metrics"]["mayo_validation"]["groups"]
        true_v = np.array([g["PCWP_rest_true"] for g in grps])
        nag_v = np.array([g["Nagueh_Ee_est"] for g in grps])
        dfp_v = np.array([g["DFPI_rest_est"] for g in grps])
        lo, hi = 5, 22
        ax2.plot([lo, hi], [lo, hi], color=p["muted"], lw=1.1, ls=":", label="Identity ($y=x$)")
        ax2.scatter(true_v, nag_v, color=p["coral"], s=58, marker="^", alpha=0.85,
                    label=f"Classic E/e' (MAE {ode['trial_metrics']['mayo_validation']['MAE_Nagueh_mmHg']:.2f} mmHg)")
        ax2.scatter(true_v, dfp_v, color=p["blue"], s=62, marker="o", alpha=0.92,
                    label=f"Physics D-FPI (MAE {ode['trial_metrics']['mayo_validation']['MAE_DFPI_mmHg']:.2f} mmHg)")
        for g in grps:
            if g["group"] in ("Obese_HFpEF", "HFpEF_PermAF", "NCD_Control"):
                short = g["group"].replace("Obese_HFpEF", "Obese").replace("HFpEF_PermAF", "Perm-AF").replace("NCD_Control", "Control")
                ax2.annotate(short, (g["PCWP_rest_true"], g["DFPI_rest_est"]),
                             xytext=(4, -10), textcoords="offset points", fontsize=7.2, color=p["text"])
        ax2.set_xlim(lo, hi); ax2.set_ylim(lo, hi)
        ax2.set_title("B. Mayo Invasive Cohorts (9 Groups, N=764)", fontsize=10, fontweight="bold", pad=8)
        ax2.set_xlabel("Invasive Cath Resting PCWP (mmHg)", fontsize=8.8)
        ax2.set_ylabel("Non-Invasive Estimated PCWP (mmHg)", fontsize=8.8)
        ax2.legend(frameon=False, fontsize=7.5, loc="upper left")

        # Panel C: Coupled ODE Diastolic Pressure-Velocity Waveforms (Control vs Obese HFpEF)
        ax3 = fig.add_subplot(gs[0, 2])
        style_ax(ax3, p)
        wc = ode["ode_archetypes"]["Healthy_Control"]["waveforms_rest"]
        wo = ode["ode_archetypes"]["Obese_Pericardial_HFpEF"]["waveforms_rest"]
        woe = ode["ode_archetypes"]["Obese_Pericardial_HFpEF"]["waveforms_ex20w"]
        ax3.plot(wc["t_ms"], wc["P_la_mmHg"], color=p["teal"], lw=2.0, label="Control $P_{\\mathrm{LA}}$ (Rest)")
        ax3.plot(wc["t_ms"], wc["P_lv_mmHg"], color=p["teal"], lw=1.3, ls="--", alpha=0.75, label="Control $P_{\\mathrm{LV}}$ (Rest)")
        ax3.plot(wo["t_ms"], wo["P_la_mmHg"], color=p["amber"], lw=2.1, label="Obese HFpEF $P_{\\mathrm{LA}}$ (Rest)")
        ax3.plot(woe["t_ms"], woe["P_la_mmHg"], color=p["coral"], lw=2.2, label="Obese HFpEF $P_{\\mathrm{LA}}$ (20W Ex)")
        ax3.axhline(15.0, color=p["muted"], lw=0.9, ls=":")
        ax3.axhline(25.0, color=p["coral"], lw=0.9, ls=":")
        ax3.set_title("C. Coupled LA–LV–Pericardium Diastolic ODE", fontsize=10, fontweight="bold", pad=8)
        ax3.set_xlabel("Diastolic Time from MVO (ms)", fontsize=8.8)
        ax3.set_ylabel("Chamber Pressure (mmHg)", fontsize=8.8)
        ax3.set_ylim(0, 38)
        ax3.legend(frameon=False, fontsize=7.3, loc="upper right")

        fig.suptitle("First-Principles Viscoelastic Diastolic Mechanics & External Restraint Blindness",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def make_fig2(df_ex, ex_sum):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.5, 4.6))
        gs = GridSpec(1, 3, width_ratios=[1.05, 1.05, 1.05], wspace=0.30)

        # Panel A: Clinical E/e' distribution and gray zone in real Akershus hospital exams
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        ee = df_ex["Ee_med"].clip(3, 28)
        ax1.axvspan(8, 14, color=p["amber"], alpha=0.18, label=f"Gray zone 8–14 ({ex_sum['pct_in_gray_zone_8_14']:.1f}%)")
        ax1.hist(ee, bins=22, color=p["blue"], alpha=0.82, edgecolor=p["bg"], lw=0.6)
        ax1.axvline(8, color=p["teal"], ls="--", lw=1.3)
        ax1.axvline(14, color=p["coral"], ls="--", lw=1.3, label="ASE cutoff (14)")
        ax1.set_title(f"A. Real Akershus EchoXFlow (n={ex_sum['n_exams_parsed']})", fontsize=10, fontweight="bold", pad=8)
        ax1.set_xlabel("Multi-Beat Calibrated $E/e'$ Ratio", fontsize=8.8)
        ax1.set_ylabel("Hospital Exams (count)", fontsize=8.8)
        ax1.legend(frameon=False, fontsize=7.5, loc="upper right")

        # Panel B: Non-Simultaneous Single-Beat E/e' Range vs Median E/e' (Theorem 5)
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        cross14 = df_ex["crosses_14"].astype(bool)
        ax2.scatter(df_ex.loc[~cross14, "Ee_med"], df_ex.loc[~cross14, "Ee_pair_range"],
                    color=p["teal"], s=28, alpha=0.75, label="Consistent across beats")
        ax2.scatter(df_ex.loc[cross14, "Ee_med"], df_ex.loc[cross14, "Ee_pair_range"],
                    color=p["coral"], s=42, marker="D", alpha=0.92,
                    label=f"Crosses E/e'=14 ({ex_sum['pct_single_beat_crosses_14']:.1f}%)")
        ax2.axvline(14, color=p["coral"], ls=":", lw=1.1)
        ax2.set_title("B. Theorem 5: Non-Simultaneous Beat Spread", fontsize=10, fontweight="bold", pad=8)
        ax2.set_xlabel("Multi-Beat Median $E/e'$", fontsize=8.8)
        ax2.set_ylabel("All-Beat Pairing Range (max − min $E/e'$)", fontsize=8.8)
        ax2.set_xlim(3, 28)
        ax2.legend(frameon=False, fontsize=7.5, loc="upper left")

        # Panel C: Septal vs Lateral Annular Velocity Divergence (Theorem 4)
        ax3 = fig.add_subplot(gs[0, 2])
        style_ax(ax3, p)
        sub2 = df_ex[df_ex["n_tdi_recs"] >= 2].copy()
        ax3.plot([2, 20], [2, 20], color=p["muted"], ls=":", lw=1.1, label="Symmetric ($e'_{\\mathrm{low}} = e'_{\\mathrm{high}}$)")
        ax3.plot([2, 20], [2 * 1.45, 20 * 1.45], color=p["coral"], ls="--", lw=1.1, label="45% tethering threshold")
        ax3.scatter(sub2["ep_low_cms"], sub2["ep_high_cms"], color=p["purple"], s=32, alpha=0.82)
        ax3.set_xlim(2, 18); ax3.set_ylim(2, 22)
        ax3.set_title(f"C. Regional Annular Divergence (Med {ex_sum['median_ep_septal_lateral_div_pct']:.1f}%)",
                      fontsize=10, fontweight="bold", pad=8)
        ax3.set_xlabel("Lower Annular Site $e'$ (cm/s)", fontsize=8.8)
        ax3.set_ylabel("Higher Annular Site $e'$ (cm/s)", fontsize=8.8)
        ax3.legend(frameon=False, fontsize=7.5, loc="upper left")

        fig.suptitle("Real-World Clinical Doppler Pixel Audit: Akershus University Hospital EchoXFlow",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def make_fig3(ode, df10k):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.8, 4.8))
        gs = GridSpec(1, 3, width_ratios=[1.05, 1.05, 1.10], wspace=0.30)

        sample = df10k.sample(1500, random_state=42)
        tm = ode["trial_metrics"]["resting_PCWP_estimation"]

        # Panel A: Classic Nagueh E/e' vs True PCWP
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        ax1.plot([4, 34], [4, 34], color=p["muted"], ls=":", lw=1.1)
        colors_map = {
            "NCD_Control": p["teal"], "Early_Euvolemic_HFpEF": p["amber"],
            "Overt_NonObese_HFpEF": p["blue"], "Obese_Pericardial_HFpEF": p["purple"],
            "LA_Myopathy_AFib_HFpEF": p["coral"], "MAC_Tethered_Control": p["slate"],
        }
        for ph, col in colors_map.items():
            s = sample[sample["pheno"] == ph]
            ax1.scatter(s["PCWP_rest_true"], s["Nagueh_PCWP"].clip(4, 36), s=9, alpha=0.45, color=col,
                        label=ph.replace("_", " ").replace("Control", "Ctrl"))
        ax1.set_xlim(4, 32); ax1.set_ylim(4, 36)
        ax1.set_title(f"A. Classic $E/e'$ (r={tm['Nagueh_Ee_r']:.3f}, MAE={tm['Nagueh_Ee_MAE_mmHg']:.2f})",
                      fontsize=9.6, fontweight="bold", pad=8)
        ax1.set_xlabel("True Invasive PCWP (mmHg)", fontsize=8.8)
        ax1.set_ylabel("Nagueh $1.9+1.24(E/e')$ (mmHg)", fontsize=8.8)
        ax1.legend(frameon=True, facecolor=p["bg"], edgecolor=p["spine"], framealpha=0.88, fontsize=6.5, loc="upper right", markerscale=1.5)

        # Panel B: Physics D-FPI vs True PCWP
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        ax2.plot([4, 34], [4, 34], color=p["muted"], ls=":", lw=1.1)
        for ph, col in colors_map.items():
            s = sample[sample["pheno"] == ph]
            ax2.scatter(s["PCWP_rest_true"], s["DFPI_rest"].clip(4, 36), s=9, alpha=0.45, color=col)
        ax2.set_xlim(4, 32); ax2.set_ylim(4, 32)
        ax2.set_title(f"B. Physics D-FPI (r={tm['DFPI_r']:.3f}, MAE={tm['DFPI_MAE_mmHg']:.2f})",
                      fontsize=9.6, fontweight="bold", pad=8)
        ax2.set_xlabel("True Invasive PCWP (mmHg)", fontsize=8.8)
        ax2.set_ylabel("Physics-Corrected D-FPI (mmHg)", fontsize=8.8)

        # Panel C: ROC Curves for Invasive Resting PCWP >= 15 and Overall HFpEF (Rest+Exercise)
        ax3 = fig.add_subplot(gs[0, 2])
        style_ax(ax3, p)
        y_rest = df10k["elevated_rest_pcwp"].values
        y_hf = df10k["hfpef_cath_true"].values
        for y, sc, lbl, col, ls in [
            (y_rest, df10k["Ee_meas"], f"Rest $E/e'$ → Rest PCWP≥15 ({roc_auc_score(y_rest, df10k['Ee_meas']):.3f})", p["coral"], "--"),
            (y_rest, df10k["DFPI_rest"], f"Rest D-FPI → Rest PCWP≥15 ({roc_auc_score(y_rest, df10k['DFPI_rest']):.3f})", p["blue"], "-"),
            (y_hf, df10k["Ee_meas"], f"Rest $E/e'$ → All HFpEF ({roc_auc_score(y_hf, df10k['Ee_meas']):.3f})", p["amber"], ":"),
            (y_hf, df10k["Ex_pred_20W"], f"20W D-FPI → All HFpEF ({roc_auc_score(y_hf, df10k['Ex_pred_20W']):.3f})", p["teal"], "-"),
        ]:
            fpr, tpr, _ = roc_curve(y, sc)
            ax3.plot(fpr, tpr, color=col, ls=ls, lw=2.0, label=lbl)
        ax3.plot([0, 1], [0, 1], color=p["muted"], lw=0.8, ls=":")
        ax3.set_title("C. Diagnostic ROC (N=10,000 Virtual Cath Trial)", fontsize=9.6, fontweight="bold", pad=8)
        ax3.set_xlabel("False Positive Rate (1 − Specificity)", fontsize=8.8)
        ax3.set_ylabel("True Positive Rate (Sensitivity)", fontsize=8.8)
        ax3.legend(frameon=False, fontsize=7.0, loc="lower right")

        fig.suptitle("10,000-Patient Virtual Catheterization Benchmark: Classic E/e' vs. Physics D-FPI",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def make_fig4(aud):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.8, 4.8))
        gs = GridSpec(1, 3, width_ratios=[1.15, 1.0, 1.15], wspace=0.33)

        # Panel A: Component Ablation Audit (Attack 8)
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        abl = aud["attack8_component_ablation"]
        order = [
            ("Full_DFPI", "Full D-FPI"),
            ("Minus_DT_Stiffness", "− DT Stiffness"),
            ("Minus_LA_Stiffness", "− LA Stiffness"),
            ("Minus_MAC_Guard", "− MAC Guard"),
            ("Minus_Pericardial_Restraint", "− Pericardial $P_{\\mathrm{ext}}$"),
            ("Baseline_Classic_Ee", "Classic $E/e'$"),
        ]
        y_pos = np.arange(len(order))
        maes = [abl[k]["MAE"] for k, _ in order]
        cols = [p["teal"], p["blue"], p["blue"], p["amber"], p["purple"], p["coral"]]
        bars = ax1.barh(y_pos, maes, color=cols, height=0.62, alpha=0.88)
        ax1.set_yticks(y_pos)
        ax1.set_yticklabels([lbl for _, lbl in order], fontsize=8.0)
        ax1.invert_yaxis()
        for bar, v in zip(bars, maes):
            ax1.text(v + 0.12, bar.get_y() + bar.get_height() / 2, f"{v:.2f}", va="center", fontsize=8.0, color=p["text"])
        ax1.set_xlim(0, max(maes) + 1.2)
        ax1.set_title("A. Ablation Audit: MAE vs. Invasive PCWP", fontsize=9.8, fontweight="bold", pad=8)
        ax1.set_xlabel("Mean Absolute Error (mmHg)", fontsize=8.8)

        # Panel B: Theorem 7 Euvolemic Resting Ceiling vs 20W Provocation (Attack 4)
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        a4 = aud["attack4_euvolemic_rest_identifiability_ceiling"]
        labels4 = ["Rest\n$E/e'$", "Rest\nCath", "Rest\nD-FPI", "Rest Stiff\nReserve", "20W Ex\nD-FPI"]
        vals4 = [
            a4["AUROC_rest_Ee"], a4["AUROC_invasive_rest_PCWP_alone"],
            a4["AUROC_rest_DFPI"], a4["AUROC_rest_stiffness_ExPred"],
            a4["AUROC_20W_supine_exercise_DFPI"],
        ]
        cols4 = [p["coral"], p["slate"], p["blue"], p["amber"], p["teal"]]
        x4 = np.arange(len(labels4))
        b4 = ax2.bar(x4, vals4, color=cols4, width=0.58, alpha=0.90)
        for bar, v in zip(b4, vals4):
            ax2.text(bar.get_x() + bar.get_width() / 2, v + 0.015, f"{v:.3f}", ha="center", fontsize=7.8, color=p["text"])
        ax2.set_ylim(0.5, 1.05)
        ax2.set_xticks(x4); ax2.set_xticklabels(labels4, fontsize=7.8)
        ax2.set_title("B. Theorem 7: Euvolemic Rest Ceiling", fontsize=9.8, fontweight="bold", pad=8)
        ax2.set_ylabel("AUROC (Early HFpEF vs Control, Rest PCWP<15)", fontsize=8.3)

        # Panel C: Hostile Audit Remediations (MAC FP, Tachy Fusion FP, Obese Sensitivity)
        ax3 = fig.add_subplot(gs[0, 2])
        style_ax(ax3, p)
        a1 = aud["attack1_obese_pericardial_ivc_noise"]
        a2 = aud["attack2_mac_tethering_false_positives"]
        a6 = aud["attack6_tachycardia_ea_fusion"]
        cats = ["Obese HFpEF\nSensitivity", "MAC Ctrl\nFalse Pos", "Tachy Fusion\nFalse Pos"]
        before = [a1["Ee_gt14_sensitivity_pct"], a2["classic_Ee_gt14_false_positive_pct"], a6["raw_DFPI_false_positive_under_fusion_pct"]]
        after = [a1["DFPI_ge15_sensitivity_pct"], a2["MAC_guarded_DFPI_ge15_false_positive_pct"], a6["fusion_safe_DFPI_false_positive_pct"]]
        x3 = np.arange(len(cats))
        w = 0.34
        b_bef = ax3.bar(x3 - w / 2, before, width=w, color=p["coral"], alpha=0.85, label="Unremediated / Classic")
        b_aft = ax3.bar(x3 + w / 2, after, width=w, color=p["teal"], alpha=0.90, label="Remediated D-FPI")
        for bar, v in zip(b_bef, before):
            ax3.text(bar.get_x() + bar.get_width() / 2, v + 1.8, f"{v:.1f}%", ha="center", fontsize=7.5, color=p["text"])
        for bar, v in zip(b_aft, after):
            ax3.text(bar.get_x() + bar.get_width() / 2, v + 1.8, f"{v:.1f}%", ha="center", fontsize=7.5, color=p["text"])
        ax3.set_ylim(0, 92)
        ax3.set_xticks(x3); ax3.set_xticklabels(cats, fontsize=8.0)
        ax3.set_title("C. Hostile Audit Failure Modes & Fixes", fontsize=9.8, fontweight="bold", pad=8)
        ax3.set_ylabel("Rate (%)", fontsize=8.8)
        ax3.legend(frameon=False, fontsize=7.5, loc="upper right")

        fig.suptitle("Eight-Attack Hostile Audit: Ablation Proof, Euvolemic Ceiling, and Safety Guards",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def make_fig5(df10k):
    def _build(p, dark):
        fig = plt.figure(figsize=(12.2, 4.7))
        gs = GridSpec(1, 2, width_ratios=[1.2, 1.0], wspace=0.28)

        # Panel A: 2D Clinical Decision Phase Map (Rest D-FPI vs LA Reservoir Strain)
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        sub = df10k.sample(1800, random_state=7)
        c_ctrl = sub[sub["hfpef_cath_true"] == 0]
        c_euv = sub[(sub["hfpef_cath_true"] == 1) & (sub["PCWP_rest_true"] < 15.0)]
        c_ov = sub[(sub["hfpef_cath_true"] == 1) & (sub["PCWP_rest_true"] >= 15.0)]
        ax1.scatter(c_ctrl["DFPI_rest"], c_ctrl["LA_strain_meas"], color=p["teal"], s=11, alpha=0.45, label="Non-HFpEF Control")
        ax1.scatter(c_euv["DFPI_rest"], c_euv["LA_strain_meas"], color=p["amber"], s=13, alpha=0.55, label="Euvolemic Exercise HFpEF")
        ax1.scatter(c_ov["DFPI_rest"], c_ov["LA_strain_meas"], color=p["coral"], s=11, alpha=0.45, label="Overt Rest HFpEF (PCWP≥15)")
        ax1.axvline(15.0, color=p["coral"], ls="--", lw=1.4)
        ax1.axvline(11.5, color=p["amber"], ls=":", lw=1.2)
        ax1.axhline(26.0, color=p["purple"], ls="--", lw=1.1)
        ax1.text(6.0, 44.0, "Low Risk\n(Rule Out)", fontsize=7.8, fontweight="bold", color=p["teal"],
                 bbox=dict(boxstyle="round,pad=0.25", fc=p["bg"], ec="none", alpha=0.82))
        ax1.text(11.7, 10.5, "Stress Zone\n→ 20W Echo", fontsize=7.8, fontweight="bold", color=p["amber"],
                 bbox=dict(boxstyle="round,pad=0.25", fc=p["bg"], ec="none", alpha=0.82))
        ax1.text(20.6, 35.5, "High Rest PCWP\n(Rule In)", fontsize=7.8, fontweight="bold", color=p["coral"],
                 bbox=dict(boxstyle="round,pad=0.25", fc=p["bg"], ec="none", alpha=0.82))
        ax1.set_xlim(5, 28); ax1.set_ylim(7, 49)
        ax1.set_title("A. Clinical Phase Map: Rest D-FPI vs. LA Compliance", fontsize=10, fontweight="bold", pad=8)
        ax1.set_xlabel("Resting D-FPI (mmHg)", fontsize=8.8)
        ax1.set_ylabel("LA Reservoir Strain $\\varepsilon_{\\mathrm{LA}}$ (%)", fontsize=8.8)
        ax1.legend(frameon=True, facecolor=p["bg"], edgecolor=p["spine"], framealpha=0.90, fontsize=7.3, loc="upper right", markerscale=1.5)

        # Panel B: Gray-Zone Collapse Across Methods
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        methods = ["Classic $E/e'$\n(Gray 8–14)", "2016 ASE/EACVI\n(Indeterminate)", "Rest D-FPI\n(13.5–16.5)", "D-FPI +\n20W Stress"]
        gray_pct = [
            float(df10k["Ee_gray_8_14"].mean() * 100.0),
            float((df10k["ASE_call"] == -1).mean() * 100.0),
            float(((df10k["DFPI_rest"] >= 13.5) & (df10k["DFPI_rest"] <= 16.5)).mean() * 100.0),
            float(((df10k["Ex_pred_20W"] >= 23.0) & (df10k["Ex_pred_20W"] <= 27.0)).mean() * 100.0),
        ]
        cols = [p["coral"], p["amber"], p["blue"], p["teal"]]
        x = np.arange(len(methods))
        bars = ax2.bar(x, gray_pct, color=cols, width=0.56, alpha=0.90)
        for bar, v in zip(bars, gray_pct):
            ax2.text(bar.get_x() + bar.get_width() / 2, v + 1.1, f"{v:.1f}%", ha="center", fontsize=8.4, fontweight="bold", color=p["text"])
        ax2.set_ylim(0, 56)
        ax2.set_xticks(x); ax2.set_xticklabels(methods, fontsize=8.0)
        ax2.set_title("B. Indeterminate Gray-Zone Collapse", fontsize=10, fontweight="bold", pad=8)
        ax2.set_ylabel("Indeterminate / Gray-Zone Share (%)", fontsize=8.8)

        fig.suptitle("Non-Invasive Clinical Routing Architecture & Indeterminate Zone Reduction",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def main():
    ode, aud, df10k, df_ex, ex_sum = load_all()
    save_both(make_fig1(ode), "Fig1_pericardial_restraint_and_mayo_validation")
    save_both(make_fig2(df_ex, ex_sum), "Fig2_real_echoxflow_diastolic_audit")
    save_both(make_fig3(ode, df10k), "Fig3_dfpi_vs_ee_10k_benchmark")
    save_both(make_fig4(aud), "Fig4_hostile_audit_ablation_and_euvolemic_ceiling")
    save_both(make_fig5(df10k), "Fig5_clinical_phase_map_and_gray_zone_collapse")
    print("ALL 5 LIGHT + 5 DARK PAPER 3 FIGURES GENERATED.")


if __name__ == "__main__":
    main()
