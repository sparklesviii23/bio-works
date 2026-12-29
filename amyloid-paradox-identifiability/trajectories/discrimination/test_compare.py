"""Numerical, statistical and input checks for the cross-trial experiment."""

import unittest

import numpy as np

from compare import (
    ARMS,
    FULL,
    MAIN,
    clinical,
    covariance,
    k,
    observed,
    p,
    paths,
    read,
    regimen,
    stats,
)
from transfer import active_contrasts, reference, together, transfer


class TestStudy(unittest.TestCase):
    def test_exact_pk(self):
        ref = k.exposure()
        every28 = regimen(ref, 10, 28)
        for key in ["serum", "csf", "input1", "input2"]:
            np.testing.assert_array_equal(regimen(ref, 10, 14)[key], ref[key])
            b = every28[key]
            self.assertGreaterEqual(b.min(), 0)
            a = b.copy()
            a[336:] += b[:-336]
            np.testing.assert_allclose(a, ref[key], atol=1e-10)
        # Compare with the separate exact Study 101 sample calculation.
        r = regimen(ref, 3, 28)
        j = 24 * (3 * 28 + 1)
        np.testing.assert_allclose(
            [r["serum"][j], r["csf"][j] * 150],
            k.phase1(*k.calibration())[-1],
            rtol=1e-11,
        )

    def test_timing_and_resolution(self):
        # Recompute the main and original replay scenarios with half-hour steps.
        for interval in [14, 28]:
            pk = regimen(k.exposure(steps=48), 10, interval)
            y = k.binding(pk, [k.Case(source="common"), k.Case(source="replay")])
            for i, name in enumerate([MAIN, "small_1_replay"]):
                if interval == 28 and i:
                    continue
                t = pk["days"]
                direct = p.direct(
                    t, y["free"][:, i], y["bound"][:, i], y["untreated"][:, i]
                )
                if interval == 14:
                    ref = p.area(t, direct)[-1]
                    rows = [
                        r
                        for r in read("timing.csv")
                        if r["scenario"] == name and r["model"] == "direct"
                    ]
                    expected = [float(r["pred"]) for r in rows]
                    if not i:
                        base = ref
                else:
                    ref = base
                    expected = [
                        float(r["pred"])
                        for r in read("clinical201.csv")
                        if r["arm"] == "10q4" and r["model"] == "direct"
                    ]
                np.testing.assert_allclose(
                    0.451 * p.sample(t, p.area(t, direct)) / ref, expected, atol=3e-6
                )

    def test_fast_limit(self):
        t = np.arange(0, 200, 0.25)
        x = 0.55 + 0.3 * np.sin(t)
        np.testing.assert_allclose(
            p.tau(t, x, "events", growth=0, lag=p.RECOVERY),
            paths(t, x)["direct"],
            atol=1e-14,
        )
        np.testing.assert_allclose(
            p.tau(t, np.ones_like(t), "soluble")[23 * 4], 0.5, atol=1e-11
        )

    def test_no_hidden_refit(self):
        # The full reference regimen must make identical predictions in both trials at every visit.
        rows = read("clinical201.csv")
        self.assertEqual(len([r for r in rows if r["model"] == "direct"]), 30)
        for r in read("timing.csv"):
            if r["scenario"] == MAIN and r["model"] in ("direct", "events", "soluble"):
                other = next(
                    a
                    for a in rows
                    if a["model"] == r["model"]
                    and a["week"] == r["week"]
                    and a["arm"] == FULL
                )
                self.assertAlmostEqual(float(r["pred"]), float(other["pred"]), places=8)
                if r["week"] == "79":
                    self.assertAlmostEqual(float(r["pred"]), 0.451)

    def test_shared_placebo(self):
        self.assertEqual(ARMS, ["2.5q2", "5q4", "5q2", "10q4", "10q2"])
        y, se = clinical()
        self.assertAlmostEqual(y[1, -1], 0.195)
        self.assertAlmostEqual(y[-1, -1], 0.397)
        for rho in [0, 0.5, 0.9]:
            cov = covariance(se, rho)
            np.linalg.cholesky(cov)
            np.testing.assert_allclose(cov[-5:, -5:], observed("cdrsb", 18)[1])
            self.assertAlmostEqual(cov[0, 6], rho * se[0, 0] * se[1, 0])
        high = next(
            r
            for r in active_contrasts()
            if r["month"] == 18 and r["measure"] == "cdrsb"
        )
        self.assertAlmostEqual(high["q2advantage"], 0.146)
        self.assertAlmostEqual(high["se"], np.hypot(0.169, 0.213))

    def test_paired_statistics(self):
        y, cov = observed("cdrsb", 18)
        a = np.arange(5) * 0.11
        b = np.arange(5) ** 2 * 0.02
        r = stats(y, cov, a, b)
        self.assertAlmostEqual(
            r["mse_diff"], np.mean((y - b) ** 2) - np.mean((y - a) ** 2)
        )
        self.assertAlmostEqual(stats(y, cov, a, a)["ideal_accuracy"], 0.5)
        self.assertAlmostEqual(
            r["ideal_accuracy"], stats(y, cov, b, a)["ideal_accuracy"]
        )
        self.assertAlmostEqual(r["diff_low"], -stats(y, cov, b, a)["diff_high"])

    def test_tau_transfer(self):
        self.assertAlmostEqual(
            reference("ttau", "linear"), (371 * 110.536 + 182 * (110.536 + 124.929)) / 2
        )
        r = next(
            r
            for r in transfer()
            if r["study"] == "CELIA" and r["arm"] == "high" and r["week"] == 76
        )
        self.assertEqual(r["observed"], 0.18)
        self.assertAlmostEqual(r["last_marker_gap"], 0.65)
        self.assertAlmostEqual(r["linear"], 1.738445, places=5)
        self.assertLess(r["saturating_2pct"], r["saturating_10pct"])
        self.assertLess(r["saturating_10pct"], r["linear"])
        high = [r for r in together() if r["scenario"] == MAIN and r["dose"] == 90]
        self.assertEqual(len(high), 2)
        self.assertAlmostEqual(high[0]["predicted"], 0.436121679 * 1.81 * 0.33)
        self.assertLess(high[0]["high"], high[0]["predicted"])
        self.assertLess(high[0]["observed"], 0)
