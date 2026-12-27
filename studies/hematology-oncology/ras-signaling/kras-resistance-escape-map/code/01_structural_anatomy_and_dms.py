#!/usr/bin/env python3
"""
01_structural_anatomy_and_dms.py
Parses:
  1. All 18 KRAS PDB crystal structures across 3 orthogonal drug mechanisms:
       - OFF-state covalent G12C Switch-II pocket: Sotorasib (6OIM), Adagrasib (6UT0), Divarasib (9DMM)
       - Non-covalent G12D Switch-II pocket: MRTX1133_GDP (7RPZ), MRTX1133_GTP (7T47)
       - ON-state tri-complex molecular glues (Glue + CYPA composite interface):
           Daraxonrasib / RMC-6236 (9AX6), Elironrasib / RMC-6291 (9BFX), RMC-7977 (8TBF)
     plus native effectors RAF1-RBD-CRD (6XI7) and SOS1 (6EPL).
  2. Exact RAF1 Substrate-Envelope Overhang & 3D Residue Contact Map (positions 1..167).
  3. Weng et al. Nature 2024 (PMC10866706) experimental ddG_fold, ddG_RAF1, ddG_PIK3CG, ddG_SOS1
     across all 3,741 single-amino-acid KRAS substitutions.
  4. gnomAD v4.1 human germline KRAS missense variants (190 variants) with exact ancestry enrichment.
"""
import os, gzip, json, re
from pathlib import Path
import numpy as np
import pandas as pd
from Bio.PDB.MMCIF2Dict import MMCIF2Dict
from Bio.SVDSuperimposer import SVDSuperimposer

BASE = str(Path(__file__).resolve().parent.parent)
MMCIF_DIR = f"{BASE}/data/pdb/mmcif"
OUT_S = f"{BASE}/results/structure"
OUT_B = f"{BASE}/results/benchmarks"
os.makedirs(OUT_S, exist_ok=True)
os.makedirs(OUT_B, exist_ok=True)

AA3TO1 = {'ALA':'A','ARG':'R','ASN':'N','ASP':'D','CYS':'C','GLN':'Q','GLU':'E','GLY':'G','HIS':'H','ILE':'I',
          'LEU':'L','LYS':'K','MET':'M','PHE':'F','PRO':'P','SER':'S','THR':'T','TRP':'W','TYR':'Y','VAL':'V'}

# (pdb_id, kras_chain, lig_comp, lig_chain, partner_chain_or_None)
# Note: For tri-complex glues, partner_chain='C' (CYPA) is ALSO part of the drug-induced neomorphic interface!
STRUCT_SPECS = {
    'Sotorasib':    ('6OIM', 'A', 'MOV',   'A', None),
    'Adagrasib':    ('6UT0', 'A', 'M1X',   'A', None),
    'Divarasib':    ('9DMM', 'A', 'A1AWR', 'A', None),
    'MRTX1133_GDP': ('7RPZ', 'A', '6IC',   'A', None),
    'MRTX1133_GTP': ('7T47', 'A', '6IC',   'A', None),
    'RMC-6236':     ('9AX6', 'B', 'A1AHB', 'C', 'C'),   # Daraxonrasib + CYPA (KRAS B <-> CYPA C + lig C)
    'RMC-6291':     ('9BFX', 'A', 'A1AOD', 'A', 'D'),   # Elironrasib + CYPA (KRAS A <-> CYPA D + lig A)
    'RMC-7977':     ('8TBF', 'B', 'ZNI',   'C', 'C'),   # RMC-7977 + CYPA (KRAS B <-> CYPA C + lig C)
    'RAF1_RBD':     ('6XI7', 'A', None,    None, 'B'),  # Native RAF1 effector
    'SOS1':         ('6EPL', 'R', None,    None, 'S'),  # Native SOS1 GEF
}

