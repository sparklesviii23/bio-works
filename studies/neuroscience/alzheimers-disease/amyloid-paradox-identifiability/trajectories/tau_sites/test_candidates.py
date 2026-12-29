import unittest

import numpy as np

import candidates as c


class Sites(unittest.TestCase):
    def test_activity_target(self):
        self.assertAlmostEqual(c.V["WT_loss"], 15.958479)
        self.assertAlmostEqual(c.V["KO_loss"], 1.041957)
        self.assertAlmostEqual(c.H * c.Q, 14.916522)

    def test_tissue_extraction(self):
        tab = {r["site"]: r for r in c.read("results/tissue.csv")}
        self.assertEqual(len(tab), 14)
        self.assertEqual(tab["S262"]["reported_ratio"], ">10")
        self.assertAlmostEqual(float(tab["S262"]["delta_pp"]), 0.383)
        self.assertAlmostEqual(float(tab["S356"]["delta_pp"]), 0.04)
        self.assertEqual(tab["T205"]["delta_pp"], "NQ")
        self.assertNotIn("Y29", tab)

    def test_isoform_values(self):
        forms, g = c.isoforms()
        self.assertEqual(len(forms), 6)
        self.assertAlmostEqual(g, -1.378199)
        f = {r["form"]: r for r in forms}
        self.assertAlmostEqual(f["1N4R"]["loss"], 14.152107)
        self.assertAlmostEqual(f["2N4R"]["loss"], -3.31732)
        self.assertAlmostEqual(f["1N4R"]["x"], 9.7087)

    def test_concavity_bound(self):
        forms, g = c.isoforms()
        f = {r["form"]: r for r in forms}
        a, b = f["1N4R"], f["2N4R"]
        for k in (0.01, 0.1, 1, 10, 1e5):
            pred = g + (a["loss"] - g) * b["available"] / a["available"] * (
                b["x"] / (b["x"] + k)
            ) / (a["x"] / (a["x"] + k))
            self.assertGreater(pred, 8.320567)
        self.assertAlmostEqual(
            float(c.read("results/priming.csv")[0]["predicted_min_2N4R_pp"]),
            8.3205671,
            6,
        )

    def test_held_out(self):
        prop = [
            r for r in c.read("results/holdout.csv") if r["model"] == "proportional"
        ]
        self.assertEqual(len({r["held_out"] for r in prop}), 6)
        self.assertEqual(
            float(next(r["slope"] for r in prop if r["held_out"] == "1N4R")), 0
        )

    def test_bulk_stabilization(self):
        tab = c.read("results/turnover.csv")
        self.assertAlmostEqual(float(tab[0]["max_growth_pct"]), 0.56740928)
        self.assertTrue(all(float(r["gain_needed"]) > 20 for r in tab))

    def test_equal_rate_cutoffs(self):
        for r in c.read("results/limits.csv"):
            h = float(r["common_half_min"])
            q = float(r["scale"])
            self.assertAlmostEqual(
                q * c.sim.step(float(r["required_min"]), h, h), c.Q, 8
            )
            self.assertAlmostEqual(
                q
                * c.sim.optimize_pulse(
                    float(r["endpoint"]), float(r["min_pulse_decay_half"])
                )[0],
                c.Q,
                8,
            )

    def test_kinetic_eligibility(self):
        self.assertLess(c.sim.optimize_pulse(60, 5)[0], c.Q)
        self.assertGreater(c.sim.optimize_pulse(60, 20)[0], c.Q)
        self.assertEqual(c.sim.step(60 - 60, 15, 15), 0)

    def test_multiple_solvers(self):
        for t in (60, 80):
            for decay in (2, 5, 10):
                for half in (30, 60, 120):
                    rate, s = c.match("pulse", half, pulse_half=decay, end=t)
                    self.assertAlmostEqual(
                        c.sim.recovering(t, decay, rate, half), s[-1], 8
                    )

    def test_limit_with_no_recovery(self):
        rate = 0.01
        s = c.trajectory("primed", rate, np.inf)
        np.testing.assert_allclose(s, 1 - np.exp(-np.arange(61) * rate), atol=1e-12)

    def test_refinement(self):
        for mode in c.PROFILES:
            rate, s = c.match(mode)
            fine = c.trajectory(mode, rate, 120, dt=0.005)
            self.assertLess(np.max(abs(fine - s)) * c.H, 1e-4)

    def test_matched_outputs(self):
        rows = c.read("results/scenarios.csv")
        last = [r for r in rows if r["end_min"] == r["minute"]]
        self.assertEqual(len(last), 80)
        for r in last:
            self.assertAlmostEqual(float(r["loss_now_pp"]), c.V["excess"], 6)
            self.assertAlmostEqual(float(r["rescue_pp"]), 0, 6)

    def test_virtual_change(self):
        rows = c.read("results/windows.csv")
        data = {r["mode"]: float(r["rescue_pp"]) for r in rows if r["minute"] == "10"}
        self.assertAlmostEqual(data["delayed"], c.V["excess"], 6)
        self.assertEqual(data["primed"], 0)
        self.assertLess(data["pulse"], data["immediate"])
        self.assertTrue(
            all(-1e-8 <= float(r["rescue_pp"]) <= c.V["excess"] + 1e-7 for r in rows)
        )

    def test_timing_grid(self):
        rows = c.read("results/timing.csv")
        self.assertEqual(len(rows), 244)
        r = next(
            r
            for r in rows
            if r["minute"] == "10"
            and r["response"] == "rescue_pp"
            and r["end_min"] == "60"
        )
        self.assertAlmostEqual(float(r["pulse_vs_immediate_gap_pp"]), 5.181516, 5)
        self.assertLess(float(r["min_pairwise_gap_pp"]), 0.32)


if __name__ == "__main__":
    unittest.main()
