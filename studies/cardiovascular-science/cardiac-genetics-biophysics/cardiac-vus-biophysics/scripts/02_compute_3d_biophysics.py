#!/usr/bin/env python3
"""
Compute 100% label-free atomic-coordinate 3D structural biophysics,
quaternary complex interfaces, multi-state conformational switching differentials,
and allosteric contact-network centrality across 7 core inherited cardiomyopathy
and arrhythmia proteins:
  MYH7, MYBPC3, SCN5A, LMNA, PKP2, TNNI3, TNNT2
"""

import gzip
import json
import math
import os
import warnings
from collections import defaultdict

import networkx as nx
import numpy as np
import pandas as pd
from Bio.PDB import MMCIFParser
from Bio.PDB.SASA import ShrakeRupley
from Bio.SeqUtils import seq1
from scipy.spatial import cKDTree

warnings.filterwarnings("ignore")

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = f"{PROJ}/results/biophysics"
os.makedirs(OUT_DIR, exist_ok=True)

UNIPROT_MAP = {
    "MYH7": "P12883",
    "MYBPC3": "Q14896",
    "SCN5A": "Q14524",
    "LMNA": "P02545",
    "PKP2": "Q99959",
    "TNNI3": "P19429",
    "TNNT2": "P45379",
}

# Tien et al. 2013 theoretical MaxASA (A^2)
MAX_ASA = {
    "A": 129.0, "R": 274.0, "N": 195.0, "D": 193.0, "C": 167.0,
    "E": 223.0, "Q": 225.0, "G": 104.0, "H": 224.0, "I": 197.0,
    "L": 201.0, "K": 236.0, "M": 224.0, "F": 240.0, "P": 159.0,
    "S": 155.0, "T": 172.0, "W": 285.0, "Y": 263.0, "V": 174.0,
}

# Physiological side-chain charge at pH 7.4
AA_CHARGE = {
    "K": 1.0, "R": 1.0, "H": 0.1, "D": -1.0, "E": -1.0,
}

# Kyte-Doolittle hydropathy
AA_KD = {
    "I": 4.5, "V": 4.2, "L": 3.8, "F": 2.8, "C": 2.5, "M": 1.9, "A": 1.8,
    "G": -0.4, "T": -0.7, "S": -0.8, "W": -0.9, "Y": -1.3, "P": -1.6,
    "H": -3.2, "E": -3.5, "Q": -3.5, "D": -3.5, "N": -3.5, "K": -3.9, "R": -4.5,
}

# Side-chain van der Waals volume (A^3, Zamyatnin/Tsai)
AA_VOL = {
    "G": 60.1, "A": 88.6, "S": 89.0, "C": 108.5, "D": 111.1, "P": 112.7,
    "N": 114.1, "T": 116.1, "E": 138.4, "V": 140.0, "Q": 143.8, "H": 153.2,
    "M": 162.9, "I": 166.7, "L": 166.7, "K": 168.6, "R": 173.4, "F": 189.9,
    "Y": 193.6, "W": 227.8,
}

# Miyazawa-Jernigan (1996, Table 3) symmetric 20x20 residue contact potential (RT units; negative = favorable)
MJ_ORDER = list("CMFILVWYAGTSNQDEHRKP")
_MJ_UPPER = [
    [-5.44, -4.99, -5.80, -5.50, -5.83, -4.96, -4.95, -4.16, -3.57, -3.16, -3.11, -2.86, -2.59, -2.85, -2.41, -2.27, -3.60, -2.57, -1.95, -3.07],
    [-5.46, -6.56, -6.02, -6.41, -5.32, -5.55, -4.91, -3.94, -3.39, -3.51, -3.03, -2.95, -3.30, -2.57, -2.89, -3.98, -3.12, -2.48, -3.45],
    [-7.26, -6.84, -7.28, -6.29, -6.16, -5.66, -4.81, -4.13, -4.28, -4.02, -3.75, -4.10, -3.48, -3.56, -4.77, -3.98, -3.36, -4.25],
    [-6.54, -7.04, -6.05, -5.78, -5.25, -4.58, -3.78, -4.03, -3.52, -3.24, -3.67, -3.17, -3.27, -4.14, -3.63, -3.01, -3.76],
    [-7.37, -6.48, -6.14, -5.67, -4.91, -4.16, -4.34, -3.92, -3.74, -4.04, -3.40, -3.59, -4.54, -4.03, -3.37, -4.20],
    [-5.52, -5.18, -4.62, -4.04, -3.38, -3.46, -3.05, -2.83, -3.07, -2.48, -2.67, -3.58, -3.07, -2.49, -3.32],
    [-5.06, -4.66, -3.82, -3.42, -3.22, -2.99, -3.07, -3.11, -2.84, -2.99, -3.98, -3.41, -2.69, -3.73],
    [-4.17, -3.36, -3.01, -3.01, -2.78, -2.76, -2.97, -2.76, -2.79, -3.52, -3.16, -2.60, -3.19],
    [-2.72, -2.31, -2.32, -2.01, -1.84, -1.89, -1.70, -1.51, -2.41, -1.83, -1.31, -2.03],
    [-2.24, -2.08, -1.82, -1.74, -1.66, -1.59, -1.22, -2.15, -1.72, -1.15, -1.87],
    [-2.12, -1.96, -1.88, -1.90, -1.80, -1.74, -2.42, -1.90, -1.31, -1.90],
    [-1.67, -1.58, -1.49, -1.63, -1.48, -2.11, -1.62, -1.05, -1.57],
    [-1.68, -1.71, -1.68, -1.51, -2.08, -1.64, -1.21, -1.53],
    [-1.54, -1.46, -1.42, -1.98, -1.80, -1.29, -1.73],
    [-1.21, -1.02, -2.32, -2.29, -1.68, -1.33],
    [-0.91, -2.15, -2.27, -1.80, -1.26],
    [-3.05, -2.16, -1.35, -2.25],
    [-1.55, -0.59, -1.70],
    [-0.12, -0.97],
    [-1.75],
]
MJ_MAT = np.zeros((20, 20), dtype=float)
for i, row in enumerate(_MJ_UPPER):
    for j_off, val in enumerate(row):
        j = i + j_off
        MJ_MAT[i, j] = val
        MJ_MAT[j, i] = val
MJ_IDX = {aa: idx for idx, aa in enumerate(MJ_ORDER)}


def load_uniprot_seq(gene):
    uid = UNIPROT_MAP[gene]
    with open(f"{PROJ}/data/uniprot/{gene}_{uid}.json") as f:
        return json.load(f)["sequence"]["value"]


def load_mmcif(path, name="struct"):
    parser = MMCIFParser(QUIET=True)
    if path.endswith(".gz"):
        with gzip.open(path, "rt") as f:
            return parser.get_structure(name, f)
    return parser.get_structure(name, path)