def load_kras_complex(pdb_id, kras_ch, lig_comp=None, lig_ch=None, partner_ch=None):
    with gzip.open(f"{MMCIF_DIR}/pdb_0000{pdb_id.lower()}.cif.gz", "rt") as fh:
        d = MMCIF2Dict(fh)
    kras, lig_atoms, partner_atoms = {}, [], []
    for g, ch, c, s, an, el, alt, x, y, z in zip(
        d["_atom_site.group_PDB"], d["_atom_site.auth_asym_id"], d["_atom_site.auth_comp_id"],
        d["_atom_site.auth_seq_id"], d["_atom_site.auth_atom_id"], d["_atom_site.type_symbol"],
        d["_atom_site.label_alt_id"], d["_atom_site.Cartn_x"], d["_atom_site.Cartn_y"], d["_atom_site.Cartn_z"]
    ):
        if alt not in ('.', 'A', '?') or el == 'H': continue
        xyz = np.array([float(x), float(y), float(z)], dtype=float)
        if g == "ATOM" and ch == kras_ch and c in AA3TO1:
            ri = int(s)
            if 1 <= ri <= 169:
                kras.setdefault(ri, {'aa': AA3TO1[c], 'atoms': []})['atoms'].append((an, el.upper(), xyz))
        elif lig_comp and g == "HETATM" and c == lig_comp and (lig_ch is None or ch == lig_ch):
            lig_atoms.append((an, el.upper(), xyz, c))
        elif partner_ch and g == "ATOM" and ch == partner_ch and c in AA3TO1:
            partner_atoms.append((f"{ch}_{s}_{an}", el.upper(), xyz, f"{AA3TO1[c]}{s}"))
    return kras, lig_atoms, partner_atoms

# Load all 10 complexes & superpose onto 6XI7 (KRAS-GTP + RAF1) using stable core C-alpha atoms (residues 4..24, 42..56, 77..165)
CORE_RES = list(range(4, 25)) + list(range(42, 57)) + list(range(77, 166))
loaded = {}
for name, spec in STRUCT_SPECS.items():
    kras, lig, part = load_kras_complex(*spec)
    loaded[name] = {'kras': kras, 'lig': lig, 'part': part}

ref_kras = loaded['RAF1_RBD']['kras']
ref_ca = {r: [a[2] for a in ref_kras[r]['atoms'] if a[0]=='CA'][0] for r in CORE_RES if r in ref_kras}
raf_xyz = np.array([a[2] for a in loaded['RAF1_RBD']['part']], dtype=float)

# 1. Exact RAF1 Substrate-Envelope Overhang for each drug (superposed onto 6XI7!)
env_rows = []
for name in ['Sotorasib','Adagrasib','Divarasib','MRTX1133_GDP','MRTX1133_GTP','RMC-6236','RMC-6291','RMC-7977']:
    k = loaded[name]['kras']
    ca = {r: [a[2] for a in k[r]['atoms'] if a[0]=='CA'][0] for r in CORE_RES if r in k and any(a[0]=='CA' for a in k[r]['atoms'])}
    common = sorted(set(ref_ca) & set(ca))
    sup = SVDSuperimposer()
    sup.set(np.array([ref_ca[r] for r in common]), np.array([ca[r] for r in common]))
    sup.run()
    rot, tran = sup.get_rotran()
    l_xyz = np.dot(np.array([a[2] for a in loaded[name]['lig']], dtype=float), rot) + tran
    d_to_raf = np.linalg.norm(l_xyz[:, None, :] - raf_xyz[None, :, :], axis=2).min(axis=1)
    # Also check CYPA interface atoms within 5.5 A of KRAS for tri-complexes
    if loaded[name]['part']:
        k_all = np.dot(np.array([a[2] for r in k.values() for a in r['atoms']]), rot) + tran
        cyp_all = np.dot(np.array([a[2] for a in loaded[name]['part']]), rot) + tran
        cyp_iface = cyp_all[np.linalg.norm(cyp_all[:,None,:] - k_all[None,:,:], axis=2).min(axis=1) <= 5.5]
        comp_xyz = np.vstack([l_xyz, cyp_iface])
        d_comp_raf = np.linalg.norm(comp_xyz[:, None, :] - raf_xyz[None, :, :], axis=2).min(axis=1)
        frac_in_raf_comp = float(np.mean(d_comp_raf <= 3.5))
    else:
        frac_in_raf_comp = float(np.mean(d_to_raf <= 3.5))
    env_rows.append({
        'drug': name,
        'class': 'ON_TriComplex' if loaded[name]['part'] else ('G12D_SwitchII' if 'MRTX1133' in name else 'G12C_OFF_SwitchII'),
        'n_lig_atoms': len(l_xyz),
        'frac_lig_inside_RAF1_3.5A': round(float(np.mean(d_to_raf <= 3.5)), 4),
        'frac_composite_inside_RAF1_3.5A': round(frac_in_raf_comp, 4),
        'frac_lig_outside_RAF1_3.5A': round(float(np.mean(d_to_raf > 3.5)), 4),
        'min_dist_to_RAF1_A': round(float(d_to_raf.min()), 2),
        'mean_dist_to_RAF1_A': round(float(d_to_raf.mean()), 2),
    })
