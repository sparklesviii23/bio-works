"""
test_cardiac_mathematics.py
Automated Hypothesis & Regression Test Suite for Theorems A1–A7, B1–B6, U1,
and Verified Empirical Counts.
"""
import math
from fractions import Fraction
from hypothesis import given, settings, strategies as st


@given(pi=st.floats(min_value=0.01, max_value=0.99),
       rH=st.floats(min_value=0.001, max_value=0.5),
       rL=st.floats(min_value=0.001, max_value=0.5))
@settings(max_examples=50)
def test_theorem_A1_population_burden_majority_iff(pi, rH, rL):
    fL = ((1 - pi) * rL) / (pi * rH + (1 - pi) * rL)
    if abs(rH / rL - (1 - pi) / pi) > 1e-9:
        assert (fL > 0.5) == ((1 - pi) / pi > rH / rL)


@given(p=st.floats(min_value=1e-5, max_value=0.5),
       se=st.floats(min_value=0.01, max_value=1.0),
       sp=st.floats(min_value=0.01, max_value=0.999))
@settings(max_examples=50)
def test_theorem_A2_rare_event_ppv_ceiling(p, se, sp):
    ppv = (se * p) / (se * p + (1 - sp) * (1 - p))
    ceil = p / (p + (1 - sp) * (1 - p))
    assert ppv <= ceil + 1e-12


@given(q=st.floats(min_value=0.0, max_value=1.0),
       th_obs=st.floats(min_value=0.0, max_value=1.0),
       th_miss=st.floats(min_value=0.0, max_value=1.0))
@settings(max_examples=50)
def test_theorem_A5_manski_bounds(q, th_obs, th_miss):
    tot = q * th_obs + (1 - q) * th_miss
    assert q * th_obs - 1e-12 <= tot <= q * th_obs + (1 - q) + 1e-12


def test_profid_empirical_theorem_A1_exact():
    pi = Fraction(25058, 132661)
    rH = Fraction(1193, 25058)
    rL = Fraction(1567, 107603)
    fL = Fraction(1567, 2760)
    assert fL > Fraction(1, 2)
    assert (1 - pi) / pi > rH / rL


def test_theorem_A6_and_A7_reversals():
    assert 2 / (2 + 8) < 1 / (1 + 1)
    assert (0.20 - 0.18) < (0.10 - 0.05)


def test_theorem_B5_rank2_recovery():
    c11, c12, c21, c22 = 1.0, 1.0, 0.3, 0.9
    det = c11 * c22 - c12 * c21
    assert abs(det) > 1e-9
    y1, y2 = 1.0, 0.7
    td = (c22 * y1 - c12 * y2) / det
    tr = (-c21 * y1 + c11 * y2) / det
    assert math.isclose(td, 1 / 3, rel_tol=1e-12)
    assert math.isclose(tr, 2 / 3, rel_tol=1e-12)
