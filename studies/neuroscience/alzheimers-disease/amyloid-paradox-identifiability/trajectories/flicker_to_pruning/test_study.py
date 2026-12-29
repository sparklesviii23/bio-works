"""Numerical, transcription and identifiability checks for the offline build."""

import re
from dataclasses import replace
from pathlib import Path

import numpy as np
import pytest

from audit_trial import check_pixels
from experiments import activity_target
from fit import (
    CLIN,
    DATA,
    DAYS,
    NG,
    OUTCOMES,
    REF,
    fit,
    grid,
    observed,
    read,
    regression,
)
from model import LN2, MONTH, STOP, YEAR, Case, paired, placebo, simulate, step
from withdrawal import PANEL, anchored


def results(name):
    return read(name, "results")


def test_figures_and_trial_signs():
    check_pixels()
    assert len(DATA) == 22
    assert sum(r["method"] == "digitized" for r in DATA) == 7
    for r in DATA:
        assert abs(float(r["gap"]) - float(r["placebo"]) + float(r["treated"])) < 0.00101
        if r["hi"]:
            assert float(r["lo"]) < float(r["gap"]) < float(r["hi"])
    assert list(observed(NG)["weeks"]) == [53, 77]
    assert list(observed(CLIN[0])["weeks"]) == [13, 27, 39, 53, 65, 79]
    assert list(observed(NG)["y"]) == [63.266, 89.66]
    assert list(observed(CLIN[0])["y"]) == [0.067, 0.172, 0.228, 0.366, 0.39, 0.451]


def test_archive_statistics():
    row = next(
        r
        for r in read("uptake")
        if r["unit"] == "raw index" and r["glia"] == "Microglia" and r["time"] == "60"
    )
    assert int(row["positive_pairs"]) == 10 and int(row["n_pairs"]) == 11
    assert float(row["paired_mean"]) == pytest.approx(
        float(row["ad_mean"]) - float(row["control_mean"])
    )
    assert len(read("complement")) == 26


def test_conditional_challenge_and_return():
    t = activity_target()
    assert t["fraction_of_wt_loss"] == pytest.approx(0.934708, abs=0.00001)
    assert t["excess_pp"] == pytest.approx(14.916522)
    for r in results("challenge"):
        assert sum(float(r[k]) for k in "ARL") == pytest.approx(1)
        if r["minute"] == "60":
            assert 1 - float(r["A"]) == pytest.approx(t["conditional_target"])
        if r["minute"] == "120":
            assert 1 - float(r["A"]) < t["conditional_target"]


def test_step_closed_forms():
    # Repeated root, A -> R -> L at equal rates, with common removal.
    a, r = step(1.0, 0.0, 0.6, 0.0, 0.6, 0.01, 2.0)
    np.testing.assert_allclose([a, r], np.exp(-1.22) * np.array([1.0, 1.2]))
    np.testing.assert_allclose(step(0.3, 0.7, 0.0, 0.0, 0.0, 0.0, 5.0), [0.3, 0.7])
    a, r = step(1.0, 0.0, 2.0, 3.0, 0.0, 0.0, 1.0)
    assert r == pytest.approx(0.4 * (1 - np.exp(-5)))
    assert a + r == pytest.approx(1.0)


def test_positive_absorbing():
    cs = REF + [Case(bridge=3, fatigue=3), Case(r=0.08, relief=1.0, growth=0)]
    t = simulate(cs, [0, 1 / 1440, 1 / 24, 1, 7, 90, 553, 643, 1283])
    for key in "ARL":
        assert np.min(t[key]) >= -1e-12
    np.testing.assert_allclose(t["A"] + t["R"] + t["L"], 1.0, atol=2e-14)
    assert np.min(np.diff(t["L"], axis=1)) >= 0.0
    np.testing.assert_allclose(t["glia"] + t["intrinsic"], t["cut"])


