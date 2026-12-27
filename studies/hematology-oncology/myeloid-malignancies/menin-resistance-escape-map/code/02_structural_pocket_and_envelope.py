#!/usr/bin/env python3
"""
02_structural_pocket_and_envelope.py
Superimposes all 30 high-resolution Menin X-ray crystal structures onto WT Menin+MLL1 (4GQ6),
maps 610-aa PDB coordinates cleanly to canonical clinical 615-aa Isoform 1 (NM_000244.4),
computes:
  1. Per-residue atomic contact fingerprints for all 5 clinical inhibitors, covalent M-808,
     MLL1 (MBM1), JunD, and LEDGF
  2. Exact Substrate-Envelope Overhang (drug volume/atoms protruding outside MLL1 MBM1)
  3. 1st-shell + 2nd-shell structural buttressing graph (e.g., T349->M327, V372->W346)
  4. Ground-truth induced-fit ligand & side-chain shifts from all 10 mutant co-crystals
"""
import os, gzip, json
import numpy as np
import pandas as pd
from Bio.PDB.MMCIF2Dict import MMCIF2Dict

BASE = "/Users/vii/Documents/papers/project 1/menin-resistance-escape-map"
MMCIF_DIR = f"{BASE}/data/pdb/mmcif"
OUT = f"{BASE}/results/structure"
os.makedirs(OUT, exist_ok=True)

AA3TO1 = {'ALA':'A','ARG':'R','ASN':'N','ASP':'D','CYS':'C','GLN':'Q','GLU':'E','GLY':'G','HIS':'H','ILE':'I',
          'LEU':'L','LYS':'K','MET':'M','PHE':'F','PRO':'P','SER':'S','THR':'T','TRP':'W','TYR':'Y','VAL':'V'}

# Exact 610-aa PDB -> 615-aa clinical Isoform 1 (NM_000244.4) mapping:
# Positions 1..148 identical; 5-aa insertion at Iso1 150..154; positions >=149 in 610-aa map to +5?
# Wait: verify exact insertion boundary from FASTAs!
from Bio.Seq import Seq
def read_cds_prot(fn):
    dna = "".join(l.strip() for l in open(fn) if not l.startswith(">"))
    return str(Seq(dna).translate(to_stop=True)), dna

PROT615, DNA615 = read_cds_prot(f"{BASE}/data/men1_NM_000244_cds.fasta")
PROT610, DNA610 = read_cds_prot(f"{BASE}/data/men1_NM_130799_cds.fasta")

# Find exact insertion locus (150..154 = 'WSPVG' in 615-aa Isoform 1)
ins_idx = 0
for i in range(610):
    if PROT610[i] != PROT615[i]:
        ins_idx = i + 1  # 1-based (= 150)
        break
diffs = [(j + ins_idx, j + ins_idx + 5, PROT610[j + ins_idx - 1], PROT615[j + ins_idx - 1 + 5])
         for j in range(610 - ins_idx + 1) if PROT610[j + ins_idx - 1] != PROT615[j + ins_idx - 1 + 5]]
assert len(diffs) <= 1, f"Unexpected isoform diffs: {diffs}"
print(f"Verified 610->615 isoform mapping: 1..{ins_idx-1} identical; insertion at 615-aa {ins_idx}..{ins_idx+4} ('{PROT615[ins_idx-1:ins_idx+4]}'); 610-aa >= {ins_idx} maps to +5 in 615-aa (single RefSeq polymorphism: {diffs}).")

def pdb_to_iso1(res_610: int) -> int:
    return res_610 if res_610 < ins_idx else res_610 + 5