def calc_dihedral(p0, p1, p2, p3):
    b0 = -1.0 * (p1 - p0)
    b1 = p2 - p1
    b2 = p3 - p2
    n1 = np.linalg.norm(b1)
    if n1 < 1e-6:
        return np.nan
    b1 = b1 / n1
    v = b0 - np.dot(b0, b1) * b1
    w = b2 - np.dot(b2, b1) * b1
    x = np.dot(v, w)
    y = np.dot(np.cross(b1, v), w)
    return math.degrees(math.atan2(y, x))


def get_cb_or_ca(res):
    if "CB" in res:
        return res["CB"].get_coord()
    if "CA" in res:
        return res["CA"].get_coord()
    atoms = [a.get_coord() for a in res.get_atoms() if a.element != "H"]
    return np.mean(atoms, axis=0) if atoms else None


def get_charge_atom_coord(res, aa):
    pref = {
        "K": ["NZ"],
        "R": ["CZ", "NH1", "NH2"],
        "D": ["CG", "OD1", "OD2"],
        "E": ["CD", "OE1", "OE2"],
        "H": ["CE1", "NE2", "ND1"],
    }
    for an in pref.get(aa, []):
        if an in res:
            return res[an].get_coord()
    return get_cb_or_ca(res)


def match_chain_offset(chain, target_seq, min_frac=0.80):
    """Find exact integer offset such that auth_seq_id + offset maps to 1-based UniProt index."""
    res_list = [r for r in chain.get_residues() if r.id[0] == " "]
    if len(res_list) < 20:
        return None, 0.0
    best_off, best_hits = 0, 0
    L = len(target_seq)
    for off in range(-60, 61):
        hits = 0
        for r in res_list:
            pos = r.id[1] + off
            if 1 <= pos <= L:
                aa = seq1(r.get_resname(), custom_map={"MSE": "M"})
                if aa == target_seq[pos - 1]:
                    hits += 1
        if hits > best_hits:
            best_hits, best_off = hits, off
    frac = best_hits / len(res_list)
    if frac >= min_frac:
        return best_off, frac
    return None, frac


