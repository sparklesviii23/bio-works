"""Verification suite for Module 2: Sleep & Glymphatic Flushing."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_m2_sleep_glymphatic():
    d = json.loads((ROOT / "results" / "module2_sleep_glymphatic.json").read_text())
    ratio = d["glymphatic_physics"]["kozeny_carman_perm_ratio_sws_over_wake"]
    assert 5.0 <= ratio <= 6.0
    sc = d["sleep_clock_sde"]["scenarios"]
    assert sc["Severe_Apnea_Fragmented"]["shift_vs_natural_yr"] < -2.0
    assert sc["Optimal_SWS_2h"]["shift_vs_natural_yr"] > 1.5
    assert sc["Midlife_SWS_Rescue_55"]["shift_vs_natural_yr"] > 0.5
    assert (ROOT / "figures" / "M2_sleep_glymphatic.pdf").exists()
    assert (ROOT / "figures" / "M2_sleep_glymphatic.svg").exists()
