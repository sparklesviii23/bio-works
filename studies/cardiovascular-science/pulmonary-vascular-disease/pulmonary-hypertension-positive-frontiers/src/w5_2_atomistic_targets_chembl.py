#!/usr/bin/env python3
import os
"""
Wave 5 — Pillar B: REAL ChEMBL Experimental nM Bioactivity Profiles + REAL Atomistic 3D Crystal
Structure Analysis of EPAS1+Belzutifan (7W80), BMPR2 Kinase (3G2F), and KCNK3/TASK-1 (6RV2)

Replaces all hand-tuned drug-target assumptions (U5 Dasatinib vs Methamphetamine, U12 Belzutifan vs
CKD PHD-inhibitors, Topic 6 BMPR2 kinase domain mutations) with:
  1. Exact normalized experimental IC50/Ki/Kd/EC50 (nM) from ChEMBL across 10 PH drugs/toxins.
  2. Exact heavy-atom 3D pocket & hydrogen-bond/contact geometry of:
     - 7W80: Human HIF-2alpha (EPAS1) PAS-B bound to Belzutifan (PT2977)
     - 3G2F: Human BMPR2 kinase domain mapped against canonical PAH missense mutations
             (ATP-binding vs catalytic-loop vs activation-segment vs buried hydrophobic core)
     - 6RV2: Human KCNK3 (TASK-1) potassium channel selectivity filter & PAH loss-of-function sites
"""

import gzip
import json
import math
from pathlib import Path
import numpy as np
import pandas as pd
from Bio.PDB import MMCIFParser

RES = Path(__file__).resolve().parents[1] / "results"
CHEMBL_DIR = RES / "w5_chembl"
ST_DIR = Path(os.environ.get("PH_STRUCT_DIR", str(Path.home() / "Projects/bio/ph-positive-frontiers/structures"))) if not (Path(__file__).resolve().parents[1] / "structures").exists() else (Path(__file__).resolve().parents[1] / "structures")


def summarize_chembl_bioactivities():
    drug_map = {
        "CHEMBL1421":    ("Dasatinib",       "U5_Reversible_Drug_PAH"),
        "CHEMBL1201201": ("Methamphetamine", "U5_Irreversible_Toxin_PAH"),
        "CHEMBL508":     ("Methamphetamine_salt", "U5_Irreversible_Toxin_PAH"),
        "CHEMBL4585668": ("Belzutifan",      "U12_HIF2a_Inhibitor"),
        "CHEMBL3544988": ("Daprodustat",     "U1_U12_CKD_PHD_Inhibitor"),
        "CHEMBL2338329": ("Roxadustat",      "U1_U12_CKD_PHD_Inhibitor"),
        "CHEMBL4303187": ("Setanaxib",       "F2_NOX4_RV_Lead"),
        "CHEMBL1737":    ("Sildenafil",      "Group1_5_PDE5i"),
        "CHEMBL2103873": ("Macitentan",      "Group1_PoPH_ERA"),
        "CHEMBL2107834": ("Riociguat",       "Group1_4_sGC_Stim"),
        "CHEMBL238804":  ("Selexipag",       "Group1_IP_Agonist"),
    }
    raw_rows = []
    for cid, (dname, role) in drug_map.items():
        p = CHEMBL_DIR / f"act_{cid}.json"
        if not p.exists():
            continue
        d = json.load(open(p))
        for a in d.get("activities", []):
            val = a.get("normalized_value_nM")
            if val is None:
                continue
            try:
                val = float(val)
            except (TypeError, ValueError):
                continue
            if val <= 0:
                continue
            org = a.get("target_organism") or ""
            if org and "Homo sapiens" not in org:
                continue
            raw_rows.append({
                "drug": dname,
                "chembl_id": cid,
                "ph_role": role,
                "target_name": a.get("target_pref_name"),
                "target_chembl_id": a.get("target_chembl_id"),
                "standard_type": a.get("standard_type"),
                "relation": a.get("standard_relation"),
                "value_nM": val,
            })
    df_raw = pd.DataFrame(raw_rows)
    df_raw.to_csv(RES / "w5_2a_chembl_raw_human_bioactivities.csv", index=False)

    # Aggregate median experimental nM potency per drug × target × assay type
    agg = (
        df_raw.groupby(["drug", "ph_role", "target_name", "standard_type"], as_index=False)
        .agg(
            n_measurements=("value_nM", "count"),
            median_nM=("value_nM", "median"),
            min_nM=("value_nM", "min"),
            max_nM=("value_nM", "max"),
        )
        .sort_values(["drug", "median_nM"])
    )
    agg.to_csv(RES / "w5_2b_chembl_target_potency_summary.csv", index=False)
    return agg


