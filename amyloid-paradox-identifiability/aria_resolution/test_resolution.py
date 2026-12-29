"""Numerical and integration invariants for the main study."""

import csv

import numpy as np
from pytest import approx, mark
from scipy.optimize import minimize_scalar

import dynamics as d
import routes as r
from common import BIO, BOUND, CELL, DATA, OBS, OUT, ROOT, SIM, read


def test_evidence():
    for f in [*DATA.glob("*.csv"), *OUT.glob("*.csv")]:
        with f.open() as src:
            items = csv.DictReader(src)
            assert len(set(items.fieldnames)) == len(items.fieldnames), f
            for row in items:
                assert None not in row and None not in row.values(), f
                assert row["label"] in [OBS, BIO, BOUND, SIM, CELL]


def test_binding():
    a = read("binding")
    assert len(a) == 24
    assert all(int(x["detected"]) == bool(x["bound_RU"]) == bool(x["remaining_pct"]) for x in a)
    assert r.binding()[0] == approx((24.1 * 0.62 + 4.4 * 0.46 + 36.2 * 0.59 + 56.8 * 0.48) / 4)
    assert r.binding()[5] == 0


def test_decoupled():
    assert len(set(x["antibody"] for x in r.T)) == 7
    assert [z["drug"] for z in r.X] == [z["antibody"] for z in r.T]
    assert np.isnan(r.PET[4:6]).all()
    assert np.array_equal(d.C.sum(1), d.N)
    assert d.N.sum() == 842
    assert sum(int(x["mri24"]) for x in read("landmarks")) == 154
    assert (d.u[:, :8].sum(1) == 2.5).all()


def test_conservation():
    for k in [0.01, 0.35, 1, 3]:
        a = d.mass(d.u, k)
        assert a.min() >= 0 and np.allclose(a.sum(1) + np.exp(-k * d.u.sum(1)), 1)


def test_linear_commutes():
    for x in [d.u, np.random.default_rng(16).random((4, 38))]:
        assert np.max(abs(d.lag(d.lag(x, 0.3), 0.45) - d.lag(d.lag(x, 0.45), 0.3))) < 1e-14


def test_nonlinear():
    assert d.jam(d.hill(2.0, 1.0), 1.0) == approx(128 / 65)
    assert d.hill(d.jam(2.0, 1.0), 1.0) == approx(128 / 73)
    x = np.arange(0, 2, 0.02)
    assert d.hill(1, 0.3) == approx(1.0)
    assert d.jam(1, 1.0) == approx(1.0)
    assert np.all(np.diff(d.hill(x, 0.3)) > 0)
    assert np.all(np.diff(d.jam(x, 1.0)) > 0)


def test_fixed_parameters_separate():
    a, b = np.array([float(i["driver"]) for i in read("witness", OUT)]).reshape(2, 4, 38)
    assert np.all(np.max(abs(a - b), axis=1) > 1.0e-4)
    assert max(abs(a[0] - b[0])) == approx(0.0212, abs=0.00005)


@mark.parametrize("opt", d.SENS.values())
def test_detection(opt):
    m = d.detection(**opt)
    assert np.all(m >= 0) and np.all(m.sum(1) <= 1.00001)
    assert not np.tril(m, -1).any()


def test_fit():
    _, k = d.fit_pet(np.ones(4, bool))
    z, _ = d.profiles("M2", k, {})
    s = d.optimize(z, d.C)
    p = d.prob(z, s)
    assert np.allclose(p.sum(2), 1) and p.min() >= 0
    idx = d.dev(d.C, p).argmin()
    ref = minimize_scalar(
        lambda t: d.dev(d.C, d.prob(z[idx], t)), bounds=(0.0001, 2), method="bounded"
    )
    assert s[idx] == approx(ref.x, abs=0.00001)


def test_rank_reversal():
    rows = [x for x in read("scores", OUT) if x["test"] == "heldout" and x["source"] == "both"]
    assert float(rows[0]["M2"]) == approx(37.6914, abs=0.002)
    assert float(rows[0]["M3"]) == approx(44.1745, abs=0.002)
    assert min(float(x["difference"]) for x in rows) < 0 < max(float(x["difference"]) for x in rows)
    for order in ["M2", "M3"]:
        z = [f for f in read("transient", OUT) if f["order"] == order and f["training"] in d.ARMS]
        score = [
            sum(float(x["heldout"]) for x in z if x["family"] == key)
            for key in ["baseline", "transient"]
        ]
        assert score[0] == approx(float(rows[0][order]))
        assert score[1] < score[0]


def test_pair():
    v = [
        x
        for x in read("contrast", OUT)
        if x["setting"] == "reference" and x["training"] == "hidden"
    ]
    assert max(float(x["maximum"]) for x in v) < 0.04 < d.Y[0, 0] / d.N[0] - d.Y[1, 0] / d.N[1]


def test_allocations():
    a = read("shuttle_allocations", OUT)
    assert len(a) == 6
    for record in a:
        v = read("shuttle")[int(record["cohort"]) - 3]
        assert int(record["active_count"]) + int(record["placebo_count"]) == int(
            v["events_including_placebo"]
        )
        assert int(record["n"]) + int(record["placebo_n"]) == int(v["n_all"])
    assert float(a[-1]["cp_upper"]) == approx(0.0879881, abs=1e-6)


def test_inverse():
    for z in read("transmission", OUT):
        if z["cohort"] == "4" and z["risk_limit"] == "point" and z["wall_relative"] == "0.2":
            assert 0.14 < float(z["max_tissue_transmission"]) < 0.16
            assert float(z["local"]) < float(z["target"]) < float(z["full"])


def test_external():
    a = [z for z in read("alz4_transport", OUT) if z["omit"] == "none" and z["assay"] == "retained"]
    assert all(0.546 < float(z["required_coefficient"]) < 0.549 for z in a)


def test_reproduction():
    s = (ROOT / "lab.html").read_text()
    assert (
        "connect-src 'none'" in s and "/*DATA*/" not in s and "http:" not in s and "https:" not in s
    )
    for name in [
        "figures/order",
        "figures/routes",
        "atlas/figures/atlas",
        "replay/figures/recurrence",
        "spontaneous/pathology",
    ]:
        for ext in [".png", ".pdf"]:
            assert (ROOT / (name + ext)).stat().st_size > 10000


@mark.parametrize("m", ["M2", "M3"])
def test_joint_intervals(m):
    from joint import joint

    low, a = joint(m, 0.5, 0.2, 0.1, 0, 0.15)
    high, b = joint(m, 0.5, 0.2, 1.0, 0, 0.15)
    assert 3 < low["total"] < 4
    assert 39 < high["total"] < 41
    assert len(a) == len(b) == 8
    for parts in (a, b):
        for j, r0 in enumerate(parts):
            assert r0["fitted_min"] <= r0["fitted_max"]
            assert r0["data_min"] <= r0["data_max"]
            assert (r0["fitted_min"] < r0["fitted_max"]) == (j in (4, 5))
            assert (r0["data_min"] == 0) == (j >= 6)
    assert sum(i["discrepancy"] for i in a) == approx(low["total"])
    assert high["shuttle"] > 30
