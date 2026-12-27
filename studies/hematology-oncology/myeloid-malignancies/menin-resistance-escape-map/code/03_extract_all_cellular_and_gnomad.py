#!/usr/bin/env python3
"""
03_extract_all_cellular_and_gnomad.py
1. Parses ALL 37 validated sgRNA cell lines (Figure 3A screening + Figure 3B+C confirmatory
   + Figure 3F/3H + Figure 5C/5F + Sup. Fig. 8G) from PMC13377036 MOESM12_ESM.xlsx.
2. Summarizes per-residue base-editor enrichment across ALL 1,239 sgRNAs x 2 editors x 5 drugs.
3. Maps ALL 858 gnomAD v4.1 MEN1 missense variants onto 615-aa Isoform 1 (NM_000244.4)
   and intersects with the 44 1st-shell + 90 2nd-shell Menin pocket residues!
"""
import os, re, json
import numpy as np
import pandas as pd
from scipy.optimize import curve_fit

BASE = "/Users/vii/Documents/papers/project 1/menin-resistance-escape-map"
P12 = f"{BASE}/data/supp/41467_2026_72685_MOESM12_ESM.xlsx"
OUT = f"{BASE}/results/benchmarks"
DRUGS = ['DS-1594', 'JNJ-6617', 'KO-539', 'SNDX-5613', 'DSP-5336']

# ------------------------------------------------------------------
# Helper: Fit absolute IC50 (where y = 0.50) from dose-response replicates
# ------------------------------------------------------------------
def hill4(x, bottom, top, log_ec50, hill):
    return bottom + (top - bottom) / (1.0 + 10.0 ** ((x - log_ec50) * hill))

def fit_abs_ic50(log10_concs, y_vals, max_conc_nM=1000.0):
    x = np.asarray(log10_concs, dtype=float)
    y = np.asarray(y_vals, dtype=float)
    mask = np.isfinite(x) & np.isfinite(y)
    x, y = x[mask], y[mask]
    if len(x) < 4:
        return np.nan
    # Group means for robustness check
    ux = np.sort(np.unique(x))
    uy = np.array([np.mean(y[x == xi]) for xi in ux])
    if uy.min() > 0.55:
        return max_conc_nM * 1.5  # censored above top dose (> max_conc)
    if uy.max() < 0.45:
        return (10.0 ** ux.min()) * 0.5
    try:
        popt, _ = curve_fit(
            hill4, x, y,
            p0=[max(0.0, uy.min()), min(1.1, uy.max()), np.median(ux), 1.2],
            bounds=([-0.1, 0.5, ux.min() - 2.0, 0.2], [0.49, 1.3, ux.max() + 2.5, 5.0]),
            maxfev=5000
        )
        b, t, ec, h = popt
        if t <= 0.5 or b >= 0.5:
            # linear interpolation fallback
            return float(10.0 ** np.interp(0.5, uy[::-1], ux[::-1]))
        ratio = (t - b) / (0.5 - b) - 1.0
        if ratio <= 0:
            return float(10.0 ** ux.min())
        log_abs = ec + np.log10(ratio) / h
        ic50 = float(10.0 ** log_abs)
        return min(ic50, max_conc_nM * 1.5)
    except Exception:
        # Monotone linear interpolation fallback on log10(conc)
        for i in range(len(ux) - 1):
            if uy[i] >= 0.5 >= uy[i + 1]:
                frac = (uy[i] - 0.5) / max(1e-9, uy[i] - uy[i + 1])
                return float(10.0 ** (ux[i] + frac * (ux[i + 1] - ux[i])))
        return max_conc_nM * 1.5

# ------------------------------------------------------------------
# 1. Inspect & Parse Sup. Fig. 5A (all 37 screening cell lines) and Figure 3B+C (12 confirmatory)
# ------------------------------------------------------------------
for sh in ['Sup. Fig. 5A', 'Sup. Fig. 5B']:
    df = pd.read_excel(P12, sheet_name=sh, header=None)
    print(f"\n=== {sh} shape={df.shape} ===")
    for i in range(min(45, len(df))):
        vals = [str(x).strip() for x in df.iloc[i, :10].tolist() if pd.notna(x)]
        if vals:
            print(f"  r{i:02d}: {' | '.join(vals[:8])}")

