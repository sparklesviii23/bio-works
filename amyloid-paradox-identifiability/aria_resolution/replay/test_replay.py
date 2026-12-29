"""Numerical checks of recurrence analysis and finite witnesses."""

from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path

import numpy as np
from pytest import approx, mark

spec = spec_from_file_location("study_replay", Path(__file__).with_name("replay.py"))
m = module_from_spec(spec)
spec.loader.exec_module(m)


def test_first():
    assert m.C.sum(0).tolist() == [86, 239, 117, 2]
    assert m.C[:3].sum(0).tolist() == [56, 131, 70, 2]
    assert m.C[3:6].sum(0).tolist() == [20, 79, 37, 0]
    assert np.array_equal(m.C.sum(1), [int(v["total"]) for v in m.timing])
    assert list(m.pool) == [2031, 444, 259, 315, 216]


def test_selection():
    assert sum(int(x["first"]) for x in m.selection) == 443
    assert sum(int(x["returned"]) for x in m.selection) == 315
    assert sum(int(x["free"]) for x in m.selection) == 216
    assert (
        sum(int(x[k]) for x in m.selection for k in ["sym_mild", "sym_moderate", "sym_severe"])
        == 14
    )


def test_clocks():
    assert m.E * m.g(m.B / m.E, 19 / 3) == approx(536.15091, abs=0.00001)
    lo, hi = m.block_bounds(m.N, m.F, m.E, m.B, m.a)
    assert lo > 2 * m.a and lo < hi
    assert lo / m.a - 1 == approx(1.496939, abs=1e-6)
    # All random latent mixtures must have the observed middle horizon between the analytical extremes.
    rng = np.random.default_rng(108)
    for c in np.linspace(0.25, 0.97, 12):
        z = rng.exponential(2.0, 60)
        e, M, f = [(-np.expm1(-t * z)).mean() for t in (m.a, c, 1.0)]
        lo, hi = m.block_bounds(1.0, f, e, M - e, m.a)
        assert lo <= c <= hi


def test_envelope():
    x = m.read("timing_test", m.OUT)[0]
    assert float(x["max_second_given_first_and_total"]) == approx(108.528688, abs=1e-5)
    assert 0.0100 < float(x["tail_sup_lower"]) <= float(x["tail_sup_upper"]) < 0.0103


def test_jensen():
    for b, v, w in [(m.a, 0.309608, 0.311624), (1.0, 0.381686, 0.402378)]:
        assert 1 - m.jensen(m.pool, b)[2] / 315 == approx(v, abs=1e-6)
        assert 1 - sum(m.jensen(x, b)[2] for x in m.G[:3]) / 315 == approx(w, abs=1e-6)


def test_contacts():
    x = m.read("dual", m.OUT)[0]
    h, l, k, b, u, v, w = [
        float(x[key])
        for key in ["z_high", "z_low", "low_return_mass", "b", "w_return", "w_capacity", "w_late"]
    ]
    assert b == approx(0.134906706, abs=1e-8)
    assert abs(m.dual_system([h, l, k, b, u, v, w])).max() < 1e-9
    y = np.geomspace(1e-30, 1.0, 5000)
    assert (u * (1 - y) + v * y + w * (y**m.a - y) - (1 - y) * y**b).min() > -1e-9
    assert max(float(x["absolute_error"]) for x in m.read("primal_check", m.OUT)) < 0.002


@mark.parametrize("variant", ["finite", "boundary"])
def test_joint_witness(variant):
    rows = m.read(variant + "_return_selection", m.OUT)
    for g, i in enumerate(m.groups[:3]):
        a = [r for r in rows if r["group"] == i["group"]]
        assert sum(float(r["returned"]) for r in a) == approx(int(i["returned"]))
        assert sum(float(r["symptomatic_repeat"]) for r in a) == approx(int(i["second_sym"]))
        assert sum(float(r["free"]) for r in a) == approx(m.G[g, 4])
        assert sum(float(r["symptomatic_repeat"]) for r in a if r["first_sym"] == "True") == approx(
            int(i["second_sym_first_sym"])
        )
    for s in m.selection:
        a = [
            r
            for r in rows
            if r["first_grade"] == s["first_grade"]
            and (r["first_sym"] == "True") == bool(int(s["first_sym"]))
        ]
        assert sum(float(r["free"]) for r in a) == approx(int(s["free"]))
        assert sum(float(r["returned"]) for r in a) == approx(int(s["returned"]))
    cells = m.read(variant + "_cells", m.OUT)
    for obs in m.mri[:-1]:
        chosen = [
            r for r in cells if r["group"] == m.names[int(obs["copies"])] and r["mri"] == obs["mri"]
        ]
        for key in ["first", "n"]:
            assert sum(float(r[key]) for r in chosen) == approx(int(obs[key]))


def test_finite_clock():
    rows = m.read("finite_clock", m.OUT)
    for i, group in enumerate(m.names[:3]):
        x = [r for r in rows if r["group"] == group]
        assert len(x) == 19
        assert float(x[2]["cumulative_clock"]) == approx(m.a)
        assert min(float(r["increment"]) for r in x) > -1e-8
        assert np.allclose([float(r["predicted_cumulative"]) for r in x], np.cumsum(m.C[:, i]))


def test_ledger():
    for r in m.read("cohorts"):
        assert r["source"].startswith("https://")
        if r["post_resolution_or_continued"]:
            assert int(r["recurrent"]) <= int(r["post_resolution_or_continued"]) <= int(r["first"])
    for f in [*m.DATA.glob("*.csv"), *m.OUT.glob("*.csv")]:
        assert all(r["label"] in [m.TRIAL, m.BOUND, m.SIM] for r in m.read(f.stem, f.parent))
    assert float(m.read("clarity", m.OUT)[2]["min_risk"]) == approx(20 / 37)
