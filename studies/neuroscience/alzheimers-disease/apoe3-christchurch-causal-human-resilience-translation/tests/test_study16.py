"""Unit tests for Study 16."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_json_finiteness() -> None:
    for fn in ("source_inventory.json", "module1_frozen_christchurch_axes.json", "module2_apoech_and_asymad.json", "module3_multicohort_ad_hd.json"):
        raw = (ROOT / "results" / fn).read_text(encoding="utf-8")
        assert "NaN" not in raw and "Infinity" not in raw
        json.loads(raw)


def test_zero_refit_and_cohort_counts() -> None:
    m1 = json.loads((ROOT / "results" / "module1_frozen_christchurch_axes.json").read_text())
    m2 = json.loads((ROOT / "results" / "module2_apoech_and_asymad.json").read_text())
    m3 = json.loads((ROOT / "results" / "module3_multicohort_ad_hd.json").read_text())
    assert m1["frozen_before_human_holdouts"] is True
    assert m2["zero_refit_verified"] is True
    assert m3["zero_refit_verified"] is True
    assert m3["GSE132903_mtg"]["n_total"] == 195
    assert m3["GSE33000_pfc_ad_hd_ctrl"]["n_total"] == 624
    assert m3["GSE33000_pfc_ad_hd_ctrl"]["counts"]["HD"] == 157


def test_mc_tradeoff_ordering() -> None:
    m3 = json.loads((ROOT / "results" / "module3_multicohort_ad_hd.json").read_text())
    for k, v in m3["therapeutic_tradeoff_mc"].items():
        assert v["net_score_p05"] <= v["net_score_p50"] <= v["net_score_p95"], k
