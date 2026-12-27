#!/usr/bin/env python3
"""
13_generate_v6_figures.py
Generates all 5 DeepMind-styled publication figures (light & dark pairs) from final v6 physics,
Hostile Audit ablation ladder, 3D volumetric pharmacophore audit, G331D PROTAC kinetic ODE,
and Unified Two-Axis Clinical Resistance Triage Map.
"""
import os, math
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec
import matplotlib.patches as mpatches
from scipy.stats import pearsonr, spearmanr

BASE = "/Users/vii/Documents/papers/project 1/menin-resistance-escape-map"
FIG_L = f"{BASE}/figures/light"
FIG_D = f"{BASE}/figures/dark"
os.makedirs(FIG_L, exist_ok=True)
os.makedirs(FIG_D, exist_ok=True)

CLINICAL_5 = ['SNDX-5613', 'KO-539', 'JNJ-6617', 'DSP-5336', 'DS-1594']
SHORT_5    = ['Revumenib', 'Ziftomenib', 'Bleximenib', 'Enzomenib', 'Emilumenib']

env_df   = pd.read_csv(f"{BASE}/results/structure/substrate_envelope_overhang.csv")
mono_df  = pd.read_csv(f"{BASE}/results/final_v6/monotherapy_escape_blindspot_v6.csv")
combo_df = pd.read_csv(f"{BASE}/results/final_v6/minimax_two_drug_combinations_v6.csv")
ki_df    = pd.read_csv(f"{BASE}/results/benchmarks/biochemical_ki_30.csv")
phys_df  = pd.read_csv(f"{BASE}/results/final_v6/menin_2413_physics_v6.csv")
cell_df  = pd.read_csv(f"{BASE}/results/physics_v2/cellular_validation_65pairs.csv")[['mutation','drug','IC50_fold','log2_IC50','source']]
gnom_df  = pd.read_csv(f"{BASE}/results/final_v6/gnomad_v4_pharmacogenetics_v6.csv")
abl_df   = pd.read_csv(f"{BASE}/results/final_v6/model_comparison_and_ablation.csv").set_index('model')
vol_df   = pd.read_csv(f"{BASE}/results/pharmacophore/clinical_drugs_3d_volumetric_audit.csv")
ode_df   = pd.read_csv(f"{BASE}/results/pharmacophore/g331d_kinetic_vs_protac_ode.csv")

ki_m = ki_df.merge(phys_df, on='mutation', how='left')
ki_m['pred_zf'] = [r[f"{r['drug']}_ddG_zerofit"] for _, r in ki_m.iterrows()]
cell_m = cell_df.merge(phys_df, on='mutation', how='left')
cell_m['pred_zf'] = [r[f"{r['drug']}_ddG_zerofit"] for _, r in cell_m.iterrows()]

def get_theme(dark=False):
    if dark:
        return dict(bg='#0d1117', panel='#161b22', fg='#e6edf3', muted='#8b949e', grid='#30363d',
                    blue='#58a6ff', teal='#3fb950', coral='#f85149', amber='#d29922', purple='#bc8cff', cyan='#39c5cf')
    return dict(bg='#ffffff', panel='#f8fafc', fg='#0f172a', muted='#475569', grid='#cbd5e1',
                blue='#1d4ed8', teal='#0f766e', coral='#dc2626', amber='#d97706', purple='#7c3aed', cyan='#0891b2')

def style_ax(ax, th):
    ax.set_facecolor(th['panel'])
    ax.tick_params(colors=th['fg'], labelsize=9)
    ax.xaxis.label.set_color(th['fg'])
    ax.yaxis.label.set_color(th['fg'])
    ax.title.set_color(th['fg'])
    for s in ('top', 'right'): ax.spines[s].set_visible(False)
    for s in ('left', 'bottom'): ax.spines[s].set_color(th['grid'])
    ax.grid(color=th['grid'], alpha=0.35, linewidth=0.6)

