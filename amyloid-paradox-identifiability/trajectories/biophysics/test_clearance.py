"""Numerical and physical checks for the PET and side-effect templates."""

import unittest

import numpy as np
from scipy.integrate import quad

if __package__:
    from . import clearance
else:
    import clearance


class TestClearance(unittest.TestCase):
    def setUp(self):
        self.days = np.arange(553 * 24 + 1) / 24
        self.drug = np.full_like(self.days, 1.8)

    def test_constant_half_occupancy(self):
        t = self.days
        fit = clearance.simulate(t, self.drug)
        integrated = 0.5 * (t - 3 * (1 - np.exp(-t / 3)))
        expected = fit["cap"] * (1 - np.exp(-fit["rate"] * integrated))
        np.testing.assert_allclose(fit["pet"], expected, atol=1e-10)
        residual = fit["pet"][np.array([91, 189, 371, 553]) * 24] - clearance.PET_CL
        self.assertAlmostEqual(fit["rmse"], np.sqrt(np.mean(residual**2)))
        self.assertLess(fit["rmse"], 0.17)
        self.assertTrue(np.all(fit["micro"] >= 0))
        self.assertTrue(np.all(fit["micro"] <= fit["pet"] / fit["cap"] + 1e-12))

    def test_transient_matches_analytic_solution_without_activation_lag(self):
        t = self.days
        fit = clearance.simulate(t, self.drug, activation_days=0)
        k = fit["rate"] / 2
        expected = k * (np.exp(-k * t) - np.exp(-t / 28)) / (1 / 28 - k)
        np.testing.assert_allclose(fit["micro"], expected, rtol=0, atol=3e-9)

    def test_aria_convolution_against_quadrature(self):
        active = clearance.simulate(self.days, self.drug)["aria"]
        self.assertEqual(active[0], 0.0)
        self.assertTrue(np.all((0 <= active) & (active <= 113 / 898)))

        def survival(age):
            if age <= 90:
                return (51 / 111) ** (age / 90)
            return (51 / 111) * (21 / 51) ** ((age - 90) / 30)

        for day in [60, 91, 189, 371, 553]:
            expected = 0.0
            for start, end, share in [(0, 91, 0.71), (91, 189, 0.21), (189, 553, 0.08)]:
                if day > start:
                    area, _ = quad(
                        survival, max(0, day - end), day - start, points=[90]
                    )
                    expected += area * share / (end - start)
            self.assertAlmostEqual(active[day * 24], expected * 113 / 898, places=12)

    def test_zero_exposure_and_recovery(self):
        none = clearance.simulate(self.days, self.drug * 0)
        for key in ["pet", "micro", "cap", "rate"]:
            np.testing.assert_array_equal(none[key], 0.0)
        fast = clearance.simulate(self.days, self.drug, recovery_days=7.0)
        slow = clearance.simulate(self.days, self.drug, recovery_days=56.0)
        np.testing.assert_array_equal(fast["pet"], slow["pet"])
        np.testing.assert_array_equal(none["aria"], slow["aria"])
        self.assertTrue(np.all(fast["micro"][1:] < slow["micro"][1:]))

    def test_invalid_inputs(self):
        for t, drug in [
            (self.days, -self.drug),
            (self.days[:-1], self.drug[:-1]),
            (self.days, self.drug[:-1]),
            (self.days**2, self.drug),
        ]:
            with self.assertRaises(ValueError):
                clearance.simulate(t, drug)
        with self.assertRaises(ValueError):
            clearance.simulate(self.days, self.drug, recovery_days=0.0)


if __name__ == "__main__":
    unittest.main()
