"""Mechanism invariants, quantitative checks and challenge tests."""

import unittest

import numpy as np
from numpy.testing import assert_allclose
from scipy.integrate import simpson

from discriminate import closest
from memory import Memory
from recovery_paths import (
    gain,
    load,
    matched,
    network,
    original,
    pulse,
    repairing_tau,
    simulate,
    weights,
)


class Recovery(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.p = original()
        cls.w = weights(cls.p)
        cls.paths = load("paths")

    def test_equal_burden(self):
        time = np.linspace(0, 24, 2401)
        for shape, end in [("single", 12), ("short", 12), ("two", 18)]:
            s = pulse(time, shape)
            self.assertAlmostEqual(simpson(s, x=time), 1.2)
            assert_allclose(s[time >= end], 0.0)
            self.assertTrue((s >= 0).all())

    def test_alias(self):
        q = gain(self.p)
        for scenario in self.paths["check"].values():
            self.assertLess(scenario["max_ratio_error"], 1e-10)
        z = simulate(self.p, self.w, shape="pulse", months=240, dt=1 / 8)
        assert_allclose(z["IS"][-1] * q, z["IT"][-1], atol=1e-10)
        with self.assertRaises(ValueError):
            gain(self.p | {"growth": np.zeros_like(q)})

    def test_no_injury(self):
        z = simulate(self.p, self.w, shape="pulse", months=36, level=0.0)
        for state in z.values():
            assert_allclose(state, 0.0)

    def test_numerical_recovery(self):
        a = self.paths["scenarios"]["single"]
        b = matched(self.p, self.w, dt=1 / 32)
        assert_allclose(a["cases"]["tau"], b["cases"]["tau"], atol=1e-6)
        assert_allclose(a["delayed"], b["delayed"], atol=1e-6)
        z = simulate(self.p, self.w, shape="pulse", months=84)
        assert_allclose(z["IT"], repairing_tau(self.p, half=np.inf), atol=1e-8)
        repair = np.array(b["cases"]["repair"])
        self.assertTrue((repair[:, -1] < 1.0).all())

    def test_network_decay(self):
        for half in [3, 24, 480]:
            q = network(half)
            assert_allclose(q[12:] / q[12], 2 ** (-np.arange(73) / half), atol=1e-10)
        assert_allclose(network(np.inf)[12:], 1.2 / 18, atol=1e-10)
        for months, (b, c) in self.paths["half_limits"].items():
            assert_allclose(2 ** (-int(months) / np.array([b, c])), [0.9, 0.95])

    def test_memory(self):
        b = Memory(89)
        for new in [True, False]:
            for mech in ["loss", "silent", "tau", "network", "ongoing"]:
                self.assertAlmostEqual(b.measure(mech, 0, new), 0.0)
            self.assertEqual(
                b.measure("loss", 0.47, new), b.measure("silent", 0.47, new)
            )
        self.assertEqual(b.measure("network", 0.41), b.measure("ongoing", 0.41))
        self.assertEqual(b.measure("tau", 1), b.normal[0] - 0.5)

    def test_heldout_and_encoding(self):
        z = load("memory")
        for r in z["cases"].values():
            self.assertLess(abs(r["old"][1]["mean"] - z["target"]), 0.02)
        self.assertGreater(z["encoding_only"]["during"]["mean"], 0.2)
        self.assertEqual(z["cases"]["silent"], z["cases"]["loss"])
        self.assertGreater(
            z["cases"]["ongoing"]["new"]["mean"], z["cases"]["network"]["new"]["mean"]
        )

    def test_blind(self):
        t = np.array([[1.0, 1.0, 1.0], [2.0, 1.0, 0.5], [0.5, 1.0, 1.2]])
        pred = closest(
            t * np.array([3, 0.4, 2])[:, None],
            [v[None, :] for v in t],
            np.random.default_rng(1),
        )
        assert_allclose(pred, np.arange(3))
        results = load("discrimination")["results"]
        for variants in results.values():
            for case in variants.values():
                assert_allclose(np.array(case["matrix"]).sum(axis=1), 1)
                self.assertAlmostEqual(
                    np.trace(case["matrix"][:3]) / 3, case["mean_accuracy"]
                )

    def test_rbanstotal(self):
        a, b, c, _ = load("observed")
        self.assertAlmostEqual(a["diff"], -2.8)
        self.assertAlmostEqual(b["diff"], -0.5)
        self.assertAlmostEqual(c["diff"], 2.3)
        self.assertAlmostEqual(c["se"], np.sqrt(8.6**2 / 364 + 8.2**2 / 241))
        self.assertLess(b["interval"][0], 0.0)
        self.assertGreater(b["interval"][1], 0.0)
