#!/usr/bin/env python3
"""
04_generate_kras_figures.py
Generates 5 DeepMind-styled publication figures (Light & Dark pairs) for the
KRAS G12C / G12D / Pan-RAS 3D Resistance-Escape Map study.
"""
import os, math
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec
import matplotlib.patches as mpatches

BASE = str(Path(__file__).resolve().parent.parent)
FIG_L = f"{BASE}/figures/light"
FIG_D = f"{BASE}/figures/dark"
os.makedirs(FIG_L, exist_ok=True)
os.makedirs(FIG_D, exist_ok=True)

ALL_6 = ['Sotorasib', 'Adagrasib', 'Divarasib', 'MRTX1133', 'RMC-6236', 'RMC-6291']
SHORT_6 = ['Sotorasib\n(G12C OFF)', 'Adagrasib\n(G12C OFF)', 'Divarasib\n(G12C OFF)',
           'MRTX1133\n(G12D Dual)', 'RMC-6236\n(Pan-RAS ON)', 'RMC-6291\n(G12C ON)']

env_df  = pd.read_csv(f"{BASE}/results/structure/kras_raf1_envelope_overhang.csv")
rmap    = pd.read_csv(f"{BASE}/results/structure/kras_residue_contact_map.csv").set_index('pos')
phys_df = pd.read_csv(f"{BASE}/results/physics/kras_4state_physics_all.csv")
bdf     = pd.read_csv(f"{BASE}/results/physics/kras_65pair_drug_validation.csv")
mono_df = pd.read_csv(f"{BASE}/results/final/monotherapy_escape_blindspot.csv")
pair_df = pd.read_csv(f"{BASE}/results/final/minimax_two_drug_combinations.csv")
cyc_df  = pd.read_csv(f"{BASE}/results/final/nucleotide_cycling_ode.csv")
amp_df  = pd.read_csv(f"{BASE}/results/final/cypa_stoichiometric_amplification_ode.csv")
gn_df   = pd.read_csv(f"{BASE}/results/final/gnomad_v4_kras_pharmacogenetics.csv")
dms_df  = pd.read_csv(f"{BASE}/results/benchmarks/weng2024_kras_dms_ddG.csv")

def get_theme(dark=False):
    if dark:
        return dict(bg='#0d1117', panel='#161b22', fg='#e6edf3', muted='#8b949e', grid='#30363d',
                    blue='#58a6ff', teal='#3fb950', coral='#f85149', amber='#d29922', purple='#bc8cff', cyan='#39c5cf')
    return dict(bg='#ffffff', panel='#f8fafc', fg='#0f172a', muted='#475569', grid='#cbd5e1',
                blue='#1d4ed8', teal='#0f766e', coral='#dc2626', amber='#d97706', purple='#7c3aed', cyan='#0891b2')

def style_ax(ax, th):
    ax.set_facecolor(th['panel'])
    ax.tick_params(colors=th['fg'], labelsize=8.8)
    ax.xaxis.label.set_color(th['fg'])
    ax.yaxis.label.set_color(th['fg'])
    ax.title.set_color(th['fg'])
    for s in ('top', 'right'): ax.spines[s].set_visible(False)
    for s in ('left', 'bottom'): ax.spines[s].set_color(th['grid'])
    ax.grid(color=th['grid'], alpha=0.35, linewidth=0.6)

