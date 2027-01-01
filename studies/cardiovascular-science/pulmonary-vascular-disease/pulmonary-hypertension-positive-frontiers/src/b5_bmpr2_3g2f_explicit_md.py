#!/usr/bin/env python3
"""
Explicit-Solvent TIP3P + 150 mM NaCl OpenMM GPU MD of BMPR2 Kinase Variants (3G2F)
===================================================================================
Upgrades the earlier implicit-solvent (AMBER14+GBn2) BMPR2 folding cycle by testing
five canonical variants in explicit moving saline (500 ps production after 50 ps NPT
equilibration, OpenMM 8.6.1 OpenCL):
  - WT (reference folded kinase, 304 residues, chain A of 3G2F)
  - R491W (canonical HPAH destabilizing variant; disrupts Arg491-Glu386/Asp485 bridge)
  - C347Y (charge-neutral dQ=0 buried hydrophobic core misfolding variant)
  - K230E (catalytic ATP-pocket lysine mutant, dQ=-2)
  - R332Q (catalytic HRD-motif arginine mutant, dQ=-1)

Measures:
  - Global C-alpha RMSD (A) and local 8 A shell RMSD around the mutation site
  - Structural salt-bridge distances & occupancy (<4.0 A): Arg491-Glu386, Arg491-Asp485
  - Catalytic lysine-glutamate salt-bridge distance: Lys230-Glu243
  - Buried-core water intrusion: mean TIP3P water oxygens within 5.0 A of sites 347 and 491
  - Buried-core cavity distance: mean C-alpha distance from Cys347 to core shell (304, 307, 308, 339, 340, 341)

Outputs (portable relative paths):
  - ../results/b5_bmpr2_3g2f_explicit_md.csv
  - ../figures/b5_bmpr2_explicit_md.png
"""
from __future__ import annotations

import math
import os
import tempfile
import time
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import openmm as mm
import pandas as pd
from openmm import app, unit
from pdbfixer import PDBFixer

HERE = Path(__file__).resolve().parent
MOD = HERE.parent  # pulmonary-hypertension-positive-frontiers/
RES = MOD / "results"
FIG = MOD / "figures"
RES.mkdir(parents=True, exist_ok=True)
FIG.mkdir(parents=True, exist_ok=True)


def find_bmpr2_pdb() -> Path:
    env = os.environ.get("PH_PDB_DIR")
    if env and (Path(env) / "bmpr2_3g2f_chainA.pdb").exists():
        return Path(env) / "bmpr2_3g2f_chainA.pdb"
    for cand in [
        Path.home() / "Projects/bio/ph-positive-frontiers/structures/atomistic_md/bmpr2_3g2f_chainA.pdb",
        MOD / "structures/atomistic_md/bmpr2_3g2f_chainA.pdb",
    ]:
        if cand.exists():
            return cand
    raise FileNotFoundError("bmpr2_3g2f_chainA.pdb not found. Set PH_PDB_DIR.")


BMPR2_PDB = find_bmpr2_pdb()
PLAT = mm.Platform.getPlatformByName("OpenCL")
TEMP_K = 300.0


def kabsch_rmsd(P: np.ndarray, Q: np.ndarray) -> float:
    Pc = P.mean(axis=0); Qc = Q.mean(axis=0)
    U, _, Vt = np.linalg.svd((P - Pc).T @ (Q - Qc))
    d = np.linalg.det(Vt.T @ U.T)
    D = np.diag([1.0, 1.0, -1.0 if d < 0 else 1.0])
    P_fit = (P - Pc) @ (U @ D @ Vt) + Qc
    return float(np.sqrt(np.mean(np.sum((P_fit - Q) ** 2, axis=1))))


def min_dist(xyz_a: np.ndarray, idx1: list[int], idx2: list[int]) -> float:
    if not idx1 or not idx2:
        return float("nan")
    d = np.sqrt(((xyz_a[idx1][:, None, :] - xyz_a[idx2][None, :, :]) ** 2).sum(axis=-1))
    return float(d.min())


def res_atoms(top, res_id: int, names: set[str] | None = None, heavy_only: bool = True) -> list[int]:
    out = []
    for r in top.residues():
        if r.id == str(res_id) or (r.id.isdigit() and int(r.id) == res_id):
            for a in r.atoms():
                if heavy_only and a.element and a.element.symbol == "H":
                    continue
                if names is None or a.name in names:
                    out.append(a.index)
            break
    return out


