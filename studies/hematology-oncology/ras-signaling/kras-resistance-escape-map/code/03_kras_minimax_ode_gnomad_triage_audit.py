#!/usr/bin/env python3
"""
03_kras_minimax_ode_gnomad_triage_audit.py
Master analysis for the KRAS G12C / G12D / Pan-RAS 3D Resistance-Escape Map:
  1. Nucleotide-Cycling Kinetic ODE (OFF-state vs ON-state vs Dual-State access).
  2. CYPA Stoichiometric Amplification Ceiling ODE (Theorem 8: ~36% clinical KRAS amp relapses).
  3. Monotherapy 1-nt Transversion Blind Spot & Top Novel Unscreened Watchlist.
  4. Minimax Dual-Inhibitor Optimization across all 15 pairs (OFF+OFF vs OFF+ON vs G12D+ON).
  5. gnomAD v4.1 Germline Pharmacogenetic Audit across 131 human KRAS variants.
  6. Hostile Professor Audit: Bootstrap 95% CIs + +-25% Sensitivity Sweep (27 runs).
  7. Unified Two-Axis Clinical Resistance Triage Matrix (Axis 1 On-Target + Axis 2 Non-Genetic/Bypass).
"""
import os, math
from pathlib import Path
import numpy as np
import pandas as pd
from itertools import combinations
from sklearn.metrics import roc_auc_score

BASE = str(Path(__file__).resolve().parent.parent)
OUT = f"{BASE}/results/final"
os.makedirs(OUT, exist_ok=True)

OFF_DRUGS = ['Sotorasib', 'Adagrasib', 'Divarasib']
G12D_DRUGS = ['MRTX1133']
ON_DRUGS = ['RMC-6236', 'RMC-6291']
ALL_6 = OFF_DRUGS + G12D_DRUGS + ON_DRUGS

df = pd.read_csv(f"{BASE}/results/physics/kras_4state_physics_all.csv")
bdf = pd.read_csv(f"{BASE}/results/physics/kras_65pair_drug_validation.csv")
gdf = pd.read_csv(f"{BASE}/results/benchmarks/gnomad_v4_kras_missense.csv")

# ------------------------------------------------------------------
# 1. Nucleotide-Cycling Kinetic ODE & CYPA Stoichiometric Ceiling
# ------------------------------------------------------------------
# Literature-anchored GTPase cycling parameters (k_hyd / k_ex):
#   KRAS G12C retains ~70% of WT intrinsic hydrolysis -> f_GDP ~ 0.25-0.35 (accessible to OFF-state drugs!)
#   K117N / A146T increase GDP release k_ex ~10-30x -> f_GDP collapses to ~0.02-0.04!
#   Q61H / A59S abolish intrinsic hydrolysis -> f_GDP collapses to ~0.01-0.03!
cyc_rows = []
for name, k_hyd, k_ex in [
    ('KRAS G12C (Baseline)', 0.72, 1.80),
    ('KRAS G12D (Baseline)', 0.28, 2.10),
    ('G12C + G13D (Fast-Exch)', 0.45, 9.50),
    ('G12C + A59S (Slow-Hyd)', 0.08, 2.40),
    ('G12C + K117N (Hyper-Exch)', 0.50, 22.0),
    ('G12C + A146T (Hyper-Exch)', 0.55, 18.0),
    ('G12C + Q61H (GTP-Locked)', 0.04, 2.60),
]:
    r = k_ex / k_hyd
    f_gdp = 1.0 / (1.0 + r)
    f_gtp = r / (1.0 + r)
    # Relative OFF-state IC50 fold shift vs G12C baseline (Theorem 2: (1+r)/(1+r_wt))
    r_wt = 1.80 / 0.72
    off_fold = (1.0 + r) / (1.0 + r_wt)
    # ON-state target availability ratio vs G12C baseline (Theorem 3)
    on_avail = f_gtp / (r_wt / (1.0 + r_wt))
    cyc_rows.append({
        'variant': name, 'k_hyd_min-1': k_hyd, 'k_ex_min-1': k_ex, 'ratio_r': round(r, 2),
        'f_GDP_OFF_pct': round(100*f_gdp, 2), 'f_GTP_ON_pct': round(100*f_gtp, 2),
        'OFF_state_IC50_fold': round(off_fold, 2), 'ON_state_target_ratio': round(on_avail, 3),
    })
