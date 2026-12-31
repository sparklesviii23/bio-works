#!/usr/bin/env python3
"""
Module 3 — 16-PDB Two-Metal-Ion Active-Site & Role-Swap Structural Audit.

Audits 8 3'->5' Thg1/TLP structures vs 8 5'->3' four-class workhorse polymerases:
  3'->5' Thg1/TLP: 3OTB, 3WBZ, 3WC0, 5XOX, 4KGK, 4KGM, 5AXL, 5AXN
  5'->3' 4-class:  3KTQ (Taq), 1T7P (T7 DNAP), 3IAY (Pol d, Ca trap), 1S76 (T7 RNAP),
                   1RTD (HIV-1 RT), 4MH8 (M-MLV RT), 1HI0 (Phi6 RdRP), 6T0V (Flu PB1 RdRP)

Computes:
  - RCSB GraphQL resolution, engineered-mutation counts, UniProt IDs, ligands
  - Exact inter-metal catalytic distance d(Me_A, Me_B) testing Theorem 6 invariance
  - Nearest acidic Asp/Glu carboxylate triad coordination distances
  - Nearest protein side-chain steric-gate distance to nucleotide ribose C2'/O2' (Theorem 7)

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module3_pdb16_twometal_audit.json
"""

import gzip
import json
import math
import os
import subprocess
import time
import numpy as np
from scipy import stats

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CACHE_PDB = os.path.join(STUDY_DIR, ".cache_data", "pdb")
RES_DIR = os.path.join(STUDY_DIR, "results")
os.makedirs(CACHE_PDB, exist_ok=True)
os.makedirs(RES_DIR, exist_ok=True)

PDB_META = [
    ("3OTB", "3'->5'", "Human Thg1 + dGTP"),
    ("3WBZ", "3'->5'", "C. albicans Thg1 + ATP"),
    ("3WC0", "3'->5'", "C. albicans Thg1 + GTP"),
    ("5XOX", "3'->5'", "S. cerevisiae Thg1 + GTP"),
    ("4KGK", "3'->5'", "BtTLP + GTP"),
    ("4KGM", "3'->5'", "BtTLP + ATP"),
    ("5AXL", "3'->5'", "Archaeal TLP + GTP"),
    ("5AXN", "3'->5'", "Archaeal TLP + tRNA + GDPNP"),
    ("3KTQ", "5'->3'", "Taq DNAP + dCTP"),
    ("1T7P", "5'->3'", "T7 DNAP + ddGTP"),
    ("3IAY", "5'->3'", "Pol delta + dCTP (Ca trap)"),
    ("1S76", "5'->3'", "T7 RNAP + AMPcPP"),
    ("1RTD", "5'->3'", "HIV-1 RT + TTP"),
    ("4MH8", "5'->3'", "M-MLV RT (apo)"),
    ("1HI0", "5'->3'", "Phi6 RdRP + GTP"),
    ("6T0V", "5'->3'", "Flu A PB1 RdRP + UTP"),
]
METAL_RES = {"MG", "MN", "CA"}
NTP_RES = {"ATP", "GTP", "CTP", "UTP", "TTP", "DGT", "DCT", "DCP", "DTP", "DG3", "APC", "GNP", "2KH"}


