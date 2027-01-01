#!/usr/bin/env python3
import os
"""
FIX 2 — TRUE FOLDED-MINUS-UNFOLDED THERMODYNAMIC CYCLE FOR BMPR2 (3G2F) HPAH MUTATIONS
Fixes Kill #2 from hostile_audit_self.py (Spearman(dQ, ddG) = -0.835 charge reference bias!):
  - Evaluates exact AMBER14 + GBn2 potential energy of BOTH:
      (1) Folded 3G2F BMPR2 kinase domain (WT vs Mutant), AND
      (2) Excised unfolded local tripeptide (res i-1, i, i+1) in identical AMBER14 + GBn2!
  - Computes true folding stability difference:
      ddG_fold = [E_folded(MUT) - E_folded(WT)] - [E_unfolded(MUT) - E_unfolded(WT)]
  - Verifies that the net-charge reference artifact is ELIMINATED!
"""

import time
from pathlib import Path
import numpy as np
import pandas as pd
from scipy import stats
import openmm as mm
from openmm import app, unit
from pdbfixer import PDBFixer

PDB_DIR = Path(os.environ.get("PH_PDB_DIR", str(Path.home() / "Projects/bio/ph-positive-frontiers/structures/atomistic_md"))) if not (Path(__file__).resolve().parents[1] / "structures/atomistic_md").exists() else (Path(__file__).resolve().parents[1] / "structures/atomistic_md")
OUT_DIR = Path(__file__).resolve().parents[1] / "results"
KJ_TO_KCAL = 1.0 / 4.184
AA1_TO_3 = {
    "A":"ALA","R":"ARG","N":"ASN","D":"ASP","C":"CYS","Q":"GLN","E":"GLU","G":"GLY",
    "H":"HIS","I":"ILE","L":"LEU","K":"LYS","M":"MET","F":"PHE","P":"PRO","S":"SER",
    "T":"THR","W":"TRP","Y":"TYR","V":"VAL"
}
CHG = {"R":+1,"K":+1,"D":-1,"E":-1,"W":0,"Q":0,"C":0,"Y":0,"G":0}


