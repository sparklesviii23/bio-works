#!/usr/bin/env python3
"""
CPU-Only Starting-Structure Provenance & Baker-Hubbard Geometric H-Bond Audit (ActRIIA-Fc)
==========================================================================================
Strictly CPU-only (PDBFixer protonation at pH 7.4 + NumPy geometry; ZERO OpenMM GPU context).
Does NOT touch or overlap with any running GPU simulation or b3/b4/b5 scripts.

Audits:
  1. Structural provenance of each starting complex (experimental crystal vs. homology
     template superposition, explicitly flagging 7PPA BMP10:BMPRII two-step placement).
  2. Explicit separation of:
       - heavy-atom interface contacts (< 4.5 A)
       - distance-cutoff polar N/O pairs (< 3.5 A)  [NOT rigorous hydrogen bonds]
       - Baker-Hubbard geometric hydrogen bonds (d_DA <= 3.5 A, d_HA <= 2.5 A,
         angle(D-H...A) >= 120 deg)
  3. Honest 7-claim Supported vs. Unknown boundary table and legacy filename disclosure
     (w8_3_1ns_md_saltbridge_stability.csv actually ran 500 ps = 0.5 ns per complex,
     1 seed per complex, 9 x 0.5 ns = 4.5 ns cumulative).

Outputs (portable relative paths):
  - ../results/actriia_starting_structure_provenance.csv
  - ../results/actriia_claim_support_audit.csv
"""
from __future__ import annotations

import os
from pathlib import Path

import numpy as np
import pandas as pd
from pdbfixer import PDBFixer

HERE = Path(__file__).resolve().parent
MOD = HERE.parent  # pulmonary-hypertension-positive-frontiers/
RES = MOD / "results"
RES.mkdir(parents=True, exist_ok=True)


def find_pdb_dir() -> Path:
    env = os.environ.get("PH_PDB_DIR")
    if env and Path(env).exists():
        return Path(env)
    for cand in [
        Path.home() / "Projects/bio/ph-positive-frontiers/structures/atomistic_md",
        MOD / "structures/atomistic_md",
    ]:
        if cand.exists():
            return cand
    raise FileNotFoundError("Could not find verified_ActRIIA_*.pdb directory. Set PH_PDB_DIR.")


PROVENANCE_META = {
    "verified_ActRIIA_ActA_7U5P.pdb": {
        "ligand": "ActivinA_7U5P",
        "origin_type": "experimental_crystal_complex",
        "source_pdbs": "7U5P",
        "alignment_method": "native ActRIIA:Activin A crystal interface (no superposition)",
        "template_uncertainty": "low (experimental cognate complex)",
    },
    "verified_ActRIIA_BMP10_7PPA.pdb": {
        "ligand": "BMP10_7PPA",
        "origin_type": "two_step_homology_superposition",
        "source_pdbs": "7PPA (BMP10:BMPRII), 4FAO (BMP9:ActRIIB), 7U5P (ActRIIA)",
        "alignment_method": "BMP10(7PPA:A)->BMP9(4FAO) + ActRIIA(7U5P)->ActRIIB(4FAO)",
        "template_uncertainty": "moderate-high (7PPA is BMP10:BMPRII, not ActRIIA)",
    },
    "verified_ActRIIA_BMP9_4FAO.pdb": {
        "ligand": "BMP9_4FAO",
        "origin_type": "single_step_receptor_superposition",
        "source_pdbs": "4FAO (BMP9:ActRIIB), 7U5P (ActRIIA)",
        "alignment_method": "ActRIIA(7U5P)->ActRIIB(4FAO) backbone superposition",
        "template_uncertainty": "moderate (ActRIIB substituted by ActRIIA)",
    },
    "verified_6mac_ActRIIA_GDF11.pdb": {
        "ligand": "GDF11_6MAC",
        "origin_type": "single_step_receptor_superposition",
        "source_pdbs": "6MAC (GDF11:ActRIIB), 7U5P (ActRIIA)",
        "alignment_method": "ActRIIA(7U5P)->ActRIIB(6MAC) backbone superposition",
        "template_uncertainty": "moderate (ActRIIB substituted by ActRIIA)",
    },
    "verified_2goo_ActRIIA_BMP2.pdb": {
        "ligand": "BMP2_2GOO",
        "origin_type": "experimental_crystal_complex",
        "source_pdbs": "2GOO",
        "alignment_method": "native ActRIIA:BMP2 crystal interface (no superposition)",
        "template_uncertainty": "low (experimental cognate complex)",
    },
}