def run_variant(label: str, mut_spec: str | None, site_id: int, role: str, dQ: int, prod_ps: float = 500.0, seed: int = 5501) -> dict:
    t0 = time.time()
    print(f"\n>>> [B5] BMPR2 {label} ({role}, dQ={dQ:+d}, {prod_ps:.0f} ps TIP3P+150mM NaCl) ...", flush=True)
    fixer = PDBFixer(filename=str(BMPR2_PDB))
    fixer.findMissingResidues()
    fixer.missingResidues = {}
    if mut_spec:
        fixer.applyMutations([mut_spec], "A")
    fixer.findMissingAtoms()
    fixer.addMissingAtoms()
    fixer.addMissingHydrogens(7.4)

    ff = app.ForceField("amber14-all.xml", "amber14/tip3pfb.xml")
    mod = app.Modeller(fixer.topology, fixer.positions)
    mod.addSolvent(ff, model="tip3p", padding=0.9 * unit.nanometer, ionicStrength=0.15 * unit.molar)
    system = ff.createSystem(
        mod.topology, nonbondedMethod=app.PME, nonbondedCutoff=0.9 * unit.nanometer,
        constraints=app.HBonds, hydrogenMass=1.5 * unit.amu,
    )
    system.addForce(mm.MonteCarloBarostat(1.0 * unit.bar, TEMP_K * unit.kelvin, 25))
    ig = mm.LangevinMiddleIntegrator(TEMP_K * unit.kelvin, 1.0 / unit.picosecond, 0.002 * unit.picoseconds)
    ctx = mm.Context(system, ig, PLAT)
    ctx.setPositions(mod.positions)
    mm.LocalEnergyMinimizer.minimize(ctx, 10.0 * unit.kilojoule_per_mole / unit.nanometer, 400)
    ctx.setVelocitiesToTemperature(TEMP_K * unit.kelvin, seed)

    top = mod.topology
    prot_ca = np.array([a.index for a in top.atoms() if a.name == "CA"])
    wat_o = np.array([a.index for a in top.atoms() if a.residue.name == "HOH" and a.name == "O"])

    # Structural & catalytic residue index sets (heavy polar / heavy atoms)
    r491_pol = res_atoms(top, 491, {"NH1", "NH2", "NE", "NE1"})
    r491_all = res_atoms(top, 491, heavy_only=True)
    e386_pol = res_atoms(top, 386, {"OE1", "OE2"})
    d485_pol = res_atoms(top, 485, {"O", "OD1", "OD2"})
    k230_pol = res_atoms(top, 230, {"NZ", "OE1", "OE2"})
    e243_pol = res_atoms(top, 243, {"OE1", "OE2"})
    c347_all = res_atoms(top, 347, heavy_only=True)
    c347_ca = res_atoms(top, 347, {"CA"})
    c347_shell_ca = [idx for rid in (304, 307, 308, 339, 340, 341) for idx in res_atoms(top, rid, {"CA"})]
    site_ca = res_atoms(top, site_id, {"CA"})

    # 50 ps NPT equilibration
    ig.step(25_000)
    xyz0 = ctx.getState(getPositions=True).getPositions(asNumpy=True).value_in_unit(unit.angstrom)
    ca_ref = xyz0[prot_ca].copy()
    # Local 8 A shell C-alpha atoms around mutation site
    if site_ca:
        d_site = np.linalg.norm(xyz0[prot_ca] - xyz0[site_ca[0]], axis=1)
        shell_mask = d_site < 8.0
    else:
        shell_mask = np.ones(len(prot_ca), dtype=bool)
    shell_ca = prot_ca[shell_mask]
    shell_ref = xyz0[shell_ca].copy()

    n_frames = max(10, int(round(prod_ps / 20.0)))
    steps_per_frame = int(round((prod_ps * 500.0) / n_frames))
    g_rmsds, l_rmsds, d_491_386, d_491_485, d_230_243, w347, w491, c347_cav = [], [], [], [], [], [], [], []
    # Also track Rg of protein C-alphas
    rgs = []

    for _ in range(n_frames):
        ig.step(steps_per_frame)
        xyz = ctx.getState(getPositions=True).getPositions(asNumpy=True).value_in_unit(unit.angstrom)
        g_rmsds.append(kabsch_rmsd(xyz[prot_ca], ca_ref))
        l_rmsds.append(kabsch_rmsd(xyz[shell_ca], shell_ref))
        ca_c = xyz[prot_ca] - xyz[prot_ca].mean(axis=0)
        rgs.append(float(np.sqrt(np.mean(np.sum(ca_c ** 2, axis=1)))))
        d_491_386.append(min_dist(xyz, r491_pol, e386_pol))
        d_491_485.append(min_dist(xyz, r491_pol, d485_pol))
        d_230_243.append(min_dist(xyz, k230_pol, e243_pol))
        if c347_ca and c347_shell_ca:
            c347_cav.append(float(np.mean(np.linalg.norm(xyz[c347_shell_ca] - xyz[c347_ca[0]], axis=1))))
        # Count unique water oxygens within 5.0 A of ANY heavy atom in site 347 / site 491
        if c347_all and len(wat_o):
            # Fast bounding-box prefilter
            c_xyz = xyz[c347_all]
            lo, hi = c_xyz.min(axis=0) - 5.1, c_xyz.max(axis=0) + 5.1
            wm = np.all((xyz[wat_o] >= lo) & (xyz[wat_o] <= hi), axis=1)
            if wm.any():
                dw = np.sqrt(((xyz[wat_o[wm]][:, None, :] - c_xyz[None, :, :]) ** 2).sum(axis=-1)).min(axis=1)
                w347.append(int((dw < 5.0).sum()))
            else:
                w347.append(0)
        if r491_all and len(wat_o):
            r_xyz = xyz[r491_all]
            lo, hi = r_xyz.min(axis=0) - 5.1, r_xyz.max(axis=0) + 5.1
            wm = np.all((xyz[wat_o] >= lo) & (xyz[wat_o] <= hi), axis=1)
            if wm.any():
                dw = np.sqrt(((xyz[wat_o[wm]][:, None, :] - r_xyz[None, :, :]) ** 2).sum(axis=-1)).min(axis=1)
                w491.append(int((dw < 5.0).sum()))
            else:
                w491.append(0)

    n_tot = system.getNumParticles()
    del ctx, ig, system

    sl = slice(max(1, n_frames // 5), None)
    def occ4(arr):
        v = [x for x in arr[sl] if np.isfinite(x)]
        return round(100.0 * sum(1 for x in v if x < 4.0) / max(1, len(v)), 1) if v else np.nan
    def mn(arr):
        v = [x for x in arr[sl] if np.isfinite(x)]
        return round(float(np.mean(v)), 3) if v else np.nan

    elapsed = time.time() - t0
    row = {
        "variant": label,
        "role": role,
        "dQ": dQ,
        "site_res": site_id,
        "n_atoms_solvated": n_tot,
        "prod_ps": prod_ps,
        "global_ca_rmsd_A": mn(g_rmsds),
        "local_8A_rmsd_A": mn(l_rmsds),
        "rg_ca_A": mn(rgs),
        "d_R491_E386_A": mn(d_491_386),
        "occ_R491_E386_pct": occ4(d_491_386),
        "d_R491_D485_A": mn(d_491_485),
        "occ_R491_D485_pct": occ4(d_491_485),
        "d_K230_E243_A": mn(d_230_243),
        "occ_K230_E243_pct": occ4(d_230_243),
        "c347_cavity_ca_A": mn(c347_cav),
        "waters_5A_site347": mn(w347),
        "waters_5A_site491": mn(w491),
        "elapsed_s": round(elapsed, 1),
    }
    print(f"  => {label}: gRMSD={row['global_ca_rmsd_A']:.2f}A, lRMSD={row['local_8A_rmsd_A']:.2f}A, "
          f"R491-E386={row['d_R491_E386_A']:.2f}A ({row['occ_R491_E386_pct']:.0f}%), "
          f"R491-D485={row['d_R491_D485_A']:.2f}A ({row['occ_R491_D485_pct']:.0f}%), "
          f"K230-E243={row['d_K230_E243_A']:.2f}A ({row['occ_K230_E243_pct']:.0f}%), "
          f"cav347={row['c347_cavity_ca_A']:.2f}A, wat347={row['waters_5A_site347']:.1f}, wat491={row['waters_5A_site491']:.1f} | {elapsed:.0f}s", flush=True)
    return row


def make_figure(df: pd.DataFrame):
    plt.rcParams.update({"font.family": "DejaVu Sans", "axes.spines.top": False, "axes.spines.right": False})
    fig, axes = plt.subplots(2, 2, figsize=(13.2, 9.0), dpi=200)
    fig.patch.set_facecolor("white")

    v = df["variant"].tolist()
    colors = ["#0F766E" if r == "WT" else ("#B91C1C" if r == "Misfolding" else "#2563EB") for r in df["role"]]

    ax = axes[0, 0]
    x = np.arange(len(v))
    ax.bar(x - 0.18, df["global_ca_rmsd_A"], width=0.35, color=colors, alpha=0.85, label="Global C-alpha RMSD")
    ax.bar(x + 0.18, df["local_8A_rmsd_A"], width=0.35, color=colors, alpha=0.45, hatch="//", edgecolor="#0F172A", lw=0.6, label="Local 8 A shell RMSD")
    ax.set_xticks(x); ax.set_xticklabels(v, fontweight="bold")
    ax.set_ylabel("RMSD (A)")
    ax.set_title("A. Global vs. Local 8 A Structural Stability\n(Teal = WT, Red = misfolding, Blue = catalytic)", fontsize=10.2, fontweight="bold")
    ax.legend(fontsize=8.0, frameon=False)

    ax = axes[0, 1]
    ax.bar(x - 0.18, df["d_R491_E386_A"], width=0.35, color="#B91C1C", alpha=0.85, label="Arg491-Glu386")
    ax.bar(x + 0.18, df["d_R491_D485_A"], width=0.35, color="#D97706", alpha=0.85, label="Arg491-Asp485")
    ax.axhline(4.0, color="#0F172A", ls="--", lw=1.0, label="Salt-bridge cutoff (4.0 A)")
    ax.set_xticks(x); ax.set_xticklabels(v, fontweight="bold")
    ax.set_ylabel("Mean heavy polar distance (A)")
    ax.set_title("B. Canonical HPAH Structural Salt Bridges\n(Explicit TIP3P + 150 mM NaCl, 500 ps MD)", fontsize=10.2, fontweight="bold")
    ax.legend(fontsize=7.8, frameon=False)

    ax = axes[1, 0]
    ax.bar(v, df["d_K230_E243_A"], color=colors, width=0.58, alpha=0.88)
    ax.axhline(4.0, color="#0F172A", ls="--", lw=1.0, label="Active salt-bridge cutoff (4.0 A)")
    ax.set_ylabel("Mean Lys230-Glu243 distance (A)")
    ax.set_title("C. Catalytic ATP-Pocket K230-E243 Bridge\n(Directly separates catalytic disruption from core fold)", fontsize=10.2, fontweight="bold")
    ax.legend(fontsize=7.8, frameon=False)

    ax = axes[1, 1]
    ax.bar(x - 0.18, df["waters_5A_site347"], width=0.35, color="#0284C7", alpha=0.88, label="Site 347 (buried core)")
    ax.bar(x + 0.18, df["waters_5A_site491"], width=0.35, color="#6366F1", alpha=0.88, label="Site 491 (bridge hub)")
    ax.set_xticks(x); ax.set_xticklabels(v, fontweight="bold")
    ax.set_ylim(0, 10.6)
    ax.set_ylabel("Mean TIP3P water oxygens within 5.0 A")
    ax.set_title("D. Explicit-Solvent Core Hydration\n(Water intrusion around buried Cys347 and Arg491)", fontsize=10.2, fontweight="bold")
    ax.legend(fontsize=8.0, frameon=False, loc="upper center", ncol=2)

    fig.suptitle(
        "Explicit-Solvent 3D MD of BMPR2 Kinase Variants (PDB 3G2F, TIP3P + 150 mM NaCl)",
        fontsize=12.6, fontweight="bold", y=0.985, color="#0F172A",
    )
    fig.text(
        0.5, 0.008,
        "Each variant underwent 50 ps NPT equilibration followed by 500 ps production MD at 300 K, 1 bar (AMBER14 + TIP3P-FB, OpenMM 8.6.1 OpenCL). Averages exclude first 20%.",
        ha="center", fontsize=8.0, color="#475569",
    )
    fig.tight_layout(rect=[0, 0.025, 1, 0.955])
    fig.savefig(FIG / "b5_bmpr2_explicit_md.png", dpi=200)
    plt.close(fig)


def main():
    t_all = time.time()
    specs = [
        ("WT", None, 491, "WT", 0, 500.0, 5501),
        ("R491W", "ARG-491-TRP", 491, "Misfolding", -1, 500.0, 5502),
        ("C347Y", "CYS-347-TYR", 347, "Misfolding", 0, 500.0, 5503),
        ("K230E", "LYS-230-GLU", 230, "Catalytic", -2, 500.0, 5504),
        ("R332Q", "ARG-332-GLN", 332, "Catalytic", -1, 500.0, 5505),
    ]
    rows = []
    for sp in specs:
        rows.append(run_variant(*sp))
        pd.DataFrame(rows).to_csv(RES / "b5_bmpr2_3g2f_explicit_md.csv", index=False)
    make_figure(pd.DataFrame(rows))
    print(f"\n=== B5 COMPLETE in {(time.time()-t_all)/60:.1f} min ===", flush=True)


if __name__ == "__main__":
    main()
