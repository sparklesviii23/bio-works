"""Verification suite for Problem 6: Gamma-Secretase Markov Clock."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_p6_gsecretase_markov():
    d = json.loads((ROOT / "results" / "p6_gsecretase_markov.json").read_text())
    h = d["hypotheses"]
    assert h["H6B_ES_destab_only"]["rmse_log"] < h["H6A_epsilon_only"]["rmse_log"] * 0.35
    assert h["H6B_ES_destab_only"]["aic"] < h["H6A_epsilon_only"]["aic"] - 10.0
    assert d["gsm_rescue_minus1p8_kbt"]["benign_37_38_frac"] > d["wt_reference"]["benign_37_38_frac"] * 1.5
    assert (ROOT / "figures" / "P6_gsecretase_markov.pdf").exists()
    assert (ROOT / "figures" / "P6_gsecretase_markov.svg").exists()