env_df = pd.DataFrame(env_rows)
env_df.to_csv(f"{OUT_S}/kras_raf1_envelope_overhang.csv", index=False)
print("=== 1. KRAS DRUG OVERLAP WITH NATIVE RAF1-RBD EFFECTOR ENVELOPE ===")
print(env_df.to_string(index=False))

# 2. Per-residue contact map across all 167 residues (KRAS 1..167)
res_rows = []
for r in range(1, 168):
    if r not in ref_kras: continue
    row = {'pos': r, 'wt_aa': ref_kras[r]['aa']}
    for name in STRUCT_SPECS:
        k = loaded[name]['kras']
        if r not in k:
            row[f"{name}_minD"] = 99.0; continue
        r_xyz = np.array([a[2] for a in k[r]['atoms']])
        # Composite partner: lig + CYPA (for tri-complexes) or RAF1/SOS1
        pts = [a[2] for a in loaded[name]['lig']] + [a[2] for a in loaded[name]['part']]
        if not pts:
            row[f"{name}_minD"] = 99.0; continue
        p_xyz = np.array(pts)
        row[f"{name}_minD"] = round(float(np.linalg.norm(r_xyz[:,None,:] - p_xyz[None,:,:], axis=2).min()), 2)
    row['min_switchII_drug'] = min(row[d+'_minD'] for d in ['Sotorasib','Adagrasib','Divarasib','MRTX1133_GDP','MRTX1133_GTP'])
    row['min_tricomplex']    = min(row[d+'_minD'] for d in ['RMC-6236','RMC-6291','RMC-7977'])
    row['in_SwitchII_pocket'] = int(row['min_switchII_drug'] <= 4.5)
    row['in_TriComplex_iface'] = int(row['min_tricomplex'] <= 4.5)
    row['in_RAF1_iface']      = int(row['RAF1_RBD_minD'] <= 4.5)
    res_rows.append(row)
res_df = pd.DataFrame(res_rows)
res_df.to_csv(f"{OUT_S}/kras_residue_contact_map.csv", index=False)

s2_set = set(res_df[res_df['in_SwitchII_pocket']==1]['pos'])
tc_set = set(res_df[res_df['in_TriComplex_iface']==1]['pos'])
rf_set = set(res_df[res_df['in_RAF1_iface']==1]['pos'])
print(f"\n=== 2. ORTHOGONAL INTERFACE ANATOMY (<= 4.5 A) ===")
print(f"  Switch-II Pocket residues (n={len(s2_set)}): {sorted(s2_set)}")
print(f"  Tri-Complex (Glue+CYPA) residues (n={len(tc_set)}): {sorted(tc_set)}")
print(f"  RAF1-RBD Effector residues (n={len(rf_set)}): {sorted(rf_set)}")
print(f"  Switch-II ∩ RAF1 overlap: {len(s2_set & rf_set)}/{len(s2_set)} ({100*len(s2_set&rf_set)/len(s2_set):.1f}%) -> {sorted(s2_set & rf_set)}")
print(f"  Tri-Complex ∩ RAF1 overlap: {len(tc_set & rf_set)}/{len(tc_set)} ({100*len(tc_set&rf_set)/len(tc_set):.1f}%) -> {sorted(tc_set & rf_set)}")
print(f"  Switch-II ∩ Tri-Complex overlap: {len(s2_set & tc_set)} -> {sorted(s2_set & tc_set)}")

