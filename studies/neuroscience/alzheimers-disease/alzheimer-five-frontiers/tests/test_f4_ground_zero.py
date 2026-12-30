"""Verification suite for Frontier 4: Ground Zero Neurons & Edinburgh Day-1 Gap."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_f4_ground_zero_and_day1():
    d = json.loads((ROOT / "results" / "frontier4_ground_zero.json").read_text())
    top3 = [n["name"] for n in d["ground_zero_neurons"]["neurons"][:3]]
    assert any("LC" in x for x in top3)
    assert any("EC-LII" in x for x in top3)
    assert d["ground_zero_neurons"]["m1_betz_myelin_savings_pct"] > 90.0
    assert d["ground_zero_neurons"]["spearman_fragility_vs_braak_vuln"]["rho"] > 0.70

    d1 = d["edinburgh_day1_arena"]
    assert d1["n_spines_total"] >= 2000
    assert d1["day1_loss_abeta_pos"] > d1["day1_loss_depleted_churn"] + 0.05
    ms = {m["model"]: m for m in d1["arena_models_loao"]}
    assert ms["H4_full_competing_risk"]["loao_logloss"] < ms["H2_baseline_turnover_plus_Abeta"]["loao_logloss"]
    assert ms["H2_baseline_turnover_plus_Abeta"]["loao_logloss"] < ms["H1_clean_start_slow_pruning_null"]["loao_logloss"] - 0.5
    assert (ROOT / "figures" / "F4_ground_zero.pdf").exists()
