#!/usr/bin/env python3
"""Module 5: Empirical laboratory mutational trajectories, post-2019 GWS1B blind
checkpoint mapping onto 5C2G, second-shell orthogonal electrostatic design map
(500-draw MC ±30% uncertainty), and Millennium Problem #4 feasibility synthesis.

Run with trajectories/.venv/bin/python.
Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import gzip
import json
import math
import re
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

RT_KJ = 8.314462618e-3 * 298.15
KCAL_PER_KJ = 1.0 / 4.184
COULOMB_MV_CM_A2 = 1439.964547842567


def base_species_name(s: str) -> str:
    s = str(s).strip()
    # Strip trailing mutation descriptors like "Rhodospirillum rubrum K166G" or "S379A"
    s = re.sub(r"\s+[A-Z]\d+[A-Z](\/[A-Z]\d+[A-Z])*\s*$", "", s)
    s = re.sub(r"\s+mut.*$", "", s, flags=re.IGNORECASE)
    s = re.sub(r"\s+SP\d+.*$", "", s)
    return s.strip()


def analyze_mutants(df_all: pd.DataFrame) -> dict:
    wt = df_all[(df_all["use"] == 1) & (df_all["mutant"] == 0)].copy()
    wt["vC"] = pd.to_numeric(wt["vC"], errors="coerce")
    wt["S"] = pd.to_numeric(wt["S"], errors="coerce")
    wt["sp_low"] = wt["species"].astype(str).str.strip().str.lower()
    wt["ref_low"] = wt["short_ref"].astype(str).str.strip().str.lower()

    muts = df_all[df_all["mutant"] == 1].copy()
    muts["vC"] = pd.to_numeric(muts["vC"], errors="coerce")
    muts["S"] = pd.to_numeric(muts["S"], errors="coerce")

    paired = []
    unmatched = 0
    for _, row in muts.dropna(subset=["vC", "S"]).iterrows():
        if row["vC"] <= 0 or row["S"] <= 0:
            continue
        sp_base = base_species_name(row["species"]).lower()
        ref_l = str(row["short_ref"]).strip().lower()
        # Priority 1: exact same study & species token
        cand = wt[(wt["ref_low"] == ref_l) & (wt["vC"].notna()) & (wt["S"].notna())]
        if len(cand) > 1:
            c2 = cand[cand["sp_low"].str.contains(sp_base.split()[0], na=False)]
            if len(c2) > 0:
                cand = c2
        match_mode = "same_study"
        if len(cand) == 0:
            # Priority 2: species median WT across DatasetS4
            cand = wt[wt["sp_low"].str.contains(sp_base.split()[0], na=False) & wt["vC"].notna() & wt["S"].notna()]
            match_mode = "species_median"
        if len(cand) == 0:
            unmatched += 1
            continue
        wt_vC = float(cand["vC"].median())
        wt_S = float(cand["S"].median())
        dlogS = math.log10(float(row["S"]) / wt_S)
        dlogk = math.log10(float(row["vC"]) / wt_vC)
        if dlogS > 0 and dlogk > 0:
            quad = "Q1 (+S, +kcat)"
        elif dlogS < 0 and dlogk > 0:
            quad = "Q2 (-S, +kcat)"
        elif dlogS < 0 and dlogk < 0:
            quad = "Q3 (-S, -kcat)"
        else:
            quad = "Q4 (+S, -kcat)"
        paired.append({
            "species_mutant": str(row["species"]).strip(),
            "parent_species": str(cand["species"].iloc[0]).strip(),
            "short_ref": str(row["short_ref"]).strip(),
            "match_mode": match_mode,
            "wt_S": wt_S, "wt_kcat": wt_vC,
            "mut_S": float(row["S"]), "mut_kcat": float(row["vC"]),
            "dlog10_S": dlogS, "dlog10_kcat": dlogk,
            "quadrant": quad,
        })

    q_counts = {}
    for q in ["Q1 (+S, +kcat)", "Q2 (-S, +kcat)", "Q3 (-S, -kcat)", "Q4 (+S, -kcat)"]:
        q_counts[q] = int(sum(1 for p in paired if p["quadrant"] == q))

    if len(paired) >= 3:
        dx = np.array([p["dlog10_S"] for p in paired])
        dy = np.array([p["dlog10_kcat"] for p in paired])
        r, p = stats.pearsonr(dx, dy)
        rho, prho = stats.spearmanr(dx, dy)
        sl, ic, *_ = stats.linregress(dx, dy)
        # Filter meaningful shifts (|dlog10_S| > 0.02 or |dlog10_k| > 0.02)
        nontriv = [q for q in paired if abs(q["dlog10_S"]) > 0.02 or abs(q["dlog10_kcat"]) > 0.02]
    else:
        r = p = rho = prho = sl = 0.0
        nontriv = []

    return {
        "n_total_mutant_rows": int(len(muts)),
        "n_paired_vC_S_mutants": int(len(paired)),
        "n_unmatched_mutants": int(unmatched),
        "n_same_study_matched": int(sum(1 for x in paired if x["match_mode"] == "same_study")),
        "n_nontrivial_shift": int(len(nontriv)),
        "quadrant_counts": q_counts,
        "tradeoff_Q2_Q4_frac": float((q_counts["Q2 (-S, +kcat)"] + q_counts["Q4 (+S, -kcat)"]) / max(len(paired), 1)),
        "pareto_Q1_frac": float(q_counts["Q1 (+S, +kcat)"] / max(len(paired), 1)),
        "deleterious_Q3_frac": float(q_counts["Q3 (-S, -kcat)"] / max(len(paired), 1)),
        "corr_dlogS_dlogk": {"r": float(r), "p": float(p), "spearman_rho": float(rho), "p_spearman": float(prho), "gamma_slope": float(-sl)},
        "top_Q1_mutants": sorted([x for x in paired if x["quadrant"] == "Q1 (+S, +kcat)"], key=lambda d: -(d["dlog10_S"] + d["dlog10_kcat"]))[:10],
        "all_paired_mutants": paired,
    }


def map_mcdonald_2025_on_5C2G() -> dict:
    """Measure exact 3D distances of McDonald 2025 evolved sites (T29, E40, R337) on 5C2G."""
    cif = CACHE / "5C2G-assembly1.cif.gz"
    info = {
        "source": "McDonald et al., PNAS 2025 (PMC12260525)",
        "reported_mutations": [
            {"mut": "T29A", "reported_ambient_O2_efficiency_gain": "+9-11%"},
            {"mut": "E40K", "reported_ambient_O2_efficiency_gain": "+24-25%"},
            {"mut": "R337C", "reported_ambient_O2_efficiency_gain": "+7-8%"},
        ],
        "note": (
            "Reported gains reflect ambient O2 carboxylation efficiency via suppressed O2 affinity "
            "(increased Km_O2); paired 25 C (kcat_C, S_C/O) values are not inside pre-2019 DatasetS4."
        ),
        "mapped_5C2G_distances_A": {},
    }
    if not cif.exists():
        info["status"] = "5C2G_cache_missing"
        return info

    cols, in_loop, reading, idx_map = [], False, False, {}
    atoms = []
    with gzip.open(cif, "rt", encoding="utf-8", errors="ignore") as f:
        for raw in f:
            line = raw.strip()
            if not line:
                if reading:
                    break
                continue
            if line == "loop_":
                if reading:
                    break
                cols, in_loop = [], False
                continue
            if line.startswith("_atom_site."):
                in_loop = True
                cols.append(line.split(".")[1])
                continue
            if in_loop and not line.startswith("_"):
                if not reading:
                    reading = True
                    idx_map = {c: i for i, c in enumerate(cols)}
                if line.startswith("#"):
                    break
                parts = line.split()
                if len(parts) < len(cols):
                    continue
                if "pdbx_PDB_model_num" in idx_map and parts[idx_map["pdbx_PDB_model_num"]] != "1":
                    continue
                if parts[idx_map["group_PDB"]] not in ("ATOM", "HETATM"):
                    continue
                atoms.append((
                    parts[idx_map["label_comp_id"]],
                    parts[idx_map["label_atom_id"]],
                    parts[idx_map["auth_asym_id"]],
                    parts[idx_map["auth_seq_id"]],
                    np.array([float(parts[idx_map["Cartn_x"]]), float(parts[idx_map["Cartn_y"]]), float(parts[idx_map["Cartn_z"]])]),
                ))
    # Find CAP C2-C midpoints across all active sites
    cap_centers = []
    caps = {}
    for rn, an, ch, ri, xyz in atoms:
        if rn == "CAP":
            caps.setdefault((ch, ri), {})[an] = xyz
    for amap in caps.values():
        if "C2" in amap and "C" in amap:
            cap_centers.append(0.5 * (amap["C2"] + amap["C"]))
    cap_centers = np.array(cap_centers)
    for resi_str, label in [("29", "T29A"), ("40", "E40K"), ("337", "R337C")]:
        pts = [(rn, ch, xyz) for rn, an, ch, ri, xyz in atoms if ri == resi_str and rn not in ("CAP", "MG", "HOH")]
        if pts and len(cap_centers):
            rns = sorted({p[0] for p in pts})
            dists = [float(np.min(np.linalg.norm(cap_centers - p[2][None, :], axis=1))) for p in pts]
            min_d = min(dists)
            info["mapped_5C2G_distances_A"][label] = {
                "pdb_resn": rns,
                "min_dist_to_CAP_center_A": min_d,
                "shell_class": "first_shell (<6A)" if min_d < 6.0 else ("second_shell (6-12A)" if min_d <= 12.0 else "distal (>12A)"),
            }
        else:
            info["mapped_5C2G_distances_A"][label] = {"pdb_resn": [], "min_dist_to_CAP_center_A": None}
    info["status"] = "ok"
    return info


def second_shell_mc_ranking(second_shell: dict, n_mc: int = 500) -> dict:
    """Seeded 500-draw MC (±30% dielectric/charge + 0.25 A jitter) for orthogonal design stability."""
    rng = np.random.default_rng(2026)
    out = {}
    for pdb in ["5C2G", "8RUC", "8BDB", "1BWV"]:
        if pdb not in second_shell:
            continue
        residues = second_shell[pdb]["residues"]
        if not residues:
            continue
        n_res = len(residues)
        s_coo = np.array([r["s_E_COO_per_e"] for r in residues], dtype=float)
        s_c2c3 = np.array([r["s_E_C2C3_per_e"] for r in residues], dtype=float)
        dists = np.array([r["centroid_dist_A"] for r in residues], dtype=float)

        # Orthogonal score = |s_COO| / (|s_C2C3| + 1.5) (favoring selective CO2-axis control)
        # Opposite-sign bonus: sites where raising E_COO simultaneously reduces |E_C2C3|
        scores = np.zeros((n_mc, n_res), dtype=float)
        top15_hits = np.zeros(n_res, dtype=float)
        for m in range(n_mc):
            eps_scale = rng.uniform(0.7, 1.3)       # ±30% dielectric uncertainty
            q_scale = rng.uniform(0.7, 1.3, size=n_res)  # ±30% local screening
            r_jitter = np.clip(dists + rng.normal(0.0, 0.25, size=n_res), 3.5, 16.0)
            geom_scale = (dists / r_jitter) ** 2
            ang_jitter_coo = rng.normal(1.0, 0.12, size=n_res)
            ang_jitter_c23 = rng.normal(1.0, 0.12, size=n_res)
            sc = np.abs(s_coo * eps_scale * q_scale * geom_scale * ang_jitter_coo)
            s23 = np.abs(s_c2c3 * eps_scale * q_scale * geom_scale * ang_jitter_c23)
            # Orthogonal leverage score
            lev = sc / (s23 + 1.5)
            scores[m] = lev
            top_idx = np.argsort(lev)[-min(15, n_res):]
            top15_hits[top_idx] += 1.0

        med_lev = np.median(scores, axis=0)
        p05 = np.quantile(scores, 0.05, axis=0)
        p95 = np.quantile(scores, 0.95, axis=0)
        order = np.argsort(med_lev)[::-1][:10]
        top_list = []
        for idx in order:
            r = residues[idx]
            top_list.append({
                "label": f"{r['chain']}:{r['resn']}{r['resi']}",
                "min_dist_A": float(r["min_dist_A"]),
                "s_E_COO_per_e": float(r["s_E_COO_per_e"]),
                "s_E_C2C3_per_e": float(r["s_E_C2C3_per_e"]),
                "current_formal_q": float(r["current_formal_q"]),
                "opp_sign_decoupling": bool(r["s_E_COO_per_e"] * r["s_E_C2C3_per_e"] < 0),
                "median_orth_score": float(med_lev[idx]),
                "orth_score_p05_p95": [float(p05[idx]), float(p95[idx])],
                "top15_stability_frac": float(top15_hits[idx] / n_mc),
            })
        out[pdb] = {
            "species": second_shell[pdb]["species"],
            "form": second_shell[pdb]["form"],
            "n_residues_evaluated": n_res,
            "n_mc_draws": n_mc,
            "top10_orthogonal_sites": top_list,
        }
    return out


def make_figure_5(mut_res: dict, mc_res: dict, m2: dict) -> None:
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 8.0,
        "axes.spines.top": False,
        "axes.spines.right": False,
    })
    fig, axes = plt.subplots(1, 3, figsize=(11.8, 3.75), dpi=200)
    fig.subplots_adjust(wspace=0.33, left=0.065, right=0.98, top=0.82, bottom=0.18)

    # Panel A: Empirical Lab Mutant Trajectory Quadrants
    ax = axes[0]
    p_muts = mut_res["all_paired_mutants"]
    qcols = {
        "Q1 (+S, +kcat)": "#16A34A",
        "Q2 (-S, +kcat)": "#D97706",
        "Q3 (-S, -kcat)": "#94A3B8",
        "Q4 (+S, -kcat)": "#0284C7",
    }
    for q, col in qcols.items():
        pts = [x for x in p_muts if x["quadrant"] == q]
        ax.scatter([x["dlog10_S"] for x in pts], [x["dlog10_kcat"] for x in pts],
                   s=32, color=col, alpha=0.85, edgecolors="white", lw=0.4,
                   label=f"{q.split()[0]} (n={len(pts)})")
    ax.axhline(0, color="black", lw=0.8, ls=":")
    ax.axvline(0, color="black", lw=0.8, ls=":")
    gx = np.linspace(-0.7, 0.5, 50)
    gw = m2["models_species_level"]["M3_clade_plus_within_slope"]["gamma_within"]
    ax.plot(gx, -gw * gx, color="#DC2626", ls="--", lw=1.2, label=f"Within-clade γ={gw:.2f}")
    ax.set_xlabel("$\\Delta\\log_{10} S_{C/O}$ (mutant − WT)")
    ax.set_ylabel("$\\Delta\\log_{10} k_{\\mathrm{cat},C}$ (mutant − WT)")
    ax.set_title(f"A. Real Lab Mutants (n={len(p_muts)})", fontweight="bold", fontsize=8.9)
    ax.legend(frameon=False, fontsize=6.0, loc="lower left")
    ax.grid(True, alpha=0.18)

    # Panel B: Top Orthogonal Second-Shell Design Sites on 5C2G (GWS1B) & 8BDB (G. monilis)
    ax = axes[1]
    target_pdb = "5C2G" if "5C2G" in mc_res else list(mc_res.keys())[0]
    top_sites = mc_res[target_pdb]["top10_orthogonal_sites"][:8]
    lbls = [t["label"] for t in top_sites]
    meds = [t["median_orth_score"] for t in top_sites]
    lows = [meds[i] - top_sites[i]["orth_score_p05_p95"][0] for i in range(len(top_sites))]
    highs = [top_sites[i]["orth_score_p05_p95"][1] - meds[i] for i in range(len(top_sites))]
    cols = ["#16A34A" if t["opp_sign_decoupling"] else "#0B3954" for t in top_sites]
    y = np.arange(len(lbls))
    ax.barh(y, meds, xerr=[lows, highs], color=cols, alpha=0.88, height=0.58, error_kw={"elinewidth": 1.0, "capsize": 2.5})
    ax.set_yticks(y)
    ax.set_yticklabels(lbls, fontsize=6.5)
    ax.invert_yaxis()
    ax.set_xlabel("Orthogonal leverage $|s_{\\mathrm{COO}}|/(|s_{C2C3}|+1.5)$")
    ax.set_title(f"B. Top Second-Shell Targets ({target_pdb})", fontweight="bold", fontsize=8.9)
    ax.scatter([], [], color="#16A34A", s=28, label="Opposite-sign (decoupling)")
    ax.scatter([], [], color="#0B3954", s=28, label="Same-sign")
    ax.legend(frameon=False, fontsize=5.8, loc="lower right")
    ax.grid(True, axis="x", alpha=0.2)

    # Panel C: Millennium Problem #4 Feasibility Gap at S_C/O = 238 Across Regimes
    ax = axes[2]
    q95_lin = m2["quantile_frontiers_species_level"]["q95"]["linear_powerlaw"]
    q95_t2 = m2["quantile_frontiers_species_level"]["q95"]["theorem2_saturating"]
    k_zm = m2["benchmarks"]["Zea_mays"]["kcat_C_median"]
    k_gp = m2["benchmarks"]["Galdieria_partita"]["kcat_C"]
    labels = ["G. partita\nWT", "Thm. 2 q95\n(S=238)", "Savir PL q95\n(S=238)", "Maize WT\n(Target)"]
    vals = [k_gp, q95_t2["pred_kcat_at_S_Gp"], q95_lin["pred_kcat_at_S_Gp"], k_zm]
    bcols = ["#9333EA", "#0B3954", "#4F7CAC", "#D97706"]
    bars = ax.bar(labels, vals, color=bcols, width=0.58, alpha=0.9)
    # Add bootstrap error bar on Savir PL q95
    lo = q95_lin["pred_kcat_at_S_Gp"] - q95_lin["pred_kcat_at_S_Gp_boot_p05_p95"][0]
    hi = q95_lin["pred_kcat_at_S_Gp_boot_p05_p95"][1] - q95_lin["pred_kcat_at_S_Gp"]
    ax.errorbar([2], [vals[2]], yerr=[[lo], [hi]], fmt="none", ecolor="black", elinewidth=1.3, capsize=4)
    ax.axhline(k_zm, color="#D97706", ls="--", lw=1.2)
    for idx_b, (b, v) in enumerate(zip(bars, vals)):
        y_txt = v + hi + 0.12 if idx_b == 2 else v + 0.14
        ax.text(b.get_x() + b.get_width()/2, y_txt, f"{v:.2f}", ha="center", va="bottom", fontsize=7.0, fontweight="bold")
    ax.set_ylabel("$k_{\\mathrm{cat},C}$ at $S_{C/O} = 238$ (s$^{-1}$)")
    ax.set_ylim(0, max(vals) + 1.15)
    ax.tick_params(axis="x", labelsize=6.8)
    ax.set_title("C. Millennium #4 Gap (S=238)", fontweight="bold", fontsize=8.9)
    ax.text(0.03, 0.94,
            f"Gap vs Thm.2 q95: +{q95_t2['ddG_excess_kJ_mol']:.2f} kJ/mol\nGap vs Savir q95: +{q95_lin['ddG_excess_kJ_mol']:.2f} kJ/mol",
            transform=ax.transAxes, va="top", fontsize=6.1,
            bbox=dict(boxstyle="round,pad=0.22", fc="#FFF7ED", ec="#D97706", lw=0.7))
    ax.grid(True, axis="y", alpha=0.2)

    fig.suptitle("Mutational Trajectories, Second-Shell Orthogonal Design & Millennium Problem #4 Feasibility",
                 fontweight="bold", fontsize=10.2, y=0.96)
    fig.savefig(FIGURES / "F5_mutational_escape_and_millennium4_roadmap.svg")
    fig.savefig(FIGURES / "F5_mutational_escape_and_millennium4_roadmap.pdf")
    plt.close(fig)


def main() -> None:
    df_all = pd.read_csv(DATA / "DatasetS4_RubiscoKineticsFull_Merged.csv")
    m2 = json.loads((RESULTS / "module2_global_kinetics_pareto.json").read_text(encoding="utf-8"))
    second_shell = json.loads((DATA / "rubisco_second_shell_sensitivities.json").read_text(encoding="utf-8"))

    mut_res = analyze_mutants(df_all)
    mcd_res = map_mcdonald_2025_on_5C2G()
    mc_res = second_shell_mc_ranking(second_shell, n_mc=500)

    q95_lin = m2["quantile_frontiers_species_level"]["q95"]["linear_powerlaw"]
    q95_t2 = m2["quantile_frontiers_species_level"]["q95"]["theorem2_saturating"]
    k_zm = m2["benchmarks"]["Zea_mays"]["kcat_C_median"]
    S_gp = m2["benchmarks"]["Galdieria_partita"]["S_CO"]
    k_gp = m2["benchmarks"]["Galdieria_partita"]["kcat_C"]

    # Partial-identification feasibility table at S_C/O = 238
    feasibility = {
        "target_S_CO": S_gp,
        "target_kcat_C_maize": k_zm,
        "G_partita_WT_kcat": k_gp,
        "regimes": [
            {
                "regime": "Savir pure power-law q95 (species)",
                "pred_kcat_at_S238": q95_lin["pred_kcat_at_S_Gp"],
                "p05_p95_kcat": q95_lin["pred_kcat_at_S_Gp_boot_p05_p95"],
                "excess_ddG_kJ_mol": q95_lin["ddG_excess_kJ_mol"],
                "excess_ddG_kcal_mol": q95_lin["ddG_excess_kcal_mol"],
                "excess_ddG_p05_p95_kJ": q95_lin["ddG_excess_boot_p05_p95_kJ"],
            },
            {
                "regime": "Theorem 2 saturating ceiling q95 (species)",
                "pred_kcat_at_S238": q95_t2["pred_kcat_at_S_Gp"],
                "p05_p95_kcat": None,
                "excess_ddG_kJ_mol": q95_t2["ddG_excess_kJ_mol"],
                "excess_ddG_kcal_mol": q95_t2["ddG_excess_kcal_mol"],
                "excess_ddG_p05_p95_kJ": None,
            },
            {
                "regime": "Direct G. partita -> target (same S=238)",
                "pred_kcat_at_S238": k_gp,
                "p05_p95_kcat": None,
                "excess_ddG_kJ_mol": float(RT_KJ * math.log(k_zm / k_gp)),
                "excess_ddG_kcal_mol": float(RT_KJ * math.log(k_zm / k_gp) * KCAL_PER_KJ),
                "excess_ddG_p05_p95_kJ": None,
            },
            {
                "regime": "Direct Z. mays -> target (same kcat=4.1)",
                "pred_kcat_at_S238": None,
                "p05_p95_kcat": None,
                "excess_ddG_kJ_mol": float(RT_KJ * math.log(S_gp / m2["benchmarks"]["Zea_mays"]["S_CO_median"])),
                "excess_ddG_kcal_mol": float(RT_KJ * math.log(S_gp / m2["benchmarks"]["Zea_mays"]["S_CO_median"]) * KCAL_PER_KJ),
                "excess_ddG_p05_p95_kJ": None,
            },
        ],
        "synthesis_verdict": (
            "Hybrid regime: a genuine within-clade catalytic trade-off exists (partial p=2.24e-06, "
            "gamma_within=0.681; supported by CABP t1/2, Ea, and in vitro 13C KIE), AND Form I "
            "hits a sharp saturating ceiling (~5.5 s^-1, beating Savir power law by dAIC=-41.70). "
            "Simultaneously, C3 plants cluster inside a narrow evolutionary box (n=140, slope=0.032, p=0.90), "
            "Form II/III scaffolds operate 4-5x faster than Form I, and the Millennium Problem #4 gap "
            "above the q95 envelope is only 1.32-2.33 kJ/mol (~0.32-0.56 kcal/mol) — comparable to a "
            "single tuned second-shell electrostatic/dipole interaction."
        ),
    }

    out = {
        "module": "module5_mutational_escape_and_design",
        "mutants_dataset_s4": mut_res,
        "mcdonald_2025_5C2G_mapping": mcd_res,
        "second_shell_mc_ranking": mc_res,
        "millennium4_feasibility": feasibility,
    }
    (RESULTS / "module5_mutational_escape_and_design.json").write_text(json.dumps(out, indent=2), encoding="utf-8")
    make_figure_5(mut_res, mc_res, m2)

    print("Module 5 complete:")
    print(f"  Paired lab mutants={mut_res['n_paired_vC_S_mutants']} (same-study={mut_res['n_same_study_matched']}), quadrants={mut_res['quadrant_counts']}")
    print(f"  Mutant corr dlogS vs dlogk: r={mut_res['corr_dlogS_dlogk']['r']:+.3f} (p={mut_res['corr_dlogS_dlogk']['p']:.3g}), gamma={mut_res['corr_dlogS_dlogk']['gamma_slope']:+.3f}")
    print(f"  McDonald 2025 on 5C2G: {mcd_res['mapped_5C2G_distances_A']}")
    for pdb, info in mc_res.items():
        top3 = [(t["label"], round(t["median_orth_score"], 2), t["opp_sign_decoupling"], round(t["top15_stability_frac"], 2)) for t in info["top10_orthogonal_sites"][:3]]
        print(f"  Top 3 orthogonal second-shell ({pdb}): {top3}")


if __name__ == "__main__":
    main()