def _clean_nan(obj):
    if isinstance(obj, dict):
        return {str(k): _clean_nan(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [_clean_nan(v) for v in obj]
    if isinstance(obj, (bool, np.bool_)):
        return bool(obj)
    if isinstance(obj, (int, np.integer)):
        return int(obj)
    if isinstance(obj, (float, np.floating)):
        v = float(obj)
        if not math.isfinite(v):
            return None
        return v
    return obj


def _dl(url, path, min_sz=1000):
    if os.path.exists(path) and os.path.getsize(path) >= min_sz:
        return True
    for i in range(4):
        r = subprocess.run(["curl", "-sfL", "--max-time", "60", "-o", path, url], capture_output=True, text=True)
        if r.returncode == 0 and os.path.exists(path) and os.path.getsize(path) >= min_sz:
            return True
        time.sleep(2.0 * (i + 1))
    return False


def graphql_audit(ids):
    q = """query($ids: [String!]!) {
      entries(entry_ids: $ids) {
        rcsb_id
        rcsb_entry_info { resolution_combined experimental_method }
        struct { title }
        polymer_entities {
          entity_poly { rcsb_mutation_count }
          rcsb_polymer_entity_container_identifiers { uniprot_ids }
        }
        nonpolymer_entities { pdbx_entity_nonpoly { comp_id } }
      }
    }"""
    r = subprocess.run(
        ["curl", "-sfL", "--max-time", "30", "-X", "POST", "https://data.rcsb.org/graphql",
         "-H", "Content-Type: application/json", "-d", json.dumps({"query": q, "variables": {"ids": ids}})],
        capture_output=True, text=True,
    )
    assert r.returncode == 0 and r.stdout, "RCSB GraphQL failed"
    mp = {}
    for e in json.loads(r.stdout).get("data", {}).get("entries", []):
        res = ((e.get("rcsb_entry_info") or {}).get("resolution_combined") or [None])[0]
        muts = sum((pe.get("entity_poly") or {}).get("rcsb_mutation_count") or 0 for pe in (e.get("polymer_entities") or []))
        ups = sorted(set(u for pe in (e.get("polymer_entities") or []) for u in ((pe.get("rcsb_polymer_entity_container_identifiers") or {}).get("uniprot_ids") or [])))
        ligs = sorted(set(n["pdbx_entity_nonpoly"]["comp_id"] for n in (e.get("nonpolymer_entities") or []) if n.get("pdbx_entity_nonpoly")))
        mp[e["rcsb_id"]] = {
            "resolution_A": float(res) if res is not None else None,
            "engineered_mutations": int(muts),
            "uniprot_ids": ups[:3],
            "ligands": ligs,
        }
    return mp


def parse_cif_geometry(cif_gz_path):
    metals = []      # (comp, ch, seq, xyz)
    ntp_atoms = []   # (comp, ch, seq, aname, xyz)
    prot_atoms = []  # (comp, ch, seq, aname, xyz)
    in_a = False
    rh = False
    cm = {}
    hi = 0
    with gzip.open(cif_gz_path, "rt", encoding="utf-8", errors="replace") as fh:
        for line in fh:
            s = line.strip()
            if s == "loop_":
                in_a = False; rh = True; cm = {}; hi = 0; continue
            if rh:
                if s.startswith("_atom_site."):
                    in_a = True; cm[s] = hi; hi += 1; continue
                rh = False
            if in_a:
                if not s or s.startswith("#") or s.startswith("_"):
                    in_a = False
                    if s == "loop_":
                        rh = True; cm = {}; hi = 0
                    continue
                p = s.split()
                if len(p) < len(cm):
                    continue
                grp = p[cm["_atom_site.group_PDB"]]
                comp = p[cm.get("_atom_site.auth_comp_id", cm["_atom_site.label_comp_id"])]
                ch = p[cm.get("_atom_site.auth_asym_id", cm["_atom_site.label_asym_id"])]
                seq = p[cm.get("_atom_site.auth_seq_id", cm["_atom_site.label_seq_id"])]
                an = p[cm.get("_atom_site.auth_atom_id", cm["_atom_site.label_atom_id"])].strip('"')
                xyz = np.array([float(p[cm["_atom_site.Cartn_x"]]), float(p[cm["_atom_site.Cartn_y"]]), float(p[cm["_atom_site.Cartn_z"]])], dtype=float)
                if grp == "HETATM" and comp in METAL_RES:
                    metals.append((comp, ch, seq, xyz))
                elif grp == "HETATM" and comp in NTP_RES:
                    ntp_atoms.append((comp, ch, seq, an, xyz))
                elif grp == "ATOM" and comp in ("ASP", "GLU", "TYR", "PHE", "HIS", "LEU", "ILE", "VAL", "MET", "TRP", "GLY", "ALA", "SER", "THR", "ASN", "GLN", "ARG", "LYS", "CYS", "PRO"):
                    prot_atoms.append((comp, ch, seq, an, xyz))

    # Find active-site two-metal-ion pair (closest pair of metals in [2.6, 5.5] A near NTP or acidic triad)
    best_pair = None
    best_d = 999.0
    acid_atoms = [a for a in prot_atoms if a[0] in ("ASP", "GLU") and a[3] in ("OD1", "OD2", "OE1", "OE2")]
    acid_xyz = np.array([a[4] for a in acid_atoms], dtype=float) if acid_atoms else np.zeros((0, 3))

    for i in range(len(metals)):
        for j in range(i + 1, len(metals)):
            d = float(np.linalg.norm(metals[i][3] - metals[j][3]))
            if 2.5 <= d <= 5.5:
                # Prefer metal pair closest to acidic Asp/Glu carboxylates
                mid = 0.5 * (metals[i][3] + metals[j][3])
                if len(acid_xyz) > 0:
                    d_ac = float(np.min(np.linalg.norm(acid_xyz - mid, axis=1)))
                else:
                    d_ac = 0.0
                if d_ac <= 4.5 and d < best_d:
                    best_d = d
                    best_pair = (metals[i], metals[j], mid, d_ac)

    # Fallback: closest pair of metals in [2.5, 6.0] A even if slightly looser
    if best_pair is None:
        for i in range(len(metals)):
            for j in range(i + 1, len(metals)):
                d = float(np.linalg.norm(metals[i][3] - metals[j][3]))
                if 2.5 <= d <= 6.0 and d < best_d:
                    best_d = d
                    mid = 0.5 * (metals[i][3] + metals[j][3])
                    d_ac = float(np.min(np.linalg.norm(acid_xyz - mid, axis=1))) if len(acid_xyz) > 0 else None
                    best_pair = (metals[i], metals[j], mid, d_ac)

    # Count distinct Asp/Glu residues coordinating active-site metal pair within 3.2 A
    n_coord_acid = 0
    coord_res = []
    if best_pair is not None and len(acid_atoms) > 0:
        m1, m2 = best_pair[0][3], best_pair[1][3]
        seen_r = set()
        for a in acid_atoms:
            if min(float(np.linalg.norm(a[4] - m1)), float(np.linalg.norm(a[4] - m2))) <= 3.3:
                rk = (a[1], a[0], a[2])
                if rk not in seen_r:
                    seen_r.add(rk)
                    coord_res.append(f"{a[0]}{a[2]}({a[1]})")
        n_coord_acid = len(seen_r)

    # Nearest protein side-chain heavy atom to incoming NTP C2'/O2' (Theorem 7 sugar-gate check!)
    sugar_gate = None
    c2_atoms = [a for a in ntp_atoms if a[3] in ("C2'", "C2*", "O2'", "O2*")]
    if c2_atoms and prot_atoms:
        # Pick C2' closest to active site (or first)
        target_c2 = c2_atoms[0]
        if best_pair is not None:
            mid = best_pair[2]
            target_c2 = min(c2_atoms, key=lambda a: float(np.linalg.norm(a[4] - mid)))
        p_side = [a for a in prot_atoms if a[3] not in ("N", "CA", "C", "O")]
        if p_side:
            dists = [float(np.linalg.norm(a[4] - target_c2[4])) for a in p_side]
            idx_min = int(np.argmin(dists))
            ga = p_side[idx_min]
            sugar_gate = {
                "ntp": target_c2[0],
                "atom_ref": target_c2[3],
                "nearest_residue": f"{ga[0]}{ga[2]}({ga[1]})",
                "nearest_atom": ga[3],
                "distance_A": dists[idx_min],
            }

    return {
        "n_metals_total": len(metals),
        "metal_pair_dist_A": float(best_d) if best_pair is not None else None,
        "metal_pair_types": f"{best_pair[0][0]}-{best_pair[1][0]}" if best_pair is not None else None,
        "min_acid_dist_A": float(best_pair[3]) if (best_pair is not None and best_pair[3] is not None) else None,
        "n_coordinating_acid_residues": n_coord_acid,
        "coordinating_acids": sorted(coord_res),
        "sugar_gate_probe": sugar_gate,
    }


def main():
    ids = [p[0] for p in PDB_META]
    gmeta = graphql_audit(ids)

    records = []
    for pid, direction, label in PDB_META:
        path = os.path.join(CACHE_PDB, f"{pid}.cif.gz")
        assert _dl(f"https://files.rcsb.org/download/{pid}.cif.gz", path), f"Failed download {pid}"
        geom = parse_cif_geometry(path)
        gm = gmeta[pid]
        has_ca_trap = "CA" in gm["ligands"] and "MG" not in gm["ligands"] and "MN" not in gm["ligands"]
        records.append({
            "pdb_id": pid,
            "direction": direction,
            "label": label,
            "resolution_A": gm["resolution_A"],
            "engineered_mutations": gm["engineered_mutations"],
            "uniprot_ids": gm["uniprot_ids"],
            "ligands": gm["ligands"],
            "ca_trap_flag": has_ca_trap,
            **geom,
        })

    d_35 = [r["metal_pair_dist_A"] for r in records if r["direction"] == "3'->5'" and r["metal_pair_dist_A"] is not None]
    d_53 = [r["metal_pair_dist_A"] for r in records if r["direction"] == "5'->3'" and r["metal_pair_dist_A"] is not None]
    u_st, p_st = stats.mannwhitneyu(d_35, d_53, alternative="two-sided") if (len(d_35) >= 2 and len(d_53) >= 2) else (None, None)

    out = {
        "module": "module3_pdb16_twometal_audit",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[OBSERVED DATA] + [CONDITIONAL MATH]",
        "n_structures": len(records),
        "records": records,
        "inter_metal_comparison": {
            "3to5_Thg1_TLP": {"n": len(d_35), "mean_A": float(np.mean(d_35)), "sd_A": float(np.std(d_35, ddof=1)) if len(d_35) > 1 else 0.0, "values_A": d_35},
            "5to3_four_class": {"n": len(d_53), "mean_A": float(np.mean(d_53)), "sd_A": float(np.std(d_53, ddof=1)) if len(d_53) > 1 else 0.0, "values_A": d_53},
            "delta_mean_A": float(np.mean(d_35) - np.mean(d_53)),
            "mannwhitney_U": float(u_st) if u_st is not None else None,
            "mannwhitney_p": float(p_st) if p_st is not None else None,
            "interpretation": "Testing Theorem 6: sub-angstrom overlap in inter-metal spacing supports local two-metal-ion transition-state equivalence across opposite synthesis directions.",
        },
        "hygiene_flags": {
            "engineered_mutation_pdbs": [r["pdb_id"] for r in records if r["engineered_mutations"] > 0],
            "ca_trap_pdbs": [r["pdb_id"] for r in records if r["ca_trap_flag"]],
        },
    }
    out_path = os.path.join(RES_DIR, "module3_pdb16_twometal_audit.json")
    with open(out_path, "w", encoding="utf-8") as fh:
        json.dump(_clean_nan(out), fh, indent=2, allow_nan=False)
    print(f"OK: Module 3 saved ({len(records)} PDBs) -> {out_path}")
    print(f"  3'->5' MeA-MeB: n={len(d_35)}, mean={np.mean(d_35):.2f} A | 5'->3' MeA-MeB: n={len(d_53)}, mean={np.mean(d_53):.2f} A (p={p_st})")
    print(f"  Flags: mut={out['hygiene_flags']['engineered_mutation_pdbs']}, ca_trap={out['hygiene_flags']['ca_trap_pdbs']}")
    for r in records:
        sg = r["sugar_gate_probe"]
        sg_s = f"{sg['nearest_residue']}:{sg['distance_A']:.2f}A" if sg else "-"
        print(f"  {r['pdb_id']} ({r['direction']}) dMe={r['metal_pair_dist_A']} acid={r['n_coordinating_acid_residues']} gate={sg_s}")


if __name__ == "__main__":
    main()
