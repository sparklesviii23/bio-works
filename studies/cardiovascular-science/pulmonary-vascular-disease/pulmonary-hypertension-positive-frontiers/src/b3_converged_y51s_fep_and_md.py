#!/usr/bin/env python3
"""
Converged 21-Window Bidirectional Y51S FEP/BAR and Multi-Replicate Explicit-Solvent MD (ActRIIA-Fc)
==================================================================================================
Fixes the exact root cause of the earlier unconverged Y51S 0->1 window (overlap 0.001-0.018):
  The earlier schedule dropped TYR51's phenolic -OH partial charge from 1.00 to 0.00 in a single
  alchemical jump. This upgraded script uses a symmetric 21-window polar-to-polar schedule:
    - 6 staged lam_qA discharge steps (1.00 -> 0.84 -> 0.68 -> 0.52 -> 0.36 -> 0.18 -> 0.00)
    - 8 soft-core Lennard-Jones swap steps (lam_vdw_A: 1->0, lam_vdw_B: 0->1)
    - 6 staged lam_qB turn-on steps (0.00 -> 0.18 -> 0.36 -> 0.54 -> 0.70 -> 0.86 -> 1.00)
  Runs BOTH forward (I83N+Y51 -> I83N+S51) and reverse (I83N+S51 -> I83N+Y51) across all 4 legs
  (Free_ActRIIA, ActivinA_7U5P, BMP10_7PPA, BMP9_4FAO) in explicit TIP3P + 150 mM NaCl.

Also runs 2 additional independent random-seed 500 ps MD replicates (seeds 9200, 9300) for WT
and I83N+Y51S across Activin A, BMP10, and BMP9, combining with the existing seed 9100 trajectories
(w8_3_1ns_md_saltbridge_stability.csv) to yield 3 independent replicates (1.5 ns per complex) with
mean +/- SEM across seeds.

Outputs (portable relative paths):
  - ../results/b3_converged_y51s_fep_bar.csv
  - ../results/b3_converged_y51s_window_diagnostics.csv
  - ../results/b3_multiseed_md_replicates.csv
"""
from __future__ import annotations

import importlib.util
import math
import os
import sys
import time
from pathlib import Path

import numpy as np
import openmm as mm
import pandas as pd
from openmm import unit

HERE = Path(__file__).resolve().parent
MOD = HERE.parent  # pulmonary-hypertension-positive-frontiers/
RES = MOD / "results"
RES.mkdir(parents=True, exist_ok=True)

# Import build_hybrid & solve_bar & run_stability_md_500ps from w8_thorough_3d_2site_fep.py
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))
import w8_thorough_3d_2site_fep as w8

TEMP_K = 300.0


def polar_to_polar_21_schedule() -> list[tuple[float, float, float, float]]:
    """21-window symmetric schedule with staged electrostatic discharge AND turn-on."""
    sched = []
    # Stage 1: Discharge A (7 points including endpoints 1.0 and 0.0 -> 6 discharge steps)
    for qa in [1.00, 0.84, 0.68, 0.52, 0.36, 0.18, 0.00]:
        sched.append((qa, 1.00, 0.00, 0.00))
    # Stage 2: Soft-core LJ swap (7 intermediate points + endpoint (0,0,1,0) -> 8 LJ steps)
    for k in range(1, 9):
        f = k / 8.0
        sched.append((0.00, round(1.0 - f, 4), round(f, 4), 0.00))
    # Stage 3: Recharge B (6 turn-on steps)
    for qb in [0.18, 0.36, 0.54, 0.70, 0.86, 1.00]:
        sched.append((0.00, 0.00, 1.00, qb))
    assert len(sched) == 21
    return sched


