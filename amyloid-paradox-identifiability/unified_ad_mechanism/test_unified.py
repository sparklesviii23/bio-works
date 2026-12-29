"""Numerical, falsification and browser regression tests for the five linked modules."""

import numpy as np
import pandas as pd
import pytest
from dataclasses import replace
from common import ROOT, OUT, data, V
from mechanism import Case, spine, solve, binding, growth, compare, recover
from diagnostic import auc, draw


def t(name):
    return pd.read_csv(OUT / (name + ".csv"))


def test_inputs():
    from verify_inputs import verify

    verify()
    assert data("anchors").id.is_unique
    assert data("volume").drug.nunique() == 6
    assert V["control"] == pytest.approx(0.205)


def test_mass_and_nonnegative():
    a = t("circuit")
    states = a[["healthy", "quiet", "noisy", "removed"]]
    np.testing.assert_allclose(states.sum(axis=1), 1)
    assert states.min().min() >= 0 and a.groupby("arm").removed.diff().dropna().min() >= 0
    z = t("pulses")
    assert z.open.between(0, 1).all() and z.store.between(0, 1).all() and z.ps.between(0, 0.5).all()


def test_discretization():
    x, y = spine(Case(), step=1)[0], spine(Case(), step=2)[0]
    for k in x:
        assert x[k] == pytest.approx(y[k], rel=0.011)


def test_acute_controls():
    assert solve(Case(stress=0))["healthy"] == 1
    assert solve(Case(ano=0, route="null")) == solve(Case())
    assert solve(Case(ip=0))["ca"] == solve(Case(ip=0, psen="N141I"))["ca"]
    z = t("switch_twins")
    assert abs(z.ps.diff().iat[1]) < 1e-8 and abs(z.ca.diff().iat[1]) > 0.10
    assert solve(Case(psen="M146L"))["ps"] > solve(Case())["ps"]


def test_occupancies():
    c = t("competition")
    np.testing.assert_allclose(c.ps_occ + c.apo_occ + c.ab_occ + c["empty"] - c.dual, 1, rtol=1e-8)
    assert c.loc[c.overlap == 1, "dual"].eq(0).all()
    z = c[(c.r47 == 0) & (c.overlap == 0)]
    assert z.ps_occ.std() < 1e-9
    for o in [0, 0.5, 1]:
        a = Case(overlap=o)
        assert binding(a, 0)["ps_occ"] == 0
        assert binding(replace(a, ambient=0, oligomer=0), 0.10)["ps_occ"] == pytest.approx(
            2.4 / 3.4
        )
    assert (
        t("sequence_check").effective_retention.max()
        / t("sequence_check").effective_retention.min()
        > 20
    )


def test_brake_and_counterexamples():
    a = solve(Case())
    z = solve(Case(gate=0))
    assert z["excess"] > a["excess"] and z["loss_x"] < a["loss_x"]
    assert solve(Case(apo="Ch", coupling="null")) == a
    assert (
        solve(Case(apo="Ch", assay="SPR"))["r0"]
        < a["r0"]
        < solve(Case(apo="Ch", assay="BLI"))["r0"]
    )
    d = t("sweep")
    assert len(d) == 512 and d.interaction.min() < 0 < d.interaction.max()
    np.testing.assert_allclose(
        d.interaction, d.combo - d.clear - d.braking + d.clear * d.braking, atol=2e-9
    )


def test_mouse_barcode():
    q = t("barcode_mouse").query("ps==1")
    assert (q.n.sum(), q.active.sum(), q.high.sum()) == (157, 97, 46)
    assert (q.n == q.active + q.silent).all()
    z = t("barcode_sensitivity").query("scenario=='indistinguishable'")
    assert np.abs(z.combined_auc - 0.5).max() < 0.035


