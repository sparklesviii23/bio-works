"""Small algebra, event-alignment and failure-control tests."""
import unittest
from dataclasses import replace
import numpy as np
from . import check as m


class TestContrasts(unittest.TestCase):
    def test_timing_and_offsets(self):
        days = np.array(m.DAYS)
        dates = np.tile(days, (3, 1))
        seen = np.ones_like(dates, dtype=bool)
        seen[1, 5] = False  # other late-gap reading remains
        seen[2, 6] = False
        dates[2, 11] = 145  # recorded before the pulse
        w = m.contrast_weights(days, dates, seen, (np.array([[90], [93], [96]]),
                                                    np.array([[146], [146], [146]])))
        self.assertEqual(w[1, 0, 6], -1.)
        self.assertEqual(w[1, 1, 7], 0.)
        self.assertEqual(w[1, 1, 8], 1.)
        self.assertTrue(np.all(w[2, 1:] == 0))
        values = np.tile(np.arange(len(days)), (3, 3, 1)).astype(float)
        a, counts = m.summarize(values, w, 3)
        np.testing.assert_array_equal(counts, [[3, 2, 2]])
        b, _ = m.summarize(values + np.arange(3)[None, :, None], w, 3)
        np.testing.assert_allclose(a, b)

    def test_scores_and_label_order(self):
        centers = np.array([[[0.], [1.], [2.]], [[10.], [1.], [2.]]])
        x = np.array([[[0.1], [9.9]], [[1.1], [1.0]], [[2.1], [1.9]]])
        score = m.scores(x, centers)
        np.testing.assert_array_equal(m.recalls(score, (0,1,2)), [1., 1., 1.])
        np.testing.assert_array_equal(m.recalls(score[[2,1,0]], (0,2)), [0., 0.])
        self.assertEqual(m.recalls(score[[0,1,0]], (0,2)).mean(), .5)

    def test_failure_equivalence(self):
        # Exercise the actual simulator to verify the two algebraic shortcuts.
        def charts(scenario):
            e = m.exposure(m.people(27, 54008, scenario), m.plan('gap90'), scenario)
            view = m.panels(e, np.asarray(m.DAYS), 'D4')
            x = m.assemble(m.response(e, 14.), view).noisy(m.SENSOR, m.RESIDUAL)
            return x[:, :, -(len(m.DAYS)-1):]
        ref = m.Scenario()
        nominal = charts(ref)
        np.testing.assert_array_equal(charts(replace(ref, coupling=0.)), nominal[[2,2,2]])
        np.testing.assert_array_equal(charts(replace(ref, hidden_delay=True)), nominal[[0,1,0]])


if __name__ == '__main__':
    unittest.main()