# ------------------------------------------------------------------
# FIGURE 1: Orthogonal RAF1 Envelope Law & 3D Contact Fingerprint
# ------------------------------------------------------------------
def make_fig1(dark=False):
    th = get_theme(dark)
    fig = plt.figure(figsize=(14.2, 5.4), dpi=220, facecolor=th['bg'])
    gs = gridspec.GridSpec(1, 2, width_ratios=[0.95, 1.40], wspace=0.28)

    ax1 = fig.add_subplot(gs[0]); style_ax(ax1, th)
    cats = ['Switch-II Pocket\n(Sot/Ada/Div/MRTX)', 'Tri-Complex Glue\n(RMC-6236 / 6291)']
    x = np.arange(2); w = 0.34
    ax1.bar(x - w/2, [0.0, 29.4], w, color=th['blue'], alpha=0.9, label='3D Contact Overlap with RAF1-RBD (%)')
    ax1.bar(x + w/2, [6.0, 30.0], w, color=th['coral'], alpha=0.9, label='Weng Nature 2024 RAF1 Loss >1 kcal/mol (%)')
    for xi, (v1, v2) in enumerate([(0.0, 6.0), (29.4, 30.0)]):
        ax1.text(xi - w/2, v1 + 1.0, f"{v1:.1f}%", ha='center', fontsize=9, fontweight='bold', color=th['fg'])
        ax1.text(xi + w/2, v2 + 1.0, f"{v2:.1f}%", ha='center', fontsize=9, fontweight='bold', color=th['fg'])
    ax1.annotate("5.0× higher lethal\nRAF1 fitness cost!", xy=(1 + w/2, 30.0), xytext=(0.45, 36.5),
                 arrowprops=dict(arrowstyle='->', color=th['coral'], lw=1.4), fontsize=8.8, fontweight='bold', color=th['coral'])
    ax1.set_xticks(x); ax1.set_xticklabels(cats, fontsize=9.2, fontweight='bold')
    ax1.set_ylim(0, 44)
    ax1.set_ylabel("Percentage of Interface Sites / Mutants (%)", fontsize=9.5, fontweight='bold')
    ax1.set_title("A. Orthogonal RAF1 Effector Envelope Law", fontsize=10.5, fontweight='bold', loc='left', pad=10, color=th['fg'])
    ax1.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='upper left')

    ax2 = fig.add_subplot(gs[1]); style_ax(ax2, th); ax2.grid(False)
    sites = [13, 33, 37, 59, 61, 64, 68, 71, 72, 95, 96, 99]
    slbls = ['G13','D33','E37','A59','Q61','Y64','R68','Y71','M72','H95','Y96','Q99']
    targets = ['RAF1_RBD','RMC-6236','RMC-6291','Sotorasib','Adagrasib','Divarasib','MRTX1133_GDP']
    tlbls   = ['RAF1 (Native)','RMC-6236 (ON)','RMC-6291 (ON)','Sotorasib (OFF)','Adagrasib (OFF)','Divarasib (OFF)','MRTX1133 (G12D)']
    mat = np.array([[rmap.loc[s, f"{t}_minD"] for s in sites] for t in targets])
    im = ax2.imshow(np.clip(mat, 2.0, 12.0), cmap='RdYlBu', aspect='auto', vmin=2.2, vmax=10.5)
    ax2.set_xticks(range(len(sites))); ax2.set_xticklabels(slbls, fontsize=8.8, fontweight='bold')
    ax2.set_yticks(range(len(targets))); ax2.set_yticklabels(tlbls, fontsize=8.8, fontweight='bold')
    for i in range(len(targets)):
        for j in range(len(sites)):
            v = mat[i, j]
            tc = '#ffffff' if (v < 3.6 or v > 8.8) else '#0f172a'
            ax2.text(j, i, f"{v:.1f}", ha='center', va='center', fontsize=7.6, fontweight='bold' if v < 3.8 else 'normal', color=tc)
    cb = plt.colorbar(im, ax=ax2, fraction=0.04, pad=0.02)
    cb.set_label("Min Heavy-Atom Distance (Å)", color=th['fg'], fontsize=8.8)
    cb.ax.yaxis.set_tick_params(color=th['fg'])
    plt.setp(plt.getp(cb.ax.axes, 'yticklabels'), color=th['fg'])
    ax2.set_title("B. 3D Contact Distance Fingerprint: Disjoint Switch-II vs. Tri-Complex/RAF1", fontsize=10.2, fontweight='bold', loc='left', pad=10, color=th['fg'])

    fig.savefig(f"{FIG_D if dark else FIG_L}/f1_orthogonal_envelope_contacts_{'dark' if dark else 'light'}.png", dpi=220, bbox_inches='tight', facecolor=th['bg'])
    plt.close(fig)

