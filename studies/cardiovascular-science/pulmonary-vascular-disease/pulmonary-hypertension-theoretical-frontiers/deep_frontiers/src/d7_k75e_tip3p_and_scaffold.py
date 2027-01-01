#!/usr/bin/env python3
"""
D7 — Escaping the ActRIIA Wall for BMP9:
  Part A: Real 3D Alternative Scaffold Epitope Proof using 2B0U.pdb (Activin A : Follistatin)
          vs verified_ActRIIA_ActA_7U5P.pdb (ActRIIA : Activin A), BMP10 (7PPA), and BMP9 (4FAO).
          Splits Activin A residues into:
            1. ActRIIA-contacting (Type-II knuckle epitope — shared with ActRIIA/sotatercept)
            2. Follistatin-ONLY (Type-I wrist / N-terminal epitope — NEVER touched by ActRIIA!)
          Computes exact global sequence alignment identity of Activin A vs BMP10 & BMP9 at each epitope!
  Part B: Unperturbed Explicit-Solvent TIP3P + 150 mM NaCl OpenMM GPU MD (250 ps prod after 30 ps eq)
          on our charged bonus lead I83N + Y51S + K75E (dQ = -2) across ActA, BMP10, and BMP9!
          Directly compares against Wave 8's WT / I83N / I83N+Y51S baselines.
Outputs:
  - results/d7_scaffold_epitope_comparison.csv
  - results/d7_k75e_explicit_tip3p_md.csv
"""
from __future__ import annotations
import os

import time
from pathlib import Path
import numpy as np
import pandas as pd
import openmm as mm
from openmm import app, unit
from pdbfixer import PDBFixer

PDB_DIR = Path(os.environ.get("PH_PDB_DIR", str(Path.home() / "Projects/bio/ph-positive-frontiers/structures/atomistic_md")))
OUT = Path(__file__).resolve().parents[1]
FS_PDB = OUT / "structures" / "2B0U.pdb"
RES = OUT / "results"
RES.mkdir(parents=True, exist_ok=True)

PLAT = mm.Platform.getPlatformByName("OpenCL")
TEMP_K = 300.0

AA3_TO_1 = {
    "ALA": "A", "ARG": "R", "ASN": "N", "ASP": "D", "CYS": "C",
    "GLN": "Q", "GLU": "E", "GLY": "G", "HIS": "H", "ILE": "I",
    "LEU": "L", "LYS": "K", "MET": "M", "PHE": "F", "PRO": "P",
    "SER": "S", "THR": "T", "TRP": "W", "TYR": "Y", "VAL": "V",
}


def parse_heavy_and_seq(pdb_path: Path):
    rows = []
    seq_map = {}
    with open(pdb_path) as fh:
        for ln in fh:
            if ln.startswith("ATOM"):
                el = ln[76:78].strip() or ln[12:16].strip()[0]
                if el == "H":
                    continue
                ch = ln[21]
                rid = int(ln[22:26])
                aa = ln[17:20].strip()
                rows.append((ch, rid, aa, float(ln[30:38]), float(ln[38:46]), float(ln[46:54])))
                seq_map.setdefault(ch, {})[rid] = AA3_TO_1.get(aa, "X")
    df = pd.DataFrame(rows, columns=["ch", "res", "aa", "x", "y", "z"])
    return df, seq_map


def nw_align_map(seq1: str, seq2: str, match=2, mismatch=-1, gap=-2):
    """Exact Needleman-Wunsch global alignment returning dict: idx_in_seq1 -> char_in_seq2."""
    n, m = len(seq1), len(seq2)
    dp = np.zeros((n + 1, m + 1), dtype=int)
    bt = np.zeros((n + 1, m + 1), dtype=int)  # 0=diag, 1=up, 2=left
    for i in range(1, n + 1):
        dp[i, 0] = i * gap; bt[i, 0] = 1
    for j in range(1, m + 1):
        dp[0, j] = j * gap; bt[0, j] = 2
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            s = match if seq1[i - 1] == seq2[j - 1] else mismatch
            d0 = dp[i - 1, j - 1] + s
            d1 = dp[i - 1, j] + gap
            d2 = dp[i, j - 1] + gap
            if d0 >= d1 and d0 >= d2:
                dp[i, j] = d0; bt[i, j] = 0
            elif d1 >= d2:
                dp[i, j] = d1; bt[i, j] = 1
            else:
                dp[i, j] = d2; bt[i, j] = 2
    i, j = n, m
    mapping = {}
    while i > 0 or j > 0:
        if i > 0 and j > 0 and bt[i, j] == 0:
            mapping[i - 1] = seq2[j - 1]
            i -= 1; j -= 1
        elif i > 0 and (j == 0 or bt[i, j] == 1):
            mapping[i - 1] = "-"
            i -= 1
        else:
            j -= 1
    return mapping


