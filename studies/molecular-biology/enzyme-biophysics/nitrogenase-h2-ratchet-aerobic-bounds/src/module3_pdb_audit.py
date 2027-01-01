#!/usr/bin/env python3
"""Module 3: 16-Structure RCSB PDB Atomic Active-Site, Isozyme Cofactor, Nucleotide-Trap & FeSII Audit.

Audits 16 real experimental nitrogenase structures (mmCIFs + canonical UniProt FASTAs cached with SHA-256):
  - MoFe resting & cross-species: 3U7Q (1.00 A), 1M1N (1.16 A), 1QGU (1.60 A, K. pneumoniae)
  - MoFe belt-sulfide S2B labile/ligand states: 4TKV (1.50 A, CO-bound), 6VXT (1.74 A), 6UG0 (1.83 A)
  - VFe (VnfDGK) resting & turnover/CO states: 5N6Y (1.35 A, CO3 at S3A), 6FEA (1.20 A, S2B displaced), 7AIZ (1.05 A, high-CO)
  - FeFe (AnfDGK / AnfH-AnfDGK): 8BOQ (1.55 A, A. vinelandii), 8OIE (2.35 A cryo-EM, R. capsulatus ADP.AlF3)
  - NifH-NifDK electron-transfer & nucleotide traps: 1N2C (3.00 A, ADP.AlF4-), 4WZB (2.30 A, MgAMPPCP),
    1G21 (3.00 A, Leu127Delta trap), 2AFH (2.10 A, nucleotide-free retracted)
  - FeSII ("Shethna" protein II) O2-protected ternary lock: 8RHP (2.89 A cryo-EM, MoFe-NifH-FeSII)

Measures:
  1. Exact Fe2-Fe6 catalytic active-face distance across MoFe, VFe, and FeFe cofactors.
  2. Interstitial carbide (CX / C1) vs historical nitride (NX in 1M1N) vs unmodeled (CFM in 1QGU/1N2C/1G21)
     prism distances to the 6 trigonal-prismatic Fe atoms (Fe2, Fe3, Fe4, Fe5, Fe6, Fe7).
  3. Belt-sulfide S2B retention vs displacement by CO (CMO in 4TKV/7AIZ), NH/OH (N2B in 6FEA), or HDZ (6UG0),
     and belt-S3A replacement by bridging carbonate/bicarbonate (CO3/BCT in VFe 5N6Y/6FEA/7AIZ vs S3A in FeFe 8BOQ).
  4. Intra-component P-cluster (CLF/1CL) to M-cluster (ICS/CFN/CFM/ICE/8P8/D6N/S5Q) edge-to-edge & centroid distances.
  5. Inter-component NifH/AnfH [4Fe-4S] (SF4) to P-cluster edge-to-edge & centroid distances across nucleotide states
     and Dutton-Moser-Marcus tunneling attenuation exp(-beta_ET * (R - R_1N2C)) (beta_ET = 1.1 A^-1).
  6. Direct 3D FeSII ("Shethna", UniProt Q44501) steric interface contacts (<4.5 A heavy-atom contacts with both
     NifDK and NifH) and [4Fe-4S] retraction in 8RHP.
  7. Sequence & mutation/trap hygiene audit against canonical UniProt FASTAs.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import difflib
import hashlib
import json
import math
import shlex
from pathlib import Path
import numpy as np
import requests

ROOT = Path(__file__).resolve().parent.parent
CACHE_PDB = ROOT / ".cache_data" / "pdb"
RESULTS_DIR = ROOT / "results"
CACHE_PDB.mkdir(parents=True, exist_ok=True)
RESULTS_DIR.mkdir(parents=True, exist_ok=True)

PDB_PANEL = [
    {"pdb": "3U7Q", "isozyme": "MoFe", "category": "resting_MoFe", "state": "E0 dithionite-reduced atomic ref (interstitial C)", "trap": "none"},
    {"pdb": "1M1N", "isozyme": "MoFe", "category": "resting_MoFe", "state": "E0 dithionite-reduced (2002 interstitial N model)", "trap": "historical_CFN_nitride_label"},
    {"pdb": "1QGU", "isozyme": "MoFe", "category": "resting_MoFe", "state": "K. pneumoniae E0 dithionite-reduced (pre-interstitial)", "trap": "pre2002_no_interstitial_atom"},
    {"pdb": "4TKV", "isozyme": "MoFe", "category": "belt_displaced_MoFe", "state": "CO-inhibited turnover state (bridging CO replaces S2B)", "trap": "CO_inhibited_S2B_displaced"},
    {"pdb": "6VXT", "isozyme": "MoFe", "category": "belt_displaced_MoFe", "state": "Turnover-activated MoFe with liberated H2S", "trap": "none"},
    {"pdb": "6UG0", "isozyme": "MoFe", "category": "belt_displaced_MoFe", "state": "Belt-chalcogenide displaced putative N2/HDZ state", "trap": "belt_depleted_cryotrapped"},
    {"pdb": "5N6Y", "isozyme": "VFe", "category": "VFe_cofactor", "state": "Resting VnfDGK (CO32- replaces belt S3A)", "trap": "none"},
    {"pdb": "6FEA", "isozyme": "VFe", "category": "VFe_cofactor", "state": "Turnover VnfDGK (bridging NH/OH replaces belt S2B)", "trap": "turnover_cryotrapped_N2B"},
    {"pdb": "7AIZ", "isozyme": "VFe", "category": "VFe_cofactor", "state": "High-CO VnfDGK atomic resolution (1.05 A)", "trap": "high_CO_inhibited"},
    {"pdb": "8BOQ", "isozyme": "FeFe", "category": "FeFe_cofactor", "state": "Resting AnfDGK (8Fe-9S-C FeFeco, all 3 belt S intact)", "trap": "none"},
    {"pdb": "8OIE", "isozyme": "FeFe", "category": "ET_complex", "state": "R. capsulatus AnfH-AnfDGK transition-state complex", "trap": "ADP_AlF3_transition_state_trap"},
    {"pdb": "1N2C", "isozyme": "MoFe", "category": "ET_complex", "state": "NifH-NifDK tight electron-transfer transition state", "trap": "ADP_AlF4_transition_state_trap"},
    {"pdb": "4WZB", "isozyme": "MoFe", "category": "ET_complex", "state": "NifH-NifDK pre-hydrolysis MgAMPPCP complex", "trap": "AMPPCP_nonhydrolyzable_ATP_trap"},
    {"pdb": "1G21", "isozyme": "MoFe", "category": "ET_complex", "state": "Leu127Delta-NifH-NifDK locked docking complex", "trap": "NifH_Leu127Delta_deletion_trap"},
    {"pdb": "2AFH", "isozyme": "MoFe", "category": "ET_complex", "state": "Nucleotide-free NifH-NifDK retracted complex", "trap": "nucleotide_free_inactive_dock"},
    {"pdb": "8RHP", "isozyme": "MoFe", "category": "FeSII_O2_lock", "state": "Ternary MoFe-NifH-FeSII (Shethna) O2-protected complex", "trap": "oxidized_FeSII_conformational_lock"},
]

M_CLUSTER_COMPS = {"ICS", "CFN", "CFM", "ICE", "ICZ", "8P8", "D6N", "S5Q"}
P_CLUSTER_COMPS = {"CLF", "1CL"}
FEP_CLUSTER_COMPS = {"SF4"}
FESII_CLUSTER_COMPS = {"FES"}


def ensure_cached_files() -> dict:
    meta_p = CACHE_PDB / "rcsb_graphql_metadata.json"
    pdbs = [row["pdb"] for row in PDB_PANEL]
    if not meta_p.exists():
        gql = """
        {
          entries(entry_ids: %s) {
            rcsb_id
            struct { title }
            exptl { method }
            rcsb_entry_info { resolution_combined }
            polymer_entities {
              rcsb_id
              entity_poly { pdbx_strand_id rcsb_sample_sequence_length pdbx_seq_one_letter_code_can }
              rcsb_entity_source_organism { ncbi_scientific_name }
              rcsb_polymer_entity_container_identifiers {
                reference_sequence_identifiers { database_name database_accession }
              }
              rcsb_polymer_entity { pdbx_description }
            }
            nonpolymer_entities {
              nonpolymer_comp { chem_comp { id name formula } }
            }
          }
        }
        """ % json.dumps(pdbs)
        r = requests.post("https://data.rcsb.org/graphql", json={"query": gql}, timeout=45)
        r.raise_for_status()
        meta = {e["rcsb_id"]: e for e in r.json()["data"]["entries"]}
        meta_p.write_text(json.dumps(meta, indent=2), encoding="utf-8")
    else:
        meta = json.loads(meta_p.read_text(encoding="utf-8"))

    for pdb in pdbs:
        cif_p = CACHE_PDB / f"{pdb}.cif"
        if not cif_p.exists() or cif_p.stat().st_size < 1000:
            rc = requests.get(f"https://files.rcsb.org/download/{pdb}.cif", timeout=60)
            rc.raise_for_status()
            cif_p.write_bytes(rc.content)
        for pe in meta[pdb].get("polymer_entities") or []:
            for ref in (pe.get("rcsb_polymer_entity_container_identifiers") or {}).get("reference_sequence_identifiers") or []:
                if ref.get("database_name") == "UniProt":
                    acc = ref["database_accession"]
                    fa_p = CACHE_PDB / f"{acc}.fasta"
                    if not fa_p.exists():
                        rf = requests.get(f"https://rest.uniprot.org/uniprotkb/{acc}.fasta", timeout=30)
                        if rf.status_code == 200 and rf.text.startswith(">"):
                            fa_p.write_text(rf.text, encoding="utf-8")
    return meta


def parse_cif_atoms(cif_path: Path) -> list[dict]:
    """Parse _atom_site loop in an mmCIF file, deduplicating altlocs by keeping first/primary conformer."""
    lines = cif_path.read_text(encoding="utf-8", errors="replace").splitlines()
    headers: list[str] = []
    atoms: list[dict] = []
    in_atom_loop = False
    i = 0
    n = len(lines)
    while i < n:
        s = lines[i].strip()
        if s == "loop_":
            j = i + 1
            cols = []
            while j < n and lines[j].strip().startswith("_"):
                cols.append(lines[j].strip())
                j += 1
            if cols and cols[0].startswith("_atom_site."):
                headers = [c.split(".", 1)[1] for c in cols]
                in_atom_loop = True
                i = j
                continue
        if in_atom_loop:
            if not s or s.startswith("#") or s.startswith("loop_") or s.startswith("_"):
                in_atom_loop = False
                i += 1
                continue
            parts = shlex.split(s) if ('"' in s or "'" in s) else s.split()
            if len(parts) == len(headers):
                rec = dict(zip(headers, parts))
                if rec.get("pdbx_PDB_model_num", "1") not in ("1", ".", "?"):
                    i += 1
                    continue
                occ = 1.0
                try:
                    occ = float(rec.get("occupancy", "1.0"))
                except ValueError:
                    occ = 1.0
                atoms.append({
                    "group": rec.get("group_PDB", ""),
                    "elem": rec.get("type_symbol", "").upper(),
                    "atom": rec.get("label_atom_id", ""),
                    "comp": rec.get("label_comp_id", ""),
                    "asym": rec.get("label_asym_id", ""),
                    "auth_asym": rec.get("auth_asym_id", rec.get("label_asym_id", "")),
                    "seq": rec.get("auth_seq_id", rec.get("label_seq_id", "")),
                    "occ": occ,
                    "x": float(rec["Cartn_x"]),
                    "y": float(rec["Cartn_y"]),
                    "z": float(rec["Cartn_z"]),
                })
        i += 1

    # Deduplicate (asym, comp, seq, atom) keeping highest-occupancy conformer
    best_by_key: dict[tuple[str, str, str, str], dict] = {}
    for a in atoms:
        key = (a["asym"], a["comp"], a["seq"], a["atom"])
        prev = best_by_key.get(key)
        if prev is None or a["occ"] > prev["occ"]:
            best_by_key[key] = a
    return list(best_by_key.values())


def group_residues(atoms: list[dict], comp_set: set[str]) -> list[dict]:
    groups: dict[tuple[str, str, str], list[dict]] = {}
    for a in atoms:
        if a["comp"] in comp_set:
            groups.setdefault((a["asym"], a["comp"], a["seq"]), []).append(a)
    out = []
    for (asym, comp, seq), alist in groups.items():
        coords = np.array([[x["x"], x["y"], x["z"]] for x in alist], dtype=float)
        by_atom = {x["atom"]: np.array([x["x"], x["y"], x["z"]], dtype=float) for x in alist}
        out.append({
            "asym": asym,
            "comp": comp,
            "seq": seq,
            "atoms": alist,
            "by_atom": by_atom,
            "coords": coords,
            "centroid": coords.mean(axis=0),
        })
    return out


def min_edge_distance(coords_a: np.ndarray, coords_b: np.ndarray) -> float:
    diff = coords_a[:, None, :] - coords_b[None, :, :]
    return float(np.sqrt(np.sum(diff * diff, axis=-1)).min())


def read_fasta_seq(fa_path: Path) -> str:
    if not fa_path.exists():
        return ""
    return "".join(line.strip() for line in fa_path.read_text(encoding="utf-8").splitlines() if not line.startswith(">"))


def audit_single_pdb(entry_cfg: dict, meta_entry: dict) -> dict:
    pdb = entry_cfg["pdb"]
    cif_p = CACHE_PDB / f"{pdb}.cif"
    sha256 = hashlib.sha256(cif_p.read_bytes()).hexdigest()
    atoms = parse_cif_atoms(cif_p)

    m_clusters = group_residues(atoms, M_CLUSTER_COMPS)
    p_clusters = group_residues(atoms, P_CLUSTER_COMPS)
    sf4_clusters = group_residues(atoms, FEP_CLUSTER_COMPS)
    fes_clusters = group_residues(atoms, FESII_CLUSTER_COMPS)

    # 1. Active-site M-cluster measurements (primary catalytic copy 0, plus mean across copies)
    fe2_fe6_vals = []
    c_fe_prism_means = []
    interstitial_types = set()
    s2b_present_copies = 0
    s3a_present_copies = 0
    for mc in m_clusters:
        ba = mc["by_atom"]
        if "FE2" in ba and "FE6" in ba:
            fe2_fe6_vals.append(float(np.linalg.norm(ba["FE2"] - ba["FE6"])))
        c_key = next((k for k in ("CX", "C1", "NX") if k in ba), None)
        if c_key is not None:
            interstitial_types.add(f"{c_key}({mc['comp']})")
            prism_fes = [ba[f"FE{k}"] for k in (2, 3, 4, 5, 6, 7) if f"FE{k}" in ba]
            if prism_fes:
                c_fe_prism_means.append(float(np.mean([np.linalg.norm(ba[c_key] - pf) for pf in prism_fes])))
        if "S2B" in ba:
            s2b_present_copies += 1
        if "S3A" in ba:
            s3a_present_copies += 1

    if not interstitial_types:
        interstitial_label = "none_modeled"
    else:
        interstitial_label = "+".join(sorted(interstitial_types))

    # Check exogenous / belt-replacing ligands present in structure
    all_comps = sorted({a["comp"] for a in atoms if a["group"] == "HETATM"})
    has_carbonate = any(c in all_comps for c in ("CO3", "BCT"))
    has_co_ligand = "CMO" in all_comps

    # 2. Intra-component P-cluster -> M-cluster nearest pair
    pm_edge_list = []
    pm_cent_list = []
    for mc in m_clusters:
        if not p_clusters:
            break
        best_p = min(p_clusters, key=lambda pc: float(np.linalg.norm(pc["centroid"] - mc["centroid"])))
        pm_cent_list.append(float(np.linalg.norm(best_p["centroid"] - mc["centroid"])))
        # Metal/S core edge-to-edge distance
        pm_edge_list.append(min_edge_distance(best_p["coords"], mc["coords"]))

    # 3. Inter-component [4Fe-4S] (SF4) -> P-cluster nearest pair
    sf4_p_edge_list = []
    sf4_p_cent_list = []
    for sc in sf4_clusters:
        if not p_clusters:
            break
        best_p = min(p_clusters, key=lambda pc: float(np.linalg.norm(pc["centroid"] - sc["centroid"])))
        sf4_p_cent_list.append(float(np.linalg.norm(best_p["centroid"] - sc["centroid"])))
        sf4_p_edge_list.append(min_edge_distance(sc["coords"], best_p["coords"]))

    # 4. UniProt canonical sequence audit & FeSII steric interface contacts (for 8RHP)
    uniprot_audit = []
    fesii_auth_chains: set[str] = set()
    nifh_auth_chains: set[str] = set()
    nifdk_auth_chains: set[str] = set()

    for pe in meta_entry.get("polymer_entities") or []:
        desc = ((pe.get("rcsb_polymer_entity") or {}).get("pdbx_description") or "").lower()
        strands = [s.strip() for s in ((pe.get("entity_poly") or {}).get("pdbx_strand_id") or "").split(",") if s.strip()]
        pdb_seq = ((pe.get("entity_poly") or {}).get("pdbx_seq_one_letter_code_can") or "").replace("\n", "")
        refs = (pe.get("rcsb_polymer_entity_container_identifiers") or {}).get("reference_sequence_identifiers") or []
        up_acc = next((r["database_accession"] for r in refs if r.get("database_name") == "UniProt"), None)
        ident = None
        len_diff = None
        if up_acc:
            can_seq = read_fasta_seq(CACHE_PDB / f"{up_acc}.fasta")
            if can_seq and pdb_seq:
                ident = round(100.0 * difflib.SequenceMatcher(None, pdb_seq, can_seq, autojunk=False).ratio(), 2)
                len_diff = len(pdb_seq) - len(can_seq)
        if "shethna" in desc or "fesii" in desc or up_acc == "Q44501":
            fesii_auth_chains.update(strands)
        elif any(k in desc for k in ("molybdenum-iron", "vanadium-iron", "iron-iron", "fe-only", "alpha", "beta", "delta")) or up_acc in ("P07328", "P07329", "P16855", "P16856", "P16266", "P16267"):
            nifdk_auth_chains.update(strands)
        elif "iron protein" in desc or "nifh" in desc or "anfh" in desc or up_acc in ("P00459", "D5ANJ9"):
            nifh_auth_chains.update(strands)

        uniprot_audit.append({
            "entity_id": pe.get("rcsb_id"),
            "description": (pe.get("rcsb_polymer_entity") or {}).get("pdbx_description"),
            "strands": strands,
            "uniprot_acc": up_acc,
            "seq_len_pdb": len(pdb_seq),
            "identity_pct": ident,
            "len_diff_vs_uniprot": len_diff,
        })

    fesii_metrics = None
    if fesii_auth_chains:
        fesii_coords = np.array(
            [[a["x"], a["y"], a["z"]] for a in atoms if a["group"] == "ATOM" and a["auth_asym"] in fesii_auth_chains and a["elem"] != "H"],
            dtype=float,
        )
        nifh_coords = np.array(
            [[a["x"], a["y"], a["z"]] for a in atoms if a["group"] == "ATOM" and a["auth_asym"] in nifh_auth_chains and a["elem"] != "H"],
            dtype=float,
        )
        nifdk_coords = np.array(
            [[a["x"], a["y"], a["z"]] for a in atoms if a["group"] == "ATOM" and a["auth_asym"] in nifdk_auth_chains and a["elem"] != "H"],
            dtype=float,
        )
        # Count FeSII heavy atoms within 4.5 A of NifH and NifDK respectively
        d_fh = np.sqrt(((fesii_coords[:, None, :] - nifh_coords[None, :, :]) ** 2).sum(axis=-1)).min(axis=1) if len(nifh_coords) else np.array([])
        d_fdk = np.sqrt(((fesii_coords[:, None, :] - nifdk_coords[None, :, :]) ** 2).sum(axis=-1)).min(axis=1) if len(nifdk_coords) else np.array([])
        fes_to_sf4 = (
            min(min_edge_distance(fc["coords"], sc["coords"]) for fc in fes_clusters for sc in sf4_clusters)
            if (fes_clusters and sf4_clusters)
            else None
        )
        fes_to_p = (
            min(min_edge_distance(fc["coords"], pc["coords"]) for fc in fes_clusters for pc in p_clusters)
            if (fes_clusters and p_clusters)
            else None
        )
        fesii_metrics = {
            "fesii_chains": sorted(fesii_auth_chains),
            "fesii_min_dist_to_NifH_A": round(float(d_fh.min()), 3) if len(d_fh) else None,
            "fesii_min_dist_to_NifDK_A": round(float(d_fdk.min()), 3) if len(d_fdk) else None,
            "fesii_heavy_atoms_within_4p5A_of_NifH": int(np.sum(d_fh <= 4.5)) if len(d_fh) else 0,
            "fesii_heavy_atoms_within_4p5A_of_NifDK": int(np.sum(d_fdk <= 4.5)) if len(d_fdk) else 0,
            "fesii_2Fe2S_to_NifH_4Fe4S_edge_A": round(float(fes_to_sf4), 3) if fes_to_sf4 is not None else None,
            "fesii_2Fe2S_to_P_cluster_edge_A": round(float(fes_to_p), 3) if fes_to_p is not None else None,
        }

    res_A = ((meta_entry.get("rcsb_entry_info") or {}).get("resolution_combined") or [None])[0]
    orgs = sorted({
        (o.get("ncbi_scientific_name") or "")
        for pe in (meta_entry.get("polymer_entities") or [])
        for o in (pe.get("rcsb_entity_source_organism") or [])
        if o.get("ncbi_scientific_name")
    })

    return {
        "pdb": pdb,
        "sha256_cif_16": sha256[:16],
        "isozyme": entry_cfg["isozyme"],
        "category": entry_cfg["category"],
        "state": entry_cfg["state"],
        "trap_flag": entry_cfg["trap"],
        "organism": orgs[0] if orgs else "Azotobacter vinelandii",
        "method": ((meta_entry.get("exptl") or [{}])[0]).get("method", ""),
        "resolution_A": round(float(res_A), 3) if res_A is not None else None,
        "m_cluster_comp": sorted({mc["comp"] for mc in m_clusters}),
        "n_m_clusters": len(m_clusters),
        "interstitial_atom": interstitial_label,
        "fe2_fe6_A": round(float(np.mean(fe2_fe6_vals)), 3) if fe2_fe6_vals else None,
        "c_to_prism_fe_mean_A": round(float(np.mean(c_fe_prism_means)), 3) if c_fe_prism_means else None,
        "belt_S2B_retained_fraction": f"{s2b_present_copies}/{len(m_clusters)}" if m_clusters else "0/0",
        "belt_S3A_retained_fraction": f"{s3a_present_copies}/{len(m_clusters)}" if m_clusters else "0/0",
        "has_bridging_carbonate_S3A": has_carbonate,
        "has_bound_CO": has_co_ligand,
        "p_to_m_edge_A": round(float(min(pm_edge_list)), 3) if pm_edge_list else None,
        "p_to_m_centroid_A": round(float(min(pm_cent_list)), 3) if pm_cent_list else None,
        "sf4_to_p_edge_A": round(float(min(sf4_p_edge_list)), 3) if sf4_p_edge_list else None,
        "sf4_to_p_centroid_A": round(float(min(sf4_p_cent_list)), 3) if sf4_p_cent_list else None,
        "uniprot_audit": uniprot_audit,
        "fesii_occlusion": fesii_metrics,
    }


def run_pdb_audit() -> dict:
    meta = ensure_cached_files()
    records = [audit_single_pdb(cfg, meta[cfg["pdb"]]) for cfg in PDB_PANEL]

    # Reference tightest transition-state [4Fe-4S] -> P-cluster edge distance (1N2C ADP.AlF4-)
    ref_1n2c = next(r for r in records if r["pdb"] == "1N2C")
    r0_edge = ref_1n2c["sf4_to_p_edge_A"]
    beta_et = 1.1  # Dutton-Moser-Marcus protein tunneling decay constant (A^-1)

    for r in records:
        if r["sf4_to_p_edge_A"] is not None and r0_edge is not None:
            dr = r["sf4_to_p_edge_A"] - r0_edge
            r["delta_sf4_to_p_vs_1N2C_A"] = round(dr, 3)
            r["marcus_kET_ratio_vs_1N2C"] = float(f"{math.exp(-beta_et * dr):.4e}")
            r["marcus_log10_attenuation_vs_1N2C"] = round(-beta_et * dr / math.log(10.0), 3)
        else:
            r["delta_sf4_to_p_vs_1N2C_A"] = None
            r["marcus_kET_ratio_vs_1N2C"] = None
            r["marcus_log10_attenuation_vs_1N2C"] = None

    # Aggregate comparative cofactor invariance summary (MoFe vs VFe vs FeFe)
    by_iso = {}
    for iso in ("MoFe", "VFe", "FeFe"):
        sub = [r for r in records if r["isozyme"] == iso and r["fe2_fe6_A"] is not None]
        c_sub = [r["c_to_prism_fe_mean_A"] for r in sub if r["c_to_prism_fe_mean_A"] is not None]
        pm_sub = [r["p_to_m_edge_A"] for r in sub if r["p_to_m_edge_A"] is not None]
        by_iso[iso] = {
            "n_structures": len(sub),
            "fe2_fe6_mean_A": round(float(np.mean([r["fe2_fe6_A"] for r in sub])), 3),
            "fe2_fe6_range_A": [round(min(r["fe2_fe6_A"] for r in sub), 3), round(max(r["fe2_fe6_A"] for r in sub), 3)],
            "c_to_prism_fe_mean_A": round(float(np.mean(c_sub)), 3) if c_sub else None,
            "p_to_m_edge_mean_A": round(float(np.mean(pm_sub)), 3) if pm_sub else None,
        }

    et_summary = [
        {
            "pdb": r["pdb"],
            "isozyme": r["isozyme"],
            "state": r["state"],
            "trap_flag": r["trap_flag"],
            "sf4_to_p_edge_A": r["sf4_to_p_edge_A"],
            "sf4_to_p_centroid_A": r["sf4_to_p_centroid_A"],
            "delta_edge_vs_1N2C_A": r["delta_sf4_to_p_vs_1N2C_A"],
            "marcus_kET_ratio_vs_1N2C": r["marcus_kET_ratio_vs_1N2C"],
            "marcus_log10_attenuation": r["marcus_log10_attenuation_vs_1N2C"],
        }
        for r in records
        if r["sf4_to_p_edge_A"] is not None
    ]

    payload = {
        "module": "module3_pdb_audit",
        "n_pdb_structures": len(records),
        "beta_ET_per_A": beta_et,
        "reference_transition_state_pdb": "1N2C",
        "reference_sf4_to_p_edge_A": r0_edge,
        "isozyme_geometry_summary": by_iso,
        "electron_transfer_gating_summary": et_summary,
        "structures": records,
    }
    out_p = RESULTS_DIR / "module3_pdb_audit.json"
    out_p.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(f"[Module 3] Audited {len(records)} RCSB PDB structures:")
    for iso, s in by_iso.items():
        print(f"  {iso} (n={s['n_structures']}): Fe2-Fe6={s['fe2_fe6_mean_A']} A {s['fe2_fe6_range_A']}, C-Fe={s['c_to_prism_fe_mean_A']} A, P->M edge={s['p_to_m_edge_mean_A']} A")
    for e in et_summary:
        print(f"  ET {e['pdb']} ({e['trap_flag']}): [4Fe-4S]->P edge={e['sf4_to_p_edge_A']} A (d={e['delta_edge_vs_1N2C_A']:+.3f} A, k_ET/k_TS={e['marcus_kET_ratio_vs_1N2C']:.2e})")
    return payload


if __name__ == "__main__":
    run_pdb_audit()
