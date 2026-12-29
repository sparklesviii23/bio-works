"""Numerics, model structure, and transcription checks for local_tau."""

import unittest

import numpy as np
from scipy.integrate import quad, solve_ivp

import local as m


def get(table, **f):
    return [
        z
        for z in m.read("results/" + table + ".csv")
        if all(z[k] == str(v) for k, v in f.items())
    ]


def one(table, **f):
    [x] = get(table, **f)
    return x


class TestLocal(unittest.TestCase):
    def test_target(self):
        v = m.target()
        self.assertAlmostEqual(
            v["excess"], (62.209 - 46.25) - (58.918 - 57.876), delta=0.001
        )
        self.assertAlmostEqual(v["required"], 0.24387, places=5)
        self.assertAlmostEqual(v["excess"] + v["KO_loss"], v["WT_loss"])
        z = one("target")
        self.assertEqual(int(z["omit_n"]), 256)
        self.assertLess(float(z["omit_min"]), v["required"])
        self.assertGreater(float(z["omit_max"]), v["required"])

    def test_partition(self):
        self.assertAlmostEqual(
            m.E["pre_only"] + m.E["post_only"] + m.E["both"], m.E["any"]
        )
        self.assertAlmostEqual(float(one("enrichment")["post"]), 0.423)
        self.assertAlmostEqual(
            float(one("enrichment")["illustrative_fold"]), 2.41573, places=5
        )

    def test_earlier_simulations(self):
        a, b = get("earlier_brain")
        self.assertEqual(a["retained_whole"], b["retained_whole"])
        self.assertAlmostEqual(float(a["retained_selective"]), 1)
        self.assertAlmostEqual(float(b["retained_selective"]), 0.20072, places=5)

    def test_equal_step_limit(self):
        self.assertAlmostEqual(m.step(60, 60, 60), 1 - (1 + np.log(2)) * 0.5)
        self.assertAlmostEqual(m.step(60, 20, 20 + 1e-8), m.step(60, 20, 20), places=7)
        self.assertAlmostEqual(m.step(15, 0, 15), 0.5)
        self.assertEqual(m.step(-1, 15, 30), 0)

    def test_threshold(self):
        for row in get("limits"):
            if row["max_equal_half_min"]:
                h = float(row["max_equal_half_min"])
                self.assertAlmostEqual(
                    float(row["capacity"])
                    * m.step(float(row["readout"]) - float(row["onset_delay"]), h, h),
                    float(row["required"]),
                    places=7,
                )
            else:
                self.assertLessEqual(float(row["capacity"]), float(row["required"]))

    def test_independent_pulse_integral(self):
        for a, h in [(1, 5), (5, 5), (10, 15), (60, 35)]:
            k = m.LN2 / h
            val = quad(
                lambda u, a=a, k=k: (
                    min(u, 1) * 2 ** (-max(u - 1, 0) / a) * k * np.exp(-k * (60 - u))
                ),
                0,
                60,
                points=[1],
            )[0]
            self.assertAlmostEqual(val, m.pulse(60, a, h), places=9)

    def test_pulse_search(self):
        for a in [1, 5, 10, 20, 60]:
            q, r = m.optimize_pulse(60, a)
            brute = max(m.pulse(60, a, h) for h in np.linspace(0, 120, 2401))
            self.assertLess(abs(q - brute), 1e-6)
            self.assertGreaterEqual(r, 0)
        self.assertAlmostEqual(
            m.optimize_pulse(60, 5)[0] * m.target()["headroom"], 3.35338, places=5
        )

    def test_recovery(self):
        for decay in [1, 5, 30]:
            self.assertAlmostEqual(
                m.latched(60, decay, 0.1),
                m.recovering(60, decay, 0.1, np.inf, 0.005),
                places=6,
            )
        self.assertEqual(m.recovering(60, 5, 0, np.inf), 0)
        self.assertLess(m.recovering(60, 5, 0.1, 15), m.recovering(60, 5, 0.1, 60))

    def test_independent_ode(self):
        k = 0.2475015521
        fn = lambda t, y: (
            k * min(t, 1) * 2 ** (-max(t - 1, 0) / 5) * (1 - y) - m.LN2 / 60 * y
        )
        result = solve_ivp(fn, [0, 60], [0.0], rtol=1e-10, atol=1e-12, max_step=0.1)
        self.assertAlmostEqual(m.recovering(60, 5, k, 60), result.y[0, -1], places=6)

    def test_network(self):
        for r in get("contacts"):
            self.assertEqual(
                r["compatible"] == "True",
                float(r["max_excess_pp"]) >= m.target()["excess"],
            )
        args = {"state": "pulse_5_best", "location": "either", "contacts": 10}
        self.assertEqual(one("contacts", threshold=1, **args)["compatible"], "True")
        self.assertEqual(one("contacts", threshold=3, **args)["compatible"], "False")

    def test_matched_histories(self):
        self.assertEqual(len(get("matched", minute=60)), 3)
        for row in get("matched", minute=60):
            self.assertAlmostEqual(
                float(row["excess_pp"]), m.target()["excess"], places=6
            )
        self.assertGreater(
            max(float(z["excess_pp"]) for z in get("matched", minute=15)), 22
        )

    def test_switch(self):
        for row in get("interruption", block_from_minute=60):
            self.assertAlmostEqual(
                float(row["full_loss_at_60"]), m.target()["WT_loss"], places=6
            )
        for row in get("interruption", block_from_minute=0):
            key = "WT_loss" if row["mechanism"] == "permissive" else "KO_loss"
            self.assertAlmostEqual(
                float(row["full_loss_at_60"]), m.target()[key], places=6
            )

    def test_synapses(self):
        self.assertEqual(len(m.read("human_synapses.csv")), 12)
        self.assertAlmostEqual(
            float(
                one("synaptic_assay", region="frontal")["amyloid_change_from_control"]
            ),
            -4.469,
            places=3,
        )
        self.assertLess(
            float(
                one("synaptic_assay", region="hippocampal")[
                    "amyloid_change_from_control"
                ]
            ),
            -170,
        )

    def test_later_measurement(self):
        r = one("scenarios", model="sustained", state_half=15, response_half=15)
        self.assertTrue(
            float(r["capacity_needed80"])
            < float(r["capacity_needed60"])
            < float(r["capacity_after_stop80"])
        )


if __name__ == "__main__":
    unittest.main()
