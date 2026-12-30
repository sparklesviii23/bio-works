"""Verification suite for Bypass 3: Phase 3 Subtype Deconvolution."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_b3_phase3_deconvolution():
    d = json.loads((ROOT / "results" / "bypass3_phase3_deconvolution.json").read_text())
    h = d["heterogeneity_falsification"]
    assert h["clarity_apoe4_efficacy"]["p_value_reject_homogeneity"] < 0.05
    assert h["clarity_apoe4_aria_e"]["p_value_reject_homogeneity"] < 1e-6
    assert h["trailblazer_tau_deconvolution"]["implied_high_tau_slowing_equal_weight_pct"] < 10.0
    assert d["lp_partial_identification"]["n_feasible_eff"] == 9
    assert 1 <= d["lp_partial_identification"]["n_feasible_aria"] < 9  # Proves mild/mod S5 enrichment fails!
    assert (ROOT / "figures" / "B3_phase3_deconvolution.pdf").exists()
    assert (ROOT / "figures" / "B3_phase3_deconvolution.svg").exists()