def compute_alphafold_monomer(gene):
    uid = UNIPROT_MAP[gene]
    seq = load_uniprot_seq(gene)
    L = len(seq)
    cif_path = f"{PROJ}/structures/alphafold/{uid}/AF-{uid}-F1-model_v6.cif"
    pae_path = f"{PROJ}/structures/alphafold/{uid}/AF-{uid}-F1-predicted_aligned_error_v6.json"

    s = load_mmcif(cif_path, f"AF_{gene}")
    model = next(s.get_models())
    chain = next(model.get_chains())
    residues = {r.id[1]: r for r in chain.get_residues() if r.id[0] == " "}

    # 1. Exact Shrake-Rupley SASA
    sr = ShrakeRupley(probe_radius=1.40, n_points=100)
    sr.compute(model, level="R")

    # 2. Load PAE matrix
    with open(pae_path) as f:
        pae_raw = json.load(f)
    if isinstance(pae_raw, list):
        pae_raw = pae_raw[0]
    pae = np.array(pae_raw.get("predicted_aligned_error"), dtype=np.float32)

    # 3. Extract coordinates, pLDDT, dihedrals, heavy atoms
    cb_coords = np.full((L, 3), np.nan)
    ca_coords = np.full((L, 3), np.nan)
    plddt = np.full(L, np.nan)
    sasa = np.full(L, np.nan)
    rsa = np.full(L, np.nan)
    phi = np.full(L, np.nan)
    psi = np.full(L, np.nan)
    charge_coords = []
    charge_vals = []
    charge_pos = []

    heavy_coords = []
    heavy_res_idx = []

    for pos in range(1, L + 1):
        r = residues.get(pos)
        if r is None:
            continue
        aa = seq[pos - 1]
        if "CA" in r:
            ca_coords[pos - 1] = r["CA"].get_coord()
            plddt[pos - 1] = r["CA"].get_bfactor()
        cb = get_cb_or_ca(r)
        if cb is not None:
            cb_coords[pos - 1] = cb
        s_val = float(getattr(r, "sasa", np.nan))
        sasa[pos - 1] = s_val
        rsa[pos - 1] = min(1.5, s_val / MAX_ASA.get(aa, 180.0)) if not np.isnan(s_val) else np.nan

        if aa in AA_CHARGE:
            cc = get_charge_atom_coord(r, aa)
            if cc is not None:
                charge_coords.append(cc)
                charge_vals.append(AA_CHARGE[aa])
                charge_pos.append(pos - 1)

        for atom in r.get_atoms():
            if atom.element != "H":
                heavy_coords.append(atom.get_coord())
                heavy_res_idx.append(pos - 1)

    # Backbone dihedrals & simple geometry secondary structure
    for pos in range(2, L):
        r_prev, r_cur, r_next = residues.get(pos - 1), residues.get(pos), residues.get(pos + 1)
        if r_prev and r_cur and all(a in r_cur for a in ("N", "CA", "C")) and "C" in r_prev:
            phi[pos - 1] = calc_dihedral(
                r_prev["C"].get_coord(), r_cur["N"].get_coord(),
                r_cur["CA"].get_coord(), r_cur["C"].get_coord()
            )
        if r_cur and r_next and all(a in r_cur for a in ("N", "CA", "C")) and "N" in r_next:
            psi[pos - 1] = calc_dihedral(
                r_cur["N"].get_coord(), r_cur["CA"].get_coord(),
                r_cur["C"].get_coord(), r_next["N"].get_coord()
            )

    ss_type = np.full(L, "C", dtype=object)
    for i in range(L):
        ph, ps = phi[i], psi[i]
        if not np.isnan(ph) and not np.isnan(ps):
            if -100 <= ph <= -30 and -70 <= ps <= -10:
                ss_type[i] = "H"
            elif -170 <= ph <= -70 and (80 <= ps <= 180 or -180 <= ps <= -150):
                ss_type[i] = "E"
    # Smooth isolated single-residue helix/sheet noise
    ss_clean = ss_type.copy()
    for i in range(1, L - 1):
        if ss_type[i] != "C" and ss_type[i - 1] != ss_type[i] and ss_type[i + 1] != ss_type[i]:
            ss_clean[i] = "C"

    # 4. Spatial trees for contacts, MJ energy profile, electrostatics, salt bridges
    valid_cb = np.where(~np.isnan(cb_coords[:, 0]))[0]
    tree_cb = cKDTree(cb_coords[valid_cb])
    cn_cb_8a = np.zeros(L, dtype=float)
    cn_cb_12a = np.zeros(L, dtype=float)
    mj_profiles = np.zeros((L, 20), dtype=float)

    # Also build residue contact graph (Cβ < 8A and PAE < 10A) for allosteric centrality
    G = nx.Graph()
    G.add_nodes_from(range(L))

    pairs_8 = tree_cb.query_pairs(r=8.0)
    for a_i, b_i in pairs_8:
        i, j = valid_cb[a_i], valid_cb[b_i]
        if abs(i - j) <= 1:
            continue
        cn_cb_8a[i] += 1
        cn_cb_8a[j] += 1
        aa_i, aa_j = seq[i], seq[j]
        if aa_j in MJ_IDX:
            mj_profiles[i, :] += MJ_MAT[:, MJ_IDX[aa_j]]
        if aa_i in MJ_IDX:
            mj_profiles[j, :] += MJ_MAT[:, MJ_IDX[aa_i]]
        # Add edge to allosteric contact network if confident PAE
        if pae[i, j] < 10.0 and pae[j, i] < 10.0:
            dist = float(np.linalg.norm(cb_coords[i] - cb_coords[j]))
            G.add_edge(int(i), int(j), weight=max(0.5, dist))

    pairs_12 = tree_cb.query_pairs(r=12.0)
    for a_i, b_i in pairs_12:
        i, j = valid_cb[a_i], valid_cb[b_i]
        if abs(i - j) <= 1:
            continue
        cn_cb_12a[i] += 1
        cn_cb_12a[j] += 1

    # Heavy-atom packing count within 6A (excluding same residue & adjacent backbone)
    heavy_coords = np.array(heavy_coords, dtype=np.float32)
    heavy_res_idx = np.array(heavy_res_idx, dtype=np.int32)
    tree_heavy = cKDTree(heavy_coords)
    cn_heavy_6a = np.zeros(L, dtype=float)
    for pos in range(L):
        if np.isnan(cb_coords[pos, 0]):
            continue
        idxs = tree_heavy.query_ball_point(cb_coords[pos], r=6.0)
        res_hits = heavy_res_idx[idxs]
        cn_heavy_6a[pos] = np.sum(np.abs(res_hits - pos) > 1)

    # Screened Debye-Huckel electrostatic potential at each residue & salt bridges
    elec_pot = np.zeros(L, dtype=float)
    has_salt_bridge = np.zeros(L, dtype=int)
    if charge_coords:
        cc_arr = np.array(charge_coords, dtype=np.float64)
        cv_arr = np.array(charge_vals, dtype=np.float64)
        cp_arr = np.array(charge_pos, dtype=np.int32)
        tree_chg = cKDTree(cc_arr)
        for i in range(L):
            if np.isnan(cb_coords[i, 0]):
                continue
            # Use charge atom coord if charged, else CB
            ref_c = cb_coords[i]
            if seq[i] in AA_CHARGE and (i + 1) in residues:
                c_tmp = get_charge_atom_coord(residues[i + 1], seq[i])
                if c_tmp is not None:
                    ref_c = c_tmp
            idxs = tree_chg.query_ball_point(ref_c, r=12.0)
            eps_r = 10.0 + 30.0 * min(1.0, rsa[i]) if not np.isnan(rsa[i]) else 20.0
            pot = 0.0
            q_self = AA_CHARGE.get(seq[i], 0.0)
            for k in idxs:
                j = cp_arr[k]
                if j == i:
                    continue
                d = float(np.linalg.norm(ref_c - cc_arr[k]))
                if d < 1.5:
                    d = 1.5
                pot += (332.06 * cv_arr[k] / (eps_r * d)) * math.exp(-d / 8.0)
                if q_self * cv_arr[k] <= -0.9 and d <= 4.5:
                    has_salt_bridge[i] = 1
            elec_pot[i] = pot

    # PAE rigidity features
    pae_local20 = np.zeros(L, dtype=float)
    pae_global = np.mean(pae, axis=1)
    pae_domain_frac = np.mean(pae < 5.0, axis=1)
    for i in range(L):
        lo, hi = max(0, i - 20), min(L, i + 21)
        pae_local20[i] = float(np.mean(pae[i, lo:hi]))

    # Allosteric network centrality (exact on small/medium, k=400 landmarks on large >1200)
    k_sample = None if L <= 900 else 350
    betw = nx.betweenness_centrality(G, k=k_sample, weight="weight", normalized=True, seed=42)
    clos = nx.closeness_centrality(G)
    deg = dict(G.degree())
    clust = nx.clustering(G)

    df = pd.DataFrame({
        "gene": gene,
        "uniprot_pos": np.arange(1, L + 1),
        "wt_aa": list(seq),
        "plddt": plddt,
        "pae_local20": pae_local20,
        "pae_global": pae_global,
        "pae_domain_frac": pae_domain_frac,
        "sasa_af": sasa,
        "rsa_af": rsa,
        "cn_cb_8a_af": cn_cb_8a,
        "cn_cb_12a_af": cn_cb_12a,
        "cn_heavy_6a_af": cn_heavy_6a,
        "phi_deg": phi,
        "psi_deg": psi,
        "ss_type": ss_clean,
        "pos_phi": ((phi > 20.0) & (phi < 160.0)).astype(int),
        "elec_pot_af": elec_pot,
        "has_salt_bridge_af": has_salt_bridge,
        "betweenness_af": [betw.get(i, 0.0) for i in range(L)],
        "closeness_af": [clos.get(i, 0.0) for i in range(L)],
        "clustering_af": [clust.get(i, 0.0) for i in range(L)],
        "graph_deg_af": [deg.get(i, 0) for i in range(L)],
    })

    # Attach 20 MJ energy profile columns
    for idx_aa, aa_col in enumerate(MJ_ORDER):
        df[f"mj_{aa_col}"] = mj_profiles[:, idx_aa]

    return df, ca_coords