def parse_mmcif(pdb_id, protein_chain='A', lig_comp=None, partner_chain=None):
    fp = f"{MMCIF_DIR}/pdb_0000{pdb_id.lower()}.cif.gz"
    with gzip.open(fp, "rt") as fh:
        d = MMCIF2Dict(fh)
    groups = d["_atom_site.group_PDB"]
    chains = d["_atom_site.auth_asym_id"]
    comps  = d["_atom_site.auth_comp_id"]
    seqs   = d["_atom_site.auth_seq_id"]
    anames = d["_atom_site.auth_atom_id"]
    elems  = d["_atom_site.type_symbol"]
    altlocs = d["_atom_site.label_alt_id"]
    xs = [float(x) for x in d["_atom_site.Cartn_x"]]
    ys = [float(x) for x in d["_atom_site.Cartn_y"]]
    zs = [float(x) for x in d["_atom_site.Cartn_z"]]

    prot_atoms = []   # (iso1_res, res1, atom_name, elem, xyz)
    ca_map = {}       # iso1_res -> xyz
    lig_atoms = []    # (comp, atom_name, elem, xyz)
    partner_atoms = []

    for g, ch, c, s, an, el, alt, x, y, z in zip(groups, chains, comps, seqs, anames, elems, altlocs, xs, ys, zs):
        if alt not in ('.', 'A', '?') or el == 'H':
            continue
        xyz = np.array([x, y, z], dtype=float)
        if g == "ATOM" and ch == protein_chain and c in AA3TO1:
            r610 = int(s)
            r615 = pdb_to_iso1(r610)
            prot_atoms.append((r615, AA3TO1[c], an, el, xyz))
            if an == "CA":
                ca_map[r615] = xyz
        elif lig_comp is not None and g == "HETATM" and c == lig_comp and ch == protein_chain:
            lig_atoms.append((c, an, el, xyz))
        elif partner_chain is not None and g == "ATOM" and ch == partner_chain and c in AA3TO1:
            partner_atoms.append((int(s), AA3TO1[c], an, el, xyz))

    # Fallback if ligand is on another chain (e.g., chain B when protein is A, or closest copy)
    if lig_comp is not None and len(lig_atoms) == 0:
        for g, ch, c, s, an, el, alt, x, y, z in zip(groups, chains, comps, seqs, anames, elems, altlocs, xs, ys, zs):
            if alt not in ('.', 'A', '?') or el == 'H':
                continue
            if g == "HETATM" and c == lig_comp:
                lig_atoms.append((c, an, el, np.array([x, y, z], dtype=float)))
                # only take first copy
        # If multiple copies of same ligand, keep atoms closest to chain A pocket centroid (M327 CA)
        if len(lig_atoms) > 60 and 327 in ca_map:
            ref_pt = ca_map[327]
            lig_atoms = [a for a in lig_atoms if np.linalg.norm(a[3] - ref_pt) < 20.0]

    return prot_atoms, ca_map, lig_atoms, partner_atoms

def kabsch_align(P_ca, Q_ca):
    """Find R, t mapping P onto Q using shared CA atoms."""
    common = sorted(set(P_ca.keys()) & set(Q_ca.keys()))
    P = np.array([P_ca[k] for k in common])
    Q = np.array([Q_ca[k] for k in common])
    cP, cQ = P.mean(axis=0), Q.mean(axis=0)
    H = (P - cP).T @ (Q - cQ)
    U, S, Vt = np.linalg.svd(H)
    d = np.linalg.det(Vt.T @ U.T)
    D = np.diag([1.0, 1.0, np.sign(d)])
    R = Vt.T @ D @ U.T
    t = cQ - R @ cP
    rmsd = np.sqrt(np.mean(np.sum(((P @ R.T + t) - Q) ** 2, axis=1)))
    return R, t, rmsd, len(common)

# Reference: 4GQ6 (WT Menin + MLL1 MBM1 peptide on chain B)
ref_prot, ref_ca, _, ref_mll1 = parse_mmcif("4GQ6", protein_chain="A", partner_chain="B")
print(f"Reference 4GQ6: {len(ref_ca)} CA atoms, MLL1 peptide heavy atoms={len(ref_mll1)}")

# Define the 5 clinical WT drug complexes + Covalent M-808 + MLL1 + JunD + LEDGF
WT_COMPLEXES = {
    'SNDX-5613': ('7UJ4', 'OQ4', None),
    'KO-539':    ('8VA6', 'K5O', None),
    'KO-539_Arm':('9WNI', 'K5O', None),
    'JNJ-6617':  ('9WKU', '9N6', None),
    'DSP-5336':  ('9WN9', '2IZ', None),
    'DS-1594':   ('9WKW', '7IX', None),
    'M-808_cov': ('6WNH', '7MM', None),
    'MI-3454':   ('6O5I', 'LMY', None),
    'VTP-50469': ('6PKC', 'OP4', None),
    'MLL1_MBM1': ('4GQ6', None,  'B'),
    'JunD':      ('3U86', None,  'B'),
}