def part_a_scaffold_epitope():
    print("=== D7 PART A: 3D SCAFFOLD EPITOPE COMPARISON (ActRIIA 7U5P vs Follistatin 2B0U) ===", flush=True)
    # 1. ActRIIA (chain A) contacting Activin A (chain B) in 7U5P
    df7, s7 = parse_heavy_and_seq(PDB_DIR / "verified_ActRIIA_ActA_7U5P.pdb")
    a7 = df7[df7["ch"] == "A"]
    b7 = df7[df7["ch"] == "B"]
    d7 = np.sqrt(((b7[["x", "y", "z"]].values[:, None, :] - a7[["x", "y", "z"]].values[None, :, :]) ** 2).sum(axis=-1))
    actA_rids_7 = sorted(s7["B"].keys())
    actA_seq_7 = "".join(s7["B"][r] for r in actA_rids_7)
    actRIIA_hit_rids = set(b7.assign(md=d7.min(axis=1)).groupby("res")["md"].min().loc[lambda x: x < 4.5].index.tolist())
    # Index in actA_seq_7
    actRIIA_hit_idx = {i for i, r in enumerate(actA_rids_7) if r in actRIIA_hit_rids}

    # 2. Follistatin (chains C, D) contacting Activin A (chain A) in 2B0U
    df2, s2 = parse_heavy_and_seq(FS_PDB)
    aa_fs = df2[df2["ch"] == "A"]
    fs_cd = df2[df2["ch"].isin(["C", "D"])]
    d2 = np.sqrt(((aa_fs[["x", "y", "z"]].values[:, None, :] - fs_cd[["x", "y", "z"]].values[None, :, :]) ** 2).sum(axis=-1))
    actA_rids_2 = sorted(s2["A"].keys())
    actA_seq_2 = "".join(s2["A"][r] for r in actA_rids_2)
    fs_hit_rids = set(aa_fs.assign(md=d2.min(axis=1)).groupby("res")["md"].min().loc[lambda x: x < 4.5].index.tolist())

    # Align 7U5P Activin A onto 2B0U Activin A (nearly 100% identical human INHBA!)
    map_7_to_2 = nw_align_map(actA_seq_2, actA_seq_7)
    # Build inverse idx map from 2B0U idx -> 7U5P idx via simple alignment
    actA_2_on_7 = set()
    # Map each 2B0U residue position that contacts Follistatin
    n2, n7 = len(actA_seq_2), len(actA_seq_7)
    # Find offset between 2B0U and 7U5P using best exact k-mer seed (len 12)
    off = 0
    for kpos in range(0, min(n2, 40)):
        mer = actA_seq_2[kpos:kpos + 12]
        f = actA_seq_7.find(mer)
        if f != -1:
            off = f - kpos
            break
    fs_hit_idx_in7 = {i + off for i, r in enumerate(actA_rids_2) if r in fs_hit_rids and 0 <= i + off < n7}
    fs_only_idx_in7 = fs_hit_idx_in7 - actRIIA_hit_idx
    shared_idx_in7 = fs_hit_idx_in7 & actRIIA_hit_idx

    # 3. Load BMP10 (7PPA chain B) & BMP9 (4FAO chain B) sequences and align to Activin A (7U5P)
    _, s_b10 = parse_heavy_and_seq(PDB_DIR / "verified_ActRIIA_BMP10_7PPA.pdb")
    _, s_b9 = parse_heavy_and_seq(PDB_DIR / "verified_ActRIIA_BMP9_4FAO.pdb")
    seq_b10 = "".join(s_b10["B"][r] for r in sorted(s_b10["B"].keys()))
    seq_b9 = "".join(s_b9["B"][r] for r in sorted(s_b9["B"].keys()))
    m_b10 = nw_align_map(actA_seq_7, seq_b10)
    m_b9 = nw_align_map(actA_seq_7, seq_b9)

    def pct_id(idxs, amap):
        if not idxs:
            return 0.0
        same = sum(1 for i in idxs if amap.get(i, "-") == actA_seq_7[i])
        return round(100.0 * same / len(idxs), 1)

    rows = []
    for label, idxs, desc in [
        ("ActRIIA Epitope (Sotatercept Type-II)", actRIIA_hit_idx, "Classic knuckle site — sotatercept grabs here"),
        ("Follistatin-ActRIIA Shared Overlap", shared_idx_in7, "Knuckle region touched by BOTH scaffolds"),
        ("Follistatin-ONLY Epitope (Type-I/Wrist)", fs_only_idx_in7, "Non-overlapping wrist/N-term face — ActRIIA NEVER touches"),
        ("Full Activin A Monomer (Global)", set(range(n7)), "Whole ligand sequence baseline"),
    ]:
        rows.append({
            "epitope_region": label,
            "n_activinA_residues": len(idxs),
            "pct_identical_to_BMP10": pct_id(idxs, m_b10),
            "pct_identical_to_BMP9": pct_id(idxs, m_b9),
            "pct_BMP9_divergence": round(100.0 - pct_id(idxs, m_b9), 1),
            "pct_BMP10_divergence": round(100.0 - pct_id(idxs, m_b10), 1),
            "description": desc,
        })
    df_out = pd.DataFrame(rows)
    df_out.to_csv(RES / "d7_scaffold_epitope_comparison.csv", index=False)
    print(df_out[["epitope_region", "n_activinA_residues", "pct_identical_to_BMP10", "pct_identical_to_BMP9", "pct_BMP9_divergence"]].to_string(index=False), flush=True)
    return df_out