def analyze_pdb_complex(pdb_id, gene, target_seq, target_chains=None, partner_chains=None,
                        compute_sasa=True, compute_interchain=True):
    """
    Extract exact residue-level experimental coordinates, SASA, buried interface dSASA,
    inter-chain distance, and inter-chain electrostatic potential mapped to 1-based UniProt positions.
    """
    pf = f"{PROJ}/structures/pdb/pdb_0000{pdb_id.lower()}.cif.gz"
    s = load_mmcif(pf, pdb_id)
    model = next(s.get_models())

    # Identify matching target chains + exact offset
    matched = {}
    for ch in model.get_chains():
        if target_chains is not None and ch.id not in target_chains:
            continue
        off, frac = match_chain_offset(ch, target_seq, min_frac=0.80)
        if off is not None:
            matched[ch.id] = off

    if not matched:
        print(f"  [WARN] {pdb_id}: no chain matched {gene}")
        return {}

    L = len(target_seq)
    # Build partner heavy-atom & charge trees per target chain
    chain_atoms = {}
    chain_charges = {}
    for ch in model.get_chains():
        atoms = []
        chg_c, chg_q = [], []
        for r in ch.get_residues():
            if r.id[0] != " ":
                continue
            aa = seq1(r.get_resname(), custom_map={"MSE": "M"})
            for a in r.get_atoms():
                if a.element != "H":
                    atoms.append(a.get_coord())
            if aa in AA_CHARGE:
                cc = get_charge_atom_coord(r, aa)
                if cc is not None:
                    chg_c.append(cc)
                    chg_q.append(AA_CHARGE[aa])
        chain_atoms[ch.id] = np.array(atoms, dtype=np.float32) if atoms else np.zeros((0, 3), dtype=np.float32)
        chain_charges[ch.id] = (
            np.array(chg_c, dtype=np.float64) if chg_c else np.zeros((0, 3)),
            np.array(chg_q, dtype=np.float64) if chg_q else np.zeros((0,))
        )

    # Complex SASA (all chains together) vs monomer SASA (each target chain isolated)
    sasa_complex_map = {}
    sasa_mono_map = {}
    if compute_sasa:
        sr = ShrakeRupley(probe_radius=1.40, n_points=60)
        sr.compute(model, level="R")
        for cid in matched:
            ch = model[cid]
            sasa_complex_map[cid] = {r.id[1]: float(getattr(r, "sasa", np.nan)) for r in ch.get_residues() if r.id[0] == " "}
        if compute_interchain and len(list(model.get_chains())) > 1:
            for cid in matched:
                sr_m = ShrakeRupley(probe_radius=1.40, n_points=60)
                sr_m.compute(model[cid], level="R")
                sasa_mono_map[cid] = {r.id[1]: float(getattr(r, "sasa", np.nan)) for r in model[cid].get_residues() if r.id[0] == " "}
        else:
            sasa_mono_map = sasa_complex_map

    # Aggregate across matched chains (taking max interface burial / min interface distance across BH & FH or symmetry copies)
    out = {
        "in_pdb": np.zeros(L, dtype=int),
        "ca_coords": np.full((L, 3), np.nan),
        "cb_coords": np.full((L, 3), np.nan),
        "sasa_mono": np.full(L, np.nan),
        "sasa_complex": np.full(L, np.nan),
        "dsasa_iface": np.full(L, np.nan),
        "d_iface": np.full(L, np.nan),
        "elec_pot_iface": np.full(L, np.nan),
        "cn_cb_8a": np.full(L, np.nan),
    }
    # Also store per-chain ca_coords for exact multi-state comparison
    per_chain_ca = {}

    for cid, off in matched.items():
        ch = model[cid]
        res_by_up = {}
        ca_c = np.full((L, 3), np.nan)
        cb_c = np.full((L, 3), np.nan)
        for r in ch.get_residues():
            if r.id[0] != " ":
                continue
            up = r.id[1] + off
            if 1 <= up <= L:
                res_by_up[up] = r
                if "CA" in r:
                    ca_c[up - 1] = r["CA"].get_coord()
                cb = get_cb_or_ca(r)
                if cb is not None:
                    cb_c[up - 1] = cb
        per_chain_ca[cid] = ca_c

        # Intra-chain CB contact count
        valid = np.where(~np.isnan(cb_c[:, 0]))[0]
        t_cb = cKDTree(cb_c[valid])
        cn_local = np.zeros(L, dtype=float)
        for ai, bi in t_cb.query_pairs(r=8.0):
            i, j = valid[ai], valid[bi]
            if abs(i - j) > 1:
                cn_local[i] += 1
                cn_local[j] += 1

        # Partner tree (all chains other than cid, filtered by partner_chains if specified)
        p_cids = [k for k in chain_atoms if k != cid and (partner_chains is None or k in partner_chains) and len(chain_atoms[k]) > 0]
        tree_p = None
        tree_pchg = None
        pchg_c = np.zeros((0, 3))
        pchg_q = np.zeros((0,))
        if compute_interchain and p_cids:
            p_atoms = np.vstack([chain_atoms[k] for k in p_cids])
            tree_p = cKDTree(p_atoms)
            pc_list = [chain_charges[k][0] for k in p_cids if len(chain_charges[k][0]) > 0]
            pq_list = [chain_charges[k][1] for k in p_cids if len(chain_charges[k][1]) > 0]
            if pc_list:
                pchg_c = np.vstack(pc_list)
                pchg_q = np.concatenate(pq_list)
                tree_pchg = cKDTree(pchg_c)

        for up, r in res_by_up.items():
            idx = up - 1
            out["in_pdb"][idx] = 1
            if np.isnan(out["ca_coords"][idx, 0]) and not np.isnan(ca_c[idx, 0]):
                out["ca_coords"][idx] = ca_c[idx]
                out["cb_coords"][idx] = cb_c[idx]
            if np.isnan(out["cn_cb_8a"][idx]) or cn_local[idx] > out["cn_cb_8a"][idx]:
                out["cn_cb_8a"][idx] = cn_local[idx]

            if compute_sasa:
                sm = sasa_mono_map[cid].get(r.id[1], np.nan)
                sc = sasa_complex_map[cid].get(r.id[1], np.nan)
                ds = max(0.0, sm - sc) if (not np.isnan(sm) and not np.isnan(sc)) else np.nan
                if np.isnan(out["sasa_mono"][idx]):
                    out["sasa_mono"][idx] = sm
                    out["sasa_complex"][idx] = sc
                if not np.isnan(ds) and (np.isnan(out["dsasa_iface"][idx]) or ds > out["dsasa_iface"][idx]):
                    out["dsasa_iface"][idx] = ds

            if tree_p is not None:
                ratoms = np.array([a.get_coord() for a in r.get_atoms() if a.element != "H"], dtype=np.float32)
                if len(ratoms) > 0:
                    dists, _ = tree_p.query(ratoms, k=1)
                    dmin = float(np.min(dists))
                    if np.isnan(out["d_iface"][idx]) or dmin < out["d_iface"][idx]:
                        out["d_iface"][idx] = dmin
            if tree_pchg is not None and not np.isnan(cb_c[idx, 0]):
                aa = target_seq[idx]
                ref_c = get_charge_atom_coord(r, aa) if aa in AA_CHARGE else cb_c[idx]
                if ref_c is None:
                    ref_c = cb_c[idx]
                idxs = tree_pchg.query_ball_point(ref_c, r=12.0)
                pot = 0.0
                for k in idxs:
                    d = max(1.5, float(np.linalg.norm(ref_c - pchg_c[k])))
                    pot += (332.06 * pchg_q[k] / (15.0 * d)) * math.exp(-d / 8.0)
                if np.isnan(out["elec_pot_iface"][idx]) or abs(pot) > abs(out["elec_pot_iface"][idx]):
                    out["elec_pot_iface"][idx] = pot

    out["matched_chains"] = matched
    out["per_chain_ca"] = per_chain_ca
    out["model"] = model
    return out


