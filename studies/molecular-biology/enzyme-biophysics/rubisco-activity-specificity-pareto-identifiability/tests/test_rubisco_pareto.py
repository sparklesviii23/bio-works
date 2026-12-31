#!/usr/bin/env python3
"""Pytest verification suite for rubisco-activity-specificity-pareto-identifiability."""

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
    ]
    for name in required:
        p = RESULTS / name
        assert p.exists(), f"Missing {p}"
        data = json.loads(p.read_text(encoding="utf-8"))
        _assert_finite(data, name)


def test_symbolic_theorem_residuals_zero():
    m1 = json.loads((RESULTS / "module1_symbolic_theorems.json").read_text(encoding="utf-8"))
    t1 = m1["theorem_1_markov_cycle"]
    assert t1["symbolic_residual_S"] == "0"
    assert t1["symbolic_residual_kcat"] == "0"
    assert t1["symbolic_residual_kon"] == "0"
    assert t1["symbolic_residual_kie"] == "0"
    assert t1["violations"] == 0
    assert m1["theorem_2_lfer_pareto"]["symbolic_residual_pareto"] == "0"
    assert m1["theorem_2_lfer_pareto"]["violations"] == 0
    assert m1["theorem_3_multipole_electrostatics"]["symbolic_residual_quadrupole"] == "0"


def test_empirical_and_pdb_invariants():
    m2 = json.loads((RESULTS / "module2_global_kinetics_pareto.json").read_text(encoding="utf-8"))
    assert m2["dataset_counts"]["wt_paired_vC_S_species"] >= 200
    assert m2["benchmarks"]["Galdieria_partita"]["S_CO"] == 238.0
    assert m2["models_species_level"]["M2_theorem2_saturating"]["delta_aic_vs_M1"] < 0

    m4 = json.loads((RESULTS / "module4_pdb_active_site_electrostatics.json").read_text(encoding="utf-8"))
    assert m4["n_wt_CAP_ok"] >= 16
    assert m4["dimer_complete_count"] == m4["n_wt_CAP_ok"]
    assert m4["mg_present_count"] == m4["n_wt_CAP_ok"]
    ex = {e["pdb"] for e in m4["chimera_exclusions"]}
    assert {"9Q0R", "9PVB", "9PW5"}.issubset(ex)

    m5 = json.loads((RESULTS / "module5_mutational_escape_and_design.json").read_text(encoding="utf-8"))
    assert m5["mutants_dataset_s4"]["n_paired_vC_S_mutants"] >= 60
    assert len(m5["second_shell_mc_ranking"]) >= 4


def test_artifacts_exist():
    assert (ROOT / "paper" / "rubisco_activity_specificity_pareto.pdf").exists()
    assert (ROOT / "interactive" / "explorer.html").exists()
    for i in range(1, 6):
        svgs = list((ROOT / "figures").glob(f"F{i}_*.svg"))
        pdfs = list((ROOT / "figures").glob(f"F{i}_*.pdf"))
        assert svgs and pdfs, f"Missing figure F{i}"
