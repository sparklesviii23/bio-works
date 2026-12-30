"""Verification suite for Bypass 1: Aging-Clock Tie-Breaker."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_b1_aging_tiebreaker():
    d = json.loads((ROOT / "results" / "bypass1_aging_tiebreaker.json").read_text())
    ch = d["extreme_age_curvature"]["human_jorm_corrada"]
    assert ch["curvature_c"] < 0.0 and ch["p_c"] < 0.05
    assert d["extreme_age_curvature"]["clock2_sr_sde"]["curvature_c"] < ch["curvature_c"]
    assert d["pulse_reset_theorem"]["clock2_sr_sde_eta20pct_drop_delay_yr"] > 2.0
    assert d["pulse_reset_theorem"]["clock1_kramers_median_delay_yr"] == 0.0
    wf = d["real_dlbs_longitudinal_feedback"]["wmh_feedback"]
    assert wf["r_w1_vs_dw23_rtm_safe_age_adj"] > 0.25 and wf["p_w1_vs_dw23_rtm_safe_age_adj"] < 1e-4
    assert d["real_dlbs_longitudinal_feedback"]["n_longitudinal_w1_w2_w3"] >= 150
    assert (ROOT / "figures" / "B1_aging_tiebreaker.pdf").exists()
    assert (ROOT / "figures" / "B1_aging_tiebreaker.svg").exists()
