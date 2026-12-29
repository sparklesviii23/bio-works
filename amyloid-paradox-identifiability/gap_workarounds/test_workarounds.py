"""Cross-check closed solutions, profiles, source transfers, sham results and the build."""

import re
import numpy as np
from scipy.integrate import solve_ivp
from scipy.stats import norm
import pytest
import bioenergy as e
import circuit as c
import dynamics as d
from shared import ROOT, read, BOUND, NEURO, SIM, TRIAL, GEN
from verify_inputs import verify


def test_frozen():
    verify()
    for folder in ("energy", "dynamics", "circuits", "pauses", "bridge", "vascular", "genetics"):
        for p in (ROOT / folder / "results").glob("*.csv"):
            q = read(str(p.relative_to(ROOT).with_suffix("")))
            assert "evidence" in q and set(q.evidence) <= {BOUND, NEURO, SIM, TRIAL, GEN}, p


def test_atp_source_and_recovery():
    u = e.KM.set_index("protein")
    assert u.loc["ATP8A1", "km_mM"] == 0.267
    assert u.loc["ATP8A2", "sem_mM"] == 0.007
    z = read("energy/results/capacity")
    assert np.allclose(e.rel(z.ten_pct_mM, z.km_mM), 0.1)
    w = read("energy/results/recovery")
    assert np.allclose(
        w[((w.source == "WT") & (w.t_min == 4)) | ((w.source != "WT") & (w.t_min == 15))].remaining,
        0.5,
    )


@pytest.mark.parametrize("f", [0, 0.01, 1.3])
def test_symmetric_rate_change(f):
    b = e.P.b
    k = e.P.k
    t = np.linspace(0.01, 100, 501)
    assert np.allclose(e.outer(k * b, f, t / b), e.outer(k, f / b, t))
    assert np.isclose(e.outer(k * b, f, 1e5), e.outer(k, f / b, 1e5))
    x = np.array([0.01, 0.3])
    assert np.allclose(e.inverse(x, k * (1 - 2 * x) - f * x), [k, f])


def test_inversion_and_shams():
    q = read("energy/results/inversion")
    assert np.allclose(q.k, q.khat) and np.allclose(q.f, q.fhat)
    assert q.valid.min() < 0.9 and (q.rmse_f > 0).all()
    z = read("energy/results/symmetry")
    assert z[z.equal_shape].steady_gap.abs().max() < 1e-14 and z.steady_gap.abs().max() > 0.01
    p = read("energy/results/peak")
    assert np.allclose(p.peak_time, p.gridpeak, rtol=0.013)
    q = read("energy/results/uncertainty").query("t==1 and x0==0").set_index("model")
    assert q.med.matched > 0 > q.med["Ca collapse"]


@pytest.mark.parametrize("f", [0, 0.37, 1])
def test_exact_flow_conservation(f):
    # Independent forward integration of H -> S -> P with S -> H and time-varying hazard.
    rise, fall = 4.5, 6.0
    p, w = d.weights(f, rise)
    control = np.nan
    for former in (False, True):
        state = np.array([1 - d.BASE, d.BASE, 0.0, 0.0])
        for duration, z, half in [(18, int(former), rise), (24, 0, fall), (6, 1, rise)]:

            def fun(t, y):
                a, s, b, u = y
                gamma = np.log(2) / half
                hazard = d.H * (1 - p * u)
                eq = d.BASE * (1 - w * z)
                forward = (hazard + gamma * eq) * a
                back = gamma * (1 - eq) * s
                cut = hazard * (a + s)
                return [-forward + back, forward - back - cut, cut, gamma * (z - u)]

            y = solve_ivp(fun, (0, duration), state, rtol=1e-11, atol=1e-13)
            state = y.y[:, -1]
            assert y.y.min() >= -1e-10
            assert np.allclose(y.y[:3].sum(0), 1) and np.all(np.diff(y.y[2]) >= 0)
        if former:
            wake, saved = d.components((18, 24, 6), rise, fall, f)
            assert np.isclose(state[0] - control, wake + saved, atol=1e-11)
        else:
            control = state[0]
    w, s = d.components((18, 0, 0), rise, fall, f)
    assert np.isclose(w / (w + s), f)


def test_joint_data():
    q = d.data()
    assert len(q) == 147 and len(q.family.unique()) == 4 and q.se.min() > 0
    assert set(q.study).isdisjoint({"S201", "TB1_all"})
    assert not q.visit.eq("paired").any()
    assert len(q[q.study == "GENERATION"]) == 10
    assert np.all(np.isfinite(d.drive(d.schedule(q), 1.0, np.inf)))
    r = read("dynamics/results/appendix")
    assert np.all(abs(r.extraction - r.graph_gap) < r.pixel_bound + [0.0005, 0.0005, 0.5])


def test_weighted_profiles():
    x = read("dynamics/results/best").set_index("model")
    assert np.allclose(x[["C", "S", "T", "assays", "BACE"]].sum(axis=1), x.min_score)
    assert x.loc["no_external", "f18_hi"] == 1 and x.loc["no_external", "f18_lo"] == 0
    assert x.loc["fast_reset", "f18_hi"] < x.loc["linked", "f18_lo"]
    assert x.loc["common_wash", "min_score"] > x.loc["separate", "min_score"]
    q = read("dynamics/results/fitted")
    assert np.isclose((q[q.model == "linked"].z ** 2).sum(), x.loc["linked", "min_score"])
    assert q.query("family=='bace'").pred.max() <= 0
    assert (read("dynamics/results/stress").groupby("model").size() == 10).all()