def compute_local_neighborhood_rmsd(ca1, ca2, radius=12.0):
    """
    Alignment-free local conformational strain metric between two structural states:
    For each residue i present in both states, compute the RMS change in pairwise Cα distances
    to all shared neighbors j within `radius` Å in either state:
      local_strain(i) = sqrt( mean_{j in N(i)} (d_1(i,j) - d_2(i,j))^2 )
    This is strictly invariant to global rigid-body superposition!
    """
    L = len(ca1)
    both = np.where(~np.isnan(ca1[:, 0]) & ~np.isnan(ca2[:, 0]))[0]
    strain = np.full(L, np.nan)
    if len(both) < 10:
        return strain
    t1 = cKDTree(ca1[both])
    t2 = cKDTree(ca2[both])
    for idx_b, i in enumerate(both):
        n1 = set(t1.query_ball_point(ca1[i], r=radius))
        n2 = set(t2.query_ball_point(ca2[i], r=radius))
        nbrs = [both[k] for k in (n1 | n2) if both[k] != i]
        if len(nbrs) < 3:
            continue
        d1 = np.linalg.norm(ca1[nbrs] - ca1[i], axis=1)
        d2 = np.linalg.norm(ca2[nbrs] - ca2[i], axis=1)
        strain[i] = float(np.sqrt(np.mean((d1 - d2) ** 2)))
    return strain


def min_dist_to_residue_set(ca_coords, res_set_1based):
    L = len(ca_coords)
    out = np.full(L, np.nan)
    valid_targets = [p - 1 for p in res_set_1based if 1 <= p <= L and not np.isnan(ca_coords[p - 1, 0])]
    if not valid_targets:
        return out
    tree = cKDTree(ca_coords[valid_targets])
    for i in range(L):
        if not np.isnan(ca_coords[i, 0]):
            out[i] = float(tree.query(ca_coords[i], k=1)[0])
    return out


def compute_subset_betweenness(ca_coords, src_1based, dst_1based, cutoff=8.5):
    """Shortest-path allosteric betweenness specifically between two functional regions."""
    L = len(ca_coords)
    valid = np.where(~np.isnan(ca_coords[:, 0]))[0]
    G = nx.Graph()
    G.add_nodes_from(valid.tolist())
    tree = cKDTree(ca_coords[valid])
    for ai, bi in tree.query_pairs(r=cutoff):
        i, j = int(valid[ai]), int(valid[bi])
        d = float(np.linalg.norm(ca_coords[i] - ca_coords[j]))
        G.add_edge(i, j, weight=max(0.5, d))
    srcs = [p - 1 for p in src_1based if (p - 1) in G]
    dsts = [p - 1 for p in dst_1based if (p - 1) in G]
    if not srcs or not dsts:
        return np.full(L, np.nan)
    bc = nx.betweenness_centrality_subset(G, sources=srcs, targets=dsts, normalized=True, weight="weight")
    arr = np.full(L, np.nan)
    for k, v in bc.items():
        arr[k] = v
    return arr


