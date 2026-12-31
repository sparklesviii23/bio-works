#!/usr/bin/env python3
"""Module 8: Concrete sequence-level mutant design blueprint across 1BWV
(Galdieria partita), 8BDB (Griffithsia monilis), 8RUC (Spinacia oleracea),
and 5C2G (Gallionella sp. GWS1B), combining:
  - 3D active-site frame superposition onto 9I27 (mapping real Prywes 2025 DMS tolerance)
  - All 19 amino-acid charge/dipole/monopole/steric evaluations
  - Seeded 500-draw Monte Carlo uncertainty (±30% dielectric, dipole, screening)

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

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "src"))
from module4_pdb_active_site_electrostatics import (
    COULOMB_MV_CM_A2,
    SOLVENT_EXCLUDE,
    parse_mmcif_atoms,
)

DATA = ROOT / "data"
CACHE = ROOT / ".cache_pdb"
RESULTS = ROOT / "results"
FIGURES = ROOT / "figures"

# Stark constant: 1 D * 1 MV/cm = 0.20088 kJ/mol
STARK_KJ = 0.200884
COULOMB_KJ_MOL_A = 1389.35457644382

AA_LIST = list("ACDEFGHIKLMNPQRSTVWY")
AA3_TO_1 = {
    "ALA": "A", "ARG": "R", "ASN": "N", "ASP": "D", "CYS": "C",
    "GLN": "Q", "GLU": "E", "GLY": "G", "HIS": "H", "ILE": "I",
    "LEU": "L", "LYS": "K", "MET": "M", "PHE": "F", "PRO": "P",
    "SER": "S", "THR": "T", "TRP": "W", "TYR": "Y", "VAL": "V",
    "KCX": "K",
}
# Sidechain formal charge at pH 7.8-8.0
AA_CHARGE = {a: 0.0 for a in AA_LIST}
AA_CHARGE.update({"D": -1.0, "E": -1.0, "K": +1.0, "R": +1.0})
# Approximate sidechain van der Waals volume (A^3, Zamyatnin 1972)
AA_VOL = {
    "G": 60.1, "A": 88.6, "S": 89.0, "C": 108.5, "D": 111.1, "P": 112.7,
    "N": 114.1, "T": 116.1, "E": 138.4, "V": 140.0, "Q": 143.8, "H": 153.2,
    "M": 162.9, "I": 166.7, "L": 166.7, "K": 168.6, "R": 173.4, "F": 189.9,
    "Y": 193.6, "W": 227.8,
}


def _clean_nan(obj):
    if isinstance(obj, dict):
        return {k: _clean_nan(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_clean_nan(v) for v in obj]
    if isinstance(obj, float) and not math.isfinite(obj):
        return None
    return obj


def _active_site_frame(atoms: list[dict]):
    """Build exact right-handed orthonormal frame anchored on CAP C2, C, C3."""
    lig_sites: dict[tuple[str, str], list[dict]] = {}
    for a in atoms:
        if a["resn"] == "CAP":
            lig_sites.setdefault((a["chain"], a["resi"]), []).append(a)
    req = {"C2", "C3", "C", "O6", "O7"}
    cands = []
    for k, lst in lig_sites.items():
        am = {a["aname"]: a for a in lst}
        if req.issubset(am.keys()):
            cands.append((float(np.mean([a["bfac"] for a in lst])), k, am, lst))
    cands.sort(key=lambda t: t[0])
    _, key, am, lst = cands[0]
    C2, C_carb, C3 = am["C2"]["xyz"], am["C"]["xyz"], am["C3"]["xyz"]
    origin = 0.5 * (C2 + C_carb)
    ex = (C_carb - C2)
    ex = ex / np.linalg.norm(ex)
    v2 = C3 - C2
    ez = np.cross(ex, v2)
    ez = ez / np.linalg.norm(ez)
    ey = np.cross(ez, ex)
    R = np.vstack([ex, ey, ez])  # local = R @ (xyz - origin)
    u_coo = ex
    u_c2c3 = v2 / np.linalg.norm(v2)
    return origin, R, C2, u_coo, u_c2c3, {id(a) for a in lst}


def _residue_records_in_frame(atoms: list[dict], origin, R, C2, u_coo, u_c2c3, lig_ids):
    """Extract residue centroids in active-site local coordinates + packing + sensitivities."""
    groups: dict[tuple[str, str, str], list[dict]] = {}
    env_xyz = []
    for a in atoms:
        if a["grp"] == "ATOM" and a["resn"] != "KCX":
            groups.setdefault((a["auth_chain"], a["resn"], a["resi"]), []).append(a)
        if id(a) not in lig_ids and a["resn"] not in SOLVENT_EXCLUDE and a["resn"] != "CAP":
            env_xyz.append(a["xyz"])
    env_arr = np.array(env_xyz, dtype=float)

    recs = []
    for (ch, rn, ri), alst in groups.items():
        pts = np.array([a["xyz"] for a in alst], dtype=float)
        dists = np.linalg.norm(pts - origin[None, :], axis=1)
        dmin = float(dists.min())
        if dmin > 16.0:
            continue
        cen = pts.mean(axis=0)
        local_cen = R @ (cen - origin)
        # Packing: heavy atoms from OTHER residues within 5.0 A of sidechain centroid
        d_env = np.linalg.norm(env_arr - cen[None, :], axis=1)
        n_pack_5A = int(np.sum(d_env <= 5.0)) - len(alst)
        n_pack_5A = max(0, n_pack_5A)
        # Unit +1e perturbation at eps=4
        rvec = origin - cen
        rnrm = float(np.linalg.norm(rvec))
        dE_u = (COULOMB_MV_CM_A2 / 4.0) * rvec / (rnrm ** 3)
        s_coo = float(np.dot(dE_u, u_coo))
        s_c2c3 = float(np.dot(dE_u, u_c2c3))
        d_c2 = float(np.linalg.norm(C2 - cen))
        s_phi = float((COULOMB_KJ_MOL_A / 4.0) / max(d_c2, 1.0))
        recs.append({
            "chain": ch, "resn": rn, "wt_aa": AA3_TO_1.get(rn, "X"), "resi": ri,
            "min_dist_A": dmin, "cen_dist_A": rnrm,
            "local_xyz": local_cen,
            "n_pack_5A": n_pack_5A,
            "s_E_COO_per_e": s_coo,
            "s_E_C2C3_per_e": s_c2c3,
            "s_Phi_C2_per_e": s_phi,
        })
    return recs


def ensure_cache() -> None:
    import subprocess
    CACHE.mkdir(parents=True, exist_ok=True)
    for pdb in ["9I27", "1BWV", "8BDB", "8RUC", "5C2G"]:
        dest = CACHE / f"{pdb}-assembly1.cif.gz"
        if not dest.exists():
            subprocess.run(["curl", "-sfL", f"https://files.rcsb.org/download/{pdb}-assembly1.cif.gz", "-o", str(dest)], check=True)


def main() -> None:
    ensure_cache()
    dms_pos = json.loads((DATA / "prywes2025_dms_position_summary.json").read_text(encoding="utf-8"))["positions"]

    # Build 9I27 reference frame for 3D homology mapping to Prywes 2025 DMS!
    a9 = parse_mmcif_atoms(CACHE / "9I27-assembly1.cif.gz")
    o9, R9, C29, uc9, u239, l9 = _active_site_frame(a9)
    recs9 = _residue_records_in_frame(a9, o9, R9, C29, uc9, u239, l9)
    xyz9 = np.array([r["local_xyz"] for r in recs9], dtype=float)

    # Four anchor scaffolds for concrete engineering blueprint
    scaffolds = [
        ("1BWV", "Galdieria partita", "Form ID", "A_speed_up_high_S"),
        ("8BDB", "Griffithsia monilis", "Form ID", "A_speed_up_high_S"),
        ("8RUC", "Spinacia oleracea", "Form IB", "B_boost_S_and_speed"),
        ("5C2G", "Gallionella sp. GWS1B", "Form II", "B_boost_S_low_Phi"),
    ]

    rng = np.random.default_rng(2026)
    n_mc = 500
    all_blueprints = {}

    for pdb, sp_name, form, strategy in scaffolds:
        atoms = parse_mmcif_atoms(CACHE / f"{pdb}-assembly1.cif.gz")
        orig, R, C2, uc, u23, lids = _active_site_frame(atoms)
        recs = _residue_records_in_frame(atoms, orig, R, C2, uc, u23, lids)

        # Determine main rbcL vs partner subunit chain around active site
        ccounts: dict[str, int] = {}
        for a in atoms:
            if a["grp"] == "ATOM" and np.linalg.norm(a["xyz"] - orig) <= 6.5:
                ccounts[a["auth_chain"]] = ccounts.get(a["auth_chain"], 0) + 1
        main_auth = max(ccounts.items(), key=lambda t: t[1])[0]

        candidates = []
        for r in recs:
            wt = r["wt_aa"]
            # Protect structurally rigid/conserved backbone PRO and GLY wild-type sites
            if wt not in AA_VOL or wt in ("P", "G"):
                continue
            # Restrict to tunable outer second shell (5.0 - 16.0 A), matching R=15 A dipole zone
            if not (5.0 <= r["min_dist_A"] <= 16.0):
                continue
            # 3D structural match to nearest homologous residue in 9I27
            d_9 = np.linalg.norm(xyz9 - r["local_xyz"][None, :], axis=1)
            j_best = int(np.argmin(d_9))
            d_hom = float(d_9[j_best])
            hom_rec = recs9[j_best]
            hom_dms = dms_pos.get(str(hom_rec["resi"])) if d_hom <= 4.5 else None
            # Reject strictly dead positions in Prywes 2025 DMS (median_fitness < 0.10)
            site_fit = hom_dms["mean_fitness"] if hom_dms else None
            if site_fit is not None and hom_dms["median_fitness"] < 0.10:
                continue
            # Conservative packing filter: cavity allows up to modest steric growth
            v_wt = AA_VOL[wt]
            q_wt = AA_CHARGE[wt]
            is_buried = r["n_pack_5A"] >= 28

            # Evaluate all 19 substitutions
            for mut_aa in AA_LIST:
                if mut_aa == wt or mut_aa == "P":  # skip backbone-kinking Pro insertions
                    continue
                dv = AA_VOL[mut_aa] - v_wt
                # Hard steric clash rejection (stricter when buried)
                if is_buried and dv > 35.0:
                    continue
                if dv > 65.0:
                    continue
                dq = AA_CHARGE[mut_aa] - q_wt
                # Avoid creating uncompensated buried formal charges where none existed
                if is_buried and abs(q_wt) < 0.1 and abs(AA_CHARGE[mut_aa]) > 0.5:
                    continue
                if abs(dq) < 0.5:
                    continue  # focus design list on electrostatic levers

                dE_coo = dq * r["s_E_COO_per_e"]
                dE_c23 = dq * r["s_E_C2C3_per_e"]
                dPhi = dq * r["s_Phi_C2_per_e"]

                # Specific substitution fitness from homologous 9I27 DMS if mapped
                sub_fit = None
                if hom_dms and mut_aa in hom_dms["by_aa_fit"]:
                    sub_fit = hom_dms["by_aa_fit"][mut_aa]
                tol_weight = sub_fit if sub_fit is not None else (site_fit if site_fit is not None else 0.65)
                if tol_weight < 0.45:
                    continue

                # Seeded 500-draw MC energy estimates (±30% dielectric/screening)
                # Unified Theorem 6 sign law (matches empirical no-1RBL rho(E_COO15, S)=+0.671, p=0.0061,
                # and rho(Phi15, konO)=-0.600): positive dE_coo and positive dPhi suppress 3O2 SET -> +ddG_S_gain!
                eps_jit = rng.uniform(0.7, 1.3, size=n_mc)
                dmu_S = rng.uniform(0.5, 1.3, size=n_mc)     # effective selectivity dipole coupling (D)
                dmu_k = rng.uniform(0.3, 0.9, size=n_mc)     # cleavage-axis dipole coupling (D)
                ddG_S_mc = (+dE_coo) * eps_jit * dmu_S * STARK_KJ
                ddG_k_mc = (-dE_c23) * eps_jit * dmu_k * STARK_KJ

                med_dS = float(np.median(ddG_S_mc))
                med_dk = float(np.median(ddG_k_mc))
                cls_tag = "Q1_both_gain" if (med_dS > 0 and med_dk > 0) else "tradeoff_nudge"
                sub_role = "rbcL_main" if r["chain"] == main_auth else "rbcL_partner_or_rbcS"

                if strategy.startswith("A_"):
                    obj = (med_dk + 0.6 * med_dS - 0.04 * abs(dPhi)) * tol_weight
                else:
                    obj = (med_dS + 0.4 * med_dk - 0.06 * abs(dPhi)) * tol_weight

                if strategy.startswith("A_") and (med_dk <= 0.15 or med_dS < -0.5):
                    continue
                if strategy.startswith("B_") and (med_dS <= 0.15 or med_dk < -0.5):
                    continue

                candidates.append({
                    "mutation": f"{r['chain']}:{wt}{r['resi']}{mut_aa}",
                    "subunit_role": sub_role,
                    "classification": cls_tag,
                    "site": f"{r['chain']}:{r['resn']}{r['resi']}",
                    "min_dist_A": float(round(r["min_dist_A"], 2)),
                    "n_pack_5A": int(r["n_pack_5A"]),
                    "delta_q_e": float(dq),
                    "delta_V_A3": float(round(dv, 1)),
                    "dE_COO_MV_cm": float(round(dE_coo, 2)),
                    "dE_C2C3_MV_cm": float(round(dE_c23, 2)),
                    "dPhi_C2_kJ_mol": float(round(dPhi, 2)),
                    "homolog_9I27": f"{hom_rec['wt_aa']}{hom_rec['resi']}" if d_hom <= 4.0 else None,
                    "homolog_dist_A": float(round(d_hom, 2)) if d_hom <= 4.0 else None,
                    "dms_site_mean_fit": None if site_fit is None else float(round(site_fit, 3)),
                    "dms_mut_fit": None if sub_fit is None else float(round(sub_fit, 3)),
                    "pred_ddG_S_gain_kJ_med": float(round(med_dS, 3)),
                    "pred_ddG_S_p05_p95": [float(round(np.quantile(ddG_S_mc, 0.05), 3)), float(round(np.quantile(ddG_S_mc, 0.95), 3))],
                    "pred_ddG_k_gain_kJ_med": float(round(med_dk, 3)),
                    "pred_ddG_k_p05_p95": [float(round(np.quantile(ddG_k_mc, 0.05), 3)), float(round(np.quantile(ddG_k_mc, 0.95), 3))],
                    "score": float(round(obj, 3)),
                })

        # Deduplicate to best substitution per site for clean diverse Top-15 panel
        candidates.sort(key=lambda d: -d["score"])
        seen_sites = set()
        top_single = []
        for c in candidates:
            if c["site"] in seen_sites:
                continue
            seen_sites.add(c["site"])
            top_single.append(c)
            if len(top_single) == 15:
                break

        # Top-8 synergistic non-overlapping double mutants from Top-6 singles
        top6 = top_single[:6]
        doubles = []
        for i in range(len(top6)):
            for j in range(i + 1, len(top6)):
                a, b = top6[i], top6[j]
                dS_sum = a["pred_ddG_S_gain_kJ_med"] + b["pred_ddG_S_gain_kJ_med"]
                dk_sum = a["pred_ddG_k_gain_kJ_med"] + b["pred_ddG_k_gain_kJ_med"]
                dPhi_net = a["dPhi_C2_kJ_mol"] + b["dPhi_C2_kJ_mol"]
                doubles.append({
                    "pair": f"{a['mutation']} + {b['mutation']}",
                    "classification": "Q1_both_gain" if (dS_sum > 0 and dk_sum > 0) else "tradeoff_nudge",
                    "additive_ddG_S_gain_kJ": float(round(dS_sum, 3)),
                    "additive_ddG_k_gain_kJ": float(round(dk_sum, 3)),
                    "net_dPhi_C2_kJ_mol": float(round(dPhi_net, 2)),
                    "charge_balanced": bool(abs(a["delta_q_e"] + b["delta_q_e"]) < 0.1),
                })
        # Prefer charge-balanced / low-|dPhi| synergistic pairs!
        doubles.sort(key=lambda d: -(d["additive_ddG_S_gain_kJ"] + d["additive_ddG_k_gain_kJ"] - 0.1 * abs(d["net_dPhi_C2_kJ_mol"])))
        all_blueprints[pdb] = {
            "species": sp_name,
            "form": form,
            "strategy": strategy,
            "n_candidates_passed_filters": len(candidates),
            "top15_single_mutants": top_single,
            "top8_double_mutants": doubles[:8],
        }
        print(f"  {pdb} ({sp_name}): {len(candidates)} passed | top3={[x['mutation'] for x in top_single[:3]]}")

    out = _clean_nan({
        "module": "module8_sequence_design_blueprint",
        "method_note": (
            "Zero-fit first-order electrostatic design filtered by steric cavity clearance, "
            "3D-aligned Prywes 2025 Nature DMS experimental tolerance on 9I27, and 500-draw MC "
            "(±30% dielectric/screening & emergent dipole range). Ranked candidates are theoretical "
            "hypotheses for paired experimental assay testing, not validated enzymes."
        ),
        "scaffolds": all_blueprints,
    })
    (RESULTS / "module8_sequence_design_blueprint.json").write_text(
        json.dumps(out, indent=2, allow_nan=False), encoding="utf-8"
    )
    make_figure_8(all_blueprints)
    print("Module 8 complete.")


def make_figure_8(bp: dict) -> None:
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 8.0,
        "axes.spines.top": False,
        "axes.spines.right": False,
    })
    fig, axes = plt.subplots(1, 2, figsize=(11.2, 3.85), dpi=200)
    fig.subplots_adjust(wspace=0.34, left=0.14, right=0.97, top=0.82, bottom=0.17)

    # Panel A: Strategy A (1BWV Galdieria partita Top-8 singles: speed + S)
    ax = axes[0]
    t1 = bp["1BWV"]["top15_single_mutants"][:8]
    lbls = [f"{x['mutation']} (d={x['min_dist_A']:.1f}Å)" for x in t1]
    y = np.arange(len(lbls))
    dS = [x["pred_ddG_S_gain_kJ_med"] for x in t1]
    dk = [x["pred_ddG_k_gain_kJ_med"] for x in t1]
    ax.barh(y - 0.18, dk, height=0.34, color="#D97706", alpha=0.9, label="ΔΔG‡ turnover gain")
    ax.barh(y + 0.18, dS, height=0.34, color="#16A34A", alpha=0.9, label="ΔΔG‡ specificity gain")
    ax.axvline(0, color="black", lw=0.8)
    ax.axvline(2.33, color="#9333EA", ls="--", lw=1.2, label="G. partita gap (2.33 kJ/mol)")
    ax.set_yticks(y)
    ax.set_yticklabels(lbls, fontsize=6.6)
    ax.invert_yaxis()
    ax.set_xlabel("Predicted MC median gain (kJ/mol)")
    ax.set_title("A. Strategy A: 1BWV (G. partita) Top-8 Designs", fontweight="bold", fontsize=9)
    ax.legend(frameon=False, fontsize=5.8, loc="lower center", bbox_to_anchor=(0.62, 0.01))
    ax.grid(True, axis="x", alpha=0.2)

    # Panel B: Strategy B (5C2G GWS1B Top-8 singles: specificity at low ΔΦ)
    ax = axes[1]
    t2 = bp["5C2G"]["top15_single_mutants"][:8]
    lbls2 = [f"{x['mutation']} (d={x['min_dist_A']:.1f}Å)" for x in t2]
    y2 = np.arange(len(lbls2))
    dS2 = [x["pred_ddG_S_gain_kJ_med"] for x in t2]
    dk2 = [x["pred_ddG_k_gain_kJ_med"] for x in t2]
    ax.barh(y2 - 0.18, dS2, height=0.34, color="#0284C7", alpha=0.9, label="ΔΔG‡ specificity gain")
    ax.barh(y2 + 0.18, dk2, height=0.34, color="#16A34A", alpha=0.9, label="ΔΔG‡ turnover gain")
    ax.axvline(0, color="black", lw=0.8)
    ax.set_yticks(y2)
    ax.set_yticklabels(lbls2, fontsize=6.6)
    ax.invert_yaxis()
    ax.set_xlabel("Predicted MC median gain (kJ/mol)")
    ax.set_title(f"B. Strategy B: 5C2G (GWS1B) Designs (n={len(t2)})", fontweight="bold", fontsize=9)
    ax.legend(frameon=False, fontsize=5.8, loc="upper right")
    ax.set_xlim(min(dk2) - 0.03, max(dS2) + 0.09)
    ax.grid(True, axis="x", alpha=0.2)

    fig.suptitle("DMS-Filtered & Steric-Screened Sequence Design Blueprint (Exploratory MC Estimates)",
                 fontweight="bold", fontsize=10.1, y=0.96)
    fig.savefig(FIGURES / "F8_sequence_design_blueprint.svg")
    fig.savefig(FIGURES / "F8_sequence_design_blueprint.pdf")
    plt.close(fig)


if __name__ == "__main__":
    main()