def analyze_pdb_atomistic_pockets():
    parser = MMCIFParser(QUIET=True)

    def load(pid):
        with gzip.open(ST_DIR / f"pdb_0000{pid.lower()}.cif.gz", "rt") as f:
            return parser.get_structure(pid.lower(), f)[0]

    # 1. 7W80: EPAS1 (HIF-2alpha PAS-B) + Belzutifan (PT2977)
    m_epas = load("7w80")
    ligs = []
    for ch in m_epas:
        for r in ch:
            if r.id[0] != " " and r.resname not in ("HOH", "SO4", "GOL", "EDO", "CL", "NA", "MG", "ZN", "DMS", "ACT"):
                n_heavy = sum(1 for a in r if a.element != "H")
                if n_heavy >= 15:
                    ligs.append((ch.id, r))
    epas_contacts = []
    if ligs:
        l_ch, lig_res = ligs[0]
        lig_atoms = [a for a in lig_res if a.element != "H"]
        lig_xyz = np.array([a.coord for a in lig_atoms])
        for ch in m_epas:
            for r in ch:
                if r.id[0] != " ":
                    continue
                r_atoms = [a for a in r if a.element != "H"]
                if not r_atoms:
                    continue
                r_xyz = np.array([a.coord for a in r_atoms])
                dmat = np.sqrt(((r_xyz[:, None, :] - lig_xyz[None, :, :]) ** 2).sum(axis=-1))
                dmin = float(dmat.min())
                if dmin <= 4.2:
                    # Check polar H-bond/halogen contacts (< 3.5 A between N/O/F/S)
                    pol_min = 99.0
                    for i, ra in enumerate(r_atoms):
                        for j, la in enumerate(lig_atoms):
                            if ra.element in ("N", "O", "S") and la.element in ("N", "O", "F", "S"):
                                pol_min = min(pol_min, float(dmat[i, j]))
                    epas_contacts.append({
                        "pdb": "7W80", "ligand": lig_res.resname, "chain": ch.id,
                        "residue": f"{r.resname}{r.id[1]}", "min_heavy_dist_A": round(dmin, 2),
                        "min_polar_or_F_dist_A": round(pol_min, 2) if pol_min < 10 else np.nan,
                        "n_atoms_within_4p2A": int((dmat <= 4.2).sum()),
                    })
    df_epas = pd.DataFrame(epas_contacts).sort_values("min_heavy_dist_A")
    df_epas.to_csv(RES / "w5_2c_epas1_belzutifan_7w80_atomic_pocket.csv", index=False)

    # 2. 3G2F: Human BMPR2 Kinase Domain — map canonical PAH pathogenic missense mutations (Topic 6!)
    m_bmpr2 = load("3g2f")
    # Pick main protein chain
    prot_ch = max(m_bmpr2, key=lambda c: sum(1 for r in c if r.id[0] == " "))
    res_dict = {r.id[1]: r for r in prot_ch if r.id[0] == " "}
    all_ca = np.array([r["CA"].coord for r in res_dict.values() if "CA" in r])
    # Find bound ATP/inhibitor ligand in 3G2F for active-site distance
    atp_xyz = None
    for ch in m_bmpr2:
        for r in ch:
            if r.id[0] != " " and r.resname not in ("HOH", "SO4", "GOL", "EDO", "CL", "NA", "MG", "ZN", "PO4"):
                ha = [a.coord for a in r if a.element != "H"]
                if len(ha) >= 12:
                    atp_xyz = np.array(ha)
                    atp_name = r.resname
                    break
    # Classic clinical HPAH/IPAH BMPR2 kinase-domain missense hotspots (ClinVar / Machado et al.)
    pah_muts = [
        (230, "K230E", "Catalytic_Lys_ATP_Binding"),
        (267, "D267N", "AlphaC_Helix_SaltBridge"),
        (332, "R332X_missense_hotspot", "Catalytic_Loop_HRD"),
        (347, "C347Y", "Hydrophobic_Core_Cysteine"),
        (354, "G354V", "DFG_Activation_Motif"),
        (386, "E386K", "APE_Activation_Loop"),
        (410, "W410R", "Core_Helix_F_Scaffold"),
        (420, "C420R", "Buried_Core_Cysteine"),
        (485, "D485G", "C_Lobe_Structural_SaltBridge"),
        (491, "R491W", "Canonical_HPAH_SaltBridge_R491W"),
        (491, "R491Q", "Canonical_HPAH_SaltBridge_R491Q"),
    ]
    bmpr2_rows = []
    for pos, mlabel, role in pah_muts:
        r = res_dict.get(pos)
        if r is None or "CA" not in r:
            continue
        ca = r["CA"].coord
        # Local packing density (number of CA neighbors within 10 A -> proxy for core burial vs surface)
        n_ca_10A = int((np.sqrt(((all_ca - ca) ** 2).sum(axis=1)) <= 10.0).sum()) - 1
        d_atp = float(np.sqrt(((atp_xyz - ca) ** 2).sum(axis=1)).min()) if atp_xyz is not None else np.nan
        # Check intramolecular H-bond / salt-bridge partners (< 3.5 A polar atoms from other residues)
        r_pol = [a.coord for a in r if a.element in ("N", "O")]
        n_sb_hb = 0
        for opos, o_res in res_dict.items():
            if abs(opos - pos) <= 1:
                continue
            o_pol = [a.coord for a in o_res if a.element in ("N", "O")]
            if r_pol and o_pol:
                dm = np.sqrt(((np.array(r_pol)[:, None, :] - np.array(o_pol)[None, :, :]) ** 2).sum(axis=-1))
                if dm.min() < 3.4:
                    n_sb_hb += 1
        mech = (
            "DIRECT_ATP_CATALYTIC_KILL" if d_atp <= 9.0 else
            ("CORE_UNFOLDING_ER_RETENTION" if n_ca_10A >= 18 else "ALLOSTERIC_SURFACE_SALTBRIDGE")
        )
        bmpr2_rows.append({
            "pdb": "3G2F", "chain": prot_ch.id, "mutation": mlabel, "wt_res": f"{r.resname}{pos}",
            "domain_role": role, "CA_neighbors_10A_burial": n_ca_10A,
            "dist_to_ATP_pocket_A": round(d_atp, 2), "native_polar_partners": n_sb_hb,
            "atomistic_failure_class": mech,
        })
    df_bmpr2 = pd.DataFrame(bmpr2_rows)
    df_bmpr2.to_csv(RES / "w5_2d_bmpr2_3g2f_pah_mutations_atomic.csv", index=False)

    # 3. 6RV2: Human KCNK3 (TASK-1) channel — map clinical PAH loss-of-function mutations (G97R, G203D, T8K, E182K, V221L)
    m_kcnk = load("6rv2")
    k_ch = max(m_kcnk, key=lambda c: sum(1 for r in c if r.id[0] == " "))
    k_res = {r.id[1]: r for r in k_ch if r.id[0] == " "}
    k_all_ca = np.array([r["CA"].coord for r in k_res.values() if "CA" in r])
    # Selectivity filter TIGYG (95-99) and TIGFG (201-205) center
    sf_coords = [k_res[p]["CA"].coord for p in [95, 96, 97, 98, 99, 201, 202, 203, 204, 205] if p in k_res and "CA" in k_res[p]]
    sf_center = np.mean(sf_coords, axis=0) if sf_coords else np.zeros(3)
    kcnk_muts = [
        (8,   "T8K",   "N_term_M1_Helix_HPAH"),
        (97,  "G97R",  "Pore1_SelectivityFilter_TIGYG"),
        (182, "E182K", "M3_Transmembrane_HPAH"),
        (203, "G203D", "Pore2_SelectivityFilter_TIGFG"),
        (221, "V221L", "M4_Inner_Vestibule_Gate_HPAH"),
        (244, "L244P", "M4_X_Gate_Drug_Pocket"),
    ]
    k_rows = []
    for pos, mlabel, role in kcnk_muts:
        r = k_res.get(pos)
        if r is None or "CA" not in r:
            continue
        ca = r["CA"].coord
        d_sf = float(np.linalg.norm(ca - sf_center))
        n_ca = int((np.sqrt(((k_all_ca - ca) ** 2).sum(axis=1)) <= 10.0).sum()) - 1
        k_rows.append({
            "pdb": "6RV2", "chain": k_ch.id, "mutation": mlabel, "wt_res": f"{r.resname}{pos}",
            "structural_region": role, "dist_to_K_selectivity_filter_A": round(d_sf, 2),
            "CA_neighbors_10A": n_ca,
        })
    df_kcnk = pd.DataFrame(k_rows)
    df_kcnk.to_csv(RES / "w5_2e_kcnk3_6rv2_pah_mutations_atomic.csv", index=False)

    return df_epas, df_bmpr2, df_kcnk


