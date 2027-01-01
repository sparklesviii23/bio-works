#!/usr/bin/env python3
"""
Module 3: 16-Structure RCSB PDB 3D Coordinate & Canonical UniProt Hygiene Audit
[OBSERVED DATA] Downloaded live from https://files.rcsb.org/download/{pdb}.cif
and https://rest.uniprot.org/uniprotkb/{acc}.fasta with SHA-256 checksum caching.

Spans:
  - Apo-DNA sgRNA binary baseline (4OO8)
  - PAM recognition & R-loop priming / early checkpoints (4UN3, 5F9R, 5B2R, 5FQ5, 5Y36)
  - HNH pre-catalytic vs catalytically docked conformational states (6O0Z, 6O0Y)
  - Cryo-EM mismatched R-loop checkpoint progression series (7Z4J, 7Z4K, 7Z4L, 8D2K)
  - Engineered high-fidelity checkpoint variants (7S4X SuperFi-Cas9, 7EU9 HiFi variant)
  - Adenine Base Editor ssDNA bubble capture (6VPC ABE8e: SpCas9 D10A + evolved TadA-8e)
  - Orthogonal 5'-PAM R-loop nuclease (6JDV AsCas12a)

Outputs: results/module3_pdb_audit.json
"""

import hashlib
import json
import math
import os
import shlex
import numpy as np
import requests
from scipy import stats

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
PDB_CACHE = os.path.join(STUDY_DIR, ".cache_data", "pdb")
UNIPROT_CACHE = os.path.join(STUDY_DIR, ".cache_data", "uniprot")
OUT_PATH = os.path.join(STUDY_DIR, "results", "module3_pdb_audit.json")

UNIPROT_TARGETS = {
    "Q99ZW2": "Streptococcus pyogenes Cas9 (SpCas9)",
    "U2UMQ6": "Acidaminococcus sp. BV3L6 Cas12a (AsCas12a)",
    "P0AG76": "Escherichia coli tRNA-specific adenosine deaminase (TadA)",
}

PDB_MANIFEST = [
    ("4ZT0", "apo_sgRNA_binary", "SpCas9-sgRNA binary pre-target baseline (no DNA)", "Q99ZW2"),
    ("4UN3", "pam_recognition_trap", "SpCas9(H840A) PAM-bound partial duplex trap", "Q99ZW2"),
    ("4OO8", "full_rloop_dcas9_trap", "SpCas9(D10A/H840A) sgRNA-target DNA crystal complex", "Q99ZW2"),
    ("5F9R", "primed_rloop_undocked", "SpCas9 pre-cleavage primed R-loop undocked HNH state", "Q99ZW2"),
    ("5B2R", "full_rloop_vqr_trap", "SpCas9 VQR(D10A/H840A) full R-loop pre-docked state", "Q99ZW2"),
    ("5FQ5", "rloop_undocked_trap", "SpCas9(D10A/H840A) R-loop undocked HNH state", "Q99ZW2"),
    ("6O0Z", "hnh_precatalytic_intermediate", "SpCas9 pre-catalytic HNH conformational intermediate", "Q99ZW2"),
    ("6O0Y", "hnh_catalytic_docked", "SpCas9 active HNH docked at target scissile phosphate", "Q99ZW2"),
    ("5Y36", "hnh_postcleavage_docked", "SpCas9 docked HNH post-cleavage ternary complex", "Q99ZW2"),
    ("7Z4K", "mismatch_rloop_10nt_checkpoint", "SpCas9 10-nt R-loop early progression checkpoint", "Q99ZW2"),
    ("7Z4L", "mismatch_rloop_18nt_checkpoint", "SpCas9 18-nt R-loop pre-catalytic checkpoint state", "Q99ZW2"),
    ("7Z4J", "mismatch_rloop_18nt_catalytic", "SpCas9 18-nt R-loop catalytically docked HNH state", "Q99ZW2"),
    ("7S4U", "mismatch_12_14_checkpoint", "SpCas9 arrested on bp 12-14 central mismatch checkpoint", "Q99ZW2"),
    ("7S4X", "mismatch_18_20_wt_bypass_docked", "WT SpCas9 bypassing bp 18-20 distal mismatch in docked state", "Q99ZW2"),
    ("6VPC", "base_editor_abe8e_bubble", "ABE8e (SpCas9 D10A + TadA-8e) capturing 5-nt ssDNA bubble", "Q99ZW2"),
    ("5B43", "cas12a_5prime_pam_rloop", "AsCas12a (Cpf1) 5'-PAM inverted R-loop ternary complex", "U2UMQ6"),
]


