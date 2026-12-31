"""Unit tests for Study 16."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_json_finiteness() -> None:
    for fn in (
        "source_inventory.json",
        "module1_frozen_christchurch_axes.json",
        "module2_apoech_and_asymad.json",
        "module3_multicohort_ad_hd.json",
        "module4_single_nucleus_511donors.json",
    ):
        raw = (ROOT / "results" / fn).read_text(encoding="utf-8")
        assert "NaN" not in raw and "Infinity" not in raw
        json.loads(raw)


def test_zero_refit_and_cohort_counts() -> None:
    m1 = json.loads((ROOT / "results" / "module1_frozen_christchurch_axes.json").read_text())
    m2 = json.loads((ROOT / "results" / "module2_apoech_and_asymad.json").read_text())
    m3 = json.loads((ROOT / "results" / "module3_multicohort_ad_hd.json").read_text())
    m4 = json.loads((ROOT / "results" / "module4_single_nucleus_511donors.json").read_text())
    assert m1["frozen_before_human_holdouts"] is True
    assert "did_interaction_weights" in m1
    assert "hb_ifn_baseline_vs_induction_paradox" in m1
    assert m2["zero_refit_verified"] is True
    assert m3["zero_refit_verified"] is True
    assert m4["zero_refit_verified"] is True
    assert m3["GSE132903_mtg"]["n_total"] == 195
    assert m3["GSE33000_pfc_ad_hd_ctrl"]["n_total"] == 624
    assert m3["GSE33000_pfc_ad_hd_ctrl"]["counts"]["HD"] == 157
    assert m4["ROSMAP_427"]["n_unique_donors"] == 427
    assert m4["SEAAD_84"]["n_unique_donors"] == 84
    assert m4["total_snrna_donors"] == 511
    assert m4["total_sporadic_donors_all_cohorts"] == m3["total_sporadic_donors_H2_plus_H3"] + 511


def test_mc_tradeoff_ordering() -> None:
    m3 = json.loads((ROOT / "results" / "module3_multicohort_ad_hd.json").read_text())
    for k, v in m3["therapeutic_tradeoff_mc"].items():
        assert v["net_score_p05"] <= v["net_score_p50"] <= v["net_score_p95"], k


def test_did_and_snrna_panel_coverage() -> None:
    inv = json.loads((ROOT / "results" / "source_inventory.json").read_text())
    assert inv["ROSMAP_427_snRNA"]["n_panel_found"] >= 60
    assert inv["SEAAD_84_snRNA"]["n_panel_found"] >= 60
    m1 = json.loads((ROOT / "results" / "module1_frozen_christchurch_axes.json").read_text())
    for ak, wdict in m1["did_interaction_weights"].items():
        assert abs(sum(abs(v) for v in wdict.values()) - 1.0) < 1e-6, ak