cyc_df = pd.DataFrame(cyc_rows)
cyc_df.to_csv(f"{OUT}/nucleotide_cycling_ode.csv", index=False)
print("=== 1. NUCLEOTIDE-CYCLING KINETIC ODE (THEOREMS 1-3) ===")
print(cyc_df.to_string(index=False))

# CYPA Stoichiometric Amplification Ceiling (Theorem 8):
# Intracellular CYPA ~ 10 uM; basal mutant KRAS ~ 1-2 uM (ratio 0.1-0.2);
# Clinical KRAS amplification (10-30x copy gain -> ratio 1.0-3.0) saturates CYPA!
amp_rows = []
C_tot = 10.0  # uM intracellular CYPA
Kd_tri = 0.05 # uM high-affinity tri-complex effective Kd at saturating drug
for ratio in [0.1, 0.2, 0.5, 0.8, 1.0, 1.2, 1.5, 2.0, 3.0]:
    K_tot = ratio * C_tot
    # Exact quadratic binding equilibrium: T = 0.5*((K+C+Kd) - sqrt((K+C+Kd)^2 - 4*K*C))
    b = K_tot + C_tot + Kd_tri
    T = 0.5 * (b - math.sqrt(max(0.0, b*b - 4.0*K_tot*C_tot)))
    K_free = K_tot - T
    amp_rows.append({
        'KRAS_to_CYPA_ratio': ratio, 'KRAS_tot_uM': round(K_tot, 2), 'CYPA_tot_uM': C_tot,
        'Sequestered_TriComplex_uM': round(T, 3), 'Free_Active_KRAS_uM': round(K_free, 3),
        'Pct_KRAS_Escaping': round(100.0 * K_free / K_tot, 2),
        'Algebraic_Floor_uM': round(max(0.0, K_tot - C_tot), 2),
    })
amp_df = pd.DataFrame(amp_rows)
amp_df.to_csv(f"{OUT}/cypa_stoichiometric_amplification_ode.csv", index=False)
print("\n=== 2. CYPA STOICHIOMETRIC AMPLIFICATION CEILING (THEOREM 8) ===")
print(amp_df.to_string(index=False))

# ------------------------------------------------------------------
# 3. Monotherapy Transversion Blind Spot & Watchlist (1-nt viable)
# ------------------------------------------------------------------
THR = 1.0
# Exclude driver codon 12 itself (already mutated to C/D in tumor!)
v1 = df[(df['is_viable']) & (df['min_nt'] == 1) & (df['pos'] != 12)].copy()
mono_rows = []
for d in ALL_6:
    esc = v1[v1[f"{d}_ddG_zf"] >= THR]
    ts = esc[esc['edit_class'] == '1nt_Transition_BE']
    tv = esc[esc['edit_class'] == '1nt_Transversion_BLIND']
    mono_rows.append({
        'drug': d,
        'class': 'ON_TriComplex' if d in ON_DRUGS else ('G12D_SwitchII' if d in G12D_DRUGS else 'G12C_OFF_SwitchII'),
        'total_1nt_escapes': len(esc), 'ts_be_visible': len(ts), 'tv_be_blind': len(tv),
        'pct_tv_blind': round(100.0 * len(tv) / max(len(esc), 1), 1),
        'total_hazard_H': round(float(esc['cancer_mut_rate_w'].sum()), 2),
        'tv_blind_hazard_pct': round(100.0 * float(tv['cancer_mut_rate_w'].sum()) / max(float(esc['cancer_mut_rate_w'].sum()), 1e-9), 1),
    })
mono_df = pd.DataFrame(mono_rows)
mono_df.to_csv(f"{OUT}/monotherapy_escape_blindspot.csv", index=False)
print("\n=== 3. MONOTHERAPY 1-NT ESCAPE BURDEN & BASE-EDITOR TRANSVERSION BLIND SPOT ===")
print(mono_df.to_string(index=False))