def find_i83_offset(top) -> int:
    seq = [(int(r.id), r.name) for ch in top.chains() if ch.id == "A" for r in ch.residues()]
    for i in range(len(seq) - 7):
        if [seq[j][1] for j in range(i, i + 3)] == ["CYS", "TRP", "LEU"] and seq[i + 4][1] == "ILE":
            return seq[i + 4][0] - 83
    return 0


def count_interface_geometry(top, xyz_a: np.ndarray) -> dict:
    atoms = list(top.atoms())
    # Heavy-atom contacts (< 4.5 A) and clashes (< 2.0 A)
    ha_a = [a.index for a in atoms if a.residue.chain.id == "A" and a.element and a.element.symbol != "H"]
    ha_b = [a.index for a in atoms if a.residue.chain.id == "B" and a.element and a.element.symbol != "H"]
    d_ab = np.sqrt(((xyz_a[ha_a][:, None, :] - xyz_a[ha_b][None, :, :]) ** 2).sum(axis=-1))
    clashes_2p0 = int((d_ab < 2.0).sum())
    contacts_4p5 = int((d_ab < 4.5).sum())

    # Distance-only polar N/O pairs (< 3.5 A) — NOT geometric hydrogen bonds
    po_a = [a.index for a in atoms if a.residue.chain.id == "A" and a.element and a.element.symbol in ("N", "O")]
    po_b = [a.index for a in atoms if a.residue.chain.id == "B" and a.element and a.element.symbol in ("N", "O")]
    d_po = np.sqrt(((xyz_a[po_a][:, None, :] - xyz_a[po_b][None, :, :]) ** 2).sum(axis=-1))
    polar_3p5 = int((d_po < 3.5).sum())

    # Rigorous Baker-Hubbard geometric H-bonds: d_DA <= 3.5 A, d_HA <= 2.5 A, angle(D-H-A) >= 120 deg
    dh_a, dh_b = [], []
    for a1, a2 in top.bonds():
        e1 = a1.element.symbol if a1.element else ""
        e2 = a2.element.symbol if a2.element else ""
        if e1 in ("N", "O") and e2 == "H":
            d_at, h_at = a1, a2
        elif e2 in ("N", "O") and e1 == "H":
            d_at, h_at = a2, a1
        else:
            continue
        if d_at.residue.chain.id == "A":
            dh_a.append((d_at.index, h_at.index))
        elif d_at.residue.chain.id == "B":
            dh_b.append((d_at.index, h_at.index))

    def count_dir(dh_list, acc_list) -> int:
        n_hb = 0
        acc_xyz = xyz_a[acc_list]
        for di, hi in dh_list:
            rd, rh = xyz_a[di], xyz_a[hi]
            v_da = acc_xyz - rd
            d_da = np.linalg.norm(v_da, axis=1)
            mask = d_da <= 3.5
            if not mask.any():
                continue
            cand_acc = acc_xyz[mask]
            v_ha = cand_acc - rh
            d_ha = np.linalg.norm(v_ha, axis=1)
            mask2 = d_ha <= 2.5
            if not mask2.any():
                continue
            u = rd - rh
            un = np.linalg.norm(u)
            if un < 1e-6:
                continue
            v = v_ha[mask2]
            vn = d_ha[mask2]
            # angle(D-H-A) >= 120 deg <=> cos(angle) <= -0.5
            cos_ang = (v @ u) / (vn * un)
            n_hb += int((cos_ang <= -0.5).sum())
        return n_hb

    hb_a_to_b = count_dir(dh_a, po_b)
    hb_b_to_a = count_dir(dh_b, po_a)
    return {
        "static_clashes_lt2p0A": clashes_2p0,
        "static_heavy_contacts_4p5A": contacts_4p5,
        "static_polar_NO_pairs_3p5A_dist_only": polar_3p5,
        "static_baker_hubbard_hbonds_ge120deg": hb_a_to_b + hb_b_to_a,
        "hbonds_A_donor_to_B": hb_a_to_b,
        "hbonds_B_donor_to_A": hb_b_to_a,
    }


