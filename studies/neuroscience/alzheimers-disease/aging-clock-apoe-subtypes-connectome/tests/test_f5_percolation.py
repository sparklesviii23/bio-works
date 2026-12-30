"""Verification suite for Frontier 5: Brain Power-Grid Percolation."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_f5_percolation_and_dlbs():
    d = json.loads((ROOT / "results" / "frontier5_percolation.json").read_text())
    a = d["connectome_attack_curves"]
    # Hub attack and hub-seeded cascade collapse strictly earlier than random erosion;
    # peripheral AD tau order stays buffered longer!
    assert a["A4b_hub_cascade"]["f_50_seed_frac"] < a["A1_random"]["f_50"]
    assert a["A3_hub_attack"]["f_50"] < a["A1_random"]["f_50"]
    assert a["A2_AD_tau_order"]["f_50"] > a["A3_hub_attack"]["f_50"]
    # Real DLBS cliff hinge decisively beats linear regression!
    assert d["real_dlbs_cliff_test"]["delta_aic_lin_minus_hinge"] > 10.0
    # Critical slowing-down AR(1) must rise as efficiency falls
    ar1 = a["A2_AD_tau_order"]["csd_ar1"]
    assert ar1[-1] > ar1[0]
    assert d["real_dlbs_cliff_test"]["n_cross_sectional"] >= 400
    assert d["real_dlbs_cliff_test"]["linear_thick_to_mem"]["p"] < 1e-6
    assert (ROOT / "figures" / "F5_percolation.pdf").exists()