# Top novel unscreened 1-nt transversion escapes
tv_v1 = v1[v1['edit_class'] == '1nt_Transversion_BLIND'].copy()
tv_v1['n_drugs_escaped'] = sum((tv_v1[f"{d}_ddG_zf"] >= THR).astype(int) for d in ALL_6)
tv_v1['max_ddG'] = tv_v1[[f"{d}_ddG_zf" for d in ALL_6]].max(axis=1)
tv_v1['best_rescue_drug'] = tv_v1[[f"{d}_ddG_zf" for d in ALL_6]].idxmin(axis=1).str.replace('_ddG_zf', '')
tv_v1['best_rescue_ddG']  = tv_v1[[f"{d}_ddG_zf" for d in ALL_6]].min(axis=1)
watch = tv_v1[tv_v1['n_drugs_escaped'] >= 1].sort_values(['n_drugs_escaped','max_ddG'], ascending=[False, False])
watch.to_csv(f"{OUT}/unscreened_transversion_watchlist.csv", index=False)
print(f"Total viable 1-nt transversion escapes (blind to ABE/CBE): {len(watch)}")

# ------------------------------------------------------------------
# 4. Minimax Dual-Inhibitor Optimization (All 15 Pairs: OFF+OFF vs OFF+ON vs G12D+ON)
# ------------------------------------------------------------------
pair_rows = []
for d1, d2 in combinations(ALL_6, 2):
    both = v1[(v1[f"{d1}_ddG_zf"] >= THR) & (v1[f"{d2}_ddG_zf"] >= THR)]
    h1 = float(v1[v1[f"{d1}_ddG_zf"] >= THR]['cancer_mut_rate_w'].sum())
    h2 = float(v1[v1[f"{d2}_ddG_zf"] >= THR]['cancer_mut_rate_w'].sum())
    hb = float(both['cancer_mut_rate_w'].sum())
    p_cls = 'OFF+ON (Orthogonal)' if ((d1 in OFF_DRUGS and d2 in ON_DRUGS) or (d2 in OFF_DRUGS and d1 in ON_DRUGS)) else \
            ('G12D+ON (Orthogonal)' if ((d1 in G12D_DRUGS and d2 in ON_DRUGS) or (d2 in G12D_DRUGS and d1 in ON_DRUGS)) else \
             ('ON+ON' if (d1 in ON_DRUGS and d2 in ON_DRUGS) else 'SwitchII+SwitchII'))
    pair_rows.append({
        'drug_A': d1, 'drug_B': d2, 'pair_class': p_cls,
        'pair_escapes': len(both), 'pair_hazard_H': round(hb, 2),
        'hazard_reduction_pct_vs_best_mono': round(100.0 * (1.0 - hb / max(min(h1, h2), 1e-9)), 1),
        'remaining_pan_escapes': ",".join(both.sort_values('cancer_mut_rate_w', ascending=False)['mutation'].head(8).tolist()),
    })
pair_df = pd.DataFrame(pair_rows).sort_values('pair_hazard_H')
pair_df.to_csv(f"{OUT}/minimax_two_drug_combinations.csv", index=False)
print("\n=== 4. MINIMAX TWO-DRUG COMBINATIONS (ALL 15 PAIRS) ===")
print(pair_df[['drug_A','drug_B','pair_class','pair_escapes','pair_hazard_H','hazard_reduction_pct_vs_best_mono','remaining_pan_escapes']].to_string(index=False))

# ------------------------------------------------------------------
# 5. gnomAD v4.1 Germline Pharmacogenetics
# ------------------------------------------------------------------
gm = gdf.merge(df, on=['mutation','pos','wt_aa','mut_aa'], how='inner')
gm = gm[gm['pos'] != 12].copy() # exclude somatic-like G12X germline mosaicism
gm['max_ddG'] = gm[[f"{d}_ddG_zf" for d in ALL_6]].max(axis=1)
gm['escaped_drugs'] = gm.apply(lambda r: ",".join([d for d in ALL_6 if r[f"{d}_ddG_zf"] >= THR]), axis=1)
gm['best_rescue_drug'] = gm[[f"{d}_ddG_zf" for d in ALL_6]].idxmin(axis=1).str.replace('_ddG_zf', '')
gm.sort_values('max_ddG', ascending=False).to_csv(f"{OUT}/gnomad_v4_kras_pharmacogenetics.csv", index=False)
print("\n=== 5. gnomAD v4.1 HUMAN GERMLINE KRAS POCKET VARIANTS (ddG >= 1.0) ===")
gm_res = gm[gm['max_ddG'] >= THR].sort_values('max_ddG', ascending=False)
print(gm_res[['mutation','ac_total','max_ancestry','enrichment_ratio','is_viable','max_ddG','escaped_drugs','best_rescue_drug']].round(2).to_string(index=False))

