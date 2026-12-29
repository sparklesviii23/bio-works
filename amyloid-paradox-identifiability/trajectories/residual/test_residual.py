"""Reproducibility checks for the assay, propagation experiment and model comparison."""

import json
import unittest

import numpy as np
from numpy.testing import assert_allclose

from bridge import ASSAYS, IDS, KEYS, OBS, OUT, ode, original, weights
from coupling import perturb
from dynamics import lag, study201, trajectory
from residual import HIGH, remaining


def result(file):
    return json.loads((OUT / (file + ".json")).read_text())


class ResidualTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.p = original()
        cls.w = weights(cls.p)

    def test_mixture_equivalence(self):
        self.assertAlmostEqual(HIGH, 15.4 / 44.5)
        for h, row in result("assays")["assumptions"].items():
            for case in row["cases"]:
                for k, share in enumerate(["lower_bound_share", "higher_bound_share"]):
                    self.assertLessEqual(case[share], 1)
                    self.assertAlmostEqual(
                        (1 - case[share] * (1 - case["rho"])) ** float(h),
                        remaining(ASSAYS[k]),
                    )

    def test_conditional_saturation(self):
        for case in result("assays")["occupancy_sensitivity"]:
            b = case["high_capture"]
            odds = b / (1 - b)
            b_low = odds / (odds + 10 ** case["slope"])
            for i, fraction in enumerate((b_low, b)):
                self.assertAlmostEqual(
                    1 - fraction * (1 - case["residual"]), remaining(ASSAYS[i])
                )

    def test_affine(self):
        a, b, c = [ode.run(self.p | {"rho": r}, end=36) for r in [0, 0.3, 1]]
        for k in ["P", "F", "C", "M"]:
            assert_allclose(a[k], c[k], atol=1e-13)
        for k in ["H", "S", "R", "L", "D", "IS", "IT"]:
            assert_allclose(b[k], 0.7 * a[k] + 0.3 * c[k], atol=1e-12)

    def test_switch(self):
        ref = ode.run(self.p, stop=18, end=42)
        times = np.arange(43)
        actual = trajectory(self.p, times, lambda t: int(t < 18))
        for k in ode.STATE:
            assert_allclose(ref[k], actual[k], atol=1e-13)
        with self.assertRaises(ValueError):
            trajectory(self.p, np.array([0.0, 0.39]), lambda _: 1)

    def test_cut(self):
        row = perturb(self.p, self.w, {"syn_drive": 0.0})
        self.assertGreater(row["S"]["loss"][0], 0.0)
        for k in ["L", "D", "R"]:
            self.assertIsNone(row[k]["t50"])
            assert_allclose(row[k]["loss"], 0.0)
        assert_allclose(row["B"], 0.0)
        self.assertGreater(row["A"][0], 0.0)

    def test_timing_convergence(self):
        a = result("timing")["times"]
        b = lag(self.p, 1 / 32)
        for k in "SRLD":
            assert_allclose(a[k]["t50"], b[k]["t50"], atol=0.005)
            assert_allclose(a[k]["pulse_peak"], b[k]["pulse_peak"], atol=0.063)
        for k, l in zip("SRL", "RLD"):
            self.assertTrue(np.all(b[k]["t50"] < b[l]["t50"]))

    def test_gap_transfer(self):
        ref = result("phase2")["cases"]["24_158"]
        actual = study201(self.p, self.w, wash=158, dt=1 / 16)
        self.assertAlmostEqual(actual["plaque_retained"], 2 ** (-24 / 158))
        for key in KEYS:
            assert_allclose(actual[key]["anchored"][:, 0], OBS[0])
            assert_allclose(actual[key]["raw"], ref[key]["raw"], atol=1e-6)
            for mode, error in [("anchored", "anchor_error"), ("raw", "raw_error")]:
                residual = np.array(ref[key][mode])[:, 1:] - OBS[1:]
                assert_allclose(ref[key][error], np.sqrt((residual**2).mean(axis=1)))
        self.assertEqual(ref["scores"]["anchor_error"]["closer_A"], len(IDS))
        self.assertEqual(ref["scores"]["raw_error"]["closer_B"], len(IDS))
        self.assertLess(
            result("challenges")["constant_rmse"], ref["scores"]["anchor_error"]["a"][1]
        )

    def test_paired_sets(self):
        x = result("screen")
        self.assertEqual(x["reproduction"]["shared"], len(IDS))
        self.assertEqual(len(x["sweep"]), 22)
        transfer = {row["rho"]: row for row in result("joint")}
        for passed, row in zip(result("passing"), x["sweep"], strict=True):
            self.assertEqual(row["shared"], len(set(passed["A"]) & set(passed["B"])))
            if row["shared"]:
                self.assertEqual(transfer[row["rho"]]["shared_n"], row["shared"])
        self.assertGreater(transfer[0.0]["shared_n"], 0)
        self.assertGreater(transfer[0.30]["shared_n"], 0)