def run_tip3p_md_250ps(tag: str, pdb_path: Path, mutations, sim_ps: float = 250.0, seed: int = 7501):
    t0 = time.time()
    ff = app.ForceField("amber14-all.xml", "amber14/tip3p.xml")
    fixer = PDBFixer(filename=str(pdb_path))
    fixer.removeHeterogens(keepWater=False)
    if mutations:
        fixer.applyMutations(list(mutations), "A")
    fixer.missingResidues = {}
    fixer.findNonstandardResidues()
    fixer.replaceNonstandardResidues()
    fixer.findMissingAtoms()
    fixer.addMissingAtoms()
    fixer.addMissingHydrogens(7.4)

    mod = app.Modeller(fixer.topology, fixer.positions)
    mod.addSolvent(ff, model="tip3p", padding=0.75 * unit.nanometer, ionicStrength=0.15 * unit.molar)
    top_s, pos_s = mod.topology, mod.positions
    sys_md = ff.createSystem(top_s, nonbondedMethod=app.PME, nonbondedCutoff=0.9 * unit.nanometer, constraints=app.HBonds)
    sys_md.addForce(mm.MonteCarloBarostat(1.0 * unit.bar, TEMP_K * unit.kelvin, 25))
    ig = mm.LangevinMiddleIntegrator(TEMP_K * unit.kelvin, 1.0 / unit.picosecond, 0.002 * unit.picoseconds)
    ctx = mm.Context(sys_md, ig, PLAT)
    ctx.setPositions(pos_s)
    mm.LocalEnergyMinimizer.minimize(ctx, 10.0 * unit.kilojoule_per_mole / unit.nanometer, 350)
    ctx.setVelocitiesToTemperature(TEMP_K * unit.kelvin, seed)

    idx_a = [a.index for a in top_s.atoms() if a.residue.chain.id == "A" and a.element.symbol != "H"]
    idx_b = [a.index for a in top_s.atoms() if a.residue.chain.id == "B" and a.element.symbol != "H"]
    idx_ap = [a.index for a in top_s.atoms() if a.residue.chain.id == "A" and a.element.symbol in ("N", "O")]
    idx_bp = [a.index for a in top_s.atoms() if a.residue.chain.id == "B" and a.element.symbol in ("N", "O")]
    idx_ca = [a.index for a in top_s.atoms() if a.residue.chain.id in ("A", "B") and a.name == "CA"]
    arg14_n = [a.index for a in top_s.atoms() if a.residue.chain.id == "B" and a.residue.name == "ARG" and int(a.residue.id) == 14 and a.name in ("NH1", "NH2", "NE")]
    glu33_o = [a.index for a in top_s.atoms() if a.residue.chain.id == "B" and a.residue.name == "GLU" and int(a.residue.id) == 33 and a.name in ("OE1", "OE2")]

    # 30 ps equilibrate
    ig.step(15000)
    ref_ca = np.array([ctx.getState(getPositions=True).getPositions()[i].value_in_unit(unit.angstrom) for i in idx_ca])

    def kabsch(m, t):
        mc, tc = m.mean(0), t.mean(0)
        U, _, Vt = np.linalg.svd((m - mc).T @ (t - tc))
        R = Vt.T @ U.T
        if np.linalg.det(R) < 0:
            Vt[-1, :] *= -1; R = Vt.T @ U.T
        return float(np.sqrt(np.mean(((m - mc) @ R.T + tc - t) ** 2)))

    n_chunks = 15
    steps_per = int((sim_ps / n_chunks) / 0.002)
    rmsds, contacts, polars, sbs = [], [], [], []
    for _ in range(n_chunks):
        ig.step(steps_per)
        pos = ctx.getState(getPositions=True, enforcePeriodicBox=False).getPositions()
        xyz = np.array([p.value_in_unit(unit.angstrom) for p in pos])
        rmsds.append(kabsch(xyz[idx_ca], ref_ca))
        d_ab = np.sqrt(((xyz[idx_a][:, None, :] - xyz[idx_b][None, :, :]) ** 2).sum(axis=-1))
        d_po = np.sqrt(((xyz[idx_ap][:, None, :] - xyz[idx_bp][None, :, :]) ** 2).sum(axis=-1))
        contacts.append(int((d_ab < 4.5).sum()))
        polars.append(int((d_po < 3.5).sum()))
        if arg14_n and glu33_o:
            d_sb = np.sqrt(((xyz[arg14_n][:, None, :] - xyz[glu33_o][None, :, :]) ** 2).sum(axis=-1)).min()
            sbs.append(float(d_sb))
    del ctx, ig, sys_md
    out = {
        "system": tag, "sim_ps": sim_ps,
        "mean_rmsd_A": round(float(np.mean(rmsds)), 3),
        "mean_contacts_4p5A": round(float(np.mean(contacts)), 1),
        "mean_polar_3p5A": round(float(np.mean(polars)), 1),
        "sb_mean_A": round(float(np.mean(sbs)), 2) if sbs else np.nan,
        "sb_pct_closed_lt4A": round(float(100.0 * np.mean(np.array(sbs) < 4.0)), 1) if sbs else np.nan,
        "elapsed_s": round(time.time() - t0, 1),
    }
    print(f"  [TIP3P {sim_ps:.0f} ps] {tag}: RMSD={out['mean_rmsd_A']:.2f}A contacts={out['mean_contacts_4p5A']:.1f} polar={out['mean_polar_3p5A']:.1f} SB={out['sb_mean_A']}A ({out['sb_pct_closed_lt4A']}%) [{out['elapsed_s']}s]", flush=True)
    return out


def main():
    t_all = time.time()
    part_a_scaffold_epitope()
    print("\n=== D7 PART B: EXPLICIT TIP3P+150mM NaCl GPU MD FOR CHARGED LEAD I83N+Y51S+K75E (dQ=-2) ===", flush=True)
    muts = ["ILE-83-ASN", "TYR-51-SER", "LYS-75-GLU"]
    rows = []
    for lig, pfn in [
        ("ActA_7U5P", PDB_DIR / "verified_ActRIIA_ActA_7U5P.pdb"),
        ("BMP10_7PPA", PDB_DIR / "verified_ActRIIA_BMP10_7PPA.pdb"),
        ("BMP9_4FAO", PDB_DIR / "verified_ActRIIA_BMP9_4FAO.pdb"),
    ]:
        rows.append(run_tip3p_md_250ps(f"K75E_{lig}", pfn, muts, sim_ps=250.0, seed=7501))
    pd.DataFrame(rows).to_csv(RES / "d7_k75e_explicit_tip3p_md.csv", index=False)
    print(f"=== D7 COMPLETE in {(time.time()-t_all)/60:.1f} min ===", flush=True)


if __name__ == "__main__":
    main()