# ------------------------------------------------------------------
# FIGURE 1: Substrate-Envelope Overhang & 5-Drug Contact Fingerprint
# ------------------------------------------------------------------
def make_fig1(dark=False):
    th = get_theme(dark)
    fig = plt.figure(figsize=(13.5, 5.4), dpi=220, facecolor=th['bg'])
    gs = gridspec.GridSpec(1, 2, width_ratios=[1.0, 1.35], wspace=0.28)

    ax = fig.add_subplot(gs[0]); style_ax(ax, th)
    em = mono_df[mono_df['drug'].isin(CLINICAL_5)].merge(env_df, on='drug')
    x = em['frac_outside_MLL1_3A'].values * 100
    y = em['total_1nt_escapes'].values
    colors = [th['coral'], th['amber'], th['blue'], th['teal'], th['purple']]
    cmap_d = dict(zip(CLINICAL_5, colors))
    for _, row in em.iterrows():
        c = cmap_d[row['drug']]
        ax.scatter(row['frac_outside_MLL1_3A']*100, row['total_1nt_escapes'], s=row['total_hazard_H']*6.0,
                   color=c, alpha=0.88, edgecolors=th['fg'], linewidth=1.2, zorder=4)
        dx, dy = (1.5, 1.8)
        if row['drug'] == 'KO-539': dx, dy = (-12.5, -4.8)
        elif row['drug'] == 'DS-1594': dx, dy = (1.5, -3.5)
        elif row['drug'] == 'JNJ-6617': dx, dy = (1.5, -4.2)
        elif row['drug'] == 'DSP-5336': dx, dy = (1.8, 1.8)
        lbl = f"{SHORT_5[CLINICAL_5.index(row['drug'])]}\n(H={row['total_hazard_H']:.0f})"
        ax.annotate(lbl, (row['frac_outside_MLL1_3A']*100 + dx, row['total_1nt_escapes'] + dy),
                    fontsize=8.5, fontweight='bold', color=th['fg'])
    z = np.polyfit(x, y, 1)
    xs = np.linspace(-2, 43, 50)
    ax.plot(xs, z[0]*xs + z[1], '--', color=th['muted'], lw=1.3, zorder=2)
    r_v = pearsonr(x, y)[0]
    ax.set_xlim(-4, 46); ax.set_ylim(max(0, y.min()-8), y.max()+10)
    ax.set_xlabel("Inhibitor Atoms > 3.0 Å Outside MLL1 MBM1 Envelope (%)", fontsize=10, fontweight='bold')
    ax.set_ylabel("Viable 1-nt Resistance-Escape Mutations", fontsize=10, fontweight='bold')
    ax.set_title(f"A. MLL1 Overhang vs. Escape Burden (r = {r_v:.2f})", fontsize=10.5, fontweight='bold', loc='left', pad=10, color=th['fg'])

    ax2 = fig.add_subplot(gs[1]); style_ax(ax2, th); ax2.grid(False)
    sites = [160, 247, 290, 327, 331, 334, 346, 349, 368, 372]
    site_lbls = ['S160','A247','D290','M327','G331','C334','W346','T349*','E368','V372']
    p_full = pd.read_csv(f"{BASE}/results/structure/menin_pocket_residues_full.csv").set_index('pos_615')
    targets = ['MLL1_MBM1', 'DSP-5336', 'JNJ-6617', 'SNDX-5613', 'DS-1594', 'KO-539', 'M-808_cov']
    t_lbls  = ['MLL1 (Native)', 'Enzomenib', 'Bleximenib', 'Revumenib', 'Emilumenib', 'Ziftomenib', 'M-808 (Cov.)']
    mat = np.array([[p_full.loc[s, f"{t}_minD"] for s in sites] for t in targets])
    im = ax2.imshow(np.clip(mat, 1.8, 9.0), cmap='RdYlBu', aspect='auto', vmin=2.0, vmax=8.5)
    ax2.set_xticks(range(len(sites))); ax2.set_xticklabels(site_lbls, fontsize=9, fontweight='bold')
    ax2.set_yticks(range(len(targets))); ax2.set_yticklabels(t_lbls, fontsize=9, fontweight='bold')
    for i in range(len(targets)):
        for j in range(len(sites)):
            v = mat[i, j]
            txt_c = '#ffffff' if (v < 3.4 or v > 7.4) else '#0f172a'
            ax2.text(j, i, f"{v:.1f}", ha='center', va='center', fontsize=8, fontweight='bold' if v < 3.5 else 'normal', color=txt_c)
    cb = plt.colorbar(im, ax=ax2, fraction=0.04, pad=0.02)
    cb.set_label("Min Heavy-Atom Distance (Å)", color=th['fg'], fontsize=9)
    cb.ax.yaxis.set_tick_params(color=th['fg'])
    plt.setp(plt.getp(cb.ax.axes, 'yticklabels'), color=th['fg'])
    ax2.set_title("B. 3D Contact Fingerprint Across MLL1 & 6 Inhibitors (*T349 = 2nd-Shell Relay)", fontsize=10.5, fontweight='bold', loc='left', pad=10, color=th['fg'])

    fig.savefig(f"{FIG_D if dark else FIG_L}/f1_envelope_contacts_{'dark' if dark else 'light'}.png", dpi=220, bbox_inches='tight', facecolor=th['bg'])
    plt.close(fig)