if __name__ == "__main__":
    print("=== W5.2A/B: Real ChEMBL Human Experimental nM Bioactivities ===")
    agg = summarize_chembl_bioactivities()
    for drug in ["Dasatinib", "Methamphetamine", "Belzutifan", "Daprodustat", "Roxadustat", "Setanaxib", "Macitentan", "Riociguat", "Sildenafil"]:
        sub = agg[agg["drug"] == drug].head(5)
        if len(sub):
            print(f"\n  [{drug}] top human experimental affinities:")
            for _, r in sub.iterrows():
                print(f"    {str(r['target_name'])[:42]:42s} | {r['standard_type']:4s} | median={r['median_nM']:8.2f} nM (n={r['n_measurements']})")

    print("\n=== W5.2C: 7W80 EPAS1 (HIF-2a PAS-B) + Belzutifan Atomic Pocket ===")
    df_epas, df_bmpr2, df_kcnk = analyze_pdb_atomistic_pockets()
    print(df_epas.head(12).to_string(index=False))
    print("\n=== W5.2D: 3G2F BMPR2 Kinase HPAH Mutations Atomic Mapping ===")
    print(df_bmpr2.to_string(index=False))
    print("\n=== W5.2E: 6RV2 KCNK3 (TASK-1) HPAH Mutations Atomic Mapping ===")
    print(df_kcnk.to_string(index=False))
