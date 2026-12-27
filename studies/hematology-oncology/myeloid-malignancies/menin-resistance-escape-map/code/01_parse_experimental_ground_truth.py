#!/usr/bin/env python3
"""
01_parse_experimental_ground_truth.py
Extracts clean, verified experimental ground-truth tables from:
  1. PMC13377036 (Nat Commun 2026) MOESM12_ESM.xlsx:
       - Figure 4A: 30 biochemical TR-FRET Ki ratios (6 mutants x 5 drugs)
       - Figure 4B: 25 matched Ki vs cellular IC50 log2 ratios
       - Figure 3A / 3B+C / 3F / 3H / 5C / 5F / Sup. Fig. 8G: cellular IC50 shifts
       - Sup. Fig. 10B-F: experimental atomic ligand displacements in M327I crystals
  2. PMC13377036 MOESM4_ESM.xlsx:
       - Full 1,239 sgRNA x 2 base editors x 5 clinical drugs screen (12,390 readouts)
  3. PMC13377036 MOESM7_ESM.xlsx:
       - MLL1 k_off and KD ratios for WT, M327I, T349M, G331R, S160C
"""
import os, re, json
import numpy as np
import pandas as pd
from scipy.optimize import curve_fit

BASE = "/Users/vii/Documents/papers/project 1/menin-resistance-escape-map"
P12 = f"{BASE}/data/supp/41467_2026_72685_MOESM12_ESM.xlsx"
P4  = f"{BASE}/data/supp/41467_2026_72685_MOESM4_ESM.xlsx"
P7  = f"{BASE}/data/supp/41467_2026_72685_MOESM7_ESM.xlsx"
OUT = f"{BASE}/results/benchmarks"
os.makedirs(OUT, exist_ok=True)

DRUGS = ['DS-1594', 'JNJ-6617', 'KO-539', 'DSP-5336', 'SNDX-5613']
RT = 0.592  # kcal/mol at 298K

# ------------------------------------------------------------------
# 1. Biochemical TR-FRET Ki fold-changes (Figure 4A)
# ------------------------------------------------------------------
df4a = pd.read_excel(P12, sheet_name='Figure 4A', header=None)
ki_rows = []
for block_idx, (start_col, muts) in enumerate([
    (0,  ['WT', 'M327I', 'G331R', 'T349M']),
    (41, ['WT', 'C334R', 'E368K', 'V372A'])
]):
    for d_i, drug in enumerate(DRUGS):
        raw_start = start_col + d_i * 8
        norm_start = raw_start + 4
        for m_i, mut in enumerate(muts):
            raw_vals = pd.to_numeric(df4a.iloc[4:, raw_start + m_i], errors='coerce').dropna()
            norm_vals = pd.to_numeric(df4a.iloc[4:, norm_start + m_i], errors='coerce').dropna()
            if mut == 'WT':
                continue
            mean_fold = float(norm_vals.mean())
            med_fold = float(norm_vals.median())
            geom_fold = float(np.exp(np.mean(np.log(norm_vals[norm_vals > 0]))))
            ki_rows.append({
                'assay_block': 'KMT2A' if block_idx == 0 else 'KMT2B',
                'mutation': mut,
                'pos_615': int(re.findall(r'\d+', mut)[0]),
                'wt_aa': mut[0],
                'mut_aa': mut[-1],
                'drug': drug,
                'n_rep': int(len(norm_vals)),
                'raw_Ki_nM_mean': float(raw_vals.mean()),
                'Ki_fold_mean': mean_fold,
                'Ki_fold_median': med_fold,
                'Ki_fold_geom': geom_fold,
                'Ki_fold_sd': float(norm_vals.std()),
                'log2_Ki_fold': float(np.log2(mean_fold)),
                'ddG_kcal_mol': float(RT * np.log(mean_fold)),
                'ddG_geom_kcal_mol': float(RT * np.log(geom_fold)),
            })
ki_df = pd.DataFrame(ki_rows)
ki_df.to_csv(f"{OUT}/biochemical_ki_30.csv", index=False)
print(f"[1] Saved {len(ki_df)} biochemical TR-FRET Ki ratios -> biochemical_ki_30.csv")

# ------------------------------------------------------------------
# 2. Figure 4B matched Ki vs Cellular IC50 log2 ratios
# ------------------------------------------------------------------
df4b = pd.read_excel(P12, sheet_name='Figure 4B', header=None)
f4b_rows = []
for idx in range(2, len(df4b)):
    row = df4b.iloc[idx]
    if pd.notna(row[0]) and pd.notna(row[1]) and str(row[0]).strip() in DRUGS:
        f4b_rows.append({
            'drug': str(row[0]).strip(),
            'mutation': str(row[1]).strip(),
            'log2_IC50_fold': float(row[2]),
            'log2_Ki_fold': float(row[3]),
            'IC50_fold': float(2.0 ** float(row[2])),
            'Ki_fold': float(2.0 ** float(row[3])),
        })
