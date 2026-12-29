"""Offline checks for public records and block-level inference."""
from collections import Counter

import pytest

import reanalyze as rc


ROWS = rc.read("observations.csv")
UNITS, CONTRASTS = rc.analyze(ROWS)


def get(panel, time, lhs):
    hits = [r for r in CONTRASTS if (r["panel"], r["time"], r["lhs"]) == (panel, time, lhs)]
    assert len(hits) == 1
    return hits[0]


def test_archive_coordinates():
    manifest = rc.read("manifest.csv")
    assert len(manifest) == 15
    assert {r["workbook"] for r in manifest} == {r["workbook"] for r in ROWS}
    assert len({(r["workbook"], r["sheet"], r["cell"]) for r in ROWS}) == len(ROWS) == 3358
    assert Counter(r["label"] for r in ROWS) == {rc.EX: 3323, rc.HUM: 35}


def test_spine_counts_and_equal_weighting():
    blocks = [r for r in UNITS if r["panel"] == "2G"]
    assert sum(r["n_records"] for r in blocks) == 2524
    assert max(r["n_records"] for r in blocks) == 251
    assert min(r["n_records"] for r in blocks) == 13
    masked = get("2G", "48h minus 0h", "microglia_AnnV")
    # Within-block changes of medians from the three frequency worksheets.
    assert masked["left_minus_right"] == pytest.approx(((4-.5)+(11+2)+(25.5+1))/3)
    assert (masked["omit_one_min"],masked["omit_one_max"]) == (8.25, 19.75)
    assert get("2G_mean", "48h minus 0h", "microglia_AnnV")["omit_one_min"] > 0


def test_composition_and_fraction_units():
    mobile = get("2B", "10min window", "PS+")
    assert mobile["mean_left"] + mobile["mean_right"] == pytest.approx(100.)
    assert mobile["mean_left"] == pytest.approx(73.1381126)
    ps = get("4B", "age 6mo", "NL-F_R47H")
    assert ps["mean_left"] == pytest.approx(4.823970, abs=.0001)
    assert ps["mean_right"] == pytest.approx(1.512332, abs=.0001)


def test_corrected_source_and_separate_comparisons():
    corrected = {r["workbook"] for r in rc.read("manifest.csv") if not r["member"]}
    assert corrected == {"3B","4E"}
    assert get("3B","3h","oligomer_CV")["n_left"] == 4
    assert get("3B","3h","oligomer_CV")["mean_left"] == pytest.approx(56.4655)
    assert len([r for r in ROWS if r["panel"] == "4E"]) == 84
    assert get("3H","age 6mo","NL-F_CV")["omit_one_max"] == pytest.approx(-.1506)
    assert get("4E","age 6mo","NL-F_R47H")["mean_left"] == pytest.approx(.7756761)
    assert all(r["deletion"]=="any_possible_pair" for r in CONTRASTS if r["panel"] in ("3H","4E"))
    assert get("3F","age 6mo","NL-F minus WT, R47H")["omit_one_max"] < 0
    assert get("4D","48h","R47H")["left_minus_right"] == 6.75
    human = next(
        c for c in CONTRASTS if c["panel"]=="4H" and c["lhs"]=="AD_TREM2" and c["rhs"]=="AD")
    assert human["omit_one_min"] < 0 < human["omit_one_max"]


def test_same_margins_opposite_histories():
    bounds = rc.silence_bounds(UNITS)
    for row in bounds:
        x, y = row["zero_start_pct"], row["zero_end_pct"]
        for z in [row["zero_to_positive_min_pct"], row["zero_to_positive_max_pct"]]:
            assert min(z,x-z,y-x+z,100-y-z) >= -1e-10
    q = next(r for r in bounds if r["block"]=="average" and r["group"]=="microglia"
             and r["start"]=="24h")
    assert q["zero_to_positive_min_pct"] == 0
    assert q["zero_to_positive_max_pct"] == q["zero_start_pct"]


def test_saved_outputs():
    for path, rows in [("units.csv",UNITS),("contrasts.csv",CONTRASTS),
                       ("silence_bounds.csv",rc.silence_bounds(UNITS))]:
        assert rc.serialize(rows) == (rc.BASE / path).read_text(encoding="utf-8")
