"""Check the algebra, source alignment and reported numerical results."""

import csv
from itertools import product

import numpy as np
from pytest import approx, mark

import identification as ids
import timing as tm
from common import BOUND, DATA, OBS, OUT, PATH, ROOT, SIM, read


def test_labels():
    for path in [*DATA.glob("*.csv"), *OUT.glob("*.csv")]:
        with path.open() as f:
            reader = csv.DictReader(f)
            assert len(set(reader.fieldnames)) == len(reader.fieldnames)
            for x in reader:
                assert None not in x
                assert x.get("label", x.get("classification")) in (BOUND, OBS, PATH, SIM)


def test_data_match():
    t = read("alz6_primary")
    for j, r in enumerate(tm.L):
        assert r["arm"] == t[j]["arm"] == tm.ARMS[j]
        assert int(r["n"]) == tm.base.N[j] == int(t[j]["n"])
        assert [int(r[f"composite{k}"]) for k in (24, 52, 76)] == list(tm.base.Y[j])
        assert int(r["mri24"]) <= int(t[j]["teae_e"]) <= int(r["composite24"])
    assert tm.MRI.sum() == 154
    assert tm.MRI52.sum() == 160
    assert tm.base.K.sum() == 444


def test_reactions():
    a = read("fda_aaci")
    for n, e, r in [(3, 116, 36), (6, 179, 65), (19, 201, 74)]:
        assert sum(int(x["first_aria_e_mri"]) for x in a[:n]) == e
        assert sum(int(x["first_irr_teae"]) for x in a[:n]) == r
    assert float(read("reaction_cap", OUT)[-1]["upper_share"]) == approx(36 / 116)


def test_overlap_variance():
    vals = []
    for j, k in product(range(29), range(30)):
        v = 0
        for row, both in zip(read("fda_alz6"), (j, k)):
            n, r, e = [int(row[x]) for x in ["n", "irr", "aria_e"]]
            y = [1] * (r - both) + [-1] * (e - both) + [0] * (n - r - e + 2 * both)
            v += np.var(y, ddof=1) / n
        vals.append(np.sqrt(v))
    assert max(vals) == approx(float(read("systemic_contrast", OUT)[0]["se_max"]))


def test_cd8_reanalysis():
    assert sum(int(i["all_t"]) for i in read("cd8")) == 65481
    z = {(r["group"], r["feature"], r["denominator"]): r for r in read("cd8_paired", OUT)}
    assert float(z["all", "tem", "cells"]["paired_t_p"]) == approx(0.02336, abs=0.00001)
    assert float(z["all", "tem", "cells"]["exact_two_sided"]) == 0.25
    assert float(z["edema_pairs", "tem", "cells"]["exact_two_sided"]) == 0.5
    assert z["all", "tem", "cd8_subsets"]["higher_in_aria"] == "0"
    assert z["all", "temra", "cd8_subsets"]["higher_in_aria"] == "3"


def test_km_envelope():
    for times in product((0, 1, 2), repeat=5):
        d = 0
        s = 1
        n = 8
        for a in times:
            if a == 1:
                d += 1
                s *= 1 - 1 / n
            if a > 0:
                n -= 1
        lo, hi = tm.km_range(8, n, 1 - s, 1e-10)
        assert lo <= d <= hi


def test_greenwood_envelope():
    for history in product((0, 1, 2), repeat=6):
        n = 15
        s = 1.0
        v = 0.0
        for a in history:
            if a == 1:
                v += 2 / (n * (n - 2))
                s *= 1 - 2 / n
                n -= 2
            elif a == 2:
                n -= 1
        assert n * v <= 1 - s + 1e-12


def test_pet_gain():
    p = read("pet_gain", OUT)[3]
    assert p["day"] == "168" and p["reading"] == "center"
    assert float(p["required_gain_ratio"]) == approx(0.246125, abs=0.000001)
    assert float(p["equal_gain_predicted_d"]) == approx(0.61661, abs=0.00001)
    assert float(read("component_cap", OUT)[-1]["upper_fraction_in_aducanumab"]) == 1


