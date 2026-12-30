"""Verification suite for Problem 7: Tripartite Astrocyte Switch."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_p7_tripartite_astrocyte():
    d = json.loads((ROOT / "results" / "p7_tripartite_astrocyte.json").read_text())
    h7b = d["competing_hypotheses"]["H7B_active_metabolic_switch"]
    assert h7b["tboa_increases_ps_flip"]
    assert h7b["high_stress_flips_reactive"]
    assert d["real_data_anchors"]["edinburgh_astro_contact"]["Abeta_pos"]["reduction_pp"] > 8.0
    assert (ROOT / "figures" / "P7_tripartite_astrocyte.pdf").exists()
    assert (ROOT / "figures" / "P7_tripartite_astrocyte.svg").exists()
