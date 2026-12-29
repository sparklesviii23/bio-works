"""Offline checks for sign, units, interaction and transfer of model ratios."""

import unittest

import numpy as np

from compare_human import Brain, Design, four, read, sample, uncertainty


def results(name):
    return read("results/" + name + ".csv")


def find(rows, **filters):
    [row] = [row for row in rows if all(row[k] == v for k, v in filters.items())]
    return row


class HumanEvidence(unittest.TestCase):
    def test_primary(self):
        r = find(results("cell_contrasts"), comparison="B4E_active_pct_WT_KO")
        self.assertAlmostEqual(
            float(r["X_minus_Y"]), (62.209 - 46.250) - (58.918 - 57.876), delta=0.002
        )
        self.assertAlmostEqual(float(r["retained_if_X_resolved"]), 0.0653, delta=0.0001)
        self.assertAlmostEqual(float(r["se_independent"]), 3.5684, delta=0.0001)
        self.assertGreater(float(r["max_se"]), float(r["se_independent"]))

    def test_four_symbols_per_arm(self):
        for row in read("neurons.csv"):
            if row["figure"] != "B4E":
                continue
            pts = [
                float(p["active_pct"])
                for p in read("symbols.csv")
                if p["state"] == row["state"] and p["condition"] == row["condition"]
            ]
            self.assertEqual(len(pts), 4)
            self.assertAlmostEqual(np.mean(pts), float(row["mean"]), delta=0.06)
            self.assertAlmostEqual(
                np.std(pts, ddof=1) / 2, float(row["sem"]), delta=0.06
            )

    def test_influence(self):
        a, b = results("symbols_check")
        self.assertEqual(int(a["configurations"]), 4**4)
        self.assertTrue(9.7 < float(a["min"]) < float(a["max"]) < 19.7)
        self.assertEqual(int(b["configurations"]), 24**3)
        self.assertTrue(float(b["min"]) < 3.56 < float(b["max"]))
        for row in results("scales"):
            self.assertTrue(0.06 < float(row["retained"]) < 0.075)

    def test_add_back(self):
        cell = results("effects")
        changes = {
            q["state"]: float(q["amyloid_effect"])
            for q in cell
            if q["figure"] == "B5BC"
        }
        self.assertEqual(len(changes), 8)
        self.assertEqual([k for k in changes if changes[k] > 10], ["1N4R"])
        self.assertAlmostEqual(changes["1N4R"] - changes["KO_GFP"], 15.5303, places=3)

    def test_second_lab(self):
        rows = results("cell_contrasts")
        wt = find(rows, comparison="N3B_firing_WT_KO")
        self.assertGreater(float(wt["X"]), 1.35)
        self.assertLess(float(wt["Y"]), 0)
        self.assertEqual(wt["se_independent"], "")
        self.assertAlmostEqual(
            float(find(rows, comparison="N7D_exon4_WT_KO")["X"]), 17.75, places=2
        )
        self.assertLess(abs(float(find(rows, comparison="N7C_exon4_WT_KO")["X"])), 2)
        for k in ("exon1_WT_KO1", "exon1_WT_KO2", "exon4_WT_KO"):
            r = find(rows, comparison="N5B_" + k)
            self.assertTrue(0.18 < float(r["retained_if_X_resolved"]) < 0.36)

    def test_model_uses_same_tau(self):
        b = Brain()
        for w in (0, 0.5, 1):
            state = b.run(Design(pathway="matched", overlap="clamp"), w)
            np.testing.assert_array_equal(
                state["tau"]["tau_activity"], state["both"]["tau_activity"]
            )
            np.testing.assert_array_equal(
                state["amyloid"]["free"], state["both"]["free"]
            )
            x, y, _ = four(sample(state, "ng", 84 * b.steps))
            self.assertAlmostEqual(y / x, 1 - w)

    def test_simulator_counterexample(self):
        rows = results("simulator")

        def ratio(world, w):
            return float(find(rows, world=world, w=str(w))["retained"])

        self.assertAlmostEqual(
            ratio("shared_response", 0), ratio("shared_response_tau", 1)
        )
        self.assertLess(ratio("response_ceiling", 0), 0.2)
        self.assertAlmostEqual(ratio("original", 1), 0.20072, places=5)
        self.assertGreater(ratio("weak_block", 1), 0.59)

    def test_transferred_predictions(self):
        rows = results("predictions")
        for w, target in (("0", 15.95848), ("0.5", 7.97924), ("1", 0)):
            r = find(rows, world="fixed_tau", comparison="B4E_active_pct_WT_KO", w=w)
            self.assertAlmostEqual(float(r["predicted_Y"]), target, places=4)
        _, se, _ = uncertainty(1, 2, np.array([100, 100, 3, 4]), 0)
        self.assertEqual(se, 5)

    def test_uncertainty(self):
        data = results("sensitivity")

        def res(k):
            return find(data, rho="0", critical=k)

        self.assertLess(float(res("t2")["low"]), 0)
        self.assertGreater(float(res("t3")["low"]), 0)
        self.assertEqual(float(res("t2")["max_compatible_r"]), 1.0)
        self.assertAlmostEqual(
            float(res("normal")["max_compatible_r"]), 0.3973, places=4
        )

    def test_real_patient_counts(self):
        for c, n in [("ADNI", 787), ("Geneva", 109)]:
            self.assertEqual(
                sum(
                    int(r["n"])
                    for r in read("patients.csv")
                    if r["cohort"] == c and r["marker"] == "GAP-43"
                ),
                n,
            )
        contrasts = results("observed_groups")
        [r] = [x for x in contrasts if x["contrast"] == "interaction"]
        self.assertEqual(r["cohort"], "ADNI")
        self.assertEqual(float(r["gap"]), 7307 - 7536 - 3948 + 4028)
        self.assertAlmostEqual(float(r["low"]), -1120.4, places=1)
        self.assertAlmostEqual(float(r["high"]), 822.4, places=1)

    def test_clinical(self):
        for r in results("clinical"):
            self.assertAlmostEqual(
                float(r["difference"]),
                {"lecanemab": 0.10, "donanemab": -0.02}[r["drug"]],
            )
            self.assertLess(float(r["low"]), 0)
            self.assertGreater(float(r["high"]), 0)

    def test_frozen_registry(self):
        for n in ("NCT07167966", "NCT06602258", "NCT05269394"):
            self.assertEqual(
                find(read("registry.csv"), id=n)["posted_results"], "False"
            )


if __name__ == "__main__":
    unittest.main()
