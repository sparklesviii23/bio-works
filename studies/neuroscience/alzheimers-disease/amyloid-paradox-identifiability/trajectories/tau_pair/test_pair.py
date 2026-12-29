import unittest

import numpy as np

import pair as p


class TwoSites(unittest.TestCase):
    def test_activity(self):
        self.assertAlmostEqual(p.sites.V["excess"], 14.916522)
        self.assertAlmostEqual(p.G, -1.378199)
        self.assertAlmostEqual(p.loss("1N4R") - p.G, 15.530306)
        self.assertAlmostEqual(p.loss("2N4R"), -3.31732)
        self.assertNotEqual(p.sites.H, p.H["WT"])

    def test_orthogonal_readouts(self):
        self.assertEqual(len(p.DATA), 28)
        a = [r for r in p.read("results/phenotype.csv") if r["form"] == "WT"]
        self.assertAlmostEqual(float(a[1]["change"]), -0.112509, 6)
        self.assertAlmostEqual(float(a[2]["change"]), 0.010504, 6)
        self.assertEqual(len(p.AXON), 6)
        self.assertEqual(min(p.AXON, key=p.AXON.get), p.REF)

    def test_original_solver(self):
        for mode in ("primed", "pulse"):
            for d in (2, 5, 20):
                for r in (30, 120):
                    k = p.invert(p.sites.Q, mode, d, r)
                    ref = p.sites.trajectory(mode, k, r, pulse_half=d)
                    for t in (0, 1, 10, 60):
                        self.assertAlmostEqual(ref[t], p.response(k, mode, d, r, t), 8)

    def test_matched_reference(self):
        for model in p.PROFILES:
            for how in ("fraction", "rate"):
                self.assertAlmostEqual(
                    p.prediction("1N4R", model, how), p.loss("1N4R"), 6
                )

    def test_nonidentifiability(self):
        for i in p.GROUPS:
            self.assertAlmostEqual(
                p.prediction(i, "Ser262 only"), p.prediction(i, "joint"), 7
            )
            self.assertAlmostEqual(
                p.prediction(i, "Y29 only"), p.prediction(i, "other tau"), 7
            )
        data = {
            r["model"]: float(r["holdout_RMSE_pp"])
            for r in p.read("results/validation.csv")
        }
        self.assertAlmostEqual(data["joint"], 7.92250341, 7)
        self.assertEqual(data["joint"], data["Ser262 only"])

    def test_holdout(self):
        rows = p.read("results/holdout.csv")
        self.assertEqual(len(rows), 36)
        self.assertTrue(
            all(float(r["rate"]) == 0 for r in rows if r["omitted"] == p.REF)
        )
        for mode in p.PROFILES:
            self.assertEqual(
                {r["omitted"] for r in rows if r["model"] == mode}, set(p.FORMS)
            )

    def test_shared_gain_bound(self):
        rows = p.read("results/sensitivity.csv")
        self.assertEqual(len(rows), 192)
        for r in rows:
            if r["group"] == "2N4R" and r["model"] == "joint":
                self.assertGreaterEqual(float(r["predicted_pp"]), 8.32056)
        self.assertAlmostEqual(p.prediction("2N4R", "joint with location"), 4.71898, 5)

    def test_required_gain(self):
        for r in p.read("results/trigger_grid.csv"):
            k = float(r["ref_rate"]) * float(r["twoN4R_max_relative"]) * p.gate("2N4R")
            predicted = p.H["2N4R"] * p.response(
                k, "pulse", float(r["decay"]), float(r["recovery"]), int(r["endpoint"])
            )
            self.assertAlmostEqual(predicted, float(r["limit_pp"]), 5)

    def test_curve(self):
        rows = p.read("results/trigger_curve.csv")
        for rule in ("Ser262", "Ser262/location"):
            y = [float(r["reference_loss_pp"]) for r in rows if r["rule"] == rule]
            self.assertTrue(np.all(np.diff(y) > 0))
            self.assertAlmostEqual(y[0], p.G)
            self.assertGreater(y[100], 4.7)

    def test_timing(self):
        for r in p.read("results/interruption.csv"):
            m = int(r["minute"])
            prevented = float(r["trigger_interruption_rescue_pp"])
            self.assertLessEqual(prevented, p.sites.V["excess"] + 1e-6)
            self.assertGreaterEqual(prevented, -1e-6)
            if m == 0:
                self.assertAlmostEqual(prevented, p.sites.V["excess"])
            if m == int(r["readout"]):
                self.assertAlmostEqual(prevented, 0, 6)

    def test_bounds_and_count(self):
        r = p.read("results/factorial.csv")
        self.assertEqual(len(r), 2304)
        for v in r:
            active = float(v["active_pct"])
            self.assertGreaterEqual(active, 46.25)
            self.assertLessEqual(active, p.sites.H + 1e-6)
            self.assertAlmostEqual(active - 46.250171, float(v["rescue_pp"]), 5)

    def test_interaction(self):
        for r in p.read("results/interaction.csv"):
            overlap = float(r["overlap_pp"])
            self.assertAlmostEqual(
                overlap,
                float(r["rescue_S"]) + float(r["rescue_Y"]) - float(r["rescue_both"]),
                5,
            )
            if r["model"] in ("other tau", "Y29 only", "Ser262 only", "half parallel"):
                self.assertAlmostEqual(overlap, 0, 5)
            if r["model"] == "joint" and float(r["reduction"]) == 1:
                self.assertAlmostEqual(overlap, p.sites.V["excess"])

    def test_fail_invalid(self):
        with self.assertRaises(ValueError):
            p.invert(-0.1)
        with self.assertRaises(ValueError):
            p.invert(1.0)
        with self.assertRaises(ValueError):
            p.response(1, "unknown")


if __name__ == "__main__":
    unittest.main()