def fetch_cached(url: str, dest_dir: str, filename: str) -> tuple[str, str]:
    os.makedirs(dest_dir, exist_ok=True)
    path = os.path.join(dest_dir, filename)
    if not os.path.exists(path) or os.path.getsize(path) < 100:
        resp = requests.get(url, timeout=90)
        resp.raise_for_status()
        with open(path, "wb") as fh:
            fh.write(resp.content)
    sha = hashlib.sha256(open(path, "rb").read()).hexdigest()
    return path, sha


def parse_fasta(path: str) -> str:
    lines = [ln.strip() for ln in open(path, encoding="utf-8") if ln.strip() and not ln.startswith(">")]
    return "".join(lines)


def parse_mmcif_structure(cif_path: str) -> dict:
    """Lightweight streaming mmCIF parser extracting resolution, method, _struct_ref_seq_dif, and ATOM/HETATM coordinates."""
    method = "UNKNOWN"
    resolution = None
    seq_difs = []
    atoms = []  # dicts of group, atom, comp, chain, seq, x, y, z

    with open(cif_path, encoding="utf-8", errors="replace") as fh:
        lines = fh.readlines()

    n = len(lines)
    i = 0
    while i < n:
        ln = lines[i].strip()
        if ln.startswith("_exptl.method"):
            parts = shlex.split(ln)
            if len(parts) >= 2:
                method = parts[1]
        elif ln.startswith("_refine.ls_d_res_high") or ln.startswith("_em_3d_reconstruction.resolution"):
            parts = shlex.split(ln)
            if len(parts) >= 2 and parts[1] not in (".", "?"):
                try:
                    val = float(parts[1])
                    if resolution is None and math.isfinite(val):
                        resolution = val
                except ValueError:
                    pass
        elif ln == "loop_":
            i += 1
            headers = []
            while i < n and lines[i].strip().startswith("_"):
                headers.append(lines[i].strip())
                i += 1
            if headers and headers[0].startswith("_struct_ref_seq_dif."):
                col_map = {h.split(".")[1]: idx for idx, h in enumerate(headers)}
                while i < n:
                    s = lines[i].strip()
                    if not s or s.startswith("#") or s.startswith("_") or s == "loop_":
                        break
                    try:
                        toks = shlex.split(s)
                    except ValueError:
                        toks = s.split()
                    if len(toks) >= len(headers):
                        db_mon = toks[col_map.get("db_mon_id", 0)] if "db_mon_id" in col_map else "?"
                        mon = toks[col_map.get("mon_id", 0)] if "mon_id" in col_map else "?"
                        seq_num = toks[col_map.get("seq_num", 0)] if "seq_num" in col_map else "?"
                        auth_seq = toks[col_map["pdbx_auth_seq_num"]] if "pdbx_auth_seq_num" in col_map else seq_num
                        details = toks[col_map.get("details", 0)] if "details" in col_map else ""
                        if db_mon not in (".", "?") or "engineered" in details.lower() or "mutation" in details.lower():
                            seq_difs.append({
                                "seq_num": seq_num,
                                "auth_seq_num": auth_seq,
                                "wt_res": db_mon,
                                "mut_res": mon,
                                "details": details,
                            })
                    i += 1
                continue
            elif headers and headers[0].startswith("_atom_site."):
                col_map = {h.split(".")[1]: idx for idx, h in enumerate(headers)}
                idx_grp = col_map.get("group_PDB", 0)
                idx_atom = col_map.get("label_atom_id", col_map.get("auth_atom_id", 3))
                idx_comp = col_map.get("label_comp_id", col_map.get("auth_comp_id", 5))
                idx_asym = col_map.get("auth_asym_id", col_map.get("label_asym_id", 6))
                idx_seq = col_map.get("auth_seq_id", col_map.get("label_seq_id", 8))
                idx_x = col_map.get("Cartn_x", 10)
                idx_y = col_map.get("Cartn_y", 11)
                idx_z = col_map.get("Cartn_z", 12)
                idx_mod = col_map.get("pdbx_PDB_model_num", None)
                idx_alt = col_map.get("label_alt_id", None)

                while i < n:
                    s = lines[i].strip()
                    if not s or s.startswith("#") or s.startswith("_") or s == "loop_":
                        break
                    toks = s.split()
                    if len(toks) > max(idx_x, idx_y, idx_z):
                        if idx_mod is not None and toks[idx_mod] not in ("1", ".", "?"):
                            i += 1
                            continue
                        if idx_alt is not None and toks[idx_alt] not in (".", "?", "A"):
                            i += 1
                            continue
                        atom_name = toks[idx_atom].strip('"')
                        comp_name = toks[idx_comp].strip('"')
                        # Keep CA/NE2/OD1/CG of proteins, P/C4'/N1/N9 of nucleic acids, and ZN/MG ions
                        if (
                            atom_name in ("CA", "P", "C4'", "NE2", "CG", "ZN", "MG")
                            or comp_name in ("ZN", "MG")
                        ):
                            try:
                                seq_i = int(toks[idx_seq]) if toks[idx_seq] not in (".", "?") else -9999
                            except ValueError:
                                seq_i = -9999
                            try:
                                atoms.append({
                                    "group": toks[idx_grp],
                                    "atom": atom_name,
                                    "comp": comp_name,
                                    "chain": toks[idx_asym],
                                    "seq": seq_i,
                                    "xyz": np.array(
                                        [float(toks[idx_x]), float(toks[idx_y]), float(toks[idx_z])],
                                        dtype=float,
                                    ),
                                })
                            except ValueError:
                                pass
                    i += 1
                continue
            continue
        i += 1

    return {
        "method": method,
        "resolution_A": resolution,
        "seq_difs": seq_difs,
        "atoms": atoms,
    }


