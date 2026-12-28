"""Independent estimators and edge-case checks. Assertions use explicit failures."""

import json
import unittest
from decimal import Decimal as D
from decimal import localcontext
from fractions import Fraction as F

import aggregate as a
import music
import numpy as np
from scipy.stats import binom


def reverse_ipcw(t, k, h):
    # Independent exact IPCW representation. Events come before tied censors.
    G = F(1)
    cif = F(0)
    for day in sorted(set(t[t <= h])):
        y = int(sum(t >= day))
        ev = int(sum((t == day) & np.isin(k, [1, 2, 3])))
        cens = int(sum((t == day) & np.isin(k, [0, 4])))
        cif += F(int(sum((t == day) & (k == 1))), len(k)) / G
        if cens:
            G *= F(y - ev - cens, y - ev)
    return float(cif)


def double_check_dl():
    with localcontext() as c:
        c.prec = 45
        cells = [(D(x), D(y)) for x, y in [(85, 36), (606, 110), (1567, 1193)]]
        y = [x.ln() - z.ln() for x, z in cells]
        w = [x * z / (x + z) for x, z in cells]
        # Pairwise dispersion formula rather than centered residuals.
        q = sum(
            w[i] * w[j] * (y[i] - y[j]) ** 2 for i in range(3) for j in range(i)
        ) / sum(w)
        tau = (
            (q - 2)
            * sum(w)
            / (2 * sum(w[i] * w[j] for i in range(3) for j in range(i)))
        )
        r = [v / (1 + v * tau) for v in w]
        mu = sum(x * z for x, z in zip(y, r)) / sum(r)
        return [
            float(1 / (1 + (-mu - D(i) / sum(r).sqrt()).exp()))
            for i in ["0", "-1.96", "1.96"]
        ]


