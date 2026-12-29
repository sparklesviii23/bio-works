"""Reproducibility, primary source checks and adversarial identification checks."""

import importlib.util
from pathlib import Path
import numpy as np
import pandas as pd
import pytest
from scipy.linalg import expm

spec = importlib.util.spec_from_file_location("alz6bridge", Path(__file__).with_name("run.py"))
b = importlib.util.module_from_spec(spec)
spec.loader.exec_module(b)


def read(name):
    return pd.read_csv(b.O / (name + ".csv"))


def test_trial_and_schedule():
    v = read("curves")
    assert len(v) == 36 and v.evidence.eq(b.TRIAL).all()
    assert v.query("week==12").cl.isna().all()
    assert v.query("week>0").ptau.notna().all()
    np.testing.assert_allclose(
        v.query("week==12").ptau, [-0.10070, -0.09369, -0.07928, -0.05890], atol=5e-6
    )
    np.testing.assert_allclose(v.query("week==76").cl, [-72.1, -70.9, -69.0, -68.1])
    y = v[v.week.isin([24, 52, 76])]
    assert (y.ptau - y.ptau_fig).abs().max() <= 0.0051
    assert (y.ptau_se - y.ptau_se_fig).abs().max() <= 0.00055
    assert b.G.treated.sum() == 842
    assert len(pd.read_csv(b.D / "outcomes.csv")) == 8


def test_full_deciles_and_selection():
    d = read("deciles")
    assert d.n.sum() == 1582 and d.treated.sum() == 766
    v = read("ecological")
    np.testing.assert_allclose(
        v.loc[~v.adjust_treatment_fraction, "r2"][:3], [0.87, 0.73, 0.86], atol=0.005
    )
    k = v.loc[v.adjust_treatment_fraction & v.outcome.isin(["cdr", "iadrs"])]
    assert (k.loo_min < 0).all() and (k.loo_max > 0).all()
    assert v[v.outcome == "share"].r2.iloc[0] > 0.90


def test_control_solution():
    dt = 0.5
    u = np.zeros((1, 1, 152))
    H, S = b.hsp(u)
    t = 76 / b.YR
    risk = -np.log(0.94) / 2 * (0.65 * t + 0.35 * 2 * np.expm1(0.14 * t) / np.expm1(0.28))
    np.testing.assert_allclose((H + S)[0, 0], np.exp(-risk), rtol=1e-10)
    np.testing.assert_allclose(S / (H + S), 0.01, rtol=1e-10)
    for z in [0, 0.4, 0.7]:
        a = -np.log(0.94) / 2 * 0.65
        k = np.log(2) * b.YR * 168
        forward = a * (1 - z) + k * 0.01 * (1 - z) / (1 - 0.01 * (1 - z))
        matrix = np.array([[-forward, k], [forward, -k - a / 0.01]])
        exact = expm(t * matrix) @ np.array([0.99, 0.01])
        common = np.exp(a * t - risk)
        H, S = b.hsp(u + z, dt=dt)
        np.testing.assert_allclose([H.item(), S.item()], exact * common, rtol=2e-10)
        assert 0 < S < H and H + S <= 1


def test_pk_conservation_and_stop():
    t, c = b.pk()
    np.testing.assert_allclose(c[:2, t < 12].mean(-1) * 12 * 168, [64300, 62100])
    np.testing.assert_allclose(c[:2, t >= 72].mean(-1), [59.6, 59.7], rtol=0.001)
    assert np.all(c > 0)
    assert np.all(b.pk(stop=28)[1][:, -1] < 0.2)
    assert b.fda(1, None, True, nostop=True)[0, 1] == 1


def test_monotonicity_rejection_and_bounds():
    with pytest.raises(ValueError):
        b.envelope([0, 5, 4, 8])
    with pytest.raises(ValueError):
        b.envelope([0, 57, 70.6, 70.9], 2)
    z = read("bounds")
    for law in z.law.unique():
        w = z[(z.law == law) & (z.arm == "Modified")]
        assert (np.diff(w.lo) > 0).all() and (np.diff(w.hi) < 0).all()
    r = (
        read("retention")
        .query("arm=='Modified'")
        .merge(read("reference_bounds"), on="model", suffixes=["", "_bound"])
    )
    assert len(r) == 4 and (r.lo_bound < r.ratio).all() and (r.hi_bound > r.ratio).all()


def test_sham_and_convergence():
    a = read("stress")
    assert (a[a.test == "identical biomarker sham"].ratio == 1).all()
    r = read("retention")
    m = r[r.arm == "Modified"].merge(a[a.test == "fine step"], on=["model"])
    assert len(m) == 4 and (m.ratio_x - m.ratio_y).abs().max() < 0.0001
    assert (r.query("arm=='Standard'").ratio == 1).all()
    np.testing.assert_allclose(r.cdr + r.lost, 0.7)
    assert (m.lo_x < 1).all() and (m.hi_x > 1).all()


def test_seeded_replay(tmp_path, monkeypatch):
    before = read("retention")
    monkeypatch.setattr(b, "O", tmp_path)
    b.main()
    pd.testing.assert_frame_equal(before, read("retention"), rtol=1e-7)


def test_simultaneous_mixture_envelope():
    q = read("retention").merge(read("mixtures"), on="arm", suffixes=("", "_all"))
    assert np.all(q.ratio >= q.minimum)
    assert np.all(q.ratio <= q.maximum)
    assert np.all(q.lo >= q.ratio_lo)
    assert np.all(q.hi <= q.ratio_hi)
