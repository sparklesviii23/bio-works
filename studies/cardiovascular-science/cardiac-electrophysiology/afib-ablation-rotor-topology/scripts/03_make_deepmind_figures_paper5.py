#!/usr/bin/env python3
"""
Paper 5 (AFib Ablation Topology & Fibrosis Bifurcation) — Script 03:
Generates 4 DeepMind-styled Light & Dark figures, including REAL 2D cardiac
reaction–diffusion wavefront voltage maps (rotors, iatrogenic gap flutter,
and TopoAblate clean extinction!).
"""

import os
import json
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.gridspec import GridSpec

ROOT = "/Users/vii/Documents/papers/project 1/afib-ablation-rotor-topology"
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
    ax.tick_params(colors=p["text"], labelsize=8.4)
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


def make_fig1(frames):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.6, 4.1))
        gs = GridSpec(1, 4, wspace=0.16)
        anat = frames["anat_mask"]
        fcore = frames["fib_core"]
        fbz = frames["fib_bz"]

        panels = [
            ("A. No Ablation (Utah III)\nSustained Fibrotic Rotor", frames["u_noabl"], np.zeros_like(anat)),
            ("B. PVI Alone\nExtra-PV Rotor Persists", frames["u_pvi"], frames["abl_pvi"]),
            ("C. Incomplete Line Gap\nIatrogenic Gap Flutter", frames["u_gap"], frames["abl_gap"]),
            ("D. TopoAblate (Anchored)\nClean Wave Extinction", frames["u_topo"], frames["abl_topo"]),
        ]
        for idx, (title, u, abl) in enumerate(panels):
            ax = fig.add_subplot(gs[0, idx])
            # Composite RGB image: voltage u in inferno/plasma, scar/abl in bright white-slate, PVs in dark slate
            cmap = plt.get_cmap("magma" if dark else "inferno")
            rgb = cmap(np.clip(u, 0, 1))[:, :, :3].copy()
            # Tint fibrotic border zone subtly teal/cyan where u is resting
            bz_rest = fbz & (u < 0.25)
            rgb[bz_rest] = 0.65 * rgb[bz_rest] + 0.35 * np.array([0.20, 0.55, 0.65])
            rgb[fcore] = np.array([0.32, 0.38, 0.46])
            rgb[anat] = np.array([0.09, 0.12, 0.18]) if dark else np.array([0.82, 0.86, 0.90])
            rgb[abl] = np.array([0.92, 0.95, 1.0]) if dark else np.array([0.12, 0.16, 0.24])
            ax.imshow(rgb, origin="lower")
            ax.set_title(title, fontsize=9.2, fontweight="bold", color=p["text"], pad=6)
            ax.set_xticks([]); ax.set_yticks([])
            for sp in ax.spines.values():
                sp.set_color(p["spine"]); sp.set_linewidth(0.8)

        fig.suptitle("2D Cardiac Monodomain PDE Wavefronts in Utah Stage III Fibrosis (25% LGE-MRI Burden)",
                     fontsize=11.3, fontweight="bold", color=p["text"], y=1.04)
        return fig
    return _build