def test_sharp_proxy_endpoints():
    col = lambda k: np.array([float(i[k]) for i in read("alz6_primary")])
    r = col("irr") / col("n")
    e = tm.MRI / col("n")
    x = col("cl_reduction")
    for c, s in product([1.0, 0.8, 0.6], [1.0, 0.7, 0.5]):
        for f in ids.bounds(e, r, x, c, s):
            k0 = (1 - f) * e[0] / x[0]
            rates = np.maximum(c * k0, (e - r / s) / x)
            rates[0] = k0
            assert np.all(rates <= k0 / c + 1e-10)
            assert np.all(s * (e - rates * x) <= r + 1e-10)
            assert np.all(e - rates * x >= -1e-10)
    assert ids.bounds(e, r, x, 0.6, 0.5) == (0.0, 1.0)
    assert ids.bounds(e, r, x, 1.0, 1.0) == approx([0.396461, 4 / 7])
    assert [float(read("proxy_uncertainty", OUT)[0][k]) for k in ["lower", "upper"]] == [0, 1]


def test_projection():
    for row in read("proxy_projection", OUT):
        assert int(row["rank"]) == 2
        assert float(row["nnls_irr"]) == 0 and float(row["slope_irr"]) < 0
        assert float(row["projected_std_minus_mod"]) < 0.01


def test_filter_order():
    d = read("order_reversal", OUT)
    arr = lambda k: np.array([float(z[k]) for z in d])
    assert np.max(abs(arr("immune_first_intermediate") - arr("drainage_first_intermediate"))) > 0.1
    assert np.max(abs(arr("immune_first_endpoint") - arr("drainage_first_endpoint"))) < 1e-14


@mark.parametrize("q,m", [(1, 0.8), (2, 0), (0.75, 0)])
def test_shared_alias(q, m):
    assert np.allclose(tm.shared_curves("pulse", q, m, {}), tm.base.clocks("M3", q, m, {})[1])


def test_conditional_and_paired():
    blocks, _ = tm.options()
    assert [v[0, 0] for v in blocks] == [9, 3, 6, 7]
    for b, n in zip(blocks, tm.MRI):
        assert np.all(b.sum(axis=1) == n)
    z = [
        x for x in read("early_predictions", OUT) if x["time"] == "calendar" and x["first"] == "M2"
    ]
    p, q = [
        np.array([float(x[col]) for x in z]).reshape(4, 3) / tm.MRI[:, None]
        for col in ["prediction_first", "prediction_M3"]
    ]
    assert np.allclose(p.sum(1), 1) and np.allclose(q.sum(1), 1)
    v = [tm.dev(np.array(o), p) - tm.dev(np.array(o), q) for o in product(*blocks)]
    assert tm.score_bounds([p, q], blocks) == approx([min(v), max(v)])


def test_timing_ranking():
    v = [float(z["difference"]) for z in read("timing_scores", OUT) if z["versus_M3"] == "M2"]
    assert v[0] == approx(1.74938, abs=0.001)
    assert min(v) < 0 < max(v) and sum(x > 0 for x in v) == 13
    res = read("timing_resampling", OUT)[0]
    assert float(res["low"]) < 0 < float(res["high"])
    loss = [
        sum(
            float(z["original_test_deviance"])
            for z in read("folds", OUT)
            if z["model"] == m and z["setting"] == "reference"
        )
        for m in ["M2", "M3", "pulse"]
    ]
    assert loss == approx([30.541, 30.139, 29.415], abs=0.002)


def test_figures():
    for name in ["timing", "paired", "proxies"]:
        for ext in ["png", "pdf"]:
            assert (ROOT / "figures" / f"{name}.{ext}").stat().st_size > 10000
