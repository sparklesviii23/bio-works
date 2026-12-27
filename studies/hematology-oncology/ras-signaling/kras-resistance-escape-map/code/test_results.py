#!/usr/bin/env python3
"""
test_results.py
Independent, offline regression test suite verifying all published tables,
formal Lean 4 axiom logs, ablation bounds, quantitative benchmarks, OpenMM
conformational validation, minimax hazard reductions, and base-editor blind spots
for the KRAS Resistance Escape Map study.

Usage:
    python3 code/test_results.py
"""
import csv
import re
import unittest
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent


def read_csv(rel_path: str):
    with (BASE / rel_path).open(newline="") as fh:
        return list(csv.DictReader(fh))


class TestKrasStudyIntegrity(unittest.TestCase):
    def test_lean4_axioms(self):
        log_path = BASE / "proofs" / "lean.log"
        lines = [l.strip() for l in log_path.read_text().splitlines() if l.strip()]
        self.assertEqual(len(lines), 10, "Expected exactly 10 verified Lean 4 theorems")
        allowed = {"propext", "Classical.choice", "Quot.sound"}
        for line in lines:
            self.assertIn("depends on axioms:", line)
            axioms = set(re.findall(r"[\w.]+", line.split(":")[-1]))
            self.assertLessEqual(axioms, allowed, f"Unexpected axiom in: {line}")

    def test_physics_atlas_and_benchmark_sizes(self):
        atlas = read_csv("results/physics/kras_4state_physics_all.csv")
        self.assertEqual(len(atlas), 1729, "Expected 91 positions x 19 substitutions = 1,729 rows")
        bench = read_csv("results/physics/kras_65pair_drug_validation.csv")
        self.assertEqual(len(bench), 65, "Expected 65 benchmark mutant-drug pairs")

    def test_raf1_envelope_law(self):
        env = {r["drug"]: r for r in read_csv("results/structure/kras_raf1_envelope_overhang.csv")}
        for s2 in ("Sotorasib", "Adagrasib", "Divarasib", "MRTX1133_GDP", "MRTX1133_GTP"):
            self.assertEqual(float(env[s2]["frac_composite_inside_RAF1_3.5A"]), 0.0)
        for tc in ("RMC-6236", "RMC-6291"):
            self.assertGreater(float(env[tc]["frac_composite_inside_RAF1_3.5A"]), 0.20)

    def test_ablation_and_stratified_aurocs(self):
        ab = {(r["ablation"], r["subset"]): float(r["AUROC"])
              for r in read_csv("results/final/zero_fit_ablation_audit.csv")}
        self.assertGreater(ab[("A_Pure_3D_Structure_Only", "Pocket_only_no_cycling")], 0.90)
        self.assertGreater(ab[("A_Pure_3D_Structure_Only", "Within_SwitchII_pocket_selectivity")], 0.88)
        self.assertGreater(ab[("B_3D_plus_Kinetic_Formula_no_DMS", "All_65_pairs")], 0.92)
        self.assertAlmostEqual(ab[("C_Full_4State_with_Weng_DMS", "All_65_pairs")], 0.9497, delta=0.002)

    def test_quantitative_continuous_benchmarks(self):
        qb = {r["benchmark"]: r for r in read_csv("results/final/quantitative_continuous_benchmarks.csv")}
        self.assertEqual(int(qb["Weng2024_Folding_ddG"]["n"]), 1654)
        self.assertGreater(float(qb["Weng2024_Folding_ddG"]["pearson_r"]), 0.20)
        self.assertGreater(float(qb["Weng2024_RAF1_Interface_ddG"]["spearman_rho"]), 0.20)
        self.assertLess(float(qb["Weng2024_DARPin_K27_vs_K55_CyclingShift"]["p_value"]), 0.02)
        self.assertGreater(float(qb["Weiss2022_PMC9394399_BaF3_GI50_Sotorasib"]["spearman_rho"]), 0.70)

    def test_minimax_and_blindspot(self):
        pairs = {(r["drug_A"], r["drug_B"]): r for r in read_csv("results/final/minimax_two_drug_combinations.csv")}
        self.assertEqual(len(pairs), 15)
        self.assertGreater(float(pairs[("Sotorasib", "RMC-6291")]["hazard_reduction_pct_vs_best_mono"]), 95.0)
        self.assertGreater(float(pairs[("Sotorasib", "RMC-6236")]["hazard_reduction_pct_vs_best_mono"]), 90.0)
        self.assertGreater(float(pairs[("MRTX1133", "RMC-6236")]["hazard_reduction_pct_vs_best_mono"]), 80.0)
        self.assertLess(float(pairs[("Adagrasib", "Divarasib")]["hazard_reduction_pct_vs_best_mono"]), 15.0)

        mono = read_csv("results/final/monotherapy_escape_blindspot.csv")
        self.assertEqual(len(mono), 6)
        for r in mono:
            self.assertGreater(float(r["pct_tv_blind"]), 65.0)

    def test_hostile_sensitivity_sweep(self):
        sweep = read_csv("results/final/hostile_sensitivity_sweep.csv")
        self.assertEqual(len(sweep), 27)
        aurocs = [float(r["global_AUROC"]) for r in sweep]
        self.assertGreaterEqual(min(aurocs), 0.93)

    def test_openmm_conformational_validation(self):
        omm_path = BASE / "results" / "final" / "openmm_conformational_validation.csv"
        self.assertTrue(omm_path.exists(), "OpenMM conformational validation CSV missing")
        rows = read_csv("results/final/openmm_conformational_validation.csv")
        self.assertEqual(len(rows), 40, "Expected 4 complexes x 10 variants = 40 OpenMM runs")
        for r in rows:
            self.assertGreaterEqual(float(r["sw2_ca_rmsd_A"]), 0.0)
            self.assertLess(float(r["sw2_ca_rmsd_A"]), 5.0)


if __name__ == "__main__":
    unittest.main()