def test_exact_placebo_and_zero_exposure():
    days = [0, 7, 553, 2 * YEAR]
    cases = [replace(c, relief=0.0) for c in REF] + [Case(bridge=3, relief=0.0, fatigue=1)]
    numerical = simulate(cases, days)
    p = placebo(cases, days)
    np.testing.assert_allclose(p["N"][:, -1], 0.94, atol=1e-14)
    for key in p:
        np.testing.assert_allclose(p[key], numerical[key], atol=4e-10, rtol=0.0)


def test_decomposition_and_equivalence():
    d = paired(REF, DAYS)
    r = np.array([c.r0 for c in REF])[:, None]
    np.testing.assert_allclose(
        d["active"], (1 - r) * d["structural"] + d["composition"], atol=2e-15
    )
    for key in ["active", "structural", "injury", "cut"]:
        np.testing.assert_array_equal(d[key][0], d[key][2])
    assert np.max(d["glia"][0]) > 0 and np.all(d["glia"][2] == 0)


def test_no_recovery_analytic_curve():
    c = Case(bridge=2, relief=0.6)
    d = paired([c], DAYS)
    k = LN2 / (MONTH * c.onset)
    delta = c.j * c.relief * (DAYS + np.expm1(-k * DAYS) / k)
    np.testing.assert_allclose(d["active"][0], d["placebo"]["A"][0] * np.expm1(delta), atol=5e-10)


def test_cut_alone_fails():
    d = paired([REF[1]], DAYS, downstream_only=True)
    np.testing.assert_allclose(d["active"], 0.0, atol=4e-10)
    assert d["structural"][0, -1] > 0.0


def test_selective_glial_perturbation():
    d = paired([replace(c, relief=0) for c in REF], DAYS, block_glia=0.8)
    assert d["active"][0, -1] > 0.02
    np.testing.assert_allclose(d["active"][1:], 0.0, atol=4e-10)


def test_tag_threshold():
    row = next(r for r in results("tag_race") if r["r0"] == "0.01" and r["recovery_half_h"] == "1")
    limit = float(row["max_mean_per_step_h"])
    assert (1 + LN2 * limit) ** -3 == pytest.approx(float(row["p_required"]))
    assert limit == pytest.approx(19.4165, abs=0.001)


def test_covariance_and_constraints():
    x = np.array([[1.0, 2.0, 4.0], [1.0, 2.0, 4.0]])
    beta, _, _ = regression(x, x[0] * 2, np.ones(3), 0.5, limit=np.array([1.0, 3.0]))
    np.testing.assert_allclose(beta, [1.0, 2.0])
    beta, _, _ = regression(x, -x[0], np.ones(3))
    assert np.max(abs(beta)) == 0.0


def test_whole_visit_exclusion(monkeypatch):
    d = paired(REF, DAYS)
    a, aa = fit(REF, d, omit=[18])
    for row in DATA:
        if row["month"] == "18":
            monkeypatch.setitem(row, "gap", "11")
            monkeypatch.setitem(row, "placebo", "0")
    b, bb = fit(REF, d, omit=[18])
    np.testing.assert_array_equal(a, b)
    for ep in OUTCOMES:
        np.testing.assert_array_equal(aa[ep]["pred"], bb[ep]["pred"])


def test_flattening_uncertainty():
    z = [float(r["z"]) for r in results("bend")]
    assert z[0] < 1 and z[2] < 1.96 and z[3] > 1.96


def test_arrest_control():
    row = next(r for r in results("tau_arrest") if r["growth"] == "0.14" and r["month"] == "6")
    assert float(row["full_share"]) == pytest.approx(0.0199493, abs=1e-7)


