#!/usr/bin/env python3
"""Pytest verification suite for rubisco-activity-specificity-pareto-identifiability (v3)."""

from __future__ import annotations

import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"


def _assert_finite(obj, path="root"):
    if isinstance(obj, dict):
        for k, v in obj.items():
            _assert_finite(v, f"{path}.{k}")
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            _assert_finite(v, f"{path}[{i}]")
    elif isinstance(obj, float):
        assert math.isfinite(obj), f"Non-finite float at {path}: {obj}"


def test_all_results_finite_and_present():
    required = [
        "module1_symbolic_theorems.json",
        "module2_global_kinetics_pareto.json",
        "module3_kie_cabp_thermodynamics.json",
        "module4_pdb_active_site_electrostatics.json",
        "module5_mutational_escape_and_design.json",
        "module6_spin_loop6_leaf_theorems.json",
        "module7_dms_loop6_and_monopole.json",
        "module8_sequence_design_blueprint.json",
    ]
    for name in required:
        p = RESULTS / name
        assert p.exists(), f"Missing {p}"
        data = json.loads(p.read_text(encoding="utf-8"))
        _assert_finite(data, name)


def test_all_eight_symbolic_theorems_zero_residual():
    m1 = json.loads((RESULTS / "module1_symbolic_theorems.json").read_text(encoding="utf-8"))
    t1 = m1["theorem_1_markov_cycle"]
    assert t1["symbolic_residual_S"] == "0"
    assert t1["symbolic_residual_kcat"] == "0"
    assert t1["symbolic_residual_kie_rev"] == "0"
    assert t1["symbolic_residual_kie_fwd"] == "0"
    assert m1["theorem_2_lfer_pareto"]["symbolic_residual_pareto"] == "0"
    assert m1["theorem_3_multipole_electrostatics"]["symbolic_residual_quadrupole"] == "0"
    m6 = json.loads((RESULTS / "module6_spin_loop6_leaf_theorems.json").read_text(encoding="utf-8"))
    t6 = m6["theorem_6_spin_marcus_decoupling"]
    assert t6["symbolic_residual_covar_slope"] == "0"
    assert t6["symbolic_residual_dlnO_dPhi"] == "0"
    assert t6["symbolic_residual_dlnO_dE_coo"] == "0"
    assert t6["symbolic_residual_enol_covar"] == "0"
    assert m6["theorem_7_loop6_gating"]["symbolic_residual_dln_k"] == "0"
    assert m6["theorem_7_loop6_gating"]["violations"] == 0
    assert m6["theorem_8_farquhar_leaf_bound"]["symbolic_residual_KC_max"] == "0"


def test_hostile_audit_invariants():
    # Strict 25C filtering & binomial sensitivity check
    m2 = json.loads((RESULTS / "module2_global_kinetics_pareto.json").read_text(encoding="utf-8"))
    assert m2["dataset_counts"]["excluded_non_25C_count"] == 4
    assert m2["dataset_counts"]["wt_paired_vC_S_species"] == 209
    assert m2["dataset_counts"]["wt_strict_binomial_species"] < 209
    assert m2["models_species_level"]["M2_theorem2_saturating"]["delta_aic_vs_M1"] < 0

    # 1RBL excluded from carbamylated electrostatic regressions
    m4 = json.loads((RESULTS / "module4_pdb_active_site_electrostatics.json").read_text(encoding="utf-8"))
    assert m4["dimer_complete_count"] == m4["n_wt_CAP_ok"] == 18
    assert {"9Q0R", "9PVB", "9PW5"}.issubset({e["pdb"] for e in m4["chimera_exclusions"]})
    assert "1RBL" in {e["pdb"] for e in m4["non_carbamylated_exclusions"]}
    assert m4["n_carbamylated_regression_panel"] == 14
    assert m4["loocv_zero_fit_ridge_log10_S"]["r2_loocv"] > 0.40

    # DMS alignment & 1RBL exclusion in Module 7
    m7 = json.loads((RESULTS / "module7_dms_loop6_and_monopole.json").read_text(encoding="utf-8"))
    assert m7["prywes2025_dms_validation"]["alignment_9I27"]["identity_pct"] == 100.0
    assert "1RBL" in m7["loop6_and_monopole_analysis"]["excluded_non_carbamylated"]

    # Module 8: NO wild-type PRO or GLY mutations allowed anywhere
    m8 = json.loads((RESULTS / "module8_sequence_design_blueprint.json").read_text(encoding="utf-8"))
    for pdb, sc in m8["scaffolds"].items():
        for x in sc["top15_single_mutants"]:
            wt_aa = x["mutation"].split(":")[1][0]
            assert wt_aa not in ("P", "G"), f"Forbidden WT {wt_aa} mutation {x['mutation']} in {pdb}"
            assert "subunit_role" in x and "classification" in x


def test_all_artifacts_exist():
    assert (ROOT / "paper" / "rubisco_activity_specificity_pareto.pdf").exists()
    assert (ROOT / "interactive" / "explorer.html").exists()
    for i in range(1, 9):
        assert list((ROOT / "figures").glob(f"F{i}_*.svg")), f"Missing F{i} SVG"
        assert list((ROOT / "figures").glob(f"F{i}_*.pdf")), f"Missing F{i} PDF"