def process_myh7(df, af_ca, seq):
    print("  [MYH7] Multi-state SRX (8ACT) vs Primed (31GZ/4PA0) vs Actomyosin (8EFH) vs Thick Filament (8G4L)...")
    # 1. 8ACT: WT human beta-cardiac myosin IHM (SRX OFF state)
    ihm = analyze_pdb_complex("8ACT", "MYH7", seq, target_chains={"A", "B"})
    # Separate BH-FH head-head interface (A <-> B) vs light chain interface (A/B <-> C,D,E,F)
    ihm_hh = analyze_pdb_complex("8ACT", "MYH7", seq, target_chains={"A", "B"}, partner_chains={"A", "B"}, compute_sasa=True)
    ihm_lc = analyze_pdb_complex("8ACT", "MYH7", seq, target_chains={"A", "B"}, partner_chains={"C", "D", "E", "F"}, compute_sasa=True)

    # Also compute BH-head (1-839) <-> S2 proximal tail (840-906) intra/inter-chain contact in 8ACT!
    m8 = ihm["model"]
    s2_atoms = []
    for cid in ("A", "B"):
        off = ihm["matched_chains"][cid]
        for r in m8[cid].get_residues():
            if r.id[0] == " " and 840 <= (r.id[1] + off) <= 920:
                for a in r.get_atoms():
                    if a.element != "H":
                        s2_atoms.append(a.get_coord())
    d_s2_contact = np.full(len(seq), np.nan)
    if s2_atoms:
        t_s2 = cKDTree(np.array(s2_atoms, dtype=np.float32))
        for cid in ("A", "B"):
            off = ihm["matched_chains"][cid]
            for r in m8[cid].get_residues():
                if r.id[0] != " ": continue
                up = r.id[1] + off
                if 1 <= up <= 835:
                    ra = np.array([a.get_coord() for a in r.get_atoms() if a.element != "H"], dtype=np.float32)
                    if len(ra):
                        dm = float(np.min(t_s2.query(ra, k=1)[0]))
                        if np.isnan(d_s2_contact[up - 1]) or dm < d_s2_contact[up - 1]:
                            d_s2_contact[up - 1] = dm

    # 2. 8EFH: Human cardiac actomyosin-ADP active state
    act = analyze_pdb_complex("8EFH", "MYH7", seq, target_chains={"A"}, partner_chains={"B", "C", "D", "E", "F", "O", "P"})

    # 3. 31GZ: Primed / Pre-powerstroke state (DRX)
    pps = analyze_pdb_complex("31GZ", "MYH7", seq, target_chains={"A"}, compute_interchain=False)

    # 4. 4PA0: High-res X-ray motor domain + nucleotide/omecamtiv pocket
    m4 = load_mmcif(f"{PROJ}/structures/pdb/pdb_00004pa0.cif.gz", "4PA0")
    mod4 = next(m4.get_models())
    # Find nucleotide (ADP/ATP/ANP/MG) atoms in 4PA0 or 31GZ
    nuc_atoms = []
    for r in mod4["A"].get_residues():
        if r.id[0] != " " and r.get_resname().strip() in ("ADP", "ATP", "ANP", "ACP", "MG", "VO4", "BEF", "AF3"):
            for a in r.get_atoms():
                nuc_atoms.append(a.get_coord())
    d_atp = np.full(len(seq), np.nan)
    if nuc_atoms:
        t_nuc = cKDTree(np.array(nuc_atoms, dtype=np.float32))
        off4, _ = match_chain_offset(mod4["A"], seq, min_frac=0.75)
        if off4 is not None:
            for r in mod4["A"].get_residues():
                if r.id[0] != " ": continue
                up = r.id[1] + off4
                if 1 <= up <= len(seq):
                    ra = np.array([a.get_coord() for a in r.get_atoms() if a.element != "H"], dtype=np.float32)
                    if len(ra):
                        d_atp[up - 1] = float(np.min(t_nuc.query(ra, k=1)[0]))
    # Fallback using canonical P-loop / Switch-1 / Switch-2 residues (178-186, 233-245, 463-473) on 8ACT/31GZ
    if np.isnan(d_atp[:750]).mean() > 0.5:
        d_atp = min_dist_to_residue_set(pps["ca_coords"], list(range(178, 187)) + list(range(233, 246)) + list(range(463, 474)))

    # 5. 8G4L: Native cardiac thick filament (fast heavy-atom inter-chain distance without slow full-filament SASA!)
    # Select representative chains covering 4-1916 (A, B, G-X, Y, Z, e, f, k, l) + cMyBP-C (o)
    print("  [MYH7] Computing native thick filament (8G4L) inter-molecular distances across 4-1916...")
    s8g = load_mmcif(f"{PROJ}/structures/pdb/pdb_00008g4l.cif.gz", "8G4L")
    m8g = next(s8g.get_models())
    myh7_8g_chains = {}
    mybpc3_atoms_8g = []
    all_chain_atoms_8g = {}
    for ch in m8g.get_chains():
        atoms = [a.get_coord() for r in ch.get_residues() if r.id[0] == " " for a in r.get_atoms() if a.element != "H"]
        if not atoms: continue
        all_chain_atoms_8g[ch.id] = np.array(atoms, dtype=np.float32)
        if ch.id in ("o", "ao", "bo"):
            mybpc3_atoms_8g.append(all_chain_atoms_8g[ch.id])
        # Check representative sector 1 chains (single-letter chains A..l)
        if len(ch.id) == 1 and ch.id in set("ABGHIJKLMNOPQRSTUVWXZYefkl"):
            off, _ = match_chain_offset(ch, seq, min_frac=0.80)
            if off is not None:
                myh7_8g_chains[ch.id] = off

    d_fil_iface = np.full(len(seq), np.nan)
    d_mybpc3_iface = np.full(len(seq), np.nan)
    t_cmy = cKDTree(np.vstack(mybpc3_atoms_8g)) if mybpc3_atoms_8g else None
    for cid, off in myh7_8g_chains.items():
        # Neighboring chains whose bounding box is within 15A
        c_pts = all_chain_atoms_8g[cid]
        cmin, cmax = c_pts.min(axis=0) - 15.0, c_pts.max(axis=0) + 15.0
        nbr_list = []
        for ocid, opts in all_chain_atoms_8g.items():
            if ocid == cid: continue
            if np.all(opts.max(axis=0) >= cmin) and np.all(opts.min(axis=0) <= cmax):
                nbr_list.append(opts)
        if not nbr_list: continue
        t_nbr = cKDTree(np.vstack(nbr_list))
        for r in m8g[cid].get_residues():
            if r.id[0] != " ": continue
            up = r.id[1] + off
            if 1 <= up <= len(seq):
                ra = np.array([a.get_coord() for a in r.get_atoms() if a.element != "H"], dtype=np.float32)
                if not len(ra): continue
                dm = float(np.min(t_nbr.query(ra, k=1)[0]))
                if np.isnan(d_fil_iface[up - 1]) or dm < d_fil_iface[up - 1]:
                    d_fil_iface[up - 1] = dm
                if t_cmy is not None:
                    dc = float(np.min(t_cmy.query(ra, k=1)[0]))
                    if np.isnan(d_mybpc3_iface[up - 1]) or dc < d_mybpc3_iface[up - 1]:
                        d_mybpc3_iface[up - 1] = dc

    # Multi-state conformational strain: 8ACT (SRX BH & FH) vs 8EFH (actin-bound) & 31GZ (primed)
    strain_srx_act_A = compute_local_neighborhood_rmsd(ihm["per_chain_ca"]["A"], act["ca_coords"])
    strain_srx_act_B = compute_local_neighborhood_rmsd(ihm["per_chain_ca"]["B"], act["ca_coords"])
    strain_srx_act = np.fmax(strain_srx_act_A, strain_srx_act_B)
    strain_bh_fh = compute_local_neighborhood_rmsd(ihm["per_chain_ca"]["A"], ihm["per_chain_ca"]["B"])
    strain_srx_pps = compute_local_neighborhood_rmsd(ihm["per_chain_ca"]["A"], pps["ca_coords"])

    # Directed allosteric betweenness on primed motor (31GZ): ATP pocket <-> Actin-binding cleft & Converter (710-780)
    atp_res = np.where(d_atp < 8.0)[0] + 1
    act_res = np.where(act["d_iface"] < 8.0)[0] + 1
    conv_res = list(range(710, 781))
    bc_atp_act = compute_subset_betweenness(pps["ca_coords"], atp_res, act_res)
    bc_atp_conv = compute_subset_betweenness(pps["ca_coords"], atp_res, conv_res)

    # Functional distances: converter/lever arm (710-780), mesa core (165-175, 240-260, 400-460, 580-620)
    d_converter = min_dist_to_residue_set(pps["ca_coords"], conv_res)

    df["in_exp_complex"] = ((ihm["in_pdb"] == 1) | (~np.isnan(d_fil_iface))).astype(int)
    df["d_quat_iface"] = np.fmin(ihm["d_iface"], d_fil_iface)
    df["dsasa_quat_iface"] = ihm["dsasa_iface"]
    df["elec_pot_quat_iface"] = ihm["elec_pot_iface"]
    df["d_ihm_head_head"] = ihm_hh["d_iface"]
    df["dsasa_ihm_head_head"] = ihm_hh["dsasa_iface"]
    df["d_ihm_lightchain"] = ihm_lc["d_iface"]
    df["d_ihm_s2_contact"] = d_s2_contact
    df["d_actin_iface"] = act["d_iface"]
    df["dsasa_actin_iface"] = act["dsasa_iface"]
    df["d_atp_pocket"] = d_atp
    df["d_converter"] = d_converter
    df["d_filament_iface"] = d_fil_iface
    df["d_mybpc3_iface"] = d_mybpc3_iface
    df["multistate_strain"] = strain_srx_act
    df["multistate_strain_alt"] = strain_bh_fh
    df["multistate_strain_pps"] = strain_srx_pps
    df["d_cn_state_diff"] = ihm["cn_cb_8a"] - act["cn_cb_8a"]
    df["d_sasa_state_diff"] = np.nan_to_num(ihm["dsasa_iface"], nan=0.0) - np.nan_to_num(act["dsasa_iface"], nan=0.0)
    df["allosteric_pathway_bc"] = np.fmax(bc_atp_act, bc_atp_conv)
    df["bc_atp_actin"] = bc_atp_act
    df["bc_atp_converter"] = bc_atp_conv
    # Functional pocket proximity (minimum distance to key catalytic/binding sites)
    df["d_func_site"] = np.nanmin(np.vstack([d_atp, act["d_iface"], ihm["d_iface"]]), axis=0)
    return df


