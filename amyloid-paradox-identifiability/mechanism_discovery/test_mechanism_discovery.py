"""Automated regression and audit verification tests for Phase 2 mechanism discovery."""

from __future__ import annotations

import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent
RESULTS = ROOT / "results"
FIGURES = ROOT / "figures"


def _load(name: str) -> dict:
    p = RESULTS / name
    assert p.exists(), f"Missing result file: {p}"
    return json.loads(p.read_text())


def _assert_no_nan(obj, path: str = "") -> None:
    if isinstance(obj, float):
        assert not math.isnan(obj) and not math.isinf(obj), f"NaN/Inf at {path}"
    elif isinstance(obj, dict):
        for k, v in obj.items():
            _assert_no_nan(v, f"{path}.{k}")
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            _assert_no_nan(v, f"{path}[{i}]")


def test_all_result_jsons_present_and_finite() -> None:
    expected = [
        "prior_audit.json",
        "source_inventory.json",
        "frozen_predictions_before_test.json",
        "dlbs_results.json",
        "part_a_discovery.json",
        "part_b_discovery.json",
        "part_c_discovery.json",
        "part_d_synthesis.json",
    ]
    for fname in expected:
        _assert_no_nan(_load(fname), fname)


def test_source_inventory_sha256_integrity() -> None:
    inv = _load("source_inventory.json")
    assert len(inv["downloaded_public_files"]) >= 18
    for rec in inv["downloaded_public_files"]:
        assert len(rec["sha256"]) == 64
        assert rec["bytes"] > 0


def test_dlbs_frozen_predictions_and_audit() -> None:
    frozen = _load("frozen_predictions_before_test.json")
    res = _load("dlbs_results.json")
    assert res["provenance"] == "OBSERVED_DLBS_HUMAN"
    assert res["audit"]["n_participants_tsv"] == 464
    assert res["audit"]["longitudinal_overlap"]["paired_W2_W3_tau_PET"] == 30
    assert res["audit"]["biomarker_positivity_counts"]["W2_A_plus_T_plus"] == 2
    assert res["audit"]["biomarker_positivity_counts"]["W3_A_plus_T_plus"] == 6
    # Verify frozen prediction counts match evaluated test sets
    tasks = res["heldout_wave3_predictions"]["tasks"]
    for k in ["wave3_memory_composite", "wave3_temporal_tau_SUVR", "wave3_cortical_thickness_mm"]:
        assert len(frozen["tasks"][k]["predictions"]["M0_last_value"]) == tasks[k]["n_test"]
    # Verify ENIGMA network propagation null is recorded honestly
    net = res["enigma_network_propagation"]
    assert net["n_paired_tau_subjects"] == 30
    assert net["n_matched_bilateral_DK_regions"] == 33
    assert 0.0 <= net["leave_one_region_out_r"]["SC_vs_rewired_perm_p"] <= 1.0


def test_part_a_audit_corrections_and_invariance() -> None:
    a = _load("part_a_discovery.json")
    assert a["mayo_pet_autopsy"]["figure1_raw_autopsy_n"] == 248
    assert a["dual_model_diagnosis"]["total_assay_invariance_check_m12"]["abs_diff_total_M"] < 1e-12
    # Issue 3: true monotone lower bound is 0.0
    for sc in a["corrected_tau_integral_bounds"]["scenarios"]:
        assert sc["true_monotone_lower_bound"] == 0.0
    # Issue 2: separate-multiplier recovery is realistic (not inflated >45%)
    rec = a["corrected_model_recovery"]["designs"]
    assert rec["D1_endpoint_only"]["mean_accuracy"] < 0.05
    assert rec["D2_0_6_18_mem_regtau"]["mean_accuracy"] < 0.45
    # Sham ablation has zero error
    sham = a["paired_pathway_ablations"]["rows"][0]
    assert sham["ablation"] == "Sham_control_unchanged_M4"
    assert sham["fixed_withheld_m15_18_rmse"] == 0.0


def test_part_b_ctgov_and_competing_vascular_models() -> None:
    b = _load("part_b_discovery.json")
    assert b["ctgov_nct05738486"]["any_longitudinal_cognitive_outcome_registered"] is False
    assert b["ctgov_nct05738486"]["early_event_denominator_check_PMID_40063015"]["exact_pct"] == 58.3
    comp = b["competing_vascular_analysis"]
    assert len(comp["competing_models_holdout"]) == 5
    assert comp["frailty_without_healing_early_20pct_share"] > 0.60
    assert b["euler_lagrange_unit_check_max_err"] < 1e-4


def test_part_c_real_dlbs_hiding_and_alive_landmark() -> None:
    c = _load("part_c_discovery.json")
    dlbs_c = c["dlbs_real_human_resilience"]
    assert dlbs_c["provenance"] == "OBSERVED_DLBS_HUMAN"
    assert dlbs_c["n_3wave_lns_participants"] == 201
    # Issue 4 landmark survival fix
    ve = c["virtual_exchanges_and_corrected_benchmark"]
    assert ve["excluded_dead_before_landmark_1_5y_pct"]["test_90plus"] > 20.0
    # Separate rankings exist
    ranks = ve["separate_rankings_and_disagreement"]
    assert len(ranks["prospective_predictor_ranking_human_evidence"]) >= 4
    assert len(ranks["mechanistic_explanation_ranking"]) >= 3


def test_part_d_synthesis_and_quantitative_voi() -> None:
    d = _load("part_d_synthesis.json")
    voi = d["quantitative_voi"]
    assert len(voi["designs"]) == 6
    for row in voi["designs"]:
        ci = row["weighted_voi"]["equal_ABC"]["ci95"]
        assert ci[0] < row["weighted_voi"]["equal_ABC"]["mean"] < ci[1]


def test_figures_and_offline_lab_exist() -> None:
    figs = [
        "fig1_dlbs_human_validation",
        "fig2_mechanism_ablations_recovery",
        "fig3_vascular_competing_regret",
        "fig4_resilience_rankings_voi",
    ]
    for stem in figs:
        for ext in [".png", ".pdf"]:
            p = FIGURES / f"{stem}{ext}"
            assert p.exists() and p.stat().st_size > 10_000, f"Missing/tiny figure: {p}"
    lab = ROOT / "lab.html"
    assert lab.exists() and lab.stat().st_size > 10_000
    html = lab.read_text()
    assert "<script>" in html and "ds004856" in html
    assert "http://" not in html and "https://" not in html