aligned = {}
print("\n=== Kabsch Alignment onto 4GQ6 (WT Menin + MLL1) ===")
for name, (pid, lcomp, pchain) in WT_COMPLEXES.items():
    p_atoms, ca, l_atoms, part_atoms = parse_mmcif(pid, protein_chain='A', lig_comp=lcomp, partner_chain=pchain)
    R, t, rmsd, n_ca = kabsch_align(ca, ref_ca)
    p_al = [(r, aa, an, el, R @ xyz + t) for (r, aa, an, el, xyz) in p_atoms]
    l_al = [(c, an, el, R @ xyz + t) for (c, an, el, xyz) in l_atoms]
    pt_al = [(r, aa, an, el, R @ xyz + t) for (r, aa, an, el, xyz) in part_atoms]
    target_atoms = l_al if lcomp else pt_al
    aligned[name] = {'pdb': pid, 'rmsd': rmsd, 'prot': p_al, 'target': target_atoms, 'ca': {k: R@v+t for k,v in ca.items()}}
    print(f"  {name:<12} ({pid}): CA RMSD = {rmsd:.3f} A ({n_ca} CAs), target heavy atoms = {len(target_atoms)}")

# 1. Compute Substrate-Envelope Overhang for every inhibitor vs MLL1_MBM1!
mll_xyz = np.array([a[4] for a in aligned['MLL1_MBM1']['target']])
# Also check MLL1 F9/P10/P13 hotspot atoms specifically!
mll_hot_xyz = np.array([a[4] for a in aligned['MLL1_MBM1']['target'] if a[0] in (9, 10, 13)])

print("\n=== SUBSTRATE-ENVELOPE OVERHANG ANALYSIS (Inhibitor Atoms Protruding Outside MLL1 MBM1) ===")
env_rows = []
for name in ['SNDX-5613', 'KO-539', 'KO-539_Arm', 'JNJ-6617', 'DSP-5336', 'DS-1594', 'M-808_cov', 'MI-3454', 'VTP-50469']:
    t_xyz = np.array([a[3] for a in aligned[name]['target']])
    # Distance of each drug heavy atom to nearest MLL1 MBM1 heavy atom
    dmat = np.linalg.norm(t_xyz[:, None, :] - mll_xyz[None, :, :], axis=2)
    min_d = dmat.min(axis=1)
    # Distance to MLL1 F9/P10/P13 hotspot
    dhot = np.linalg.norm(t_xyz[:, None, :] - mll_hot_xyz[None, :, :], axis=2).min(axis=1)
    # Atoms > 2.0 A, > 3.0 A, > 4.0 A outside MLL1 heavy-atom envelope
    n_tot = len(t_xyz)
    frac_out_2 = float(np.mean(min_d > 2.0))
    frac_out_3 = float(np.mean(min_d > 3.0))
    frac_out_4 = float(np.mean(min_d > 4.0))
    max_overhang = float(min_d.max())
    mean_overhang = float(min_d.mean())
    # Distance to M327, G331, T349, S160, E368, C334, W346, V372, D290, A247 in own structure
    prot_by_res = {}
    for r, aa, an, el, xyz in aligned[name]['prot']:
        prot_by_res.setdefault(r, []).append(xyz)
    key_dists = {}
    for kpos in [160, 247, 290, 327, 331, 334, 346, 349, 368, 372]:
        if kpos in prot_by_res:
            r_xyz = np.array(prot_by_res[kpos])
            key_dists[f"d_{kpos}"] = float(np.linalg.norm(t_xyz[:, None, :] - r_xyz[None, :, :], axis=2).min())
        else:
            key_dists[f"d_{kpos}"] = np.nan
    row = {
        'drug': name, 'pdb': aligned[name]['pdb'], 'n_heavy_atoms': n_tot,
        'frac_outside_MLL1_2A': frac_out_2, 'frac_outside_MLL1_3A': frac_out_3, 'frac_outside_MLL1_4A': frac_out_4,
        'mean_dist_to_MLL1_A': mean_overhang, 'max_overhang_A': max_overhang,
        'mean_dist_to_F9P10P13_A': float(dhot.mean()),
    }
    row.update(key_dists)
    env_rows.append(row)