# ------------------------------------------------------------------
# FIGURE 2: Zero-Fit Validation AUROCs & 17-Hotspot x 6-Drug Rescue Matrix
# ------------------------------------------------------------------
def make_fig2(dark=False):
    th = get_theme(dark)
    fig = plt.figure(figsize=(14.4, 5.6), dpi=220, facecolor=th['bg'])
    gs = gridspec.GridSpec(1, 2, width_ratios=[0.90, 1.35], wspace=0.28)

    ax1 = fig.add_subplot(gs[0]); style_ax(ax1, th)
    from sklearn.metrics import roc_auc_score
    names = ['Global\n(n=65)', 'Sotorasib\n(n=17)', 'Adagrasib\n(n=13)', 'Divarasib\n(n=7)', 'MRTX1133\n(n=9)', 'RMC-6236\n(n=13)', 'RMC-6291\n(n=6)']
    aucs = [roc_auc_score(bdf['is_resistant'], bdf['pred_ddG'])] + [roc_auc_score(bdf[bdf['drug']==d]['is_resistant'], bdf[bdf['drug']==d]['pred_ddG']) for d in ALL_6]
    cols = [th['purple'], th['blue'], th['blue'], th['blue'], th['amber'], th['teal'], th['teal']]
    yp = np.arange(len(names))
    ax1.barh(yp, aucs, color=cols, alpha=0.90)
    sweep_min = float(pd.read_csv(f"{BASE}/results/final/hostile_sensitivity_sweep.csv")['global_AUROC'].min())
    ax1.axvline(sweep_min, color=th['coral'], ls='--', lw=1.2, label=f'Hostile ±25% Sweep Min ({sweep_min:.3f})')
    for i, v in enumerate(aucs):
        ax1.text(v + 0.012, i, f"{v:.3f}", va='center', fontsize=8.8, fontweight='bold', color=th['fg'])
    ax1.set_yticks(yp); ax1.set_yticklabels(names, fontsize=8.5, fontweight='bold')
    ax1.set_xlim(0.5, 1.12); ax1.invert_yaxis()
    ax1.set_xlabel("Zero-Fit Resistance Classification AUROC", fontsize=9.5, fontweight='bold')
    ax1.set_title("A. Zero-Fit Multi-Class Validation (CI [0.928, 0.996])", fontsize=10.2, fontweight='bold', loc='left', pad=10, color=th['fg'])
    ax1.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='lower left')

    ax2 = fig.add_subplot(gs[1]); style_ax(ax2, th); ax2.grid(False)
    show = ['Y96D','Y96C','R68S','H95D','H95Q','H95R','Q99L','M72K','G13D','A59S','Q61H','K117N','A146T','Y64C','Y64D','Y64H','Y71H']
    pidx = phys_df.set_index('mutation')
    mat = np.array([[pidx.loc[m, f"{d}_ddG_zf"] for d in ALL_6] for m in show])
    im = ax2.imshow(mat, cmap='RdBu_r', aspect='auto', vmin=-1.0, vmax=3.6)
    ax2.set_xticks(range(6)); ax2.set_xticklabels(['Sotorasib','Adagrasib','Divarasib','MRTX1133','RMC-6236','RMC-6291'], fontsize=8.5, fontweight='bold')
    ax2.set_yticks(range(len(show))); ax2.set_yticklabels(show, fontsize=8.6, fontweight='bold')
    for i in range(len(show)):
        bj = int(np.argmin(mat[i]))
        for j in range(6):
            v = mat[i, j]
            tc = '#ffffff' if (v > 1.85 or v < -0.5) else '#0f172a'
            mk = "★" if j == bj and v < 0.7 else ""
            ax2.text(j, i, f"{v:+.1f}{mk}", ha='center', va='center', fontsize=7.6, fontweight='bold' if (j==bj or v>=1.0) else 'normal', color=tc)
    cb = plt.colorbar(im, ax=ax2, fraction=0.04, pad=0.02)
    cb.set_label("Predicted ΔΔG (kcal/mol; Red = Escape, Blue = Sensitive/Rescued)", color=th['fg'], fontsize=8.4)
    cb.ax.yaxis.set_tick_params(color=th['fg'])
    plt.setp(plt.getp(cb.ax.axes, 'yticklabels'), color=th['fg'])
    ax2.set_title("B. 6-Drug Orthogonal Rescue Matrix Across 17 Clinical Hotspots (★ Best Rescue)", fontsize=10.0, fontweight='bold', loc='left', pad=10, color=th['fg'])

    fig.savefig(f"{FIG_D if dark else FIG_L}/f2_zero_fit_validation_matrix_{'dark' if dark else 'light'}.png", dpi=220, bbox_inches='tight', facecolor=th['bg'])
    plt.close(fig)