def test_r0_graph_and_analytic():
    q = t("eigen")
    assert q.graph.nunique() == 4
    np.testing.assert_allclose(q.analytic, q.spectral, atol=2e-9)
    np.testing.assert_allclose(q.linear, q.rate, atol=2e-9)
    assert ((q.spectral > 1) == (q.rate > 0)).all()
    p = Case()
    z = growth(p, {"mean_excess": 0})
    for change in (-0.001, 0, 0.001):
        r = (0.55 * (1 + change) - p.template) * (z["clear"] + z["entry"]) / (22 * z["entry"])
        k = growth(replace(p, release=r), {"mean_excess": 0})
        assert k["r0"] == pytest.approx(1 + change)
        if change:
            assert k["growth"] * change > 0
        else:
            assert abs(k["growth"]) < 1e-10
    assert solve(p)["unforced"] < 1 < solve(p)["r0"]


def test_withdrawal():
    z = t("withdrawal").query("graph=='structural' and year==30")
    a, b = [z[z.source == v].set_index("r0") for v in [0, 0.0001]]
    assert a.total[0.75] < 0.01 < a.total[1.25] and b.total[0.75] > a.total[0.75]
    assert solve(Case(uptake=0))["r0"] == pytest.approx(0.17 / 0.55)


def test_memory_denominators():
    assert recover(Case(archive=0)) == pytest.approx(7 / 300)
    assert recover(Case(archive=1)) == pytest.approx(292 / 300)
    assert (
        data("memory")
        .query("species=='human' and lesion=='random' and loss==.75 and method=='copy_sham'")
        .restored.item()
        == 0
    )


def test_volume_accounting_and_registry():
    z = t("volume_twins")
    np.testing.assert_allclose(z.observed, z.fluid + z.glia_plaque + z.synaptic + z.other_neural)
    assert t("registry").query("study=='NCT04437511'").contrast.item() == pytest.approx(6.67)
    assert compare(Case(neural=0))["cdr"] == compare(Case(neural=1))["cdr"]


def test_clinical_shams():
    assert compare(Case())["slow"] == pytest.approx(0)
    assert compare(Case(clearance=0.4))["cdr"][-1] == pytest.approx(1.663 - 0.451)
    z = t("time_test")
    assert (z.coupled.between(z.lo, z.hi) & z.delayed.between(z.lo, z.hi)).all()
    a = t("stratification").query("sensitivity==.5 and specificity==.5")
    np.testing.assert_allclose(a.marginal, a.selected_effect, atol=1e-10)
    q = t("subgroup").query("study=='HOPE4MCI'").iloc[0]
    assert q.lo < 0 < q.hi
    assert t("hope_transfer").query("brake==0").inside.all()


def test_rank_limits():
    z = t("rank")
    assert len(z) == 31 + 15
    assert not z.query("task=='B'").identified.any()
    assert z.query("task=='A' and identified").size > 0
    assert z.query("task=='A' and identified")["size"].min() == 2
    assert t("noise").query("marker=='nfl'").paired_sd.item() == pytest.approx(
        np.sqrt(2 * (6.32**2 + 7.39**2))
    )


def test_roc_ties_and_seeds():
    y = np.array([0, 0, 1, 1])
    assert auc(y, y) == 1 and auc(y, 1 - y) == 0 and auc(y, np.ones(4)) == 0.5
    x = draw("A", "reference", 200, 6310)[1]["sv"]
    assert not np.array_equal(x, draw("A", "reference", 200, 6311)[1]["sv"])
    assert np.array_equal(x, draw("A", "reference", 200, 6310)[1]["sv"])


def test_roc_transfer():
    z = t("roc")
    assert len(z) == 46 * 7 and z.groupby(["task", "panel"]).cut.nunique().max() == 1
    assert (z.query("scenario in ['twins','shuffled']").auc - 0.5).abs().max() < 0.03
    assert z.query("scenario=='reference'").fpr.between(0.07, 0.13).all()
    assert z.query("scenario=='occupancy' and panel=='PET'").fpr.min() > 0.23
    assert z.query("scenario=='reverse' and panel=='dMRI+PET+NfL'").auc.item() < 0.5


def test_local_bundle():
    html = (ROOT / "lab.html").read_text()
    assert "http://" not in html and "https://" not in html
    assert "___DATA___" not in html and "___SOLVER___" not in html
    assert (ROOT / "solver.js").read_text() in html
    for ext in ["png", "pdf"]:
        assert len(list((ROOT / "figures").glob("*." + ext))) == 5


def test_actual_browser():
    from browser_check import check

    check()
