"""Orthogonal numerical checks and regression tests on the generated study."""

import csv
import json
import unittest

import numpy as np
from scipy.integrate import quad, solve_ivp

import kinetics as k
import pathways as p


class ExposureTests(unittest.TestCase):
    def test_infusion_mass_and_units(self):
        pk = k.exposure()
        self.assertAlmostEqual(pk["serum"][84 * 24 + 1], 287.04, places=2)
        self.assertAlmostEqual(pk["csf"][85 * 24], 263 / 150, places=10)
        self.assertAlmostEqual(pk["csf"][98 * 24], 116 / 150, places=10)
        # The 40th infusion begins on day 546. Integrate the last *complete* interval.
        avg = np.trapezoid(pk["serum"][532 * 24 : 546 * 24 + 1]) / 336
        self.assertAlmostEqual(avg, 720 / (336 * k.CL), delta=0.001)
        self.assertAlmostEqual(k.TARGETS["low"].kd, 270)

    def test_no_drug_is_control(self):
        pk = k.exposure(until=55)
        y = k.binding(pk, [k.Case(access=0, source="common")])
        np.testing.assert_allclose(y["drug"], 0)
        np.testing.assert_allclose(y["bound"], 0)
        np.testing.assert_allclose(y["free"], y["untreated"], atol=1e-11)
        # Zero input should produce no difference in any tau state.
        for mode in ("stock", "events", "soluble"):
            np.testing.assert_array_equal(
                p.tau(pk["days"], np.zeros_like(pk["days"]), mode), 0.0
            )

    def test_mass_balance_and_refinement(self):
        cases = [
            k.Case(),
            k.Case("large"),
            k.Case("low", source="common"),
            k.Case("dimer", source="common", load=1000),
            k.Case("small", source="early", load=1e6),
            k.Case(ratio=0.1),
        ]
        results = []
        for steps in (24, 48):
            pk = k.exposure(steps)
            t = pk["days"]
            y = k.binding(pk, cases)
            for j in range(len(cases) - 1):
                name = ["replay", "replay", "flat", "flat", "early"][j]
                np.testing.assert_allclose(
                    (y["free"] + y["bound"])[:, j], k.trends(t)[name], atol=2e-10
                )
            results.append(
                [
                    p.sample(
                        t,
                        p.budget(
                            t,
                            p.direct(
                                t,
                                y["free"][:, j],
                                y["bound"][:, j],
                                y["untreated"][:, j],
                            ),
                        ),
                    )
                    for j in range(len(cases))
                ]
            )
        np.testing.assert_allclose(*results, rtol=0, atol=3e-6)

    def test_independent_radau(self):
        # Independent continuous ODE, including a non-negligible site load and
        # unequal clearances. Split at infusion boundaries. Time unit here is hours.
        pk = k.exposure(until=28)
        test = k.Case(load=1e5, ratio=0.3, access=0.7)
        y = k.binding(pk, [test])
        half, gain = k.calibration()

        def rhs(hour, state):
            x, w, d, f, c = state
            exchange = k.Q * (x / k.V1 - w / k.V2)
            v = 0.000000001 * 5.3e5 * 3600 * d * f - 0.00045 * 3600 * c
            source = (0.59 / 371 + 1.272 * (1 + 0.59 * hour / (24 * 371))) / 24
            return [
                infusion - k.CL * x / k.V1 - exchange,
                exchange,
                np.log(2) / (24 * half) * (0.7 * gain * 1e6 / k.MW * x / k.V1 - d)
                - 0.11 * v,
                source - 0.053 * f - v,
                v - 0.3 * 0.053 * c,
            ]

        state = [0.0, 0.0, 0.0, 1.0, 0.0]
        for start, end, infusion in [
            (0, 1, 720),
            (1, 336, 0),
            (336, 337, 720),
            (337, 672, 0),
        ]:
            sol = solve_ivp(
                rhs, (start, end), state, method="Radau", atol=1e-11, rtol=1e-9
            )
            self.assertTrue(sol.success)
            state = sol.y[:, -1]
            self.assertAlmostEqual(state[0] / k.V1, pk["serum"][end], places=7)
            if infusion == 0:
                np.testing.assert_allclose(
                    state[2:],
                    [y[key][end, 0] for key in ["drug", "free", "bound"]],
                    atol=1e-5,
                    rtol=0,
                )


class MappingTests(unittest.TestCase):
    def setUp(self):
        self.t = np.arange(k.END * 24 + 1) / 24

    def test_tau_integral(self):
        q = p.tau(self.t)
        np.testing.assert_allclose(q, 1 - np.exp(-0.14 * self.t / 365.25), atol=1e-14)
        expected = sum(
            (v - u) / (b - a) * quad(lambda t: 1 - np.exp(-0.14 * t / 365.25), a, b)[0]
            for u, v, a, b in [(0, 0.364, 0, 91), (0.364, 0.626, 91, 189)]
        )
        self.assertAlmostEqual(p.summarize(self.t, q)["cap27"], expected, places=10)
        r = p.threshold(self.t)
        self.assertAlmostEqual(
            p.summarize(self.t, p.tau(self.t, growth=r))["cap27"], 0.172
        )
        self.assertAlmostEqual(
            p.summarize(self.t, p.tau(self.t, mechanism="events"))["cap27"], 0.626
        )

    def test_delay_and_filter(self):
        q = p.tau(self.t, mechanism="stock", delay=195.0)
        np.testing.assert_array_equal(q[self.t <= k.DAY6], 0)
        sol = p.tau(self.t, mechanism="soluble")
        np.testing.assert_allclose(sol, 1 - 2 ** (-self.t / 23), atol=1e-12)
        # Fully retained activity erases any direct benefit at equal totals.
        for r in (0.0, 0.5, 1.0):
            a = p.direct(
                self.t,
                np.full_like(self.t, 0.25),
                np.full_like(self.t, 0.75),
                np.ones_like(self.t),
                residual=r,
            )
            np.testing.assert_allclose(
                a, 0.75 * (1 - r) * (1 - np.exp(-self.t / p.RECOVERY)), atol=1e-12
            )

    def test_capacity_intervals(self):
        self.assertIsNone(p.summarize(self.t, np.zeros_like(self.t))["feasible_low"])
        self.assertIsNone(p.summarize(self.t, -np.ones_like(self.t))["fraction27"])
        self.assertAlmostEqual(
            p.summarize(self.t, np.ones_like(self.t))["fraction27"], 0.172 / 0.626
        )
        self.assertIsNone(p.summarize(self.t, p.tau(self.t))["feasible_low"])

    def test_files(self):
        out = p.HERE / "results"
        stats = json.loads((out / "summary.json").read_text())
        self.assertLess(stats["reference"]["attachment_8.2"]["cap27"], 0.172)
        self.assertGreater(stats["reference"]["attachment_2.3"]["cap27"], 0.172)
        self.assertAlmostEqual(stats["reference"]["small"]["cap27"], 0.33941, places=5)
        self.assertAlmostEqual(
            stats["crosscheck"]["week79_only_scaling"]["stock_instant"][1],
            0.05023,
            places=5,
        )
        for key in ["binding", "tau"]:
            with (out / (key + ".csv")).open() as stream:
                self.assertEqual(
                    len(list(csv.DictReader(stream))), stats["n_" + key + "_rows"]
                )
        self.assertNotIn("/*DATA*/", (p.HERE / "lab.html").read_text())
