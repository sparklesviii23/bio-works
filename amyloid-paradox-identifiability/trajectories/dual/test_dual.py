"""Model invariants, counterfactual checks and numerical regression tests."""

import json
import unittest
from unittest.mock import patch

import numpy as np
from numpy.testing import assert_allclose
from scipy.optimize import nnls

from analysis_dual import OUT, estimate_rows, evaluate, matrices, scenario
from diagnostics import perturb_fit
from model import (
    BASE,
    CAP,
    FU,
    HERE,
    KP,
    PET,
    PET_T,
    TARGET,
    V,
    calibrate,
    control,
    design,
    rhs,
    run,
    single,
)
from screen import parameters, profile, solve


class DualTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.p = calibrate(BASE)
        cls.sim = scenario(cls.p)
        cls.x = matrices(cls.sim)
        cls.ex = json.loads((OUT / "examples.json").read_text())

    def test_primary_sources(self):
        assert_allclose(TARGET, [1.59, 1.45])
        assert_allclose(V["gap"], [0.067, 0.172, 0.228, 0.366, 0.390, 0.451])
        assert_allclose(FU["delayed"][:3] - FU["early"][:3], [0.35, 0.39, 0.38])
        self.assertLess(np.max(np.abs(CAP * self.sim[0]["P"][PET_T] - PET)), 0.35)

    def test_no_drug(self):
        s = single(self.p, start=99)
        for k in ["P", "C", "H", "S", "R", "L", "D", "IS", "IT"]:
            assert_allclose(s[k], 0, atol=1e-12)
        assert_allclose(s["F"], s["U"], atol=1e-12)

    def test_switch(self):
        a, b, c = self.sim
        for key in ["P", "F", "C", "S", "R", "L", "D", "IS", "IT"]:
            assert_allclose(a[key][:19], c[key][:19])
        assert_allclose(design(b)[:19], 0, atol=1e-12)
        self.assertLess(c["C"][36], 0.001)
        self.assertAlmostEqual(c["P"][54], a["P"][18] / 2, places=7)

    def test_mass_balance_and_preserved_total(self):
        s = self.sim[0]
        weak = single(self.p | {"capture": 0.05, "eta": 0.17})
        assert_allclose(s["M"], weak["M"], atol=1e-12)
        self.assertGreater(abs(s["F"][12] - weak["F"][12]), 0.6)
        t = s["time"]
        r = self.p["rf"]
        exact = self.p["m"] * KP / (r - KP) * (np.exp(-KP * t) - np.exp(-r * t))
        assert_allclose(s["M"] - s["U"], exact, atol=1e-6)
        z = np.array([0.25, 0.4, 0.75, 0.35, 0.2, 0.1, 0.05, 0, 0])
        f = rhs(6, z, 1, self.p)
        self.assertAlmostEqual(
            f[1] + f[2],
            r * (control(6, self.p) - z[1] - z[2]) + self.p["m"] * KP * (1 - z[0]),
        )

    def test_activity(self):
        for rho in [0, 0.5, 1]:
            a = single(self.p | {"rho": rho})
            assert_allclose(a["H"], a["U"] - a["M"] + (1 - rho) * a["C"], atol=1e-12)
            if rho == 1:
                self.assertLess(a["H"][12], 0)
            if rho == 0:
                self.assertGreater(a["H"][12], 0)

    def test_numerical_convergence(self):
        for p in [self.p, self.ex["matched"]["params"]]:
            a, b = single(p), single(p, dt=1 / 16)
            for key in a:
                assert_allclose(a[key], b[key], atol=2e-5)

    def test_vectorized_solver(self):
        rng = np.random.default_rng(42)
        ys = rng.normal(size=(30, 6))
        x = self.x[0][:6]
        assert_allclose(perturb_fit(x, ys), [nnls(x, y)[0] for y in ys], atol=2e-9)
        xs = rng.normal(size=(30, 6, 3))
        assert_allclose(
            solve(xs, V["gap"]), [nnls(x, V["gap"])[0] for x in xs], atol=1e-10
        )

    def test_ensemble_integration(self):
        p = calibrate(parameters(20))
        s = run(p, end=36)
        for key in ["F", "C"]:
            self.assertTrue(np.all(s[key] >= -1e-12))
        for i in [3, 15]:
            z = single(
                {
                    k: np.asarray(v).ravel()[i] if np.size(v) > 1 else v
                    for k, v in p.items()
                },
                end=36,
            )
            for key in ["F", "C", "M", "S", "R", "T", "IS", "IT"]:
                assert_allclose(s[key][:, i], z[key])

    def test_fit_exclusions(self):
        for mode in ["full", 0.25]:
            a = evaluate(*self.x, mode)
            for i in range(6):
                y = V["gap"].copy()
                y[i] += 100
                b = estimate_rows(self.x[0][:6], y, mode, np.arange(6) != i)
                self.assertAlmostEqual(self.x[0][i] @ b, a["loo"][i])
            if mode == 0.25:
                self.assertAlmostEqual(a["components"][2] / a["core"][-1], 0.25)
            fu = FU.copy()
            fu["early"][3:] = 100
            with patch("analysis_dual.FU", fu):
                b = evaluate(*self.x, mode)
            assert_allclose(a["arms"]["switch"]["early"], b["arms"]["switch"]["early"])

    def test_model_comparisons(self):
        fits = json.loads((OUT / "fits.json").read_text())
        self.assertAlmostEqual(fits["full"]["coefficients"][2], 0)
        self.assertGreater(fits["tau"]["ole"][-1], 3)
        self.assertLess(fits["stress_tau"]["ole_rmse"], 0.04)
        self.assertLess(fits["rate"]["loo_rmse"], fits["full"]["loo_rmse"])
        x, d, off = self.x
        v = profile(x[None, :, :], d[None, :9, :], off[None, 8, :])
        self.assertAlmostEqual(v["loo"][0], fits["full"]["loo_rmse"])
        self.assertAlmostEqual(
            v["switch_long"][0], fits["full"]["arms"]["switch"]["rmse_42_60"]
        )

    def test_pathway_interventions(self):
        z = json.loads((OUT / "ablations.json").read_text())
        for name in ["primary", "stress_tau"]:
            for key in ["fixed_core", "fixed_ole"]:
                assert_allclose(z["both_inputs_off"][name][key], 0, atol=1e-12)
                assert_allclose(
                    np.array(z["no_soluble_signal"][name][key])
                    + z["no_direct_plaque_signal"][name][key],
                    z["intact"][name][key],
                    atol=1e-12,
                )
                assert_allclose(
                    z["active_bound"][name][key], z["no_binding"][name][key], atol=1e-12
                )
        self.assertLess(z["no_tau_entry"]["stress_tau"]["fixed_ole"][-1], 0.03)

    def test_frozen_examples(self):
        self.assertEqual(self.ex["index"], 306)
        self.assertEqual(len(self.ex["shared_indices"]), 14)
        a, b = self.ex["matched"]["models"].values()
        self.assertLess(abs(a["ole"][-1] - b["ole"][-1]), 0.001)
        self.assertGreater(b["interruption"][8] - a["interruption"][8], 0.20)
        self.assertGreater(b["components"][-1], 0.14)
        self.assertLess(abs(a["components"][-1]), 1e-10)
        self.assertNotIn("/*DATA*/null", (HERE / "lab.html").read_text())


if __name__ == "__main__":
    unittest.main()
