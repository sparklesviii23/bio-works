#!/usr/bin/env python3
"""Module 7: Blind structural-kinetic validation on 8,760 Nature 2025 Rubisco DMS
mutants (Prywes et al., s41586-024-08455-0), open-vs-closed Loop-6 dynamics across
4 PDB pairs, active-site monopole potential Phi_C2 (Theorem 6 test), and extended
LOOCV ridge regression across 18 WT CAP biological assemblies.

Run with trajectories/.venv/bin/python.
Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "src"))
from module4_pdb_active_site_electrostatics import (
    COULOMB_MV_CM_A2,
    PANEL,
    SOLVENT_EXCLUDE,
    atom_charge,
    compute_field_and_efg,
    parse_mmcif_atoms,
)

DATA = ROOT / "data"
CACHE = ROOT / ".cache_pdb"
RESULTS = ROOT / "results"
FIGURES = ROOT / "figures"

# Exact electrostatic potential conversion: e / (4*pi*eps0 * 1 A) -> kJ/(mol*e)
COULOMB_KJ_MOL_A = 1389.35457644382  # kJ * A / (mol * e^2)

AA3_TO_1 = {
    "ALA": "A", "ARG": "R", "ASN": "N", "ASP": "D", "CYS": "C",
    "GLN": "Q", "GLU": "E", "GLY": "G", "HIS": "H", "ILE": "I",
    "LEU": "L", "LYS": "K", "MET": "M", "PHE": "F", "PRO": "P",
    "SER": "S", "THR": "T", "TRP": "W", "TYR": "Y", "VAL": "V",
    "KCX": "K",
}


def _clean_nan(obj):
    if isinstance(obj, dict):
        return {k: _clean_nan(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_clean_nan(v) for v in obj]
    if isinstance(obj, float) and not math.isfinite(obj):
        return None
    return obj


def _find_best_cap_site(atoms: list[dict], lig_name: str = "CAP"):
    lig_sites: dict[tuple[str, str], list[dict]] = {}
    for a in atoms:
        if a["resn"] == lig_name:
            lig_sites.setdefault((a["chain"], a["resi"]), []).append(a)
    req = {"C2", "C3", "C", "O6", "O7", "O2", "O3"} if lig_name == "CAP" else {"C2", "C3", "O2", "O3"}
    cands = []
    for k, lst in lig_sites.items():
        am = {a["aname"]: a for a in lst}
        if req.issubset(am.keys()):
            cands.append((float(np.mean([a["bfac"] for a in lst])), k, am, lst))
    if not cands:
        return None
    cands.sort(key=lambda t: t[0])
    return cands[0]


def _loop6_lys_info(atoms: list[dict], O6: np.ndarray, O7: np.ndarray, target: np.ndarray) -> dict:
    """Locate catalytic Loop-6 LYS closest to carboxylate O6/O7."""
    best = None
    for a in atoms:
        if a["resn"] == "LYS" and a["aname"] == "NZ":
            d = float(min(np.linalg.norm(a["xyz"] - O6), np.linalg.norm(a["xyz"] - O7)))
            if d < 15.0 and (best is None or d < best[0]):
                best = (d, a)
    if best is None:
        return {"found": False}
    d_nz, lys_a = best
    try:
        l_num = int(lys_a["resi"])
    except ValueError:
        return {"found": True, "chain": lys_a["chain"], "resi": lys_a["resi"], "d_Ocarb": d_nz, "b_ratio": None}
    ch = lys_a["chain"]
    # Loop 6 window: [l_num - 5, l_num + 5] CA/backbone atoms vs chain core
    l6_b, core_b = [], []
    for a in atoms:
        if a["grp"] == "ATOM" and a["chain"] == ch and a["aname"] in ("N", "CA", "C", "O"):
            core_b.append(a["bfac"])
            try:
                rn = int(a["resi"])
                if abs(rn - l_num) <= 5:
                    l6_b.append(a["bfac"])
            except ValueError:
                pass
    b_l6 = float(np.mean(l6_b)) if l6_b else None
    b_core = float(np.mean(core_b)) if core_b else None
    return {
        "found": True,
        "chain": ch,
        "resi": l_num,
        "d_Ocarb_A": d_nz,
        "B_loop6": b_l6,
        "B_core": b_core,
        "B_ratio_loop6_over_core": (b_l6 / b_core) if (b_l6 and b_core and b_core > 0) else None,
    }


def ensure_cache() -> None:
    """Auto-fetch Prywes 2025 DMS CSV and open/closed assembly CIFs on fresh clones."""
    import subprocess
    CACHE.mkdir(parents=True, exist_ok=True)
    dms_csv = CACHE / "prywes2025_dms.csv"
    if not dms_csv.exists():
        subprocess.run([
            "curl", "-sfL",
            "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-024-08455-0/MediaObjects/41586_2024_8455_MOESM4_ESM.csv",
            "-o", str(dms_csv),
        ], check=True)
    needed = [p[0] for p in PANEL if p[4] == "CAP"] + ["1RCX", "5RUB", "1IWA", "1GEH"]
    for pdb in sorted(set(needed)):
        dest = CACHE / f"{pdb}-assembly1.cif.gz"
        if not dest.exists():
            subprocess.run(["curl", "-sfL", f"https://files.rcsb.org/download/{pdb}-assembly1.cif.gz", "-o", str(dest)], check=True)


def analyze_dms_on_9I27() -> tuple[dict, dict]:
    ensure_cache()
    df = pd.read_csv(CACHE / "prywes2025_dms.csv")
    atoms = parse_mmcif_atoms(CACHE / "9I27-assembly1.cif.gz")
    site = _find_best_cap_site(atoms, "CAP")
    assert site is not None, "9I27 CAP site missing"
    _, best_key, lmap, l_atoms = site
    target = 0.5 * (lmap["C2"]["xyz"] + lmap["C"]["xyz"])
    O6, O7 = lmap["O6"]["xyz"], lmap["O7"]["xyz"]
    l6_info = _loop6_lys_info(atoms, O6, O7, target)
    l6_resi = l6_info["resi"]

    # Pick main active-site chain (highest heavy atom count within 6.5 A of target)
    ccounts: dict[str, int] = {}
    for a in atoms:
        if a["grp"] == "ATOM" and np.linalg.norm(a["xyz"] - target) <= 6.5:
            ccounts[a["chain"]] = ccounts.get(a["chain"], 0) + 1
    main_ch = max(ccounts.items(), key=lambda t: t[1])[0]

    # Collect partner-chain atoms for dimer interface distance
    partner_xyz = np.array([a["xyz"] for a in atoms if a["grp"] == "ATOM" and a["chain"] != main_ch], dtype=float)
    # Collect all CAP sites in 9I27 so distance is min to ANY symmetric active site
    cap_centers = []
    caps = {}
    for a in atoms:
        if a["resn"] == "CAP":
            caps.setdefault((a["chain"], a["resi"]), {})[a["aname"]] = a["xyz"]
    for am in caps.values():
        if "C2" in am and "C" in am:
            cap_centers.append(0.5 * (am["C2"] + am["C"]))
    cap_centers_arr = np.array(cap_centers, dtype=float)

    # Map each residue on main_ch to sequence + min distance to CAP + dimer interface distance
    res_map: dict[int, dict] = {}
    for a in atoms:
        if a["grp"] == "ATOM" and a["chain"] == main_ch:
            try:
                ri = int(a["resi"])
            except ValueError:
                continue
            d_cap = float(np.min(np.linalg.norm(cap_centers_arr - a["xyz"][None, :], axis=1)))
            if ri not in res_map:
                res_map[ri] = {
                    "aa": AA3_TO_1.get(a["resn"], "X"),
                    "resn": a["resn"],
                    "min_dist_CAP_A": d_cap,
                    "pts": [a["xyz"]],
                }
            else:
                res_map[ri]["min_dist_CAP_A"] = min(res_map[ri]["min_dist_CAP_A"], d_cap)
                res_map[ri]["pts"].append(a["xyz"])

    # Compute dimer interface distances
    for ri, info in res_map.items():
        pts = np.array(info["pts"], dtype=float)
        # Fast min distance via centroid precheck
        cen = pts.mean(axis=0)
        d_cen = np.linalg.norm(partner_xyz - cen[None, :], axis=1)
        near = partner_xyz[d_cen < 12.0]
        if len(near) == 0:
            info["min_dist_dimer_A"] = float(d_cen.min())
        else:
            dists = np.linalg.norm(pts[:, None, :] - near[None, :, :], axis=2)
            info["min_dist_dimer_A"] = float(dists.min())
        del info["pts"]

    # Verify exact sequence identity between Prywes 2025 DMS and 9I27
    dms_wt = df.groupby("position")["WTresidue"].first().to_dict()
    matches = sum(1 for pos, aa in dms_wt.items() if pos in res_map and res_map[pos]["aa"] == aa)
    overlap = sum(1 for pos in dms_wt if pos in res_map)
    align_pct = 100.0 * matches / max(overlap, 1)

    # WT-like reference (neutral variants Fitness in [0.96, 1.04])
    wt_like = df[(df["Fitness"] >= 0.96) & (df["Fitness"] <= 1.04)]
    km_wt = float(wt_like["Km_median"].median())
    vmax_wt = float(wt_like["Vmax_median"].median())

    # Assign 3D structural shell to every mutant
    def shell_of(pos: int) -> str:
        if pos not in res_map:
            return "unmodeled"
        d = res_map[pos]["min_dist_CAP_A"]
        if abs(pos - l6_resi) <= 5:
            return "Loop 6"
        if d < 6.0:
            return "Active core (<6A)"
        if d <= 12.0:
            return "Second shell (6-12A)"
        return "Distal (>12A)"

    df["shell"] = df["position"].map(shell_of)
    df["d_CAP_A"] = df["position"].map(lambda p: res_map[p]["min_dist_CAP_A"] if p in res_map else np.nan)
    df["is_dimer_iface"] = df["position"].map(lambda p: bool(p in res_map and res_map[p]["min_dist_dimer_A"] <= 5.0))
    df["Vmax_rel"] = df["Vmax_median"] / vmax_wt
    df["Km_rel"] = df["Km_median"] / km_wt

    # Per-shell statistics
    shell_stats = {}
    for sh in ["Active core (<6A)", "Loop 6", "Second shell (6-12A)", "Distal (>12A)"]:
        sub = df[df["shell"] == sh]
        shell_stats[sh] = {
            "n_mutants": int(len(sub)),
            "n_positions": int(sub["position"].nunique()),
            "fitness_median": float(sub["Fitness"].median()),
            "fitness_iqr": [float(sub["Fitness"].quantile(0.25)), float(sub["Fitness"].quantile(0.75))],
            "vmax_rel_median": float(sub["Vmax_rel"].median()),
            "km_rel_median": float(sub["Km_rel"].median()),
            "frac_tolerant_fit_ge_08": float((sub["Fitness"] >= 0.8).mean()),
            "frac_km_gain_fit08": float(((sub["Km_rel"] < 0.95) & (sub["Fitness"] >= 0.8)).mean()),
            "frac_q1_vmax_km": float(((sub["Vmax_rel"] > 1.00) & (sub["Km_rel"] < 0.98) & (sub["Fitness"] >= 0.85)).mean()),
        }

    # Mann-Whitney tests: Second shell vs Active core; Dimer interface vs non-interface
    core_s = df[df["shell"] == "Active core (<6A)"]
    sec_s = df[df["shell"] == "Second shell (6-12A)"]
    dist_s = df[df["shell"] == "Distal (>12A)"]
    mw_sec_core = stats.mannwhitneyu(sec_s["Fitness"], core_s["Fitness"], alternative="greater")
    mw_dist_sec = stats.mannwhitneyu(dist_s["Fitness"], sec_s["Fitness"], alternative="greater")
    dim_y = df[df["is_dimer_iface"]]
    dim_n = df[(~df["is_dimer_iface"]) & (df["shell"] != "unmodeled")]
    mw_dim = stats.mannwhitneyu(dim_y["Fitness"], dim_n["Fitness"], alternative="two-sided")

    # Joint Vmax vs Km quadrants (all + high-confidence QC subset)
    def quad_table(sub: pd.DataFrame, lbl: str) -> dict:
        q1 = ((sub["Vmax_rel"] > 1.0) & (sub["Km_rel"] < 1.0)).sum()
        q2 = ((sub["Vmax_rel"] > 1.0) & (sub["Km_rel"] >= 1.0)).sum()
        q3 = ((sub["Vmax_rel"] <= 1.0) & (sub["Km_rel"] >= 1.0)).sum()
        q4 = ((sub["Vmax_rel"] <= 1.0) & (sub["Km_rel"] < 1.0)).sum()
        r_vk, p_vk = stats.spearmanr(sub["Vmax_rel"], sub["Km_rel"])
        return {
            "label": lbl, "n": int(len(sub)),
            "Q1_faster_tighter_CO2": int(q1),
            "Q2_faster_weaker_CO2": int(q2),
            "Q3_slower_weaker_CO2": int(q3),
            "Q4_slower_tighter_CO2": int(q4),
            "Q1_frac": float(q1 / max(len(sub), 1)),
            "spearman_vmax_vs_km": float(r_vk), "p_spearman": float(p_vk),
        }

    hc = df[(df["Km_qbcov"] < 0.5) & (df["Vmax_qbcov"] < 0.3)].copy()
    # Strong Q1 winners (tight QC + Fitness >= 0.85 + faster + tighter CO2)
    winners = hc[(hc["Vmax_rel"] > 1.00) & (hc["Km_rel"] < 0.98) & (hc["Fitness"] >= 0.85)].copy()
    winners["score"] = winners["Vmax_rel"] / winners["Km_rel"]
    top_winners = winners.sort_values("score", ascending=False).head(12)[
        ["mutant", "position", "shell", "d_CAP_A", "Fitness", "Vmax_rel", "Km_rel"]
    ].to_dict(orient="records")

    # Enrichment of Km-improving mutants (Km_rel < 0.95 & Fit >= 0.80) in second shell vs active core (Fisher exact)
    km_gain_sec = int(((sec_s["Km_rel"] < 0.95) & (sec_s["Fitness"] >= 0.8)).sum())
    km_gain_core = int(((core_s["Km_rel"] < 0.95) & (core_s["Fitness"] >= 0.8)).sum())
    odds, p_fish = stats.fisher_exact([[km_gain_sec, len(sec_s) - km_gain_sec], [km_gain_core, len(core_s) - km_gain_core]])

    # Compact per-position DMS summary for Module 8 (462 positions)
    pos_summary = {}
    for pos, grp in df.groupby("position"):
        p_i = int(pos)
        pos_summary[str(p_i)] = {
            "WT": str(grp["WTresidue"].iloc[0]),
            "shell": str(grp["shell"].iloc[0]),
            "d_CAP_A": None if p_i not in res_map else float(round(res_map[p_i]["min_dist_CAP_A"], 2)),
            "mean_fitness": float(round(grp["Fitness"].mean(), 4)),
            "median_fitness": float(round(grp["Fitness"].median(), 4)),
            "frac_fit_ge_08": float(round((grp["Fitness"] >= 0.8).mean(), 4)),
            "frac_km_gain": float(round(((grp["Km_rel"] < 0.95) & (grp["Fitness"] >= 0.8)).mean(), 4)),
            "mean_vmax_rel": float(round(grp["Vmax_rel"].mean(), 4)),
            "mean_km_rel": float(round(grp["Km_rel"].mean(), 4)),
            "by_aa_fit": {str(r["residue"]): float(round(r["Fitness"], 3)) for _, r in grp.iterrows()},
        }

    summary = {
        "source": "Prywes et al., Nature 2025 (41586_2024_8455_MOESM4_ESM.csv)",
        "n_mutants_total": int(len(df)),
        "n_positions_total": int(df["position"].nunique()),
        "alignment_9I27": {
            "matches": int(matches), "overlap": int(overlap), "offset": 0,
            "identity_pct": float(align_pct),
            "loop6_lys_9I27": l6_resi,
        },
        "wt_reference_from_neutral": {
            "n_wt_like": int(len(wt_like)),
            "Km_wt_mM": km_wt,
            "Vmax_wt_norm": vmax_wt,
        },
        "shell_stats": shell_stats,
        "mann_whitney_tests": {
            "second_shell_vs_core_fitness_U": float(mw_sec_core.statistic),
            "second_shell_vs_core_fitness_p": float(mw_sec_core.pvalue),
            "distal_vs_second_shell_fitness_p": float(mw_dist_sec.pvalue),
            "dimer_iface_median_fitness": float(dim_y["Fitness"].median()),
            "non_iface_median_fitness": float(dim_n["Fitness"].median()),
            "dimer_iface_vs_non_p": float(mw_dim.pvalue),
        },
        "fisher_km_gain_second_vs_core": {
            "second_shell_hits": km_gain_sec, "second_shell_n": int(len(sec_s)),
            "core_hits": km_gain_core, "core_n": int(len(core_s)),
            "odds_ratio": float(odds), "p": float(p_fish),
        },
        "quadrants_all": quad_table(df, "all_8760"),
        "quadrants_high_conf": quad_table(hc, "high_conf_KmQbcov<0.5_VmaxQbcov<0.3"),
        "top_q1_winners_high_conf": top_winners,
    }
    return summary, {"source": summary["source"], "wt_reference": summary["wt_reference_from_neutral"], "positions": pos_summary}


def analyze_loop6_and_monopole() -> dict:
    """Measure open-vs-closed Loop-6 pairs + monopole Phi_C2 & B_loop6 across 18 CAP assemblies."""
    # 1. Open vs closed PDB pairs
    pairs = [
        ("Spinacia oleracea (Form IB)", "1RCX", "RUB", "8RUC", "CAP"),
        ("Rhodospirillum rubrum (Form II)", "5RUB", "APO", "9I27", "CAP"),
        ("Galdieria partita (Form ID)", "1IWA", "SO4", "1BWV", "CAP"),
        ("Thermococcus kodakarensis (Form III)", "1GEH", "SO4", "3A12", "CAP"),
    ]
    pair_res = []
    for lbl, op_pdb, op_lig, cl_pdb, cl_lig in pairs:
        cl_atoms = parse_mmcif_atoms(CACHE / f"{cl_pdb}-assembly1.cif.gz")
        cl_site = _find_best_cap_site(cl_atoms, cl_lig)
        _, _, cl_map, _ = cl_site
        cl_t = 0.5 * (cl_map["C2"]["xyz"] + cl_map["C"]["xyz"])
        cl_l6 = _loop6_lys_info(cl_atoms, cl_map["O6"]["xyz"], cl_map["O7"]["xyz"], cl_t)

        op_atoms = parse_mmcif_atoms(CACHE / f"{op_pdb}-assembly1.cif.gz")
        op_l6_present = False
        op_b_ratio = None
        op_d = None
        # Check if Loop-6 Lys residue number is present in open structure
        cl_resn = cl_l6.get("resi")
        op_lys_atoms = [a for a in op_atoms if a["resn"] == "LYS" and a["aname"] == "NZ" and a["resi"] == str(cl_resn)]
        if not op_lys_atoms:
            # Try nearest resi within +-12 (numbering offset across deposits)
            op_lys_atoms = [a for a in op_atoms if a["resn"] == "LYS" and a["aname"] == "NZ"
                            and a["resi"].isdigit() and cl_resn and abs(int(a["resi"]) - cl_resn) <= 8]
        if op_lys_atoms:
            op_l6_present = True
            # Compute B-ratio of Loop 6 in open state
            ch_o = op_lys_atoms[0]["chain"]
            ri_o = int(op_lys_atoms[0]["resi"])
            l6_b = [a["bfac"] for a in op_atoms if a["grp"] == "ATOM" and a["chain"] == ch_o
                    and a["aname"] in ("N", "CA", "C", "O") and a["resi"].isdigit() and abs(int(a["resi"]) - ri_o) <= 5]
            c_b = [a["bfac"] for a in op_atoms if a["grp"] == "ATOM" and a["chain"] == ch_o and a["aname"] in ("N", "CA", "C", "O")]
            if l6_b and c_b:
                op_b_ratio = float(np.mean(l6_b) / np.mean(c_b))
            if op_lig == "RUB":
                op_site = _find_best_cap_site(op_atoms, "RUB")
                if op_site:
                    op_o2, op_o3 = op_site[2]["O2"]["xyz"], op_site[2]["O3"]["xyz"]
                    op_d = float(min(np.linalg.norm(op_lys_atoms[0]["xyz"] - op_o2), np.linalg.norm(op_lys_atoms[0]["xyz"] - op_o3)))
        pair_res.append({
            "species": lbl,
            "open_pdb": op_pdb, "open_state": op_lig,
            "closed_pdb": cl_pdb, "closed_state": cl_lig,
            "closed_d_Lys6_Ocarb_A": cl_l6.get("d_Ocarb_A"),
            "closed_B_ratio": cl_l6.get("B_ratio_loop6_over_core"),
            "open_loop6_lys_resolved": op_l6_present,
            "open_d_Lys6_O_A": op_d,
            "open_B_ratio": op_b_ratio,
        })

    # 2. Monopole potential Phi_C2 & Loop-6 B-ratio across all 18 CAP assemblies
    m4 = json.loads((RESULTS / "module4_pdb_active_site_electrostatics.json").read_text(encoding="utf-8"))
    df_s4 = pd.read_csv(DATA / "DatasetS4_RubiscoKineticsFull_Merged.csv")
    wt = df_s4[(df_s4["use"] == 1) & (df_s4["mutant"] == 0)].copy()
    for col in ["vC", "KC", "vO", "KO", "S", "temp_C"]:
        wt[col] = pd.to_numeric(wt[col], errors="coerce")
    wt = wt[wt["temp_C"] == 25.0].copy()

    rows = []
    for rec in m4["per_structure_summary"]:
        pdb = rec["pdb"]
        atoms = parse_mmcif_atoms(CACHE / f"{pdb}-assembly1.cif.gz")
        site = _find_best_cap_site(atoms, "CAP")
        _, _, lmap, l_atoms = site
        lig_ids = {id(a) for a in l_atoms}
        C2 = lmap["C2"]["xyz"]
        C_carb = lmap["C"]["xyz"]
        target = 0.5 * (C2 + C_carb)
        l6 = _loop6_lys_info(atoms, lmap["O6"]["xyz"], lmap["O7"]["xyz"], target)

        # Monopole potential Phi(C2) at eps=4 for R=12 A & 15 A
        # And E_par_COO at R=15 A
        u_coo = (C_carb - C2) / np.linalg.norm(C_carb - C2)
        env_c, env_q, env_d = [], [], []
        for a in atoms:
            if id(a) in lig_ids or a["resn"] in SOLVENT_EXCLUDE or a["resn"] == "CAP":
                continue
            d = float(np.linalg.norm(a["xyz"] - target))
            if d <= 15.0:
                env_c.append(a["xyz"])
                env_q.append(atom_charge(a["resn"], a["aname"], q_mg=2.0, charge_mode="standard"))
                env_d.append(d)
        env_c_a = np.array(env_c, dtype=float)
        env_q_a = np.array(env_q, dtype=float)
        env_d_a = np.array(env_d, dtype=float)
        r_c2 = np.linalg.norm(env_c_a - C2[None, :], axis=1)
        m12 = (env_d_a <= 12.0) & (r_c2 > 1e-6)
        m15 = (env_d_a <= 15.0) & (r_c2 > 1e-6)
        phi_12 = float(np.sum((COULOMB_KJ_MOL_A / 4.0) * env_q_a[m12] / r_c2[m12]))
        phi_15 = float(np.sum((COULOMB_KJ_MOL_A / 4.0) * env_q_a[m15] / r_c2[m15]))
        E15, _ = compute_field_and_efg(target, env_c_a[m15], env_q_a[m15], eps=4.0)
        e_coo_15 = float(np.dot(E15, u_coo))

        # Match kon_C, kon_O from DatasetS4
        panel_entry = next(p for p in PANEL if p[0] == pdb)
        substr = panel_entry[3]
        konC = konO = None
        if substr:
            sub = wt[wt["species"].str.contains(substr, case=False, na=False)]
            if pdb == "5HQM":
                sub = sub[sub["isoform"].astype(str) == "1"]
            elif pdb == "4LF1":
                sub = sub[sub["isoform"].astype(str) == "2"]
            s4c = sub.dropna(subset=["vC", "KC"])
            s4o = sub.dropna(subset=["vO", "KO"])
            if len(s4c):
                konC = float((s4c["vC"] / s4c["KC"]).median())
            if len(s4o):
                konO = float((s4o["vO"] / s4o["KO"]).median())

        rows.append({
            "pdb": pdb, "form": rec["form"], "has_KCX": rec["has_KCX"], "S_CO": rec["S_CO"], "kcat_C": rec["kcat_C"],
            "kon_C": konC, "kon_O": konO,
            "phi_C2_12A_kJ": phi_12, "phi_C2_15A_kJ": phi_15,
            "E_par_COO_15A": e_coo_15,
            "B_ratio_loop6": l6.get("B_ratio_loop6_over_core"),
            "d_Mg_Ocarb_A": rec["d_Mg_Ocarb_A"],
            "n_heavy_6A": next(x["n_heavy_6A"] for x in m4["per_structure_summary"] if x["pdb"] == pdb) if "n_heavy_6A" in rec else None,
        })

    # Correlate Phi_C2 with log kon_C, log kon_O, log S_CO (Theorem 6 test!)
    # Exclude non-carbamylated 1RBL (KCX=False) from all Theorem 6 regressions & LOOCV
    kcx_rows = [r for r in rows if r["has_KCX"]]

    def _corr(key_x, key_y):
        pts = [(r[key_x], math.log10(r[key_y])) for r in kcx_rows if r[key_x] is not None and r[key_y] is not None and r[key_y] > 0]
        if len(pts) < 5:
            return None
        xs, ys = zip(*pts)
        rp, pp = stats.pearsonr(xs, ys)
        rs, ps = stats.spearmanr(xs, ys)
        return {"n": len(pts), "pearson_r": float(rp), "p_pearson": float(pp), "spearman_rho": float(rs), "p_spearman": float(ps)}

    thm6_tests = {
        "phi15_vs_log_konC": _corr("phi_C2_15A_kJ", "kon_C"),
        "phi15_vs_log_konO": _corr("phi_C2_15A_kJ", "kon_O"),
        "phi15_vs_log_S": _corr("phi_C2_15A_kJ", "S_CO"),
        "E_coo15_vs_log_S": _corr("E_par_COO_15A", "S_CO"),
        "E_coo15_vs_log_konC": _corr("E_par_COO_15A", "kon_C"),
        "E_coo15_vs_log_konO": _corr("E_par_COO_15A", "kon_O"),
        "B_ratio_vs_log_S": _corr("B_ratio_loop6", "S_CO"),
        "B_ratio_vs_log_kcat": _corr("B_ratio_loop6", "kcat_C"),
    }

    # LOOCV ridge: compare 2-feature (E_coo15 + Phi15) vs 4-feature on carbamylated panel
    valid = [r for r in kcx_rows if r["S_CO"] is not None and r["B_ratio_loop6"] is not None and r["d_Mg_Ocarb_A"] is not None]
    def _run_loocv(cols):
        X = np.array([[r[c] for c in cols] for r in valid], dtype=float)
        y = np.array([math.log10(r["S_CO"]) for r in valid], dtype=float)
        preds = np.zeros_like(y)
        for i in range(len(y)):
            m = np.arange(len(y)) != i
            mu, sd = X[m].mean(axis=0), X[m].std(axis=0) + 1e-8
            Xt = (X[m] - mu) / sd
            Xv = (X[i:i+1] - mu) / sd
            ym = y[m].mean()
            w = np.linalg.solve(Xt.T @ Xt + 2.0 * np.eye(X.shape[1]), Xt.T @ (y[m] - ym))
            preds[i] = ym + float((Xv @ w).item())
        return float(1.0 - np.sum((y - preds) ** 2) / np.sum((y - y.mean()) ** 2)), float(stats.pearsonr(y, preds)[0]), float(stats.pearsonr(y, preds)[1])

    r2_2f, r_2f, p_2f = _run_loocv(["E_par_COO_15A", "phi_C2_15A_kJ"])
    r2_ext, rc, pc = _run_loocv(["E_par_COO_15A", "phi_C2_15A_kJ", "B_ratio_loop6", "d_Mg_Ocarb_A"])

    return {
        "open_vs_closed_pairs": pair_res,
        "structure_monopole_and_loop6": rows,
        "n_carbamylated_panel": len(kcx_rows),
        "excluded_non_carbamylated": [r["pdb"] for r in rows if not r["has_KCX"]],
        "theorem_6_empirical_tests": thm6_tests,
        "two_feature_loocv_ridge_log10_S": {
            "n": len(valid), "features": ["E_par_COO_15A", "phi_C2_15A_kJ"],
            "r2_loocv": r2_2f, "pearson_r": r_2f, "p": p_2f,
        },
        "extended_loocv_ridge_log10_S": {
            "n": len(valid), "features": ["E_par_COO_15A", "phi_C2_15A_kJ", "B_ratio_loop6", "d_Mg_Ocarb_A"],
            "r2_loocv": r2_ext, "pearson_r": rc, "p": pc,
            "v1_12A_r2_loocv": m4["loocv_zero_fit_ridge_log10_S"]["r2_loocv"],
        },
    }


def make_figure_7(dms_res: dict, l6_res: dict) -> None:
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 8.0,
        "axes.spines.top": False,
        "axes.spines.right": False,
    })
    fig, axes = plt.subplots(1, 3, figsize=(11.8, 3.7), dpi=200)
    fig.subplots_adjust(wspace=0.34, left=0.065, right=0.98, top=0.82, bottom=0.18)

    # Panel A: Prywes 2025 8,760-mutant Fitness by 3D Shell on 9I27
    ax = axes[0]
    sh_order = ["Active core (<6A)", "Loop 6", "Second shell (6-12A)", "Distal (>12A)"]
    short_l = ["Core\n(<6 Å)", "Loop 6", "2nd shell\n(6–12 Å)", "Distal\n(>12 Å)"]
    meds = [dms_res["shell_stats"][s]["fitness_median"] for s in sh_order]
    lo = [meds[i] - dms_res["shell_stats"][sh_order[i]]["fitness_iqr"][0] for i in range(4)]
    hi = [dms_res["shell_stats"][sh_order[i]]["fitness_iqr"][1] - meds[i] for i in range(4)]
    cols = ["#C84B31", "#9333EA", "#0284C7", "#16A34A"]
    bars = ax.bar(short_l, meds, color=cols, alpha=0.88, width=0.58)
    ax.errorbar(range(4), meds, yerr=[lo, hi], fmt="none", ecolor="black", elinewidth=1.2, capsize=3.5)
    for b, m, h in zip(bars, meds, hi):
        ax.text(b.get_x() + b.get_width()/2, m + h + 0.03, f"{m:.2f}", ha="center", va="bottom", fontsize=6.8, fontweight="bold")
    ax.set_ylim(0, 1.18)
    ax.set_ylabel("DMS Fitness (median, IQR)")
    ax.set_title(f"A. 8,760 DMS Mutants by 3D Shell", fontweight="bold", fontsize=8.8)
    ax.text(0.03, 0.94, f"9I27 align: {dms_res['alignment_9I27']['identity_pct']:.0f}% ({dms_res['alignment_9I27']['matches']}/{dms_res['alignment_9I27']['overlap']})\n2nd > Core: p={dms_res['mann_whitney_tests']['second_shell_vs_core_fitness_p']:.1e}",
            transform=ax.transAxes, va="top", fontsize=5.8,
            bbox=dict(boxstyle="round,pad=0.2", fc="#F1F5F9", ec="#0284C7", lw=0.7))
    ax.grid(True, axis="y", alpha=0.2)

    # Panel B: Km-gain & Q1 winner fraction by 3D Shell
    ax = axes[1]
    km_f = [dms_res["shell_stats"][s]["frac_km_gain_fit08"] * 100.0 for s in sh_order]
    q1_f = [dms_res["shell_stats"][s]["frac_q1_vmax_km"] * 100.0 for s in sh_order]
    x = np.arange(4)
    b1 = ax.bar(x - 0.18, km_f, width=0.34, color="#0B3954", alpha=0.9, label="Km<0.95× & Fit≥0.8")
    b2 = ax.bar(x + 0.18, q1_f, width=0.34, color="#16A34A", alpha=0.9, label="Q1 (Vmax>1, Km<0.98)")
    for b, v in zip(list(b1) + list(b2), km_f + q1_f):
        ax.text(b.get_x() + b.get_width()/2, v + 0.08, f"{v:.1f}%", ha="center", va="bottom", fontsize=5.8, fontweight="bold")
    ax.set_xticks(x)
    ax.set_xticklabels(short_l, fontsize=7.0)
    ax.set_ylim(0, max(max(km_f + q1_f) * 1.45, 2.0))
    ax.set_ylabel("Fraction of mutants (%)")
    ax.set_title("B. Where Affinity & Q1 Winners Live", fontweight="bold", fontsize=8.8)
    ax.legend(frameon=False, fontsize=6.2, loc="upper left")
    ax.grid(True, axis="y", alpha=0.2)

    # Panel C: Extended zero-fit correlations (Theorem 6 monopole vs dipole & Loop-6 rigidity)
    ax = axes[2]
    tt = l6_res["theorem_6_empirical_tests"]
    items = [
        ("E∥COO (15Å) vs S", tt["E_coo15_vs_log_S"]),
        ("Φ_C2 (15Å) vs kon,C", tt["phi15_vs_log_konC"]),
        ("Φ_C2 (15Å) vs kon,O", tt["phi15_vs_log_konO"]),
        ("B(L6/core) vs S", tt["B_ratio_vs_log_S"]),
        ("B(L6/core) vs kcat", tt["B_ratio_vs_log_kcat"]),
    ]
    lbls = [k for k, v in items if v is not None]
    rhos = [v["spearman_rho"] for k, v in items if v is not None]
    bcols = ["#0B3954" if r >= 0 else "#C84B31" for r in rhos]
    bars = ax.barh(lbls, rhos, color=bcols, alpha=0.88, height=0.56)
    ax.axvline(0, color="black", lw=0.9)
    ax.set_xlim(-1.05, 1.05)
    ax.invert_yaxis()
    ax.set_xlabel("Spearman ρ (zero-fit biological assemblies)")
    ax.set_title("C. Monopole, Dipole & Loop-6 Tests", fontweight="bold", fontsize=8.8)
    for b, v in zip(bars, rhos):
        ax.text(v + (0.03 if v >= 0 else -0.03), b.get_y() + b.get_height()/2,
                f"{v:+.2f}", ha="left" if v >= 0 else "right", va="center", fontsize=6.5, fontweight="bold")
    ext = l6_res["two_feature_loocv_ridge_log10_S"]
    ax.text(0.97, 0.04, f"2-feat LOOCV R²={ext['r2_loocv']:.2f}\n(n={ext['n']}, KCX=True)",
            transform=ax.transAxes, ha="right", va="bottom", fontsize=5.8,
            bbox=dict(boxstyle="round,pad=0.2", fc="#F0FDF4", ec="#16A34A", lw=0.7))
    ax.grid(True, axis="x", alpha=0.2)

    fig.suptitle("Blind Nature 2025 DMS Validation (8,760 Mutants on 9I27) & Dynamic Loop-6 / Monopole Tests",
                 fontweight="bold", fontsize=10.0, y=0.96)
    fig.savefig(FIGURES / "F7_dms_8760_and_loop6_dynamics.svg")
    fig.savefig(FIGURES / "F7_dms_8760_and_loop6_dynamics.pdf")
    plt.close(fig)


def main() -> None:
    dms_summary, pos_summary = analyze_dms_on_9I27()
    (DATA / "prywes2025_dms_position_summary.json").write_text(
        json.dumps(_clean_nan(pos_summary), indent=2, allow_nan=False), encoding="utf-8"
    )
    l6_res = analyze_loop6_and_monopole()
    out = _clean_nan({
        "module": "module7_dms_loop6_and_monopole",
        "prywes2025_dms_validation": dms_summary,
        "loop6_and_monopole_analysis": l6_res,
    })
    (RESULTS / "module7_dms_loop6_and_monopole.json").write_text(
        json.dumps(out, indent=2, allow_nan=False), encoding="utf-8"
    )
    make_figure_7(dms_summary, l6_res)

    print("Module 7 complete:")
    print(f"  9I27 align: {dms_summary['alignment_9I27']['matches']}/{dms_summary['alignment_9I27']['overlap']} ({dms_summary['alignment_9I27']['identity_pct']:.2f}%)")
    for sh, v in dms_summary["shell_stats"].items():
        print(f"    {sh:22s}: n={v['n_mutants']:4d} fit_med={v['fitness_median']:.3f} Km↓={v['frac_km_gain_fit08']*100:.1f}% Q1={v['frac_q1_vmax_km']*100:.1f}%")
    print(f"  High-conf quadrants: {dms_summary['quadrants_high_conf']}")
    print(f"  Fisher Km↓ (2nd vs core): OR={dms_summary['fisher_km_gain_second_vs_core']['odds_ratio']:.2f}, p={dms_summary['fisher_km_gain_second_vs_core']['p']:.2e}")
    print(f"  Open/closed Loop-6 pairs: {[(p['open_pdb']+'->'+p['closed_pdb'], p['open_loop6_lys_resolved'], p['closed_B_ratio']) for p in l6_res['open_vs_closed_pairs']]}")
    print(f"  Thm 6 tests: E_coo15->S={l6_res['theorem_6_empirical_tests']['E_coo15_vs_log_S']}, Phi15->konC={l6_res['theorem_6_empirical_tests']['phi15_vs_log_konC']}, Phi15->konO={l6_res['theorem_6_empirical_tests']['phi15_vs_log_konO']}, B->kcat={l6_res['theorem_6_empirical_tests']['B_ratio_vs_log_kcat']}")
    print(f"  Extended LOOCV ridge: {l6_res['extended_loocv_ridge_log10_S']}")


if __name__ == "__main__":
    main()
