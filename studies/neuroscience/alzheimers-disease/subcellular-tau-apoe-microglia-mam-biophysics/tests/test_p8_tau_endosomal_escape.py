"""Verification suite for Problem 8: Nanomechanical Tau Endosomal Escape."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_p8_tau_endosomal_escape():
    d = json.loads((ROOT / "results" / "p8_tau_endosomal_escape.json").read_text())
    assert 40.0 <= d["aged_peak_L_nm"] <= 260.0
    assert d["aged_peak_escape_pct"] > d["aged_monomer_escape_pct"] * 1.5
    assert d["aging_amplification_factor"] > 1.5
    assert d["n_pairs_in_40_to_260nm_window"] >= 20
    assert (ROOT / "figures" / "P8_tau_endosomal_escape.pdf").exists()
    assert (ROOT / "figures" / "P8_tau_endosomal_escape.svg").exists()
