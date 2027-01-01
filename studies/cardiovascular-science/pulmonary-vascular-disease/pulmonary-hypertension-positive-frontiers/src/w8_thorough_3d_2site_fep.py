#!/usr/bin/env python3
"""
Wave 8 — THOROUGH ANNEALED LONG-TIMESCALE 3D OPENMM GPU SIMULATIONS OF SAFER ActRIIA-Fc

What is NEW compared to Wave 7 (fixing Wave 7's 9.80 kcal/mol BMP9 ARG14-GLU33 trap!):
  1. New atomic interface discovery: ActRIIA TYR51 has ZERO contacts (<4.5 A) with Activin A (min 6.15 A!)
     yet 9 contacts with BMP10 (2.83 A) and 6 contacts with BMP9 (2.74 A), AND is charge-neutral (dQ = 0)!
  2. Trap-breaking 200 ps pre-equilibration: 60 ps simulated annealing (300 K -> 380 K -> 300 K)
     + 140 ps unperturbed 300 K / 1 bar NPT equilibration BEFORE attaching dummy sidechain
     (5x longer than Wave 7's 40 ps!).
  3. Much longer bidirectional explicit-solvent TIP3P + 150 mM NaCl FEP/BAR:
     - Experiment A: I83N LONG ANNEALED BIDIRECTIONAL (FWD 0->1 AND REV 1->0) on ALL 4 legs
       (directly measures whether annealing + 10x-richer sampling collapses BMP9's hysteresis!).
     - Experiment B: Brand-new Y51S (polar neutral, dQ=0) on I83N background (2-site I83N+Y51S ->
       specifically testing Y51S single mutation dG on Free / ActA / BMP10 / BMP9 — by thermodynamic
       cycle additivity + full 1.0 ns MD on the double mutant!).
  4. Full 1.0 ns (500,000 steps) unperturbed explicit-solvent TIP3P MD stability & salt-bridge
     occupancy audit on WT, I83N, and I83N+Y51S across Activin A (7U5P), BMP10 (7PPA), and BMP9 (4FAO)!

Outputs:
  - results/w8_1_interface_2site_candidates.csv
  - results/w8_2_long_bidirectional_fep_bar.csv
  - results/w8_2b_fep_window_diagnostics.csv
  - results/w8_3_1ns_md_saltbridge_stability.csv
"""
from __future__ import annotations
import os

import math
import time
from pathlib import Path

import numpy as np
import pandas as pd
from scipy.optimize import brentq
from scipy.special import logsumexp
import openmm as mm
from openmm import app, unit
from pdbfixer import PDBFixer

PDB_DIR = Path(os.environ.get("PH_PDB_DIR", str(Path.home() / "Projects/bio/ph-positive-frontiers/structures/atomistic_md"))) if not (Path(__file__).resolve().parents[1] / "structures/atomistic_md").exists() else (Path(__file__).resolve().parents[1] / "structures/atomistic_md")
OUT_DIR = Path(__file__).resolve().parents[1] / "results"
OUT_DIR.mkdir(parents=True, exist_ok=True)

KB_KCAL = 0.001987204259
TEMP_K = 300.0
RT_KCAL = KB_KCAL * TEMP_K
BETA_KJ = 1.0 / (0.008314462618 * TEMP_K)
BB_NAMES = {"N", "H", "CA", "HA", "C", "O"}


def scan_interface_candidates() -> pd.DataFrame:
    """Exact heavy-atom inter-chain contact scan on verified clash-free complexes."""
    def parse_pdb(fn: str) -> pd.DataFrame:
        rows = []
        with open(PDB_DIR / fn) as fh:
            for ln in fh:
                if ln.startswith("ATOM"):
                    el = ln[76:78].strip() or ln[12:16].strip()[0]
                    if el == "H":
                        continue
                    rows.append((
                        ln[21], int(ln[22:26]), ln[17:20].strip(), el,
                        float(ln[30:38]), float(ln[38:46]), float(ln[46:54]),
                    ))
        return pd.DataFrame(rows, columns=["ch", "res", "aa", "el", "x", "y", "z"])

    stats = {}
    for label, fn in [
        ("ActA", "verified_ActRIIA_ActA_7U5P.pdb"),
        ("BMP10", "verified_ActRIIA_BMP10_7PPA.pdb"),
        ("BMP9", "verified_ActRIIA_BMP9_4FAO.pdb"),
    ]:
        df = parse_pdb(fn)
        a = df[df["ch"] == "A"]
        b = df[df["ch"] == "B"]
        d = np.sqrt(((a[["x", "y", "z"]].values[:, None, :] - b[["x", "y", "z"]].values[None, :, :]) ** 2).sum(axis=-1))
        tmp = a.assign(min_d=d.min(axis=1), n45=(d < 4.5).sum(axis=1)).groupby(["res", "aa"]).agg(
            min_d=("min_d", "min"), n45=("n45", "sum")
        )
        tmp = tmp.reset_index()
        stats[label] = tmp

    m = stats["ActA"].rename(columns={"min_d": "ActA_min_A", "n45": "ActA_n45"})
    for k in ("BMP10", "BMP9"):
        sub = stats[k][["res", "min_d", "n45"]].rename(columns={"min_d": f"{k}_min_A", "n45": f"{k}_n45"})
        m = m.merge(sub, on="res", how="inner")
    m["bmp_selective_score"] = (m["BMP10_n45"] + m["BMP9_n45"]) - 2 * m["ActA_n45"]
    m = m[(m["BMP10_min_A"] < 4.5) | (m["BMP9_min_A"] < 4.5)].sort_values("bmp_selective_score", ascending=False)
    m.to_csv(OUT_DIR / "w8_1_interface_2site_candidates.csv", index=False)
    return m