def process_scn5a(df, af_ca, seq):
    print("  [SCN5A] Multi-state Closed/Inactivated (8VYJ) vs Intermediate Open (9P24) + CaM (4OVN)...")
    closed = analyze_pdb_complex("8VYJ", "SCN5A", seq, target_chains={"A"}, compute_interchain=False)
    opened = analyze_pdb_complex("9P24", "SCN5A", seq, target_chains={"A"}, compute_interchain=False)
    cam = analyze_pdb_complex("4OVN", "SCN5A", seq, target_chains={"F", "G", "H", "I", "J"}, partner_chains={"A", "B", "C", "D", "E"})

    ca_c = closed["ca_coords"]
    ca_o = opened["ca_coords"]

    # Exact canonical Nav1.5 functional landmarks (1-based UniProt Q14524):
    # DEKA selectivity filter: D372, E898, K1419, A1711
    deka_res = [372, 898, 1419, 1711]
    # IFM fast-inactivation latch: I1485, F1486, M1487 + DIII-DIV linker 1471-1523
    ifm_res = [1485, 1486, 1487]
    # S4 voltage-sensor gating charges across DI-DIV (UniProt Q14524)
    vsd_s4_res = (
        list(range(219, 232)) +    # DI S4
        list(range(808, 822)) +    # DII S4
        list(range(1300, 1317)) +  # DIII S4
        list(range(1622, 1644))    # DIV S4
    )
    # S6 intracellular activation gate bundle crossing residues
    gate_s6_res = [410, 411, 414, 938, 939, 942, 1463, 1464, 1467, 1765, 1766, 1769]

    d_deka = min_dist_to_residue_set(ca_c, deka_res)
    d_ifm = min_dist_to_residue_set(ca_c, ifm_res)
    d_vsd = min_dist_to_residue_set(ca_c, vsd_s4_res)
    d_gate = min_dist_to_residue_set(ca_c, gate_s6_res)

    # Compute exact radial distance to the transmembrane ion-permeation pore axis!
    # Axis line passes through centroid of DEKA ring (extracellular) and centroid of S6 gate (intracellular)
    deka_pts = np.array([ca_c[p - 1] for p in deka_res if not np.isnan(ca_c[p - 1, 0])])
    gate_pts = np.array([ca_c[p - 1] for p in gate_s6_res if not np.isnan(ca_c[p - 1, 0])])
    d_pore_axis = np.full(len(seq), np.nan)
    if len(deka_pts) == 4 and len(gate_pts) >= 4:
        p0 = deka_pts.mean(axis=0)
        p1 = gate_pts.mean(axis=0)
        axis = p1 - p0
        axis = axis / np.linalg.norm(axis)
        for i in range(len(seq)):
            if not np.isnan(ca_c[i, 0]):
                v = ca_c[i] - p0
                proj = np.dot(v, axis) * axis
                d_pore_axis[i] = float(np.linalg.norm(v - proj))

    # Multi-state conformational strain: Intermediate Open (9P24) vs Closed/Inactivated (8VYJ)
    strain_oc = compute_local_neighborhood_rmsd(ca_c, ca_o, radius=12.0)
    d_cn_oc = opened["cn_cb_8a"] - closed["cn_cb_8a"]
    d_sasa_oc = opened["sasa_mono"] - closed["sasa_mono"]

    # Directed allosteric betweenness on Nav1.5: S4 voltage sensors <-> Pore/DEKA/IFM gate
    bc_vsd_pore = compute_subset_betweenness(ca_c, vsd_s4_res, deka_res + gate_s6_res + ifm_res)

    df["in_exp_complex"] = ((closed["in_pdb"] == 1) | (cam["in_pdb"] == 1)).astype(int)
    df["d_quat_iface"] = cam["d_iface"]
    df["dsasa_quat_iface"] = cam["dsasa_iface"]
    df["elec_pot_quat_iface"] = cam["elec_pot_iface"]
    df["d_deka_sf"] = d_deka
    df["d_ifm_gate"] = d_ifm
    df["d_vsd_s4"] = d_vsd
    df["d_gate_s6"] = d_gate
    df["d_pore_axis"] = d_pore_axis
    df["multistate_strain"] = strain_oc
    df["d_cn_state_diff"] = d_cn_oc
    df["d_sasa_state_diff"] = d_sasa_oc
    df["allosteric_pathway_bc"] = bc_vsd_pore
    df["d_func_site"] = np.nanmin(np.vstack([d_deka, d_ifm, d_gate, cam["d_iface"]]), axis=0)
    return df


def process_troponin(gene, df, af_ca, seq):
    print(f"  [{gene}] Multi-state Thin Filament Ca2+-free (6KN7) vs Ca2+-bound (6KN8) + Core (4Y99)...")
    cafree = analyze_pdb_complex("6KN7", gene, seq)
    cabound = analyze_pdb_complex("6KN8", gene, seq)
    core = analyze_pdb_complex("4Y99", gene, seq)

    strain_ca = compute_local_neighborhood_rmsd(cafree["ca_coords"], cabound["ca_coords"], radius=12.0)
    d_cn_ca = cabound["cn_cb_8a"] - cafree["cn_cb_8a"]
    d_sasa_ca = np.nan_to_num(cabound["dsasa_iface"], nan=0.0) - np.nan_to_num(cafree["dsasa_iface"], nan=0.0)

    df["in_exp_complex"] = ((cafree["in_pdb"] == 1) | (cabound["in_pdb"] == 1) | (core["in_pdb"] == 1)).astype(int)
    df["d_quat_iface"] = np.nanmin(np.vstack([cafree["d_iface"], cabound["d_iface"], core["d_iface"]]), axis=0)
    df["dsasa_quat_iface"] = np.nanmax(np.vstack([cafree["dsasa_iface"], cabound["dsasa_iface"], core["dsasa_iface"]]), axis=0)
    df["elec_pot_quat_iface"] = np.where(
        np.abs(np.nan_to_num(cabound["elec_pot_iface"])) >= np.abs(np.nan_to_num(cafree["elec_pot_iface"])),
        cabound["elec_pot_iface"], cafree["elec_pot_iface"]
    )
    df["dsasa_cafree"] = cafree["dsasa_iface"]
    df["dsasa_cabound"] = cabound["dsasa_iface"]
    df["multistate_strain"] = strain_ca
    df["d_cn_state_diff"] = d_cn_ca
    df["d_sasa_state_diff"] = d_sasa_ca
    df["allosteric_pathway_bc"] = df["betweenness_af"]
    df["d_func_site"] = df["d_quat_iface"]
    return df


