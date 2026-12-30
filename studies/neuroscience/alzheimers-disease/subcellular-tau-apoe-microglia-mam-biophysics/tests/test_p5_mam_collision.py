"""Verification suite for Problem 5: MAM Nanoscale Collision Engine."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_p5_mam_collision():
    d = json.loads((ROOT / "results" / "p5_mam_collision.json").read_text())
    h = d["states"]["healthy_22nm"]
    ht = d["states"]["hypertethered_12nm_H5A"]
    assert 14.0 <= d["optimal_tether_nm"] <= 28.0
    assert ht["atp"] < h["atp"] * 0.65
    assert ht["ps_outer"] > h["ps_outer"] * 1.5
    assert ht["ab42_40"] > h["ab42_40"]
    assert d["n_pairs_showing_atp_drop"] >= 7
    assert (ROOT / "figures" / "P5_mam_collision.pdf").exists()
    assert (ROOT / "figures" / "P5_mam_collision.svg").exists()
