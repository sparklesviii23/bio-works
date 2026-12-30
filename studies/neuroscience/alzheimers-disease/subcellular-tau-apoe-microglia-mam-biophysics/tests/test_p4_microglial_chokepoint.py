"""Verification suite for Problem 4: Microglial Cholesterol Chokepoint."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_p4_microglial_chokepoint():
    d = json.loads((ROOT / "results" / "p4_microglial_chokepoint.json").read_text())
    assert d["competing_hypotheses"]["H4B_agonist_alone_backfires"]
    assert d["competing_hypotheses"]["H4C_efflux_plus_trem2_wins"]
    assert d["real_human_geo_microglia"]["GSE48350"]["r_TREM2_TYROBP_in_AD"]["r"] > 0.5
    assert (ROOT / "figures" / "P4_microglial_chokepoint.pdf").exists()
    assert (ROOT / "figures" / "P4_microglial_chokepoint.svg").exists()