# ------------------------------------------------------------------
# 6. Hostile Professor Audit: Bootstrap 95% CIs + +-25% Sensitivity Sweep
# ------------------------------------------------------------------
rng = np.random.default_rng(42)
y_b = bdf['is_resistant'].values; p_b = bdf['pred_ddG'].values
boots = []
for _ in range(5000):
    idx = rng.integers(0, len(y_b), len(y_b))
    if len(np.unique(y_b[idx])) == 2:
        boots.append(roc_auc_score(y_b[idx], p_b[idx]))
ci_lo, ci_hi = float(np.percentile(boots, 2.5)), float(np.percentile(boots, 97.5))
print(f"\n=== 6. HOSTILE AUDIT: BOOTSTRAP 95% CI & +-25% SENSITIVITY SWEEP ===")
print(f"  Global 65-pair AUROC = {roc_auc_score(y_b, p_b):.4f}  (5,000-bootstrap 95% CI: [{ci_lo:.4f}, {ci_hi:.4f}])")

sens_rows = []
for raf_c in [0.49, 0.65, 0.81]:
    for sos_c in [0.34, 0.45, 0.56]:
        for cyc_s in [0.75, 1.00, 1.25]:
            preds = []
            for _, row in bdf.iterrows():
                d = row['drug']
                raw = row[f"{d}_ddG_raw"]
                cyc = row['cycling_off_ddG'] * cyc_s
                raf = row['exp_ddG_RAF1'] if pd.notna(row['exp_ddG_RAF1']) else row['RAF1_RBD_ddG_raw']
                sos = max(0.0, -row['exp_ddG_SOS1']) * sos_c if pd.notna(row['exp_ddG_SOS1']) else 0.0
                if d in OFF_DRUGS: v = raw + cyc
                elif d in G12D_DRUGS: v = raw
                else: v = raw - raf_c * max(-1.5, min(raf, 2.5)) + sos - 0.15 * cyc
                preds.append(v)
            sens_rows.append({'raf_c': raf_c, 'sos_c': sos_c, 'cyc_s': cyc_s, 'global_AUROC': roc_auc_score(y_b, preds)})
sdf = pd.DataFrame(sens_rows)
sdf.to_csv(f"{OUT}/hostile_sensitivity_sweep.csv", index=False)
print(f"  Across all 27 +-25% parameter perturbations: AUROC min={sdf['global_AUROC'].min():.4f}, median={sdf['global_AUROC'].median():.4f}, max={sdf['global_AUROC'].max():.4f}")

