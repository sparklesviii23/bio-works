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


def main():
    t_all = time.time()
    print("=== B3: CONVERGED 21-WINDOW BIDIRECTIONAL Y51S FEP/BAR + MULTI-SEED MD ===", flush=True)

    fep_rows, win_rows = [], []
    # Forward: I83N + Y51 -> I83N + S51
    r_fwd, w_fwd = run_suite_21("Y51S_21w_fwd", +1.0, ["ILE-83-ASN"], ["ILE-83-ASN", "TYR-51-SER"], seed=8401)
    fep_rows.extend(r_fwd); win_rows.extend(w_fwd)
    pd.DataFrame(fep_rows).to_csv(RES / "b3_converged_y51s_fep_bar.csv", index=False)
    pd.DataFrame(win_rows).to_csv(RES / "b3_converged_y51s_window_diagnostics.csv", index=False)

    # Reverse: I83N + S51 -> I83N + Y51
    r_rev, w_rev = run_suite_21("Y51S_21w_rev", -1.0, ["ILE-83-ASN", "TYR-51-SER"], ["ILE-83-ASN"], seed=8502)
    fep_rows.extend(r_rev); win_rows.extend(w_rev)
    pd.DataFrame(fep_rows).to_csv(RES / "b3_converged_y51s_fep_bar.csv", index=False)
    pd.DataFrame(win_rows).to_csv(RES / "b3_converged_y51s_window_diagnostics.csv", index=False)

    # Print hysteresis check
    fdf = pd.DataFrame(fep_rows)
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
    rep_rows = []
    w8_path = RES / "w8_3_1ns_md_saltbridge_stability.csv"
    if w8_path.exists():
        old = pd.read_csv(w8_path)
        for r in old.to_dict(orient="records"):
            if str(r["complex"]).startswith(("WT_", "I83N_Y51S_")):
                r["seed"] = 9100
                rep_rows.append(r)

    for seed in (9200, 9300):
        for variant, muts in [("WT", None), ("I83N_Y51S", ["ILE-83-ASN", "TYR-51-SER"])]:
            for lig, pdb_fn in [
                ("ActA_7U5P", "verified_ActRIIA_ActA_7U5P.pdb"),
                ("BMP10_7PPA", "verified_ActRIIA_BMP10_7PPA.pdb"),
                ("BMP9_4FAO", "verified_ActRIIA_BMP9_4FAO.pdb"),
            ]:
                row = w8.run_stability_md_500ps(f"{variant}_{lig}", pdb_fn, muts, sim_ps=500.0, seed=seed)
                row["seed"] = seed
                rep_rows.append(row)
                pd.DataFrame(rep_rows).to_csv(RES / "b3_multiseed_md_replicates.csv", index=False)

    print(f"\n=== B3 COMPLETE in {(time.time()-t_all)/60:.1f} min ===", flush=True)


if __name__ == "__main__":
    main()
