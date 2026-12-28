"""Numerical, isolation and evidence checks for the aggregate timing experiments."""

import json
import unittest
from unittest.mock import patch

import numpy as np
from numpy.testing import assert_allclose

from alternatives import competing, slowing
from analyze import covariance, diagnostic, more_checks, profile
from beyond import projection
from extended import full_fit
from models import HERE, OLE, V, X, fit, pet_kernels, score, shapes
from nonlinear import joint_screen, latent, response


class TimingTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.lib = shapes()

    def test_primary(self):
        assert_allclose(V["gap"], [0.067, 0.172, 0.228, 0.366, 0.390, 0.451])
        for prefix in ("", "alt_"):
            assert_allclose(
                V[prefix + "gap"], V[prefix + "p"] - V[prefix + "t"], atol=0.00101
            )
        a = more_checks()
        self.assertAlmostEqual(a["anchored_quadratic"][3], 0.451 * (53 / 79) ** 2)
        self.assertAlmostEqual(
            a["min_other_share_for_exact_means"][3], 0.657272236263367
        )

    def test_pet_exact(self):
        t = np.array([0.0, 0.5, 1.0, 2.0])
        p, q, r = pet_kernels(t, np.array([0.0, 1.0]), np.array([0.0, 1.0]))
        assert_allclose(p, [0, 0.5, 1, 1])
        assert_allclose(q, [0, 0.125, 0.5, 1.5])
        assert_allclose(r, [0, 0.125 / 6, 1 / 6, 7 / 6])

    def test_all_shapes(self):
        self.assertEqual(len(self.lib), 26)
        for k, f in self.lib.items():
            self.assertEqual(f.shape.shape, (len(f.params), 6))
            self.assertTrue(np.all(np.isfinite(f.shape)))
            assert_allclose(f.shape[:, -1], float(k != "null"))
            if f.future is not None:
                assert_allclose(f.late[:, -1], 1, atol=1e-12)
        for k in ("amplify", "pet2"):
            self.assertTrue(np.all(self.lib[k].shape <= X**2 + 1e-10))

    def test_exact_equivalences(self):
        for k, j in [("fast", "turnover"), ("fast", "pulse"), ("waning", "reversible")]:
            assert_allclose(self.lib[k].shape, self.lib[j].shape)
            assert_allclose(self.lib[k].future, self.lib[j].future)
        for r in profile():
            self.assertGreater(r["off_avoided"][-1], r["off_reversible"][-1])
            self.assertAlmostEqual(
                r["off_reversible"][-1], r["endpoint"] * 2 ** (-18 / r["half_months"])
            )

    def test_shift(self):
        assert_allclose(self.lib["rate"].future, 1)
        assert_allclose(self.lib["cascade"].future[0], 2 * OLE - 1)
        assert_allclose(self.lib["pet_hill"].future[:, -1], 0, atol=1e-10)

    def test_actual_holdout(self):
        for k in ["rate", "reversible", "pet_hill", "two"]:
            f = self.lib[k]
            original = score(f)
            for i in range(6):
                z = V.copy()
                z["gap"][i] += 111
                z["p"][i] += 111
                with patch("models.V", z):
                    self.assertAlmostEqual(score(f)["loo"][i], original["loo"][i])
        self.assertLess(score(self.lib["rate"])["loo_rmse"], 0.031)
        self.assertGreater(score(self.lib["cascade"])["loo_rmse"], 0.12)

    def test_covariance(self):
        for k in ["independent", "AR_0.85", "CS_0.8", "brownian"]:
            cov = covariance(k)
            self.assertGreater(np.linalg.eigvalsh(cov).min(), 0)
            assert_allclose(np.sqrt(cov.diagonal()), (V["high"] - V["low"]) / 3.92)
        d = diagnostic(False, "AR_0.6", 13, n=1200)
        assert_allclose(d["2"]["excess"], V["gap"][:-1] - X[:-1] ** 2 * V["gap"][-1])
        self.assertGreater(d["1"]["one_sided_max_tail"], d["2"]["one_sided_max_tail"])

    def test_refitting_recovers_known_curve(self):
        f = self.lib["reversible"]
        i, a, _ = fit(f, 0.31 * f.shape[3], np.ones(6, bool))
        self.assertEqual(i, 3)
        self.assertAlmostEqual(a, 0.31)

    def test_linked(self):
        p, t, d = latent(np.r_[X, OLE], 0, 2, 1)
        assert_allclose(response(p, 1, 0.1), p)
        assert_allclose(d[:6], p[:6])
        self.assertAlmostEqual(1 - t[5], 1.5 / 5.5)
        z = joint_screen()
        self.assertLess(z["compression"]["gap_loo"], z["linear"]["gap_loo"])
        self.assertGreater(z["compression"]["delayed_minus_early"][-1], 1.0)

    def test_slowing_and_signs(self):
        alt = slowing()
        self.assertAlmostEqual(alt["proportion"]["fraction"], 0.28)
        self.assertAlmostEqual(alt["speed"]["fraction"], 0.30)
        self.assertTrue(
            np.all(np.diff(list(competing()["isolated_sink"].values())) > 0)
        )
        self.assertAlmostEqual(
            competing()["pet0 plus rate"][3]["gap_loo"],
            score(self.lib["rate"])["loo_rmse"],
        )

    def test_extended_and_extrapolation(self):
        full = full_fit()
        long = projection()
        for k, r in long.items():
            assert_allclose(
                r["smooth"]["early"], full[k]["3"]["first_treated"], atol=1e-11
            )
        with patch("beyond.LONG", np.full(4, 100.0)):
            changed = projection()
        for k in long:
            assert_allclose(
                long[k]["slope_change"]["projection"],
                changed[k]["slope_change"]["projection"],
            )
        self.assertAlmostEqual(
            long["rate"]["slope_change"]["projection"][-1], 5.498, places=3
        )

    def test_markers_hold_observed_knots_fixed(self):
        from markers import inputs, screen

        result = screen()
        for name, _, m, v in inputs():
            for case in result[name].values():
                for month, value in zip(m, v):
                    if month in V["month"]:
                        i = list(V["month"]).index(month)
                        self.assertAlmostEqual(
                            case["level"]["anchored"][i], V["gap"][-1] * value / v[-1]
                        )
                self.assertAlmostEqual(case["integral"]["anchored"][-1], V["gap"][-1])

    def test_bundle(self):
        file = (HERE / "compare.html").read_text()
        self.assertNotIn("/*DATA*/null", file)
        saved = json.loads((HERE / "results" / "fits.json").read_text())
        self.assertEqual(set(saved), set(self.lib))
        for k, r in saved.items():
            assert_allclose(r["curve"], score(self.lib[k])["curve"])


if __name__ == "__main__":
    unittest.main()
