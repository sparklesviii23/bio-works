"""Integrity checks and controls for the Li et al. spine analysis."""
from collections import Counter

import numpy as np
import pytest

import activity as act


PANEL, SHEETS = act.extract()
PAIRED = [r for r in PANEL if r["book"] != "Unpaired"]


def test_raw_landmark_matches_figures_1_and_2():
    assert len({(r["book"], r["segment"], r["site"]) for r in PANEL}) == len(PANEL) == 611
    assert len(PAIRED) == 454
    assert len({(r["book"], r["segment"]) for r in PAIRED}) == 37
    assert len({r["mouse"] for r in PAIRED}) == 11
    assert len({r["mouse"] for r in PANEL}) == 14
    assert all(r["row_4k_d1"] and r["row_12k_d1"] for r in PANEL)
    assert sum(r["n"] for r in SHEETS if r["day"] == 0 and r["tone_khz"] == 4) == 623
    assert sum(r["n"] for r in SHEETS if r["day"] == 3 and r["book"] != "Unpaired"
               and r["tone_khz"] == 4) == 430


def test_linkage_recreates_figures_4_5_6():
    assert sum(bool(r["row_4k_d0"]) for r in PAIRED) == 376
    assert sum(bool(r["row_4k_d0"]) for r in PANEL) - 376 == 128
    absent = [r for r in PAIRED if not r["row_4k_d3"]]
    assert len(absent) == 105 and len(PAIRED)-len(absent) == 349
    assert Counter(r["book"] for r in absent if r["row_4k_d5"]) == {"Paired": 22, "Ext": 7}
    assert sum(r["tagged_3e"] for r in absent) == 102
    assert all(not r["row_4k_d3"] for r in PAIRED if r["tagged_3e"])


def test_tones_are_contrasts_and_missing_is_distinct():
    for r in PANEL:
        for day in [0, 1, 3]:
            for tone in [4, 12]:
                suffix = f"_{tone}k_d{day}"
                if r["row"+suffix]:
                    assert r["net11"+suffix] == pytest.approx(r["tone"+suffix]-r["pre"+suffix])
                else:
                    assert r["net11"+suffix] is None
    assert PANEL[0]["net11_4k_d1"] == pytest.approx(.046715253803861434)


def test_three_outcomes_and_bootstrap():
    counts = act.summarize(PAIRED)
    for group, values in [("weak", [111, 18, 47, 46, 13, 5]),
                          ("strong", [130, 18, 64, 48, 10, 8])]:
        assert [counts[group+"_"+x] for x in
                ("n", "absent", "positive", "low", "absent_both", "reoccupied")] == values
    assert counts["loss_difference"] == pytest.approx(18/111-18/130)
    assert counts["loss_lo"] < 0 < counts["loss_hi"]
    assert counts["loss_valid_boot"] == 10000
    assert counts == act.summarize(PAIRED)


def test_history_and_tone_controls():
    old, new = (act.summarize(PAIRED, metric=k, reps=500) for k in ("existing", "new"))
    assert old["weak_n"] + old["strong_n"] == 376
    assert new["weak_n"] + new["strong_n"] == 78
    assert new["weak_absent"] + new["strong_absent"] == 46
    assert old["weak_absent"] + old["strong_absent"] == 59
    assert act.summarize(PAIRED, metric="absolute")["loss_difference"] == pytest.approx(37/114-68/340)
    assert act.summarize(PAIRED, tone=12, metric="absolute")["loss_difference"] < 0


def test_shuffle_preserves_margins_and_landmark():
    a = act.conditional_permutation(PAIRED)
    assert [r["observed"] for r in a] == [18, 47, 46]
    assert np.isclose(sum(r["shuffled_mean"] for r in a), 111)
    assert all(r["shuffled_low"] <= r["observed"] <= r["shuffled_high"] for r in a)
    # A future sign change cannot alter the exposure, retention or eligibility.
    altered = [dict(r, net11_4k_d3=None if r["net11_4k_d3"] is None else 1.) for r in PAIRED]
    counts = act.summarize(altered, reps=200)
    assert (counts["weak_n"], counts["weak_absent"], counts["weak_positive"]) == (111, 18, 93)