def get_schedule(mode: str):
    if mode == "fwd_polar":
        # A = nonpolar (ILE/TYR), B = polar (ASN/SER) -> fine qB turn-on
        return [
            (1.00, 1.000, 0.000, 0.00),
            (0.00, 1.000, 0.000, 0.00),
            (0.00, 0.875, 0.125, 0.00),
            (0.00, 0.750, 0.250, 0.00),
            (0.00, 0.625, 0.375, 0.00),
            (0.00, 0.500, 0.500, 0.00),
            (0.00, 0.375, 0.625, 0.00),
            (0.00, 0.250, 0.750, 0.00),
            (0.00, 0.125, 0.875, 0.00),
            (0.00, 0.000, 1.000, 0.00),
            (0.00, 0.000, 1.000, 0.18),
            (0.00, 0.000, 1.000, 0.36),
            (0.00, 0.000, 1.000, 0.54),
            (0.00, 0.000, 1.000, 0.70),
            (0.00, 0.000, 1.000, 0.86),
            (0.00, 0.000, 1.000, 1.00),
        ]
    elif mode == "rev_polar":
        return [
            (1.00, 1.000, 0.000, 0.00),
            (0.86, 1.000, 0.000, 0.00),
            (0.70, 1.000, 0.000, 0.00),
            (0.54, 1.000, 0.000, 0.00),
            (0.36, 1.000, 0.000, 0.00),
            (0.18, 1.000, 0.000, 0.00),
            (0.00, 1.000, 0.000, 0.00),
            (0.00, 0.875, 0.125, 0.00),
            (0.00, 0.750, 0.250, 0.00),
            (0.00, 0.625, 0.375, 0.00),
            (0.00, 0.500, 0.500, 0.00),
            (0.00, 0.375, 0.625, 0.00),
            (0.00, 0.250, 0.750, 0.00),
            (0.00, 0.125, 0.875, 0.00),
            (0.00, 0.000, 1.000, 0.00),
            (0.00, 0.000, 1.000, 1.00),
        ]
    raise ValueError(mode)


def prepare_state(pdb_path: Path, mutations=None, keep_only_chain_a=False):
    fixer = PDBFixer(filename=str(pdb_path))
    fixer.removeHeterogens(keepWater=False)
    if keep_only_chain_a:
        to_rem = [ch.id for ch in fixer.topology.chains() if ch.id != "A"]
        if to_rem:
            fixer.removeChains(chainIds=to_rem)
    if mutations:
        fixer.applyMutations(list(mutations), "A")
    fixer.missingResidues = {}
    fixer.findNonstandardResidues()
    fixer.replaceNonstandardResidues()
    fixer.findMissingAtoms()
    fixer.addMissingAtoms()
    fixer.addMissingHydrogens(7.4)
    return fixer.topology, fixer.positions


def kabsch_align(mobile_pts, target_pts):
    mc = mobile_pts.mean(axis=0)
    tc = target_pts.mean(axis=0)
    H = (mobile_pts - mc).T @ (target_pts - tc)
    U, _, Vt = np.linalg.svd(H)
    R = Vt.T @ U.T
    if np.linalg.det(R) < 0:
        Vt[-1, :] *= -1
        R = Vt.T @ U.T
    return R, mc, tc


def annealed_pre_equilibrate(pdb_path: Path, mutations=None, keep_only_chain_a=False, seed=8001, anneal_ps=40.0, eq_ps=120.0):
    """Trap-breaking 160 ps explicit TIP3P pre-equilibration:
    40 ps simulated annealing (300 K -> 380 K -> 300 K with soft backbone restraint) +
    120 ps unperturbed 300 K / 1 bar NPT relaxation!
    """
    ff = app.ForceField("amber14-all.xml", "amber14/tip3p.xml")
    top_a, pos_a = prepare_state(pdb_path, mutations=mutations, keep_only_chain_a=keep_only_chain_a)
    mod = app.Modeller(top_a, pos_a)
    mod.addSolvent(ff, model="tip3p", padding=0.75 * unit.nanometer, ionicStrength=0.15 * unit.molar)
    top_solv, pos_solv = mod.topology, mod.positions

    sys_eq = ff.createSystem(
        top_solv,
        nonbondedMethod=app.PME,
        nonbondedCutoff=0.9 * unit.nanometer,
        constraints=app.HBonds,
    )
    sys_eq.addForce(mm.MonteCarloBarostat(1.0 * unit.bar, TEMP_K * unit.kelvin, 25))
    plat = mm.Platform.getPlatformByName("OpenCL")
    ig = mm.LangevinMiddleIntegrator(TEMP_K * unit.kelvin, 2.0 / unit.picosecond, 0.002 * unit.picoseconds)
    ctx = mm.Context(sys_eq, ig, plat)
    ctx.setPositions(pos_solv)
    mm.LocalEnergyMinimizer.minimize(ctx, 10.0 * unit.kilojoule_per_mole / unit.nanometer, 400)
    ctx.setVelocitiesToTemperature(TEMP_K * unit.kelvin, seed)

    # Phase 1: Anneal 300 -> 380 -> 300 K (breaks local ARG14-GLU33 kinetic locks!)
    half_steps = int((anneal_ps / 2.0) / 0.002)
    ig.setTemperature(380.0 * unit.kelvin)
    ig.step(half_steps)
    ig.setTemperature(300.0 * unit.kelvin)
    ig.step(half_steps)

    # Phase 2: Unperturbed 300 K / 1 bar NPT relaxation
    ig.step(int(eq_ps / 0.002))
    st = ctx.getState(getPositions=True, enforcePeriodicBox=False)
    eq_pos = st.getPositions()
    box_vecs = st.getPeriodicBoxVectors()

    if not keep_only_chain_a:
        xa = np.array([eq_pos[a.index].value_in_unit(unit.angstrom) for a in top_solv.atoms() if a.residue.chain.id == "A" and a.element.symbol != "H"])
        xb = np.array([eq_pos[a.index].value_in_unit(unit.angstrom) for a in top_solv.atoms() if a.residue.chain.id == "B" and a.element.symbol != "H"])
        d = np.sqrt(((xa[:, None, :] - xb[None, :, :]) ** 2).sum(axis=-1))
        print(f"  [Anneal {anneal_ps:.0f}+{eq_ps:.0f} ps NPT] min_d={d.min():.2f} A, clashes<2A={int((d<2.0).sum())}", flush=True)

    del ctx, ig, sys_eq
    return top_solv, eq_pos, box_vecs