def test_nonparametric_corners():
    u = read("dynamics/results/witnesses")
    assert np.allclose(u.reconstructed, u.target)
    assert np.allclose(200 * (u.Ht - u.Hc), u.target, atol=3e-8)
    for a in ("t", "c"):
        v = u[[k + a for k in "HSP"]]
        assert (v >= 0).all().all() and np.allclose(v.sum(axis=1), 1)
        assert u.groupby(["study", "f6", "f18"])["P" + a].diff().min() >= 0
    for m in (6, 18):
        x = u[(u.study == "CLARITY") & (u.t == m)]
        assert len(x) == 9
        assert np.allclose(
            200 * (u.Pc - u.Pt)[x.index] * (1 - d.BASE), x.target * (1 - x["f" + str(m)]), atol=1e-8
        )


def test_pause_identification():
    x = read("dynamics/results/conditional").query("rho==0.5")
    assert np.isclose(x.query("visit=='F90' & remaining==0").hi.iloc[0], 0.90104927)
    assert x.query("visit=='OLE'").hi.min() == 1
    assert x.query("visit=='OLE'").lo.max() == 0


def test_severity_and_network_controls():
    u = read("circuits/results/effects").set_index("contrast")
    assert u.loc["10-20", "lo"] > u.loc["21+", "hi"] and u.loc["advanced_SIB", "lo"] > 0
    q = read("circuits/results/restoration")
    assert (q.networks == 192).all()
    assert (q.query("regime=='different_silent'").lift == 0).all()
    t = q.query("regime=='different_infer'").set_index("loss")
    assert t.loc[50, "lo"] > 0 > t.loc[75, "hi"]


def test_roc_ties_and_empirical():
    x = np.array([0, 2, 2, 4])
    y = np.array([1, 1, 2])
    assert np.isclose(c.roc(x, y) + c.roc(y, x), 1)
    assert np.isclose(c.roc(x, x), 0.5)
    z = read("circuits/results/diagnosis")
    assert np.allclose(z.auc, [0.9, 37 / 45, 0.72])
    t = read("circuits/results/roc")
    assert (t.auc - t.mc).abs().max() < 0.011
    assert np.allclose(t[t.fraction == 0].auc, 0.5)
    assert (t[t.fraction < 0].auc < 0.5).all()
    u = read("circuits/results/shams").query("scenario=='confounded'").set_index("test")
    assert u.auc.raw > 0.65 and abs(u.auc.corrected - 0.5) < 0.01
    r = read("circuits/results/requirements")
    assert np.allclose(norm.cdf(r.d_needed / np.sqrt(2)), r.goal)


def test_offline_assets():
    s = (ROOT / "lab.html").read_text()
    assert "default-src 'none'" in s and not re.search("https?://|___DATA___|fetch\\(", s)
    assert len(list((ROOT / "figures").glob("*.png"))) == 4
    for p in (ROOT / "figures").glob("*.png"):
        assert int.from_bytes(p.read_bytes()[16:20], "big") >= 3000
        assert p.with_suffix(".pdf").read_bytes().startswith(b"%PDF")


def test_range_extrema_by_exhaustion():
    # Lower rank here means smaller reduction, hence worse outcome.
    from itertools import combinations

    for v in read("circuits/results/response_bounds").itertuples():
        a, b = (2, 3) if v.m == 9 else (4, 9)
        wins = []
        for loc in combinations(range(a + b), a):
            if loc[0] != 0 or loc[-1] == a + b - 1:
                continue
            wins.append(v.pairs - a * b + sum(j - i for i, j in enumerate(loc)))
        assert (min(wins), max(wins)) == (v.min_wins, v.max_wins)
        assert v.full_lo < v.lo and v.full_hi > v.hi


def test_prior_flicker_propagator():
    from prior_fit import step, path
    from scipy.linalg import expm

    for a, b, k, h in [(1.0, 0.0, 1.0, 0.0), (0.08, 0.11, 0.004, 0.03), (0.4, 100.0, 0.01, 0.5)]:
        M = np.array([[-a - h, b], [a, -b - k - h]])
        assert np.allclose(step(0.7, 0.3, a, b, k, h, 0.17), expm(0.17 * M) @ [0.7, 0.3])
    for m, (A, S) in path(3.0, 0.5, 0.04, 0.65, 1.0, 0.0, 18.0, 42.0, 60.0).items():
        assert abs(S / (A + S) - 0.04) < 1e-12
        if m == 24:
            assert abs(A + S - 0.94) < 1e-6


def test_prior_support_not_conferred_by_data():
    v = read("dynamics/results/original_generator")
    assert set(v.n) == {10890}
    for _, q in v.groupby("model"):
        assert np.ptp(q.score) < 0.03
        assert np.ptp(q.f18) < 0.002
    x = v.query("model=='no_external'")
    for t in (6, 18):
        for lim in ("lo", "hi"):
            assert np.allclose(x[f"f{t}_{lim}"], x[f"f{t}_grid_{lim}"])