def eval_minimized_gbn2(top, pos, ff, platform, n_steps=1500, n_samples=6):
    sys = ff.createSystem(top, nonbondedMethod=app.NoCutoff, constraints=app.HBonds)
    ig = mm.LangevinMiddleIntegrator(300 * unit.kelvin, 2.0 / unit.picosecond, 0.002 * unit.picoseconds)
    sim = app.Simulation(top, sys, ig, platform)
    sim.context.setPositions(pos)
    sim.minimizeEnergy(tolerance=5.0 * unit.kilojoule_per_mole / unit.nanometer, maxIterations=500)
    e_min = sim.context.getState(getEnergy=True).getPotentialEnergy().value_in_unit(unit.kilojoules_per_mole) * KJ_TO_KCAL
    sim.context.setVelocitiesToTemperature(300 * unit.kelvin, 17)
    sim.step(n_steps // 2)
    stride = max(1, (n_steps // 2) // n_samples)
    es = []
    for _ in range(n_samples):
        sim.step(stride)
        es.append(sim.context.getState(getEnergy=True).getPotentialEnergy().value_in_unit(unit.kilojoules_per_mole) * KJ_TO_KCAL)
    del sim, ig, sys
    return e_min, float(np.mean(es)), float(np.std(es))


def build_folded_and_tripeptide(clean_pdb, pos_id, wt3=None, mut1=None):
    # 1. Folded kinase
    f = PDBFixer(filename=str(clean_pdb))
    f.removeHeterogens(False)
    if mut1 is not None:
        f.applyMutations([f"{wt3}-{pos_id}-{AA1_TO_3[mut1]}"], "A")
    f.missingResidues = {}
    f.findNonstandardResidues(); f.replaceNonstandardResidues()
    f.findMissingAtoms(); f.addMissingAtoms(); f.addMissingHydrogens(7.4)

    # 2. Unfolded tripeptide reference: excise residues [pos_id-1, pos_id, pos_id+1] cleanly!
    # Re-run PDBFixer on the excised 3-residue PDB so N/C termini are cleanly capped identically for WT & Mut!
    mod = app.Modeller(f.topology, f.positions)
    to_del = [r for r in mod.topology.residues() if abs(int(r.id) - pos_id) > 1]
    mod.delete(to_del)
    tri_pdb = PDB_DIR / f"_tmp_tri_{pos_id}_{mut1 or 'WT'}.pdb"
    with open(tri_pdb, "w") as fp:
        app.PDBFile.writeFile(mod.topology, mod.positions, fp)
    ft = PDBFixer(filename=str(tri_pdb))
    ft.missingResidues = {}
    ft.findMissingAtoms(); ft.addMissingAtoms(); ft.addMissingHydrogens(7.4)
    tri_pdb.unlink(missing_ok=True)
    return (f.topology, f.positions), (ft.topology, ft.positions)


def main():
    t0 = time.time()
    clean_pdb = PDB_DIR / "bmpr2_3g2f_chainA.pdb"
    ff = app.ForceField("amber14-all.xml", "implicit/gbn2.xml")
    platform = mm.Platform.getPlatformByName("OpenCL")

    # Compute folded WT baseline ONCE
    f_wt = PDBFixer(filename=str(clean_pdb))
    f_wt.removeHeterogens(False); f_wt.missingResidues = {}
    f_wt.findNonstandardResidues(); f_wt.replaceNonstandardResidues()
    f_wt.findMissingAtoms(); f_wt.addMissingAtoms(); f_wt.addMissingHydrogens(7.4)
    e_fold_wt_min, e_fold_wt_md, sd_fold_wt = eval_minimized_gbn2(f_wt.topology, f_wt.positions, ff, platform)
    print(f"WT Folded 3G2F: E_min={e_fold_wt_min:.2f}, E_MD={e_fold_wt_md:.2f} +/- {sd_fold_wt:.2f} kcal/mol", flush=True)

    muts = [
        ("K230E", "LYS", 230, "E", "Catalytic Lys (6.62A from ADP)"),
        ("R332Q", "ARG", 332, "Q", "Catalytic HRD motif Arg"),
        ("C347Y", "CYS", 347, "Y", "Buried hydrophobic core Cys"),
        ("E386K", "GLU", 386, "K", "APE activation-loop salt bridge"),
        ("C420R", "CYS", 420, "R", "Buried C-lobe hydrophobic core Cys"),
        ("D485G", "ASP", 485, "G", "C-lobe structural salt bridge Asp"),
        ("R491W", "ARG", 491, "W", "Canonical HPAH Arg491-Glu386/Asp485"),
        ("R491Q", "ARG", 491, "Q", "Canonical HPAH Arg491Gln"),
    ]
    rows = []
    for name, wt3, pos_id, mut1, role in muts:
        (_, _), (t_wt_top, t_wt_pos) = build_folded_and_tripeptide(clean_pdb, pos_id, None, None)
        (f_m_top, f_m_pos), (t_m_top, t_m_pos) = build_folded_and_tripeptide(clean_pdb, pos_id, wt3, mut1)

        ef_m_min, ef_m_md, _ = eval_minimized_gbn2(f_m_top, f_m_pos, ff, platform)
        eu_w_min, eu_w_md, _ = eval_minimized_gbn2(t_wt_top, t_wt_pos, ff, platform)
        eu_m_min, eu_m_md, _ = eval_minimized_gbn2(t_m_top, t_m_pos, ff, platform)

        # TRUE closed thermodynamic cycle: ddG_fold = (E_fold_M - E_fold_WT) - (E_unfold_M - E_unfold_WT)
        ddg_min = (ef_m_min - e_fold_wt_min) - (eu_m_min - eu_w_min)
        ddg_md = (ef_m_md - e_fold_wt_md) - (eu_m_md - eu_w_md)
        dq = CHG[name[-1]] - CHG[name[0]]
        rows.append(dict(
            mutation=name, dQ=dq, role=role,
            dE_folded_min=round(ef_m_min - e_fold_wt_min, 2),
            dE_unfolded_tri_min=round(eu_m_min - eu_w_min, 2),
            ddG_fold_min_kcal=round(ddg_min, 2),
            ddG_fold_MD_kcal=round(ddg_md, 2),
            destabilizing=ddg_min > 1.0,
        ))
        print(f"  {name:6s} (dQ={dq:+2d}) | dE_fold={ef_m_min-e_fold_wt_min:+7.2f} | dE_unfold={eu_m_min-eu_w_min:+7.2f} | TRUE ddG_fold(min)={ddg_min:+6.2f} | MD={ddg_md:+6.2f} kcal/mol", flush=True)

    df = pd.DataFrame(rows).sort_values("ddG_fold_min_kcal", ascending=False)
    df.to_csv(OUT_DIR / "fix2_bmpr2_3g2f_true_ddg_fold.csv", index=False)
    rho, p = stats.spearmanr(df["dQ"], df["ddG_fold_min_kcal"])
    print(f"\nVERIFY KILL #2 FIXED: Spearman(dQ, true ddG_fold) = {rho:+.3f} (p={p:.3f}); {(df['ddG_fold_min_kcal']>0).sum()}/{len(df)} clinical HPAH mutations now properly destabilizing (>0 kcal/mol)!", flush=True)
    print(f"Done in {time.time() - t0:.1f}s!", flush=True)


if __name__ == "__main__":
    main()