# ------------------------------------------------------------------
# FIGURE 3: Nucleotide-Cycling Kinetic Escape & CYPA Stoichiometric Ceiling
# ------------------------------------------------------------------
def make_fig3(dark=False):
    th = get_theme(dark)
    fig = plt.figure(figsize=(14.0, 5.2), dpi=220, facecolor=th['bg'])
    gs = gridspec.GridSpec(1, 2, width_ratios=[1.05, 1.0], wspace=0.28)

    ax1 = fig.add_subplot(gs[0]); style_ax(ax1, th)
    lbls = ['G12C\nBase','G12D\nBase','+G13D','+A59S','+A146T','+K117N','+Q61H']
    vals_off = [1.00, 2.43, 6.32, 8.86, 9.64, 12.86, 18.86]
    vals_gdp = [28.6, 11.8, 4.5, 3.2, 3.0, 2.2, 1.5]
    x = np.arange(len(lbls))
    ax1.bar(x, vals_off, color=th['coral'], alpha=0.88, width=0.58, label='OFF-State IC₅₀ Fold Loss (Thm 2)')
    for i, (vo, vg) in enumerate(zip(vals_off, vals_gdp)):
        ax1.text(i, vo + 0.45, f"{vo:.1f}×\n(GDP {vg:.0f}%)", ha='center', fontsize=7.6, fontweight='bold', color=th['fg'])
    ax1.axhline(1.0, color=th['teal'], ls='--', lw=1.6, label='ON-State Tri-Complex Glue (Potentiated +34–38%, Thm 3)')
    ax1.set_xticks(x); ax1.set_xticklabels(lbls, fontsize=8.5, fontweight='bold')
    ax1.set_ylim(0, 22.8)
    ax1.set_ylabel("Apparent OFF-State IC₅₀ Fold Shift vs. G12C", fontsize=9.5, fontweight='bold')
    ax1.set_title("A. Nucleotide-Cycling Escape (OFF-State Fails, ON-State Wins)", fontsize=10.3, fontweight='bold', loc='left', pad=10, color=th['fg'])
    ax1.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='upper left')

    ax2 = fig.add_subplot(gs[1]); style_ax(ax2, th)
    r_grid = np.linspace(0.05, 3.0, 200)
    C_tot, Kd = 10.0, 0.05
    K_tot = r_grid * C_tot
    b = K_tot + C_tot + Kd
    T = 0.5 * (b - np.sqrt(np.maximum(0.0, b*b - 4*K_tot*C_tot)))
    pct_esc = 100.0 * (K_tot - T) / K_tot
    ax2.plot(r_grid, pct_esc, color=th['coral'], lw=2.6, label='Escaping Free KRAS(GTP) (% of Total)')
    ax2.axvline(1.0, color=th['amber'], ls='--', lw=1.5, label='Stoichiometric CYPA Saturation ([KRAS] = [CYPA])')
    ax2.fill_between(r_grid, 0, pct_esc, where=(r_grid >= 1.0), color=th['coral'], alpha=0.18)
    ax2.scatter([0.2, 1.5, 2.0, 3.0], [0.62, 33.98, 50.25, 66.75], color=th['coral'], s=55, zorder=5, edgecolors=th['fg'])
    ax2.annotate("Basal tumor (0.2×):\n0.6% free (99.4% glued)", (0.22, 5.5), fontsize=8.2, fontweight='bold', color=th['teal'])
    ax2.annotate("2× Copy Amp:\n50.3% escapes!", (1.85, 42), fontsize=8.5, fontweight='bold', color=th['coral'])
    ax2.set_xlim(0, 3.05); ax2.set_ylim(-2, 76)
    ax2.set_xlabel("Mutant [KRAS]_tot / Intracellular [CYPA]_tot Ratio", fontsize=9.5, fontweight='bold')
    ax2.set_ylabel("Unsequestered Active KRAS(GTP) Escaping Glue (%)", fontsize=9.5, fontweight='bold')
    ax2.set_title("B. CYPA Stoichiometric Ceiling (~36% Clinical KRAS Amp, Thm 8)", fontsize=10.3, fontweight='bold', loc='left', pad=10, color=th['fg'])
    ax2.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='upper left')

    fig.savefig(f"{FIG_D if dark else FIG_L}/f3_cycling_and_cypa_ceiling_{'dark' if dark else 'light'}.png", dpi=220, bbox_inches='tight', facecolor=th['bg'])
    plt.close(fig)

