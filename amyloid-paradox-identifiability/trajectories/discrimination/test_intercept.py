"""Numerical and statistical checks for the INTERCEPT-AD contrast."""

import csv
import math
import tempfile
import unittest
from pathlib import Path

import intercept as model


class TestIntercept(unittest.TestCase):
    def test_driver_anchored(self):
        for arm, (end, _, c, _, _) in model.ARMS.items():
            t, driver = model.effect_input(arm)
            self.assertEqual(t[-1], end)
            self.assertEqual(driver[0], 0.0)
            self.assertAlmostEqual(driver[-1], c / (model.EC50 + c))
            self.assertTrue(((driver >= 0) & (driver <= 1)).all())

    def test_analytical_saturation(self):
        syn = model.p.RECOVERY
        tau = 23.0 / math.log(2)
        for arm, (end, *_) in model.ARMS.items():
            for delay in (0, 28):
                t = max(0, end - delay)
                fast = math.exp(-t / syn)
                slow = math.exp(-t / tau)
                for path in model.PATHS:
                    expected = (
                        1 - (tau * slow - syn * fast) / (tau - syn)
                        if path == "soluble"
                        else 1 - fast
                    )
                    self.assertAlmostEqual(
                        model.response(arm, path, "saturated", delay),
                        expected,
                        delta=2e-7,
                    )

    def test_grid_convergence(self):
        for arm in model.ARMS:
            for path in model.PATHS:
                self.assertAlmostEqual(
                    model.response(arm, path),
                    model.response(arm, path, steps=96),
                    delta=2e-5,
                )

    def test_common_control_cancels(self):
        row = model.contrast("VAMP2", "MAD_25", 1.0)
        self.assertAlmostEqual(row["residual_pp"], -8.09 + 4.98)
        v1, v2 = 8.39**2 / 6, 4.98**2 / 5
        self.assertAlmostEqual(row["se"] ** 2, v1 + v2)
        self.assertAlmostEqual(row["df"], (v1 + v2) ** 2 / (v1**2 / 5 + v2**2 / 4))

    def test_shared_control_covariance(self):
        r = 0.73
        row = model.contrast("Neurogranin", "MAD_25", r)
        self.assertAlmostEqual(row["residual_pp"], 19.8 - 28.73 * r)
        common = 25.07**2 / 6
        expected = 7.8**2 / 6 + common + r**2 * (7.44**2 / 5 + common) - 2 * r * common
        self.assertAlmostEqual(row["se"] ** 2, expected)

    def test_single_dose_separate_control(self):
        row = model.contrast("Neurogranin", "SAD_60", 0.4)
        self.assertAlmostEqual(row["residual_pp"], -8.47 - 0.4 * 28.73)
        expected = (10.03**2 + 4.91**2) / 6 + 0.4**2 * (25.07**2 / 6 + 7.44**2 / 5)
        self.assertAlmostEqual(row["se"] ** 2, expected)

    def test_off_schedule_draw(self):
        for arm, draw in (("MAD_60", 92), ("MAD_25", 30)):
            expected = 1 - math.exp(-draw / model.p.RECOVERY)
            self.assertAlmostEqual(
                model.response(arm, "direct", "saturated", draw=draw), expected
            )
            t, a = model.effect_input(arm)
            _, b = model.effect_input(arm, draw=draw)
            self.assertTrue((a == b[: len(t)]).all())
        with tempfile.TemporaryDirectory() as d:
            rows = model.vary_draw(Path(d) / "timing.csv")
            self.assertEqual(len(rows), 108)

    def test_export(self):
        with tempfile.TemporaryDirectory() as d:
            output = Path(d) / "contrast.csv"
            model.run(output)
            with output.open() as stream:
                rows = list(csv.DictReader(stream))
            self.assertEqual(len(rows), 432)
            multi = [r for r in rows if r["early_arm"] == "MAD_25"]
            self.assertEqual(len(multi), 216)
            self.assertTrue(
                all(float(r["low95"]) < 0 < float(r["high95"]) for r in multi)
            )


if __name__ == "__main__":
    unittest.main()
