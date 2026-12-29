"""Regression and mathematical verification suite for the Three Questions study."""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
RESULTS = HERE / "results"
FIGS = HERE / "figures"
sys.path.insert(0, str(HERE))

import part_a_mechanisms as pa_mod  # noqa: E402
import part_b_clearance as pb_mod  # noqa: E402


def _assert_no_nan(obj, path="root"):
    if isinstance(obj, float):
        assert math.isfinite(obj), f"Non-finite float at {path}: {obj}"
    elif isinstance(obj, dict):
        for k, v in obj.items():
            _assert_no_nan(v, f"{path}.{k}")
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            _assert_no_nan(v, f"{path}[{i}]")


def test_outputs_exist_finite_and_labeled():
    for fn in ["part_a.json", "part_b.json", "part_c.json", "trial_traceability.json", "unified_decision.json"]:
        p = RESULTS / fn
        assert p.exists(), f"Missing {p}"
        data = json.loads(p.read_text())
        assert "provenance" in data, f"Missing provenance tag in {fn}"
        _assert_no_nan(data, fn)
    for stem in ["fig1_joint_memory_tau", "fig2_benefit_risk_tradeoff", "fig3_matched_brains_before_decline"]:
        for ext in ("png", "pdf"):
            fp = FIGS / f"{stem}.{ext}"
            assert fp.exists() and fp.stat().st_size > 5000, f"Missing or tiny figure {fp}"


def test_fast_pulse_turnover_equivalence_and_break():
    puz = pa_mod.fast_pulse_turnover_puzzle(half_months=4.0)
    # Exact analytical integral equivalence (< 1e-12)
    assert puz["max_analytic_equivalence_err_on_0_1"] < 1e-12
    # Midpoint ODE equivalence during treatment
    assert puz["max_ode_err_fast_vs_pulse_on_treatment"] < 1e-3
    assert puz["max_ode_err_fast_vs_turnover_on_treatment"] < 1e-3
    # Strict divergence after withdrawal (month 36)
    pw = puz["post_withdrawal_month36"]
    assert pw["fast_tau_gap"] == 0.0
    assert pw["pulse_tau_gap"] > 0.5
    assert pw["turnover_tau_gap"] < 0.05 * pw["pulse_tau_gap"]


def test_part_a_cascade_bounds_and_confusion():
    pa = json.loads((RESULTS / "part_a.json").read_text())
    nom = pa["timing_reconciliation"]["nominal_b6_minus_b18_over_9"]
    # Point estimates for CDR-SB (FAS+ & FDA FAS) exceed pure-cascade B(6) - B(18)/9 <= 0
    assert nom["FAS_plus"] > 0.1
    assert nom["FDA_FAS"] > 0.1
    # Adding data strictly beats endpoint-only recovery
    cm = pa["confusion_matrix"]["designs"]
    assert cm["D4_plus_synaptic_biomarker"]["mean_in_class_accuracy"] > cm["D1_endpoint_only"]["mean_in_class_accuracy"]
    assert cm["D3_plus_extra_visit_12m"]["mean_in_class_accuracy"] > cm["D2_0_6_18_mem_regtau"]["mean_in_class_accuracy"]


def test_part_b_analytical_frontier_and_vascular_reversal():
    pb = json.loads((RESULTS / "part_b.json").read_text())
    # Analytical Euler-Lagrange vs SLSQP numerical optimization must agree tightly
    assert pb["max_analytical_vs_numerical_error"] < 1e-4
    # Infeasible when R < Q^2
    assert pb_mod.exact_pareto_linear(1.0, 0.9)["feasible"] is False
    # Exact boundary formula check
    r_val = 1.2
    ana = pb_mod.exact_pareto_linear(1.0, r_val)
    assert abs(ana["J_star"] - (0.5 + math.sqrt(0.2 / 12.0))) < 1e-12
    # Dynamic vascular-healing REVERSAL: gradual beats early front-loaded on peak V(t)
    early_v = pb["canonical_curves"]["early_front_loaded"]["vascular_strata"]["moderate_CAA"]["peak_V"]
    grad_v = pb["canonical_curves"]["gradual_ramp_up"]["vascular_strata"]["moderate_CAA"]["peak_V"]
    assert grad_v < early_v
    # Pure reversible model M2a gives flat benefit across equal-Q curves
    for c in pb["canonical_curves"].values():
        assert abs(c["benefits"]["M2a_reversible"] - 1.0) < 1e-3


def test_part_c_rv_nonidentifiability_and_causal_benchmark():
    pc = json.loads((RESULTS / "part_c.json").read_text())
    # Exact R/v = 4.0 invariance
    for row in pc["matched_brains"]["rv_non_identifiability_demo"]:
        assert abs(row["R"] / row["v"] - 4.0) < 1e-12
    # Pre-decline separation at t=1 yr: R, G, S match cognition closely but diverge in SV2A & sTREM2
    snap = pc["matched_brains"]["pre_decline_snapshot_1yr"]
    assert abs(snap["Person_R_high_reserve"]["PACC_at_1yr"] - snap["Person_G_microglial_response"]["PACC_at_1yr"]) < 0.08
    assert snap["Person_G_microglial_response"]["microglia_sTREM2_at_1yr"] > 0.7
    assert snap["Person_S_slow_synaptic_loss"]["microglia_sTREM2_at_1yr"] < 0.05
    assert snap["Person_S_slow_synaptic_loss"]["SV2A_at_1yr"] > snap["Person_R_high_reserve"]["SV2A_at_1yr"]
    # Competing mortality: naive KM overestimates impairment in age 90+
    assert pc["competing_risk_and_tipping_point"]["age_90plus_cr"]["km_overestimation_pts"] > 0.05
    # Dual longitudinal biomarkers beat baseline out-of-sample
    tbl = pc["biomarker_benchmark"]["table"]
    assert tbl[-1]["held_out_internal"]["r2"] > tbl[0]["held_out_internal"]["r2"] + 0.10
    assert tbl[-1]["age_90_plus"]["r2"] < tbl[-1]["held_out_internal"]["r2"]