f4b_df = pd.DataFrame(f4b_rows)
f4b_df.to_csv(f"{OUT}/matched_ki_ic50_fig4b.csv", index=False)
r_ki_ic50 = np.corrcoef(f4b_df['log2_Ki_fold'], f4b_df['log2_IC50_fold'])[0, 1]
print(f"[2] Saved {len(f4b_df)} matched Ki vs IC50 pairs -> Pearson r = {r_ki_ic50:.4f} (R^2 = {r_ki_ic50**2:.4f})")

# ------------------------------------------------------------------
# 3. Parse MLL1 off-rate kinetics (MOESM7)
# ------------------------------------------------------------------
df7 = pd.read_excel(P7, sheet_name='Summary and Method', header=None)
print("\n[3] MOESM7 MLL1 k_off summary rows:")
for i in range(min(10, len(df7))):
    vals = [str(x) for x in df7.iloc[i].dropna().tolist()]
    if vals:
        print(f"  Row {i}: {' | '.join(vals[:12])}")

# ------------------------------------------------------------------
# 4. Parse Sup. Fig. 10B-F (Experimental M327I Ligand Atomic Shifts)
# ------------------------------------------------------------------
df10 = pd.read_excel(P12, sheet_name='Sup. Fig. 10B-F', header=None)
print("\n[4] Sup. Fig. 10B-F preview:")
print(df10.dropna(how='all').head(15).iloc[:, :12].to_string())

# ------------------------------------------------------------------
# 5. Parse full CRISPR Base-Editor Screen (MOESM4: 1,239 sgRNAs x 2 editors x 5 drugs)
# ------------------------------------------------------------------
df4 = pd.read_excel(P4, sheet_name='Screen_Day21_Rel_Day0_Rel_DMSO')
screen_rows = []
# Left half: A->G editor (cols 0..12), Right half: C->T editor (cols 30..42)
for ed_label, offset in [('A->G', 0), ('C->T', 30)]:
    c_barcode = df4.columns[offset + 2]
    c_pred_ed = df4.columns[offset + 4]
    c_nt_edit = df4.columns[offset + 5]
    c_aa_edit = df4.columns[offset + 6]
    c_ds      = df4.columns[offset + 7]
    c_jnj     = df4.columns[offset + 8]
    c_ko      = df4.columns[offset + 9]
    c_sndx    = df4.columns[offset + 10]
    c_dsp     = df4.columns[offset + 11]
    c_pos     = df4.columns[offset + 12]
    for _, r in df4.iterrows():
        aa_str = str(r[c_aa_edit]) if pd.notna(r[c_aa_edit]) else ""
        pred_ed = str(r[c_pred_ed]) if pd.notna(r[c_pred_ed]) else ""
        # Only attribute edit if predicted for THIS editor
        is_native = (ed_label == 'A->G' and 'A-G' in pred_ed) or (ed_label == 'C->T' and 'C-T' in pred_ed)
        screen_rows.append({
            'editor': ed_label,
            'sgrna': str(r[c_barcode]),
            'pred_editor_match': is_native,
            'nt_edit': str(r[c_nt_edit]) if pd.notna(r[c_nt_edit]) else "",
            'aa_edit': aa_str,
            'aa_pos_approx': pd.to_numeric(r[c_pos], errors='coerce'),
            'DS-1594': pd.to_numeric(r[c_ds], errors='coerce'),
            'JNJ-6617': pd.to_numeric(r[c_jnj], errors='coerce'),
            'KO-539': pd.to_numeric(r[c_ko], errors='coerce'),
            'SNDX-5613': pd.to_numeric(r[c_sndx], errors='coerce'),
            'DSP-5336': pd.to_numeric(r[c_dsp], errors='coerce'),
        })
scr_df = pd.DataFrame(screen_rows)
scr_df['max_log2fc'] = scr_df[DRUGS].max(axis=1)
scr_df['min_log2fc'] = scr_df[DRUGS].min(axis=1)
scr_df.to_csv(f"{OUT}/base_editor_screen_2478.csv", index=False)
print(f"\n[5] Saved {len(scr_df)} sgRNA-editor rows ({len(scr_df)*5} drug readouts) -> base_editor_screen_2478.csv")
top_scr = scr_df[scr_df['max_log2fc'] >= 3.75].sort_values('max_log2fc', ascending=False)
print(f"    Enriching guides (max Log2FC >= 3.75): {len(top_scr)}")
print(top_scr[['editor','aa_pos_approx','aa_edit','DS-1594','JNJ-6617','KO-539','SNDX-5613','DSP-5336']].head(30).round(2).to_string(index=False))

# ------------------------------------------------------------------
# 6. Parse Sup. Fig. 5A & 5B (Exact absolute IC50 values and shifts!)
# ------------------------------------------------------------------
for sh in ['Sup. Fig. 5A', 'Sup. Fig. 5B', 'Figure 3B+C', 'Figure 5C', 'Figure 5F']:
    d = pd.read_excel(P12, sheet_name=sh, header=None).dropna(how='all')
    print(f"\n=== {sh} ({d.shape}) preview ===")
    print(d.head(12).iloc[:, :10].to_string())
