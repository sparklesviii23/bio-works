"""[INFERRED PHYSICAL BOUND] Offline checks for evidence and calculations."""

from itertools import product

import pytest

from .analysis import (
    calculate,
    effect_bounds,
    evidence,
    overlap,
    prevalence_difference,
    totals,
)


def test_evidence():
    ledger = evidence()
    assert len(ledger) == 84
    for row in ledger.values():
        assert row["url"].startswith("https://")
        assert row["location"] and row["label"] in {
            "[OBSERVED HUMAN TRIAL]",
            "[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY]",
            "[OBSERVED BIOCHEMISTRY]",
        }
        if row["unit"] in ("people", "episodes"):
            k, n, N = totals(ledger, row["key"])
            assert 0 <= k <= n <= N
    assert totals(ledger, "control1_cap", "control2_cap") == (14, 55, 59)
    assert totals(ledger, "control1_e44", "control2_e44") == (1, 30, 59)
    assert totals(ledger, "don0", "don1", "don2") == (239, 981, 981)


def test_sharp_intersection():
    for n in (1, 2, 3, 4):
        spans = {}
        for a, b, c in product(range(2**n), repeat=3):
            key = tuple(m.bit_count() for m in (a, b, c))
            spans.setdefault(key, set()).add((a & b & c).bit_count())
        for counts, possible in spans.items():
            assert overlap(n, *counts) == (min(possible), max(possible))


def test_exact_missing_and_causal_extrema():
    for count1, count2 in [
        ((32, 34, 34), (7, 14, 14)),
        ((24, 28, 34), (4, 14, 14)),
        ((7, 19, 25), (1, 30, 59)),
    ]:
        a, n, N = count1
        b, m, M = count2
        differences, effects = [], []
        for x, y in product(range(N - n + 1), range(M - m + 1)):
            differences.append((a + x) / N - (b + y) / M)
            for hidden1, hidden0 in product(range(M + 1), range(N + 1)):
                effects.append((a + x + hidden1 - b - y - hidden0) / (N + M))
        assert prevalence_difference(count1, count2)[1:] == pytest.approx(
            (min(differences), max(differences))
        )
        assert effect_bounds(count1, count2)[1:] == pytest.approx((min(effects), max(effects)))


def test_results():
    out = {r["key"]: r for r in calculate()}
    assert len(out) == 17
    assert out["overlap_clear_vessel"]["low"] == 19
    assert out["overlap_clear_vessel_cap"]["low"] == 10
    assert out["gap_clear_vessel"]["low"] == pytest.approx(19 / 25 - 16 / 59)
    assert out["gap_clear_vessel_cap"]["low"] == pytest.approx(10 / 25 - 16 / 59)
    assert out["difference_cap"]["low"] > 0.33
    assert out["difference_e44"]["low"] < 0
    assert out["don_interaction"]["estimate"] == pytest.approx(0.24151, abs=0.00001)
    assert out["improvement_clinical"]["low"] == -9 / 48
    assert out["improvement_mri"]["high"] == 40 / 48
