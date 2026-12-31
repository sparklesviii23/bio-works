"""Unit, symbolic, and empirical invariance tests for Virtual-Cell Perturbation Identifiability."""

from __future__ import annotations

import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"


def _walk_finite(obj):
    if isinstance(obj, float):
        assert math.isfinite(obj), f"Non-finite float: {obj}"
    elif isinstance(obj, dict):
        for v in obj.values():
            _walk_finite(v)
    elif isinstance(obj, list):
        for v in obj:
            _walk_finite(v)


def test_all_results_finite_and_present():
    for fn in (
        "input_audit.json",
        "module1_theorems_verified.json",
        "module2_empirical_wall.json",
        "module3_optimal_design.json",
    ):
        p = RESULTS / fn
        assert p.exists(), f"Missing {fn}"
        _walk_finite(json.loads(p.read_text(encoding="utf-8")))


def test_theorems_1_to_4_machine_verified():
    m1 = json.loads((RESULTS / "module1_theorems_verified.json").read_text(encoding="utf-8"))
    assert m1["frozen_before_real_data"] is True
    assert m1["theorem_1_rank_and_gauge"]["verified"] is True
    assert m1["theorem_1_rank_and_gauge"]["max_single_response_diff"] < 1e-12
    assert m1["theorem_2_bursty_crlb_fano"]["variance_inflation_2way_epistasis"] == 3
    assert m1["theorem_2_bursty_crlb_fano"]["variance_inflation_3way_epistasis"] == 7
    assert m1["theorem_3_crossover_and_bbp"]["verified"] is True
    assert m1["theorem_4_d_optimal_submodular"]["violations"] == 0


def test_empirical_and_design_invariants():
    aud = json.loads((RESULTS / "input_audit.json").read_text(encoding="utf-8"))
    m2 = json.loads((RESULTS / "module2_empirical_wall.json").read_text(encoding="utf-8"))
    m3 = json.loads((RESULTS / "module3_optimal_design.json").read_text(encoding="utf-8"))
    assert aud["datasets"]["norman2019"]["n_doubles"] >= 80
    assert aud["datasets"]["adamson2016_epistasis"]["n_triples"] == 1
    assert m2["norman2019"]["bursting_dropout_audit"]["nb_dropout_mae"] < m2["norman2019"]["bursting_dropout_audit"]["poisson_dropout_mae"]
    assert m3["frozen_design_zero_leakage"] is True
    assert m3["mc_500_cell_savings"]["a_opt_variance_reduction_factor"] > 1.0
