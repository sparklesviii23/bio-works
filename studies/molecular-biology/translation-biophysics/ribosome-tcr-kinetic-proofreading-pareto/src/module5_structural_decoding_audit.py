#!/usr/bin/env python3
"""
Module 5 — 3D Cryo-EM & X-Ray Structural Audit & Unified Cross-System Synthesis.

Performs:
  1. Programmatic RCSB GraphQL mutation & resolution hygiene audit across:
     - E. coli 70S decoding trajectory: 5UYK (open IC), 5UYL (codon recognition), 5UYM (closed GA)
     - E. coli 70S proofreading intermediates: 6WD0, 6WD2, 6WD4, 6WD6
     - Human 80S decoding states: 8G5Y (IC), 8G60 (CR)
     - Human TCR-pMHC crystal structures: 2BNR (1G4+9C WT), 2BNQ (1G4+9V variant), 1AO7 (A6+Tax)
  2. Streaming mmCIF coordinate parsing for:
     - E. coli decoding-center monitoring nucleotides (A1492, A1493, G530) and uS12 K42 closure
     - Human 80S decoding-center monitoring nucleotides (A1824, A1825, G626) closure
     - TCR-pMHC heavy-atom contacts (<= 4.0 A), H-bonds (<= 3.5 A N/O), and buried peptide complementarity
       directly linked to Pettmann 2021 SPR K_D values (Module 3)
  3. Unified Dimensionless Pareto Synthesis (Theorem 6) combining Modules 2, 3, and 4.

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module5_structural_decoding_audit.json
"""

import gzip
import json
import math
import os
import subprocess
import numpy as np

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CACHE_PDB = os.path.join(STUDY_DIR, ".cache_data", "pdb")
RES_DIR = os.path.join(STUDY_DIR, "results")
os.makedirs(CACHE_PDB, exist_ok=True)
os.makedirs(RES_DIR, exist_ok=True)

PDB_IDS = ["5UYK", "5UYL", "5UYM", "6WD0", "6WD2", "6WD4", "6WD6", "8G5Y", "8G60", "2BNR", "2BNQ", "1AO7"]
CIF_DOWNLOAD = ["5UYK", "5UYL", "5UYM", "8G5Y", "8G60", "2BNR", "2BNQ", "1AO7"]


