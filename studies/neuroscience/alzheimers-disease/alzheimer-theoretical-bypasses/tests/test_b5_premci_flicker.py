"""Verification suite for Bypass 5: Pre-MCI Network Flicker."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_b5_premci_flicker():
    d = json.loads((ROOT / "results" / "bypass5_premci_flicker.json").read_text())
    cf = d["connectome_flicker_sim"]
    assert cf["r_lyapunov_fc_vs_real_enigma"] > 0.25
    assert len(cf["ad_tau_degradation"]["top5_sentinel_rois"]) == 5
    assert cf["ad_tau_degradation"]["sentinel_amplification_ratio"] > 1.2
    pw = d["scan_duration_power_theorem"]
    assert pw["fast_20min_tr08_n_per_arm"] < pw["legacy_6min_tr2_n_per_arm"]
    assert (ROOT / "figures" / "B5_premci_flicker.pdf").exists()
    assert (ROOT / "figures" / "B5_premci_flicker.svg").exists()
