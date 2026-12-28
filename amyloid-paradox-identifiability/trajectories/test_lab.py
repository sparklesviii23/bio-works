"""Run after evidence.py. All invented rows here are unit-test fixtures only."""

import csv
import math
import unittest
from collections import Counter

import numpy as np

from audit import FIELDS, audit
from evidence import HERE, analyze, load, trial_contrasts, trial_data, volume_check
from experiment import dynamics, matched, pairings
from timing import timing


class Tests(unittest.TestCase):
    def test_published(self):
        a, g, y = load()
        self.assertEqual((len(a), g.sum(), y.shape), (93, 46, (93, 6)))
        out = analyze(a, g, y)["outcomes"]
        self.assertAlmostEqual(out["temporal"]["slope_difference"], 0.0133474242)
        for key in ["global", "temporal", "Q1_minus_Q4"]:
            self.assertGreater(out[key]["bootstrap_95"][0], 0)
            self.assertGreater(out[key]["delete_one_range"][0], 0)
        self.assertAlmostEqual(
            out["Q1_minus_Q4"]["slope_difference"],
            out["Q1"]["slope_difference"] - out["Q4"]["slope_difference"],
        )
        self.assertEqual(trial_contrasts()["effect_difference"], 0.02)

    def test_cases(self):
        with open(HERE / "cases.csv", newline="") as f:
            rows = list(csv.DictReader(f))
        self.assertTrue(all(None not in r and r["doi"].startswith("10.") for r in rows))
        self.assertEqual(len({(r["report"], r["case"]) for r in rows}), 9)
        # S1 also reports a baseline volume, only two visits report paired changes.
        paired = [
            r
            for r in rows
            if r["report"] == "Wang"
            and all("TLG" in r[k] for k in ("amyloid_pet", "tau_pet"))
        ]
        self.assertEqual(sorted(r["case"] for r in paired), ["S1", "S2"])
        self.assertTrue(all(r["visit"] == "2 months" for r in paired))

    def test_volume_product(self):
        for kind in ("amyloid_pet", "tau_pet"):
            x = volume_check()[kind]
            lo, hi = x["rounding_range_pct"]
            self.assertTrue(lo < 0 < hi)
            self.assertLess(abs(x["implied_mean_SUV_change_pct"]), 0.1)
            product = (1 + x["implied_mean_SUV_change_pct"] / 100) * (
                1 + x["volume_change_pct"] / 100
            )
            self.assertAlmostEqual(product, 1 + x["product_change_pct"] / 100)

    def test_marginals(self):
        p = pairings()

        def counts(which):
            return Counter(v for v, w in zip(p[which], p["weight"]) for _ in range(w))

        self.assertEqual(counts("mixed"), counts("constant"))
        self.assertEqual(
            p["control_mean"], trial_data()["CLARITY_AD"]["placebo_change"]
        )
        self.assertEqual(p["treated_mean"], trial_data()["CLARITY_AD"]["treat_change"])
        self.assertEqual(
            {round(1 - v / u, 5) for u, v in zip(p["control"], p["mixed"])}, {0.0, 0.6}
        )
        self.assertEqual(p["fraction_60pct_in_mixed"], 17 / 45)

    def test_am1_and_am7(self):
        for d in [0.1, 2.0, 5.0]:
            for t in [0.5, 1.0, 1.5]:
                limit = t / (2 * d + t)
                self.assertAlmostEqual(dynamics(t, d, 0, 0)["relative"], limit)
                for lam in [0.01, 0.15, 0.3]:
                    v = math.expm1(lam * t)
                    r = (v - lam * t) / (v - lam * t + math.expm1(lam * d) * v)
                    self.assertLess(r, limit)
                    self.assertAlmostEqual(dynamics(t, d, lam, 0)["relative"], r)
                z = math.log(2) * t / 0.25
                self.assertAlmostEqual(
                    dynamics(t, d, 0, 0.25)["relative"],
                    (1 - 2 * (z - 1 + math.exp(-z)) / z**2) * limit,
                )

    def test_independent_integral(self):
        # Midpoint quadrature of amyloid exposure against the tau response kernel.
        for lam in [0.0, 0.15]:
            t, d, half = 1.5, 2.0, 0.25
            x = t * (np.arange(20000) + 0.5) / 20000
            kernel = np.expm1(lam * (t - x)) / lam if lam else t - x
            expected = t * np.mean(
                (1 - np.exp(-math.log(2) * x / half)) * (1.4 * kernel + 0.3)
            )
            self.assertAlmostEqual(
                dynamics(t, d, lam, half, 0.3, 0.2, 1.4)["absolute"], expected, places=7
            )

    def test_timing(self):
        for lam in [0, 0.1, 0.5]:
            for half in [0, 0.25, 1]:
                for direct in [0.0, 0.85]:
                    for alpha in [0.1, 2.0]:
                        v = [
                            dynamics(t, 2, lam, half, direct, 0.4, alpha)["absolute"]
                            for t in [0.25, 0.5, 0.75, 1, 1.25, 1.5]
                        ]
                        for i, z in enumerate(v, 1):
                            self.assertLessEqual(
                                z, v[-1] * (i / 6) ** (1 if direct else 2) + 1e-10
                            )
        out = timing()
        self.assertEqual(
            out["cascade_bound"]["exact_bound_for_rounded_gaps"], "153/1300"
        )
        self.assertEqual(
            out["nondecreasing_benefit_rate_bound"]["exact_bound_for_rounded_gaps"],
            "21/500",
        )
        for key in ("cascade_bound", "nondecreasing_benefit_rate_bound"):
            self.assertTrue(out[key]["power_curve_attains_bound"])
        for key in ["cascade", "direct_plus_cascade"]:
            self.assertAlmostEqual(
                matched()[key]["months"]["18"]["relative"], 0.45 / 1.66
            )

    def test_audit(self):
        def row(kind, day, series="single", who="TEST", study="synthetic", arm="mock"):
            return dict(zip(FIELDS, [study, who, arm, str(day), kind, series, "1"]))

        scans = [row(k, t) for t in [0, 500] for k in ("amyloid_pet", "tau_pet")]
        mem = [row("memory", t) for t in [10, 510]]

        def n(rows, **kwargs):
            return sum(
                c["memory_two_aligned_triples"] for c in audit(rows, **kwargs)["groups"]
            )

        self.assertEqual(n(scans + mem), 1)
        self.assertEqual(n(scans + mem, span=730), 0)
        self.assertEqual(n(scans + mem, window=5), 0)
        for change in [
            {"series": "different"},
            {"person": "other"},
            {"study": "other"},
            {"kind": "clinical"},
            {"day": "120"},
        ]:
            self.assertEqual(n(scans + [mem[0], {**mem[1], **change}]), 0)
        for bad in [mem[1], {**mem[1], "arm": "unknown"}, {**mem[1], "value": "nan"}]:
            with self.assertRaises(ValueError):
                audit(scans + mem + [bad])


if __name__ == "__main__":
    unittest.main()