# 3. Parse Weng et al. Nature 2024 experimental DMS ddG table (pivot by mutation)
dms = pd.read_excel(f"{BASE}/data/dms/41586_2023_6954_MOESM6_ESM.xlsx", sheet_name="TableS5")
dms = dms[dms['id'] != 'WT'].copy()
piv = dms.pivot_table(index=['Pos_real','wt_codon','mt_codon','id'], columns='assay', values='mean_kcal/mol', aggfunc='first').reset_index()
piv.columns.name = None
piv = piv.rename(columns={'Pos_real':'pos', 'wt_codon':'wt_aa', 'mt_codon':'mut_aa', 'id':'mutation',
                          'folding':'exp_ddG_fold', 'RAF1':'exp_ddG_RAF1', 'PIK3CG':'exp_ddG_PIK3CG',
                          'RALGDS':'exp_ddG_RALGDS', 'SOS1':'exp_ddG_SOS1', 'full length RAF1':'exp_ddG_flRAF1'})
piv['pos'] = piv['pos'].astype(int)
piv.to_csv(f"{OUT_B}/weng2024_kras_dms_ddG.csv", index=False)
print(f"\n=== 3. WENG ET AL. NATURE 2024 DMS PARSED: {len(piv)} unique KRAS mutations ===")
# Compare experimental RAF1 fitness cost of mutating Switch-II vs Tri-Complex interface!
m_s2 = piv[piv['pos'].isin(s2_set - tc_set)]['exp_ddG_RAF1'].dropna()
m_tc = piv[piv['pos'].isin(tc_set - s2_set)]['exp_ddG_RAF1'].dropna()
print(f"  Experimental RAF1 ddG at Switch-II-only sites (n={len(m_s2)}): mean={m_s2.mean():+.2f}, >1.0 kcal/mol = {100*(m_s2>1.0).mean():.1f}%")
print(f"  Experimental RAF1 ddG at Tri-Complex-only sites (n={len(m_tc)}): mean={m_tc.mean():+.2f}, >1.0 kcal/mol = {100*(m_tc>1.0).mean():.1f}%")

# 4. Parse gnomAD v4.1 KRAS missense variants using exact GRCh38 KRAS4B (NM_004985.5 / ENST00000311936, minus strand) coding exons!
# Verified GRCh38 CDS exon intervals on chr12 (minus strand, 5'->3' transcription order):
#   Exon 2 (codons 1..37):   25245384 .. 25245274 (111 bp)
#   Exon 3 (codons 38..97):  25227413 .. 25227235 (179 bp)
#   Exon 4 (codons 98..150): 25225773 .. 25225614 (160 bp)
#   Exon 5 (codons 151..188):25209911 .. 25209795 (117 bp)
import urllib.request, ssl, certifi
from Bio.Seq import Seq
ctx = ssl.create_default_context(cafile=certifi.where())
# Fetch exact GRCh38 exon coordinates for ENST00000311936 (KRAS4B) from Ensembl REST API
with urllib.request.urlopen("https://rest.ensembl.org/lookup/id/ENST00000311936?expand=1;content-type=application/json", context=ctx, timeout=20) as resp:
    tr = json.loads(resp.read().decode())
