#!/usr/bin/env python3
"""Module 4: Biological-assembly 3D atomic active-site electrostatics & structural
audit across Form ID, IB, IA/IC, II, II/III, and III Rubisco (plus 1RCX RuBP ground state).

Run with trajectories/.venv/bin/python.
Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import gzip
import json
import math
import urllib.request
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
CACHE = ROOT / ".cache_pdb"
RESULTS = ROOT / "results"
FIGURES = ROOT / "figures"
CACHE.mkdir(parents=True, exist_ok=True)

# Exact Coulomb conversion: e / (4*pi*eps0 * 1 A^2) -> MV/cm
COULOMB_MV_CM_A2 = 1439.964547842567

# Fixed literature partial charges (zero kinetic fitting; net-neutral polar dipoles)
def atom_charge(resn: str, aname: str, q_mg: float = 2.0, charge_mode: str = "standard") -> float:
    r = resn.upper()
    a = aname.upper()
    if r == "MG":
        return q_mg
    if r == "KCX":
        # Carbamylated lysine: carbamate -COO- carries -1 total charge
        if a in ("OQ1", "OQ2"):
            return -0.5
        if a == "CX":
            return 0.0
        # Backbone neutral dipole
        if a == "C":
            return 0.51
        if a == "O":
            return -0.51
        if a == "N":
            return -0.30
        if a == "CA":
            return 0.30
        return 0.0
    # Standard peptide backbone net-neutral dipoles
    if a == "C":
        return 0.51
    if a == "O":
        return -0.51
    if a == "N":
        return -0.30
    if a == "CA":
        return 0.30
    if charge_mode == "monopole_only":
        if r == "ASP" and a in ("OD1", "OD2"):
            return -0.5
        if r == "GLU" and a in ("OE1", "OE2"):
            return -0.5
        if r == "LYS" and a == "NZ":
            return 1.0
        if r == "ARG" and a in ("NH1", "NH2"):
            return 0.5
        return 0.0
    # Sidechain formal charges + net-neutral polar dipoles
    if r == "ASP":
        return -0.5 if a in ("OD1", "OD2") else 0.0
    if r == "GLU":
        return -0.5 if a in ("OE1", "OE2") else 0.0
    if r == "LYS":
        return 1.0 if a == "NZ" else 0.0
    if r == "ARG":
        if a == "CZ":
            return 0.20
        if a in ("NH1", "NH2"):
            return 0.40
        return 0.0
    if r == "HIS":
        # Neutral HIS polar tautomer at pH ~8.0
        if a in ("ND1", "NE2"):
            return -0.35
        if a == "CE1":
            return 0.40
        if a in ("CD2", "CG"):
            return 0.15
        return 0.0
    if r == "ASN":
        if a == "OD1":
            return -0.50
        if a == "ND2":
            return 0.50
    if r == "GLN":
        if a == "OE1":
            return -0.50
        if a == "NE2":
            return 0.50
    if r in ("SER", "THR"):
        if a in ("OG", "OG1"):
            return -0.45
        if a == "CB":
            return 0.45
    if r == "TYR":
        if a == "OH":
            return -0.45
        if a == "CZ":
            return 0.45
    if r == "CYS":
        if a == "SG":
            return -0.25
        if a == "CB":
            return 0.25
    if r == "TRP":
        if a == "NE1":
            return -0.35
        if a in ("CD1", "CE2"):
            return 0.175
    if r == "MET":
        if a == "SD":
            return -0.20
        if a in ("CG", "CE"):
            return 0.10
    return 0.0


PANEL = [
    # (pdb, species_label, form_group, s4_match_substr, ligand, note)
    ("1BWV", "Galdieria partita", "Form ID", "Galdieria partita", "CAP", "Millennium #4 S benchmark (1 seq diff logged)"),
    ("8BDB", "Griffithsia monilis", "Form ID", "Griffithsia monilis", "CAP", "0-mut red algae"),
    ("5OYA", "Chaetoceros socialis", "Form ID", "Chaetoceros", "CAP", "0-mut diatom"),
    ("5MZ2", "Thalassiosira antarctica", "Form ID", "Thalassiosira", "CAP", "0-mut diatom"),
    ("5N9Z", "Thalassiosira hyalina", "Form ID", "Thalassiosira hyalina", "CAP", "0-mut diatom"),
    ("6FTL", "Skeletonema marinoi", "Form ID", "Skeletonema", "CAP", "0-mut diatom"),
    ("8RUC", "Spinacia oleracea", "Form IB", "Spinacia oleracea", "CAP", "0-mut C3 reference (TS analog)"),
    ("5IU0", "Arabidopsis thaliana", "Form IB", "Arabidopsis thaliana", "CAP", "0-mut C3 plant"),
    ("1WDD", "Oryza sativa", "Form IB", "Oryza sativa", "CAP", "0-mut C3 crop"),
    ("1GK8", "Chlamydomonas reinhardtii", "Form IB", "Chlamydomonas reinhardtii", "CAP", "0-mut green algae"),
    ("1RBL", "Synechococcus elongatus PCC 6301", "Form IB", "Synechococcus 6301", "CAP", "0-mut cyanobacterium"),
    ("3ZXW", "Thermosynechococcus vestitus BP-1", "Form IB", "Thermosynechococcus", "CAP", "0-mut thermophilic cyanobacterium"),
    ("5HQM", "Rhodopseudomonas palustris (Form I)", "Form IA/IC", "Rhodopseudomonas palustris", "CAP", "0-mut Form I"),
    ("5C2G", "Gallionella sp. GWS1B", "Form II", None, "CAP", "0-mut ultrafast Form II (Davidi 2020/McDonald 2025)"),
    ("9I27", "Rhodospirillum rubrum", "Form II", "Rhodospirillum rubrum", "CAP", "0-mut Form II"),
    ("4LF1", "Rhodopseudomonas palustris (Form II)", "Form II", "Rhodopseudomonas palustris", "CAP", "0-mut Form II"),
    ("5MAC", "Methanococcoides burtonii", "Form II/III", "Methanococcoides burtonii", "CAP", "0-mut archaeal Form II/III"),
    ("3A12", "Thermococcus kodakarensis", "Form III", "Thermococcus kodakaraensis", "CAP", "0-mut archaeal Form III"),
    ("1RCX", "Spinacia oleracea (RuBP ground state)", "Ground State", "Spinacia oleracea", "RUB", "Ground-state contrast vs 8RUC"),
]

EXCLUDED_CHIMERAS = [
    {"pdb": "9Q0R", "label": "Sorghum bicolor", "reason": "Chimeric: Arabidopsis thaliana rbcL (UniProt O03042) + heterologous rbcS (C5Y519)"},
    {"pdb": "9PVB", "label": "Nicotiana tabacum", "reason": "Chimeric: Arabidopsis thaliana rbcL (UniProt O03042) + heterologous rbcS (A0A1S3YFM5)"},
    {"pdb": "9PW5", "label": "Oryza sativa", "reason": "Chimeric: Arabidopsis thaliana rbcL (UniProt O03042) + heterologous rbcS (Q67UV8)"},
]

SOLVENT_EXCLUDE = {"HOH", "EDO", "GOL", "CL", "FMT", "BCT", "B3P", "SO4", "PO4", "PEG", "ACT", "DMS", "MPD", "NA", "K"}


def fetch_assembly_cif(pdb: str) -> Path:
    dest = CACHE / f"{pdb}-assembly1.cif.gz"
    if not dest.exists():
        import subprocess
        url = f"https://files.rcsb.org/download/{pdb}-assembly1.cif.gz"
        subprocess.run(["curl", "-sfL", url, "-o", str(dest)], check=True)
    return dest


def fetch_rcsb_metadata(pdb_ids: list[str]) -> dict[str, dict]:
    cache_meta = CACHE / "rcsb_graphql_meta.json"
    if cache_meta.exists():
        data = json.loads(cache_meta.read_text(encoding="utf-8"))["data"]["entries"]
    else:
        import subprocess
        gql = """query($ids: [String!]!) {
          entries(entry_ids: $ids) {
            rcsb_id
            rcsb_entry_info { resolution_combined }
            polymer_entities {
              rcsb_polymer_entity_container_identifiers { uniprot_ids auth_asym_ids }
              entity_poly { rcsb_mutation_count }
              rcsb_polymer_entity { pdbx_description }
              rcsb_entity_source_organism { ncbi_scientific_name }
            }
          }
        }"""
        payload = json.dumps({"query": gql, "variables": {"ids": pdb_ids}})
        proc = subprocess.run(
            ["curl", "-sfL", "-X", "POST", "https://data.rcsb.org/graphql",
             "-H", "Content-Type: application/json", "-d", payload],
            capture_output=True, text=True, check=True,
        )
        cache_meta.write_text(proc.stdout, encoding="utf-8")
        data = json.loads(proc.stdout)["data"]["entries"]
    out = {}
    for e in data:
        res = e["rcsb_entry_info"]["resolution_combined"]
        mut_notes = []
        mut_count = 0
        ups = []
        for pe in (e.get("polymer_entities") or []):
            ep = pe.get("entity_poly") or {}
            mc = ep.get("rcsb_mutation_count") or 0
            mut_count += mc
            if mc > 0:
                mut_notes.append(f"{pe['rcsb_polymer_entity']['pdbx_description'][:36]}: {mc} seq diff")
            ups.extend((pe.get("rcsb_polymer_entity_container_identifiers") or {}).get("uniprot_ids") or [])
        out[e["rcsb_id"]] = {
            "resolution_A": float(min(res)) if res else None,
            "mutation_count": int(mut_count),
            "mutation_notes": mut_notes,
            "uniprot_ids": sorted(set(ups)),
        }
    return out


def parse_mmcif_atoms(cif_gz: Path) -> list[dict]:
    """Parse first model of _atom_site loop from mmCIF gzip."""
    atoms = []
    cols = []
    in_atom_loop = False
    reading_rows = False
    idx_map = {}

    with gzip.open(cif_gz, "rt", encoding="utf-8", errors="ignore") as f:
        for raw in f:
            line = raw.strip()
            if not line:
                if reading_rows:
                    break
                continue
            if line == "loop_":
                if reading_rows:
                    break
                cols = []
                in_atom_loop = False
                continue
            if line.startswith("_atom_site."):
                in_atom_loop = True
                cols.append(line.split(".")[1])
                continue
            if in_atom_loop and not line.startswith("_"):
                if not reading_rows:
                    reading_rows = True
                    idx_map = {c: i for i, c in enumerate(cols)}
                if line.startswith("#"):
                    break
                parts = line.split()
                if len(parts) < len(cols):
                    continue
                grp = parts[idx_map["group_PDB"]]
                if grp not in ("ATOM", "HETATM"):
                    continue
                if "pdbx_PDB_model_num" in idx_map and parts[idx_map["pdbx_PDB_model_num"]] != "1":
                    continue
                alt = parts[idx_map["label_alt_id"]] if "label_alt_id" in idx_map else "."
                if alt not in (".", "?", "A"):
                    continue
                elem = parts[idx_map["type_symbol"]] if "type_symbol" in idx_map else ""
                if elem == "H":
                    continue
                try:
                    x = float(parts[idx_map["Cartn_x"]])
                    y = float(parts[idx_map["Cartn_y"]])
                    z = float(parts[idx_map["Cartn_z"]])
                    bfac = float(parts[idx_map["B_iso_or_equiv"]]) if "B_iso_or_equiv" in idx_map else 0.0
                except ValueError:
                    continue
                atoms.append({
                    "grp": grp,
                    "elem": elem,
                    "aname": parts[idx_map["label_atom_id"]].strip('"'),
                    "resn": parts[idx_map["label_comp_id"]].strip('"'),
                    "chain": parts[idx_map["label_asym_id"]],
                    "auth_chain": parts[idx_map.get("auth_asym_id", idx_map["label_asym_id"])],
                    "resi": parts[idx_map["auth_seq_id"]],
                    "xyz": np.array([x, y, z], dtype=float),
                    "bfac": bfac,
                })
    return atoms


def compute_field_and_efg(target: np.ndarray, coords: np.ndarray, charges: np.ndarray,
                          eps: float) -> tuple[np.ndarray, np.ndarray]:
    """Compute E (MV/cm) and traceless symmetric EFG tensor G (MV/(cm*A)) at target."""
    dvec = target[None, :] - coords  # r_0 - r_i (N, 3)
    r2 = np.sum(dvec ** 2, axis=1)
    r = np.sqrt(r2)
    mask = r > 1e-6
    dvec, r, r2, q = dvec[mask], r[mask], r2[mask], charges[mask]
    pref = COULOMB_MV_CM_A2 / eps
    E = np.sum((pref * q / (r ** 3))[:, None] * dvec, axis=0)
    # G_ab = dE_a / dr_b = pref * q * (delta_ab / r^3 - 3 r_a r_b / r^5)
    c1 = np.sum(pref * q / (r ** 3))
    G = np.eye(3) * c1 - 3.0 * np.einsum("n,na,nb->ab", pref * q / (r ** 5), dvec, dvec)
    return E, G


def analyze_structure(pdb: str, species: str, form: str, lig_name: str, note: str,
                      meta: dict, s4_lookup: dict) -> tuple[dict, list[dict] | None]:
    cif = fetch_assembly_cif(pdb)
    atoms = parse_mmcif_atoms(cif)
    if not atoms:
        return {"pdb": pdb, "status": "empty_cif"}, None

    # Group ligand instances by (chain, resi)
    lig_sites: dict[tuple[str, str], list[dict]] = {}
    for a in atoms:
        if a["resn"] == lig_name:
            lig_sites.setdefault((a["chain"], a["resi"]), []).append(a)
    if not lig_sites:
        return {"pdb": pdb, "status": f"missing_{lig_name}"}, None

    # Pick best-ordered active site (lowest mean ligand B-factor) containing C2 & C3 (& C for CAP)
    req_atoms = {"C2", "C3", "C", "O6", "O7", "O2", "O3"} if lig_name == "CAP" else {"C2", "C3", "O2", "O3"}
    candidates = []
    for key, l_atoms in lig_sites.items():
        amap = {a["aname"]: a for a in l_atoms}
        if req_atoms.issubset(amap.keys()):
            mean_b = float(np.mean([a["bfac"] for a in l_atoms]))
            candidates.append((mean_b, key, amap))
    if not candidates:
        return {"pdb": pdb, "status": f"incomplete_{lig_name}_atoms"}, None
    candidates.sort(key=lambda t: t[0])
    best_b, best_key, lig_map = candidates[0]

    # Build active-site local orthonormal frame
    C2 = lig_map["C2"]["xyz"]
    C3 = lig_map["C3"]["xyz"]
    if lig_name == "CAP":
        C_carb = lig_map["C"]["xyz"]
        O6 = lig_map["O6"]["xyz"]
        O7 = lig_map["O7"]["xyz"]
        target = 0.5 * (C2 + C_carb)
        u_coo = C_carb - C2
    else:
        # Ground-state RUB contrast: use C2 -> O2 as proxy reaction direction
        C_carb = C2
        O6 = lig_map["O2"]["xyz"]
        O7 = lig_map["O3"]["xyz"]
        target = C2
        u_coo = lig_map["O2"]["xyz"] - C2
    u_coo = u_coo / np.linalg.norm(u_coo)
    u_c2c3_raw = C3 - C2
    u_c2c3 = u_c2c3_raw / np.linalg.norm(u_c2c3_raw)

    # Identify protein + MG + KCX atoms (exclude target ligand and solvents)
    lig_id_set = set(id(a) for a in lig_sites[best_key])
    all_coords = np.array([a["xyz"] for a in atoms], dtype=float)
    dists_to_target = np.linalg.norm(all_coords - target[None, :], axis=1)

    # Identify MG ions near target
    mg_dists = [(dists_to_target[i], a) for i, a in enumerate(atoms) if a["resn"] == "MG"]
    mg_dists.sort(key=lambda t: t[0])
    mg_atom = mg_dists[0][1] if mg_dists and mg_dists[0][0] < 6.0 else None
    has_mg = mg_atom is not None

    # Check KCX near MG (or target)
    kcx_atoms = [a for i, a in enumerate(atoms) if a["resn"] == "KCX" and dists_to_target[i] < 8.0]
    has_kcx = len(kcx_atoms) > 0

    # Check L2 dimer interface: distinct protein label_asym_ids within 6.5 A of target
    chains_65 = sorted({a["chain"] for i, a in enumerate(atoms)
                        if a["grp"] == "ATOM" and dists_to_target[i] <= 6.5})
    is_dimer_complete = len(chains_65) >= 2

    # Key geometric coordinates (dielectric-independent!)
    d_mg_ocarb = None
    d_mg_o2 = None
    d_mg_o3 = None
    if has_mg:
        mg_xyz = mg_atom["xyz"]
        d_mg_ocarb = float(min(np.linalg.norm(mg_xyz - O6), np.linalg.norm(mg_xyz - O7)))
        d_mg_o2 = float(np.linalg.norm(mg_xyz - lig_map["O2"]["xyz"]))
        d_mg_o3 = float(np.linalg.norm(mg_xyz - lig_map["O3"]["xyz"]))

    # Loop 6 Lys(NZ) latch distance to carboxylate O6/O7
    lys_nz_dists = [
        float(min(np.linalg.norm(a["xyz"] - O6), np.linalg.norm(a["xyz"] - O7)))
        for i, a in enumerate(atoms)
        if a["resn"] == "LYS" and a["aname"] == "NZ" and dists_to_target[i] < 10.0
    ]
    d_loop6_lys = min(lys_nz_dists) if lys_nz_dists else None

    # Catalytic His(NE2/ND1) distance to C2/O2/O3
    his_dists = [
        float(min(np.linalg.norm(a["xyz"] - C2), np.linalg.norm(a["xyz"] - lig_map["O2"]["xyz"]), np.linalg.norm(a["xyz"] - lig_map["O3"]["xyz"])))
        for i, a in enumerate(atoms)
        if a["resn"] == "HIS" and a["aname"] in ("NE2", "ND1") and dists_to_target[i] < 10.0
    ]
    d_his = min(his_dists) if his_dists else None

    # Partner subunit residue closest to ligand target (Glu60' / Asn123' check)
    main_chain = None
    chain_counts = {}
    for i, a in enumerate(atoms):
        if a["grp"] == "ATOM" and dists_to_target[i] <= 6.5:
            chain_counts[a["chain"]] = chain_counts.get(a["chain"], 0) + 1
    if chain_counts:
        main_chain = max(chain_counts.items(), key=lambda t: t[1])[0]
    partner_dists = [
        float(np.linalg.norm(a["xyz"] - target))
        for i, a in enumerate(atoms)
        if a["grp"] == "ATOM" and a["chain"] != main_chain and dists_to_target[i] < 10.0
    ]
    d_partner = min(partner_dists) if partner_dists else None

    # Heavy atoms within 6 A (steric packing) and ordered waters within 5 A of O6/O7/C_carb
    n_heavy_6A = int(sum(
        1 for i, a in enumerate(atoms)
        if id(a) not in lig_id_set and a["resn"] not in SOLVENT_EXCLUDE and dists_to_target[i] <= 6.0
    ))
    n_water_5A = int(sum(
        1 for i, a in enumerate(atoms)
        if a["resn"] == "HOH" and min(np.linalg.norm(a["xyz"] - C_carb), np.linalg.norm(a["xyz"] - O6), np.linalg.norm(a["xyz"] - O7)) <= 5.0
    ))

    # Build filtered charged-environment arrays
    env_atoms = []
    env_dists = []
    for i, a in enumerate(atoms):
        if id(a) in lig_id_set:
            continue
        if a["resn"] in SOLVENT_EXCLUDE:
            continue
        if a["resn"] == lig_name and dists_to_target[i] < 8.0:
            continue
        env_atoms.append(a)
        env_dists.append(float(dists_to_target[i]))
    env_coords = np.array([a["xyz"] for a in env_atoms], dtype=float)
    env_dists_arr = np.array(env_dists, dtype=float)

    # Primary electrostatics (eps=4, q_Mg=+2.0, R=12 A, standard dipole+formal charges)
    def eval_es(eps: float, q_mg: float, r_cut: float, mode: str = "standard") -> dict:
        mask = env_dists_arr <= r_cut
        qs = np.array([atom_charge(a["resn"], a["aname"], q_mg=q_mg, charge_mode=mode)
                       for a, m in zip(env_atoms, mask) if m], dtype=float)
        cs = env_coords[mask]
        E, G = compute_field_and_efg(target, cs, qs, eps)
        Emag = float(np.linalg.norm(E))
        e_coo = float(np.dot(E, u_coo))
        e_c2c3 = float(np.dot(E, u_c2c3))
        g_coo = float(u_coo @ G @ u_coo)
        evals = np.linalg.eigvalsh(G)
        weyl_max = float(np.max(np.abs(evals)))
        ang_coo = float(math.degrees(math.acos(max(-1.0, min(1.0, e_coo / max(Emag, 1e-12))))))
        ang_c2c3 = float(math.degrees(math.acos(max(-1.0, min(1.0, e_c2c3 / max(Emag, 1e-12))))))
        return {
            "E_mag_MV_cm": Emag,
            "E_par_COO_MV_cm": e_coo,
            "E_par_C2C3_MV_cm": e_c2c3,
            "G_par_COO_MV_cmA": g_coo,
            "weyl_lambda_max_G": weyl_max,
            "angle_E_COO_deg": ang_coo,
            "angle_E_C2C3_deg": ang_c2c3,
            "orthogonality_ratio": float(e_coo / max(abs(e_c2c3), 1e-6)),
            "net_charge_in_shell": float(np.sum(qs)),
        }

    primary_es = eval_es(4.0, 2.0, 12.0, "standard")
    sens = {
        "eps2_q2_R12": eval_es(2.0, 2.0, 12.0, "standard"),
        "eps8_q2_R12": eval_es(8.0, 2.0, 12.0, "standard"),
        "eps4_q15_R12": eval_es(4.0, 1.5, 12.0, "standard"),
        "eps4_q2_R10": eval_es(4.0, 2.0, 10.0, "standard"),
        "eps4_q2_R15": eval_es(4.0, 2.0, 15.0, "standard"),
        "eps4_q2_R12_monopole_only": eval_es(4.0, 2.0, 12.0, "monopole_only"),
    }

    # Residue-level orthogonal sensitivity map for key scaffolds (4.5 - 12.0 A from target)
    sens_list = None
    if pdb in ("5C2G", "8RUC", "8BDB", "1BWV"):
        res_groups: dict[tuple[str, str, str], list[np.ndarray]] = {}
        for a, d in zip(env_atoms, env_dists):
            if a["grp"] == "ATOM" and a["resn"] not in ("KCX",):
                res_groups.setdefault((a["auth_chain"], a["resn"], a["resi"]), []).append(a["xyz"])
        sens_list = []
        for (ch, rn, ri), xyzs in res_groups.items():
            pts = np.array(xyzs, dtype=float)
            # Represent sidechain centroid (or all heavy atoms if <=2)
            cen = np.mean(pts, axis=0)
            dist_min = float(np.min(np.linalg.norm(pts - target[None, :], axis=1)))
            if not (4.5 <= dist_min <= 12.0):
                continue
            rvec = target - cen
            rnrm = float(np.linalg.norm(rvec))
            # Unit +1e perturbation sensitivity at eps=4 (MV/cm per +1e)
            dE_unit = (COULOMB_MV_CM_A2 / 4.0) * rvec / (rnrm ** 3)
            s_coo = float(np.dot(dE_unit, u_coo))
            s_c2c3 = float(np.dot(dE_unit, u_c2c3))
            # Also distance to active-site center & orthogonal selectivity metric
            # High |s_coo| with small |s_c2c3| (or opposite sign so raising E_coo relaxes E_c2c3)
            sens_list.append({
                "chain": ch,
                "resn": rn,
                "resi": ri,
                "min_dist_A": dist_min,
                "centroid_dist_A": rnrm,
                "s_E_COO_per_e": s_coo,
                "s_E_C2C3_per_e": s_c2c3,
                "s_mag_per_e": float(np.linalg.norm(dE_unit)),
                "current_formal_q": float(1.0 if rn in ("LYS","ARG") else (-1.0 if rn in ("ASP","GLU") else 0.0)),
                "orthogonal_ratio": float(abs(s_coo) / (abs(s_c2c3) + 1.0)),
                "is_same_chain_as_main": bool(any(a["auth_chain"] == ch and a["chain"] == main_chain for a in env_atoms[:200])),
            })
        sens_list.sort(key=lambda d: -abs(d["s_E_COO_per_e"]) / (abs(d["s_E_C2C3_per_e"]) + 1.5))

    # Match kinetics
    kin = s4_lookup.get(pdb)
    rec = {
        "pdb": pdb,
        "status": "ok",
        "species": species,
        "form": form,
        "ligand": lig_name,
        "note": note,
        "resolution_A": meta.get("resolution_A"),
        "mutation_count": meta.get("mutation_count"),
        "mutation_notes": meta.get("mutation_notes"),
        "uniprot_ids": meta.get("uniprot_ids"),
        "n_lig_sites": len(lig_sites),
        "best_site_chain": best_key[0],
        "best_site_mean_B": best_b,
        "has_MG": has_mg,
        "has_KCX": has_kcx,
        "dimer_chains_within_6_5A": chains_65,
        "is_dimer_complete": is_dimer_complete,
        "geometry": {
            "d_Mg_Ocarb_A": d_mg_ocarb,
            "d_Mg_O2_A": d_mg_o2,
            "d_Mg_O3_A": d_mg_o3,
            "d_Loop6_Lys_Ocarb_A": d_loop6_lys,
            "d_His_cat_A": d_his,
            "d_partner_subunit_A": d_partner,
            "n_heavy_6A": n_heavy_6A,
            "n_water_5A": n_water_5A,
            "angle_COO_C2C3_deg": float(math.degrees(math.acos(max(-1.0, min(1.0, float(np.dot(u_coo, u_c2c3))))))),
        },
        "electrostatics_primary": primary_es,
        "electrostatics_sensitivity": sens,
        "kinetics": kin,
    }
    return rec, sens_list


def make_figure_4(wt_rows: list[dict], corr_S: dict, gs_pair: dict) -> None:
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 8.0,
        "axes.spines.top": False,
        "axes.spines.right": False,
    })
    fig, axes = plt.subplots(1, 3, figsize=(11.8, 3.75), dpi=200)
    fig.subplots_adjust(wspace=0.33, left=0.065, right=0.98, top=0.82, bottom=0.18)

    fcolors = {
        "Form ID": "#9333EA",
        "Form IB": "#16A34A",
        "Form IA/IC": "#4F46E5",
        "Form II": "#DC2626",
        "Form II/III": "#334155",
        "Form III": "#64748B",
    }

    # Panel A: Active-site E_par_COO vs log10(S_C/O)
    ax = axes[0]
    paired = [r for r in wt_rows if r.get("kinetics") and r["kinetics"].get("S_CO") is not None]
    label_offsets_a = {
        "1BWV": (4, 2), "8BDB": (4, 2), "8RUC": (4, 3), "1RBL": (-18, -9),
        "5C2G": (4, -6), "9I27": (4, 2), "4LF1": (4, 2), "5MAC": (4, 2),
        "3A12": (4, -6), "1WDD": (-22, 4),
    }
    for r in paired:
        c = fcolors.get(r["form"], "#555555")
        ax.scatter(r["electrostatics_primary"]["E_par_COO_MV_cm"], r["kinetics"]["S_CO"],
                   s=48, color=c, edgecolors="white", linewidths=0.5, zorder=4)
        if r["pdb"] in label_offsets_a:
            dx, dy = label_offsets_a[r["pdb"]]
            ax.annotate(r["pdb"], (r["electrostatics_primary"]["E_par_COO_MV_cm"], r["kinetics"]["S_CO"]),
                        fontsize=5.7, xytext=(dx, dy), textcoords="offset points", alpha=0.9)
    ax.set_yscale("log")
    ax.set_xlabel("$E_{\\parallel,\\mathrm{COO}}$ (MV/cm, ε=4, R=12 Å)")
    ax.set_ylabel("Specificity $S_{C/O}$")
    stat_e = corr_S.get("E_par_COO_MV_cm", {})
    ax.set_title(f"A. Carboxyl Field vs $S_{{C/O}}$ (ρ={stat_e.get('spearman_rho', 0):+.2f})", fontweight="bold", fontsize=8.8)
    # Compact form legend
    for fm, col in fcolors.items():
        if any(r["form"] == fm for r in paired):
            ax.scatter([], [], color=col, s=30, label=fm)
    ax.legend(frameon=False, fontsize=5.8, loc="best", ncol=2)
    ax.grid(True, alpha=0.2)

    # Panel B: Field Decomposition (E_par_COO vs E_par_C2C3) — Orthogonality Map!
    ax = axes[1]
    for r in wt_rows:
        c = fcolors.get(r["form"], "#555555")
        es = r["electrostatics_primary"]
        ax.scatter(es["E_par_C2C3_MV_cm"], es["E_par_COO_MV_cm"], s=46, color=c, edgecolors="white", lw=0.5, zorder=4)
        label_offsets_b = {
            "1BWV": (4, 2), "8BDB": (-22, 4), "8RUC": (4, 2), "5C2G": (-22, -8),
            "9I27": (-20, -6), "3A12": (-16, 4), "5MAC": (4, -5), "1RBL": (4, 2),
        }
        if r["pdb"] in label_offsets_b:
            dx, dy = label_offsets_b[r["pdb"]]
            ax.annotate(r["pdb"], (es["E_par_C2C3_MV_cm"], es["E_par_COO_MV_cm"]),
                        fontsize=5.7, xytext=(dx, dy), textcoords="offset points")
    ax.axhline(0, color="gray", ls=":", lw=0.8)
    ax.axvline(0, color="gray", ls=":", lw=0.8)
    ax.set_xlabel("$E_{\\parallel,C2\\text{–}C3}$ (cleavage axis, MV/cm)")
    ax.set_ylabel("$E_{\\parallel,\\mathrm{COO}}$ (addition axis, MV/cm)")
    ax.set_title("B. Field Axis Coupling (Thm. 3)", fontweight="bold", fontsize=8.8)
    ax.grid(True, alpha=0.2)

    # Panel C: Ground-State (1RCX RuBP) vs Transition-State (8RUC 2-CABP) + Feature Correlations
    ax = axes[2]
    keys = ["E_par_COO_MV_cm", "E_mag_MV_cm", "G_par_COO_MV_cmA", "d_Mg_Ocarb_A", "d_Loop6_Lys_Ocarb_A", "n_heavy_6A"]
    lbls = ["E∥ COO", "|E|", "G∥ COO", "d(Mg–O)", "d(Lys6–O)", "Pack 6Å"]
    rhos = [corr_S.get(k, {}).get("spearman_rho", 0.0) for k in keys]
    cols = ["#0B3954" if v >= 0 else "#C84B31" for v in rhos]
    bars = ax.barh(lbls, rhos, color=cols, alpha=0.88, height=0.58)
    ax.axvline(0, color="black", lw=0.9)
    ax.set_xlim(-1.05, 1.05)
    ax.invert_yaxis()
    ax.set_xlabel("Spearman ρ with $\\log_{10} S_{C/O}$")
    ax.set_title("C. Zero-Fit Structural Correlates", fontweight="bold", fontsize=8.8)
    for b, v in zip(bars, rhos):
        ha = "left" if v >= 0 else "right"
        off = 0.03 if v >= 0 else -0.03
        ax.text(v + off, b.get_y() + b.get_height()/2, f"{v:+.2f}", ha=ha, va="center", fontsize=6.6, fontweight="bold")
    if gs_pair:
        ax.text(0.98, 0.04,
                f"1RCX→8RUC:\n|E| {gs_pair['E_mag_1RCX']:.0f}→{gs_pair['E_mag_8RUC']:.0f} MV/cm",
                transform=ax.transAxes, ha="right", va="bottom", fontsize=5.9,
                bbox=dict(boxstyle="round,pad=0.22", fc="#F1F5F9", ec="#0B3954", lw=0.7))
    ax.grid(True, axis="x", alpha=0.2)

    fig.suptitle(f"Biological-Assembly 3D Electrostatics Across Carbamylated Forms I–III (n={len(wt_rows)} WT CAP+MG+KCX)",
                 fontweight="bold", fontsize=9.8, y=0.96)
    fig.savefig(FIGURES / "F4_pdb_active_site_electrostatics_and_coordinates.svg")
    fig.savefig(FIGURES / "F4_pdb_active_site_electrostatics_and_coordinates.pdf")
    plt.close(fig)


def main() -> None:
    df_all = pd.read_csv(DATA / "DatasetS4_RubiscoKineticsFull_Merged.csv")
    wt_df = df_all[(df_all["use"] == 1) & (df_all["mutant"] == 0)].copy()
    wt_df["vC"] = pd.to_numeric(wt_df["vC"], errors="coerce")
    wt_df["S"] = pd.to_numeric(wt_df["S"], errors="coerce")
    wt_df["KC"] = pd.to_numeric(wt_df["KC"], errors="coerce")
    wt_df["temp_C"] = pd.to_numeric(wt_df["temp_C"], errors="coerce")
    wt_df = wt_df[wt_df["temp_C"] == 25.0].copy()

    s4_lookup = {}
    for pdb, sp_lbl, form, substr, lig, note in PANEL:
        if pdb == "5C2G":
            s4_lookup[pdb] = {"S_CO": 10.0, "kcat_C": 25.8, "KC_uM": None, "source": "Davidi 2020/McDonald 2025 (GWS1B)"}
            continue
        if substr is None:
            s4_lookup[pdb] = None
            continue
        sub = wt_df[wt_df["species"].str.contains(substr, case=False, na=False)]
        if pdb == "5HQM":
            sub = sub[sub["isoform"].astype(str) == "1"]
        elif pdb == "4LF1":
            sub = sub[sub["isoform"].astype(str) == "2"]
        if len(sub) == 0:
            s4_lookup[pdb] = None
        else:
            s_med = float(sub["S"].dropna().median()) if sub["S"].notna().any() else None
            v_med = float(sub["vC"].dropna().median()) if sub["vC"].notna().any() else None
            k_med = float(sub["KC"].dropna().median()) if sub["KC"].notna().any() else None
            s4_lookup[pdb] = {"S_CO": s_med, "kcat_C": v_med, "KC_uM": k_med, "n_s4_rows": int(len(sub)), "source": "DatasetS4"}

    meta_map = fetch_rcsb_metadata([p[0] for p in PANEL])

    results_list = []
    second_shell = {}
    for pdb, sp_lbl, form, substr, lig, note in PANEL:
        rec, s_list = analyze_structure(pdb, sp_lbl, form, lig, note, meta_map.get(pdb, {}), s4_lookup)
        results_list.append(rec)
        if s_list is not None:
            second_shell[pdb] = {"species": sp_lbl, "form": form, "residues": s_list}
        es = rec.get("electrostatics_primary", {})
        g = rec.get("geometry", {})
        print(f"  {pdb} | {form:11s} | res={rec.get('resolution_A')} | mut={rec.get('mutation_count')} | dimer={rec.get('is_dimer_complete')} | MG={rec.get('has_MG')} KCX={rec.get('has_KCX')} | |E|={es.get('E_mag_MV_cm',0):6.1f} E_COO={es.get('E_par_COO_MV_cm',0):+6.1f} E_C2C3={es.get('E_par_C2C3_MV_cm',0):+6.1f} | dMgO={g.get('d_Mg_Ocarb_A')} dLys6={g.get('d_Loop6_Lys_Ocarb_A')}")

    wt_rows = [r for r in results_list if r["status"] == "ok" and r["ligand"] == "CAP"]
    gs_row = next((r for r in results_list if r["pdb"] == "1RCX" and r["status"] == "ok"), None)
    ts_row = next((r for r in results_list if r["pdb"] == "8RUC" and r["status"] == "ok"), None)

    gs_pair = None
    if gs_row and ts_row:
        gs_pair = {
            "E_mag_1RCX": gs_row["electrostatics_primary"]["E_mag_MV_cm"],
            "E_mag_8RUC": ts_row["electrostatics_primary"]["E_mag_MV_cm"],
            "E_par_COO_1RCX": gs_row["electrostatics_primary"]["E_par_COO_MV_cm"],
            "E_par_COO_8RUC": ts_row["electrostatics_primary"]["E_par_COO_MV_cm"],
            "d_Loop6_Lys_1RCX": gs_row["geometry"]["d_Loop6_Lys_Ocarb_A"],
            "d_Loop6_Lys_8RUC": ts_row["geometry"]["d_Loop6_Lys_Ocarb_A"],
            "n_heavy_6A_1RCX": gs_row["geometry"]["n_heavy_6A"],
            "n_heavy_6A_8RUC": ts_row["geometry"]["n_heavy_6A"],
        }

    # Correlate zero-fit structural/electrostatic features against log10(S_CO) & log10(kcat_C)
    features = [
        ("E_par_COO_MV_cm", lambda r: r["electrostatics_primary"]["E_par_COO_MV_cm"]),
        ("E_par_C2C3_MV_cm", lambda r: r["electrostatics_primary"]["E_par_C2C3_MV_cm"]),
        ("E_mag_MV_cm", lambda r: r["electrostatics_primary"]["E_mag_MV_cm"]),
        ("G_par_COO_MV_cmA", lambda r: r["electrostatics_primary"]["G_par_COO_MV_cmA"]),
        ("weyl_lambda_max_G", lambda r: r["electrostatics_primary"]["weyl_lambda_max_G"]),
        ("orthogonality_ratio", lambda r: r["electrostatics_primary"]["orthogonality_ratio"]),
        ("net_charge_in_shell", lambda r: r["electrostatics_primary"]["net_charge_in_shell"]),
        ("d_Mg_Ocarb_A", lambda r: r["geometry"]["d_Mg_Ocarb_A"]),
        ("d_Loop6_Lys_Ocarb_A", lambda r: r["geometry"]["d_Loop6_Lys_Ocarb_A"]),
        ("d_His_cat_A", lambda r: r["geometry"]["d_His_cat_A"]),
        ("n_heavy_6A", lambda r: r["geometry"]["n_heavy_6A"]),
        ("n_water_5A", lambda r: r["geometry"]["n_water_5A"]),
    ]

    # Exclude non-carbamylated depositions (KCX=False, e.g. 1RBL unmodified LYS 201) from ALL electrostatic regressions
    es_rows = [r for r in wt_rows if r["has_KCX"] and r["has_MG"]]
    non_kcx = [
        {"pdb": r["pdb"], "species": r["species"], "reason": "Unmodified active-site LYS (KCX=False) in deposited coordinates"}
        for r in wt_rows if not r["has_KCX"]
    ]

    def calc_corrs(target_key: str) -> dict:
        out = {}
        for fname, fn in features:
            xs, ys = [], []
            for r in es_rows:
                kin = r.get("kinetics")
                if not kin or kin.get(target_key) is None:
                    continue
                xv = fn(r)
                if xv is None or not math.isfinite(xv):
                    continue
                xs.append(float(xv))
                ys.append(math.log10(float(kin[target_key])))
            if len(xs) >= 5:
                rp, pp = stats.pearsonr(xs, ys)
                rs, ps = stats.spearmanr(xs, ys)
                out[fname] = {"n": len(xs), "pearson_r": float(rp), "p_pearson": float(pp), "spearman_rho": float(rs), "p_spearman": float(ps)}
        return out

    corr_S = calc_corrs("S_CO")
    corr_k = calc_corrs("kcat_C")

    # Sensitivity check on carbamylated (KCX=True) panel only
    sens_corr_S = {}
    for skey in ["eps2_q2_R12", "eps8_q2_R12", "eps4_q15_R12", "eps4_q2_R10", "eps4_q2_R15", "eps4_q2_R12_monopole_only"]:
        xs, ys = [], []
        for r in es_rows:
            kin = r.get("kinetics")
            if kin and kin.get("S_CO") is not None:
                xs.append(r["electrostatics_sensitivity"][skey]["E_par_COO_MV_cm"])
                ys.append(math.log10(kin["S_CO"]))
        if len(xs) >= 5:
            rs, ps = stats.spearmanr(xs, ys)
            sens_corr_S[skey] = {"n": len(xs), "spearman_rho": float(rs), "p_spearman": float(ps)}

    # LOOCV ridge predictability of log10(S_CO) on clean carbamylated panel
    paired_S = [r for r in es_rows if r.get("kinetics") and r["kinetics"].get("S_CO") is not None
                and r["geometry"]["d_Mg_Ocarb_A"] is not None]
    loocv_S = None
    if len(paired_S) >= 8:
        X = np.array([
            [
                r["electrostatics_primary"]["E_par_COO_MV_cm"],
                r["electrostatics_primary"]["E_par_C2C3_MV_cm"],
                r["electrostatics_primary"]["G_par_COO_MV_cmA"],
                r["geometry"]["d_Mg_Ocarb_A"],
                r["geometry"]["n_heavy_6A"],
            ]
            for r in paired_S
        ], dtype=float)
        y = np.array([math.log10(r["kinetics"]["S_CO"]) for r in paired_S], dtype=float)
        preds = np.zeros_like(y)
        for i in range(len(y)):
            m = np.arange(len(y)) != i
            mu, sd = X[m].mean(axis=0), X[m].std(axis=0) + 1e-8
            Xt = (X[m] - mu) / sd
            Xv = (X[i:i+1] - mu) / sd
            ym = y[m].mean()
            w = np.linalg.solve(Xt.T @ Xt + 2.0 * np.eye(Xt.shape[1]), Xt.T @ (y[m] - ym))
            preds[i] = ym + float((Xv @ w).item())
        r2_cv = float(1.0 - np.sum((y - preds) ** 2) / np.sum((y - y.mean()) ** 2))
        rc, pc = stats.pearsonr(y, preds)
        loocv_S = {"n": len(y), "r2_loocv": r2_cv, "pearson_r": float(rc), "p": float(pc)}

    # Save compact outputs (raw CIFs remain in .cache_pdb/ and are deleted before commit)
    panel_compact = {
        "n_structures_ok": len(results_list),
        "n_wt_CAP_structures": len(wt_rows),
        "chimera_exclusions": EXCLUDED_CHIMERAS,
        "structures": results_list,
    }
    (DATA / "rubisco_pdb_active_site_panel.json").write_text(json.dumps(panel_compact, indent=2), encoding="utf-8")
    (DATA / "rubisco_second_shell_sensitivities.json").write_text(json.dumps(second_shell, indent=2), encoding="utf-8")

    out = {
        "module": "module4_pdb_active_site_electrostatics",
        "n_structures_total": len(results_list),
        "n_wt_CAP_ok": len(wt_rows),
        "n_carbamylated_regression_panel": len(paired_S),
        "dimer_complete_count": int(sum(1 for r in wt_rows if r["is_dimer_complete"])),
        "mg_present_count": int(sum(1 for r in wt_rows if r["has_MG"])),
        "kcx_present_count": int(sum(1 for r in wt_rows if r["has_KCX"])),
        "chimera_exclusions": EXCLUDED_CHIMERAS,
        "non_carbamylated_exclusions": non_kcx,
        "ground_vs_ts_1RCX_8RUC": gs_pair,
        "correlations_vs_log10_S": corr_S,
        "correlations_vs_log10_kcat": corr_k,
        "sensitivity_E_COO_vs_log10_S": sens_corr_S,
        "loocv_zero_fit_ridge_log10_S": loocv_S,
        "per_structure_summary": [
            {
                "pdb": r["pdb"], "species": r["species"], "form": r["form"],
                "resolution_A": r["resolution_A"], "mutation_count": r["mutation_count"],
                "is_dimer_complete": r["is_dimer_complete"], "has_MG": r["has_MG"], "has_KCX": r["has_KCX"],
                "E_mag_MV_cm": r["electrostatics_primary"]["E_mag_MV_cm"],
                "E_par_COO_MV_cm": r["electrostatics_primary"]["E_par_COO_MV_cm"],
                "E_par_C2C3_MV_cm": r["electrostatics_primary"]["E_par_C2C3_MV_cm"],
                "G_par_COO_MV_cmA": r["electrostatics_primary"]["G_par_COO_MV_cmA"],
                "d_Mg_Ocarb_A": r["geometry"]["d_Mg_Ocarb_A"],
                "d_Loop6_Lys_Ocarb_A": r["geometry"]["d_Loop6_Lys_Ocarb_A"],
                "n_heavy_6A": r["geometry"]["n_heavy_6A"],
                "S_CO": r["kinetics"]["S_CO"] if r["kinetics"] else None,
                "kcat_C": r["kinetics"]["kcat_C"] if r["kinetics"] else None,
            }
            for r in wt_rows
        ],
    }
    (RESULTS / "module4_pdb_active_site_electrostatics.json").write_text(
        json.dumps(out, indent=2, allow_nan=False), encoding="utf-8"
    )
    make_figure_4([r for r in es_rows], corr_S, gs_pair)

    print("Module 4 complete:")
    print(f"  WT CAP OK={len(wt_rows)}, dimer_complete={out['dimer_complete_count']}/{len(wt_rows)}, MG={out['mg_present_count']}/{len(wt_rows)}, KCX={out['kcx_present_count']}/{len(wt_rows)}")
    print(f"  1RCX->8RUC: {gs_pair}")
    print(f"  Top correlations vs log10(S_CO):")
    for k, v in sorted(corr_S.items(), key=lambda t: -abs(t[1]["spearman_rho"]))[:6]:
        print(f"    {k:22s}: rho={v['spearman_rho']:+.3f} (p={v['p_spearman']:.3g}, n={v['n']})")
    print(f"  LOOCV ridge log10(S): {loocv_S}")


if __name__ == "__main__":
    main()