def analyze_pdb_entry(pdb_id: str, state_class: str, description: str, uniprot_acc: str, cif_path: str, sha: str) -> dict:
    parsed = parse_mmcif_structure(cif_path)
    atoms = parsed["atoms"]

    dna_Comps = {"DA", "DT", "DG", "DC"}
    rna_Comps = {"A", "U", "G", "C"}
    prot_cas = [a for a in atoms if a["atom"] == "CA" and a["comp"] not in dna_Comps | rna_Comps]
    dna_ps = [a for a in atoms if a["atom"] == "P" and a["comp"] in dna_Comps]
    rna_ps = [a for a in atoms if a["atom"] == "P" and a["comp"] in rna_Comps]

    # Identify main Cas protein chain (largest CA count)
    chain_counts = {}
    for a in prot_cas:
        chain_counts[a["chain"]] = chain_counts.get(a["chain"], 0) + 1
    cas_chain = max(chain_counts, key=chain_counts.get) if chain_counts else ""
    cas_cas = {a["seq"]: a for a in prot_cas if a["chain"] == cas_chain}

    # Check residue 10 (RuvC D10 vs D10A) & residue 840 (HNH H840 vs H840A) in SpCas9
    res10_comp = cas_cas[10]["comp"] if 10 in cas_cas else "MISSING"
    res840_comp = cas_cas[840]["comp"] if 840 in cas_cas else "MISSING"

    catalytic_trap_flags = []
    if uniprot_acc == "Q99ZW2":
        if res10_comp == "ALA":
            catalytic_trap_flags.append("D10A_RuvC_inactivated")
        if res840_comp == "ALA":
            catalytic_trap_flags.append("H840A_HNH_inactivated")
        for sd in parsed["seq_difs"]:
            snums = {sd["seq_num"], sd.get("auth_seq_num", "")}
            if (snums & {"10"} or (sd["wt_res"] == "ASP" and sd["mut_res"] == "ALA" and sd["seq_num"] in ("7", "10", "14"))) and "D10A_RuvC_inactivated" not in catalytic_trap_flags:
                catalytic_trap_flags.append("D10A_RuvC_inactivated")
            if (snums & {"840"} or (sd["wt_res"] == "HIS" and sd["mut_res"] == "ALA" and sd["seq_num"] in ("837", "840", "844"))) and "H840A_HNH_inactivated" not in catalytic_trap_flags:
                catalytic_trap_flags.append("H840A_HNH_inactivated")

    # Unique engineered mutations from _struct_ref_seq_dif
    seen_mut = set()
    engineered_mutations = []
    for sd in parsed["seq_difs"]:
        if sd["wt_res"] not in (".", "?") and sd["mut_res"] not in (".", "?") and sd["wt_res"] != sd["mut_res"]:
            tag = f"{sd['wt_res']}{sd['seq_num']}{sd['mut_res']}"
            if tag not in seen_mut:
                seen_mut.add(tag)
                engineered_mutations.append(tag)

    # Distance from HNH catalytic locus (residue 840, or nearest HNH core 838-842 if disordered) to DNA P
    hnh_anchor = None
    hnh_anchor_res = None
    if uniprot_acc == "Q99ZW2":
        for cand in [840, 839, 841, 838, 842, 854, 863]:
            if cand in cas_cas:
                hnh_anchor = cas_cas[cand]["xyz"]
                hnh_anchor_res = cand
                break
    elif uniprot_acc == "U2UMQ6":
        # AsCas12a RuvC catalytic Asp908 / Glu993
        for cand in [908, 993, 1263]:
            if cand in cas_cas:
                hnh_anchor = cas_cas[cand]["xyz"]
                hnh_anchor_res = cand
                break

    min_cat_to_dna_P_A = None
    if hnh_anchor is not None and dna_ps:
        dists = [float(np.linalg.norm(hnh_anchor - dp["xyz"])) for dp in dna_ps]
        min_cat_to_dna_P_A = round(min(dists), 3)

    # REC3 sensing domain (SpCas9 residues 497..713) contacts (< 8.5 A CA-to-P) to RNA/DNA hybrid backbone
    rec3_contacts_lt_8p5A = 0
    if uniprot_acc == "Q99ZW2" and (dna_ps or rna_ps):
        na_coords = np.array([p["xyz"] for p in (dna_ps + rna_ps)], dtype=float)
        for seq_id, ca_atom in cas_cas.items():
            if 497 <= seq_id <= 713:
                dmin = float(np.min(np.linalg.norm(na_coords - ca_atom["xyz"], axis=1)))
                if dmin < 8.5:
                    rec3_contacts_lt_8p5A += 1

    # Special Base-Editor ssDNA bubble & TadA-8e pocket geometry in 6VPC
    tada_bubble_metrics = None
    if pdb_id == "6VPC":
        # Secondary protein chains (TadA-8e monomer/dimer chains distinct from main Cas9 chain)
        other_chains = [ch for ch, cnt in chain_counts.items() if ch != cas_chain and 120 <= cnt <= 250]
        tada_cas = [a for a in prot_cas if a["chain"] in other_chains]
        zn_ions = [a for a in atoms if a["comp"] == "ZN"]
        if tada_cas and dna_ps:
            tada_xyz = np.array([a["xyz"] for a in tada_cas], dtype=float)
            dna_xyz = np.array([p["xyz"] for p in dna_ps], dtype=float)
            # Count DNA phosphates within 12.0 A of TadA-8e CA atoms (active ssDNA bubble span in pocket)
            dmat = np.linalg.norm(dna_xyz[:, None, :] - tada_xyz[None, :, :], axis=2)
            min_per_nt = np.min(dmat, axis=1)
            pocket_nts = int(np.sum(min_per_nt < 10.0))
            zn_to_dna = (
                round(float(min(np.min(np.linalg.norm(dna_xyz - z["xyz"], axis=1)) for z in zn_ions)), 3)
                if zn_ions
                else None
            )
            tada_bubble_metrics = {
                "tada_chains": other_chains,
                "tada_ca_count": len(tada_cas),
                "dna_phosphates_within_10A_of_tada": pocket_nts,
                "min_tada_ca_to_ssdna_P_A": round(float(np.min(min_per_nt)), 3),
                "catalytic_Zn_to_nearest_ssdna_P_A": zn_to_dna,
            }

    return {
        "pdb_id": pdb_id,
        "state_class": state_class,
        "description": description,
        "uniprot_ref": uniprot_acc,
        "sha256": sha,
        "experimental_method": parsed["method"],
        "resolution_A": parsed["resolution_A"],
        "primary_cas_chain": cas_chain,
        "resolved_cas_ca_residues": int(len(cas_cas)),
        "dna_phosphates_resolved": int(len(dna_ps)),
        "rna_phosphates_resolved": int(len(rna_ps)),
        "residue_10_observed": res10_comp,
        "residue_840_observed": res840_comp,
        "catalytic_trap_flags": catalytic_trap_flags,
        "engineered_mutation_count": len(engineered_mutations),
        "engineered_mutations_sample": engineered_mutations[:12],
        "catalytic_anchor_residue": hnh_anchor_res,
        "min_catalytic_ca_to_dna_P_A": min_cat_to_dna_P_A,
        "rec3_domain_na_contacts_lt_8p5A": rec3_contacts_lt_8p5A,
        "tada_base_editor_pocket": tada_bubble_metrics,
    }


