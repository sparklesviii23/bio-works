import unittest

import numpy as np
from scipy.optimize import least_squares

import isoforms as iso
from isoforms import A, B, G, p


class Tyr29(unittest.TestCase):
    def test_graph(self):
        self.assertEqual(len(iso.POINTS), 91)
        self.assertEqual(len(iso.points(B, "control")), 5)
        for r in iso.read("results/symbols.csv"):
            for key in ("mean", "sem"):
                self.assertLess(
                    abs(float(r["symbol_" + key]) - float(r["bar_" + key])), 0.10
                )

    def test_measured_contrasts(self):
        self.assertAlmostEqual(p.loss(A), 14.152107)
        self.assertAlmostEqual(p.loss(B), -3.31732)
        self.assertAlmostEqual(p.loss(A) - p.loss(B), 17.469427)
        self.assertAlmostEqual(p.loss("1N3R") - p.loss("2N3R"), -1.846199)

    def test_deletions(self):
        v = [
            float(r["gap_pp"])
            for r in iso.read("results/deletions.csv")
            if r["scenario"] == "one per arm"
        ]
        self.assertEqual(len(v), 4 * 4 * 5 * 4)
        self.assertGreater(min(v), 7.54)
        self.assertLess(max(v), 25.70)

    def test_nuisance_solution(self):
        # Independent check by optimizing the six observed activity means.
        c, a, sc, sa = p.values(A)
        d, b, sd, sb = p.values(B)
        e, f, se, sf = p.values(G)
        for q1, q2 in [(0, 0), (0.25, 0), (0.13, 0.21), (0.6, 0.4)]:

            def residual(v, q1=q1, q2=q2):
                u, w, k, l = v
                g = k - l
                return [
                    (u - c) / sc,
                    ((u - g) * (1 - q1) - a) / sa,
                    (w - d) / sd,
                    ((w - g) * (1 - q2) - b) / sb,
                    (k - e) / se,
                    (l - f) / sf,
                ]

            fit = least_squares(residual, [c, d, e, f])
            score, g = iso.loss_score(q1, q2)
            self.assertAlmostEqual(score, 2 * fit.cost, 7)
            self.assertAlmostEqual(g, fit.x[2] - fit.x[3], 5)

    def test_free_optimization(self):
        for rho in (-0.5, 0, 0.5):
            best, score = iso.free_fit(rho)
            self.assertLess(best[1], 1e-7)
            self.assertAlmostEqual(iso.fit(0, rho=rho)["score"], score, 7)

    def test_monotonic_profile(self):
        rows = iso.read("results/profile.csv")
        for variant in ("reference", "with location", "equal susceptibility"):
            v = [float(r["score"]) for r in rows if r["scenario"] == variant]
            # When both fitted rates are zero the relative multiplier drops out.
            d = np.diff(v)
            self.assertTrue(np.all(d >= 0))
            for j in np.flatnonzero(d == 0):
                self.assertAlmostEqual(v[j], iso.loss_score(0, 0)[0], 7)
                group = [r for r in rows if r["scenario"] == variant]
                self.assertEqual(float(group[j]["k1"]), 0.0)

    def test_ratio_threshold(self):
        bounds = {
            r["scenario"]: float(r["ratio_upper"])
            for r in iso.read("results/bounds.csv")
        }
        r = bounds["reference"]
        self.assertAlmostEqual(iso.fit(r)["score"] - iso.fit(0)["score"], iso.CUTOFF, 4)
        self.assertAlmostEqual(r / iso.L, bounds["with location"], 5)
        self.assertTrue(r < 1 < bounds["with location"])

    def test_marker(self):
        self.assertEqual(iso.marker_score(iso.S), 0)
        self.assertLessEqual(iso.relaxed(1)["score"], iso.fit(1)["score"])

    def test_optimum_against_grid(self):
        logk = np.linspace(-9, 6, 40)
        for r in iso.read("results/timing.csv"):
            d, h, t = [int(r[key]) for key in ("decay", "recovery", "time")]
            score = min(
                iso.score(k, 1, decay=d, recovery=h, time=t) for k in np.exp(logk)
            )
            self.assertLessEqual(float(r["score_equal"]), score + 1e-7)

    def test_equivalent_trajectories(self):
        rows = iso.read("results/equivalence.csv")
        self.assertEqual(len(rows), 96)
        self.assertLess(max(float(r["max_activity_difference_pp"]) for r in rows), 1e-8)

    def test_matched_alternatives(self):
        rows = iso.read("results/alternatives.csv")
        for r in rows[2:]:
            self.assertAlmostEqual(float(r["loss_pp"]), p.G + 2, 6)
        self.assertAlmostEqual(
            float(rows[2]["change_on_equalizing_pulse_pp"]), 8.21715727, 6
        )
        self.assertAlmostEqual(float(rows[3]["change_on_equalizing_pulse_pp"]), 0, 6)

    def test_times(self):
        data = iso.read("results/traces.csv")

        def vector(name, key):
            return np.array([float(r[key]) for r in data if r["scenario"] == name])

        weak = vector("weaker coupling", "extra_loss_pp")
        small = vector("smaller peak", "extra_loss_pp")
        short = vector("shorter duration", "extra_loss_pp")
        np.testing.assert_allclose(small, weak)
        self.assertGreater(short[2] - small[2], 1.6)
        self.assertAlmostEqual(short[-1], weak[-1])
        self.assertEqual(np.argmax(vector("smaller peak", "relative_pY29")), 1)

    def test_coverage(self):
        rows = iso.read("coverage.csv")
        self.assertTrue(
            all(
                row["Y29_region_peptide_rows"] == "NA"
                for row in rows
                if row["sheet"].startswith(A)
            )
        )
        self.assertTrue(
            any(
                row["Y29_region_peptide_rows"] != "NA"
                for row in rows
                if row["sheet"].startswith(B)
            )
        )


if __name__ == "__main__":
    unittest.main()