# ------------------------------------------------------------------
# FIGURE 2: Zero-Fit v6 Validation & Ablation Ladder
# ------------------------------------------------------------------
def make_fig2(dark=False):
    th = get_theme(dark)
    fig = plt.figure(figsize=(14.8, 4.9), dpi=220, facecolor=th['bg'])
    gs = gridspec.GridSpec(1, 3, width_ratios=[1.05, 1.05, 1.05], wspace=0.30)

    ax1 = fig.add_subplot(gs[0]); style_ax(ax1, th)
    mut_colors = {'M327I':th['coral'],'G331R':th['amber'],'T349M':th['purple'],'C334R':th['teal'],'E368K':th['blue'],'V372A':th['cyan']}
    for mut, grp in ki_m.groupby('mutation'):
        ax1.scatter(grp['pred_zf'], grp['ddG_kcal_mol'], s=68, color=mut_colors[mut], label=mut, edgecolors=th['fg'], lw=0.8, alpha=0.92, zorder=4)
    ax1.axhline(0, color=th['muted'], ls=':', lw=0.9); ax1.axvline(0, color=th['muted'], ls=':', lw=0.9)
    ax1.plot([-2, 3.3], [-2, 3.3], '--', color=th['muted'], lw=1.0, zorder=2)
    v6m = abl_df.loc['v6_explicit_rotatable_tail']
    ax1.set_xlabel("Zero-Fit v6 3D Predicted ΔΔG (kcal/mol)", fontsize=9.5, fontweight='bold')
    ax1.set_ylabel("Experimental TR-FRET ΔΔG = RT ln(Ki MT/WT)", fontsize=9.5, fontweight='bold')
    ax1.set_title(f"A. 30 Biochemical Ki Pairs (r={v6m['Ki_r']:.3f}, ρ={v6m['Ki_rho']:.3f})", fontsize=10.3, fontweight='bold', loc='left', pad=8, color=th['fg'])
    ax1.legend(frameon=False, fontsize=8, ncol=2, labelcolor=th['fg'], loc='upper left')
    ax1.text(0.97, 0.05, f"Hyper-AUC = {v6m['Ki_HyperAUC']:.3f}\nRes-AUC = {v6m['Ki_ResAUC']:.3f}\nRMSE = {v6m['Ki_RMSE']:.2f} kcal/mol", transform=ax1.transAxes,
             ha='right', va='bottom', fontsize=8.5, color=th['fg'], bbox=dict(boxstyle='round,pad=0.35', facecolor=th['bg'], edgecolor=th['grid']))

    ax2 = fig.add_subplot(gs[1]); style_ax(ax2, th)
    seen6 = set(ki_df['mutation'].unique())
    s_df = cell_m[cell_m['mutation'].isin(seen6)]
    u_df = cell_m[~cell_m['mutation'].isin(seen6)]
    ax2.scatter(s_df['pred_zf'], s_df['log2_IC50'], s=55, color=th['blue'], label=f"Biochem-matched (n={len(s_df)})", alpha=0.85, edgecolors=th['fg'], lw=0.7)
    ax2.scatter(u_df['pred_zf'], u_df['log2_IC50'], s=68, marker='D', color=th['coral'], label=f"Strictly unseen mutants (n={len(u_df)})", alpha=0.9, edgecolors=th['fg'], lw=0.7)
    ax2.axhline(math.log2(5.0), color=th['amber'], ls='--', lw=1.0, alpha=0.8)
    ax2.axhline(0, color=th['muted'], ls=':', lw=0.9); ax2.axvline(0, color=th['muted'], ls=':', lw=0.9)
    ax2.set_xlabel("Zero-Fit v6 3D Predicted ΔΔG (kcal/mol)", fontsize=9.5, fontweight='bold')
    ax2.set_ylabel("Living-Cell Log₂(IC50 MT / WT)", fontsize=9.5, fontweight='bold')
    ax2.set_title(f"B. 65 Cellular IC50 Shifts (Unseen r={v6m['Unseen40_r']:.3f})", fontsize=10.3, fontweight='bold', loc='left', pad=8, color=th['fg'])
    ax2.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='upper left')
    ax2.text(0.97, 0.05, f"All 65: r={v6m['Cell65_r']:.3f}, AUC={v6m['Cell65_AUC']:.3f}\nUnseen 40: r={v6m['Unseen40_r']:.3f}, AUC={v6m['Unseen40_AUC']:.3f}", transform=ax2.transAxes,
             ha='right', va='bottom', fontsize=8.5, color=th['fg'], bbox=dict(boxstyle='round,pad=0.35', facecolor=th['bg'], edgecolor=th['grid']))

    ax3 = fig.add_subplot(gs[2]); style_ax(ax3, th)
    keys = ['Ablation_1_StericOnly', 'Ablation_2_Steric+Polar', 'Ablation_3_+2ndShellRelay', 'v6_explicit_rotatable_tail']
    stages = ['1. Steric\n+Flex Tail', '2. +Polar\n& H-Bond', '3. +2nd-Shell\nRelay', '4. +MLL1\nCoupling (v6)']
    r_vals   = [abl_df.loc[k, 'Ki_r'] for k in keys]
    auc_vals = [abl_df.loc[k, 'Ki_ResAUC'] for k in keys]
    hyp_vals = [abl_df.loc[k, 'Ki_HyperAUC'] for k in keys]
    x_pos = np.arange(len(stages)); w = 0.26
    ax3.bar(x_pos - w, r_vals,   w, label='Pearson r', color=th['blue'], alpha=0.9)
    ax3.bar(x_pos,     auc_vals, w, label='Res-AUROC', color=th['coral'], alpha=0.9)
    ax3.bar(x_pos + w, hyp_vals, w, label='Hyper-AUROC', color=th['teal'], alpha=0.9)
    for i in range(len(stages)):
        ax3.text(x_pos[i]-w, r_vals[i]+0.02, f"{r_vals[i]:.2f}", ha='center', fontsize=7.5, color=th['fg'], fontweight='bold')
        ax3.text(x_pos[i]+w, hyp_vals[i]+0.02, f"{hyp_vals[i]:.2f}", ha='center', fontsize=7.5, color=th['fg'], fontweight='bold')
    ax3.set_xticks(x_pos); ax3.set_xticklabels(stages, fontsize=8.2)
    ax3.set_ylim(0, 1.15)
    ax3.set_ylabel("Validation Performance (Zero-Fit)", fontsize=9.5, fontweight='bold')
    ax3.set_title("C. Physics Ablation Ladder (30 Ki Pairs)", fontsize=10.3, fontweight='bold', loc='left', pad=8, color=th['fg'])
    ax3.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='upper left')

    fig.savefig(f"{FIG_D if dark else FIG_L}/f2_validation_ablation_{'dark' if dark else 'light'}.png", dpi=220, bbox_inches='tight', facecolor=th['bg'])
    plt.close(fig)