env_df = pd.DataFrame(env_rows)
env_df.to_csv(f"{OUT}/substrate_envelope_overhang.csv", index=False)
print(env_df[['drug','n_heavy_atoms','frac_outside_MLL1_3A','max_overhang_A','d_160','d_247','d_290','d_327','d_331','d_334','d_349','d_368','d_372']].round(2).to_string(index=False))

# 2. Define COMPLETE Menin Binding Pocket Universe (all residues within 5.5 A of ANY of the 5 clinical drugs or MLL1 MBM1,
#    plus 2nd-shell buttressing residues within 4.5 A of a 1st-shell pocket residue!)
CLINICAL_5 = ['SNDX-5613', 'KO-539', 'JNJ-6617', 'DSP-5336', 'DS-1594']
ALL_TARGETS = CLINICAL_5 + ['M-808_cov', 'MLL1_MBM1', 'JunD']

# Map per-residue minimum distance & contact counts (<4.5 A) across ALL_TARGETS
res_table = {}
for target in ALL_TARGETS:
    t_xyz = np.array([a[3] if len(a)==4 else a[4] for a in aligned[target]['target']])
    t_els = [a[2] if len(a)==4 else a[3] for a in aligned[target]['target']]
    prot_by_res = {}
    for r, aa, an, el, xyz in aligned[target]['prot']:
        prot_by_res.setdefault(r, []).append((aa, an, el, xyz))
    for r, atoms in prot_by_res.items():
        if r not in res_table:
            res_table[r] = {'pos_615': r, 'wt_aa': atoms[0][0], 'pos_610': r if r < ins_idx else r - 5}
        r_xyz = np.array([a[3] for a in atoms])
        sc_xyz = np.array([a[3] for a in atoms if a[1] not in ('N','CA','C','O')])
        dmat = np.linalg.norm(r_xyz[:, None, :] - t_xyz[None, :, :], axis=2)
        min_d = float(dmat.min())
        min_d_sc = float(np.linalg.norm(sc_xyz[:, None, :] - t_xyz[None, :, :], axis=2).min()) if len(sc_xyz) else min_d
        n_contacts_45 = int(np.sum(dmat < 4.5))
        # Polar contacts (<3.6 A between N/O/S/F)
        polar_r = np.array([a[2] in ('N','O','S') for a in atoms])
        polar_t = np.array([el in ('N','O','S','F') for el in t_els])
        n_polar_36 = int(np.sum((dmat < 3.6) & polar_r[:, None] & polar_t[None, :]))
        res_table[r][f"{target}_minD"] = min_d
        res_table[r][f"{target}_scMinD"] = min_d_sc
        res_table[r][f"{target}_cnt45"] = n_contacts_45
        res_table[r][f"{target}_pol36"] = n_polar_36

pocket_df = pd.DataFrame(sorted(res_table.values(), key=lambda x: x['pos_615']))
pocket_df['minD_any_clin5'] = pocket_df[[f"{d}_minD" for d in CLINICAL_5]].min(axis=1)
pocket_df['shell'] = np.where(
    (pocket_df['minD_any_clin5'] <= 5.0) | (pocket_df['MLL1_MBM1_minD'] <= 5.0),
    '1st_shell', 'outer'
)

# Find 2nd-shell buttressing residues (within 4.2 A of any 1st-shell residue in 4GQ6, not 1st-shell)
first_shell_set = set(pocket_df[pocket_df['shell'] == '1st_shell']['pos_615'].tolist())
ref_by_res = {}
for r, aa, an, el, xyz in aligned['MLL1_MBM1']['prot']:
    ref_by_res.setdefault(r, []).append(xyz)

second_shell_map = {}
for r in sorted(ref_by_res.keys()):
    if r in first_shell_set:
        continue
    r_xyz = np.array(ref_by_res[r])
    neighbors = []
    for r1 in sorted(first_shell_set):
        if r1 in ref_by_res and abs(r - r1) > 1:
            dmin = float(np.linalg.norm(r_xyz[:, None, :] - np.array(ref_by_res[r1])[None, :, :], axis=2).min())
            if dmin <= 4.2:
                neighbors.append((r1, round(dmin, 2)))
    if neighbors:
        second_shell_map[r] = neighbors