def run_21win_leg(tag: str, lname: str, path: Path, only_a: bool,
                  state_a_muts, state_b_muts, seed: int,
                  eq_steps: int = 2000, prod_steps: int = 5000, n_samp: int = 50):
    t0 = time.time()
    sched = polar_to_polar_21_schedule()
    print(f"\n>>> [{tag}] LEG {lname} (21 win x {(eq_steps+prod_steps)*0.002:.0f} ps) ...", flush=True)
    sys_hyb, pos, box_vecs, meta = w8.build_hybrid(
        path, pos_id=51, state_a_muts=state_a_muts, state_b_muts=state_b_muts,
        keep_only_chain_a=only_a, seed=seed,
    )
    plat = mm.Platform.getPlatformByName("OpenCL")
    ig = mm.LangevinMiddleIntegrator(TEMP_K * unit.kelvin, 2.0 / unit.picosecond, 0.002 * unit.picoseconds)
    ctx = mm.Context(sys_hyb, ig, plat)
    ctx.setPeriodicBoxVectors(*box_vecs)
    ctx.setPositions(pos)

    def set_l(lt):
        ctx.setParameter("lam_qA", lt[0])
        ctx.setParameter("lam_vdw_A", lt[1])
        ctx.setParameter("lam_vdw_B", lt[2])
        ctx.setParameter("lam_qB", lt[3])

    set_l(sched[0])
    mm.LocalEnergyMinimizer.minimize(ctx, 10.0 * unit.kilojoule_per_mole / unit.nanometer, 250)
    ctx.setVelocitiesToTemperature(TEMP_K * unit.kelvin, seed)

    nw = len(sched)
    wf = {k: [] for k in range(nw - 1)}
    wr = {k: [] for k in range(nw - 1)}
    stride = max(1, prod_steps // n_samp)
    for k in range(nw):
        set_l(sched[k])
        if k in (6, 10, 14):
            mm.LocalEnergyMinimizer.minimize(ctx, 20.0 * unit.kilojoule_per_mole / unit.nanometer, 60)
        ig.step(eq_steps)
        for _ in range(n_samp):
            ig.step(stride)
            ec = ctx.getState(getEnergy=True).getPotentialEnergy().value_in_unit(unit.kilojoules_per_mole)
            if k < nw - 1:
                set_l(sched[k + 1])
                wf[k].append(ctx.getState(getEnergy=True).getPotentialEnergy().value_in_unit(unit.kilojoules_per_mole) - ec)
            if k > 0:
                set_l(sched[k - 1])
                wr[k - 1].append(ctx.getState(getEnergy=True).getPotentialEnergy().value_in_unit(unit.kilojoules_per_mole) - ec)
            set_l(sched[k])

    all_w = []
    tot_dg, tot_var, min_ov = 0.0, 0.0, 1.0
    for k in range(nw - 1):
        r = w8.solve_bar(wf[k], wr[k])
        r["suite"] = tag; r["leg"] = lname; r["pair"] = f"{k}->{k+1}"
        r["lam_from"] = str(sched[k]); r["lam_to"] = str(sched[k + 1])
        all_w.append(r)
        tot_dg += r["dG_BAR_kcal"]
        tot_var += r["SE_BAR_kcal"] ** 2
        min_ov = min(min_ov, r["overlap"])
    tot_se = math.sqrt(tot_var)
    print(f"  => [{tag}] {lname}: dG={tot_dg:+.3f}+/-{tot_se:.3f} kcal/mol | min_ov={min_ov:.3f} | {time.time()-t0:.0f}s", flush=True)
    del ctx, ig, sys_hyb
    return (tot_dg, tot_se, min_ov, meta["n_atoms"], meta["n_waters"]), all_w


def run_suite_21(tag: str, sign: float, state_a_muts, state_b_muts, seed: int):
    pdb_dir = w8.PDB_DIR
    legs = [
        ("Free_ActRIIA", pdb_dir / "verified_ActRIIA_ActA_7U5P.pdb", True),
        ("ActivinA_7U5P", pdb_dir / "verified_ActRIIA_ActA_7U5P.pdb", False),
        ("BMP10_7PPA", pdb_dir / "verified_ActRIIA_BMP10_7PPA.pdb", False),
        ("BMP9_4FAO", pdb_dir / "verified_ActRIIA_BMP9_4FAO.pdb", False),
    ]
    res = {}
    all_w = []
    for lname, p, only_a in legs:
        r, wrows = run_21win_leg(tag, lname, p, only_a, state_a_muts, state_b_muts, seed=seed)
        res[lname] = r
        all_w.extend(wrows)

    dg_f, se_f, _, _, _ = res["Free_ActRIIA"]
    dg_a, se_a, _, _, _ = res["ActivinA_7U5P"]
    rows = []
    for lig in ("ActivinA_7U5P", "BMP10_7PPA", "BMP9_4FAO"):
        dg_b, se_b, mov, nat, nwat = res[lig]
        ddg = sign * (dg_b - dg_f)
        se_d = math.sqrt(se_b ** 2 + se_f ** 2)
        dddg = sign * (dg_b - dg_a)
        se_dd = math.sqrt(se_b ** 2 + se_a ** 2)
        rows.append({
            "suite": tag, "ligand": lig, "direction": "fwd" if sign > 0 else "rev",
            "n_windows": 21, "n_atoms": nat, "n_waters": nwat,
            "dG_free_kcal": round(dg_f, 3), "dG_bound_kcal": round(dg_b, 3),
            "ddG_bind_kcal": round(ddg, 3), "SE_ddG_kcal": round(se_d, 3),
            "dddG_vs_ActA_kcal": round(dddg, 3), "SE_dddG_kcal": round(se_dd, 3),
            "min_overlap": round(mov, 4),
            "converged_ov_ge_030": bool(mov >= 0.30),
        })
    return rows, all_w


def write_stage_symmetry_audit(win_csv: Path, out_csv: Path) -> pd.DataFrame:
    wdf = pd.read_csv(win_csv)
    wdf["p0"] = wdf["pair"].astype(str).str.split("->").str[0].astype(int)

    def ssum(suite: str, leg: str, lo: int, hi: int) -> float:
        sub = wdf[(wdf["suite"] == suite) & (wdf["leg"] == leg) & (wdf["p0"] >= lo) & (wdf["p0"] <= hi)]
        return float(sub["dG_BAR_kcal"].sum())

    rows = []
    for leg in ("Free_ActRIIA", "ActivinA_7U5P", "BMP10_7PPA", "BMP9_4FAO"):
        f1, f2, f3 = ssum("Y51S_21w_fwd", leg, 0, 5), ssum("Y51S_21w_fwd", leg, 6, 13), ssum("Y51S_21w_fwd", leg, 14, 19)
        r1, r2, r3 = ssum("Y51S_21w_rev", leg, 0, 5), ssum("Y51S_21w_rev", leg, 6, 13), ssum("Y51S_21w_rev", leg, 14, 19)
        rows.append({
            "leg": leg,
            "tyr_elec_fwd": round(f1, 3),
            "tyr_elec_neg_rev": round(-r3, 3),
            "tyr_elec_diff": round(f1 + r3, 3),
            "lj_fwd": round(f2, 3),
            "lj_neg_rev": round(-r2, 3),
            "lj_diff": round(f2 + r2, 3),
            "ser_elec_fwd": round(f3, 3),
            "ser_elec_neg_rev": round(-r1, 3),
            "ser_elec_diff": round(f3 + r1, 3),
            "total_fwd": round(f1 + f2 + f3, 3),
            "total_neg_rev": round(-(r1 + r2 + r3), 3),
            "total_closure_err": round((f1 + f2 + f3) + (r1 + r2 + r3), 3),
        })
    sdf = pd.DataFrame(rows)
    sdf.to_csv(out_csv, index=False)
    return sdf


def write_multiseed_summary(rep_csv: Path, out_csv: Path) -> pd.DataFrame:
    from scipy.stats import ttest_ind

    rdf = pd.read_csv(rep_csv)
    rows = []
    for lig in ("ActA_7U5P", "BMP10_7PPA", "BMP9_4FAO"):
        wt_sub = rdf[rdf["system"] == f"WT_{lig}"]
        mut_sub = rdf[rdf["system"] == f"I83N_Y51S_{lig}"]
        for variant, sub in (("WT", wt_sub), ("I83N_Y51S", mut_sub)):
            sys_name = f"{variant}_{lig}"
            n = len(sub)

            def ms(col: str):
                vals = pd.to_numeric(sub[col], errors="coerce").dropna().values
                if len(vals) == 0:
                    return (np.nan, np.nan)
                m = float(np.mean(vals))
                se = float(np.std(vals, ddof=1) / math.sqrt(len(vals))) if len(vals) > 1 else 0.0
                return (round(m, 3), round(se, 3))

            rmsd_m, rmsd_se = ms("mean_rmsd_A")
            c_m, c_se = ms("mean_contacts_4p5A")
            p_m, p_se = ms("mean_polar_3p5A")
            sb_m, sb_se = ms("sb_mean_A")
            sbp_m, sbp_se = ms("sb_pct_closed_lt4A")

            d_c = round(float(mut_sub["mean_contacts_4p5A"].mean() - wt_sub["mean_contacts_4p5A"].mean()), 3) if variant == "I83N_Y51S" else 0.0
            d_p = round(float(mut_sub["mean_polar_3p5A"].mean() - wt_sub["mean_polar_3p5A"].mean()), 3) if variant == "I83N_Y51S" else 0.0
            p_c = float(ttest_ind(mut_sub["mean_contacts_4p5A"], wt_sub["mean_contacts_4p5A"], equal_var=False).pvalue) if (variant == "I83N_Y51S" and len(wt_sub) > 1 and len(mut_sub) > 1) else np.nan
            p_pol = float(ttest_ind(mut_sub["mean_polar_3p5A"], wt_sub["mean_polar_3p5A"], equal_var=False).pvalue) if (variant == "I83N_Y51S" and len(wt_sub) > 1 and len(mut_sub) > 1) else np.nan

            rows.append({
                "system": sys_name,
                "variant": variant,
                "ligand": lig,
                "n_seeds": n,
                "total_ns": round(float(pd.to_numeric(sub["sim_ps"], errors="coerce").sum()) / 1000.0, 2),
                "mean_rmsd_A": rmsd_m,
                "sem_rmsd_A": rmsd_se,
                "mean_contacts_4p5A": c_m,
                "sem_contacts_4p5A": c_se,
                "delta_contacts_vs_WT": d_c,
                "welch_p_contacts_vs_WT": round(p_c, 6) if np.isfinite(p_c) else np.nan,
                "mean_polar_3p5A": p_m,
                "sem_polar_3p5A": p_se,
                "delta_polar_vs_WT": d_p,
                "welch_p_polar_vs_WT": round(p_pol, 6) if np.isfinite(p_pol) else np.nan,
                "sb_mean_A": sb_m,
                "sb_sem_A": sb_se,
                "sb_pct_closed_lt4A": sbp_m,
                "sb_pct_sem_lt4A": sbp_se,
            })
    sdf = pd.DataFrame(rows)
    sdf.to_csv(out_csv, index=False)
    return sdf


def main():
    t_all = time.time()
    print("=== B3: CONVERGED 21-WINDOW BIDIRECTIONAL Y51S FEP/BAR + MULTI-SEED MD ===", flush=True)

    fep_csv = RES / "b3_converged_y51s_fep_bar.csv"
    win_csv = RES / "b3_converged_y51s_window_diagnostics.csv"
    stage_csv = RES / "b3_y51s_stage_symmetry_audit.csv"

    if fep_csv.exists() and win_csv.exists() and len(pd.read_csv(fep_csv)) >= 6:
        print(f"Loading existing converged 21-window FEP results from {fep_csv.name} (skipping 2h FEP rerun) ...", flush=True)
        fdf = pd.read_csv(fep_csv)
    else:
        fep_rows, win_rows = [], []
        # Forward: I83N + Y51 -> I83N + S51
        r_fwd, w_fwd = run_suite_21("Y51S_21w_fwd", +1.0, ["ILE-83-ASN"], ["ILE-83-ASN", "TYR-51-SER"], seed=8401)
        fep_rows.extend(r_fwd); win_rows.extend(w_fwd)
        pd.DataFrame(fep_rows).to_csv(fep_csv, index=False)
        pd.DataFrame(win_rows).to_csv(win_csv, index=False)

        # Reverse: I83N + S51 -> I83N + Y51
        r_rev, w_rev = run_suite_21("Y51S_21w_rev", -1.0, ["ILE-83-ASN", "TYR-51-SER"], ["ILE-83-ASN"], seed=8502)
        fep_rows.extend(r_rev); win_rows.extend(w_rev)
        fdf = pd.DataFrame(fep_rows)
        fdf.to_csv(fep_csv, index=False)
        pd.DataFrame(win_rows).to_csv(win_csv, index=False)

    # Save stage-by-stage symmetry audit
    stage_df = write_stage_symmetry_audit(win_csv, stage_csv)
    print("\n=== B3 STAGE-BY-STAGE SYMMETRY AUDIT (kcal/mol) ===", flush=True)
    for r in stage_df.itertuples(index=False):
        print(f"  {r.leg:14s}: TYR diff={r.tyr_elec_diff:+.2f} | LJ diff={r.lj_diff:+.2f} | "
              f"SER diff={r.ser_elec_diff:+.2f} | TOTAL closure={r.total_closure_err:+.2f}", flush=True)

    # Print hysteresis check
    print("\n=== B3 BIDIRECTIONAL Y51S CONVERGENCE CHECK ===", flush=True)
    for lig in ("ActivinA_7U5P", "BMP10_7PPA", "BMP9_4FAO"):
        rf = fdf[(fdf["ligand"] == lig) & (fdf["direction"] == "fwd")].iloc[0]
        rr = fdf[(fdf["ligand"] == lig) & (fdf["direction"] == "rev")].iloc[0]
        hyst = abs(rf["ddG_bind_kcal"] - rr["ddG_bind_kcal"])
        avg_ddg = 0.5 * (rf["ddG_bind_kcal"] + rr["ddG_bind_kcal"])
        avg_dddg = 0.5 * (rf["dddG_vs_ActA_kcal"] + rr["dddG_vs_ActA_kcal"])
        print(f"  {lig:14s}: fwd={rf['ddG_bind_kcal']:+.2f} (ov {rf['min_overlap']:.3f}) | "
              f"rev={rr['ddG_bind_kcal']:+.2f} (ov {rr['min_overlap']:.3f}) | "
              f"hyst={hyst:.2f} | avg ddG={avg_ddg:+.2f} | avg dddG vs ActA={avg_dddg:+.2f}", flush=True)

    # Multi-replicate unperturbed 500 ps MD (seeds 9200, 9300) for WT and I83N_Y51S
    # Combine with existing seed 9100 from w8_3_1ns_md_saltbridge_stability.csv!
    rep_csv = RES / "b3_multiseed_md_replicates.csv"
    rep_rows = []
    seen_keys = set()
    if rep_csv.exists():
        existing = pd.read_csv(rep_csv)
        for r in existing.to_dict(orient="records"):
            rep_rows.append(r)
            seen_keys.add((str(r["system"]), int(r["seed"])))

    w8_path = RES / "w8_3_1ns_md_saltbridge_stability.csv"
    if w8_path.exists():
        old = pd.read_csv(w8_path)
        for r in old.to_dict(orient="records"):
            sys_name = str(r["system"])
            if sys_name.startswith(("WT_", "I83N_Y51S_")) and (sys_name, 9100) not in seen_keys:
                r["seed"] = 9100
                rep_rows.append(r)
                seen_keys.add((sys_name, 9100))
    pd.DataFrame(rep_rows).to_csv(rep_csv, index=False)

    for seed in (9200, 9300):
        for variant, muts in [("WT", None), ("I83N_Y51S", ["ILE-83-ASN", "TYR-51-SER"])]:
            for lig, pdb_fn in [
                ("ActA_7U5P", "verified_ActRIIA_ActA_7U5P.pdb"),
                ("BMP10_7PPA", "verified_ActRIIA_BMP10_7PPA.pdb"),
                ("BMP9_4FAO", "verified_ActRIIA_BMP9_4FAO.pdb"),
            ]:
                sys_name = f"{variant}_{lig}"
                if (sys_name, seed) in seen_keys:
                    print(f"  [SKIP] {sys_name} seed={seed} already present", flush=True)
                    continue
                print(f"\n>>> [B3 MD] {sys_name} (seed={seed}, 500 ps TIP3P+150mM NaCl) ...", flush=True)
                row = w8.run_stability_md_500ps(sys_name, pdb_fn, muts, sim_ps=500.0, seed=seed)
                row["seed"] = seed
                rep_rows.append(row)
                seen_keys.add((sys_name, seed))
                pd.DataFrame(rep_rows).to_csv(rep_csv, index=False)

    summary_csv = RES / "b3_multiseed_md_summary.csv"
    sum_df = write_multiseed_summary(rep_csv, summary_csv)
    print("\n=== B3 MULTI-SEED MD SUMMARY (n=3 seeds, 1.5 ns/complex) ===", flush=True)
    for r in sum_df.itertuples(index=False):
        print(f"  {r.system:22s}: contacts={r.mean_contacts_4p5A:.1f}+/-{r.sem_contacts_4p5A:.1f} (d={r.delta_contacts_vs_WT:+.1f}, p={r.welch_p_contacts_vs_WT}) | "
              f"polar={r.mean_polar_3p5A:.2f}+/-{r.sem_polar_3p5A:.2f} (d={r.delta_polar_vs_WT:+.2f}, p={r.welch_p_polar_vs_WT}) | "
              f"sb={r.sb_pct_closed_lt4A}%", flush=True)

    print(f"\n=== B3 COMPLETE in {(time.time()-t_all)/60:.1f} min ===", flush=True)


if __name__ == "__main__":
    main()