# ------------------------------------------------------------------
# FIGURE 3: CRISPR Base-Editor Blind Spot & 5-Drug Rescue Matrix
# ------------------------------------------------------------------
def make_fig3(dark=False):
    th = get_theme(dark)
    fig = plt.figure(figsize=(14.0, 5.6), dpi=220, facecolor=th['bg'])
    gs = gridspec.GridSpec(1, 2, width_ratios=[0.95, 1.35], wspace=0.28)

    ax1 = fig.add_subplot(gs[0]); style_ax(ax1, th)
    m5 = mono_df[mono_df['drug'].isin(CLINICAL_5)].set_index('drug').loc[CLINICAL_5].reset_index()
    y_pos = np.arange(len(CLINICAL_5))
    ax1.barh(y_pos, m5['ts_be_visible'], color=th['blue'], alpha=0.9, label='1-nt Transitions (ABE/CBE Base-Editor Reachable)')
    ax1.barh(y_pos, m5['tv_be_blind'], left=m5['ts_be_visible'], color=th['coral'], alpha=0.9, label='1-nt Transversions (Base-Editor BLIND SPOT)')
    for i, r in m5.iterrows():
        ax1.text(r['total_1nt_escapes'] + 1.0, i, f"{int(r['tv_be_blind'])}/{int(r['total_1nt_escapes'])} blind ({r['pct_tv_blind']:.0f}%)",
                 va='center', fontsize=8.5, fontweight='bold', color=th['fg'])
    ax1.set_yticks(y_pos); ax1.set_yticklabels(SHORT_5, fontsize=9.5, fontweight='bold')
    ax1.set_xlim(0, m5['total_1nt_escapes'].max() + 26)
    ax1.set_xlabel("Viable 1-nt Somatic Escape Mutations in Menin Pocket", fontsize=9.5, fontweight='bold')
    ax1.set_title("A. 1-nt Somatic Escapes Hidden in Base-Editor Blind Spot", fontsize=10.5, fontweight='bold', loc='left', pad=10, color=th['fg'])
    ax1.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='lower right')

    ax2 = fig.add_subplot(gs[1]); style_ax(ax2, th); ax2.grid(False)
    showcase = [
        'M327I', 'M327V', 'M327R*', 'G331D', 'G331R', 'G331C*', 'G331V*',
        'T349M', 'E368K', 'E368V', 'D290H', 'C334R', 'V372A', 'V376F*', 'A247T', 'R335H†'
    ]
    p_idx = phys_df.set_index('mutation')
    mat = np.array([[p_idx.loc[m.rstrip('*†'), f"{d}_ddG_zerofit"] for d in CLINICAL_5] for m in showcase])
    im = ax2.imshow(mat, cmap='RdBu_r', aspect='auto', vmin=-1.5, vmax=3.0)
    ax2.set_xticks(range(len(CLINICAL_5))); ax2.set_xticklabels(SHORT_5, fontsize=9, fontweight='bold')
    ax2.set_yticks(range(len(showcase))); ax2.set_yticklabels(showcase, fontsize=8.8, fontweight='bold')
    for i in range(len(showcase)):
        best_j = int(np.argmin(mat[i]))
        for j in range(len(CLINICAL_5)):
            v = mat[i, j]
            txt_c = '#ffffff' if (v > 1.7 or v < -0.75) else '#0f172a'
            mark = "★" if j == best_j and v < 0.9 else ""
            ax2.text(j, i, f"{v:+.1f}{mark}", ha='center', va='center', fontsize=7.8, fontweight='bold' if (j==best_j or v>=1.0) else 'normal', color=txt_c)
    cb = plt.colorbar(im, ax=ax2, fraction=0.04, pad=0.02)
    cb.set_label("Predicted ΔΔG (kcal/mol; Blue = Hypersensitive, Red = Escape)", color=th['fg'], fontsize=8.5)
    cb.ax.yaxis.set_tick_params(color=th['fg'])
    plt.setp(plt.getp(cb.ax.axes, 'yticklabels'), color=th['fg'])
    ax2.set_title("B. 5-Drug Rescue & Collateral-Hypersensitivity Map (*Transv., †gnomAD, ★Best)", fontsize=9.8, fontweight='bold', loc='left', pad=10, color=th['fg'])

    fig.savefig(f"{FIG_D if dark else FIG_L}/f3_transversion_rescue_matrix_{'dark' if dark else 'light'}.png", dpi=220, bbox_inches='tight', facecolor=th['bg'])
    plt.close(fig)

