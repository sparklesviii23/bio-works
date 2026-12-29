"""Model controls and saved-output regression tests for the restoration study."""

import json
import unittest

import numpy as np

from circuit import A, B, Circuit, E, N, Probe, matrix, predict
from item_check import nested
from local_check import two_step
from restoration_study import BANK, LOSSES, OUT, PARTNERS, pair


def read(name):
    return json.loads((OUT / (name + ".json")).read_text())


class NetworkTests(unittest.TestCase):
    def setUp(self):
        self.c = Circuit(99).lesion(0.5)

    def test_graph(self):
        c = self.c
        for loss in LOSSES:
            c.lesion(loss / 100)
            for place in PARTNERS.values():
                for growth in [0, 0.5, 1.0]:
                    ids, mask = c.fill(place, growth)
                    self.assertEqual(len(ids), len(np.unique(ids)))
                    self.assertFalse(c.survive[ids].any())
                    self.assertEqual(
                        mask.sum(), E - len(c.lost) + round(len(c.lost) * growth)
                    )
                    if place is not None:
                        self.assertEqual(c.initial[ids].sum(), round(place * len(ids)))
                    w = matrix(c.repair(ids, "template"))
                    self.assertTrue(np.all(w == w.T))
                    self.assertFalse(w.diagonal().any())

    def test_exact_restore_and_permute(self):
        c = self.c
        idx, _ = c.fill()
        old = c.initial * c.signal
        np.testing.assert_array_equal(c.repair(idx, "template"), old)
        shuffled = c.repair(idx, "permuted")
        np.testing.assert_array_equal(np.sort(shuffled), np.sort(old))
        self.assertFalse(np.array_equal(shuffled, old))
        for rule in ("blind", "template", "permuted", "silent"):
            w = c.repair(idx, rule)
            np.testing.assert_array_equal(w[c.survive], old[c.survive])

    def test_estimation_has_no_hidden_inputs(self):
        c = self.c
        poison = np.where(c.survive, c.observed, np.nan)
        for f in (predict, two_step):
            est = f(c.survive, c.observed, c.load)
            self.assertTrue(np.isfinite(est).all())
            np.testing.assert_allclose(est, f(c.survive, poison, c.load))
        idx, _ = c.fill(None)
        est = predict(c.survive, c.observed, c.load)
        before = c.repair(idx, "infer", est)
        c.signal[:] = np.nan
        c.old[:] = np.nan
        c.probe.truth[:] = np.nan
        c.initial[:] = False
        del c.lost, c.other, c.order, c.base
        fresh, _ = c.fill(None)
        np.testing.assert_array_equal(idx, fresh)
        after = c.repair(fresh, "infer", est)
        np.testing.assert_array_equal(before, after)

    def test_matched_estimates(self):
        c = self.c
        idx, _ = c.fill(None)
        est = predict(c.survive, c.observed, c.load)
        a = c.repair(idx, "infer", est)
        b = c.repair(idx, "shuffle", est)
        np.testing.assert_array_equal(np.sort(a), np.sort(b))
        np.testing.assert_array_equal(a[c.survive], b[c.survive])
        self.assertFalse(np.array_equal(a, b))

    def test_no_answers_from_cue_copy(self):
        q = self.c.probe
        self.assertTrue((q.cue.sum(axis=0) == N // 2).all())
        w = matrix(self.c.observed)
        reversed_hidden = Probe(np.where(q.cue, q.truth, -q.truth), q.cue)
        np.testing.assert_array_equal(q.retrieve(w), reversed_hidden.retrieve(w))
        np.testing.assert_allclose(q.test(w) + reversed_hidden.test(w), 1)
        np.testing.assert_allclose(q.test(w * 0), 0.5)
        np.testing.assert_allclose(q.test(w * 8), q.test(w))

    def test_unknown_isolated_cells(self):
        c = self.c.lesion(0.5, "area")
        estimate = predict(c.survive, c.observed, c.load)
        isolates = ~matrix(c.survive).any(axis=1)
        self.assertTrue(isolates.any())
        self.assertFalse(matrix(estimate)[isolates, :].any())
        c.lesion(1.0)
        w = predict(c.survive, c.observed, c.load)
        self.assertFalse(w.any())
        self.assertFalse(two_step(c.survive, c.observed, c.load).any())

    def test_nested_cues_and_distinct_probe(self):
        a, b, d = nested(99, self.c)
        self.assertFalse((a.cue & ~b.cue).any())
        self.assertFalse((b.cue & ~d.cue).any())
        self.assertTrue(((~d.cue).sum(axis=0) == 32).all())
        self.assertFalse(np.array_equal(b.cue, self.c.probe.cue[:, : b.truth.shape[1]]))

    def test_common_neighbour_path(self):
        m = np.zeros((N, N))
        m[0, 1] = m[1, 0] = 2
        m[1, 2] = m[2, 1] = -3
        v = m[A, B]
        answer = matrix(two_step(v != 0, v, 3))
        self.assertEqual(answer[0, 2], -2.0)
        self.assertEqual(answer[1, 2], 0.0)

    def test_intervals_are_paired(self):
        vals = np.arange(40)
        self.assertEqual(pair(vals + 1, vals)["mc95"], [1, 1])


class StudyTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = read("experiment")

    def test_recorded_controls(self):
        self.assertEqual(self.data["n"], BANK)
        for panel in self.data["core"].values():
            cases = panel["cases"]
            self.assertEqual(
                cases["same_template"]["accuracy"], cases["baseline"]["accuracy"]
            )
            for p in PARTNERS:
                self.assertEqual(
                    cases[p + "_silent"]["accuracy"], cases["damage"]["accuracy"]
                )
                self.assertEqual(cases[p + "_infer"]["density"], 1)
                self.assertEqual(
                    cases[p + "_infer"]["saved"] <= cases[p + "_infer"]["eligible"],
                    True,
                )
        rows = self.data["core"]["50"]["cases"]
        self.assertAlmostEqual(rows["random_infer"]["accuracy"]["mean"], 0.95807, 4)
        self.assertAlmostEqual(
            rows["random_infer"]["overlap"], 0.5 + 0.5 * 1920 / (len(A) - 1920), 2
        )
        self.assertEqual(rows["random_infer"]["saved"], 956)
        self.assertEqual(rows["random_infer"]["harmed"], 150)
        self.assertEqual(
            self.data["core"]["100"]["cases"]["random_infer"]["accuracy"]["mean"], 0.5
        )

    def test_old_information_and_followup(self):
        top = self.data["topology"]
        self.assertLess(abs(top["random"]["same"]["mean"] - 0.5), 0.01)
        self.assertGreater(top["associated"]["same"]["mean"], 0.98)
        self.assertLess(abs(top["associated"]["independent"]["mean"] - 0.5), 0.01)
        items = read("items")
        self.assertEqual(items["50"]["infer"]["rescued"], 255)
        self.assertEqual(items["50"]["infer"]["eligible"], 306)
        self.assertEqual(items["100"]["infer"]["rescued"], 0)
        self.assertGreater(
            items["50"]["infer"]["fourth_selected"],
            items["50"]["damage"]["fourth_selected"],
        )

    def test_gain_dependence(self):
        local = read("local")["results"]
        for curves in local.values():
            self.assertEqual(
                len({curves[k]["gain"][0]["accuracy"]["mean"] for k in curves}), 1
            )
        z = local["75"]["global"]["gain"]
        self.assertLess(z[4]["change"]["mc95"][1], 0.0)
        self.assertGreater(z[1]["change"]["mc95"][0], 0.0)


if __name__ == "__main__":
    unittest.main()