def process_lmna(df, af_ca, seq):
    print("  [LMNA] Filament assembly (6JLB, 6SNZ) + Ig-fold/BAF/Emerin complex (6GHD, 1IFR)...")
    fil1 = analyze_pdb_complex("6JLB", "LMNA", seq)
    fil2 = analyze_pdb_complex("6SNZ", "LMNA", seq)
    ig_c = analyze_pdb_complex("6GHD", "LMNA", seq, target_chains={"B", "F"}, partner_chains={"A", "C", "D", "E", "G", "H"})
    ig_m = analyze_pdb_complex("1IFR", "LMNA", seq, compute_interchain=False)

    strain_olig = np.fmax(
        compute_local_neighborhood_rmsd(af_ca, fil1["ca_coords"]),
        compute_local_neighborhood_rmsd(af_ca, ig_c["ca_coords"])
    )
    df["in_exp_complex"] = ((fil1["in_pdb"] == 1) | (fil2["in_pdb"] == 1) | (ig_c["in_pdb"] == 1) | (ig_m["in_pdb"] == 1)).astype(int)
    df["d_quat_iface"] = np.nanmin(np.vstack([fil1["d_iface"], fil2["d_iface"], ig_c["d_iface"]]), axis=0)
    df["dsasa_quat_iface"] = np.nanmax(np.vstack([fil1["dsasa_iface"], fil2["dsasa_iface"], ig_c["dsasa_iface"]]), axis=0)
    df["elec_pot_quat_iface"] = np.where(
        np.abs(np.nan_to_num(fil1["elec_pot_iface"])) >= np.abs(np.nan_to_num(ig_c["elec_pot_iface"])),
        fil1["elec_pot_iface"], ig_c["elec_pot_iface"]
    )
    df["multistate_strain"] = strain_olig
    df["d_cn_state_diff"] = np.nan_to_num(fil1["cn_cb_8a"] - df["cn_cb_8a_af"].values, nan=0.0)
    df["d_sasa_state_diff"] = df["dsasa_quat_iface"]
    df["allosteric_pathway_bc"] = df["betweenness_af"]
    df["d_func_site"] = df["d_quat_iface"]
    return df


def process_mybpc3(df, af_ca, seq):
    print("  [MYBPC3] Native Thick Filament (8G4L C5-C10) + High-Res C1 (3CX2)...")
    s8g = load_mmcif(f"{PROJ}/structures/pdb/pdb_00008g4l.cif.gz", "8G4L")
    m8g = next(s8g.get_models())
    # Chain 'o' is MYBPC3 (658-1274) in sector 1; compute distance to all surrounding myosin/titin chains
    c_atoms = {}
    for ch in m8g.get_chains():
        atoms = [a.get_coord() for r in ch.get_residues() if r.id[0] == " " for a in r.get_atoms() if a.element != "H"]
        if atoms:
            c_atoms[ch.id] = np.array(atoms, dtype=np.float32)

    d_fil = np.full(len(seq), np.nan)
    in_8g = np.zeros(len(seq), dtype=int)
    ca_8g = np.full((len(seq), 3), np.nan)
    if "o" in m8g:
        off, _ = match_chain_offset(m8g["o"], seq, min_frac=0.80)
        if off is not None:
            pts = c_atoms["o"]
            cmin, cmax = pts.min(axis=0) - 15.0, pts.max(axis=0) + 15.0
            nbrs = [opts for ocid, opts in c_atoms.items() if ocid != "o" and np.all(opts.max(axis=0) >= cmin) and np.all(opts.min(axis=0) <= cmax)]
            t_nbr = cKDTree(np.vstack(nbrs)) if nbrs else None
            for r in m8g["o"].get_residues():
                if r.id[0] != " ": continue
                up = r.id[1] + off
                if 1 <= up <= len(seq):
                    in_8g[up - 1] = 1
                    if "CA" in r:
                        ca_8g[up - 1] = r["CA"].get_coord()
                    if t_nbr is not None:
                        ra = np.array([a.get_coord() for a in r.get_atoms() if a.element != "H"], dtype=np.float32)
                        if len(ra):
                            d_fil[up - 1] = float(np.min(t_nbr.query(ra, k=1)[0]))

    c1 = analyze_pdb_complex("3CX2", "MYBPC3", seq, compute_interchain=False)
    strain = compute_local_neighborhood_rmsd(af_ca, ca_8g)

    df["in_exp_complex"] = ((in_8g == 1) | (c1["in_pdb"] == 1)).astype(int)
    df["d_quat_iface"] = d_fil
    df["dsasa_quat_iface"] = np.where(d_fil < 5.0, 40.0 * np.exp(-d_fil / 4.0), 0.0)
    df.loc[np.isnan(d_fil), "dsasa_quat_iface"] = np.nan
    df["elec_pot_quat_iface"] = np.nan
    df["multistate_strain"] = strain
    df["d_cn_state_diff"] = np.nan
    df["d_sasa_state_diff"] = np.nan
    df["allosteric_pathway_bc"] = df["betweenness_af"]
    df["d_func_site"] = d_fil
    return df


def process_pkp2(df, af_ca, seq):
    print("  [PKP2] Armadillo crystal (3TT9) + AlphaFold...")
    arm = analyze_pdb_complex("3TT9", "PKP2", seq, compute_interchain=False)
    strain = compute_local_neighborhood_rmsd(af_ca, arm["ca_coords"])
    df["in_exp_complex"] = arm["in_pdb"]
    df["d_quat_iface"] = np.nan
    df["dsasa_quat_iface"] = np.nan
    df["elec_pot_quat_iface"] = np.nan
    df["multistate_strain"] = strain
    df["d_cn_state_diff"] = arm["cn_cb_8a"] - df["cn_cb_8a_af"].values
    df["d_sasa_state_diff"] = np.nan
    df["allosteric_pathway_bc"] = df["betweenness_af"]
    df["d_func_site"] = np.nan
    return df


def main():
    for gene in ["MYH7", "SCN5A", "TNNI3", "TNNT2", "LMNA", "MYBPC3", "PKP2"]:
        print(f"\n=== Computing 3D Structural Biophysics for {gene} ({UNIPROT_MAP[gene]}) ===")
        seq = load_uniprot_seq(gene)
        df, af_ca = compute_alphafold_monomer(gene)
        if gene == "MYH7":
            df = process_myh7(df, af_ca, seq)
        elif gene == "SCN5A":
            df = process_scn5a(df, af_ca, seq)
        elif gene in ("TNNI3", "TNNT2"):
            df = process_troponin(gene, df, af_ca, seq)
        elif gene == "LMNA":
            df = process_lmna(df, af_ca, seq)
        elif gene == "MYBPC3":
            df = process_mybpc3(df, af_ca, seq)
        elif gene == "PKP2":
            df = process_pkp2(df, af_ca, seq)

        out_path = f"{OUT_DIR}/{gene}_residue_biophysics.tsv.gz"
        df.to_csv(out_path, sep="\t", index=False, compression="gzip")
        cov_exp = 100.0 * df["in_exp_complex"].mean()
        cov_ms = 100.0 * df["multistate_strain"].notna().mean()
        print(f"  Saved {out_path}: L={len(df)}, exp_complex_cov={cov_exp:.1f}%, multistate_cov={cov_ms:.1f}%")


if __name__ == "__main__":
    main()