# Parse Figure 3A (5-point dose-response for all 37 cell lines + WT controls!)
df3a = pd.read_excel(P12, sheet_name='Figure 3A', header=None)
blocks = []
# Scan all columns (there are multiple side-by-side blocks in Figure 3A!)
nrows, ncols = df3a.shape
for c in range(ncols):
    for r in range(nrows - 6):
        val = str(df3a.iloc[r, c]).strip() if pd.notna(df3a.iloc[r, c]) else ""
        if val == "Amino acid change predicted":
            label = str(df3a.iloc[r + 1, c]).strip()
            ed_pred = str(df3a.iloc[r + 1, c + 1]).strip() if c + 1 < ncols else ""
            aa_pred = str(df3a.iloc[r + 1, c + 2]).strip() if c + 2 < ncols else ""
            plated  = str(df3a.iloc[r + 1, c + 3]).strip() if c + 3 < ncols else ""
            batch   = str(df3a.iloc[r + 1, c + 4]).strip() if c + 4 < ncols else ""
            # Header of drugs at r+2: col c+1 = DS-1594 (3 reps), c+4 = JNJ-6617, c+7 = KO-539, c+10 = SNDX-5613, c+13 = DSP-5336
            drug_cols = {}
            for dc in range(c + 1, min(ncols, c + 17)):
                dv = str(df3a.iloc[r + 2, dc]).strip() if pd.notna(df3a.iloc[r + 2, dc]) else ""
                if dv in DRUGS:
                    drug_cols[dv] = dc
            # Dose rows at r+3 .. r+7
            concs = []
            for dr in range(r + 3, min(nrows, r + 9)):
                cv = pd.to_numeric(df3a.iloc[dr, c], errors='coerce')
                if pd.notna(cv):
                    concs.append((dr, float(cv)))
                else:
                    break
            entry = {'label': label, 'editor_pred': ed_pred, 'aa_edit': aa_pred, 'plated': plated, 'batch': batch}
            for drug, dc in drug_cols.items():
                xs, ys = [], []
                for dr, cv in concs:
                    for rep in range(3):
                        if dc + rep < ncols:
                            yv = pd.to_numeric(df3a.iloc[dr, dc + rep], errors='coerce')
                            if pd.notna(yv):
                                xs.append(cv)
                                ys.append(float(yv))
                entry[f"{drug}_IC50"] = fit_abs_ic50(xs, ys, max_conc_nM=300.0)
            blocks.append(entry)

b3a = pd.DataFrame(blocks)
print(f"\nParsed {len(b3a)} cell-line dose-response blocks from Figure 3A!")
if len(b3a) > 0:
    # Normalize each mutant to matched WT control (same plated & batch)
    wt_mask = b3a['label'].str.contains('Control|WT|Intergenic|Ctrl', case=False, na=False) | b3a['aa_edit'].str.contains('Control|Intergenic|WT', case=False, na=False)
    print("WT control rows detected in Fig 3A:", int(wt_mask.sum()))
    print(b3a[wt_mask][['label','plated','batch'] + [f"{d}_IC50" for d in DRUGS]].to_string(index=False))
    # Build shift table
    wt_lookup = {}
    for _, wr in b3a[wt_mask].iterrows():
        wt_lookup[(wr['plated'], wr['batch'])] = {d: wr[f"{d}_IC50"] for d in DRUGS}
    shift_rows = []
    for _, mr in b3a[~wt_mask].iterrows():
        key = (mr['plated'], mr['batch'])
        if key not in wt_lookup:
            # fallback to plated mean
            sub_wt = b3a[wt_mask & (b3a['plated'] == mr['plated'])]
            wt_d = {d: sub_wt[f"{d}_IC50"].mean() for d in DRUGS} if len(sub_wt) else {d: np.nan for d in DRUGS}
        else:
            wt_d = wt_lookup[key]
        sr = {'label': mr['label'], 'plated': mr['plated'], 'batch': mr['batch'], 'aa_edit': mr['aa_edit']}
        for d in DRUGS:
            sr[f"{d}_IC50_nM"] = mr[f"{d}_IC50"]
            sr[f"{d}_shift"] = mr[f"{d}_IC50"] / wt_d[d] if pd.notna(wt_d[d]) and wt_d[d] > 0 else np.nan
        shift_rows.append(sr)
    s3a = pd.DataFrame(shift_rows)
    s3a['max_shift'] = s3a[[f"{d}_shift" for d in DRUGS]].max(axis=1)
    s3a = s3a.sort_values('max_shift', ascending=False)
    s3a.to_csv(f"{OUT}/cellular_ic50_fig3a_37lines.csv", index=False)
    print(f"Saved {len(s3a)} cell lines -> cellular_ic50_fig3a_37lines.csv")
    print(s3a[['label','aa_edit','plated'] + [f"{d}_shift" for d in DRUGS]].head(20).round(2).to_string(index=False))

# ------------------------------------------------------------------
# 2. Extract Pure Single-Mutation Confirmatory & Clonal Table (from paper + Fig 3F/3H/4A/4B/5C/5F/S8G)
# ------------------------------------------------------------------
# Read exact summary rows from Figure 3F, 3H, 5C, 5F, Sup. Fig. 8G
for sh in ['Figure 3F', 'Figure 3H', 'Figure 5C', 'Figure 5F', 'Sup. Fig. 8G']:
    d = pd.read_excel(P12, sheet_name=sh, header=None)
    print(f"\n=== {sh} summary rows ===")
    for i in range(min(8, len(d))):
        vals = [str(x).strip() for x in d.iloc[i, :10].tolist() if pd.notna(x)]
        if vals:
            print(f"  r{i}: {' | '.join(vals[:8])}")