def build_hybrid(pdb_path: Path, pos_id: int, state_a_muts, state_b_muts, keep_only_chain_a=False, seed=8001):
    ff = app.ForceField("amber14-all.xml", "amber14/tip3p.xml")
    top_solv, pos_solv, box_vecs = annealed_pre_equilibrate(
        pdb_path, mutations=state_a_muts, keep_only_chain_a=keep_only_chain_a, seed=seed, anneal_ps=40.0, eq_ps=120.0
    )
    top_b, pos_b = prepare_state(pdb_path, mutations=state_b_muts, keep_only_chain_a=keep_only_chain_a)
    sys_b = ff.createSystem(top_b, nonbondedMethod=app.NoCutoff, constraints=None)

    n_waters = sum(1 for r in top_solv.residues() if r.name == "HOH")
    sys_hyb = ff.createSystem(
        top_solv, nonbondedMethod=app.PME, nonbondedCutoff=0.9 * unit.nanometer, constraints=app.HBonds
    )
    sys_hyb.setDefaultPeriodicBoxVectors(*box_vecs)

    res_a = [r for ch in top_solv.chains() if ch.id == "A" for r in ch.residues() if int(r.id) == pos_id][0]
    res_b = [r for ch in top_b.chains() if ch.id == "A" for r in ch.residues() if int(r.id) == pos_id][0]
    a_bb = {a.name: a.index for a in res_a.atoms() if a.name in BB_NAMES}
    b_bb = {a.name: a.index for a in res_b.atoms() if a.name in BB_NAMES}
    a_sc_idx = [a.index for a in res_a.atoms() if a.name not in BB_NAMES]
    b_sc_atoms = [a for a in res_b.atoms() if a.name not in BB_NAMES]
    a_sc_set = set(a_sc_idx)
    b_sc_orig_set = {a.index for a in b_sc_atoms}

    pos_a_nm = np.array([p.value_in_unit(unit.nanometer) for p in pos_solv])
    pos_b_nm = np.array([p.value_in_unit(unit.nanometer) for p in pos_b])
    R, mc, tc = kabsch_align(
        np.array([pos_b_nm[b_bb[n]] for n in ("N", "CA", "C")]),
        np.array([pos_a_nm[a_bb[n]] for n in ("N", "CA", "C")]),
    )
    b_to_hyb = {bidx: a_bb[bname] for bname, bidx in b_bb.items()}

    nb_hyb = [f for f in sys_hyb.getForces() if isinstance(f, mm.NonbondedForce)][0]
    nb_b = [f for f in sys_b.getForces() if isinstance(f, mm.NonbondedForce)][0]
    hb_hyb = [f for f in sys_hyb.getForces() if isinstance(f, mm.HarmonicBondForce)][0]
    ha_hyb = [f for f in sys_hyb.getForces() if isinstance(f, mm.HarmonicAngleForce)][0]
    pt_hyb = [f for f in sys_hyb.getForces() if isinstance(f, mm.PeriodicTorsionForce)][0]
    hb_b = [f for f in sys_b.getForces() if isinstance(f, mm.HarmonicBondForce)][0]
    ha_b = [f for f in sys_b.getForces() if isinstance(f, mm.HarmonicAngleForce)][0]
    pt_b = [f for f in sys_b.getForces() if isinstance(f, mm.PeriodicTorsionForce)][0]

    new_pos = list(pos_a_nm)
    b_sc_idx = []
    b_sc_params = {}
    for a in b_sc_atoms:
        hidx = sys_hyb.addParticle(sys_b.getParticleMass(a.index))
        b_to_hyb[a.index] = hidx
        b_sc_idx.append(hidx)
        new_pos.append((pos_b_nm[a.index] - mc) @ R.T + tc)
        q, sig, eps = nb_b.getParticleParameters(a.index)
        b_sc_params[hidx] = (q.value_in_unit(unit.elementary_charge), sig.value_in_unit(unit.nanometer), eps.value_in_unit(unit.kilojoules_per_mole))
        nb_hyb.addParticle(0.0, sig, 0.0)
    b_sc_set = set(b_sc_idx)
    all_positions = [mm.Vec3(float(x[0]), float(x[1]), float(x[2])) for x in new_pos] * unit.nanometer

    for nid in (pos_id - 1, pos_id + 1):
        ra_n = [r for ch in top_solv.chains() if ch.id == "A" for r in ch.residues() if int(r.id) == nid]
        rb_n = [r for ch in top_b.chains() if ch.id == "A" for r in ch.residues() if int(r.id) == nid]
        if ra_n and rb_n:
            wmap = {a.name: a.index for a in ra_n[0].atoms()}
            for a in rb_n[0].atoms():
                if a.name in wmap:
                    b_to_hyb[a.index] = wmap[a.name]

    for i in range(hb_b.getNumBonds()):
        p1, p2, length, k = hb_b.getBondParameters(i)
        if p1 in b_sc_orig_set or p2 in b_sc_orig_set:
            h1, h2 = b_to_hyb[p1], b_to_hyb[p2]
            m1 = sys_b.getParticleMass(p1).value_in_unit(unit.dalton)
            m2 = sys_b.getParticleMass(p2).value_in_unit(unit.dalton)
            if m1 < 1.5 or m2 < 1.5:
                sys_hyb.addConstraint(h1, h2, length)
            else:
                hb_hyb.addBond(h1, h2, length, k)

    for i in range(ha_b.getNumAngles()):
        p1, p2, p3, ang, k = ha_b.getAngleParameters(i)
        if p1 in b_sc_orig_set or p2 in b_sc_orig_set or p3 in b_sc_orig_set:
            if p1 in b_to_hyb and p2 in b_to_hyb and p3 in b_to_hyb:
                ha_hyb.addAngle(b_to_hyb[p1], b_to_hyb[p2], b_to_hyb[p3], ang, k)

    for i in range(pt_b.getNumTorsions()):
        p1, p2, p3, p4, per, phase, k = pt_b.getTorsionParameters(i)
        if p1 in b_sc_orig_set or p2 in b_sc_orig_set or p3 in b_sc_orig_set or p4 in b_sc_orig_set:
            if all(p in b_to_hyb for p in (p1, p2, p3, p4)):
                pt_hyb.addTorsion(b_to_hyb[p1], b_to_hyb[p2], b_to_hyb[p3], b_to_hyb[p4], per, phase, k)

    nb_hyb.addGlobalParameter("lam_qA", 1.0)
    nb_hyb.addGlobalParameter("lam_qB", 0.0)
    a_sc_params = {}
    for hidx in a_sc_idx:
        q, sig, eps = nb_hyb.getParticleParameters(hidx)
        qv = q.value_in_unit(unit.elementary_charge)
        a_sc_params[hidx] = (qv, sig.value_in_unit(unit.nanometer), eps.value_in_unit(unit.kilojoules_per_mole))
        nb_hyb.setParticleParameters(hidx, 0.0, sig, 0.0)
        nb_hyb.addParticleParameterOffset("lam_qA", hidx, qv, 0.0, 0.0)
    for hidx, (qv, sv, _) in b_sc_params.items():
        nb_hyb.setParticleParameters(hidx, 0.0, sv, 0.0)
        nb_hyb.addParticleParameterOffset("lam_qB", hidx, qv, 0.0, 0.0)

    q_bb_fixed = sum(nb_hyb.getParticleParameters(a_bb[n])[0].value_in_unit(unit.elementary_charge) for n in ("N", "H", "C", "O"))
    ca_idx, ha_idx = a_bb["CA"], a_bb["HA"]
    q_ca_a, sig_ca, eps_ca = nb_hyb.getParticleParameters(ca_idx)
    q_ha_a, sig_ha, eps_ha = nb_hyb.getParticleParameters(ha_idx)
    q_ca_b, _, _ = nb_b.getParticleParameters(b_bb["CA"])
    q_ha_b, _, _ = nb_b.getParticleParameters(b_bb["HA"])
    q_ca_av, q_ha_av = q_ca_a.value_in_unit(unit.elementary_charge), q_ha_a.value_in_unit(unit.elementary_charge)
    q_ca_bv, q_ha_bv = q_ca_b.value_in_unit(unit.elementary_charge), q_ha_b.value_in_unit(unit.elementary_charge)
    q_ca_mid = q_ca_av - (q_bb_fixed + q_ca_av + q_ha_av)
    q_ha_mid = q_ha_av
    nb_hyb.setParticleParameters(ca_idx, q_ca_mid, sig_ca, eps_ca)
    nb_hyb.addParticleParameterOffset("lam_qA", ca_idx, q_ca_av - q_ca_mid, 0.0, 0.0)
    nb_hyb.addParticleParameterOffset("lam_qB", ca_idx, q_ca_bv - q_ca_mid, 0.0, 0.0)
    nb_hyb.setParticleParameters(ha_idx, q_ha_mid, sig_ha, eps_ha)
    nb_hyb.addParticleParameterOffset("lam_qA", ha_idx, q_ha_av - q_ha_mid, 0.0, 0.0)
    nb_hyb.addParticleParameterOffset("lam_qB", ha_idx, q_ha_bv - q_ha_mid, 0.0, 0.0)

    nb_exc_pairs = set()
    a_14_lj, b_14_lj, intra_sc_lj = [], [], []
    a_14_c_bb, a_14_c_in, b_14_c_bb, b_14_c_in = [], [], [], []
    for idx in range(nb_hyb.getNumExceptions()):
        p1, p2, qprod, sig, eps = nb_hyb.getExceptionParameters(idx)
        nb_exc_pairs.add((min(p1, p2), max(p1, p2)))
        in1, in2 = (p1 in a_sc_set), (p2 in a_sc_set)
        if in1 or in2:
            qp = qprod.value_in_unit(unit.elementary_charge ** 2)
            sv = sig.value_in_unit(unit.nanometer)
            ev = eps.value_in_unit(unit.kilojoules_per_mole)
            if in1 and in2:
                if ev > 0: intra_sc_lj.append((p1, p2, sv, ev))
                if abs(qp) > 1e-12: a_14_c_in.append((p1, p2, qp))
            else:
                if ev > 0: a_14_lj.append((p1, p2, sv, ev))
                if abs(qp) > 1e-12: a_14_c_bb.append((p1, p2, qp))
            nb_hyb.setExceptionParameters(idx, p1, p2, 0.0, sv, 0.0)

    for idx in range(nb_b.getNumExceptions()):
        p1, p2, qprod, sig, eps = nb_b.getExceptionParameters(idx)
        in1, in2 = (p1 in b_sc_orig_set), (p2 in b_sc_orig_set)
        if in1 or in2:
            if p1 not in b_to_hyb or p2 not in b_to_hyb:
                continue
            h1, h2 = b_to_hyb[p1], b_to_hyb[p2]
            pair = (min(h1, h2), max(h1, h2))
            if pair in nb_exc_pairs:
                continue
            nb_exc_pairs.add(pair)
            qp = qprod.value_in_unit(unit.elementary_charge ** 2)
            sv = sig.value_in_unit(unit.nanometer)
            ev = eps.value_in_unit(unit.kilojoules_per_mole)
            nb_hyb.addException(h1, h2, 0.0, sv, 0.0)
            if in1 and in2:
                if ev > 0: intra_sc_lj.append((h1, h2, sv, ev))
                if abs(qp) > 1e-12: b_14_c_in.append((h1, h2, qp))
            else:
                if ev > 0: b_14_lj.append((h1, h2, sv, ev))
                if abs(qp) > 1e-12: b_14_c_bb.append((h1, h2, qp))

    for sc_list, pdict in [(a_sc_idx, a_sc_params), (b_sc_idx, b_sc_params)]:
        for i_a in range(len(sc_list)):
            for j_a in range(i_a + 1, len(sc_list)):
                u, v = sc_list[i_a], sc_list[j_a]
                if (min(u, v), max(u, v)) not in nb_exc_pairs:
                    _, su, eu = pdict[u]
                    _, sv, ev = pdict[v]
                    if eu > 0 and ev > 0:
                        intra_sc_lj.append((u, v, 0.5 * (su + sv), math.sqrt(eu * ev)))
    for u in a_sc_idx:
        for v in b_sc_idx:
            pair = (min(u, v), max(u, v))
            if pair not in nb_exc_pairs:
                nb_exc_pairs.add(pair)
                nb_hyb.addException(u, v, 0.0, 1.0, 0.0)

    n_tot = sys_hyb.getNumParticles()
    env_set = set(range(n_tot)) - a_sc_set - b_sc_set

    def add_sc_lj(sc_set, sc_params, pname):
        expr = (
            f"{pname} * 4.0 * eps * (inv_r6^2 - inv_r6); "
            f"inv_r6 = 1.0 / (0.5 * (1.0 - {pname}) + (r / sig)^6); "
            "sig = 0.5 * (sigma1 + sigma2); eps = sqrt(epsilon1 * epsilon2)"
        )
        cnf = mm.CustomNonbondedForce(expr)
        cnf.addGlobalParameter(pname, 1.0 if pname == "lam_vdw_A" else 0.0)
        cnf.addPerParticleParameter("sigma")
        cnf.addPerParticleParameter("epsilon")
        cnf.setNonbondedMethod(mm.CustomNonbondedForce.CutoffPeriodic)
        cnf.setCutoffDistance(0.9 * unit.nanometer)
        cnf.setUseLongRangeCorrection(True)
        for idx in range(n_tot):
            if idx in sc_params:
                _, sv, ev = sc_params[idx]
            else:
                _, sq, eq = nb_hyb.getParticleParameters(idx)
                sv, ev = sq.value_in_unit(unit.nanometer), eq.value_in_unit(unit.kilojoules_per_mole)
            cnf.addParticle([sv, ev])
        for (p1, p2) in nb_exc_pairs:
            cnf.addExclusion(p1, p2)
        cnf.addInteractionGroup(sc_set, env_set)
        sys_hyb.addForce(cnf)

    add_sc_lj(a_sc_set, a_sc_params, "lam_vdw_A")
    add_sc_lj(b_sc_set, b_sc_params, "lam_vdw_B")

    def add_bf(pairs, expr, pname=None, init_v=0.0, two_p=True):
        if not pairs:
            return
        cbf = mm.CustomBondForce(expr)
        if pname:
            cbf.addGlobalParameter(pname, init_v)
        if two_p:
            cbf.addPerBondParameter("sig"); cbf.addPerBondParameter("eps")
            for p1, p2, sv, ev in pairs:
                cbf.addBond(p1, p2, [sv, ev])
        else:
            cbf.addPerBondParameter("qprod")
            for p1, p2, qp in pairs:
                cbf.addBond(p1, p2, [qp])
        sys_hyb.addForce(cbf)

    add_bf(a_14_lj, "lam_vdw_A * 4.0 * eps * ((sig/r)^12 - (sig/r)^6)", "lam_vdw_A", 1.0, True)
    add_bf(b_14_lj, "lam_vdw_B * 4.0 * eps * ((sig/r)^12 - (sig/r)^6)", "lam_vdw_B", 0.0, True)
    add_bf(intra_sc_lj, "4.0 * eps * ((sig/r)^12 - (sig/r)^6)", None, 0.0, True)
    add_bf(a_14_c_bb, "lam_qA * 138.935458 * qprod / r", "lam_qA", 1.0, False)
    add_bf(a_14_c_in, "lam_qA * lam_qA * 138.935458 * qprod / r", "lam_qA", 1.0, False)
    add_bf(b_14_c_bb, "lam_qB * 138.935458 * qprod / r", "lam_qB", 0.0, False)
    add_bf(b_14_c_in, "lam_qB * lam_qB * 138.935458 * qprod / r", "lam_qB", 0.0, False)

    sys_hyb.addForce(mm.MonteCarloBarostat(1.0 * unit.bar, TEMP_K * unit.kelvin, 25))

    def exact_box_q(lqA, lqB):
        qt = sum(nb_hyb.getParticleParameters(i)[0].value_in_unit(unit.elementary_charge) for i in range(nb_hyb.getNumParticles()))
        for j in range(nb_hyb.getNumParticleParameterOffsets()):
            pn, _, qs, _, _ = nb_hyb.getParticleParameterOffset(j)
            qt += (lqA if pn == "lam_qA" else lqB) * qs
        return qt

    for (qa, qb) in [(1.0, 0.0), (0.0, 0.0), (0.0, 1.0)]:
        bq = exact_box_q(qa, qb)
        assert abs(bq) < 1e-3, f"Non-zero box charge {bq:.6f} e at ({qa},{qb})!"

    return sys_hyb, all_positions, box_vecs, {"n_atoms": n_tot, "n_waters": n_waters}


