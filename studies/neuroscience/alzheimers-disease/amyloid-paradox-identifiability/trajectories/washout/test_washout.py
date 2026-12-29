"""Regression and independent numerical checks, no network or private files."""

import unittest
from itertools import product

import numpy as np
from numpy.testing import assert_allclose
from scipy.integrate import solve_ivp

import analyze
import model as m


class Washout(unittest.TestCase):
    def test_group_data(self):
        assert_allclose(m.PET_TIME, [6, 12, 18])
        assert_allclose(m.PET_CL, [36.214, 52.014, 59.118])
        assert_allclose(m.VISITS, [12, 18])
        assert_allclose(m.DRUG, [1.59, 1.45])
        assert_allclose(m.PLACEBO, [1.19, 1.29])
        _, t, p = analyze.sensitivity_data()[1]
        assert_allclose(np.round([t, p], 2), [m.DRUG, m.PLACEBO])

    def test_bounds_and_recovery(self):
        for r in m.DRUG / m.PLACEBO:
            for eta in [0, 0.1, 0.5]:
                for recovery in [0.8, 1, 1.2]:
                    cut = (r - 1) / (r * (1 - eta) + recovery - 1)
                    self.assertAlmostEqual(m.activity_ratio(r, cut, eta, recovery), 1.0)
                    self.assertLess(
                        m.activity_ratio(r, cut + 0.001, eta, recovery), 1.0
                    )
            self.assertGreater(m.activity_ratio(r, 1, 1), 1)
        self.assertAlmostEqual(1 - 1.19 / 1.59, 40 / 159)

    def test_analytic_curve_against_direct_integration(self):
        for case in m.examples():
            self.assertTrue(case.admissible)
            y = 1.0
            for lo, hi, u0, u1 in [(0, 12, 1.0, 1.19), (12, 18, 1.19, 1.29)]:
                slope = (u1 - u0) / (hi - lo)

                def rhs(t, total, u0=u0, slope=slope, lo=lo, case=case):
                    u = u0 + slope * (t - lo)
                    p = np.exp(-m.KP * t)
                    supply = slope + case.k * u - case.g + case.g * p ** (2 / 3)
                    self.assertGreater(supply, 0)
                    free = total / (1 + case.b)
                    return (
                        supply
                        + case.yield_pf * m.KP * m.CAP * p
                        - (case.k + case.b * case.c) * free
                    )

                sol = solve_ivp(
                    rhs,
                    [lo, hi],
                    [y],
                    t_eval=np.linspace(lo, hi, 151),
                    method="DOP853",
                    rtol=1e-12,
                    atol=1e-13,
                )
                assert_allclose(case.path(sol.t)["total"], sol.y[0], rtol=2e-10)
                y = sol.y[0, -1]

    def test_exact_equivalences(self):
        t = np.linspace(0, 18, 1001)
        weak, strong, other = m.examples()
        for case in [weak, strong, other]:
            path = case.path(t)
            assert_allclose(path["free"] + path["bound"], path["total"])
            assert_allclose(case.path(m.VISITS)["total"], m.DRUG, atol=1e-12, rtol=0)
        assert_allclose(weak.path(t)["total"], strong.path(t)["total"], atol=1e-14)
        self.assertTrue(np.all(weak.path(m.VISITS)["free"] > m.PLACEBO))
        self.assertTrue(np.all(strong.path(m.VISITS)["free"] < m.PLACEBO))
        self.assertEqual(other.yield_pf, 0)
        self.assertLess(other.c, other.k)
        self.assertFalse(m.calibrate("bad", 4, False, rate=10.0).admissible)

    def test_equal_rate_limit(self):
        t = np.arange(19.0)
        for k in [m.KP, 2 * m.KP / 3]:
            for delta in [0.0, 1e-12, -1e-12]:
                assert_allclose(
                    m.filtered_exp(t, k + delta, k), t * np.exp(-k * t), atol=1e-10
                )

    def test_convolution_bound(self):
        q = np.exp(-6 * m.KP)
        self.assertGreater(q, 0.4)
        rng = np.random.default_rng(59)
        s = np.linspace(0, 18, 181)
        for _ in range(100):
            kernel = rng.random(len(s))

            def x(t, kernel=kernel):
                return np.sum(kernel[s <= t] * np.exp(-m.KP * (t - s[s <= t])))

            self.assertGreaterEqual(x(18), q * x(12) - 1e-12)
        for rate in [0.01, 0.1, m.KP, 0.5, 30.0]:
            _, basis = m.basis(m.VISITS, rate)
            self.assertGreaterEqual(basis[1, 0] / basis[0, 0], q - 1e-12)

    def test_exact_crossings(self):
        for b, c, s, eta in product(
            [0, 0.1, 2, 8], [0, 0.2, 1, 2], [1, 1.4, 2, 4, 6], [0, 0.1, 0.5, 1.0]
        ):
            crossing = m.min_duration(b, c, s, eta)
            if np.isfinite(crossing):
                self.assertAlmostEqual(
                    m.pulse(crossing, b, c, s, crossing, eta)[1], 1.0
                )
                if crossing > 0:
                    self.assertLess(
                        m.pulse(crossing * 0.5, b, c, s, crossing, eta)[1], 1.0
                    )
                self.assertGreater(
                    m.pulse(crossing + 1, b, c, s, crossing + 1, eta)[1], 1.0
                )
            else:
                self.assertLessEqual(m.pulse(1e3, b, c, s, 1e3, eta)[1], 1 + 1e-12)
        self.assertTrue(np.isinf(m.min_duration(2, 0.2, 1.4)))

    def test_finite_rates(self):
        fast = m.finite_pulse([0.5, 2.0, 4.0], 1e5)
        eq = m.pulse([0.5, 2.0, 4.0])
        assert_allclose(fast, eq, atol=1e-5)
        self.assertGreater(m.finite_pulse([0.5], 0.05)[0][0], 1)
        self.assertLess(eq[0][0], 1)
        # With equal washout, total is invariant even for slow binding.
        for off in [0.05, 1, 10]:
            _, total = m.finite_pulse([0.5, 2.0, 4.0], off, c=1.0, eta=1.0)
            assert_allclose(total, m.pulse([0.5, 2.0, 4.0], c=1.0, eta=1.0)[1])

    def test_hidden_peak(self):
        t = np.linspace(0, 2, 2001)
        ref = m.oligomers(t, 0)
        pulse = m.oligomers(t, 2)
        self.assertLess(ref["local_free"].max(), 1.0)
        self.assertAlmostEqual(pulse["local_free"].max(), 1.08244, places=5)
        self.assertLess(pulse["lagged_free"][1:].max(), 1.0)
        self.assertGreater(m.oligomers(t, 2, lag=0.03)["lagged_free"].max(), 1.0)

    def test_monomer_conservation(self):
        for b, c in product([0, 1, 4], [0, 0.01, 1]):
            x, s = m.monomer_ratio(b, c, 0.1, 2, 0.8)
            self.assertAlmostEqual(0.9 * (1 + b * c) * x + 0.1 * x * x, 1.0)
            if b * c == 0:
                self.assertAlmostEqual(s, 1.0)
            else:
                self.assertLess(s, 1.0)
                self.assertGreater(s, 0.8)


if __name__ == "__main__":
    unittest.main()
