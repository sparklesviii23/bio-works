"""Automated mathematical & empirical regression tests for the Amyloid Paradox study."""

from __future__ import annotations

import json
import math
from pathlib import Path
import sys

import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
import run_amyloid_analysis as ama


def test_am1_parameter_free_ceiling_grid():
    """Verify AM1: RCS(τ; D, δ, λ) < δ τ / (2D + τ) strictly for all λ, D, τ > 0."""
    for lam in [1e-4, 0.05, 0.15, 0.35, 1.0, 3.0]:
        for D in [0.1, 1.0, 2.5, 5.0, 12.0]:
            for tau in [0.5, 1.5, 3.0, 5.0]:
                for delta in [0.25, 0.7, 1.0]:
                    val = ama.rcs_exp(lam, D, tau, delta)
                    ceil = ama.rcs_linear(D, tau, delta)
                    assert 0.0 < val < ceil <= ama.rcs_linear(D, tau, 1.0)


def test_am1_limit_as_lambda_zero():
    """Verify λ -> 0 limit converges to τ / (2D + τ)."""
    D, tau = 2.0, 1.5
    assert abs(ama.rcs_exp(1e-7, D, tau, 1.0) - ama.rcs_linear(D, tau, 1.0)) < 1e-6


def test_am2_competing_mortality_bounds():
    """Verify AM2: 0 < 1 - exp(-μL) < 1 and monotonicity in μ and L."""
    p1 = ama.asymp_death_prob(0.04, 10.0)
    p2 = ama.asymp_death_prob(0.04, 15.0)
    p3 = ama.asymp_death_prob(0.06, 15.0)
    assert 0.0 < p1 < p2 < p3 < 1.0
    assert abs(ama.asymp_death_prob(0.04, 12.0) - (1.0 - math.exp(-0.48))) < 1e-12


def test_am6_aria_tipping_points():
    """Verify AM6 exact rational tipping points for CLARITY AD and TRAILBLAZER-ALZ 2."""
    b_clarity = ama.aria_tipping_point(0.45, 0.126, 0.017)
    b_tb_all = ama.aria_tipping_point(0.70, 0.240, 0.021)
    b_tb_lm = ama.aria_tipping_point(0.67, 0.240, 0.021)
    assert abs(b_clarity - 450.0 / 109.0) < 1e-12
    assert abs(b_tb_all - 700.0 / 219.0) < 1e-12
    assert abs(b_tb_lm - 670.0 / 219.0) < 1e-12
    assert b_clarity > 4.12
    assert b_tb_all > 3.19
    assert b_tb_lm > 3.05


def test_am7_gradual_clearance_strictly_between_zero_and_one():
    """Verify AM7: gradual clearance effective fraction is strictly in (0, 1) and monotone in κ."""
    prev = 0.0
    for kappa in [0.05, 0.2, 0.5, 1.0, 2.5, 8.0]:
        eff = ama.eff_clearance_gradual(kappa, 1.5)
        assert prev < eff < 1.0
        prev = eff


def test_am8_mixed_pathology_attenuation():
    """Verify AM8 exact identity (1 - ω) * rcs_AD."""
    ad_dec, other_dec, rcs_ad = 1.2, 1.24, 0.35
    omega = other_dec / (ad_dec + other_dec)
    treat_dec = (1.0 - rcs_ad) * ad_dec + other_dec
    tot_rcs = 1.0 - treat_dec / (ad_dec + other_dec)
    assert abs(tot_rcs - (1.0 - omega) * rcs_ad) < 1e-12


def test_generated_results_and_figures_exist():
    """Verify results JSON and all 3 publication figures exist and pass sanity checks."""
    res_path = ROOT / "results" / "amyloid_analysis.json"
    assert res_path.exists()
    with open(res_path, "r", encoding="utf-8") as f:
        res = json.load(f)
    assert len(res["trials_analysis"]) == 8
    assert 0.50 < res["rosmap_non_ad_share_omega"] < 0.52
    syn = res["synthetic_am4_am5_benchmark"]
    assert syn["label"] == "SYNTHETIC_CASCADE_BENCHMARK_NOT_HUMAN_DATA"
    assert syn["max_cov_diff_cascade_vs_bystander"] < 0.05
    assert syn["max_cov_diff_cascade_vs_sink"] < 0.05
    assert syn["interventional_delta_Y_cascade"] < 0.0
    assert syn["interventional_delta_Y_bystander"] == 0.0
    assert syn["interventional_delta_Y_sink"] > 0.0
    for name in [
        "fig1_cascade_ceiling_and_trials.pdf",
        "fig2_asymptomatic_lag_and_reserve.pdf",
        "fig3_aria_tipping_and_mixed_pathology.pdf",
    ]:
        assert (ROOT / "figures" / name).exists()


def test_am9_direct_toxicity_beats_am1():
    """Verify AM9: any gamma > 0 strictly beats the AM1 ceiling."""
    for D in [1.0, 2.0, 4.0]:
        for tau in [1.0, 1.5, 3.0]:
            am1 = tau / (2.0 * D + tau)
            for gamma in [0.05, 0.3, 1.5]:
                rcs_dir = (0.5 * tau ** 2 + gamma * tau) / (D * tau + 0.5 * tau ** 2 + gamma * tau)
                assert rcs_dir > am1


def test_am11_network_relay_strictly_tighter_than_am1():
    """Verify AM11: 2-region network relay ceiling is strictly below AM1 for all D, tau > 0."""
    for D in [0.5, 1.0, 2.0, 5.0]:
        for tau in [0.5, 1.5, 3.0]:
            am1 = tau / (2.0 * D + tau)
            am11 = (tau ** 2) / (3.0 * D ** 2 + 3.0 * D * tau + tau ** 2)
            assert 0.0 < am11 < am1


def test_digital_brain_simulator_outputs():
    """Verify in-silico digital brain JSON results and figures 4-6."""
    res_path = ROOT / "results" / "digital_brain_results.json"
    assert res_path.exists()
    with open(res_path, "r", encoding="utf-8") as f:
        res = json.load(f)
    assert res["label"] == "IN_SILICO_DIGITAL_PATIENT_THEORY_REQUIRES_CLINICAL_VALIDATION"
    exp1 = res["experiment_1_direct_toxicity_sweep"]
    # Higher direct toxicity gamma strictly increases both 6-month and 18-month slowing
    assert exp1[-1]["rcs_18m"] > exp1[0]["rcs_18m"]
    assert exp1[-1]["rcs_6m"] > exp1[0]["rcs_6m"]
    # Dual amyloid + anti-tau beats anti-amyloid monotherapy
    combo = res["experiment_3_combination_therapy_early_ad"]
    assert combo["dual_amyloid_plus_tau"]["rcs_18m"] > combo["anti_amyloid_only"]["rcs_18m"]
    assert combo["dual_with_rosmap_copathology"]["rcs_18m"] < combo["dual_amyloid_plus_tau"]["rcs_18m"]
    for name in [
        "fig4_direct_toxicity_and_network_ceiling.pdf",
        "fig5_digital_patient_trajectories_and_cliff.pdf",
        "fig6_virtual_cohort_stage_and_combo.pdf",
    ]:
        assert (ROOT / "figures" / name).exists()