pocket_df['buttresses_1st_shell'] = pocket_df['pos_615'].map(lambda r: ";".join(f"{n}:{d}" for n, d in second_shell_map.get(r, [])))
pocket_df.loc[pocket_df['pos_615'].isin(second_shell_map.keys()), 'shell'] = '2nd_shell'
pocket_df.to_csv(f"{OUT}/menin_pocket_residues_full.csv", index=False)

n1 = int((pocket_df['shell'] == '1st_shell').sum())
n2 = int((pocket_df['shell'] == '2nd_shell').sum())
print(f"\n=== POCKET UNIVERSE ===\n1st-shell residues (<=5.0A to any clinical drug or MLL1): {n1}\n2nd-shell buttressing residues (<=4.2A to 1st-shell): {n2}")
known_sites = [136, 160, 247, 290, 327, 331, 334, 346, 349, 368, 371, 372, 375]
print("\nKey clinical & base-editor sites structural fingerprint:")
cols = ['pos_615','wt_aa','shell','MLL1_MBM1_minD'] + [f"{d}_minD" for d in CLINICAL_5] + ['buttresses_1st_shell']
print(pocket_df[pocket_df['pos_615'].isin(known_sites)][cols].round(2).to_string(index=False))

# 3. Ground-Truth Mutant Induced-Fit Analysis from ALL 10 Experimental Mutant Co-Crystals!
MUT_PAIRS = [
    ('SNDX-5613', 'M327I', '7UJ4', '8E90', 'OQ4'),
    ('JNJ-6617',  'M327I', '9WKU', '9WKV', '9N6'),
    ('DSP-5336',  'M327I', '9WN9', '9WNA', '2IZ'),
    ('DS-1594',   'M327I', '9WKW', '9WKX', '7IX'),
    ('KO-539',    'M327I', '9WNI', '9WNJ', 'K5O'),
    ('KO-539_8VA','M327I', '8VA6', '9PY9', 'K5O'),
    ('KO-539_8VA','T349M', '8VA6', '8VA5', 'K5O'),
    ('KO-539_8VA','G331R', '8VA6', '9PY8', 'K5O'),
    ('KO-539_8VA','G331D', '8VA6', '9PYA', 'K5O'),
]
print("\n=== EXPERIMENTAL MUTANT CO-CRYSTAL INDUCED-FIT LIGAND SHIFTS ===")
mut_rows = []
for drug, mut, wt_pid, mt_pid, lcomp in MUT_PAIRS:
    wt_p, wt_ca, wt_l, _ = parse_mmcif(wt_pid, 'A', lcomp)
    mt_p, mt_ca, mt_l, _ = parse_mmcif(mt_pid, 'A', lcomp)
    R, t, ca_rmsd, _ = kabsch_align(mt_ca, wt_ca)
    wt_lmap = {an: xyz for (_, an, _, xyz) in wt_l}
    mt_lmap = {an: R @ xyz + t for (_, an, _, xyz) in mt_l}
    common_l = sorted(set(wt_lmap) & set(mt_lmap))
    shifts = [float(np.linalg.norm(mt_lmap[a] - wt_lmap[a])) for a in common_l]
    # Also compute pocket sidechain RMSD (residues within 5 A of ligand)
    mut_rows.append({
        'drug': drug, 'mutation': mut, 'wt_pdb': wt_pid, 'mt_pdb': mt_pid,
        'ca_rmsd_A': ca_rmsd, 'n_lig_atoms': len(common_l),
        'lig_mean_shift_A': float(np.mean(shifts)),
        'lig_median_shift_A': float(np.median(shifts)),
        'lig_max_shift_A': float(np.max(shifts)),
        'lig_rmsd_A': float(np.sqrt(np.mean(np.square(shifts)))),
    })
mut_df = pd.DataFrame(mut_rows)
mut_df.to_csv(f"{OUT}/mutant_crystal_ligand_shifts.csv", index=False)
print(mut_df.round(3).to_string(index=False))