def main() -> None:
    pdb_dir = find_pdb_dir()
    variants = [
        ("WT", []),
        ("I83N", [(83, "ILE", "ASN")]),
        ("I83N_Y51S", [(83, "ILE", "ASN"), (51, "TYR", "SER")]),
    ]
    rows = []
    for fname, meta in PROVENANCE_META.items():
        fpath = pdb_dir / fname
        if not fpath.exists():
            continue
        for vname, muts in variants:
            fixer = PDBFixer(filename=str(fpath))
            fixer.removeHeterogens(keepWater=False)
            off = find_i83_offset(fixer.topology)
            if muts:
                rmap = {int(r.id): r.name for ch in fixer.topology.chains() if ch.id == "A" for r in ch.residues()}
                mut_strs = [f"{rmap[pos + off]}-{pos + off}-{new_aa}" for pos, _, new_aa in muts]
                fixer.applyMutations(mut_strs, "A")
            fixer.missingResidues = {}
            fixer.findNonstandardResidues()
            fixer.replaceNonstandardResidues()
            fixer.findMissingAtoms()
            fixer.addMissingAtoms()
            fixer.addMissingHydrogens(7.4)
            # Positions in Angstroms (OpenMM Quantity)
            xyz_a = np.array([[p.x * 10.0, p.y * 10.0, p.z * 10.0] for p in fixer.positions])
            geom = count_interface_geometry(fixer.topology, xyz_a)
            rows.append({
                "pdb_file": fname,
                "variant": vname,
                **meta,
                **geom,
            })

    df_prov = pd.DataFrame(rows)
    out_prov = RES / "actriia_starting_structure_provenance.csv"
    df_prov.to_csv(out_prov, index=False)
    print(f"Saved {out_prov} ({len(df_prov)} rows):")
    print(df_prov[["ligand", "variant", "origin_type", "static_heavy_contacts_4p5A", "static_polar_NO_pairs_3p5A_dist_only", "static_baker_hubbard_hbonds_ge120deg"]].to_string(index=False))

    # Build explicit Claim-Support Audit table + legacy filename disclosure
    claim_rows = [
        {"claim": "Altered simulated interface geometry (I83N+Y51S vs WT)", "status": "SUPPORTED_IN_SIMULATION", "evidence_tier": "Tier2_Computational", "basis_or_gap": "Static protonated geometry and 500 ps explicit-solvent TIP3P MD (seed 9100)."},
        {"claim": "Reduced simulated BMP10 heavy-atom contacts (-17.3%)", "status": "SUPPORTED_IN_SIMULATION_SINGLE_SEED", "evidence_tier": "Tier2_Computational", "basis_or_gap": "Legacy w8_3_1ns_md_saltbridge_stability.csv actually ran 500 ps (0.5 ns) per system, 1 trajectory/system (9x0.5 ns = 4.5 ns cumulative)."},
        {"claim": "Rigorous hydrogen-bond count vs distance-cutoff polar pairs", "status": "CORRECTED_CPU_STATIC_MD_PENDING", "evidence_tier": "Tier2_Computational", "basis_or_gap": "Legacy mean_polar_3p5A counts N/O pairs <3.5 A (distance only); static Baker-Hubbard H-bonds (angle >=120 deg) exported here."},
        {"claim": "Preserved experimental Activin A affinity (SPR/BLI Kd)", "status": "UNKNOWN_REQUIRES_WETLAB", "evidence_tier": "Tier4_Experimental_Open", "basis_or_gap": "Contact counts do not determine binding free energy (solvent, entropy, conformational rearrangement)."},
        {"claim": "Reduced experimental BMP10 / BMP9 affinity (SPR/BLI Kd)", "status": "UNKNOWN_REQUIRES_WETLAB", "evidence_tier": "Tier4_Experimental_Open", "basis_or_gap": "7PPA is BMP10:BMPRII aligned by two-step superposition; requires experimental binding assay."},
        {"claim": "Correct folding and thermal stability of engineered construct", "status": "UNKNOWN_REQUIRES_WETLAB", "evidence_tier": "Tier4_Experimental_Open", "basis_or_gap": "Requires recombinant expression, SEC-MALS, and DSF/CD Tm measurement."},
        {"claim": "Improved therapeutic selectivity and reduced clinical bleeding", "status": "UNKNOWN_REQUIRES_CLINICAL", "evidence_tier": "Tier4_Experimental_Open", "basis_or_gap": "Requires in-vitro SMAD1/5/8 vs SMAD2/3 assays, in-vivo testing, and human clinical trials."},
    ]
    out_claims = RES / "actriia_claim_support_audit.csv"
    pd.DataFrame(claim_rows).to_csv(out_claims, index=False)
    print(f"\nSaved {out_claims} ({len(claim_rows)} rows).")


if __name__ == "__main__":
    main()
