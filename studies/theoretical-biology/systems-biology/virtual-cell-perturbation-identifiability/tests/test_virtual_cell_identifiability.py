"""Unit, symbolic, and empirical invariance tests for Virtual-Cell Perturbation Identifiability (v2)."""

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
        "module4_cross_lineage_and_timeseries.json",
        "module5_multimodal_priors.json",
        "module6_foundation_models_audit.json",
    ):
        p = RESULTS / fn
        assert p.exists(), f"Missing {fn}"
        _walk_finite(json.loads(p.read_text(encoding="utf-8")))


def test_theorems_1_to_5_machine_verified():
    m1 = json.loads((RESULTS / "module1_theorems_verified.json").read_text(encoding="utf-8"))
    m4 = json.loads((RESULTS / "module4_cross_lineage_and_timeseries.json").read_text(encoding="utf-8"))
    assert m1["frozen_before_real_data"] is True
    assert m1["theorem_1_rank_and_gauge"]["max_single_response_diff"] < 1e-12
    assert m1["theorem_2_bursty_crlb_fano"]["variance_inflation_2way_epistasis"] == 3
    assert m1["theorem_2_bursty_crlb_fano"]["variance_inflation_3way_epistasis"] == 7
    assert m1["theorem_4_d_optimal_submodular"]["violations"] == 0
    assert m4["theorem_5_krylov_verified"]["verified"] is True
    assert m4["theorem_5_krylov_verified"]["krylov_full_rank_at_ceil_p_over_n"] == 50


def test_empirical_priors_and_foundation_model_invariants():
    aud = json.loads((RESULTS / "input_audit.json").read_text(encoding="utf-8"))
    m4 = json.loads((RESULTS / "module4_cross_lineage_and_timeseries.json").read_text(encoding="utf-8"))
    m5 = json.loads((RESULTS / "module5_multimodal_priors.json").read_text(encoding="utf-8"))
    m6 = json.loads((RESULTS / "module6_foundation_models_audit.json").read_text(encoding="utf-8"))
    assert aud["total_qc_cells"] + m4["total_dixit_qc_cells"] > 230000
    assert m4["longitudinal_krylov_real"]["mouse_dc_0h_to_3h"]["n_shared_perts"] >= 20
    assert m5["priors_inventory"]["n_string_edges_score150"] >= 500
    assert m6["n_norman_matched_doubles_with_snr"] >= 80
    assert m6["norman_delta_vs_additive_by_snr"]["scgpt"]["high_snr_mean_delta_r2"] < 0.0