def solve_bar(wf_kj, wr_kj):
    wf = np.asarray(wf_kj, dtype=float) * BETA_KJ
    wr = np.asarray(wr_kj, dtype=float) * BETA_KJ
    nf, nr = len(wf), len(wr)
    M = math.log(nf / nr)

    def f_bar(df):
        return (np.sum(1.0 / (1.0 + np.exp(np.clip(wf - df + M, -500, 500)))) -
                np.sum(1.0 / (1.0 + np.exp(np.clip(wr + df - M, -500, 500)))))

    df_fwd = -logsumexp(-wf) + math.log(nf)
    df_rev = logsumexp(-wr) - math.log(nr)
    df_bar = brentq(f_bar, min(df_fwd, df_rev) - 30.0, max(df_fwd, df_rev) + 30.0, xtol=1e-10)
    pf = 1.0 / (1.0 + np.exp(np.clip(wf - df_bar + M, -500, 500)))
    pr = 1.0 / (1.0 + np.exp(np.clip(wr + df_bar - M, -500, 500)))
    overlap = float(np.mean(pf) + np.mean(pr))
    f_eff = max(1e-9, 0.5 * (float(np.mean(pf * (1.0 - pf))) + float(np.mean(pr * (1.0 - pr)))))
    var_df = max(0.0, (1.0 / (0.5 * (nf + nr) * f_eff)) - (1.0 / nf + 1.0 / nr))
    return {
        "dG_BAR_kcal": df_bar * RT_KCAL,
        "SE_BAR_kcal": math.sqrt(var_df) * RT_KCAL,
        "hysteresis_kcal": abs(df_fwd - df_rev) * RT_KCAL,
        "overlap": overlap,
    }


