"""Numerical, causal and statistical regression checks for the matched-brain study."""

import csv
import unittest

import numpy as np

from experiment import SD_NG, need, power
from model import ARMS, OUT, OUTCOMES, Brain, Design, blockade, four, p, sample, window


class Checks(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.b = Brain()
        cls.direct = cls.b.run(w=0)
        cls.tau = cls.b.run(w=1)

    def test_shared_baseline(self):
        for result in (self.direct, self.tau):
            for a in ARMS:
                for key in OUTCOMES:
                    self.assertAlmostEqual(result[a][key][0], 0)
                self.assertAlmostEqual(result[a]["tau_activity"][0], 100)
                np.testing.assert_allclose(
                    result[a]["free"] + result[a]["bound"], self.b.untreated, atol=2e-8
                )
                for key in [
                    "free",
                    "bound",
                    "amyloid_block",
                    "tau_block",
                    "tau_activity",
                ]:
                    np.testing.assert_array_equal(self.direct[a][key], self.tau[a][key])

    def test_monotherapy_scale(self):
        for result, week27 in [(self.direct, 0.1495331876), (self.tau, 0.1458260811)]:
            self.assertAlmostEqual(result["amyloid"]["cdr"][-1], 0.451)
            self.assertAlmostEqual(result["amyloid"]["cdr"][189 * 24], week27, 8)
        self.assertAlmostEqual(self.direct["amyloid"]["ng"][-1], 89.66)

    def test_independent_inputs(self):
        for r in (self.direct, self.tau):
            np.testing.assert_array_equal(r["amyloid"]["free"], r["both"]["free"])
            np.testing.assert_array_equal(r["tau"]["tau_block"], r["both"]["tau_block"])
            no = self.b.run(Design(efficacy=0))
            np.testing.assert_allclose(no["amyloid"]["ng"], no["both"]["ng"], atol=1e-8)
        z = self.tau["tau"]["tau_block"] / 100
        np.testing.assert_allclose(
            self.tau["both"]["tau_activity"],
            self.tau["amyloid"]["tau_activity"] * (1 - z),
            atol=1e-12,
        )

    def test_identical_monotherapies(self):
        a, b = [self.b.run(Design(pathway="matched"), w) for w in (0, 1)]
        for arm in ARMS[:-1]:
            for key in OUTCOMES:
                np.testing.assert_allclose(a[arm][key], b[arm][key], atol=1e-9)
        self.assertGreater(a["both"]["ng"][2016] - b["both"]["ng"][2016], 70)

    def test_exact_confound(self):
        # Even with perfect precision a direct path with shared downstream interference can duplicate tau.
        a = self.b.run(Design(pathway="matched", interference=1), 0)
        b = self.b.run(Design(pathway="matched"), 1)
        for arm in ARMS:
            for key in OUTCOMES:
                np.testing.assert_allclose(a[arm][key], b[arm][key], atol=1e-9)

    def test_fixed_tau(self):
        r = self.b.run(Design(overlap="clamp"))
        np.testing.assert_array_equal(
            r["tau"]["tau_activity"], r["both"]["tau_activity"]
        )
        for key in OUTCOMES:
            np.testing.assert_array_equal(r["tau"][key], r["both"][key])
        d = self.b.run(Design(overlap="clamp"), 0)
        self.assertAlmostEqual(four(sample(d, "ng", 2016))[2], 0.0, 9)

    def test_pulse(self):
        r = self.b.run(Design(schedule="pulse"))
        self.assertAlmostEqual(r["tau"]["tau_block"][56 * 24], 0)
        self.assertAlmostEqual(r["tau"]["tau_block"][63 * 24], 40)
        ratios = []
        for day in [56, 140, 189]:
            x, y, _ = four(sample(r, "ng", day * 24))
            ratios.append(y / x)
        np.testing.assert_allclose(ratios, [1, 0.20072336, 0.97676142], atol=1e-7)

    def test_time_resolution(self):
        ref = Brain(48).run()
        for key in OUTCOMES:
            for a in ARMS:
                for d in [28, 84, 189, 553]:
                    self.assertAlmostEqual(
                        ref[a][key][48 * d], self.tau[a][key][24 * d], delta=0.001
                    )

    def test_design_inputs(self):
        with self.assertRaises(ValueError):
            Design(efficacy=1.1)
        with self.assertRaises(ValueError):
            self.b.run(w=-1)
        with self.assertRaises(ValueError):
            blockade(self.b.t, 7, 5, 1)
        t = np.arange(100.0)
        self.assertAlmostEqual(window(t, t)[99], 92)
        self.assertAlmostEqual(window(t, np.ones_like(t))[7], 0.5)

    def test_noise_and_sizes(self):
        self.assertAlmostEqual(power(0, 1), 0.05)
        n = need(69.238, 2 * SD_NG)
        self.assertEqual(n, 128)
        self.assertGreater(power(69.238, 2 * SD_NG / np.sqrt(n)), 0.8)
        with (OUT / "replicates.csv").open() as f:
            rows = list(csv.DictReader(f))
        for r in rows:
            self.assertAlmostEqual(
                sum(
                    float(r[k])
                    for k in ("both_fit", "both_rejected", "tau_only", "direct_only")
                ),
                1.0,
            )
        sel = next(
            r
            for r in rows
            if r["readout"] == "ng" and r["truth"] == "1" and r["n_per_arm"] == "200"
        )
        self.assertAlmostEqual(
            float(sel["tau_only"]) + float(sel["both_rejected"]),
            power(69.238, 2 * SD_NG / np.sqrt(200)),
            delta=0.006,
        )

    def test_delayed_and_dose(self):
        r = self.b.run(Design(schedule="late"))
        np.testing.assert_allclose(
            r["amyloid"]["cdr"][:2017], r["both"]["cdr"][:2017], atol=1e-10
        )
        low = self.b.run(Design(access=0.25))
        self.assertLess(low["amyloid"]["ng"][2016], self.tau["amyloid"]["ng"][2016])

    def test_calibration_is_shared(self):
        for w in [0, 0.5, 1]:
            r = self.b.run(w=w)
            self.assertAlmostEqual(r["amyloid"]["cdr"][-1], p.GAP[-1])
            np.testing.assert_allclose(r["tau"]["ng"], self.direct["tau"]["ng"])
            self.assertGreaterEqual(r["both"]["injury"].min(), -1e-9)
            self.assertLessEqual(r["both"]["injury"].max(), 100)


if __name__ == "__main__":
    unittest.main()