def test_reanchoring_and_convergence():
    cs = REF + [
        Case(bridge=2, onset=0.1, relief=0.9, removable=0.95),
        Case(onset=12, r=0.08, removable=0.95),
    ]
    base = anchored(paired(cs, PANEL), PANEL)
    fine = anchored(paired(cs, PANEL, max_step=1 / 24), PANEL)
    np.testing.assert_allclose(base["cdr"][:, PANEL.index(STOP)], 0.451)
    np.testing.assert_allclose(base["ng_rate"][:, PANEL.index(539)], 89.66)
    for key, err in [("cdr", 0.0003), ("ng_rate", 0.08), ("sv2a_pp", 0.00001)]:
        assert np.max(abs(base[key] - fine[key])) < err


def test_gap_bound_and_exact_catchup():
    r = next(r for r in results("loss_bound") if r["after"] == "90")
    assert 0.447 < float(r["cdr_floor"]) < 0.448
    H = float(r["log_advantage_at_stop"])
    q = float(r["b2_retention_floor"]) * np.expm1(H - float(r["extra_log_loss"])) / np.expm1(H)
    assert q == pytest.approx(float(r["b1_retention"]))
    for t in results("ranges"):
        if t["bridge"] == "2" and t["visit"] == "D90":
            assert float(t["retention_min"]) >= float(r["b2_retention_floor"]) - 1e-6


def test_forecast_scenarios():
    rows = results("withdrawal")
    for b in ["1", "2", "3"]:
        group = [
            r
            for r in rows
            if r["model"] == "reference" and r["bridge"] == b and r["visit"] == "D90"
        ]
        assert len(group) == 6
        fast = next(r for r in group if r["half_months"] == "0.5" and r["residual"] == "0")
        assert float(fast["ng_rate"]) < 0 < float(fast["ng_stock"])
        assert float(fast["cdr_continue_minus_stop"]) > 0
        assert float(fast["cdr"]) == pytest.approx(0.46746 if b == "2" else 0.34093, abs=0.0001)
        if b == "3":
            assert float(fast["c1q_direct"]) == 0 and float(fast["c1q_reactive"]) > 0


def test_grid_and_no_fictitious_observations():
    assert len(results("grid")) == 2 * len(grid()) == 2970
    assert len(results("held_out")) == 3 * 2 * 14
    assert len(results("fitted")) == 2 * 3 * 2 * 14
    assert all(r["month"] in ("12", "18") for r in results("fitted") if r["endpoint"] == NG)


def test_invalid_cases():
    with pytest.raises(ValueError):
        Case(bridge=2, fatigue=3)
    with pytest.raises(ValueError):
        Case(bridge=1, relief=1.1)
    with pytest.raises(ValueError):
        simulate(REF, [7, 6])


def test_files():
    for path in Path("figures").glob("*.png"):
        assert path.stat().st_size > 50000
    for md in Path(".").glob("*.md"):
        for link in re.findall(r"\]\(([^):]+)\)", md.read_text()):
            target = link.split("#")[0]
            assert Path(target).exists(), (md, link)


def test_first_spell_and_permanent_hit_limit():
    row = next(r for r in results("first_spell") if r["recovery_half_h"] == "1" and r["day"] == "1")
    assert 10 ** float(row["log10_first_spell_survival_upper"]) < 2**-24
    # Even at constant R/N, the number of remaining contacts slowly declines.
    for spell in results("first_spell"):
        p = float(spell["entry_risk"])
        expected = REF[0].j * YEAR * (1 - REF[0].r0 * p)
        assert p * float(spell["untreated_entries_per_survivor_year"]) == pytest.approx(
            expected, rel=1e-8
        )
    assert float(row["b2_single_hit_population_limit"]) * activity_target()[
        "conditional_target"
    ] == pytest.approx(0.06)


def test_queue_duration_can_mimic_some_reversal():
    rows = [
        r
        for r in results("discriminator")
        if r["bridge"] == "2"
        and r["after"] == "90"
        and r["wash"] == "0.5"
        and r["structural_scale_bias"] == "0"
        and r["assumed_residual_se_pp"] == "0.25"
    ]
    assert len(rows) == 4
    assert max(float(r["residual_pp"]) for r in rows) == pytest.approx(0.16335, abs=0.0001)