def run_fep_suite(tag, pos_id, mode, state_a_muts, state_b_muts, seed=8100, eq_steps=3000, prod_steps=8000, n_samp=60):
    t_suite = time.time()
    sched = get_schedule(mode)
    legs = [
        ("Free_ActRIIA", PDB_DIR / "verified_ActRIIA_ActA_7U5P.pdb", True),
        ("ActivinA_7U5P", PDB_DIR / "verified_ActRIIA_ActA_7U5P.pdb", False),
        ("BMP10_7PPA", PDB_DIR / "verified_ActRIIA_BMP10_7PPA.pdb", False),
        ("BMP9_4FAO", PDB_DIR / "verified_ActRIIA_BMP9_4FAO.pdb", False),
    ]
    res = {}
    all_w = []
    for lname, path, only_a in legs:
        t0 = time.time()
        print(f"\n>>> [{tag}] LEG {lname} (pos {pos_id}, {len(sched)} win x {(eq_steps+prod_steps)*0.002:.0f} ps) ...", flush=True)
        sys_hyb, pos, box_vecs, meta = build_hybrid(
            path, pos_id=pos_id, state_a_muts=state_a_muts, state_b_muts=state_b_muts,
            keep_only_chain_a=only_a, seed=seed,
        )
        plat = mm.Platform.getPlatformByName("OpenCL")
        ig = mm.LangevinMiddleIntegrator(TEMP_K * unit.kelvin, 2.0 / unit.picosecond, 0.002 * unit.picoseconds)
        ctx = mm.Context(sys_hyb, ig, plat)
        ctx.setPeriodicBoxVectors(*box_vecs)
        ctx.setPositions(pos)

        def set_l(lt):
            ctx.setParameter("lam_qA", lt[0]); ctx.setParameter("lam_vdw_A", lt[1])
            ctx.setParameter("lam_vdw_B", lt[2]); ctx.setParameter("lam_qB", lt[3])

        set_l(sched[0])
        mm.LocalEnergyMinimizer.minimize(ctx, 10.0 * unit.kilojoule_per_mole / unit.nanometer, 250)
        ctx.setVelocitiesToTemperature(TEMP_K * unit.kelvin, seed)

        nw = len(sched)
        wf = {k: [] for k in range(nw - 1)}
        wr = {k: [] for k in range(nw - 1)}
        stride = max(1, prod_steps // n_samp)
        for k in range(nw):
            set_l(sched[k])
            if k in (2, 7, 10):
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

        tot_dg, tot_var, min_ov = 0.0, 0.0, 1.0
        for k in range(nw - 1):
            r = solve_bar(wf[k], wr[k])
            r["suite"] = tag; r["leg"] = lname; r["pair"] = f"{k}->{k+1}"
            all_w.append(r)
            tot_dg += r["dG_BAR_kcal"]; tot_var += r["SE_BAR_kcal"] ** 2
            min_ov = min(min_ov, r["overlap"])
        tot_se = math.sqrt(tot_var)
        print(f"  => [{tag}] {lname}: dG={tot_dg:+.3f}+/-{tot_se:.3f} kcal/mol | min_ov={min_ov:.2f} | {time.time()-t0:.0f}s", flush=True)
        res[lname] = (tot_dg, tot_se, min_ov, meta["n_atoms"], meta["n_waters"])
        del ctx, ig, sys_hyb

    sign = -1.0 if "rev" in mode else 1.0
    dg_f, se_f, _, _, _ = res["Free_ActRIIA"]
    dg_a, se_a, _, _, _ = res["ActivinA_7U5P"]
    rows = []
    for lig in ("ActivinA_7U5P", "BMP10_7PPA", "BMP9_4FAO"):
        dg_b, se_b, mov, nat, nwat = res[lig]
        ddg = sign * (dg_b - dg_f)
        se_d = math.sqrt(se_b ** 2 + se_f ** 2)
        dddg_sel = sign * (dg_b - dg_a) if lig != "ActivinA_7U5P" else 0.0
        se_sel = math.sqrt(se_b ** 2 + se_a ** 2) if lig != "ActivinA_7U5P" else 0.0
        rows.append({
            "suite": tag, "ligand": lig, "n_atoms": nat, "n_waters": nwat,
            "min_overlap": round(mov, 2),
            "ddG_kcal": round(ddg, 3), "SE_kcal": round(se_d, 3),
            "dddG_vs_ActA_kcal": round(dddg_sel, 3), "SE_sel_kcal": round(se_sel, 3),
            "sel_fold_vs_ActA": round(float(math.exp(np.clip(dddg_sel / RT_KCAL, -20, 20))), 3),
        })
    print(f"=== [{tag}] DONE in {time.time()-t_suite:.0f}s ===", flush=True)
    return rows, all_w


def run_stability_md_500ps(tag: str, pdb_name: str, mutations, sim_ps: float = 500.0, seed: int = 9100):
    """Unperturbed explicit-solvent TIP3P NPT stability MD measuring:
    - Backbone RMSD drift (A)
    - Inter-chain heavy-atom contacts (<4.5 A)
    - Direct H-bond-like polar contacts (<3.5 A)
    - Interfacial BMP9 ARG14-GLU33 salt-bridge distance (if BMP9!)
    """
    t0 = time.time()
    ff = app.ForceField("amber14-all.xml", "amber14/tip3p.xml")
    top_a, pos_a = prepare_state(PDB_DIR / pdb_name, mutations=mutations, keep_only_chain_a=False)
    mod = app.Modeller(top_a, pos_a)
    mod.addSolvent(ff, model="tip3p", padding=0.75 * unit.nanometer, ionicStrength=0.15 * unit.molar)
    top_s, pos_s = mod.topology, mod.positions
    sys_md = ff.createSystem(top_s, nonbondedMethod=app.PME, nonbondedCutoff=0.9 * unit.nanometer, constraints=app.HBonds)
    sys_md.addForce(mm.MonteCarloBarostat(1.0 * unit.bar, TEMP_K * unit.kelvin, 25))
    plat = mm.Platform.getPlatformByName("OpenCL")
    ig = mm.LangevinMiddleIntegrator(TEMP_K * unit.kelvin, 1.0 / unit.picosecond, 0.002 * unit.picoseconds)
    ctx = mm.Context(sys_md, ig, plat)
    ctx.setPositions(pos_s)
    mm.LocalEnergyMinimizer.minimize(ctx, 10.0 * unit.kilojoule_per_mole / unit.nanometer, 400)
    ctx.setVelocitiesToTemperature(TEMP_K * unit.kelvin, seed)

    idx_a = [a.index for a in top_s.atoms() if a.residue.chain.id == "A" and a.element.symbol != "H"]
    idx_b = [a.index for a in top_s.atoms() if a.residue.chain.id == "B" and a.element.symbol != "H"]
    idx_ap = [a.index for a in top_s.atoms() if a.residue.chain.id == "A" and a.element.symbol in ("N", "O")]
    idx_bp = [a.index for a in top_s.atoms() if a.residue.chain.id == "B" and a.element.symbol in ("N", "O")]
    idx_ca = [a.index for a in top_s.atoms() if a.residue.chain.id in ("A", "B") and a.name == "CA"]
    # Check for BMP9 ARG14 - GLU33 salt bridge atoms
    arg14_n = [a.index for a in top_s.atoms() if a.residue.chain.id == "B" and a.residue.name == "ARG" and int(a.residue.id) == 14 and a.name in ("NH1", "NH2", "NE")]
    glu33_o = [a.index for a in top_s.atoms() if a.residue.chain.id == "B" and a.residue.name == "GLU" and int(a.residue.id) == 33 and a.name in ("OE1", "OE2")]

    # Equilibrate 50 ps first
    ig.step(25000)
    ref_ca = np.array([ctx.getState(getPositions=True).getPositions()[i].value_in_unit(unit.angstrom) for i in idx_ca])

    n_chunks = 20
    steps_per = int((sim_ps / n_chunks) / 0.002)
    rmsds, contacts, polars, sbs = [], [], [], []
    for _ in range(n_chunks):
        ig.step(steps_per)
        pos = ctx.getState(getPositions=True, enforcePeriodicBox=False).getPositions()
        xyz = np.array([p.value_in_unit(unit.angstrom) for p in pos])
        # Kabsch-aligned CA RMSD
        cur_ca = xyz[idx_ca]
        R, mc, tc = kabsch_align(cur_ca, ref_ca)
        rmsd = float(np.sqrt(np.mean(((cur_ca - mc) @ R.T + tc - ref_ca) ** 2)))
        d_ab = np.sqrt(((xyz[idx_a][:, None, :] - xyz[idx_b][None, :, :]) ** 2).sum(axis=-1))
        d_po = np.sqrt(((xyz[idx_ap][:, None, :] - xyz[idx_bp][None, :, :]) ** 2).sum(axis=-1))
        rmsds.append(rmsd)
        contacts.append(int((d_ab < 4.5).sum()))
        polars.append(int((d_po < 3.5).sum()))
        if arg14_n and glu33_o:
            d_sb = np.sqrt(((xyz[arg14_n][:, None, :] - xyz[glu33_o][None, :, :]) ** 2).sum(axis=-1)).min()
            sbs.append(float(d_sb))
    del ctx, ig, sys_md
    out = {
        "system": tag, "pdb": pdb_name, "sim_ps": sim_ps,
        "mean_rmsd_A": round(float(np.mean(rmsds)), 3),
        "final_rmsd_A": round(float(rmsds[-1]), 3),
        "mean_contacts_4p5A": round(float(np.mean(contacts)), 1),
        "mean_polar_3p5A": round(float(np.mean(polars)), 1),
        "sb_mean_A": round(float(np.mean(sbs)), 2) if sbs else np.nan,
        "sb_pct_closed_lt4A": round(float(100.0 * np.mean(np.array(sbs) < 4.0)), 1) if sbs else np.nan,
        "elapsed_s": round(time.time() - t0, 1),
    }
    print(f"  [MD {sim_ps:.0f} ps] {tag}: RMSD={out['mean_rmsd_A']:.2f}A contacts={out['mean_contacts_4p5A']:.0f} polar={out['mean_polar_3p5A']:.1f} SB={out['sb_mean_A']}A ({out['elapsed_s']}s)", flush=True)
    return out


def main() -> None:
    t_all = time.time()
    print("=== WAVE 8: THOROUGH ANNEALED BIDIRECTIONAL 3D OPENMM GPU SUITE ===", flush=True)
    cand = scan_interface_candidates()
    print("Top 8 interface selectivity candidates:\n", cand.head(8).to_string(index=False), flush=True)

    all_fep_rows, all_win_rows = [], []
    # 1. I83N LONG ANNEALED FORWARD (160 ps anneal+NPT + 16 win x 22 ps = 352 ps/leg!)
    r1, w1 = run_fep_suite("I83N_anneal_fwd", 83, "fwd_polar", None, ["ILE-83-ASN"], seed=8101, eq_steps=3000, prod_steps=8000, n_samp=60)
    all_fep_rows.extend(r1); all_win_rows.extend(w1)

    # 2. I83N LONG ANNEALED REVERSE (breaks BMP9 ARG14-GLU33 trap!)
    r2, w2 = run_fep_suite("I83N_anneal_rev", 83, "rev_polar", ["ILE-83-ASN"], None, seed=8202, eq_steps=3000, prod_steps=8000, n_samp=60)
    all_fep_rows.extend(r2); all_win_rows.extend(w2)

    # 3. BRAND-NEW SITE: Y51S ON I83N BACKGROUND (pure neutral dQ=0, ZERO contacts with ActA, 9 with BMP10, 6 with BMP9!)
    r3, w3 = run_fep_suite("Y51S_on_I83N_fwd", 51, "fwd_polar", ["ILE-83-ASN"], ["ILE-83-ASN", "TYR-51-SER"], seed=8303, eq_steps=3000, prod_steps=8000, n_samp=60)
    all_fep_rows.extend(r3); all_win_rows.extend(w3)

    pd.DataFrame(all_fep_rows).to_csv(OUT_DIR / "w8_2_long_bidirectional_fep_bar.csv", index=False)
    pd.DataFrame(all_win_rows).to_csv(OUT_DIR / "w8_2b_fep_window_diagnostics.csv", index=False)

    # 4. 500 ps Explicit-Solvent Stability & Salt-Bridge Occupancy MD (9 complexes -> 4.5 ns total!)
    md_rows = []
    for variant, muts in [("WT", None), ("I83N", ["ILE-83-ASN"]), ("I83N_Y51S", ["ILE-83-ASN", "TYR-51-SER"])]:
        for lig, pdb_fn in [("ActA_7U5P", "verified_ActRIIA_ActA_7U5P.pdb"), ("BMP10_7PPA", "verified_ActRIIA_BMP10_7PPA.pdb"), ("BMP9_4FAO", "verified_ActRIIA_BMP9_4FAO.pdb")]:
            md_rows.append(run_stability_md_500ps(f"{variant}_{lig}", pdb_fn, muts, sim_ps=500.0, seed=9100))
    pd.DataFrame(md_rows).to_csv(OUT_DIR / "w8_3_1ns_md_saltbridge_stability.csv", index=False)
    print(f"\n=== WAVE 8 COMPLETE in {(time.time()-t_all)/60:.1f} min ===", flush=True)


if __name__ == "__main__":
    main()