class TestAudit(unittest.TestCase):
    def test_DL(self):
        x = a.audit_meta([(85, 121), (606, 716), (1567, 2760)])
        np.testing.assert_allclose(
            [x["estimate"], *x["normal95"]], double_check_dl(), rtol=1e-13
        )
        self.assertAlmostEqual(x["I2"], 0.988400726425114)
        self.assertRaises(ValueError, a.audit_meta, [(0, 10), (1, 5)])

    def test_binomial(self):
        for k, n in [(85, 121), (606, 716), (1567, 2760), (0, 10), (10, 10), (1, 4)]:
            l, u = a.cp(k, n)
            self.assertLessEqual(l, k / n)
            self.assertGreaterEqual(u, k / n)
            if k:
                self.assertAlmostEqual(binom.sf(k - 1, n, l), 0.025)
            if k < n:
                self.assertAlmostEqual(binom.cdf(k, n, u), 0.025)

    def test_partial(self):
        for N in range(1, 20):
            for m in range(N + 1):
                for b in range(m + 1):
                    feasible = [(b + i) / N for i in range(N - m + 1)]
                    self.assertEqual(a.bounds(N, m, b), [min(feasible), max(feasible)])
        self.assertEqual(a.selection(5, 0, 0)["L"], [0, 1])
        self.assertRaises(ValueError, a.bounds, 5, 4, 5)
        for N, m, b, c in [(714, 121, 36, 321), (5869, 716, 110, 2825)]:
            z = a.selection(N, m, b)
            self.assertEqual(z["first_missing_H_to_end_L_majority"], c)
            self.assertTrue(2 * (b + c - 1) < N <= 2 * (b + c))
            r = z["odds_tipping"]
            self.assertAlmostEqual((b + (N - m) * r * b / (m - b + r * b)) / N, 0.5)

    def test_shares(self):
        for p in (0, 0.4, 1):
            for h in (0, 0.9):
                for l in (0, 0.6):
                    v = a.share(p, h, l)
                    if v is not None:
                        self.assertEqual(v > 0.5, (1 - p) * l > p * h)
                    else:
                        self.assertEqual(p * h + (1 - p) * l, 0)
        self.assertRaises(ValueError, a.share, -0.3, 1, 1)
        self.assertAlmostEqual(a.ppv(0.00054, 0.9, 0.9), float(F(486, 486 + 99946)))
        self.assertIsNone(a.ppv(0, 1, 1))

    def test_followup(self):
        source = json.loads(a.SRC.read_text())
        d = a.profid(source["PROFID"])
        c = d["observed_unequal_followup"]
        self.assertFalse(c["same_horizon"])
        self.assertNotEqual(*c["means_months"])
        self.assertEqual(c["recorded"], 1193 + 1567)
        self.assertAlmostEqual(c["ratio"], float(F(1193 * 107603, 1567 * 25058)))
        for key, x, y in [("phase1_12", 184, 38), ("phase1_36", 341, 87)]:
            self.assertAlmostEqual(
                d["conditional_reconstructions"][key]["conditional_share"],
                float(F(107603 * y, 25058 * x + 107603 * y)),
            )
        self.assertEqual(c["n"], 140204 - 7543)

    def test_competing_and_ties(self):
        np.testing.assert_allclose(
            music.aj(np.array([1, 1, 1, 2, 3]), np.array([1, 2, 4, 1, 3]), 2),
            [0.5, 0.2, 0],
        )
        np.testing.assert_allclose(
            music.aj(np.array([1, 2]), np.array([2, 0]), 1), [0, 0.5, 0]
        )
        self.assertRaises(ValueError, music.aj, np.array([1]), np.array([0]), 2)

    def test_subgroup_extraction(self):
        src = json.loads(a.SRC.read_text())
        f = src["cases"]["Fingesture"]
        matrix = f["fibrosis_rows_substantial_moderate_mild_none_by_ef_ascending"]
        table = np.add(matrix["men"], matrix["women"])
        self.assertEqual(list(table.sum(axis=0)), f["bins"])
        self.assertEqual(list(table.sum(axis=1)), [140, 386, 158, 32])
        for group, r in zip(
            ["ischaemic", "nonischaemic", "men", "women"], [0.209, 0.259, 0.206, 0.171]
        ):
            self.assertEqual(round(-a.ranks(np.array(matrix[group])), 3), r)
        for group in ("ARIC", "CHS"):
            _, cases, normal, reduced, threshold, _ = src["community_echo"][group]
            self.assertTrue(threshold > 35 and 2 * normal > cases >= normal + reduced)
        for name in ["all_echo_cases", "period_echo_cases"]:
            bands = src["Maastricht"][name]
            self.assertGreater(sum(bands[2:]), sum(bands) / 2)

    def test_ipcw_human(self):
        d = music.load()
        d = d[d[:, 2] > 0]
        self.assertEqual(len(d), 989)
        for name, x in music.split(d).items():
            for h in music.HORIZONS:
                z = music.summary(x, h)
                self.assertAlmostEqual(
                    reverse_ipcw(x[:, 0], x[:, 1], h), z["CIF_scd"], places=12
                )
                self.assertEqual(
                    sum(
                        z[k]
                        for k in [
                            "admin",
                            "lost",
                            "scd",
                            "other_death",
                            "transplant",
                            "risk_before",
                        ]
                    ),
                    len(x),
                )
        self.assertEqual(
            [
                int(sum((x[:, 0] <= 1095) & (x[:, 1] == 1)))
                for x in music.split(d).values()
            ],
            [58, 22, 15, 7],
        )
        y, w = [music.calc(d, h) for h in music.HORIZONS]
        o = music.orders(y, w)
        self.assertAlmostEqual(
            o["composition_first"] + o["risk_second"],
            o["risk_first"] + o["composition_second"],
        )
        self.assertAlmostEqual(o["total"], o["composition_average"] + o["risk_average"])
        self.assertAlmostEqual(w["share_L"], 0.2761276016100638)


if __name__ == "__main__":
    unittest.main(verbosity=2)