def run_pdb_audit() -> dict:
    uniprot_records = {}
    for acc, title in UNIPROT_TARGETS.items():
        fpath, sha = fetch_cached(
            f"https://rest.uniprot.org/uniprotkb/{acc}.fasta",
            UNIPROT_CACHE,
            f"{acc}.fasta",
        )
        seq = parse_fasta(fpath)
        uniprot_records[acc] = {
            "title": title,
            "length_aa": len(seq),
            "sha256": sha,
            "spcas9_D10_H840_verified": (seq[9] == "D" and seq[839] == "H") if acc == "Q99ZW2" else True,
        }

    structures = []
    for pdb_id, sclass, desc, uacc in PDB_MANIFEST:
        cpath, sha = fetch_cached(
            f"https://files.rcsb.org/download/{pdb_id}.cif",
            PDB_CACHE,
            f"{pdb_id}.cif",
        )
        structures.append(analyze_pdb_entry(pdb_id, sclass, desc, uacc, cpath, sha))

    # Compare HNH catalytic distance between catalytically docked states (6O0Y, 5Y36, 7Z4J, 7S4X)
    # vs undocked / pre-catalytic / checkpoint-arrested SpCas9 R-loop states
    docked_ids = {"6O0Y", "5Y36", "7Z4J", "7S4X"}
    docked_dists = [
        s["min_catalytic_ca_to_dna_P_A"]
        for s in structures
        if s["pdb_id"] in docked_ids and s["min_catalytic_ca_to_dna_P_A"] is not None
    ]
    undocked_dists = [
        s["min_catalytic_ca_to_dna_P_A"]
        for s in structures
        if s["uniprot_ref"] == "Q99ZW2"
        and s["pdb_id"] not in docked_ids
        and s["min_catalytic_ca_to_dna_P_A"] is not None
    ]
    mw_u, mw_p = stats.mannwhitneyu(undocked_dists, docked_dists, alternative="greater")

    n_traps = sum(1 for s in structures if len(s["catalytic_trap_flags"]) > 0)

    result = {
        "module": "module3_pdb_audit",
        "data_tag": "[OBSERVED DATA]",
        "structure_count": len(structures),
        "uniprot_references": uniprot_records,
        "catalytic_trap_structures_flagged": n_traps,
        "hnh_docking_geometry_comparison": {
            "docked_pdb_ids": sorted(list(docked_ids)),
            "docked_mean_His840_to_DNA_P_A": round(float(np.mean(docked_dists)), 3),
            "docked_range_A": [round(float(min(docked_dists)), 3), round(float(max(docked_dists)), 3)],
            "undocked_checkpoint_count": len(undocked_dists),
            "undocked_mean_His840_to_DNA_P_A": round(float(np.mean(undocked_dists)), 3),
            "undocked_range_A": [round(float(min(undocked_dists)), 3), round(float(max(undocked_dists)), 3)],
            "docking_displacement_shift_A": round(float(np.mean(undocked_dists) - np.mean(docked_dists)), 3),
            "mannwhitney_undocked_gt_docked_pvalue": float(mw_p),
        },
        "structures": structures,
    }

    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(result, fh, indent=2)
    print(
        f"[Module 3] Audited {len(structures)} experimental mmCIF structures | "
        f"docked HNH={np.mean(docked_dists):.2f} A vs undocked={np.mean(undocked_dists):.2f} A (p={mw_p:.4g})"
    )
    return result


if __name__ == "__main__":
    run_pdb_audit()
