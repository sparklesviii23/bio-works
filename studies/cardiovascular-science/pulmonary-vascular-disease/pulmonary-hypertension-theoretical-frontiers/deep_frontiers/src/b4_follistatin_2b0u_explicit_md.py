#!/usr/bin/env python3
"""
3D Explicit-Solvent OpenMM GPU MD of the 2B0U Follistatin Scaffold
==================================================================
Tests whether the non-overlapping Follistatin N-terminal + FSD1 wrist domain
(2B0U Chain D, res 1-135; 17 residues contacting Activin A Chain A at the
Type-I wrist / N-terminal face untouched by ActRIIA) and core Follistatin
(ND+FSD1+FSD2, res 1-214) selectively retain Activin A over Kabsch-aligned
BMP10 (7PPA Chain B) and BMP9 (4FAO Chain B) in explicit TIP3P + 150 mM NaCl.

Note: In 2B0U.pdb, Chain D (not Chain C) is the primary monomer contacting
Activin A Chain A (100 heavy-atom contacts vs 17 for Chain C).

Outputs (portable relative paths):
  - ../results/b4_follistatin_2b0u_explicit_md.csv
  - ../figures/fig6_b4_follistatin_explicit_md.png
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
MOD = HERE.parent  # deep_frontiers/
RES = MOD / "results"
FIG = MOD / "figures"
STRUCT = MOD / "structures"
RES.mkdir(parents=True, exist_ok=True)
FIG.mkdir(parents=True, exist_ok=True)

FS_PDB = STRUCT / "2B0U.pdb"
TMP_DIR = Path(tempfile.mkdtemp(prefix="b4_fs_md_"))


def find_atomistic_pdb_dir() -> Path:
    env = os.environ.get("PH_PDB_DIR")
    if env and Path(env).exists():
        return Path(env)
    for cand in [
        Path.home() / "Projects/bio/ph-positive-frontiers/structures/atomistic_md",
        MOD.parent.parent / "pulmonary-hypertension-positive-frontiers/structures/atomistic_md",
    ]:
        if cand.exists():
            return cand
    raise FileNotFoundError("Cannot locate verified_ActRIIA_*.pdb directory. Set PH_PDB_DIR.")


PDB_DIR = find_atomistic_pdb_dir()
PLAT = mm.Platform.getPlatformByName("OpenCL")
TEMP_K = 300.0
AA3_TO_1 = {
    "ALA": "A", "ARG": "R", "ASN": "N", "ASP": "D", "CYS": "C",
    "GLN": "Q", "GLU": "E", "GLY": "G", "HIS": "H", "ILE": "I",
    "LEU": "L", "LYS": "K", "MET": "M", "PHE": "F", "PRO": "P",
    "SER": "S", "THR": "T", "TRP": "W", "TYR": "Y", "VAL": "V",
}


def extract_chain_lines(pdb_path: Path, chain_id: str, min_res: int = -9999, max_res: int = 9999, new_chain: str | None = None) -> list[str]:
    out = []
    with open(pdb_path) as fh:
        for ln in fh:
            if ln.startswith("ATOM") and ln[21] == chain_id:
                resnum = int(ln[22:26])
                if min_res <= resnum <= max_res:
                    if new_chain:
                        ln = ln[:21] + new_chain + ln[22:]
                    out.append(ln)
    return out


def ca_map(lines: list[str]) -> tuple[list[int], str, dict[int, np.ndarray]]:
    rids, seq_d, coords = [], {}, {}
    for ln in lines:
        if ln[12:16].strip() == "CA":
            rid = int(ln[22:26])
            aa = ln[17:20].strip()
            if rid not in coords:
                rids.append(rid)
                seq_d[rid] = AA3_TO_1.get(aa, "X")
                coords[rid] = np.array([float(ln[30:38]), float(ln[38:46]), float(ln[46:54])])
    rids.sort()
    return rids, "".join(seq_d[r] for r in rids), coords


def nw_pairs(seq1: str, seq2: str, match=2, mismatch=-1, gap=-2) -> list[tuple[int, int]]:
    n, m = len(seq1), len(seq2)
    dp = np.zeros((n + 1, m + 1), dtype=int)
    bt = np.zeros((n + 1, m + 1), dtype=int)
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
    pairs = []
    i, j = n, m
    while i > 0 or j > 0:
        if i > 0 and j > 0 and bt[i, j] == 0:
            pairs.append((i - 1, j - 1))
            i -= 1; j -= 1
        elif i > 0 and (j == 0 or bt[i, j] == 1):
            i -= 1
        else:
            j -= 1
    pairs.reverse()
    return pairs


def kabsch_fit(P: np.ndarray, Q: np.ndarray) -> tuple[np.ndarray, np.ndarray, float]:
    """Finds R, t such that P @ R + t aligns onto Q."""
    Pc = P.mean(axis=0)
    Qc = Q.mean(axis=0)
    H = (P - Pc).T @ (Q - Qc)
    U, S, Vt = np.linalg.svd(H)
    d = np.linalg.det(Vt.T @ U.T)
    D = np.diag([1.0, 1.0, -1.0 if d < 0 else 1.0])
    R = U @ D @ Vt
    P_fit = (P - Pc) @ R + Qc
    rmsd = float(np.sqrt(np.mean(np.sum((P_fit - Q) ** 2, axis=1))))
    return R, Qc - Pc @ R, rmsd


def transform_pdb_lines(lines: list[str], R: np.ndarray, t: np.ndarray) -> list[str]:
    out = []
    for ln in lines:
        xyz = np.array([float(ln[30:38]), float(ln[38:46]), float(ln[46:54])])
        nx, ny, nz = xyz @ R + t
        out.append(f"{ln[:30]}{nx:8.3f}{ny:8.3f}{nz:8.3f}{ln[54:]}")
    return out


def build_superposed_complex_pdb(tag: str, lig_name: str, fs_max_res: int) -> tuple[Path, float]:
    """Returns complex PDB path (chain A = ligand, chain B = Follistatin D) and superposition CA RMSD."""
    acta_lines = extract_chain_lines(FS_PDB, "A", new_chain="A")
    fs_lines = extract_chain_lines(FS_PDB, "D", min_res=1, max_res=fs_max_res, new_chain="B")
    if lig_name == "ActivinA_2B0U":
        lig_lines = acta_lines
        sup_rmsd = 0.0
    else:
        src_fn = "verified_ActRIIA_BMP10_7PPA.pdb" if "BMP10" in lig_name else "verified_ActRIIA_BMP9_4FAO.pdb"
        raw_lig = extract_chain_lines(PDB_DIR / src_fn, "B", new_chain="A")
        r_ref, seq_ref, c_ref = ca_map(acta_lines)
        r_mob, seq_mob, c_mob = ca_map(raw_lig)
        pairs = nw_pairs(seq_mob, seq_ref)
        # Prefer conserved Cys + aligned core residues (iterative 2-pass trimming < 4.5 A)
        P_all = np.array([c_mob[r_mob[i]] for i, _ in pairs])
        Q_all = np.array([c_ref[r_ref[j]] for _, j in pairs])
        cys_mask = np.array([seq_mob[i] == "C" and seq_ref[j] == "C" for i, j in pairs])
        if cys_mask.sum() >= 5:
            R0, t0, _ = kabsch_fit(P_all[cys_mask], Q_all[cys_mask])
        else:
            R0, t0, _ = kabsch_fit(P_all, Q_all)
        dists = np.linalg.norm((P_all @ R0 + t0) - Q_all, axis=1)
        core = dists < 4.0
        if core.sum() >= 20:
            R, t, sup_rmsd = kabsch_fit(P_all[core], Q_all[core])
        else:
            R, t, sup_rmsd = R0, t0, float(np.sqrt(np.mean(dists ** 2)))
        lig_lines = transform_pdb_lines(raw_lig, R, t)

    out_pdb = TMP_DIR / f"{tag}.pdb"
    with open(out_pdb, "w") as fh:
        fh.writelines(lig_lines)
        fh.write("TER\n")
        fh.writelines(fs_lines)
        fh.write("TER\nEND\n")
    return out_pdb, sup_rmsd


def gbn2_interaction_energy_kcal(top, positions_nm, ch0_idx, ch1_idx) -> float:
    """Evaluates AMBER14+GBn2 MM-GBSA interaction energy dE = E_complex - E_A - E_B on a frame."""
    ff_gb = app.ForceField("amber14-all.xml", "implicit/gbn2.xml")
    def eval_subset(keep_set):
        mod = app.Modeller(top, positions_nm)
        to_del = [a for a in mod.topology.atoms() if a.index not in keep_set]
        if to_del:
            mod.delete(to_del)
        sys_s = ff_gb.createSystem(mod.topology, nonbondedMethod=app.NoCutoff, constraints=None)
        ig = mm.VerletIntegrator(0.001 * unit.picoseconds)
        ctx = mm.Context(sys_s, ig, PLAT)
        ctx.setPositions(mod.positions)
        e = ctx.getState(getEnergy=True).getPotentialEnergy().value_in_unit(unit.kilocalories_per_mole)
        del ctx, ig, sys_s
        return e
    e_ab = eval_subset(ch0_idx | ch1_idx)
    e_a = eval_subset(ch0_idx)
    e_b = eval_subset(ch1_idx)
    return float(e_ab - e_a - e_b)


def run_complex_md(tag: str, lig_name: str, construct: str, fs_max_res: int, prod_ps: float = 500.0, seed: int = 4401) -> dict:
    t0 = time.time()
    print(f"\n>>> [B4] {tag} ({construct} + {lig_name}, {prod_ps:.0f} ps TIP3P+150mM NaCl) ...", flush=True)
    raw_pdb, sup_rmsd = build_superposed_complex_pdb(tag, lig_name, fs_max_res)

    fixer = PDBFixer(filename=str(raw_pdb))
    fixer.findMissingResidues()
    fixer.missingResidues = {}
    fixer.findMissingAtoms()
    fixer.addMissingAtoms()
    fixer.addMissingHydrogens(7.4)

    ff = app.ForceField("amber14-all.xml", "amber14/tip3pfb.xml")
    mod = app.Modeller(fixer.topology, fixer.positions)
    # Count pre-relaxation heavy clashes (< 2.0 A) across chains
    chains_list = list(mod.topology.chains())
    assert len(chains_list) == 2, f"Expected 2 chains, got {len(chains_list)}"
    p_init = np.array(mod.positions.value_in_unit(unit.angstrom))
    ch0_h = [a.index for a in chains_list[0].atoms() if a.element and a.element.symbol != "H"]
    ch1_h = [a.index for a in chains_list[1].atoms() if a.element and a.element.symbol != "H"]
    d_init = np.sqrt(((p_init[ch0_h][:, None, :] - p_init[ch1_h][None, :, :]) ** 2).sum(axis=-1))
    pre_clashes = int((d_init < 2.0).sum())
    pre_contacts = int((d_init < 4.5).sum())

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

    # Identify protein atom indices in solvated topology
    p_chains = [c for c in mod.topology.chains() if len(list(c.residues())) > 10]
    lig_all = {a.index for a in p_chains[0].atoms()}
    fs_all = {a.index for a in p_chains[1].atoms()}
    lig_h = np.array([a.index for a in p_chains[0].atoms() if a.element and a.element.symbol != "H"])
    fs_h = np.array([a.index for a in p_chains[1].atoms() if a.element and a.element.symbol != "H"])
    lig_pol = np.array([a.index for a in p_chains[0].atoms() if a.element and a.element.symbol in ("N", "O")])
    fs_pol = np.array([a.index for a in p_chains[1].atoms() if a.element and a.element.symbol in ("N", "O")])
    prot_ca = np.array([a.index for c in p_chains for a in c.atoms() if a.name == "CA"])
    lig_ca = np.array([a.index for a in p_chains[0].atoms() if a.name == "CA"])
    fs_ca = np.array([a.index for a in p_chains[1].atoms() if a.name == "CA"])

    # 50 ps NPT equilibration
    ig.step(25_000)
    st0 = ctx.getState(getPositions=True)
    xyz0_a = st0.getPositions(asNumpy=True).value_in_unit(unit.angstrom)
    ca_ref = xyz0_a[prot_ca].copy()
    com_d0 = float(np.linalg.norm(xyz0_a[lig_ca].mean(axis=0) - xyz0_a[fs_ca].mean(axis=0)))

    # Production frames (every 20 ps -> 25 frames for 500 ps)
    n_frames = max(10, int(round(prod_ps / 20.0)))
    steps_per_frame = int(round((prod_ps * 500.0) / n_frames))
    rmsds, com_drifts, contacts, hbonds, prot_pos_nm = [], [], [], [], []

    for fi in range(n_frames):
        ig.step(steps_per_frame)
        st = ctx.getState(getPositions=True)
        xyz_a = st.getPositions(asNumpy=True).value_in_unit(unit.angstrom)
        # Kabsch-aligned CA RMSD
        _, _, r_ca = kabsch_fit(xyz_a[prot_ca], ca_ref)
        rmsds.append(r_ca)
        com_d = float(np.linalg.norm(xyz_a[lig_ca].mean(axis=0) - xyz_a[fs_ca].mean(axis=0)))
        com_drifts.append(com_d - com_d0)
        d_h = np.sqrt(((xyz_a[lig_h][:, None, :] - xyz_a[fs_h][None, :, :]) ** 2).sum(axis=-1))
        contacts.append(int((d_h < 4.5).sum()))
        d_p = np.sqrt(((xyz_a[lig_pol][:, None, :] - xyz_a[fs_pol][None, :, :]) ** 2).sum(axis=-1))
        hbonds.append(int((d_p < 3.5).sum()))
        if fi >= n_frames // 5 and fi % max(1, (n_frames * 4 // 5) // 6) == 0:
            prot_pos_nm.append(st.getPositions(asNumpy=True).value_in_unit(unit.nanometer))

    n_tot_atoms = system.getNumParticles()
    del ctx, ig, system

    # Build protein-only topology for trajectory-averaged MM-GBSA (last 80%, ~6 frames)
    mod_p = app.Modeller(mod.topology, prot_pos_nm[0] * unit.nanometer)
    keep_all = lig_all | fs_all
    del_atoms = [a for a in mod_p.topology.atoms() if a.index not in keep_all]
    mod_p.delete(del_atoms)
    keep_idx = sorted(keep_all)
    new_ch0 = {i for i, old in enumerate(keep_idx) if old in lig_all}
    new_ch1 = {i for i, old in enumerate(keep_idx) if old in fs_all}
    gbsa_vals = []
    for pf in prot_pos_nm[:6]:
        p_sub = pf[keep_idx] * unit.nanometer
        gbsa_vals.append(gbn2_interaction_energy_kcal(mod_p.topology, p_sub, new_ch0, new_ch1))

    # Discard first 20% for production averages
    sl = slice(max(1, n_frames // 5), None)
    elapsed = time.time() - t0
    row = {
        "complex": tag,
        "construct": construct,
        "ligand": lig_name,
        "n_atoms_solvated": n_tot_atoms,
        "superpose_ca_rmsd_A": round(sup_rmsd, 3),
        "pre_relax_clashes_2A": pre_clashes,
        "pre_relax_contacts_45A": pre_contacts,
        "prod_ps": prod_ps,
        "backbone_rmsd_A": round(float(np.mean(rmsds[sl])), 3),
        "com_drift_A": round(float(np.mean(com_drifts[sl])), 3),
        "com_drift_final_A": round(float(com_drifts[-1]), 3),
        "contacts_45A_mean": round(float(np.mean(contacts[sl])), 2),
        "contacts_45A_sem": round(float(np.std(contacts[sl], ddof=1) / math.sqrt(len(contacts[sl]))), 2),
        "contacts_retention_pct": round(100.0 * float(np.mean(contacts[sl])) / max(1, pre_contacts), 1),
        "polar_hbonds_35A_mean": round(float(np.mean(hbonds[sl])), 2),
        "polar_hbonds_35A_sem": round(float(np.std(hbonds[sl], ddof=1) / math.sqrt(len(hbonds[sl]))), 2),
        "mmgbsa_dE_kcal_mean": round(float(np.mean(gbsa_vals)), 2),
        "mmgbsa_dE_kcal_sem": round(float(np.std(gbsa_vals, ddof=1) / math.sqrt(max(1, len(gbsa_vals)))), 2),
        "elapsed_s": round(elapsed, 1),
    }
    print(f"  => {tag}: RMSD={row['backbone_rmsd_A']:.2f}A, COM_drift={row['com_drift_A']:+.2f}A, "
          f"Contacts={row['contacts_45A_mean']:.1f}+/-{row['contacts_45A_sem']:.1f} ({row['contacts_retention_pct']:.0f}%), "
          f"Hb={row['polar_hbonds_35A_mean']:.1f}, GBSA={row['mmgbsa_dE_kcal_mean']:.1f}+/-{row['mmgbsa_dE_kcal_sem']:.1f} kcal/mol | {elapsed:.0f}s",
          flush=True)
    return row


def make_figure(df: pd.DataFrame):
    plt.rcParams.update({"font.family": "DejaVu Sans", "axes.spines.top": False, "axes.spines.right": False})
    fig, axes = plt.subplots(2, 2, figsize=(13.2, 9.2), dpi=200)
    fig.patch.set_facecolor("white")

    lig_order = ["ActivinA_2B0U", "BMP10_7PPA", "BMP9_4FAO"]
    lig_labels = ["Activin A (2B0U)", "BMP10 (7PPA)", "BMP9 (4FAO)"]
    lig_colors = ["#0F766E", "#2563EB", "#B91C1C"]

    constructs = df["construct"].unique().tolist()
    x = np.arange(len(constructs))
    w = 0.25

    def bar_panel(ax, col_m, col_s, ylabel, title, hline=None):
        for i, (lig, lbl, c) in enumerate(zip(lig_order, lig_labels, lig_colors)):
            vals, errs = [], []
            for con in constructs:
                sub = df[(df["construct"] == con) & (df["ligand"] == lig)]
                vals.append(float(sub[col_m].iloc[0]) if len(sub) else 0.0)
                errs.append(float(sub[col_s].iloc[0]) if (col_s and len(sub)) else 0.0)
            ax.bar(x + (i - 1) * w, vals, width=w * 0.92, yerr=errs if col_s else None,
                   capsize=3, color=c, alpha=0.88, label=lbl)
        if hline is not None:
            ax.axhline(hline, color="#0F172A", ls="--", lw=1.0)
        ax.set_xticks(x)
        ax.set_xticklabels(constructs, fontsize=9.2, fontweight="bold")
        ax.set_ylabel(ylabel)
        ax.set_title(title, fontsize=10.3, fontweight="bold")
        ax.legend(fontsize=8.0, frameon=False)

    bar_panel(axes[0, 0], "contacts_45A_mean", "contacts_45A_sem", "Heavy-atom contacts (< 4.5 A)",
              "A. Explicit-Solvent Interface Contacts\n(Mean +/- SEM, last 80% of 400-500 ps TIP3P MD)")
    bar_panel(axes[0, 1], "polar_hbonds_35A_mean", "polar_hbonds_35A_sem", "Polar N/O pairs (< 3.5 A)",
              "B. Interfacial Polar Hydrogen-Bond Pairs\n(150 mM NaCl explicit saline trajectories)")
    bar_panel(axes[1, 0], "mmgbsa_dE_kcal_mean", "mmgbsa_dE_kcal_sem", "MM-GBSA dE (kcal/mol; more negative = tighter)",
              "C. Trajectory-Averaged AMBER14+GBn2 Energy\n(Evaluated on explicit-MD snapshots)")
    bar_panel(axes[1, 1], "com_drift_A", None, "COM separation drift (A)",
              "D. Interface Center-of-Mass Drift\n(Positive = loosening during dynamics)", hline=0.0)

    fig.suptitle(
        "Explicit-Solvent 3D MD of Follistatin (2B0U Chain D) Against Activin A, BMP10, and BMP9",
        fontsize=12.6, fontweight="bold", y=0.985, color="#0F172A",
    )
    fig.text(
        0.5, 0.008,
        "BMP10 and BMP9 superimposed onto 2B0U Activin A via conserved cystine-knot core C-alpha Kabsch alignment. Pre-relaxation clashes recorded in CSV. Wet-lab SPR remains required.",
        ha="center", fontsize=8.0, color="#475569",
    )
    fig.tight_layout(rect=[0, 0.025, 1, 0.955])
    fig.savefig(FIG / "fig6_b4_follistatin_explicit_md.png", dpi=200)
    plt.close(fig)


def main():
    t_all = time.time()
    specs = [
        # Wrist-only construct (ND + FSD1, res 1-135) — completely non-overlapping with ActRIIA knuckle
        ("FS_ND_FSD1_ActivinA", "ActivinA_2B0U", "ND+FSD1 (wrist)", 135, 500.0, 4401),
        ("FS_ND_FSD1_BMP10", "BMP10_7PPA", "ND+FSD1 (wrist)", 135, 500.0, 4402),
        ("FS_ND_FSD1_BMP9", "BMP9_4FAO", "ND+FSD1 (wrist)", 135, 500.0, 4403),
        # Full core Follistatin (ND + FSD1 + FSD2, res 1-214)
        ("FS_Core_ActivinA", "ActivinA_2B0U", "ND+FSD1+FSD2 (core)", 214, 400.0, 4404),
        ("FS_Core_BMP10", "BMP10_7PPA", "ND+FSD1+FSD2 (core)", 214, 400.0, 4405),
        ("FS_Core_BMP9", "BMP9_4FAO", "ND+FSD1+FSD2 (core)", 214, 400.0, 4406),
    ]
    rows = []
    for sp in specs:
        rows.append(run_complex_md(*sp))
        # Write incremental CSV after each run
        pd.DataFrame(rows).to_csv(RES / "b4_follistatin_2b0u_explicit_md.csv", index=False)

    df = pd.DataFrame(rows)
    make_figure(df)
    print(f"\n=== B4 COMPLETE in {(time.time()-t_all)/60:.1f} min ===", flush=True)


if __name__ == "__main__":
    main()