# ------------------------------------------------------------------
# FIGURE 4: Minimax 2-Drug Escape Reduction & gnomAD v4.1 Pharmacogenetics
# ------------------------------------------------------------------
def make_fig4(dark=False):
    th = get_theme(dark)
    fig = plt.figure(figsize=(14.2, 5.4), dpi=220, facecolor=th['bg'])
    gs = gridspec.GridSpec(1, 2, width_ratios=[1.2, 1.0], wspace=0.30)

    ax1 = fig.add_subplot(gs[0]); style_ax(ax1, th)
    c_sort = combo_df.sort_values('pair_hazard_H', ascending=True).reset_index(drop=True)
    name_map = {'SNDX-5613':'Revu','KO-539':'Zifto','JNJ-6617':'Blexi','DSP-5336':'Enzo','DS-1594':'DS1594','M-808_cov':'M-808(Cov)'}
    lbls = [f"{name_map[r['drug_A']]} + {name_map[r['drug_B']]}" for _, r in c_sort.iterrows()]
    cols = [th['teal'] if ('M-808_cov' in (r['drug_A'], r['drug_B'])) else (th['coral'] if set([r['drug_A'], r['drug_B']])=={'SNDX-5613','KO-539'} else th['blue']) for _, r in c_sort.iterrows()]
    y_pos = np.arange(len(c_sort))
    ax1.barh(y_pos, c_sort['pair_hazard_H'], color=cols, alpha=0.9)
    best_mono_h = float(mono_df[mono_df['drug'].isin(CLINICAL_5)]['total_hazard_H'].min())
    ax1.axvline(best_mono_h, color=th['amber'], ls='--', lw=1.3, label=f'Best Clinical Monotherapy Floor (H={best_mono_h:.1f})')
    for i, r in c_sort.iterrows():
        ax1.text(r['pair_hazard_H'] + 0.8, i, f"H={r['pair_hazard_H']:.1f} (-{r['hazard_reduction_pct_vs_best_mono']:.0f}%, n={int(r['pair_escapes'])})",
                 va='center', fontsize=8, color=th['fg'], fontweight='bold' if i in (0, 3, len(c_sort)-1) else 'normal')
    ax1.set_yticks(y_pos); ax1.set_yticklabels(lbls, fontsize=8.5, fontweight='bold')
    ax1.set_xlim(0, max(c_sort['pair_hazard_H'].max() + 20, best_mono_h + 16))
    ax1.invert_yaxis()
    ax1.set_xlabel("Residual 1-Step AML-Weighted Somatic Escape Hazard (H)", fontsize=9.5, fontweight='bold')
    ax1.set_title("A. Minimax 2-Drug Combinations (Teal=Cov., Coral=Worst FDA Pair)", fontsize=10.3, fontweight='bold', loc='left', pad=10, color=th['fg'])
    ax1.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='upper right')

    ax2 = fig.add_subplot(gs[1]); style_ax(ax2, th)
    gm = gnom_df[gnom_df['is_viable']].copy()
    ac_col = 'ac_total' if 'ac_total' in gm.columns else 'AC'
    enr_col = 'enrichment_ratio' if 'enrichment_ratio' in gm.columns else 'enrichment'
    anc_colors = {'nfe':th['blue'], 'afr':th['coral'], 'amr':th['teal'], 'sas':th['amber'], 'asj':th['purple'], 'eas':th['cyan']}
    for _, r in gm.iterrows():
        c = anc_colors.get(str(r['max_ancestry']).lower(), th['muted'])
        s = 40 + 45 * math.log10(max(float(r[ac_col]), 1.0) + 1.0)
        ax2.scatter(r[enr_col], r['max_clin5_ddG'], s=s, color=c, alpha=0.88, edgecolors=th['fg'], lw=0.9, zorder=4)
        if r['mutation'] in ('R335H','R335C','L380V','T349M','M327V','E368D','D290E','V372I','E371D','N287K'):
            dx = 0.12 * r[enr_col]
            dy = 0.04
            if r['mutation'] == 'D290E': dy = -0.10
            if r['mutation'] == 'R335H': dy = 0.14
            if r['mutation'] == 'M327V': dy = -0.02
            if r['mutation'] == 'N287K': dy = 0.04
            ax2.annotate(f"{r['mutation']} ({str(r['max_ancestry']).upper()}, AC={int(r[ac_col])})",
                         (r[enr_col] + dx, r['max_clin5_ddG'] + dy), fontsize=8, fontweight='bold', color=th['fg'])
    ax2.set_xscale('log')
    ax2.axhline(1.0, color=th['coral'], ls='--', lw=1.1, alpha=0.8, label='Predicted Resistance Threshold (1.0 kcal/mol)')
    ax2.set_xlim(0.8, 180); ax2.set_ylim(-0.15, 3.25)
    ax2.set_xlabel("gnomAD v4.1 Ancestry Enrichment Ratio (Grpmax AF / Global AF)", fontsize=9.5, fontweight='bold')
    ax2.set_ylabel("Max Predicted Drug ΔΔG Across 5 Clinical Inhibitors (kcal/mol)", fontsize=9.5, fontweight='bold')
    ax2.set_title("B. Pre-Existing Human Germline Pocket Variants (gnomAD v4.1)", fontsize=10.3, fontweight='bold', loc='left', pad=10, color=th['fg'])
    ax2.legend(frameon=False, fontsize=8, labelcolor=th['fg'], loc='upper right')

    fig.savefig(f"{FIG_D if dark else FIG_L}/f4_minimax_gnomad_{'dark' if dark else 'light'}.png", dpi=220, bbox_inches='tight', facecolor=th['bg'])
    plt.close(fig)