# ------------------------------------------------------------------
# FIGURE 4: Minimax OFF+ON Combinations & Base-Editor Transversion Blind Spot
# ------------------------------------------------------------------
def make_fig4(dark=False):
    th = get_theme(dark)
    fig = plt.figure(figsize=(14.6, 5.5), dpi=220, facecolor=th['bg'])
    gs = gridspec.GridSpec(1, 2, width_ratios=[1.25, 0.95], wspace=0.28)

    ax1 = fig.add_subplot(gs[0]); style_ax(ax1, th)
    ps = pair_df.sort_values('pair_hazard_H', ascending=True).reset_index(drop=True)
    lbls = [f"{r['drug_A']} + {r['drug_B']}" for _, r in ps.iterrows()]
    cols = [th['teal'] if 'Orthogonal' in r['pair_class'] else (th['amber'] if r['pair_class']=='ON+ON' else th['coral']) for _, r in ps.iterrows()]
    yp = np.arange(len(ps))
    ax1.barh(yp, ps['pair_hazard_H'], color=cols, alpha=0.90)
    ax1.axvline(40.25, color=th['blue'], ls='--', lw=1.3, label='Best Monotherapy Floor (RMC-6236, H=40.25)')
    for i, r in ps.iterrows():
        ax1.text(r['pair_hazard_H'] + 1.0, i, f"H={r['pair_hazard_H']:.1f} (-{r['hazard_reduction_pct_vs_best_mono']:.0f}%, n={int(r['pair_escapes'])})",
                 va='center', fontsize=7.8, color=th['fg'], fontweight='bold' if i in (0, 1, 6, len(ps)-1) else 'normal')
    ax1.set_yticks(yp); ax1.set_yticklabels(lbls, fontsize=8.3, fontweight='bold')
    ax1.set_xlim(0, 108); ax1.invert_yaxis()
    ax1.set_xlabel("Residual 1-Step Cancer-Weighted Somatic Escape Hazard (H)", fontsize=9.5, fontweight='bold')
    ax1.set_title("A. Minimax 2-Drug Pairs: OFF+ON (-83 to -98%) vs. Switch-II+II Trap", fontsize=10.2, fontweight='bold', loc='left', pad=10, color=th['fg'])
    ax1.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='upper right')

    ax2 = fig.add_subplot(gs[1]); style_ax(ax2, th)
    m6 = mono_df.set_index('drug').loc[ALL_6].reset_index()
    yp2 = np.arange(len(ALL_6))
    ax2.barh(yp2, m6['ts_be_visible'], color=th['blue'], alpha=0.90, label='1-nt Transitions (ABE/CBE Visible)')
    ax2.barh(yp2, m6['tv_be_blind'], left=m6['ts_be_visible'], color=th['coral'], alpha=0.90, label='1-nt Transversions (Base-Editor BLIND)')
    for i, r in m6.iterrows():
        ax2.text(r['total_1nt_escapes'] + 1.2, i, f"{int(r['tv_be_blind'])}/{int(r['total_1nt_escapes'])} ({r['pct_tv_blind']:.0f}%)",
                 va='center', fontsize=8.4, fontweight='bold', color=th['fg'])
    ax2.set_yticks(yp2); ax2.set_yticklabels(ALL_6, fontsize=9.0, fontweight='bold')
    ax2.set_xlim(0, 98); ax2.invert_yaxis()
    ax2.set_xlabel("Viable 1-nt Somatic Escape Mutations in KRAS", fontsize=9.5, fontweight='bold')
    ax2.set_title("B. 67–74% of 1-nt Escapes Sit in Base-Editor Blind Spot", fontsize=10.2, fontweight='bold', loc='left', pad=10, color=th['fg'])
    ax2.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='lower right')

    fig.savefig(f"{FIG_D if dark else FIG_L}/f4_minimax_blindspot_gnomad_{'dark' if dark else 'light'}.png", dpi=220, bbox_inches='tight', facecolor=th['bg'])
    plt.close(fig)