# ------------------------------------------------------------------
# 7. Unified Two-Axis Clinical Resistance Triage Matrix
# ------------------------------------------------------------------
triage = [
    ('Axis 1: On-Target KRAS', '1A. Selective Switch-II Pocket (H95D/Q/R, Q99L)', 'ctDNA H95D/Q/R or Q99L on Adagrasib/Divarasib',
     'Disrupts H95/Q99 H-bond in Adagrasib/Divarasib while sparing Sotorasib & ON-state glues',
     'Switch to Sotorasib (G12C) or ON-state Tri-Complex Glue (Daraxonrasib RMC-6236 / Elironrasib RMC-6291)',
     'Koga JTO 2021; PMC9394399; 6OIM vs 6UT0'),
    ('Axis 1: On-Target KRAS', '1B. Pan-Switch-II Wall (Y96D/C/S, R68S, M72K)', 'ctDNA Y96D/C/S, R68S, or M72K',
     'Destroys universal Switch-II aromatic/electrostatic floor across Sotorasib, Adagrasib, Divarasib & MRTX1133 (0% RAF1 overlap)',
     'DO NOT switch to another Switch-II pill -> Pivot immediately to ON-state Tri-Complex Glue (RMC-6236 / RMC-6291; ddG ~ 0.0)',
     'Tanaka 2021; Awad NEJM 2021; 9AX6/9BFX; Thm 7'),
    ('Axis 1: On-Target KRAS', '1C. Nucleotide-Cycling Escape (K117N, A146T, Q61H, G13D, A59S)', 'ctDNA K117N, A146T, Q61H, G13D, or A59S',
     'Collapses f_GDP from ~29% -> 1.5-4% (6-25x OFF-state IC50 rise, Thm 1-2) while INCREASING GTP-ON target (Thm 3)',
     'Switch immediately from OFF-state drug to ON-state Tri-Complex Glue (RMC-6236 / RMC-6291) or dual-state MRTX1133 (G12D)',
     'Nucleotide-Cycling ODE; Lean 4 Thm 1-3'),
    ('Axis 1: On-Target KRAS', '1D. Tri-Complex Glue Interface (Y64C/D/H) & Effector Gain (Y71H)', 'ctDNA Y64C/D/H or Y71H on RMC-6236 / RMC-6291',
     'Y64 breaks indole pi-pi stack; Y71H tightens RAF1 (-0.41) & SOS1 (-1.32 kcal/mol) to outcompete CYPA-glue (Thm 5)',
     'Switch back to Switch-II inhibitor (Sotorasib/Adagrasib for G12C) OR co-target SOS1/SHP2 + RAF/MEK dimer blocker',
     'Weng Nature 2024 DMS; 9AX6; Lean 4 Thm 5'),
    ('Axis 1: On-Target KRAS', '1E. Mutant KRAS Copy-Number Amplification (~36% RMC-6236 relapses)', 'ctDNA/FISH KRAS amp ([KRAS]_tot > [CYPA]_tot)',
     'Saturates finite intracellular CYPA stoichiometry leaving unsequestered KRAS(GTP) >= [KRAS]-[CYPA] > 0 (Thm 8)',
     'Escalate to catalytic KRAS PROTAC degrader or vertical combination (RMC-6236 + SHP2/SOS1/EGFR/MEK)',
     'CYPA Stoichiometric ODE; Lean 4 Thm 8'),
    ('Axis 2: Non-Genetic / Bypass', '2A. Wild-Type NRAS / HRAS Reactivation (RTK/SHP2/SOS1)', 'KRAS-WT-intact relapse + EGFR/MET/FGFR/SHP2 activation',
     'Allele-specific G12C/G12D blockade releases negative feedback -> RTKs load WT NRAS/HRAS with GTP',
     'Deploy pan-RAS(ON) RMC-6236 (inhibits WT NRAS/HRAS too!) or combine with EGFR (cetuximab/CRC) or SHP2/SOS1 inhibitor',
     'PMC11111408 (Nature 2024); PMC11149917'),
    ('Axis 2: Non-Genetic / Bypass', '2B. Downstream MAPK / PI3K Alterations (BRAF, MAP2K1, PIK3CA)', 'ctDNA BRAF V600E/fusion, MEK1/2, or PIK3CA/PTEN',
     'Constitutive downstream ERK/AKT decoupled from KRAS occupancy (alpha = 0, Thm 10)',
     'STOP KRAS-to-KRAS switching (Thm 10) -> Vertical RAF/MEK/ERK or PI3K/mTOR pathway combination',
     'Awad NEJM 2021; PMC13308734; Lean 4 Thm 10'),
    ('Axis 2: Non-Genetic / Bypass', '2C. Lineage Plasticity & YAP1/TEAD EMT (PDAC / NSCLC)', 'KRAS-independent squamous/EMT shift + YAP1/TEAD signature',
     'YAP1/TEAD transcriptional program sustains proliferation without KRAS signaling (alpha = 0)',
     'Combine KRAS inhibitor with allosteric pan-TEAD inhibitor (PMC10293011) or chemotherapy backbone',
     'PMC10293011; PMC11528210; Lean 4 Thm 10'),
]
tdf = pd.DataFrame(triage, columns=['axis','subclass','biomarker','mechanism','recommended_action','evidence_anchor'])
tdf.to_csv(f"{OUT}/two_axis_kras_clinical_triage.csv", index=False)
print("\nSaved unified Two-Axis KRAS Clinical Resistance Triage Matrix (8 pathways)!")
