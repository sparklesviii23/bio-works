"""Verification suite for Frontier 1: Aging-Clock Mystery."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_f1_gompertz_and_clocks():
    d = json.loads((ROOT / "results" / "frontier1_aging_clock.json").read_text())
    g = d["epidemiology_fits"]["gompertz"]
    assert 4.8 <= g["doubling_time_yr"] <= 6.2
    assert g["r2_log_space"] > 0.99
    assert d["epidemiology_fits"]["delta_aic_linear_minus_gompertz"] > 10.0

    cl = d["physical_clocks"]
    assert cl["Clock1_lysosomal_Kramers"]["pass_gompertz_law"]
    assert not cl["Clock3a_mtDNA_neutral_drift"]["pass_gompertz_law"]
    assert not cl["Clock4a_arterial_PWV_quadratic"]["pass_gompertz_law"]
    assert cl["Clock1_lysosomal_Kramers"]["rmse_log"] < cl["Clock3a_mtDNA_neutral_drift"]["rmse_log"]
    assert cl["Clock2_SR_senescence_SDE"]["rmse_log"] < cl["Clock3a_mtDNA_neutral_drift"]["rmse_log"]

    dl = d["real_dlbs_age_acceleration"]["WMH_volume_norm"]
    assert dl["log_WMH_r2"] > 0.35
    assert 8.0 <= dl["log_WMH_doubling_yr"] <= 30.0
    assert (ROOT / "figures" / "F1_aging_clock.pdf").exists()
    assert (ROOT / "figures" / "F1_aging_clock.svg").exists()