def make_fig2(res, df_pde):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.6, 4.7))
        gs = GridSpec(1, 3, width_ratios=[1.2, 1.05, 1.0], wspace=0.32)

        # Panel A: 160-Run PDE Sustained Re-entry by Utah Stage & Strategy
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        stages = ["Utah_I_lt10pct", "Utah_II_10_20pct", "Utah_III_20_30pct", "Utah_IV_gt30pct"]
        st_lbls = ["Utah I\n(<10%)", "Utah II\n(10–20%)", "Utah III\n(20–30%)", "Utah IV\n(>30%)"]
        x = np.arange(4); w = 0.19
        piv = res["pde_160_pivot_reentry_pct"]
        for k, (strat, lbl, col) in enumerate([
            ("pvi_only", "PVI Only", p["blue"]),
            ("pvi_floating", "PVI + Floating Scar", p["purple"]),
            ("pvi_incomplete", "PVI + Gap Line", p["coral"]),
            ("topo_ablate", "TopoAblate", p["teal"]),
        ]):
            vals = [piv[strat][s] for s in stages]
            ax1.bar(x + (k - 1.5) * w, vals, width=w, color=col, alpha=0.90, label=lbl)
        ax1.set_xticks(x); ax1.set_xticklabels(st_lbls, fontsize=8.0)
        ax1.set_ylim(0, 118)
        ax1.set_title("A. 160-Run 2D PDE Substrate Re-entry Rate", fontsize=9.8, fontweight="bold", pad=8)
        ax1.set_ylabel("Sustained Arrhythmia (%)", fontsize=8.6)
        ax1.legend(frameon=True, facecolor=p["bg"], edgecolor=p["spine"], framealpha=0.90, fontsize=7.2, loc="upper left", ncol=2)

        # Panel B: DECAAF Clinical Calibration (Observed vs PDE-Predicted PVI vs TopoAblate)
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        dec = res["decaaf_utah_validation"]
        ax2.plot(x, [d["DECAAF_obs_relapse_pct"] for d in dec], color=p["text"], lw=2.3, marker="o", ms=6, label="DECAAF Obs PVI (N=260)")
        ax2.plot(x, [d["Pred_PVI_1yr_relapse_pct"] for d in dec], color=p["coral"], lw=2.1, ls="--", marker="s", ms=5, label="PDE-Pred PVI 1-Yr")
        ax2.plot(x, [d["Pred_TopoAblate_1yr_relapse_pct"] for d in dec], color=p["teal"], lw=2.2, ls="-", marker="^", ms=5.5, label="PDE-Pred TopoAblate")
        ax2.set_xticks(x); ax2.set_xticklabels(st_lbls, fontsize=8.0)
        ax2.set_ylim(0, 62)
        ax2.set_title("B. DECAAF Utah I–IV 1-Year Relapse Fit", fontsize=9.8, fontweight="bold", pad=8)
        ax2.set_ylabel("1-Year AF/AT Recurrence (%)", fontsize=8.6)
        ax2.legend(frameon=False, fontsize=7.3, loc="upper left")

        # Panel C: Landmark Multi-Center RCTs Explained by Theorems 3–7
        ax3 = fig.add_subplot(gs[0, 2])
        style_ax(ax3, p)
        ct = res["clinical_trials"]
        lbl3 = ["STAR\nPVI", "STAR\n+Lines", "DECAAF2\nPVI", "DECAAF2\n+MRI", "VENUS\nPVI", "VENUS\n+VOM"]
        val3 = [
            ct["STAR_AF_II_NEJM_2015"]["PVI_freedom_pct"], ct["STAR_AF_II_NEJM_2015"]["PVI_Lines_freedom_pct"],
            100.0 - ct["DECAAF_II_JAMA_2022"]["PVI_relapse_pct"], 100.0 - ct["DECAAF_II_JAMA_2022"]["PVI_MRI_relapse_pct"],
            ct["VENUS_Marshall_JAMA_2020"]["PVI_freedom_pct"], ct["VENUS_Marshall_JAMA_2020"]["PVI_VOM_freedom_pct"],
        ]
        col3 = [p["blue"], p["coral"], p["blue"], p["amber"], p["blue"], p["teal"]]
        x3 = np.arange(len(lbl3))
        b3 = ax3.bar(x3, val3, color=col3, width=0.58, alpha=0.90)
        for b, v in zip(b3, val3):
            ax3.text(b.get_x() + b.get_width()/2, v + 1.3, f"{v:.0f}%", ha="center", fontsize=7.4, fontweight="bold", color=p["text"])
        ax3.set_ylim(0, 72)
        ax3.set_xticks(x3); ax3.set_xticklabels(lbl3, fontsize=7.2)
        ax3.set_title("C. Landmark RCTs Explained (N=1,775)", fontsize=9.8, fontweight="bold", pad=8)
        ax3.set_ylabel("1-Year AF/AT Freedom (%)", fontsize=8.6)

        fig.suptitle("Fibrosis Percolation Bifurcation, DECAAF Validation, and Multi-Center RCT Synthesis",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def make_fig3(aud):
    def _build(p, dark):
        fig = plt.figure(figsize=(13.6, 4.7))
        gs = GridSpec(1, 3, width_ratios=[1.1, 1.05, 1.05], wspace=0.33)

        # Panel A: Theorem 7 Stiff Left-Atrial Syndrome Compliance Tradeoff (DECAAF II Harm Bound)
        ax1 = fig.add_subplot(gs[0, 0])
        style_ax(ax1, p)
        sw = aud["attack4_stiff_la_syndrome_tradeoff"]["scar_sweep"]
        sc = [r["total_scar_pct"] for r in sw]
        ax1.axvspan(35, 57, color=p["coral"], alpha=0.14, label="Stiff-LA danger zone (>35%)")
        ax1.plot(sc, [r["LA_Vwave_rest_mmHg"] for r in sw], color=p["blue"], lw=2.2, marker="o", ms=4.5, label="Resting LA V-wave")
        ax1.plot(sc, [r["LA_Vwave_ex_mmHg"] for r in sw], color=p["coral"], lw=2.3, marker="s", ms=4.5, label="Exercise LA V-wave")
        ax1.axhline(25.0, color=p["text"], ls=":", lw=1.2, label="Exercise PCWP/V-wave 25 mmHg")
        ax1.set_title("A. Theorem 7: Stiff-LA Scar Tradeoff", fontsize=9.8, fontweight="bold", pad=8)
        ax1.set_xlabel("Total Left-Atrial Scar: Fibrosis + Ablation (%)", fontsize=8.6)
        ax1.set_ylabel("Peak Systolic LA V-Wave (mmHg)", fontsize=8.6)
        ax1.legend(frameon=False, fontsize=7.2, loc="upper left")

        # Panel B: 3D Endo–Epi Marshall Bypass (Attack 3) & Vagal ERP Shortening (Attack 2)
        ax2 = fig.add_subplot(gs[0, 1])
        style_ax(ax2, p)
        a3 = aud["attack3_3d_epicardial_marshall_bypass"]
        a2 = aud["attack2_vagal_erp_shortening"]
        lbl2 = ["3D Endo-Only\n(Marshall)", "3D + VOM\nEthanol", "Vagal Surge\nPVI Only", "Vagal Surge\nTopoAblate"]
        val2 = [
            a3["endocardial_only_with_Marshall_bridge"]["max_distal_voltage"] * 100.0,
            a3["endocardial_plus_VOM_ethanol_block"]["max_distal_voltage"] * 100.0,
            a2["PVI_only_vagal_relapse_pct"],
            a2["TopoAblate_vagal_relapse_pct"],
        ]
        col2 = [p["coral"], p["teal"], p["amber"], p["blue"]]
        x2 = np.arange(4)
        b2 = ax2.bar(x2, val2, color=col2, width=0.56, alpha=0.90)
        for b, v in zip(b2, val2):
            ax2.text(b.get_x() + b.get_width()/2, v + 2.0, f"{v:.0f}%", ha="center", fontsize=8.0, fontweight="bold", color=p["text"])
        ax2.set_ylim(0, 114)
        ax2.set_xticks(x2); ax2.set_xticklabels(lbl2, fontsize=7.6)
        ax2.set_title("B. 3D Marshall Bypass & Vagal Relapse Audit", fontsize=9.8, fontweight="bold", pad=8)
        ax2.set_ylabel("Breakthrough Voltage / Relapse Rate (%)", fontsize=8.6)

        # Panel C: LGE-MRI ±0.5 SD Threshold Migration (Attack 5) & Overall Strategy Ablation (Attack 6)
        ax3 = fig.add_subplot(gs[0, 2])
        style_ax(ax3, p)
        a6 = aud["attack6_strategy_ablation_160_runs"]
        a5 = aud["attack5_lge_mri_threshold_uncertainty"]
        lbl3 = ["PVI\nOnly", "PVI +\nFloating", "PVI +\nGap Line", "Excess\nBox", "Topo-\nAblate"]
        val3 = [
            a6["PVI_only_reentry_pct"], a6["PVI_floating_island_reentry_pct"],
            a6["PVI_incomplete_gap_flutter_pct"], a6["PVI_excess_box_reentry_pct"],
            a6["TopoAblate_reentry_pct"],
        ]
        col3 = [p["blue"], p["purple"], p["coral"], p["amber"], p["teal"]]
        x3 = np.arange(5)
        b3 = ax3.bar(x3, val3, color=col3, width=0.58, alpha=0.90)
        for b, v in zip(b3, val3):
            ax3.text(b.get_x() + b.get_width()/2, v + 2.0, f"{v:.0f}%", ha="center", fontsize=7.8, fontweight="bold", color=p["text"])
        ax3.set_ylim(0, 112)
        ax3.set_xticks(x3); ax3.set_xticklabels(lbl3, fontsize=7.6)
        ax3.set_title(f"C. 160-Run Ablation (MRI Shift {a5['stage_migration_minus_0p5SD_pct']:.0f}%)", fontsize=9.5, fontweight="bold", pad=8)
        ax3.set_ylabel("Pooled Sustained Re-entry (%)", fontsize=8.6)

        fig.suptitle("Seven-Attack Hostile Audit: Stiff-LA Bound, 3D Marshall Bypass, Vagal Relapse & MRI Drift",
                     fontsize=11.5, fontweight="bold", color=p["text"], y=1.02)
        return fig
    return _build


def main():
    res = json.load(open(os.path.join(RES_DIR, "afib_pde_and_clinical_results.json")))
    aud = json.load(open(os.path.join(RES_DIR, "hostile_audit_paper5.json")))
    df_pde = pd.read_csv(os.path.join(RES_DIR, "pde_160_runs_utah_strategies.csv"))
    frames = np.load(os.path.join(RES_DIR, "pde_wavefront_frames.npz"))
    save_both(make_fig1(frames), "Fig1_2d_pde_wavefronts_rotors_flutter_and_topoablate")
    save_both(make_fig2(res, df_pde), "Fig2_utah_percolation_decaaf_and_rct_synthesis")
    save_both(make_fig3(aud), "Fig3_hostile_audit_stiff_la_3d_marshall_and_vagal")
    print("ALL 3 LIGHT + 3 DARK PAPER 5 FIGURES GENERATED.")


if __name__ == "__main__":
    main()