def _clean_nan(obj):
    if isinstance(obj, dict):
        return {str(k): _clean_nan(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [_clean_nan(v) for v in obj]
    if isinstance(obj, (float, np.floating)):
        v = float(obj)
        if not math.isfinite(v):
            return None
        return v
    if isinstance(obj, (int, np.integer)):
        return int(obj)
    if isinstance(obj, (bool, np.bool_)):
        return bool(obj)
    return obj


def _dl(url, path):
    if os.path.exists(path) and os.path.getsize(path) > 1000:
        return True
    r = subprocess.run(["curl", "-sfL", "--max-time", "90", "-o", path, url], capture_output=True, text=True)
    return r.returncode == 0 and os.path.exists(path) and os.path.getsize(path) > 1000


def rcsb_graphql_audit():
    query = """query($ids: [String!]!) {
      entries(entry_ids: $ids) {
        rcsb_id
        rcsb_entry_info { resolution_combined experimental_method deposited_atom_count }
        struct { title }
        polymer_entities {
          entity_poly { rcsb_mutation_count pdbx_strand_id type }
          rcsb_polymer_entity { pdbx_description }
        }
      }
    }"""
    r = subprocess.run(
        [
            "curl", "-sfL", "--max-time", "30", "-X", "POST",
            "https://data.rcsb.org/graphql",
            "-H", "Content-Type: application/json",
            "-d", json.dumps({"query": query, "variables": {"ids": PDB_IDS}}),
        ],
        capture_output=True, text=True,
    )
    assert r.returncode == 0 and r.stdout, "RCSB GraphQL query failed"
    data = json.loads(r.stdout)
    entries = []
    for e in data.get("data", {}).get("entries", []):
        muts = 0
        mut_entities = []
        for pe in (e.get("polymer_entities") or []):
            ep = pe.get("entity_poly") or {}
            mc = ep.get("rcsb_mutation_count") or 0
            if mc > 0:
                muts += int(mc)
                mut_entities.append({
                    "strands": ep.get("pdbx_strand_id"),
                    "mutations": int(mc),
                    "desc": (pe.get("rcsb_polymer_entity") or {}).get("pdbx_description", "")[:60],
                })
        info = e.get("rcsb_entry_info") or {}
        res_list = info.get("resolution_combined") or [None]
        entries.append({
            "pdb_id": e["rcsb_id"],
            "resolution_A": float(res_list[0]) if res_list and res_list[0] is not None else None,
            "method": info.get("experimental_method"),
            "atoms": info.get("deposited_atom_count"),
            "total_engineered_mutations": muts,
            "mutated_entities": mut_entities,
            "title": (e.get("struct") or {}).get("title", "")[:100],
        })
    return entries


def parse_mmcif_atoms(cif_gz_path, keep_filter=None):
    """Streaming mmCIF parser returning list of (chain, resseq, resname, atom, elem, xyz)."""
    atoms = []
    col_map = {}
    in_atom_loop = False
    reading_headers = False
    with gzip.open(cif_gz_path, "rt", encoding="utf-8", errors="replace") as fh:
        for line in fh:
            s = line.strip()
            if s == "loop_":
                in_atom_loop = False
                reading_headers = True
                col_map = {}
                hdr_idx = 0
                continue
            if reading_headers:
                if s.startswith("_atom_site."):
                    in_atom_loop = True
                    col_map[s] = hdr_idx
                    hdr_idx += 1
                    continue
                else:
                    reading_headers = False
            if in_atom_loop:
                if not s or s.startswith("#") or s.startswith("loop_") or s.startswith("_"):
                    in_atom_loop = False
                    if s == "loop_":
                        reading_headers = True
                        col_map = {}
                        hdr_idx = 0
                    continue
                parts = s.split()
                if len(parts) < len(col_map):
                    continue
                grp = parts[col_map["_atom_site.group_PDB"]]
                if grp != "ATOM":
                    continue
                chain = parts[col_map.get("_atom_site.auth_asym_id", col_map["_atom_site.label_asym_id"])]
                resseq_s = parts[col_map.get("_atom_site.auth_seq_id", col_map["_atom_site.label_seq_id"])]
                if not resseq_s.lstrip("-").isdigit():
                    continue
                resseq = int(resseq_s)
                resname = parts[col_map.get("_atom_site.auth_comp_id", col_map["_atom_site.label_comp_id"])]
                aname = parts[col_map.get("_atom_site.auth_atom_id", col_map["_atom_site.label_atom_id"])].strip('"')
                elem = parts[col_map["_atom_site.type_symbol"]]
                if keep_filter is not None and not keep_filter(chain, resseq, resname, aname):
                    continue
                x = float(parts[col_map["_atom_site.Cartn_x"]])
                y = float(parts[col_map["_atom_site.Cartn_y"]])
                z = float(parts[col_map["_atom_site.Cartn_z"]])
                atoms.append((chain, resseq, resname, aname, elem, (x, y, z)))
    return atoms


def _centroid(atom_list):
    arr = np.array([a[5] for a in atom_list], dtype=float)
    return arr.mean(axis=0)


def _min_dist(list_a, list_b):
    if not list_a or not list_b:
        return None
    a = np.array([x[5] for x in list_a], dtype=float)
    b = np.array([x[5] for x in list_b], dtype=float)
    d2 = np.sum((a[:, None, :] - b[None, :, :]) ** 2, axis=-1)
    return float(math.sqrt(float(np.min(d2))))


def audit_ribosome_decoding_center(pdb_id, target_residues, rna_chain_hint=None):
    """
    Identify 16S/18S rRNA chain dynamically (chain with highest count of targeted monitoring bases),
    and compute pairwise heavy-atom minimum distances among A1492/A1493/G530 (or human A1824/A1825/G626).
    Also detect shortest RNA-helix/mRNA-like nucleotide distance around G530/A1492.
    """
    path = os.path.join(CACHE_PDB, f"{pdb_id}.cif.gz")
    assert _dl(f"https://files.rcsb.org/download/{pdb_id}.cif.gz", path), f"Failed to download {pdb_id}"

    target_set = set(target_residues.values())
    # Single streaming pass keeping target monitoring residues
    atoms = parse_mmcif_atoms(
        path,
        keep_filter=lambda ch, rs, rn, an: (rs in target_set and rn in ("A", "G", "ADE", "GUA")),
    )
    # Pick chain containing ALL target residues with matching nucleotide identity
    by_chain = {}
    for a in atoms:
        by_chain.setdefault(a[0], []).append(a)

    best_ch, best_score = None, -1
    for ch, alist in by_chain.items():
        present = {(a[1], a[2][0]) for a in alist}
        score = sum(1 for lbl, rs in target_residues.items() if (rs, lbl[0]) in present)
        # Prefer larger chain atom count on ties
        tot_score = score * 10000 + len(alist)
        if tot_score > best_score:
            best_score = tot_score
            best_ch = ch

    if best_ch is None or best_score < len(target_residues) * 10000:
        return {"pdb_id": pdb_id, "chain": best_ch, "status": "incomplete_monitoring_bases"}

    sel = {}
    for lbl, rs in target_residues.items():
        sel[lbl] = [a for a in by_chain[best_ch] if a[1] == rs and a[2][0] == lbl[0]]

    # Compute N1/O6/N6-based base-tip centroid distances & minimum heavy-atom distances
    names = list(target_residues.keys())
    dists = {}
    for i in range(len(names)):
        for j in range(i + 1, len(names)):
            ni, nj = names[i], names[j]
            ci, cj = _centroid(sel[ni]), _centroid(sel[nj])
            dists[f"{ni}_{nj}_centroid_A"] = float(np.linalg.norm(ci - cj))
            dists[f"{ni}_{nj}_min_A"] = _min_dist(sel[ni], sel[nj])

    # Also measure min distance from each monitoring base to ANY other chain's nucleotide (proxy for mRNA/tRNA contact!)
    base_coords = {lbl: np.array([a[5] for a in sel[lbl]], dtype=float) for lbl in names}
    # Second fast scan checking proximity to non-16S/18S RNA (mRNA/tRNA) atoms within 12 A of G530/A1492 centroid
    center_all = np.mean([c.mean(axis=0) for c in base_coords.values()], axis=0)
    near_other = {}
    def near_filter(ch, rs, rn, an):
        return ch != best_ch and rn in ("A", "C", "G", "U", "ADE", "CYT", "GUA", "URA")
    other_rna = parse_mmcif_atoms(path, keep_filter=near_filter)
    other_near = [a for a in other_rna if np.linalg.norm(np.array(a[5]) - center_all) <= 18.0]
    for lbl in names:
        near_other[f"{lbl}_to_mRNA_tRNA_min_A"] = _min_dist(sel[lbl], other_near)

    return {
        "pdb_id": pdb_id,
        "rRNA_chain": best_ch,
        "status": "ok",
        "pairwise_distances": dists,
        "substrate_contact_distances": near_other,
        "n_nearby_other_rna_atoms": len(other_near),
    }


def audit_tcr_pmhc_interface(pdb_id, label, peptide_len_range=(8, 12)):
    """
    Compute exact TCR-pMHC heavy-atom contacts (<= 4.0 A), H-bonds (<= 3.5 A N/O),
    and peptide-specific TCR contacts for 2BNR (1G4+9C), 2BNQ (1G4+9V), and 1AO7 (A6+Tax).
    Dynamically identifies chain roles by residue count!
    """
    path = os.path.join(CACHE_PDB, f"{pdb_id}.cif.gz")
    assert _dl(f"https://files.rcsb.org/download/{pdb_id}.cif.gz", path), f"Failed to download {pdb_id}"
    atoms = parse_mmcif_atoms(path)
    by_chain = {}
    res_sets = {}
    for a in atoms:
        by_chain.setdefault(a[0], []).append(a)
        res_sets.setdefault(a[0], set()).add(a[1])

    # Identify peptide (length 8-12) and MHC alpha (>= 250 aa)
    chain_lens = {ch: len(rs) for ch, rs in res_sets.items()}
    pep_chains = [ch for ch, l in chain_lens.items() if peptide_len_range[0] <= l <= peptide_len_range[1]]
    mhc_chains = [ch for ch, l in chain_lens.items() if l >= 250]

    # Pick first biological copy around first peptide
    pep_ch = sorted(pep_chains)[0]
    pep_atoms = by_chain[pep_ch]
    pep_c = _centroid(pep_atoms)

    def pick_closest(cands, max_n=1):
        scored = sorted(cands, key=lambda ch: float(np.linalg.norm(_centroid(by_chain[ch]) - pep_c)))
        return scored[:max_n]

    sel_mhc = pick_closest(mhc_chains, 1)
    # Identify TCR alpha/beta cleanly: exclude peptide, MHC alpha, and B2M (which lies >20 A from peptide,
    # whereas both TCR V-alpha and V-beta — even variable-domain-only 1AO7 chain D at 115 aa — contact the peptide < 8 A!).
    other_chains = [ch for ch, l in chain_lens.items() if ch != pep_ch and ch not in sel_mhc and l >= 90]
    tcr_candidates = [ch for ch in other_chains if _min_dist(by_chain[ch], pep_atoms) < 8.0]
    sel_tcr = sorted(tcr_candidates, key=lambda ch: _min_dist(by_chain[ch], pep_atoms))[:2]
    assert len(sel_tcr) == 2, f"{pdb_id}: expected 2 TCR chains touching peptide, got {sel_tcr} (lens={chain_lens})"
    sel_pmhc = [pep_ch] + sel_mhc

    def count_contacts(grp_a, grp_b):
        aa = np.array([x[5] for x in grp_a], dtype=float)
        ab = np.array([x[5] for x in grp_b], dtype=float)
        ea = [x[4] for x in grp_a]
        eb = [x[4] for x in grp_b]
        d = np.sqrt(np.sum((aa[:, None, :] - ab[None, :, :]) ** 2, axis=-1))
        n_4A = int(np.sum(d <= 4.0))
        idx_i, idx_j = np.where(d <= 3.5)
        n_hb = sum(1 for i, j in zip(idx_i, idx_j) if ea[i] in ("N", "O") and eb[j] in ("N", "O"))
        return n_4A, int(n_hb), float(np.min(d))

    tcr_atoms = [a for ch in sel_tcr for a in by_chain[ch]]
    pmhc_atoms = [a for ch in sel_pmhc for a in by_chain[ch]]
    mhc_atoms = [a for ch in sel_mhc for a in by_chain[ch]]

    tot_4A, tot_hb, tot_min = count_contacts(tcr_atoms, pmhc_atoms)
    pep_tcr_4A, pep_tcr_hb, pep_tcr_min = count_contacts(pep_atoms, tcr_atoms)
    pep_mhc_4A, pep_mhc_hb, pep_mhc_min = count_contacts(pep_atoms, mhc_atoms)

    # Extract peptide sequence
    pep_seq_map = {}
    for a in pep_atoms:
        pep_seq_map[a[1]] = a[2]
    pep_res = [f"{pep_seq_map[k]}{k}" for k in sorted(pep_seq_map)]

    return {
        "pdb_id": pdb_id,
        "label": label,
        "chains_selected": {"peptide": pep_ch, "mhc_alpha": sel_mhc, "tcr_ab": sel_tcr},
        "peptide_residues": pep_res,
        "tcr_pmhc_contacts_4A": tot_4A,
        "tcr_pmhc_hbonds_3p5A": tot_hb,
        "tcr_pmhc_min_dist_A": tot_min,
        "peptide_tcr_contacts_4A": pep_tcr_4A,
        "peptide_tcr_hbonds_3p5A": pep_tcr_hb,
        "peptide_mhc_contacts_4A": pep_mhc_4A,
        "peptide_mhc_hbonds_3p5A": pep_mhc_hb,
        "peptide_tcr_fraction_of_interface": float(pep_tcr_4A / max(1, tot_4A)),
    }


def main():
    meta = rcsb_graphql_audit()
    meta_map = {m["pdb_id"]: m for m in meta}

    # 1. E. coli 70S decoding-center closure: 5UYK (open) -> 5UYL (CR) -> 5UYM (closed GA)
    ecoli_targets = {"A1492": 1492, "A1493": 1493, "G530": 530}
    ecoli_dc = [audit_ribosome_decoding_center(pid, ecoli_targets) for pid in ["5UYK", "5UYL", "5UYM"]]

    # 2. Human 80S decoding-center closure: 8G5Y (IC) -> 8G60 (CR)
    human_targets = {"A1824": 1824, "A1825": 1825, "G626": 626}
    human_dc = [audit_ribosome_decoding_center(pid, human_targets) for pid in ["8G5Y", "8G60"]]

    # 3. TCR-pMHC atomic interface audit
    tcr_int = [
        audit_tcr_pmhc_interface("2BNR", "1G4 + NY-ESO-1 9C (WT)"),
        audit_tcr_pmhc_interface("2BNQ", "1G4 + NY-ESO-1 9V (enhanced)"),
        audit_tcr_pmhc_interface("1AO7", "A6 + Tax (WT)"),
    ]

    # 4. Unified Cross-System Dimensionless Synthesis (Theorem 6)
    with open(os.path.join(RES_DIR, "module2_ribosome_kinetics_pareto.json"), encoding="utf-8") as fh:
        m2 = json.load(fh)
    with open(os.path.join(RES_DIR, "module3_tcr_proofreading_audit.json"), encoding="utf-8") as fh:
        m3 = json.load(fh)

    unified = []
    for entry in m2["atlas_entries"]:
        if entry["id"] in ("Ecoli_WT_Polymix_37C", "Ecoli_WT_HiFi_20C", "Ecoli_SmP_rpsL_20C", "Ecoli_ram_rpsD_20C", "Ecoli_WT_HighMg_20C", "Ecoli_WT_Vio1mM_37C", "Human_80S_25C"):
            unified.append({
                "system": entry["label"],
                "class": "Ribosome (Translation)",
                "N_eff": 1.0,
                "G_KPR_gain": float(entry["F_proofreading"]),
                "dissipation_kBT": float(entry["sigma_kBT_per_aa"]),
                "speed_or_sens_retention": float(1.0 / entry["C_GTP_R"]),
                "E_KPR_efficiency": float(entry["E_KPR_efficiency"]),
            })

    # Add TCRs from Module 3 Theorem 5/6 (using powered empirical median alpha = 2.0..2.8 -> N_eff = 2.7 for typical human TCR)
    t5 = m3["theorem5_pareto_nstar"]
    for n_val in [0, 1, 2, 3]:
        row = next(r for r in t5["sweep"] if r["N"] == n_val)
        unified.append({
            "system": f"TCR KPR model (N={n_val}, typical x=0.30, rho=10)",
            "class": "TCR (Immune Receptor)",
            "N_eff": float(n_val),
            "G_KPR_gain": float(row["D_specificity"] / t5["rho_self_foreign"]),
            "dissipation_kBT": float(max(row["total_phos_per_signal"], 0.0) * 20.0),
            "speed_or_sens_retention": float(1.0 / row["P_sensitivity_penalty"]),
            "E_KPR_efficiency": float(row["E_KPR_efficiency"]),
        })

    # Add equilibrium receptor families benchmark (Cytokine/RTK/GPCR: N_eff ~ 0, G_KPR ~ 1)
    for fam in ["Cytokine Receptor", "RTK", "GPCR"]:
        if fam in m3["pettmann2021_multireceptor"]["families_powered_sig"]:
            fs = m3["pettmann2021_multireceptor"]["families_powered_sig"][fam]
            unified.append({
                "system": f"{fam} (median alpha={fs['median']:.2f}, n={fs['n']})",
                "class": "Equilibrium Receptor",
                "N_eff": 0.0,
                "G_KPR_gain": 1.0,
                "dissipation_kBT": 0.0,
                "speed_or_sens_retention": 1.0,
                "E_KPR_efficiency": 0.0,
            })

    out = {
        "module": "module5_structural_decoding_audit",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[OBSERVED DATA] + [CONDITIONAL MATH]",
        "rcsb_metadata_hygiene_audit": meta,
        "ecoli_70S_decoding_center_closure": ecoli_dc,
        "human_80S_decoding_center_closure": human_dc,
        "tcr_pmhc_interface_audit": tcr_int,
        "unified_cross_system_synthesis": unified,
    }
    clean = _clean_nan(out)
    out_path = os.path.join(RES_DIR, "module5_structural_decoding_audit.json")
    with open(out_path, "w", encoding="utf-8") as fh:
        json.dump(clean, fh, indent=2, allow_nan=False)
    print(f"OK: Module 5 saved -> {out_path}")
    print("  RCSB hygiene mutations:", [(m["pdb_id"], m["resolution_A"], m["total_engineered_mutations"]) for m in meta])
    for dc in ecoli_dc:
        print(f"  E. coli {dc['pdb_id']} ({dc.get('rRNA_chain')}): {dc.get('status')} | {dc.get('substrate_contact_distances')}")
    for dc in human_dc:
        print(f"  Human {dc['pdb_id']} ({dc.get('rRNA_chain')}): {dc.get('status')} | {dc.get('substrate_contact_distances')}")
    for ti in tcr_int:
        print(f"  TCR {ti['pdb_id']}: tot4A={ti['tcr_pmhc_contacts_4A']}, hb={ti['tcr_pmhc_hbonds_3p5A']}, pep_tcr4A={ti['peptide_tcr_contacts_4A']}, pep_mhc4A={ti['peptide_mhc_contacts_4A']}")


if __name__ == "__main__":
    main()
