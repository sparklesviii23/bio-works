"""Verification suite for Module 3: Antimicrobial / Viral Trap."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_m3_antimicrobial_trap():
    d = json.loads((ROOT / "results" / "module3_antimicrobial_trap.json").read_text())
    dt = d["phase_diagram"]["demo_traces"]
    assert dt["youth_peak_V_with_AMP"] < dt["youth_peak_V_no_AMP"]
    assert dt["old_low_clear_F"][-1] > dt["youth_with_AMP_F"][-1] * 2.0
    af = d["wales_2025_calibration"]["implied_viral_attributable_fraction_pct"]["at_VE_58pct_mid"]
    assert 25.0 <= af <= 45.0
    assert abs(d["wales_2025_calibration"]["cohort_sim_check_N100k"]["simulated_rrr_pct"] - 20.0) < 2.0
    assert (ROOT / "figures" / "M3_antimicrobial_trap.pdf").exists()
    assert (ROOT / "figures" / "M3_antimicrobial_trap.svg").exists()
