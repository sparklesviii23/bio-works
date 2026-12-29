"""Numerical, extraction and prediction checks."""

import unittest

import numpy as np
from numpy.testing import assert_allclose

from common_study import load
from contrast import (
    LEVEL,
    MODES,
    SHAPES,
    endpoint_counterexample,
    original,
    simulate,
    weights,
)
from forecast import populations, simulate_trials
from human import match, pool, regression


class TestSynaptic(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.p = original()
        cls.w = weights(cls.p)

    def test_exact_synaptic_contrast(self):
        for shape, f in zip(SHAPES, [1, 1 / 3, 1 / 3], strict=True):
            z = simulate(self.p, self.w, "fully_fixed", shape)
            for k in ["R", "L", "D", "IT", "B"]:
                assert_allclose(z[k], 0)
            assert_allclose(z["IS"][18], LEVEL * f, atol=1e-12)
            assert_allclose(z["A"][18], LEVEL * f * self.w["A"][:, 1], atol=1e-12)

    def test_persistent_mixed_response(self):
        z = simulate(self.p, self.w, "tau_fixed")
        expected = (1 - self.p["plaque"]) * LEVEL * (1 - 2 ** (-18 / self.p["hr"]))
        assert_allclose(z["R"][18], expected, atol=1e-11)
        assert_allclose(z["B"][18], self.w["B"][:, 1] * expected)
        assert_allclose(z["IT"], 0)

    def test_step_and_scale(self):
        for mode in MODES:
            z = simulate(self.p, self.w, mode, "pulse")
            y = simulate(self.p, self.w, mode, "pulse", dt=1 / 32, level=LEVEL / 2)
            for k in z:
                assert_allclose(z[k], 2 * y[k], atol=2e-7)

    def test_hidden_intervals(self):
        x, z = endpoint_counterexample(self.p, self.w)

        def drive(t):
            intervals = t - 3 * np.arange(x.shape[1])
            return (
                LEVEL
                * np.sin(np.pi * intervals / 3) ** 2
                * ((intervals > 0) & (intervals < 3))
            ) @ x.T

        check = simulate(self.p, self.w, drive=drive, dt=1 / 32)
        for k in ["L", "D", "R", "S"]:
            assert_allclose(z[k][-1], 0, atol=1e-8)
            assert_allclose(check[k][-1], 0, atol=2e-7)
        for k in ["A", "B"]:
            self.assertTrue(np.all(z[k][-1] > 0))
            assert_allclose(z[k], check[k], atol=2e-7)

    def test_no_outcome_matching(self):
        data = np.array(
            [[30, 1, 1, 10], [34, 1, 1, 14], [32, 1, 0, 20], [25, 1, -1, 50]], float
        )
        a, b = match(data, 5)
        self.assertEqual(len(a), 2)
        data[:, -1] = [1, 2, 3, 4]
        c, d = match(data, 5)
        assert_allclose(a[:, :3], c[:, :3])
        assert_allclose(b[:, :3], d[:, :3])

    def test_leave_one_out(self):
        rng = np.random.default_rng(434)
        d = rng.normal(size=(70, 4))
        d[:, 2] = rng.choice([-1, 0, 1], size=len(d))
        x = np.c_[np.ones(70), d[:, :2], d[:, 2] == 1]
        y = d[:, 3]
        errors = []
        for i in range(len(x)):
            others = np.arange(len(x)) != i
            errors.append(
                y[i] - x[i] @ np.linalg.lstsq(x[others], y[others], rcond=None)[0]
            )
        assert_allclose(
            regression(d)["loo_rmse"][1], np.sqrt(np.mean(np.square(errors)))
        )

    def test_source_summaries(self):
        h = load("human")
        self.assertEqual(h["audit"]["matches"], 70)
        for a in h["matches"]:
            self.assertLessEqual(a["mean_range"][0], a["mean"])
            self.assertGreaterEqual(a["mean_range"][1], a["mean"])
        for row in h["progression"].values():
            b = np.log([r["hr"] for r in row["by_cohort"]])
            se = np.log([r["ci"][1] for r in row["by_cohort"]]) - b
            assert_allclose(pool(b, se / 1.959964)["hr"], row["hr"], rtol=1e-6)

    def test_recovery_refits(self):
        from persistence import run

        coarse = load("persistence")["results"]
        fine = run(dt=1 / 32)["results"]
        self.assertEqual(coarse[-1]["shared"], 14)
        self.assertEqual(coarse[0]["shared"], 8)
        self.assertLess(coarse[0]["paired_delta"][0], 0)
        self.assertGreater(coarse[0]["paired_delta"][2], 0)
        for a, b in zip(coarse, fine, strict=True):
            self.assertEqual(a["shared"], b["shared"])
            assert_allclose(a["refit_original"], b["refit_original"], atol=1e-6)

    def test_forecast(self):
        c = np.array([0, 0.1, 0.2])
        for h in [0.0, 0.20]:
            theoretical = populations(c, 0.70, h, 1.0)
            actual = simulate_trials(c, 0.7, h, 1.0, n=1500, rep=500)
            assert_allclose(
                theoretical["marker_slope"], actual["median_coef"], atol=0.006
            )
            if h == 0:
                self.assertEqual(theoretical["delta_r2"][0], 0.0)
            else:
                self.assertGreater(theoretical["delta_r2"][0], 0.0)