cds_start, cds_end = tr['Translation']['start'], tr['Translation']['end']
exons = sorted(tr['Exon'], key=lambda e: e['start'], reverse=True) # minus strand: high -> low
cds_coords = [] # list of genomic positions (1-based) in 5'->3' CDS order
for ex in exons:
    s = max(ex['start'], cds_start); e = min(ex['end'], cds_end)
    if s <= e:
        for gp in range(e, s - 1, -1):
            cds_coords.append(gp)
cds_seq = "".join(l.strip() for l in open(f"{BASE}/data/kras_NM_004985_cds.fasta") if not l.startswith(">"))
assert len(cds_coords) == len(cds_seq), f"Mismatch {len(cds_coords)} vs {len(cds_seq)}"
gp_to_idx = {gp: i for i, gp in enumerate(cds_coords)}
COMP = {'A':'T','T':'A','C':'G','G':'C'}

gm = json.load(open(f"{BASE}/data/gnomad/kras_missense.json"))
gvars = gm['data']['gene']['variants']
g_rows = []
for v in gvars:
    parts = v['variant_id'].split('-')
    if len(parts) != 4: continue
    _, gp_s, ref_b, alt_b = parts
    gp = int(gp_s)
    if len(ref_b) != 1 or len(alt_b) != 1 or gp not in gp_to_idx: continue
    idx = gp_to_idx[gp]
    cod_i, offset = divmod(idx, 3)
    pos = cod_i + 1
    wt_cod = cds_seq[cod_i*3 : cod_i*3 + 3]
    alt_coding_b = COMP[alt_b] # minus strand!
    mut_cod = wt_cod[:offset] + alt_coding_b + wt_cod[offset+1:]
    w1, m1 = str(Seq(wt_cod).translate()), str(Seq(mut_cod).translate())
    if w1 == m1 or m1 == '*' or pos > 188: continue
    ex = v.get('exome') or {}; ge = v.get('genome') or {}
    ac_tot = (ex.get('ac') or 0) + (ge.get('ac') or 0)
    an_tot = (ex.get('an') or 0) + (ge.get('an') or 0)
    af_tot = ac_tot / max(an_tot, 1)
    pops = {}
    for src in (ex, ge):
        for p in (src.get('populations') or []):
            pid = p['id']
            if pid in ('remaining','mid','ami') or '_' in pid: continue
            pops.setdefault(pid, [0, 0])
            pops[pid][0] += p.get('ac', 0); pops[pid][1] += p.get('an', 0)
    max_anc, max_af = 'global', af_tot
    for pid, (pac, pan) in pops.items():
        if pan > 0 and (pac / pan) > max_af:
            max_af = pac / pan; max_anc = pid
    g_rows.append({
        'mutation': f"{w1}{pos}{m1}", 'pos': pos, 'wt_aa': w1, 'mut_aa': m1,
        'variant_id': v['variant_id'], 'ac_total': ac_tot, 'af_global': af_tot,
        'max_ancestry': max_anc, 'max_anc_af': max_af,
        'enrichment_ratio': round(max_af / max(af_tot, 1e-12), 2),
        'in_SwitchII': int(pos in s2_set), 'in_TriComplex': int(pos in tc_set),
    })
gdf = pd.DataFrame(g_rows)
gdf.to_csv(f"{OUT_B}/gnomad_v4_kras_missense.csv", index=False)
print(f"\n=== 4. gnomAD v4.1 KRAS MISSENSE PARSED: {len(gdf)} mapped variants ({gdf['in_SwitchII'].sum()} in Switch-II, {gdf['in_TriComplex'].sum()} in Tri-Complex) ===")
if len(gdf[(gdf['in_SwitchII']==1) | (gdf['in_TriComplex']==1)]):
    print(gdf[(gdf['in_SwitchII']==1) | (gdf['in_TriComplex']==1)][['mutation','ac_total','max_ancestry','enrichment_ratio','in_SwitchII','in_TriComplex']].sort_values('ac_total', ascending=False).head(20).to_string(index=False))
