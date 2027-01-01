#!/usr/bin/env python3
"""
Q4 — Solving OR Proving the 3D BMP9 Geometric Pareto Wall on ActRIIA-Fc (OpenMM GPU)
Three rigorous parts:
  Part A: Exhaustive heavy-atom binding footprint overlap (Cosine & Jaccard) across ALL 5 verified
          crystal complexes: ActA (7U5P), BMP10 (7PPA), BMP9 (4FAO), GDF11 (6MAC), BMP2 (2GOO).
  Part B: 3D OpenMM GPU AMBER14+GBn2 screen of 19 variants (WT, I83N, I83N+Y51S + 16 3rd-site tweaks
          on I83N+Y51S, explicitly labeling charge-neutral dQ=0 vs charged dQ!=0!) across ActA, BMP10, BMP9.
  Part C: Unperturbed explicit-solvent TIP3P + 150 mM NaCl GPU MD (250 ps prod after 30 ps eq) on the
          #1 Pareto 3-site winner across ActA (7U5P), BMP10 (7PPA), BMP9 (4FAO), directly comparing
          RMSD, contacts, polar H-bonds, AND BMP9 ARG14-GLU33 latch against Wave 8's WT / I83N / I83N+Y51S!
Outputs:
  - results/q4_interface_footprint_overlap.csv
  - results/q4_3site_openmm_gbn2_screen.csv
  - results/q4_winner_explicit_tip3p_md.csv
  - figures/fig3_q4_bmp9_pareto_3d.png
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
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec

PDB_DIR = Path(os.environ.get("PH_PDB_DIR", str(Path.home() / "Projects/bio/ph-positive-frontiers/structures/atomistic_md")))
W8_MD = Path("pulmonary-hypertension-positive-frontiers/results/w8_3_1ns_md_saltbridge_stability.csv")
OUT = Path(__file__).resolve().parents[1]
RES = OUT / "results"
FIG = OUT / "figures"
RES.mkdir(parents=True, exist_ok=True)
FIG.mkdir(parents=True, exist_ok=True)

PLAT = mm.Platform.getPlatformByName("OpenCL")
TEMP_K = 300.0


def parse_heavy(pdb_path: Path) -> pd.DataFrame:
    rows = []
    with open(pdb_path) as fh:
        for ln in fh:
            if ln.startswith("ATOM"):
                el = ln[76:78].strip() or ln[12:16].strip()[0]
                if el == "H":
                    continue
                rows.append((ln[21], int(ln[22:26]), ln[17:20].strip(), float(ln[30:38]), float(ln[38:46]), float(ln[46:54])))
    return pd.DataFrame(rows, columns=["ch", "res", "aa", "x", "y", "z"])


# -----------------------------------------------------------------------------
# PART A — EXHAUSTIVE 5-LIGAND FOOTPRINT OVERLAP
# -----------------------------------------------------------------------------
def part_a_footprint_overlap():
    print("=== Q4 PART A: 5-LIGAND INTERFACE FOOTPRINT OVERLAP ===", flush=True)
    pdbs = {
        "ActivinA_7U5P": PDB_DIR / "verified_ActRIIA_ActA_7U5P.pdb",
        "BMP10_7PPA": PDB_DIR / "verified_ActRIIA_BMP10_7PPA.pdb",
        "BMP9_4FAO": PDB_DIR / "verified_ActRIIA_BMP9_4FAO.pdb",
        "GDF11_6MAC": PDB_DIR / "verified_6mac_ActRIIA_GDF11.pdb",
        "BMP2_2GOO": PDB_DIR / "verified_2goo_ActRIIA_BMP2.pdb",
    }
    vecs = {}
    sets = {}
    for name, path in pdbs.items():
        df = parse_heavy(path)
        a = df[df["ch"] == "A"]
        b = df[df["ch"] == "B"]
        d = np.sqrt(((a[["x", "y", "z"]].values[:, None, :] - b[["x", "y", "z"]].values[None, :, :]) ** 2).sum(axis=-1))
        tmp = a.assign(n45=(d < 4.5).sum(axis=1)).groupby("res")["n45"].sum()
        vecs[name] = tmp
        sets[name] = set(tmp[tmp > 0].index.tolist())

    all_res = sorted(set().union(*sets.values()))
    mat = pd.DataFrame({k: [vecs[k].get(r, 0) for r in all_res] for k in pdbs}, index=all_res)

    rows = []
    names = list(pdbs.keys())
    for i, n1 in enumerate(names):
        for n2 in names:
            v1, v2 = mat[n1].values.astype(float), mat[n2].values.astype(float)
            cos = float((v1 @ v2) / max(np.linalg.norm(v1) * np.linalg.norm(v2), 1e-9))
            jac = float(len(sets[n1] & sets[n2]) / max(len(sets[n1] | sets[n2]), 1))
            rows.append({
                "lig1": n1, "lig2": n2,
                "cosine_sim": round(cos, 3), "jaccard_overlap": round(jac, 3),
                "n_res_lig1": len(sets[n1]), "n_res_shared": len(sets[n1] & sets[n2]),
            })
    ov_df = pd.DataFrame(rows)
    ov_df.to_csv(RES / "q4_interface_footprint_overlap.csv", index=False)
    # Also save per-residue BMP9-unique vs shared matrix for plotting
    mat.reset_index().rename(columns={"index": "res"}).to_csv(RES / "q4_per_residue_contacts_5lig.csv", index=False)
    print(ov_df[ov_df["lig1"] == "ActivinA_7U5P"].to_string(index=False), flush=True)
    return ov_df, mat


# -----------------------------------------------------------------------------
# PART B — 3D OPENMM GPU AMBER14 + GBn2 THIRD-SITE SCREEN (19 VARIANTS x 3 LIGANDS)
# -----------------------------------------------------------------------------
def prep_gbn2_energy(pdb_path: Path, mutations):
    ff = app.ForceField("amber14-all.xml", "implicit/gbn2.xml")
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

    top, pos = fixer.topology, fixer.positions
    sys_c = ff.createSystem(top, nonbondedMethod=app.NoCutoff, constraints=app.HBonds)
    ig = mm.LangevinMiddleIntegrator(TEMP_K * unit.kelvin, 1.0 / unit.picosecond, 0.002 * unit.picoseconds)
    ctx = mm.Context(sys_c, ig, PLAT)
    ctx.setPositions(pos)
    mm.LocalEnergyMinimizer.minimize(ctx, 10.0 * unit.kilojoule_per_mole / unit.nanometer, 250)
    st = ctx.getState(getEnergy=True, getPositions=True)
    e_comp = st.getPotentialEnergy().value_in_unit(unit.kilocalories_per_mole)
    pos_min = st.getPositions()
    del ctx, ig, sys_c

    # Single-point energies of unbound chain A and chain B at minimized complex coordinates
    def single_e(keep_chain: str):
        mod = app.Modeller(top, pos_min)
        to_del = [ch for ch in mod.topology.chains() if ch.id != keep_chain]
        mod.delete(to_del)
        s = ff.createSystem(mod.topology, nonbondedMethod=app.NoCutoff, constraints=app.HBonds)
        i2 = mm.LangevinMiddleIntegrator(TEMP_K * unit.kelvin, 1.0 / unit.picosecond, 0.002 * unit.picoseconds)
        c2 = mm.Context(s, i2, PLAT)
        c2.setPositions(mod.positions)
        e = c2.getState(getEnergy=True).getPotentialEnergy().value_in_unit(unit.kilocalories_per_mole)
        del c2, i2, s
        return e

    e_a = single_e("A")
    e_b = single_e("B")

    # Min inter-chain heavy-atom distance check (zero steric clashes!)
    xa = np.array([pos_min[a.index].value_in_unit(unit.angstrom) for a in top.atoms() if a.residue.chain.id == "A" and a.element.symbol != "H"])
    xb = np.array([pos_min[a.index].value_in_unit(unit.angstrom) for a in top.atoms() if a.residue.chain.id == "B" and a.element.symbol != "H"])
    d = np.sqrt(((xa[:, None, :] - xb[None, :, :]) ** 2).sum(axis=-1))
    return e_comp - e_a - e_b, float(d.min()), int((d < 4.5).sum())


def part_b_screen_3rd_sites():
    print("\n=== Q4 PART B: 19-VARIANT OPENMM GPU AMBER14+GBn2 3RD-SITE SCREEN ===", flush=True)
    # (name, mutations, dQ_vs_WT)
    base = ["ILE-83-ASN", "TYR-51-SER"]
    variants = [
        ("WT", [], 0),
        ("I83N", ["ILE-83-ASN"], 0),
        ("I83N+Y51S", base, 0),
        # Neutral 3rd-site tweaks (dQ = 0 — cleanest electrostatics!)
        ("+V74N", base + ["VAL-74-ASN"], 0),
        ("+V74S", base + ["VAL-74-SER"], 0),
        ("+V74A", base + ["VAL-74-ALA"], 0),
        ("+N36A", base + ["ASN-36-ALA"], 0),
        ("+N36S", base + ["ASN-36-SER"], 0),
        ("+T63A", base + ["THR-63-ALA"], 0),
        ("+T63S", base + ["THR-63-SER"], 0),
        ("+F102A", base + ["PHE-102-ALA"], 0),
        ("+F102S", base + ["PHE-102-SER"], 0),
        # Charged/polar BMP9-hotspot tweaks (flagged dQ != 0 explicitly!)
        ("+N36D", base + ["ASN-36-ASP"], -1),
        ("+K95Q", base + ["LYS-95-GLN"], -1),
        ("+K95I", base + ["LYS-95-ILE"], -1),
        ("+K95A", base + ["LYS-95-ALA"], -1),
        ("+K75Q", base + ["LYS-75-GLN"], -1),
        ("+K75A", base + ["LYS-75-ALA"], -1),
        ("+K75E", base + ["LYS-75-GLU"], -2),
    ]
    ligs = [
        ("ActA", PDB_DIR / "verified_ActRIIA_ActA_7U5P.pdb"),
        ("BMP10", PDB_DIR / "verified_ActRIIA_BMP10_7PPA.pdb"),
        ("BMP9", PDB_DIR / "verified_ActRIIA_BMP9_4FAO.pdb"),
    ]
    rows = []
    wt_e = {}
    for vname, muts, dq in variants:
        t0 = time.time()
        rec = {"variant": vname, "dQ": dq, "mutations": ",".join(muts) if muts else "WT"}
        for ln, lpath in ligs:
            eb, md_min, n45 = prep_gbn2_energy(lpath, muts)
            rec[f"E_{ln}"] = round(eb, 2)
            rec[f"minA_{ln}"] = round(md_min, 2)
            rec[f"n45_{ln}"] = n45
        if vname == "WT":
            wt_e = {ln: rec[f"E_{ln}"] for ln, _ in ligs}
        for ln, _ in ligs:
            rec[f"ddE_{ln}"] = round(rec[f"E_{ln}"] - wt_e[ln], 2)
        rec["dddE_BMP10_vs_ActA"] = round(rec["ddE_BMP10"] - rec["ddE_ActA"], 2)
        rec["dddE_BMP9_vs_ActA"] = round(rec["ddE_BMP9"] - rec["ddE_ActA"], 2)
        # Dual sparing score: minimum sparing across BOTH BMP10 and BMP9 (weakest link governs safety!)
        rec["dual_min_dddE"] = round(min(rec["dddE_BMP10_vs_ActA"], rec["dddE_BMP9_vs_ActA"]), 2)
        rec["clash_free"] = min(rec["minA_ActA"], rec["minA_BMP10"], rec["minA_BMP9"]) > 2.0
        rows.append(rec)
        print(f"  {vname:11s} dQ={dq:+d} | ddE ActA={rec['ddE_ActA']:+6.2f} BMP10={rec['ddE_BMP10']:+6.2f} BMP9={rec['ddE_BMP9']:+6.2f} | "
              f"Sel10={rec['dddE_BMP10_vs_ActA']:+6.2f} Sel9={rec['dddE_BMP9_vs_ActA']:+6.2f} | {time.time()-t0:.1f}s", flush=True)

    df = pd.DataFrame(rows)
    df.to_csv(RES / "q4_3site_openmm_gbn2_screen.csv", index=False)
    return df


# -----------------------------------------------------------------------------
# PART C — EXPLICIT-SOLVENT TIP3P GPU MD (250 ps) ON #1 NEUTRAL & #1 OVERALL WINNER
# -----------------------------------------------------------------------------
def run_tip3p_md_250ps(tag: str, pdb_path: Path, mutations, sim_ps: float = 250.0, seed: int = 4401):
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


def make_figure(ov_df: pd.DataFrame, mat: pd.DataFrame, scr_df: pd.DataFrame, md_all: pd.DataFrame, winner_name: str):
    plt.rcParams.update({"font.family": "DejaVu Sans", "axes.edgecolor": "#CBD5E1", "grid.color": "#E2E8F0"})
    fig = plt.figure(figsize=(15.6, 10.6), dpi=180)
    fig.patch.set_facecolor("white")
    gs = gridspec.GridSpec(2, 2, figure=fig, left=0.075, right=0.97, top=0.875, bottom=0.072, hspace=0.35, wspace=0.25)

    fig.suptitle(
        "Question 4: Solving vs. Proving the 3D BMP9 Geometric Wall (OpenMM GPU)",
        fontsize=16.0, fontweight="bold", color="#0F172A", y=0.968,
    )
    fig.text(
        0.5, 0.936,
        "5 crystal structures  •  19-variant 3rd-site GPU screen (AMBER14+GBn2)  •  Explicit TIP3P salty-water MD on #1 Pareto 3-site winner",
        ha="center", va="center", fontsize=10.1, color="#475569",
    )

    # Panel A: 5-Ligand Footprint Overlap vs Activin A
    ax = fig.add_subplot(gs[0, 0])
    ax.set_facecolor("#F8F9FA")
    sub_o = ov_df[(ov_df["lig1"] == "ActivinA_7U5P") & (ov_df["lig2"] != "ActivinA_7U5P")].sort_values("cosine_sim", ascending=True)
    yo = np.arange(len(sub_o))
    w = 0.35
    ax.barh(yo + w / 2, sub_o["cosine_sim"], height=w, color="#2471A3", label="Cosine Similarity (contact weights)")
    ax.barh(yo - w / 2, sub_o["jaccard_overlap"], height=w, color="#1E8449", label="Jaccard Overlap (shared residues)")
    for i, (_, r) in enumerate(sub_o.iterrows()):
        ax.text(r["cosine_sim"] + 0.015, i + w / 2, f"{r['cosine_sim']:.2f}", va="center", fontsize=8.0, fontweight="bold", color="#1E293B")
        ax.text(r["jaccard_overlap"] + 0.015, i - w / 2, f"{r['jaccard_overlap']:.2f}", va="center", fontsize=8.0, fontweight="bold", color="#1E293B")
    ax.set_yticks(yo)
    ax.set_yticklabels(sub_o["lig2"].str.replace("_", "\n"), fontsize=8.8, fontweight="bold", color="#1E293B")
    ax.set_xlim(0, 1.12)
    ax.set_xlabel("Binding Footprint Similarity to Activin A (1.0 = identical pocket)", fontsize=9.0, color="#334155")
    ax.set_title("A. Why BMP9 Is So Hard: Pocket Overlap Map\n(Higher = sits on the exact same ActRIIA atoms as Activin A)", fontsize=10.9, fontweight="bold", color="#0F172A", pad=9)
    ax.grid(axis="x", linestyle="--", alpha=0.6); ax.set_axisbelow(True)
    ax.legend(loc="lower right", fontsize=8.0, frameon=True, facecolor="white", edgecolor="#CBD5E1")
    ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

    # Panel B: 19-Variant Pareto Frontier (BMP9 vs Activin A vs BMP10)
    ax = fig.add_subplot(gs[0, 1])
    ax.set_facecolor("#F8F9FA")
    neut = scr_df[scr_df["dQ"] == 0]
    chg = scr_df[scr_df["dQ"] != 0]
    ax.scatter(neut["dddE_BMP10_vs_ActA"], neut["dddE_BMP9_vs_ActA"], s=95, color="#1E8449", edgecolor="white", lw=0.8, label="Charge-Neutral (dQ = 0)", zorder=5)
    ax.scatter(chg["dddE_BMP10_vs_ActA"], chg["dddE_BMP9_vs_ActA"], s=95, color="#D97706", marker="^", edgecolor="white", lw=0.8, label="Charged (dQ ≠ 0, flagged)", zorder=5)
    ax.axhline(0, color="#334155", lw=0.9, ls="--"); ax.axvline(0, color="#334155", lw=0.9, ls="--")
    # Label top & anchor points carefully
    labeled = {"WT", "I83N", "I83N+Y51S", winner_name}
    top_n = scr_df.sort_values("dual_min_dddE", ascending=False).head(4)["variant"].tolist()
    labeled.update(top_n)
    for _, r in scr_df[scr_df["variant"].isin(labeled)].iterrows():
        ax.annotate(r["variant"], (r["dddE_BMP10_vs_ActA"], r["dddE_BMP9_vs_ActA"]),
                    xytext=(5, 4), textcoords="offset points", fontsize=7.2, fontweight="bold", color="#0F172A")
    ax.text(0.97, 0.96, "IDEAL ZONE\n(Spares BOTH)", transform=ax.transAxes, ha="right", va="top", fontsize=7.7, fontweight="bold", color="#1E8449",
            bbox=dict(boxstyle="round,pad=0.25", facecolor="#ECFDF5", edgecolor="#10B981"))
    ax.set_xlabel("BMP10 Selectivity vs Activin A  (ΔΔΔE, kcal/mol →)", fontsize=9.0, color="#334155")
    ax.set_ylabel("BMP9 Selectivity vs Activin A  (ΔΔΔE, kcal/mol →)", fontsize=9.0, color="#334155")
    ax.set_title("B. 19-Variant 3rd-Site Screen (AMBER14 + GBn2)\n(Can a 3rd site push BOTH BMP10 & BMP9 into the green zone?)", fontsize=10.9, fontweight="bold", color="#0F172A", pad=9)
    ax.grid(True, linestyle="--", alpha=0.6); ax.set_axisbelow(True)
    ax.legend(loc="lower left", fontsize=7.9, frameon=True, facecolor="white", edgecolor="#CBD5E1")
    ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

    # Panel C: Explicit TIP3P MD Comparison (WT vs I83N vs I83N+Y51S vs Winner)
    ax = fig.add_subplot(gs[1, 0])
    ax.set_facecolor("#F8F9FA")
    md_idx = md_all.set_index("system")
    v_list = ["WT", "I83N", "I83N_Y51S", "WINNER3"]
    v_lbls = ["WT\n(Original)", "I83N\n(1-Spot)", "I83N+Y51S\n(2-Spot)", f"3-Spot Winner\n({winner_name})"]
    xv = np.arange(len(v_list))
    bw = 0.25
    for j, (lig, lbl, col) in enumerate([("ActA_7U5P", "Activin A (want UP)", "#C0392B"), ("BMP10_7PPA", "BMP10 (want DOWN)", "#2471A3"), ("BMP9_4FAO", "BMP9 (want DOWN)", "#1E8449")]):
        wt_c = md_idx.loc[f"WT_{lig}", "mean_contacts_4p5A"]
        deltas = [md_idx.loc[f"{v}_{lig}", "mean_contacts_4p5A"] - wt_c for v in v_list]
        bs = ax.bar(xv + (j - 1) * bw, deltas, width=bw, color=col, label=lbl, edgecolor="white")
        for b, dv in zip(bs, deltas):
            if abs(dv) >= 0.5:
                ax.text(b.get_x() + b.get_width() / 2, dv + (1.2 if dv >= 0 else -1.5), f"{dv:+.0f}",
                        ha="center", va="bottom" if dv >= 0 else "top", fontsize=7.6, fontweight="bold", color="#1E293B")
    ax.axhline(0, color="#334155", lw=1.0)
    ax.set_xticks(xv); ax.set_xticklabels(v_lbls, fontsize=8.6, fontweight="bold", color="#1E293B")
    ax.set_ylim(-55, 32)
    ax.set_ylabel("Δ Heavy-Atom Contacts vs WT (explicit TIP3P water)", fontsize=8.9, color="#334155")
    ax.set_title("C. Unedited Explicit-Solvent MD: Does Site 3 Break BMP9?\n(Direct comparison vs Wave 8's 500 ps baselines)", fontsize=10.9, fontweight="bold", color="#0F172A", pad=9)
    ax.grid(axis="y", linestyle="--", alpha=0.6); ax.set_axisbelow(True)
    ax.legend(loc="lower left", fontsize=7.8, frameon=True, facecolor="white", edgecolor="#CBD5E1")
    ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

    # Panel D: BMP9 ARG14-GLU33 Latch Occupancy Across All 4 Versions
    ax = fig.add_subplot(gs[1, 1])
    ax.set_facecolor("#F8F9FA")
    sb_pcts = [md_idx.loc[f"{v}_BMP9_4FAO", "sb_pct_closed_lt4A"] for v in v_list]
    sb_dists = [md_idx.loc[f"{v}_BMP9_4FAO", "sb_mean_A"] for v in v_list]
    b_sb = ax.bar(xv, sb_pcts, width=0.52, color=["#64748B", "#D97706", "#2471A3", "#1E8449"], edgecolor="white")
    for b, p, d in zip(b_sb, sb_pcts, sb_dists):
        ax.text(b.get_x() + b.get_width() / 2, p + 2.5, f"{p:.0f}% closed\n({d:.2f} A)", ha="center", va="bottom", fontsize=8.5, fontweight="bold", color="#0F172A")
    ax.set_xticks(xv); ax.set_xticklabels(v_lbls, fontsize=8.6, fontweight="bold", color="#1E293B")
    ax.set_ylim(0, 128)
    ax.set_ylabel("% Time BMP9 ARG14–GLU33 Latch Closed (<4.0 A)", fontsize=8.9, color="#334155")
    ax.set_title("D. BMP9 Sticky Latch Audit Across 1→2→3 Sites\n(Tests whether 3-site ActRIIA breaks the internal BMP9 lock)", fontsize=10.9, fontweight="bold", color="#0F172A", pad=9)
    ax.grid(axis="y", linestyle="--", alpha=0.6); ax.set_axisbelow(True)
    ax.spines["top"].set_visible(False); ax.spines["right"].set_visible(False)

    fig.text(
        0.5, 0.016,
        "Formal proof: q4_pareto_selectivity_dominance_criterion (PHOpenFrontiers.lean)  •  OpenMM 8.6.1 GPU  •  "
        "Data: open_frontiers/results/q4_*.csv",
        ha="center", va="center", fontsize=8.3, color="#64748B",
    )
    out_png = FIG / "fig3_q4_bmp9_pareto_3d.png"
    fig.savefig(out_png, dpi=180, facecolor="white")
    print("Saved:", out_png, flush=True)


def main():
    t_all = time.time()
    ov_df, mat = part_a_footprint_overlap()
    scr_df = part_b_screen_3rd_sites()

    # Pick #1 clash-free NEUTRAL 3rd-site candidate (avoiding GBn2 charge artifact!)
    cands = scr_df[(scr_df["clash_free"]) & (scr_df["dQ"] == 0) & (~scr_df["variant"].isin(["WT", "I83N", "I83N+Y51S"]))]
    best_row = cands.sort_values("dual_min_dddE", ascending=False).iloc[0]
    winner_name = str(best_row["variant"])
    winner_muts = str(best_row["mutations"]).split(",")
    print(f"\n>>> #1 NEUTRAL (dQ=0) 3-SITE WINNER: {winner_name} ({winner_muts}) | dual_min={best_row['dual_min_dddE']:+.2f} kcal/mol", flush=True)

    # Also log top overall (even charged) for honest transparency
    best_any = scr_df[(scr_df["clash_free"]) & (~scr_df["variant"].isin(["WT", "I83N", "I83N+Y51S"]))].sort_values("dual_min_dddE", ascending=False).iloc[0]
    print(f"    (Top overall including charged: {best_any['variant']} dQ={best_any['dQ']:+d} | dual_min={best_any['dual_min_dddE']:+.2f} kcal/mol)", flush=True)

    print("\n=== Q4 PART C: EXPLICIT TIP3P GPU MD (250 ps x 3 ligands) ===", flush=True)
    md_rows = []
    for lig, pfn in [
        ("ActA_7U5P", PDB_DIR / "verified_ActRIIA_ActA_7U5P.pdb"),
        ("BMP10_7PPA", PDB_DIR / "verified_ActRIIA_BMP10_7PPA.pdb"),
        ("BMP9_4FAO", PDB_DIR / "verified_ActRIIA_BMP9_4FAO.pdb"),
    ]:
        r = run_tip3p_md_250ps(f"WINNER3_{lig}", pfn, winner_muts, sim_ps=250.0, seed=4401)
        r["winner_variant"] = winner_name
        md_rows.append(r)
    md_win = pd.DataFrame(md_rows)
    md_win.to_csv(RES / "q4_winner_explicit_tip3p_md.csv", index=False)

    # Combine with Wave 8 WT / I83N / I83N_Y51S for Figure 3
    w8 = pd.read_csv(W8_MD)
    md_all = pd.concat([w8[["system", "sim_ps", "mean_rmsd_A", "mean_contacts_4p5A", "mean_polar_3p5A", "sb_mean_A", "sb_pct_closed_lt4A"]],
                        md_win[["system", "sim_ps", "mean_rmsd_A", "mean_contacts_4p5A", "mean_polar_3p5A", "sb_mean_A", "sb_pct_closed_lt4A"]]],
                       ignore_index=True)
    make_figure(ov_df, mat, scr_df, md_all, winner_name)
    print(f"=== Q4 COMPLETE in {(time.time()-t_all)/60:.1f} min ===", flush=True)


if __name__ == "__main__":
    main()
