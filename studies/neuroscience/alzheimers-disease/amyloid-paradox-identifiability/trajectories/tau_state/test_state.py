"""Reproducibility checks for the state-specific tau analysis."""

import unittest

import numpy as np

from compare import Brain, Design, filter_state, read, selective


def get(table, **f):
    return [
        z
        for z in read("results/" + table + ".csv")
        if all(z[k] == str(v) for k, v in f.items())
    ]


def one(table, **f):
    [x] = get(table, **f)
    return x


class StateTests(unittest.TestCase):
    def test_original_engine(self):
        b = Brain()
        for w in [0, 0.5, 1]:
            same = selective(b, 0.8, w)
            np.testing.assert_allclose(
                same[1],
                b.run(Design(pathway="matched"), 0)["amyloid"]["ng"],
                atol=1.0e-9,
            )
        np.testing.assert_allclose(
            selective(b, 0.8, 1)[3],
            b.run(Design(pathway="matched"), 1)["both"]["ng"],
            atol=1.0e-9,
        )

    def test_ordinary_tied(self):
        values = {
            r["week12_retained"] for r in get("brain", intervention="ordinary_removed")
        }
        self.assertEqual(len(values), 1)
        self.assertAlmostEqual(float(values.pop()), 0.200722, places=5)

    def test_selectivity(self):
        intact = one("brain", intervention="selective_80", w=0)
        switch = one("brain", intervention="selective_80", w=1)
        self.assertEqual(float(intact["week12_retained"]), 1)
        self.assertAlmostEqual(
            float(switch["predicted_1h_loss_if_at_target"]),
            0.2 * 15.958479 + 0.8 * 1.041957,
            places=5,
        )
        self.assertAlmostEqual(
            float(
                one("brain", intervention="selective_100", w=1)[
                    "predicted_1h_loss_if_at_target"
                ]
            ),
            1.041957,
        )
        self.assertLess(
            float(
                one("brain", intervention="also_affects_ordinary", w=0)[
                    "week12_retained"
                ]
            ),
            0.71,
        )

    def test_form_dependence(self):
        self.assertGreater(float(one("forms", form="2N4R")["basal_pS262"]), 6)
        self.assertLess(float(one("forms", form="2N4R")["loss"]), 0)
        self.assertGreater(float(one("influence", omitted="none")["pearson"]), 0.7)
        self.assertLess(float(one("influence", omitted="1N4R")["pearson"]), 0)

    def test_measures(self):
        self.assertEqual(len(read("al_kabbani.csv")), 45)
        r = one("markers", arm="TTLL1")
        self.assertAlmostEqual(float(r["somatic_tau"]), 0.906, delta=0.001)
        self.assertAlmostEqual(float(r["fraction_remaining"]), 0.5946, delta=0.0001)
        self.assertGreater(float(one("markers", arm="TTLL6")["fraction_remaining"]), 1)

    def test_rank(self):
        def error(key, omit):
            return float(one("errors", model=key, scale="bounded", omit=omit)["RMSE"])

        self.assertLess(error("somatic_tau", "none"), error("ordinary_only", "none"))
        self.assertGreater(
            error("somatic_tau", "TTLL4"), error("ordinary_only", "TTLL4")
        )
        self.assertLess(
            abs(error("somatic_tau", "none") - error("polyE", "none")), 0.005
        )

    def test_uncertainty(self):
        r = one("uncertainty", arm="TTLL1")
        self.assertLess(float(r["t2_low"]), 0)
        self.assertTrue(
            0.33 < float(r["leave_one_min"]) < float(r["leave_one_max"]) < 0.93
        )
        self.assertEqual(
            float(
                one("baselines", arm="TTLL1", assumed_untreated_Homer1=1)[
                    "residual_fraction"
                ]
            ),
            float(one("markers", arm="TTLL1")["fraction_remaining"]),
        )

    def test_duplicates(self):
        rows = read("bassil.csv")
        for dose in ["0", "0.32", "0.6", "1.25", "2.5", "5"]:
            matches = [
                [r["well" + str(j)] for j in range(1, 5)]
                for r in rows
                if r["label_uM"] == dose
                and r["marker"] == "p396_404"
                and r["day"] in ["1", "3"]
            ]
            self.assertEqual(matches[0], matches[1])
        self.assertFalse(get("held_out", day=1))
        self.assertFalse(get("held_out", sensitivity=2, day=3))
        self.assertFalse(get("held_out", label_uM=0.32, day=7))

    def test_flags(self):
        self.assertEqual(
            float(one("series", label_uM=0.6, day=7, include_starred=0)["p396_404"]),
            8.13,
        )
        self.assertGreater(
            float(one("series", label_uM=0.6, day=7, include_starred=1)["p396_404"]), 25
        )
        self.assertEqual(
            float(one("series", label_uM=0.6, day=14, include_starred=0)["synapsin"]),
            80,
        )

    def test_lags(self):
        t = np.array([0, 2, 4, 8], dtype=float)
        np.testing.assert_allclose(
            filter_state(t, np.ones_like(t), 2), 1 - 2 ** (-t / 2)
        )
        np.testing.assert_allclose(filter_state(t, t, 0), t)

    def test_leave_out(self):
        rows = get("held_out", sensitivity=0, drive="steady", half_days=0, label_uM=0.6)
        for z in rows:
            self.assertAlmostEqual(
                float(z["predicted"]),
                np.mean([float(r["loss"]) for r in rows if r["day"] != z["day"]]),
                places=5,
            )
        self.assertEqual(
            len(get("held_out", sensitivity=0, drive="steady", half_days=0)), 14
        )

    def test_time_results(self):
        def best(arm, k):
            return min(
                float(r["RMSE"])
                for r in get("timing", drive=arm, exposure="all", sensitivity=k)
            )

        self.assertAlmostEqual(best("steady", 0), 10.07, places=2)
        self.assertAlmostEqual(best("p396_404", 0), 15.19, places=2)
        self.assertLess(best("saturate_0.25", 2), best("steady", 2))

    def test_human_trial(self):
        line = one("patients", outcome="CDR_SB", dose=3000)
        self.assertEqual(float(line["estimate"]), -0.14)
        self.assertAlmostEqual(float(line["high"]), 0.418)
        self.assertEqual(
            sum(
                int(v["n"]) for v in read("patients.csv") if v["measure"] == "free_p217"
            ),
            27,
        )
        for row in get("patients"):
            if row["outcome"] == "free_p217":
                self.assertLess(float(row["high"]), 0)
            else:
                self.assertTrue(float(row["low"]) < 0 < float(row["high"]))


if __name__ == "__main__":
    unittest.main()
