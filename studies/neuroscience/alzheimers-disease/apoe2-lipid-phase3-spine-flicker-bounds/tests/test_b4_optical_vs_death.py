"""Verification suite for Bypass 4: Optical Fading vs. True Elimination."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_b4_optical_vs_death():
    d = json.loads((ROOT / "results" / "bypass4_optical_vs_death.json").read_text())
    ap = d["sign_reversal_tests"]["Abeta_pos"]
    assert ap["q4_vs_q1_pp"] > 5.0
    assert ap["brightened_vs_dimmed_pp"] > 5.0
    assert ap["cmh_within_slice_brightened"]["common_or"] > 1.3
    assert ap["cmh_within_slice_brightened"]["p"] < 0.01
    bl = d["negative_control_astrocyte_shielding"]["bright_and_large_top50"]["Abeta_pos"]
    assert bl["reduction_pp"] > 5.0 and bl["fisher_p"] < 0.05
    assert (ROOT / "figures" / "B4_optical_vs_death.pdf").exists()
    assert (ROOT / "figures" / "B4_optical_vs_death.svg").exists()