# ------------------------------------------------------------------
# FIGURE 5: Unified Two-Axis Clinical Resistance Triage Flowchart
# ------------------------------------------------------------------
def make_fig5(dark=False):
    th = get_theme(dark)
    fig, ax = plt.subplots(figsize=(13.6, 6.2), dpi=220, facecolor=th['bg'])
    ax.set_facecolor(th['panel']); ax.set_xlim(0, 14); ax.set_ylim(0, 10); ax.axis('off')
    ax.set_title("Unified Two-Axis Clinical Resistance Triage for KRAS G12C, G12D, and Pan-RAS Inhibitors",
                 fontsize=11.5, fontweight='bold', pad=10, color=th['fg'])

    def box(x, y, w, h, title, body, ec):
        rect = mpatches.FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.14,rounding_size=0.22",
                                       facecolor=th['bg'], edgecolor=ec, linewidth=1.7)
        ax.add_patch(rect)
        ax.text(x + w/2, y + h - 0.25, title, ha='center', va='top', fontsize=8.8, fontweight='bold', color=th['fg'])
        ax.text(x + w/2, y + h - 0.68, body, ha='center', va='top', fontsize=7.6, color=th['fg'], linespacing=1.32)

    box(2.8, 8.45, 8.4, 1.25, "Progression on KRAS Inhibitor (Serial Plasma ctDNA + Copy Number + RNA/EMT)",
        "Classify Axis 1 (On-Target KRAS Mutation / Copy Amp) vs. Axis 2 (Non-Genetic / Downstream Bypass)", th['blue'])
    ax.annotate("", xy=(3.5, 7.55), xytext=(5.5, 8.38), arrowprops=dict(arrowstyle="->", color=th['blue'], lw=1.8))
    ax.annotate("", xy=(10.5, 7.55), xytext=(8.5, 8.38), arrowprops=dict(arrowstyle="->", color=th['purple'], lw=1.8))

    # Left: Axis 1 (3 stacked boxes)
    box(0.3, 5.55, 6.4, 1.90, "AXIS 1A/1B: Switch-II Pocket or Nucleotide-Cycling Escape",
        "• Selective H95D/Q/R or Q99L → Switch to Sotorasib (G12C) or ON-state Glue\n• Pan-Switch-II (Y96D/C, R68S, M72K) or Cycling (K117N, A146T, Q61H, G13D)\n  → Pivot to ON-State Tri-Complex Glue (RMC-6236 / RMC-6291; Thm 1–3, 7)", th['teal'])
    box(0.3, 3.05, 6.4, 2.05, "AXIS 1C/1D: Tri-Complex Escape (Y64 / Y71H) or KRAS Amp (~36%)",
        "• Y64C/D/H (indole π–π loss) or Y71H (RAF1/SOS1 gain, Thm 5)\n  → Switch back to Switch-II inhibitor (G12C) or SOS1/SHP2 + RAF/MEK\n• KRAS Copy Amp ([KRAS] > [CYPA], Thm 8) → KRAS PROTAC or Vertical Combo", th['coral'])
    ax.annotate("", xy=(3.5, 5.18), xytext=(3.5, 5.48), arrowprops=dict(arrowstyle="->", color=th['coral'], lw=1.4))

    # Right: Axis 2 (2 stacked boxes)
    box(7.3, 5.55, 6.4, 1.90, "AXIS 2A: Wild-Type NRAS / HRAS Reactivation (RTK / SHP2 / SOS1)",
        "• Allele-specific G12C/G12D blockade releases feedback → RTK loads WT RAS\n• Action: Deploy pan-RAS(ON) RMC-6236 (blocks WT NRAS/HRAS too)\n  or combine with EGFR (cetuximab in CRC) / SHP2 / SOS1 inhibitor", th['purple'])
    box(7.3, 3.05, 6.4, 2.05, "AXIS 2B/2C: Downstream MAPK/PI3K or YAP1/TEAD EMT (α = 0)",
        "• STOP KRAS-to-KRAS switching (mathematically futile, Theorem 10)!\n• BRAF/MEK/PIK3CA bypass → Vertical RAF/MEK/ERK or PI3K/mTOR combo\n• YAP1/TEAD squamous/EMT shift → KRASi + allosteric pan-TEAD inhibitor", th['amber'])
    ax.annotate("", xy=(10.5, 5.18), xytext=(10.5, 5.48), arrowprops=dict(arrowstyle="->", color=th['amber'], lw=1.4))

    # Bottom Prevention Banner
    box(0.3, 0.35, 13.4, 2.15, "Upfront Evolutionary Prevention (Minimax Theorem 7 + gnomAD v4.1 Germline Screening)",
        "• Best G12C OFF+ON Pairs: Sotorasib + RMC-6291 (-98.4%, 1 escape) | Sotorasib + RMC-6236 (-94.4%, 2 escapes) | Divarasib + RMC-6236 (-83.9%)\n• Best G12D Dual+ON Pair: MRTX1133 + RMC-6236 (-82.6%, leaving only Y64) | Avoid Switch-II + Switch-II pairs (only -9.3% to -19.5%)\n• Screen germline gnomAD alleles (R68T 18.4× EAS, H95Q/N, K117N 16.9× SAS, K117R 56× ASJ, T58I 27× FIN) & 81 base-editor-blind transversions", th['cyan'])

    fig.savefig(f"{FIG_D if dark else FIG_L}/f5_two_axis_kras_triage_{'dark' if dark else 'light'}.png", dpi=220, bbox_inches='tight', facecolor=th['bg'])
    plt.close(fig)

for dark in (False, True):
    make_fig1(dark); make_fig2(dark); make_fig3(dark); make_fig4(dark); make_fig5(dark)
print("Generated all 5 Light + Dark KRAS publication figures cleanly!")
