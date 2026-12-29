import csv
from itertools import permutations

import numpy as np
import pytest

import injury


def test_extract_coordinates_and_counts():
    rows = injury.read()
    assert len({(r["sheet"], r["cell"]) for r in rows}) == len(rows) == 1385
    assert len({r["sheet"] for r in rows}) == 18
    assert {r["label"] for r in rows} == {injury.OBS}
    n = injury.groups(rows)
    # Fig. 9 caption. Group sizes are endpoint-specific.
    for stroke, ms, rt in (("ischemic", (19, 12, 11), (19, 13, 11)),
                           ("hemorrhagic", (11, 11, 13), (11, 14, 11))):
        for endpoint, counts in [("mNSS", ms), ("rotarod", rt)]:
            assert tuple(len(n[stroke, endpoint, 14, g]) for g in ("WT", "C", "A")) == counts
        assert np.mean(n[stroke, "SYP_PSD95", 14, "WT"]) == pytest.approx(100.)
    assert len(n["ischemic", "myeloid_SYP", 14, "C"]) == 15
    assert len(n["ischemic", "mature", 14, "C"]) == 10


def test_bound_matches_every_pairing():
    for x, y in [([1, 3, 5, 5, 6], [1, 3, 4, 3, 3]),
                 ([0, 0, 0], [1, 1, 1]), ([4, 6, 8], [0, 1, 2])]:
        for threshold in (1, 2, 3):
            counts = [sum(a-b >= threshold for a,b in zip(x,p)) for p in permutations(y)]
            assert injury.improvement_limits(x,y,threshold) == (min(counts),max(counts))
    with pytest.raises(ValueError):
        injury.improvement_limits([2], [], 1)


def test_missing_records():
    assert injury.possible(np.array([1., 5.]), 4, 14.) == (1.5, 8.5)
    with pytest.raises(ValueError):
        injury.possible(np.array([15.]), 4, 14.)
    _, results = injury.analyze(injury.read())
    hemorrhage = [r for r in results if r["stroke"] == "hemorrhagic" and r["arm"] == "C"]
    assert {r["endpoint"] for r in hemorrhage if r["missing_low"] < 0} == {"mNSS"}


def test_longitudinal_alignment_and_contrast():
    rows = injury.read()
    results = injury.longitudinal(rows)
    assert results == injury.longitudinal(reversed(rows))
    wt, c = results[2:4]
    assert wt["advantage"] == pytest.approx(27/12-25/19)
    assert (wt["improved_if_aligned"], c["improved_if_aligned"]) == (7, 10)
    assert wt["rate_gap_min"] == pytest.approx(8/12-15/19)
    assert c["rate_gap_max"] == pytest.approx(12/12-5/19)
    with pytest.raises(ValueError):
        injury.longitudinal([r for r in rows if (r["sheet"],r["cell"]) != ("Fig.9b","F6")])


def test_reproduction():
    rows = injury.read()
    means, checks = injury.analyze(rows)
    for name, result, label in [
        ("means", means, injury.OBS), ("recovery", checks, injury.INF),
        ("longitudinal", injury.longitudinal(rows), injury.INF),
    ]:
        with (injury.HERE / (name + ".csv")).open() as f:
            saved = list(csv.DictReader(f))
        assert len(result) == len(saved)
        for actual, expected in zip(result, saved):
            assert expected.pop("label") == label
            assert expected.keys() == actual.keys()
            for k, v in actual.items():
                if isinstance(v, str):
                    assert expected[k] == v
                else:
                    assert float(expected[k]) == pytest.approx(v, abs=1e-10)
