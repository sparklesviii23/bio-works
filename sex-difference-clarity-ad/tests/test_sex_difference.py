"""Automated verification suite for the CLARITY AD sex-difference investigation."""

from __future__ import annotations

import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
RES = ROOT / "results" / "sex_difference_results.json"
FIG_PNG = ROOT / "figures" / "fig_sex_difference_mystery.png"
FIG_PDF = ROOT / "figures" / "fig_sex_difference_mystery.pdf"


def test_outputs_and_provenance():
    assert RES.exists()
    assert FIG_PNG.exists() and FIG_PNG.stat().st_size > 5000
    assert FIG_PDF.exists() and FIG_PDF.stat().st_size > 5000
    d = json.loads(RES.read_text())
    assert d["observed_fda_table11"]["provenance"] == "OBSERVED_PUBLISHED_SUMMARY"
    assert d["linear_vs_nonlinear_proof"]["provenance"] == "INFERRED_BOUND"
    assert d["virtual_screening_experiment"]["provenance"] == "SYNTHETIC_DIGITAL_BRAIN_NOT_HUMAN_DATA"


def test_fda_table11_math():
    d = json.loads(RES.read_text())["observed_fda_table11"]["male_minus_female"]
    assert abs(d["diff"] - 0.5343) < 1e-4
    assert abs(d["z_stat"] - 2.404) < 0.01
    assert 0.015 < d["p_two_sided"] < 0.017


def test_linear_am1_invariance_theorem():
    thm = json.loads(RES.read_text())["linear_vs_nonlinear_proof"]
    # Exact mathematical invariance of absolute benefit to baseline tau T0 in linear AM1
    assert thm["linear_am1_abs_spread_across_12x_T0"] < 1e-11
    # Nonlinear AM10 requires very high saturation fraction to cut benefit by 74% alone
    assert thm["required_female_T0_over_K_if_male_is_0_25"] >= 0.75


def test_screening_gate_direction():
    sc = {r["scenario"]: r for r in json.loads(RES.read_text())["virtual_screening_experiment"]["scenarios"]}
    # Verbal memory gate creates larger female tau shift & larger M-F benefit gap than tau-PET-capped gate
    assert sc["CLARITY_gate_equal_clearance"]["tau_shift_F_minus_M"] > sc["TB2_low_med_tau_stratified"]["tau_shift_F_minus_M"]
    assert sc["CLARITY_gate_equal_clearance"]["abs_gap_M_minus_F"] > sc["TB2_low_med_tau_stratified"]["abs_gap_M_minus_F"]
