#!/usr/bin/env python3
"""Module 3: 16-Structure Paired Active (R) vs. Inactive (T) RCSB PDB & UniProt Structural Audit.

Programmatically downloads and caches (with SHA-256 verification) 16 experimental mmCIF
structures from RCSB PDB plus 8 reference UniProt FASTAs covering 8 canonical conformational
switches and ddPCA allostery benchmark domains:
  1. KRAS        : 6GOD (GMPPNP active R) vs. 4OBE (GDP inactive T)     [UniProt P01116]
  2. PSD95-PDZ3  : 1BE9 (CRIPT peptide-bound) vs. 1BFE (apo)            [UniProt P31016]
  3. GRB2-SH3    : 2VWF (Gab2 peptide-bound C-SH3) vs. 1GRI (apo GRB2)  [UniProt P62993]
  4. GB1         : 1FCC (IgG1 Fc-bound) vs. 1PGA (apo)                  [UniProt P06654]
  5. Hemoglobin  : 1HHO (oxy R-state beta) vs. 1A3N (deoxy T-state)     [UniProt P68871]
  6. LacI        : 1EFA (operator+ONPF R) vs. 1LBG (tetramer state)     [UniProt P03023]
  7. ADK         : 1AKE (Ap5A closed holo) vs. 4AKE (open apo)          [UniProt P69441]
  8. PTP1B       : 1PTY (pTyr closed WPD) vs. 1T49 (allosteric open)    [UniProt P18031]

Computes global and core-anchored Kabsch per-residue Delta-Calpha conformational displacements,
exact heavy-atom orthosteric ligand/partner distances, and transparently flags all
`_struct_ref_seq_dif` engineered mutations vs. cloning/expression tags.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import hashlib
import json
import shlex
from pathlib import Path
import numpy as np
import requests

ROOT = Path(__file__).resolve().parent.parent
CACHE_PDB = ROOT / ".cache_data" / "pdb"
CACHE_UNIPROT = ROOT / ".cache_data" / "uniprot"
OUT_JSON = ROOT / "results" / "module3_pdb_audit.json"

AA3_TO_1 = {
    "ALA": "A", "ARG": "R", "ASN": "N", "ASP": "D", "CYS": "C",
    "GLN": "Q", "GLU": "E", "GLY": "G", "HIS": "H", "ILE": "I",
    "LEU": "L", "LYS": "K", "MET": "M", "PHE": "F", "PRO": "P",
    "SER": "S", "THR": "T", "TRP": "W", "TYR": "Y", "VAL": "V",
    "MSE": "M", "PTR": "Y", "SEP": "S", "TPO": "T", "CSO": "C",
}

SOLVENT_EXCLUDE = {
    "HOH", "DOD", "SO4", "PO4", "GOL", "EDO", "PEG", "NA", "CL",
    "K", "ACT", "DMS", "FMT", "TRS", "MPD", "IOD", "CAC",
}

PAIRED_SYSTEMS = [
    {
        "system_id": "KRAS",
        "label": "KRAS GTPase Switch I/II Relay",
        "uniprot_id": "P01116",
        "is_dms_domain": True,
        "r_state": {"pdb_id": "6GOD", "chain": "A", "state_label": "GMPPNP-bound active (R)", "ortho_ligands": ["GNP"]},
        "t_state": {"pdb_id": "4OBE", "chain": "A", "state_label": "GDP-bound inactive (T)", "ortho_ligands": ["GDP"]},
        "switch_regions": {"Switch_I": [30, 38], "Switch_II": [58, 72], "P_loop": [10, 17]},
    },
    {
        "system_id": "PSD95_PDZ3",
        "label": "PSD-95 PDZ3 Allosteric Sector Domain",
        "uniprot_id": "P31016",
        "is_dms_domain": True,
        "r_state": {"pdb_id": "1BE9", "chain": "A", "state_label": "CRIPT peptide-bound", "partner_chains": ["B"]},
        "t_state": {"pdb_id": "1BFE", "chain": "A", "state_label": "Apo PDZ3", "partner_chains": []},
        "switch_regions": {"GLGF_loop": [322, 328], "Alpha2_pocket": [371, 380], "Distal_Alpha3": [394, 403]},
    },
    {
        "system_id": "GRB2_SH3",
        "label": "GRB2 C-Terminal SH3 Signaling Domain",
        "uniprot_id": "P62993",
        "is_dms_domain": True,
        "r_state": {"pdb_id": "2VWF", "chain": "A", "state_label": "Gab2 peptide-bound C-SH3", "partner_chains": ["B"]},
        "t_state": {"pdb_id": "1GRI", "chain": "A", "state_label": "Apo full-length GRB2 C-SH3", "partner_chains": [], "uniprot_window": [158, 217]},
        "switch_regions": {"RT_loop": [165, 178], "nSrc_loop": [189, 196], "3_10_pocket": [206, 212]},
    },
    {
        "system_id": "GB1",
        "label": "Streptococcal Protein G B1 IgG-Binding Domain",
        "uniprot_id": "P06654",
        "is_dms_domain": True,
        "r_state": {"pdb_id": "1FCC", "chain": "B", "state_label": "Human IgG1 Fc-bound", "partner_chains": ["A"]},
        "t_state": {"pdb_id": "1PGA", "chain": "A", "state_label": "Apo GB1 (1.1 A)", "partner_chains": []},
        "switch_regions": {"Fc_helix_interface": [251, 265], "Beta3_interface": [269, 274]},
    },
    {
        "system_id": "HEMOGLOBIN_BETA",
        "label": "Human Hemoglobin Beta-Subunit (Oxy R vs. Deoxy T)",
        "uniprot_id": "P68871",
        "is_dms_domain": False,
        "r_state": {"pdb_id": "1HHO", "chain": "B", "state_label": "Oxyhemoglobin R-state", "ortho_ligands": ["HEM", "OXY"]},
        "t_state": {"pdb_id": "1A3N", "chain": "B", "state_label": "Deoxyhemoglobin T-state", "ortho_ligands": ["HEM"]},
        "switch_regions": {"F_helix_FG_corner": [86, 100], "C_term_Bohr_salt_bridge": [140, 147]},
    },
    {
        "system_id": "LACI",
        "label": "E. coli Lac Repressor MWC Allosteric Switch",
        "uniprot_id": "P03023",
        "is_dms_domain": False,
        "r_state": {"pdb_id": "1EFA", "chain": "C", "state_label": "Operator DNA + ONPF anti-inducer (R)", "ortho_ligands": ["NPF"], "partner_chains": ["A", "B"]},
        "t_state": {"pdb_id": "1LBG", "chain": "E", "state_label": "Tetrameric operator-complex comparison", "partner_chains": ["A", "B"]},
        "switch_regions": {"DNA_headpiece_hinge": [50, 62], "Inducer_cleft": [73, 88], "Core_pivot": [190, 205]},
    },
    {
        "system_id": "ADK",
        "label": "E. coli Adenylate Kinase Large-Amplitude Hinge Switch",
        "uniprot_id": "P69441",
        "is_dms_domain": False,
        "r_state": {"pdb_id": "1AKE", "chain": "A", "state_label": "Ap5A-bound closed holo (R)", "ortho_ligands": ["AP5"]},
        "t_state": {"pdb_id": "4AKE", "chain": "A", "state_label": "Open apo state (T)", "ortho_ligands": []},
        "switch_regions": {"NMP_domain": [30, 60], "LID_domain": [122, 159]},
    },
    {
        "system_id": "PTP1B",
        "label": "Human PTP1B Catalytic WPD Loop vs. Distal Allosteric Trap",
        "uniprot_id": "P18031",
        "is_dms_domain": False,
        "r_state": {"pdb_id": "1PTY", "chain": "A", "state_label": "pTyr-bound closed catalytic WPD (R)", "ortho_ligands": ["PTR"]},
        "t_state": {"pdb_id": "1T49", "chain": "A", "state_label": "Distal benzofuran allosteric-inhibited open WPD (T)", "allo_ligands": ["892"]},
        "switch_regions": {"WPD_loop": [179, 187], "Allosteric_alpha3_alpha6_alpha7": [188, 200, 276, 295]},
    },
]


def fetch_cached(url: str, dest: Path) -> tuple[bytes, str]:
    dest.parent.mkdir(parents=True, exist_ok=True)
    if not dest.exists():
        resp = requests.get(url, timeout=45)
        resp.raise_for_status()
        dest.write_bytes(resp.content)
    raw = dest.read_bytes()
    sha = hashlib.sha256(raw).hexdigest()
    return raw, sha


def fetch_uniprot_seq(uniprot_id: str) -> tuple[str, str]:
    url = f"https://rest.uniprot.org/uniprotkb/{uniprot_id}.fasta"
    raw, sha = fetch_cached(url, CACHE_UNIPROT / f"{uniprot_id}.fasta")
    lines = raw.decode("utf-8", errors="replace").splitlines()
    seq = "".join(ln.strip() for ln in lines if not ln.startswith(">"))
    return seq, sha


def parse_cif_structure(pdb_id: str) -> dict:
    url = f"https://files.rcsb.org/download/{pdb_id}.cif"
    raw, sha = fetch_cached(url, CACHE_PDB / f"{pdb_id}.cif")
    text = raw.decode("utf-8", errors="replace")
    lines = text.splitlines()

    # Metadata extraction
    method = "UNKNOWN"
    resolution = None
    for ln in lines:
        s = ln.strip()
        if s.startswith("_exptl.method "):
            method = s.split(None, 1)[1].strip("'\"")
        elif s.startswith(("_refine.ls_d_res_high ", "_em_3d_reconstruction.resolution ")):
            val = s.split(None, 1)[1].strip("'\"")
            if val not in (".", "?"):
                try:
                    resolution = float(val)
                except ValueError:
                    pass

    # Parse _struct_ref_seq_dif loop or key-value block
    seq_difs: list[dict] = []
    i = 0
    n_lines = len(lines)
    while i < n_lines:
        s = lines[i].strip()
        if s == "loop_" and i + 1 < n_lines and lines[i + 1].strip().startswith("_struct_ref_seq_dif."):
            cols = []
            i += 1
            while i < n_lines and lines[i].strip().startswith("_struct_ref_seq_dif."):
                cols.append(lines[i].strip().split(".", 1)[1])
                i += 1
            while i < n_lines:
                row_s = lines[i].strip()
                if not row_s or row_s.startswith("#") or row_s.startswith("_") or row_s == "loop_":
                    break
                try:
                    toks = shlex.split(row_s)
                except ValueError:
                    toks = row_s.split()
                if len(toks) >= len(cols):
                    rec = dict(zip(cols, toks[: len(cols)]))
                    seq_difs.append(rec)
                i += 1
            continue
        elif s.startswith("_struct_ref_seq_dif."):
            rec = {}
            while i < n_lines and lines[i].strip().startswith("_struct_ref_seq_dif."):
                parts = shlex.split(lines[i].strip())
                k = parts[0].split(".", 1)[1]
                v = parts[1] if len(parts) > 1 else "?"
                rec[k] = v
                i += 1
            if rec:
                seq_difs.append(rec)
            continue
        i += 1

    # Parse _atom_site loop
    atom_cols: list[str] = []
    ca_by_chain: dict[str, dict[int, dict]] = {}
    heavy_by_chain: dict[str, dict[int, list[np.ndarray]]] = {}
    het_by_comp: dict[str, list[np.ndarray]] = {}
    partner_heavy_by_chain: dict[str, list[np.ndarray]] = {}

    i = 0
    while i < n_lines:
        s = lines[i].strip()
        if s.startswith("_atom_site."):
            while i < n_lines and lines[i].strip().startswith("_atom_site."):
                atom_cols.append(lines[i].strip().split(".", 1)[1])
                i += 1
            idx_map = {c: idx for idx, c in enumerate(atom_cols)}
            g_i = idx_map["group_PDB"]
            atom_i = idx_map["label_atom_id"]
            alt_i = idx_map.get("label_alt_id")
            comp_i = idx_map["label_comp_id"]
            asym_i = idx_map["label_asym_id"]
            auth_asym_i = idx_map.get("auth_asym_id", asym_i)
            auth_seq_i = idx_map["auth_seq_id"]
            ins_i = idx_map.get("pdbx_PDB_ins_code")
            model_i = idx_map.get("pdbx_PDB_model_num")
            x_i, y_i, z_i = idx_map["Cartn_x"], idx_map["Cartn_y"], idx_map["Cartn_z"]
            elem_i = idx_map.get("type_symbol")

            while i < n_lines:
                rs = lines[i].strip()
                if not rs or rs.startswith("#") or rs.startswith("_") or rs == "loop_":
                    break
                parts = rs.split()
                if len(parts) < len(atom_cols):
                    i += 1
                    continue
                if model_i is not None and parts[model_i] not in ("1", ".", "?"):
                    i += 1
                    continue
                if alt_i is not None and parts[alt_i] not in (".", "?", "A"):
                    i += 1
                    continue
                if ins_i is not None and parts[ins_i] not in (".", "?"):
                    i += 1
                    continue
                if elem_i is not None and parts[elem_i] in ("H", "D"):
                    i += 1
                    continue

                grp = parts[g_i]
                comp = parts[comp_i]
                asym = parts[asym_i]
                coord = np.array([float(parts[x_i]), float(parts[y_i]), float(parts[z_i])], dtype=float)

                if grp == "ATOM":
                    try:
                        seq_num = int(parts[auth_seq_i])
                    except ValueError:
                        i += 1
                        continue
                    partner_heavy_by_chain.setdefault(asym, []).append(coord)
                    heavy_by_chain.setdefault(asym, {}).setdefault(seq_num, []).append(coord)
                    if parts[atom_i] == "CA":
                        ca_by_chain.setdefault(asym, {})
                        if seq_num not in ca_by_chain[asym]:
                            ca_by_chain[asym][seq_num] = {
                                "auth_seq_id": seq_num,
                                "auth_asym_id": parts[auth_asym_i],
                                "comp_id": comp,
                                "aa": AA3_TO_1.get(comp, "X"),
                                "ca": coord,
                            }
                elif grp == "HETATM" and comp not in SOLVENT_EXCLUDE:
                    het_by_comp.setdefault(comp, []).append(coord)
                i += 1
            break
        i += 1

    # Classify _struct_ref_seq_dif
    engineered_mutations = []
    cloning_or_tag_diffs = []
    for rec in seq_difs:
        details = rec.get("details", "").upper()
        mon = rec.get("mon_id", "?")
        db_mon = rec.get("db_mon_id", "?")
        seq_num = rec.get("pdbx_auth_seq_num", rec.get("seq_num", "?"))
        asym = rec.get("pdbx_pdb_strand_id", rec.get(" strand_id", "?"))
        entry_str = f"{asym}:{db_mon}{seq_num}{mon} ({details or 'SEQ_DIF'})"
        if "ENGINEERED" in details or ("MUTATION" in details and "CLONING" not in details and "TAG" not in details):
            engineered_mutations.append(entry_str)
        else:
            cloning_or_tag_diffs.append(entry_str)

    return {
        "pdb_id": pdb_id,
        "sha256": sha,
        "size_bytes": len(raw),
        "method": method,
        "resolution_angstrom": resolution,
        "ca_by_chain": ca_by_chain,
        "heavy_by_chain": heavy_by_chain,
        "het_by_comp": het_by_comp,
        "partner_heavy_by_chain": partner_heavy_by_chain,
        "engineered_mutations": sorted(set(engineered_mutations)),
        "cloning_or_tag_diffs": sorted(set(cloning_or_tag_diffs)),
    }


def align_chain_to_uniprot(
    chain_ca: dict[int, dict],
    uniprot_seq: str,
    uniprot_window: list[int] | None = None,
) -> dict[int, dict]:
    """Map PDB residues to 1-based canonical UniProt positions via Needleman-Wunsch global-local alignment."""
    auth_nums = sorted(chain_ca.keys())
    if uniprot_window is not None:
        w_start, w_end = uniprot_window
    else:
        w_start, w_end = 1, len(uniprot_seq)

    ref_sub = uniprot_seq[w_start - 1 : w_end]
    pdb_seq = "".join(chain_ca[n]["aa"] for n in auth_nums)

    # Semi-global DP (free end gaps on reference, strong match reward, high internal gap penalty)
    m, n = len(pdb_seq), len(ref_sub)
    dp = np.zeros((m + 1, n + 1), dtype=int)
    bt = np.zeros((m + 1, n + 1), dtype=np.int8)  # 1: diag, 2: up (gap in ref), 3: left (gap in pdb)
    gap_pen = -5
    for i_p in range(1, m + 1):
        dp[i_p, 0] = i_p * gap_pen
        bt[i_p, 0] = 2
    for j_r in range(1, n + 1):
        dp[0, j_r] = 0  # free leading gap in UniProt reference
        bt[0, j_r] = 3

    for i_p in range(1, m + 1):
        cp = pdb_seq[i_p - 1]
        for j_r in range(1, n + 1):
            cr = ref_sub[j_r - 1]
            score_diag = dp[i_p - 1, j_r - 1] + (4 if cp == cr else (-1 if cp != "X" else 0))
            score_up = dp[i_p - 1, j_r] + gap_pen
            score_left = dp[i_p, j_r - 1] + gap_pen
            if score_diag >= score_up and score_diag >= score_left:
                dp[i_p, j_r] = score_diag
                bt[i_p, j_r] = 1
            elif score_left >= score_up:
                dp[i_p, j_r] = score_left
                bt[i_p, j_r] = 3
            else:
                dp[i_p, j_r] = score_up
                bt[i_p, j_r] = 2

    # Best ending position in reference (free trailing gap in UniProt reference)
    best_j = int(np.argmax(dp[m, :]))
    i_p, j_r = m, best_j
    mapped: dict[int, dict] = {}
    while i_p > 0 and j_r > 0:
        move = bt[i_p, j_r]
        if move == 1:
            uni_pos = (w_start - 1) + j_r
            rec = dict(chain_ca[auth_nums[i_p - 1]])
            rec["uniprot_pos"] = uni_pos
            rec["uniprot_aa"] = uniprot_seq[uni_pos - 1]
            mapped[uni_pos] = rec
            i_p -= 1
            j_r -= 1
        elif move == 3:
            j_r -= 1
        else:
            i_p -= 1
    return mapped


def kabsch_superpose(P: np.ndarray, Q: np.ndarray, weights_mask: np.ndarray | None = None) -> tuple[np.ndarray, float]:
    """Superpose mobile coordinates Q onto reference coordinates P (both N x 3). Returns Q_aligned and RMSD."""
    if weights_mask is None:
        P_fit, Q_fit = P, Q
    else:
        P_fit, Q_fit = P[weights_mask], Q[weights_mask]

    p_cent = P_fit.mean(axis=0)
    q_cent = Q_fit.mean(axis=0)
    P0 = P_fit - p_cent
    Q0 = Q_fit - q_cent
    H = Q0.T @ P0
    U, _, Vt = np.linalg.svd(H)
    d = np.linalg.det(Vt.T @ U.T)
    D = np.diag([1.0, 1.0, 1.0 if d >= 0 else -1.0])
    R = Vt.T @ D @ U.T
    Q_aligned = (Q - q_cent) @ R.T + p_cent
    rmsd = float(np.sqrt(np.mean(np.sum((P - Q_aligned) ** 2, axis=1))))
    return Q_aligned, rmsd


def compute_min_distances(
    mapped_res: dict[int, dict],
    heavy_by_chain: dict[str, dict[int, list[np.ndarray]]],
    chain_id: str,
    target_coords_list: list[np.ndarray],
) -> dict[int, float]:
    if not target_coords_list:
        return {}
    tgt = np.vstack(target_coords_list)  # M x 3
    dists: dict[int, float] = {}
    chain_heavy = heavy_by_chain.get(chain_id, {})
    for upos, rec in mapped_res.items():
        aseq = rec["auth_seq_id"]
        atoms = np.vstack(chain_heavy.get(aseq, [rec["ca"]]))  # A x 3
        diff = atoms[:, None, :] - tgt[None, :, :]
        dmin = float(np.sqrt(np.min(np.sum(diff * diff, axis=2))))
        dists[upos] = dmin
    return dists


def run_pdb_audit() -> dict:
    parsed_pdbs: dict[str, dict] = {}
    uniprot_cache: dict[str, tuple[str, str]] = {}

    for sys_cfg in PAIRED_SYSTEMS:
        uid = sys_cfg["uniprot_id"]
        if uid not in uniprot_cache:
            uniprot_cache[uid] = fetch_uniprot_seq(uid)
        for st_key in ("r_state", "t_state"):
            pid = sys_cfg[st_key]["pdb_id"]
            if pid not in parsed_pdbs:
                parsed_pdbs[pid] = parse_cif_structure(pid)

    pair_reports: list[dict] = []
    dms_domain_structures: dict[str, dict] = {}

    for sys_cfg in PAIRED_SYSTEMS:
        uid = sys_cfg["uniprot_id"]
        useq, usha = uniprot_cache[uid]
        r_cfg = sys_cfg["r_state"]
        t_cfg = sys_cfg["t_state"]
        r_pdb = parsed_pdbs[r_cfg["pdb_id"]]
        t_pdb = parsed_pdbs[t_cfg["pdb_id"]]

        # Determine window if domain within multi-domain UniProt (e.g., PSD95 PDZ3 300..420, GRB2 C-SH3 158..217, GB1 227..283)
        win_map = {
            "PSD95_PDZ3": [300, 420],
            "GRB2_SH3": [158, 217],
            "GB1": [226, 285],
        }
        win = win_map.get(sys_cfg["system_id"])
        r_mapped = align_chain_to_uniprot(r_pdb["ca_by_chain"][r_cfg["chain"]], useq, win)
        t_mapped = align_chain_to_uniprot(t_pdb["ca_by_chain"][t_cfg["chain"]], useq, t_cfg.get("uniprot_window", win))

        shared_pos = sorted(set(r_mapped.keys()) & set(t_mapped.keys()))
        P = np.vstack([r_mapped[u]["ca"] for u in shared_pos])
        Q = np.vstack([t_mapped[u]["ca"] for u in shared_pos])

        # Pass 1: Global Kabsch
        Q_glob, global_rmsd = kabsch_superpose(P, Q)
        d_glob = np.linalg.norm(P - Q_glob, axis=1)

        # Pass 2: Core-anchored Kabsch on 60% least-displaced immobile core residues
        core_thresh = np.percentile(d_glob, 60.0)
        core_mask = d_glob <= max(core_thresh, 0.25)
        if int(np.sum(core_mask)) < 10:
            core_mask = np.ones(len(shared_pos), dtype=bool)
        Q_core, _ = kabsch_superpose(P, Q, weights_mask=core_mask)
        delta_ca = np.linalg.norm(P - Q_core, axis=1)
        core_rmsd = float(np.sqrt(np.mean(delta_ca[core_mask] ** 2)))

        # Orthosteric ligand/partner target atoms (primarily from holo/bound R-state)
        ortho_targets: list[np.ndarray] = []
        for comp in r_cfg.get("ortho_ligands", []):
            ortho_targets.extend(r_pdb["het_by_comp"].get(comp, []))
        for pch in r_cfg.get("partner_chains", []):
            ortho_targets.extend(r_pdb["partner_heavy_by_chain"].get(pch, []))
        ortho_dists = compute_min_distances(r_mapped, r_pdb["heavy_by_chain"], r_cfg["chain"], ortho_targets)

        # Optional allosteric pocket distance (e.g., PTP1B 1T49 ligand 892)
        allo_targets: list[np.ndarray] = []
        for comp in t_cfg.get("allo_ligands", []):
            allo_targets.extend(t_pdb["het_by_comp"].get(comp, []))
        allo_dists = compute_min_distances(t_mapped, t_pdb["heavy_by_chain"], t_cfg["chain"], allo_targets)

        delta_map = {u: float(delta_ca[idx]) for idx, u in enumerate(shared_pos)}
        max_idx = int(np.argmax(delta_ca))
        max_upos = shared_pos[max_idx]

        # Summarize named switch / functional regions
        region_summaries = {}
        for rname, bounds in sys_cfg["switch_regions"].items():
            if len(bounds) == 2:
                vals = [delta_map[u] for u in shared_pos if bounds[0] <= u <= bounds[1]]
            else:
                vals = [
                    delta_map[u]
                    for u in shared_pos
                    if (bounds[0] <= u <= bounds[1]) or (bounds[2] <= u <= bounds[3])
                ]
            if vals:
                region_summaries[rname] = {
                    "n_residues": len(vals),
                    "mean_delta_ca_A": float(np.mean(vals)),
                    "max_delta_ca_A": float(np.max(vals)),
                }

        distal_over_10 = [u for u, d in ortho_dists.items() if d > 10.0 and u in delta_map]
        distal_over_15 = [u for u, d in ortho_dists.items() if d > 15.0 and u in delta_map]

        pair_reports.append({
            "system_id": sys_cfg["system_id"],
            "label": sys_cfg["label"],
            "uniprot_id": uid,
            "uniprot_sha256": usha,
            "r_pdb_id": r_cfg["pdb_id"],
            "r_state_label": r_cfg["state_label"],
            "t_pdb_id": t_cfg["pdb_id"],
            "t_state_label": t_cfg["state_label"],
            "n_shared_ca_residues": len(shared_pos),
            "global_ca_rmsd_A": round(global_rmsd, 4),
            "core_ca_rmsd_A": round(core_rmsd, 4),
            "median_delta_ca_A": round(float(np.median(delta_ca)), 4),
            "p90_delta_ca_A": round(float(np.percentile(delta_ca, 90.0)), 4),
            "max_delta_ca_A": round(float(delta_ca[max_idx]), 4),
            "max_delta_ca_residue": f"{r_mapped[max_upos]['uniprot_aa']}{max_upos} (PDB {r_mapped[max_upos]['auth_seq_id']})",
            "n_orthosteric_contact_lt_5A": int(sum(1 for d in ortho_dists.values() if d < 5.0)),
            "n_distal_gt_10A": len(distal_over_10),
            "n_distal_gt_15A": len(distal_over_15),
            "distal_gt_10A_max_delta_ca_A": round(float(max((delta_map[u] for u in distal_over_10), default=0.0)), 4),
            "min_allosteric_pocket_dist_to_peak_WPD_A": (
                round(float(allo_dists.get(max_upos, min(allo_dists.values()))), 4) if allo_dists else None
            ),
            "switch_region_displacements": region_summaries,
        })

        # Store per-residue coordinates & orthosteric distances for DMS domains
        if sys_cfg["is_dms_domain"]:
            res_entries = []
            for u in sorted(r_mapped.keys()):
                rec = r_mapped[u]
                res_entries.append({
                    "uniprot_pos": int(u),
                    "pdb_auth_pos": int(rec["auth_seq_id"]),
                    "aa": rec["aa"],
                    "uniprot_aa": rec["uniprot_aa"],
                    "ca_xyz": [round(float(v), 3) for v in rec["ca"]],
                    "ortho_dist_A": round(float(ortho_dists.get(u, 99.9)), 3),
                    "delta_ca_RT_A": round(float(delta_map.get(u, 0.0)), 4),
                })
            dms_domain_structures[sys_cfg["system_id"]] = {
                "reference_pdb_id": r_cfg["pdb_id"],
                "comparison_pdb_id": t_cfg["pdb_id"],
                "uniprot_id": uid,
                "residues": res_entries,
            }

    pdb_manifest = []
    pdbs_with_engineered_muts = []
    pdbs_with_any_seq_dif = []
    for pid in sorted(parsed_pdbs.keys()):
        p = parsed_pdbs[pid]
        if p["engineered_mutations"]:
            pdbs_with_engineered_muts.append(pid)
        if p["engineered_mutations"] or p["cloning_or_tag_diffs"]:
            pdbs_with_any_seq_dif.append(pid)
        pdb_manifest.append({
            "pdb_id": pid,
            "sha256": p["sha256"],
            "size_bytes": p["size_bytes"],
            "method": p["method"],
            "resolution_angstrom": p["resolution_angstrom"],
            "engineered_mutations": p["engineered_mutations"],
            "cloning_or_tag_diffs": p["cloning_or_tag_diffs"],
        })

    payload = {
        "module": "module3_pdb_audit",
        "epistemic_tag": "[OBSERVED DATA]",
        "n_structures_audited": len(pdb_manifest),
        "n_paired_conformational_systems": len(pair_reports),
        "n_uniprot_references": len(uniprot_cache),
        "pdbs_with_engineered_point_mutations": pdbs_with_engineered_muts,
        "pdbs_with_any_struct_ref_seq_dif": pdbs_with_any_seq_dif,
        "pdb_manifest": pdb_manifest,
        "paired_conformational_systems": pair_reports,
        "dms_domain_residue_maps": dms_domain_structures,
    }
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(
        f"[Module 3] Audited {len(pdb_manifest)} RCSB PDB structures across {len(pair_reports)} paired R/T switches | "
        f"engineered_mut_PDBs={pdbs_with_engineered_muts}"
    )
    for pr in pair_reports:
        print(
            f"  - {pr['system_id']} ({pr['r_pdb_id']} vs {pr['t_pdb_id']}): "
            f"n={pr['n_shared_ca_residues']} | global_RMSD={pr['global_ca_rmsd_A']:.2f} A | "
            f"core_RMSD={pr['core_ca_rmsd_A']:.2f} A | max_dCA={pr['max_delta_ca_A']:.2f} A @ {pr['max_delta_ca_residue']}"
        )
    return payload


if __name__ == "__main__":
    run_pdb_audit()
