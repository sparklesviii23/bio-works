"""Module 3: 3D active-site geometry across 14 UniProt-audited PDB protease complexes
and zero-refit structural audit of 19 prospective zero-shot TEV designs (Table-S8).

All claims are [OBSERVED DATA] (direct geometric/statistical computations on public PDB & assay tables).
Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import math
import re
from pathlib import Path
from typing import Dict, List, Optional, Tuple

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

from src.common import (
    AA3_TO_1,
    CACHE,
    DATA,
    PALETTE,
    RESULTS,
    bootstrap_auc_ci,
    ensure_dirs,
    read_json,
    save_fig,
    setup_mpl,
    write_json,
)

# Verified catalytic triad/dyad residues & oxyanion-hole backbone N donors per PDB (chain, resnum)
# Note: for C->A or H->A inactive trapped Michaelis complexes, nucleophilic atom is projected
# along CA->CB (1.80 A for Cys SG, 1.42 A for Ser OG) and explicitly labeled 'projected_Ala_mutant'.
CATALYTIC_SITE_SPECS: Dict[str, Dict[str, object]] = {
    "1LVB": {"nuc": ("A", 151, "SG", True), "base": ("A", 46, "NE2"), "acid": ("A", 81, "OD1"), "oxy": [("A", 149, "N"), ("A", 151, "N")], "p1_res": ("C", 6), "sub_chain": "C", "trap": "C151A"},
    "1LVM": {"nuc": ("A", 151, "SG", False), "base": ("A", 46, "NE2"), "acid": ("A", 81, "OD1"), "oxy": [("A", 149, "N"), ("A", 151, "N")], "p1_res": ("C", 6), "sub_chain": "C", "trap": "none (active C151, product)"},
    "9N7Y": {"nuc": ("A", 151, "SG", True), "base": ("A", 46, "NE2"), "acid": ("A", 81, "OD1"), "oxy": [("A", 149, "N"), ("A", 151, "N")], "p1_res": ("E", 6), "sub_chain": "E", "trap": "C151A"},
    "3RC4": {"nuc": ("A", 1139, "OG", False), "base": ("A", 1057, "NE2"), "acid": ("A", 1081, "OD1"), "oxy": [("A", 1137, "N"), ("A", 1139, "N")], "p1_res": ("B", 13), "sub_chain": "B", "trap": "none (product TRIF)"},
    "3RC5": {"nuc": ("A", 1139, "OG", False), "base": ("A", 1057, "NE2"), "acid": ("A", 1081, "OD1"), "oxy": [("A", 1137, "N"), ("A", 1139, "N")], "p1_res": ("B", 8), "sub_chain": "B", "trap": "none (product MAVS)"},
    "7N89": {"nuc": ("A", 145, "SG", True), "base": ("A", 41, "NE2"), "acid": None, "oxy": [("A", 143, "N"), ("A", 145, "N")], "p1_res": ("C", 5), "sub_chain": "C", "trap": "C145A"},
    "2Q6G": {"nuc": ("A", 145, "SG", False), "base": ("A", 41, "NE2"), "acid": None, "oxy": [("A", 143, "N"), ("A", 145, "N")], "p1_res": ("C", 6), "sub_chain": "C", "trap": "H41A"},
    "1CSE": {"nuc": ("E", 221, "OG", False), "base": ("E", 64, "NE2"), "acid": ("E", 32, "OD1"), "oxy": [("E", 155, "ND2"), ("E", 221, "N")], "p1_res": ("I", 45), "sub_chain": "I", "trap": "none (inhibitor loop)"},
    "1TO2": {"nuc": ("E", 221, "OG", False), "base": ("E", 64, "NE2"), "acid": ("E", 32, "OD1"), "oxy": [("E", 155, "ND2"), ("E", 221, "N")], "p1_res": ("I", 59), "sub_chain": "I", "trap": "none (inhibitor loop)"},
    "2PTC": {"nuc": ("E", 195, "OG", False), "base": ("E", 57, "NE2"), "acid": ("E", 102, "OD1"), "oxy": [("E", 193, "N"), ("E", 195, "N")], "p1_res": ("I", 15), "sub_chain": "I", "trap": "none (BPTI loop)"},
    "2H5I": {"nuc": ("A", 163, "SG", False), "base": ("A", 121, "NE2"), "acid": None, "oxy": [("A", 122, "N"), ("A", 163, "N")], "p1_res": ("C", 4), "sub_chain": "C", "trap": "covalent_aldehyde"},
    "1F1J": {"nuc": ("A", 186, "SG", False), "base": ("A", 144, "NE2"), "acid": None, "oxy": [("A", 145, "N"), ("A", 186, "N")], "p1_res": ("C", 4), "sub_chain": "C", "trap": "covalent_aldehyde"},
    "1T2W": {"nuc": ("A", 184, "SG", True), "base": ("A", 120, "NE2"), "acid": None, "oxy": [], "p1_res": ("D", 4), "sub_chain": "D", "trap": "C184A"},
    "1EKB": {"nuc": ("B", 195, "OG", False), "base": ("B", 57, "NE2"), "acid": ("B", 102, "OD1"), "oxy": [("B", 193, "N"), ("B", 195, "N")], "p1_res": ("C", 6), "sub_chain": "C", "trap": "covalent_CMK"},
}


def _parse_pdb_atoms(pdb_path: Path) -> Dict[Tuple[str, int], Dict[str, Tuple[np.ndarray, str]]]:
    """Return {(chain, resnum): {atom_name: (xyz, resname)}} keeping altloc ' ' or 'A'."""
    residues: Dict[Tuple[str, int], Dict[str, Tuple[np.ndarray, str]]] = {}
    with pdb_path.open("r", encoding="utf-8", errors="replace") as fh:
        for ln in fh:
            if not ln.startswith(("ATOM  ", "HETATM")):
                continue
            alt = ln[16]
            if alt not in (" ", "A"):
                continue
            ch = ln[21]
            rnum = int(ln[22:26].strip())
            icode = ln[26].strip()
            if icode:
                continue
            aname = ln[12:16].strip()
            rname = ln[17:20].strip()
            x = float(ln[30:38])
            y = float(ln[38:46])
            z = float(ln[46:54])
            key = (ch, rnum)
            d = residues.setdefault(key, {})
            if aname not in d:
                d[aname] = (np.array([x, y, z], dtype=float), rname)
    return residues


def _dihedral(p0: np.ndarray, p1: np.ndarray, p2: np.ndarray, p3: np.ndarray) -> float:
    b0 = -1.0 * (p1 - p0)
    b1 = p2 - p1
    b2 = p3 - p2
    b1n = np.linalg.norm(b1)
    if b1n < 1e-8:
        return 0.0
    b1u = b1 / b1n
    v = b0 - np.dot(b0, b1u) * b1u
    w = b2 - np.dot(b2, b1u) * b1u
    x = float(np.dot(v, w))
    y = float(np.dot(np.cross(b1u, v), w))
    return float(np.degrees(np.arctan2(y, x)))


def _angle_deg(a: np.ndarray, b: np.ndarray, c: np.ndarray) -> float:
    v1 = a - b
    v2 = c - b
    n1, n2 = np.linalg.norm(v1), np.linalg.norm(v2)
    if n1 < 1e-8 or n2 < 1e-8:
        return 0.0
    cos_t = float(np.clip(np.dot(v1, v2) / (n1 * n2), -1.0, 1.0))
    return float(np.degrees(np.arccos(cos_t)))


def _find_p1_residue(residues: Dict[Tuple[str, int], Dict[str, Tuple[np.ndarray, str]]], sub_ch: str, target_p1: str, nuc_xyz: np.ndarray, hint_res: int) -> Tuple[int, str]:
    """Locate the scissile P1 residue closest to the catalytic nucleophile on sub_ch."""
    best = (hint_res, "")
    best_d = 1e9
    for (ch, rnum), atoms in residues.items():
        if ch != sub_ch or "C" not in atoms:
            continue
        rname = atoms["C"][1]
        if rname in ("HOH", "ACE", "NME", "NH2"):
            continue
        d = float(np.linalg.norm(atoms["C"][0] - nuc_xyz))
        if d < best_d:
            best_d = d
            best = (rnum, rname)
    return best


def _extract_backbone_rama(residues: Dict[Tuple[str, int], Dict[str, Tuple[np.ndarray, str]]], sub_ch: str, p1_num: int) -> List[Dict[str, object]]:
    out = []
    for offset, lbl in ((-3, "P4"), (-2, "P3"), (-1, "P2"), (0, "P1")):
        rn = p1_num + offset
        cur = residues.get((sub_ch, rn))
        prv = residues.get((sub_ch, rn - 1))
        nxt = residues.get((sub_ch, rn + 1))
        if not cur or "N" not in cur or "CA" not in cur or "C" not in cur:
            continue
        phi = _dihedral(prv["C"][0], cur["N"][0], cur["CA"][0], cur["C"][0]) if (prv and "C" in prv) else None
        psi = _dihedral(cur["N"][0], cur["CA"][0], cur["C"][0], nxt["N"][0]) if (nxt and "N" in nxt) else None
        in_beta = bool(phi is not None and psi is not None and (-170.0 <= phi <= -55.0) and (85.0 <= psi <= 180.0))
        if phi is not None and psi is not None:
            out.append({"pos": lbl, "resnum": rn, "resname": cur["CA"][1], "phi_deg": round(phi, 1), "psi_deg": round(psi, 1), "in_beta_basin": in_beta})
    return out


def _residue_heavy_coords(residues: Dict[Tuple[str, int], Dict[str, Tuple[np.ndarray, str]]], ch: str, rnum: int) -> np.ndarray:
    d = residues.get((ch, rnum), {})
    pts = [v[0] for k, v in d.items() if not k.startswith("H")]
    return np.vstack(pts) if pts else np.empty((0, 3))


def _min_dist_sets(a: np.ndarray, b: np.ndarray) -> float:
    if len(a) == 0 or len(b) == 0:
        return 99.0
    diff = a[:, None, :] - b[None, :, :]
    return float(np.sqrt(np.min(np.sum(diff * diff, axis=2))))


def _tev_1lvb_vs_1lvm_retention() -> Dict[str, object]:
    """Direct atomic test of Theorem 3 alpha_N: contacts retained by cleaved N-term product (1LVM) vs intact substrate (1LVB)."""
    r_sub = _parse_pdb_atoms(CACHE / "1LVB.pdb")
    r_prd = _parse_pdb_atoms(CACHE / "1LVM.pdb")

    def _contacts(res_dict, enz_ch: str, sub_ch: str, sub_rnums: List[int], cutoff: float = 4.5) -> int:
        enz_pts = []
        for (c, rn), atoms in res_dict.items():
            if c == enz_ch:
                for an, (xyz, rnm) in atoms.items():
                    if rnm != "HOH" and not an.startswith("H"):
                        enz_pts.append(xyz)
        enz_arr = np.vstack(enz_pts)
        n_ct = 0
        for srn in sub_rnums:
            d = res_dict.get((sub_ch, srn), {})
            for an, (xyz, _) in d.items():
                if not an.startswith("H"):
                    dists = np.linalg.norm(enz_arr - xyz[None, :], axis=1)
                    n_ct += int(np.sum(dists <= cutoff))
        return n_ct

    # In 1LVB chain C: P6..P1 (E3,N4,L5,Y6,F7,Q8) vs P1'..P3' (S9,G10,T11)
    c_keys = sorted(rn for (c, rn), atoms in r_sub.items() if c == "C" and "CA" in atoms and atoms["CA"][1] in AA3_TO_1)
    p_seq = [(rn, AA3_TO_1[r_sub[("C", rn)]["CA"][1]]) for rn in c_keys]
    seq_str = "".join(a for _, a in p_seq)
    q_pos = seq_str.find("Q")
    if q_pos >= 1:
        p6_p1 = [rn for rn, _ in p_seq[max(0, q_pos - 5) : q_pos + 1]]
        pp_all = [rn for rn, _ in p_seq[q_pos + 1 :]]
    else:
        p6_p1 = c_keys[:-3]
        pp_all = c_keys[-3:]

    ct_p = _contacts(r_sub, "A", "C", p6_p1, 4.5)
    ct_pp = _contacts(r_sub, "A", "C", pp_all, 4.5)
    alpha_n_1lvb = float(ct_p / max(ct_p + ct_pp, 1))

    # Also measure retained contacts in cleaved product 1LVM chain C
    p_keys_m = sorted(rn for (c, rn), atoms in r_prd.items() if c == "C" and "CA" in atoms and atoms["CA"][1] in AA3_TO_1)
    ct_prod = _contacts(r_prd, "A", "C", p_keys_m, 4.5)

    return {
        "intact_1LVB_substrate_seq": seq_str,
        "p6_p1_contacts_4p5A": int(ct_p),
        "p_prime_contacts_4p5A": int(ct_pp),
        "empirical_alpha_N_contact_fraction": round(alpha_n_1lvb, 4),
        "product_1LVM_retained_contacts_4p5A": int(ct_prod),
        "product_1LVM_vs_intact_ratio": round(float(ct_prod / max(ct_p + ct_pp, 1)), 4),
        "product_1LVM_n_residues": int(len(p_keys_m)),
    }


def _audit_table_s8_zeroshot() -> Dict[str, object]:
    """Zero-parameter 3D catalytic-coupling distance (d_min_cat) audit of 19 prospective TEV designs."""
    r_lvb = _parse_pdb_atoms(CACHE / "1LVB.pdb")
    # Catalytic triad + oxyanion-hole strand (His46, Asp81, Cys151, Gly147, Asp148, Gly149, Thr146, Ser150)
    cat_pts = []
    for rn in (46, 81, 146, 147, 148, 149, 150, 151):
        arr = _residue_heavy_coords(r_lvb, "A", rn)
        if len(arr):
            cat_pts.append(arr)
    cat_arr = np.vstack(cat_pts)

    # Also intact triad only (His46, Asp81, Cys151)
    triad_arr = np.vstack([_residue_heavy_coords(r_lvb, "A", rn) for rn in (46, 81, 151)])

    # Check residue positions available in 1LVB chain A
    avail_res = sorted(rn for (c, rn) in r_lvb if c == "A")
    s8 = pd.read_csv(DATA / "tev_19_prospective_zeroshot_designs.csv")
    rows = []
    for _, r in s8.iterrows():
        mut_str = str(r["Mutation"]).strip()
        target_pos = str(r["Targeted Positions"]).strip()
        y_obs = 1 if str(r["Yeast-assay"]).strip().upper() == "CLEAVED" else 0
        y_pgcn = 1 if str(r["PGCN"]).strip().upper() == "CLEAVED" else 0
        pgcn_conf = float(r["PGCN Confidence"])
        # Signed cleavage score for PGCN (probability of CLEAVED)
        p_pgcn_cleaved = pgcn_conf if y_pgcn == 1 else (1.0 - pgcn_conf)
        sites = [int(m) for m in re.findall(r"[A-Z](\d+)[A-Z]", mut_str)]
        d_oxy_list = []
        d_triad_list = []
        missing_sites = []
        for s in sites:
            arr = _residue_heavy_coords(r_lvb, "A", s)
            if len(arr) == 0:
                missing_sites.append(s)
            else:
                d_oxy_list.append(_min_dist_sets(arr, cat_arr))
                d_triad_list.append(_min_dist_sets(arr, triad_arr))
        d_min_oxy = float(min(d_oxy_list)) if d_oxy_list else 99.0
        d_min_triad = float(min(d_triad_list)) if d_triad_list else 99.0
        rows.append(
            {
                "mutation": mut_str,
                "targeted_position": target_pos,
                "n_mutations": len(sites),
                "sites": sites,
                "missing_sites_in_1LVB": missing_sites,
                "yeast_cleaved": y_obs,
                "pgcn_pred_cleaved": y_pgcn,
                "pgcn_conf": pgcn_conf,
                "pgcn_p_cleaved": round(p_pgcn_cleaved, 4),
                "d_min_oxyanion_strand_A": round(d_min_oxy, 3),
                "d_min_triad_A": round(d_min_triad, 3),
            }
        )

    df = pd.DataFrame(rows)
    y = df["yeast_cleaved"].to_numpy(int)
    auc_pgcn, pg_lo, pg_hi = bootstrap_auc_ci(y, df["pgcn_p_cleaved"].to_numpy(float), n_boot=1000, seed=831)
    auc_doxy, do_lo, do_hi = bootstrap_auc_ci(y, df["d_min_oxyanion_strand_A"].to_numpy(float), n_boot=1000, seed=832)
    auc_dtri, dt_lo, dt_hi = bootstrap_auc_ci(y, df["d_min_triad_A"].to_numpy(float), n_boot=1000, seed=833)

    # Check among PGCN-predicted CLEAVED designs specifically (false-positive separation!)
    pred_pos = df[df["pgcn_pred_cleaved"] == 1]
    n_tp = int((pred_pos["yeast_cleaved"] == 1).sum())
    n_fp = int((pred_pos["yeast_cleaved"] == 0).sum())
    mw_d = stats.mannwhitneyu(
        df[df["yeast_cleaved"] == 1]["d_min_oxyanion_strand_A"],
        df[df["yeast_cleaved"] == 0]["d_min_oxyanion_strand_A"],
        alternative="two-sided",
    )
    by_shell = {}
    for pos in ("P6", "P2", "P3"):
        sub = df[df["targeted_position"] == pos]
        by_shell[pos] = {
            "n_total": int(len(sub)),
            "n_cleaved": int(sub["yeast_cleaved"].sum()),
            "success_rate": float(sub["yeast_cleaved"].mean()) if len(sub) else 0.0,
            "mean_d_min_oxy_A": float(sub["d_min_oxyanion_strand_A"].mean()) if len(sub) else 0.0,
        }
    return {
        "n_designs": int(len(df)),
        "n_cleaved_obs": int(y.sum()),
        "n_uncleaved_obs": int((y == 0).sum()),
        "pgcn_overall_accuracy": float(np.mean(df["pgcn_pred_cleaved"] == df["yeast_cleaved"])),
        "pgcn_pred_cleaved_tp": n_tp,
        "pgcn_pred_cleaved_fp": n_fp,
        "pgcn_precision": float(n_tp / max(n_tp + n_fp, 1)),
        "roc_auc_pgcn_p_cleaved": {"auc": auc_pgcn, "ci95": [pg_lo, pg_hi]},
        "roc_auc_d_min_oxyanion_zero_fit": {"auc": auc_doxy, "ci95": [do_lo, do_hi]},
        "roc_auc_d_min_triad_zero_fit": {"auc": auc_dtri, "ci95": [dt_lo, dt_hi]},
        "mann_whitney_d_min_oxy_p": float(mw_d.pvalue),
        "by_targeted_subsite": by_shell,
        "designs": rows,
        "unresolved_sites_total": int(sum(len(r["missing_sites_in_1LVB"]) for r in rows)),
        "n_1lvb_chain_a_residues": int(len(avail_res)),
    }


def main() -> None:
    ensure_dirs()
    inv = read_json(RESULTS / "source_inventory.json")
    audit_by_pdb = {r["pdb"]: r for r in inv["pdb_14_uniprot_audit"]}

    geom_rows = []
    all_rama = []
    for pid, spec in CATALYTIC_SITE_SPECS.items():
        residues = _parse_pdb_atoms(CACHE / f"{pid}.pdb")
        nch, nrn, natm, proj_ala = spec["nuc"]
        n_res = residues.get((nch, nrn), {})
        nuc_mode = "native_atom"
        if not proj_ala and natm in n_res:
            nuc_xyz = n_res[natm][0]
        elif "CA" in n_res and "CB" in n_res:
            v = n_res["CB"][0] - n_res["CA"][0]
            vn = np.linalg.norm(v)
            u = v / max(vn, 1e-8)
            nuc_xyz = n_res["CB"][0] + u * (1.80 if natm == "SG" else 1.42)
            nuc_mode = "projected_Ala_mutant"
        else:
            nuc_xyz = np.zeros(3)
            nuc_mode = "missing"

        sub_ch = str(spec["sub_chain"])
        p1_rn, p1_rnm = _find_p1_residue(residues, sub_ch, audit_by_pdb[pid]["p1_res"], nuc_xyz, spec["p1_res"][1])
        p1_atoms = residues.get((sub_ch, p1_rn), {})
        c_xyz = p1_atoms.get("C", (np.zeros(3), ""))[0]
        o_xyz = p1_atoms.get("O", p1_atoms.get("OXT", (np.zeros(3), "")))[0]

        d_nuc_c = float(np.linalg.norm(nuc_xyz - c_xyz))
        bd_deg = _angle_deg(nuc_xyz, c_xyz, o_xyz)

        bch, brn, batm = spec["base"]
        base_xyz = residues.get((bch, brn), {}).get(batm, (None, ""))[0]
        d_nuc_base = float(np.linalg.norm(nuc_xyz - base_xyz)) if base_xyz is not None else -1.0

        oxy_dists = []
        for och, orn, oatm in spec["oxy"]:
            oxy_xyz = residues.get((och, orn), {}).get(oatm, (None, ""))[0]
            if oxy_xyz is not None:
                oxy_dists.append(float(np.linalg.norm(oxy_xyz - o_xyz)))
        mean_oxy_d = float(np.mean(oxy_dists)) if oxy_dists else -1.0

        rama = _extract_backbone_rama(residues, sub_ch, p1_rn)
        for rm in rama:
            all_rama.append({"pdb": pid, "family": audit_by_pdb[pid]["family"], **rm})
        n_beta = sum(1 for rm in rama if rm["in_beta_basin"])

        geom_rows.append(
            {
                "pdb": pid,
                "family": audit_by_pdb[pid]["family"],
                "state": audit_by_pdb[pid]["state"],
                "trap_flag": spec["trap"],
                "nuc_coord_mode": nuc_mode,
                "p1_resnum": int(p1_rn),
                "p1_resname": p1_rnm,
                "d_nuc_C_P1_A": round(d_nuc_c, 3),
                "burgi_dunitz_deg": round(bd_deg, 1),
                "d_nuc_base_A": round(d_nuc_base, 3),
                "mean_oxyanion_O_A": round(mean_oxy_d, 3),
                "n_rama_P4_P1": int(len(rama)),
                "n_beta_P4_P1": int(n_beta),
                "frac_beta_P4_P1": round(n_beta / max(len(rama), 1), 3),
                "uniprot_id_pct": audit_by_pdb[pid]["identity_pct"],
            }
        )

    tot_rama = len(all_rama)
    tot_beta = sum(1 for x in all_rama if x["in_beta_basin"])
    beta_frac = float(tot_beta / max(tot_rama, 1))

    lvb_lvm = _tev_1lvb_vs_1lvm_retention()
    s8_audit = _audit_table_s8_zeroshot()

    out = {
        "evidence_tier": "[OBSERVED DATA]",
        "n_pdbs": len(geom_rows),
        "rama_P4_P1_total_residues": tot_rama,
        "rama_P4_P1_in_beta_basin": tot_beta,
        "rama_P4_P1_beta_fraction": round(beta_frac, 4),
        "pdb_geometry": geom_rows,
        "rama_points": all_rama,
        "tev_1LVB_vs_1LVM_product_retention": lvb_lvm,
        "table_s8_prospective_19_audit": s8_audit,
    }
    write_json(RESULTS / "module3_pdb_geometry_and_zeroshot.json", out)

    # Figure F2: 3-panel structural geometry + Ramachandran beta window + Table-S8 zero-shot cliff
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(13.0, 4.3))

    # Panel A: Bound P4-P1 Ramachandran across all 14 protease folds
    ax = axes[0]
    phis_b = [x["phi_deg"] for x in all_rama if x["in_beta_basin"]]
    psis_b = [x["psi_deg"] for x in all_rama if x["in_beta_basin"]]
    phis_o = [x["phi_deg"] for x in all_rama if not x["in_beta_basin"]]
    psis_o = [x["psi_deg"] for x in all_rama if not x["in_beta_basin"]]
    ax.add_patch(plt.Rectangle((-170, 85), 115, 95, facecolor=PALETTE["teal"], alpha=0.12, edgecolor=PALETTE["teal"], lw=1.0, linestyle="--"))
    ax.scatter(phis_b, psis_b, s=36, color=PALETTE["teal"], alpha=0.88, label=f"β-basin ({tot_beta}/{tot_rama}, {beta_frac:.0%})")
    ax.scatter(phis_o, psis_o, s=36, color=PALETTE["crimson"], marker="x", alpha=0.88, label=f"Outside ({tot_rama - tot_beta}/{tot_rama})")
    ax.set_xlim(-185, 185)
    ax.set_ylim(-185, 185)
    ax.set_xlabel("Bound peptide φ (deg)")
    ax.set_ylabel("Bound peptide ψ (deg)")
    ax.set_title("A. Universal P4–P1 β-Strand Window (14 PDBs)", loc="left")
    ax.grid(True, alpha=0.20, linestyle="--")
    ax.legend(loc="lower right", fontsize=6.8)

    # Panel B: Burgi-Dunitz angle vs Nuc-C(P1) distance across non-covalent vs covalent
    ax = axes[1]
    for row in geom_rows:
        if "covalent" in row["trap_flag"].lower():
            col, mk = PALETTE["amber"], "s"
        elif row["nuc_coord_mode"] == "projected_Ala_mutant":
            col, mk = PALETTE["sky"], "^"
        elif "Product" in row["state"]:
            col, mk = PALETTE["indigo"], "D"
        else:
            col, mk = PALETTE["teal"], "o"
        ax.scatter(row["d_nuc_C_P1_A"], row["burgi_dunitz_deg"], s=44, color=col, marker=mk, alpha=0.9)
        ax.annotate(row["pdb"], (row["d_nuc_C_P1_A"], row["burgi_dunitz_deg"]), xytext=(3, 2), textcoords="offset points", fontsize=5.8, color=PALETTE["slate"])
    ax.axhspan(97.0, 117.0, color=PALETTE["teal"], alpha=0.09, label="Bürgi–Dunitz 107° ± 10°")
    ax.set_xlabel("Nucleophile–C(P1) distance (Å)")
    ax.set_ylabel("Attack angle θ_BD (deg)")
    ax.set_title("B. 14-PDB Active-Site Attack Geometry", loc="left")
    ax.grid(True, alpha=0.20, linestyle="--")
    ax.legend(loc="lower right", fontsize=6.6)

    # Panel C: Table-S8 19 prospective zero-shot TEV designs stratified by d_min_oxyanion
    ax = axes[2]
    s8_rows = s8_audit["designs"]
    pos_d = [r["d_min_oxyanion_strand_A"] for r in s8_rows if r["yeast_cleaved"] == 1]
    neg_d = [r["d_min_oxyanion_strand_A"] for r in s8_rows if r["yeast_cleaved"] == 0]
    pos_p = [r["pgcn_p_cleaved"] for r in s8_rows if r["yeast_cleaved"] == 1]
    neg_p = [r["pgcn_p_cleaved"] for r in s8_rows if r["yeast_cleaved"] == 0]
    ax.scatter(pos_d, pos_p, s=54, color=PALETTE["teal"], edgecolor="white", lw=0.6, label=f"Yeast CLEAVED (n={len(pos_d)})")
    ax.scatter(neg_d, neg_p, s=54, color=PALETTE["crimson"], marker="X", label=f"Yeast UNCLEAVED (n={len(neg_d)})")
    ax.axhline(0.5, color=PALETTE["muted"], linestyle="--", lw=1.0)
    ax.set_ylim(-0.06, 1.08)
    ax.set_xlabel("Min heavy-atom dist. to triad/oxyanion (1LVB, Å)")
    ax.set_ylabel("PGCN P(CLEAVED)")
    ax.set_title("C. Table-S8 (n=19) Zero-Shot Designs", loc="left")
    ax.text(
        0.04, 0.04,
        f"AUC(PGCN)={s8_audit['roc_auc_pgcn_p_cleaved']['auc']:.3f}\nAUC(d_oxy)={s8_audit['roc_auc_d_min_oxyanion_zero_fit']['auc']:.3f}",
        transform=ax.transAxes, fontsize=6.6, color=PALETTE["navy"],
        bbox=dict(boxstyle="round,pad=0.25", fc="white", ec="#cbd5e1", alpha=0.9),
    )
    ax.grid(True, alpha=0.20, linestyle="--")
    ax.legend(loc="center left", fontsize=6.4, bbox_to_anchor=(0.01, 0.28))

    fig.suptitle("14-PDB Active-Site Invariants and Zero-Refit Audit of 19 Prospective Zero-Shot TEV Designs", fontsize=10.5, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F2_pdb14_active_site_geometry_and_zeroshot_cliff")

    print(f"Module 3 DONE: P4-P1 beta fraction = {tot_beta}/{tot_rama} ({beta_frac:.1%})")
    print(f"  1LVB alpha_N = {lvb_lvm['empirical_alpha_N_contact_fraction']:.3f}, 1LVM retained ratio = {lvb_lvm['product_1LVM_vs_intact_ratio']:.3f}")
    print(f"  Table-S8 (n={s8_audit['n_designs']}): PGCN AUC={s8_audit['roc_auc_pgcn_p_cleaved']['auc']:.3f}, d_oxy zero-fit AUC={s8_audit['roc_auc_d_min_oxyanion_zero_fit']['auc']:.3f}, unresolved={s8_audit['unresolved_sites_total']}")
    print(f"  Table-S8 by subsite: {s8_audit['by_targeted_subsite']}")


if __name__ == "__main__":
    main()