# ------------------------------------------------------------------
# FIGURE 5: 3D Escape-Proof Pharmacophore, G331D PROTAC ODE & Two-Axis Clinical Triage
# ------------------------------------------------------------------
def make_fig5(dark=False):
    th = get_theme(dark)
    fig = plt.figure(figsize=(16.0, 5.5), dpi=220, facecolor=th['bg'])
    gs = gridspec.GridSpec(1, 3, width_ratios=[1.02, 1.00, 1.38], wspace=0.26)

    # Panel A: 3D Volumetric Pharmacophore Audit (Safe Core vs Mutant Clash)
    ax1 = fig.add_subplot(gs[0]); style_ax(ax1, th)
    vd = vol_df.sort_values('mutant_clash_pct', ascending=True).reset_index(drop=True)
    nm = {'DSP-5336':'Enzomenib','JNJ-6617':'Bleximenib','SNDX-5613':'Revumenib','DS-1594':'Emilumenib','KO-539':'Ziftomenib','M-808_cov':'M-808 (Cov)'}
    yp = np.arange(len(vd))
    ax1.barh(yp, vd['safe_core_vol_A3'], color=th['teal'], alpha=0.88, label='Safe MLL1 Core Volume (Å³)')
    ax1.barh(yp, vd['mutant_clash_vol_A3'], left=vd['safe_core_vol_A3'], color=th['coral'], alpha=0.92, label='Real Mutant Crystal Clash (Å³)')
    for i, r in vd.iterrows():
        tot = r['safe_core_vol_A3'] + r['mutant_clash_vol_A3']
        ax1.text(tot + 10, i, f"{r['mutant_clash_pct']:.1f}% clash\n({r['in_MLL1_env_pct']:.0f}% in MLL1)", va='center', fontsize=7.8, fontweight='bold', color=th['fg'])
    ax1.set_yticks(yp); ax1.set_yticklabels([nm[d] for d in vd['drug']], fontsize=9, fontweight='bold')
    ax1.set_xlim(0, 690); ax1.set_ylim(-0.6, len(vd) + 0.55); ax1.invert_yaxis()
    ax1.set_xlabel("3D Molecular Volume at 0.5 Å Voxel Grid (Å³)", fontsize=9.2, fontweight='bold')
    ax1.set_title("A. 3D Escape-Proof Pharmacophore Audit", fontsize=10.3, fontweight='bold', loc='left', pad=9, color=th['fg'])
    ax1.legend(frameon=False, fontsize=7.8, labelcolor=th['fg'], loc='lower center', ncol=1)

    # Panel B: G331D Kinetic-Trap vs Menin PROTAC Clearance ODE
    ax2 = fig.add_subplot(gs[1]); style_ax(ax2, th)
    t = np.linspace(0, 84, 300)
    k_wt = float(ode_df[ode_df['variant']=='WT Menin']['k_off_h-1'].values[0])
    k_g  = float(ode_df[ode_df['variant']=='G331D (Kinetic Trap)']['k_off_h-1'].values[0])
    k_deg = 0.25
    ax2.plot(t, 100*np.exp(-k_wt*t), color=th['blue'], lw=2.2, label='WT Menin + Rev. Pill (t₉₀%=0.4 h)')
    ax2.plot(t, 100*np.exp(-k_g*t), color=th['coral'], lw=2.5, label='G331D + ∞-Dose Pill (t₉₀%=79.7 h)')
    ax2.plot(t, 100*np.exp(-(k_g+k_deg)*t), color=th['teal'], lw=2.5, ls='--', label='G331D + Menin PROTAC (t₉₀%=8.3 h)')
    ax2.axvline(12, color=th['amber'], ls=':', lw=1.4)
    ax2.scatter([12, 12], [70.7, 3.5], color=[th['coral'], th['teal']], s=55, zorder=5, edgecolors=th['fg'])
    ax2.annotate("12 h dosing:\n70.7% intact!", (14, 72), fontsize=8.2, fontweight='bold', color=th['coral'])
    ax2.annotate("PROTAC: 3.5%\n(9.7× faster)", (14, 10), fontsize=8.2, fontweight='bold', color=th['teal'])
    ax2.axhline(10, color=th['muted'], ls='--', lw=0.9, alpha=0.7)
    ax2.set_xlim(0, 84); ax2.set_ylim(-3, 105)
    ax2.set_xlabel("Time Post-Dose (Hours)", fontsize=9.2, fontweight='bold')
    ax2.set_ylabel("Intact Menin–MLL1 Oncogenic Complex (%)", fontsize=9.2, fontweight='bold')
    ax2.set_title("B. G331D Kinetic Ceiling vs. PROTAC (Thm 4 & 9)", fontsize=10.3, fontweight='bold', loc='left', pad=9, color=th['fg'])
    ax2.legend(frameon=False, fontsize=7.8, labelcolor=th['fg'], loc='upper right')

    # Panel C: Unified Two-Axis Clinical Resistance Triage Diagram
    ax3 = fig.add_subplot(gs[2]); ax3.set_facecolor(th['panel'])
    ax3.set_xlim(0, 10); ax3.set_ylim(0, 10); ax3.axis('off')
    ax3.set_title("C. Unified Two-Axis Clinical Resistance Triage", fontsize=10.3, fontweight='bold', loc='left', pad=9, color=th['fg'])

    def box(x, y, w, h, title, body, fc, ec):
        rect = mpatches.FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.14,rounding_size=0.22",
                                       facecolor=fc, edgecolor=ec, linewidth=1.6)
        ax3.add_patch(rect)
        ax3.text(x + w/2, y + h - 0.30, title, ha='center', va='top', fontsize=8.0, fontweight='bold', color=th['fg'])
        ax3.text(x + w/2, y + h - 0.74, body, ha='center', va='top', fontsize=6.9, color=th['fg'], linespacing=1.28)

    box(0.8, 8.35, 8.4, 1.30, "Relapse on Menin Inhibitor (cfDNA + NGS + RNA)",
        "Check MEN1 Pocket (VAF >= 0.1%) vs. MEN1-WT Pathway Bypass", th['bg'], th['blue'])

    ax3.annotate("", xy=(2.5, 7.42), xytext=(4.0, 8.28), arrowprops=dict(arrowstyle="->", color=th['blue'], lw=1.6))
    ax3.annotate("", xy=(7.5, 7.42), xytext=(6.0, 8.28), arrowprops=dict(arrowstyle="->", color=th['purple'], lw=1.6))

    box(0.20, 5.25, 4.55, 2.05, "AXIS 1: MEN1 Mutant (~39%)",
        "1A. Steric (M327I / T349M / G331R)\n→ Switch: Blexi / Zifto / Enzo\n1B. Hyper (E368K / C334R)\n→ Exploit 0.05×–0.24× Revu (Thm 2)", th['bg'], th['teal'])
    box(0.20, 2.65, 4.55, 2.15, "1C. G331D/E Kinetic Trap",
        "MLL1 t₁/₂ = 24–72 h (Thm 4)\nReversible pill switch FAILS!\n→ Menin PROTAC (t₉₀%=8.3 h, Thm 9)\n   or KAT6/7 (PF-9363)", th['bg'], th['coral'])
    ax3.annotate("", xy=(2.48, 4.92), xytext=(2.48, 5.18), arrowprops=dict(arrowstyle="->", color=th['coral'], lw=1.3))

    box(5.25, 5.25, 4.55, 2.05, "AXIS 2: MEN1-WT (~40–60%)",
        "STOP Menin-to-Menin Switching!\nZero benefit when α = 0 (Thm 10)\nCheck PRC1.1 / RAS / NUP98", th['bg'], th['purple'])
    box(5.25, 2.65, 4.55, 2.15, "Orthogonal Pathway Rescue",
        "• PRC1.1/BCOR → KAT6/7 or BCL2\n• RAS/MAPK (51%) → Menin+MEK\n• NUP98-r → Revu + PF-9363\n  (monitor diff. syndrome)", th['bg'], th['amber'])
    ax3.annotate("", xy=(7.52, 4.92), xytext=(7.52, 5.18), arrowprops=dict(arrowstyle="->", color=th['amber'], lw=1.3))

    box(0.20, 0.30, 9.60, 1.85, "Upfront Prevention (Minimax Thm 6 + cfDNA Guard Thm 7)",
        "Best Clinical: Zifto + Blexi (-60%, H=14.0) | Best Cov.: Blexi + M-808 (-92%, H=2.8)\nScreen germline gnomAD (T349M, M327V, R335C/H, L380V) & track cfDNA clones",
        th['bg'], th['cyan'])

    fig.savefig(f"{FIG_D if dark else FIG_L}/f5_pharmacophore_g331d_triage_{'dark' if dark else 'light'}.png", dpi=220, bbox_inches='tight', facecolor=th['bg'])
    plt.close(fig)

for dark in (False, True):
    make_fig1(dark)
    make_fig2(dark)
    make_fig3(dark)
    make_fig4(dark)
    make_fig5(dark)
print("Generated all 5 Light + Dark DeepMind-style publication figures cleanly!")
