"""Guards on IDs, exclusions, interrupted histories and competing explanations."""

import math

import numpy as np
import pandas as pd
import pytest

import spines as s


@pytest.fixture(scope="module")
def result(tmp_path_factory):
    old = s.OUT
    try:
        s.OUT = tmp_path_factory.mktemp("fresh")
        s.main()
        yield lambda name: pd.read_csv(s.OUT / (name + ".csv"))
    finally:
        s.OUT = old


def test_units_and_crosswalk(result):
    t = result("trajectories")
    assert t.groupby("cohort").size().to_dict() == {
        "F3": 1513,
        "F6_TBOA": 1740,
        "F6_vehicle": 1218,
        "S5_WT": 136,
    }
    assert t.groupby("cohort").size().sum() == 4607
    assert not t.duplicated(["cohort"] + s.KEY).any()
    assert t[t.cohort == "F3"].Animal_ID.nunique() == 18
    check = result("structural_check")
    assert (check.Removed_delta == 0).all()
    assert check[check.cohort == "F3"].Survived_delta.abs().sum() == 0
    assert check.loc[check.Survived_delta != 0, "Slice_ID"].tolist() == ["S2509180512"]


def test_rare_and_missing(result):
    t = result("trajectories")
    assert not t.loc[t.POST_Hz_AVG.isna() | t.PRE_Hz_AVG.eq(0), "eligible"].any()
    assert t.POST_Hz_AVG.isna().sum() == 7
    g = t[(t.cohort == "F3") & (t.Abeta == "+") & t.eligible]
    assert len(g) == 793 and g.zero.sum() == 3
    assert g.loc[g.zero, "Survived_day2"].value_counts().to_dict() == {"Y": 2, "N": 1}
    assert g.loc[g.zero, "POST2_n"].isna().all()
    assert not g.return_day.any()
    c = t[(t.cohort == "F3") & (t.Abeta == "-") & t.zero]
    assert c.Survived_day2.isna().sum() == 3 and c.return_day.sum() == 3


def test_within_session_checks(result):
    q = result("quiet_cases")
    a = q[(q.cohort == "F3") & (q.Abeta == "+") & q.first_zero]
    assert len(a) == 14 and a.Animal_ID.nunique() == 8
    b = a[a.POST2_n.notna()]
    assert len(b) == 11 and b.Animal_ID.nunique() == 6 and b.return_repeat.all()
    assert (b.Survived_day2 == "N").sum() == 5 and (b.link == "conflict").sum() == 4
    x = result("repeat_controls")
    x = x[x.earlier == "PRE_n"]
    assert x.first_positive_with_second.sum() == 387
    assert x.second_zero.sum() == x.zero_then_positive_post1.sum() == 4


def test_identity_conflicts(result):
    z = result("s7_audit")
    assert z.link.value_counts().to_dict() == {
        "no_F3_key": 8,
        "conflict": 143,
        "no_fate": 5,
        "retained_key": 519,
    }
    assert sum(z.date_match) == 590
    assert sum((z.link == "conflict") & z.date_match) == 133
    assert z.loc[z.link == "conflict", "24h_Hz"].gt(0).all()
    assert (
        not result("trajectories").query('return_day and link!="retained_key"').shape[0]
    )


def test_no_denominator_substitution(result):
    q = result("counts")
    assert (q.spines == q.retained + q.absent + q.unscored).all()
    for cohort, n, lost in [("F3", 55, 17), ("F6_vehicle", 26, 7)]:
        row = q[
            (q.cohort == cohort) & (q.Abeta == "+") & (q.subset == "at_most_half")
        ].iloc[0]
        assert row.spines == n and row.absent == lost
    assert (
        q[(q.cohort == "F6_vehicle") & (q.Abeta == "+") & (q.subset == "zero")]
        .absent_known.isna()
        .all()
    )


def test_animal_not_spine(result):
    r = result("paired").set_index(["cohort", "Abeta", "comparison"])
    x = r.loc[("F3", "+", "half")]
    assert x.mice == 13 and x.diff_pp == pytest.approx(-3.853216)
    y = r.loc[("F5_PS", "+", "PS_change_high_minus_low")]
    assert y.mice == 12 and y.positive == 11 and y.loo_min > 14
    assert s.paired_stats([0.3, 0.3, 0.3, 0.3])["p_flip"] == 0.125
    for cohort in ["F3", "F6_vehicle"]:
        g = result("adjusted")
        u = g[(g.cohort == cohort) & (g.Abeta == "+") & (g["var"] == "half")].iloc[0]
        assert u.lo < 0 < u.hi


def test_regression_matches_direct_indicators(result):
    x = result("trajectories")
    x = x[(x.cohort == "F3") & (x.Abeta == "+") & x.eligible]
    a = x.PRE_Hz_AVG
    indicators = pd.get_dummies(x.Slice_ID).to_numpy()
    design = np.column_stack(
        [x.half, a, a**2, x.Astrocyte_contact == "Y", indicators]
    ).astype(float)
    beta = np.linalg.lstsq(design, x.Survived_day2.eq("N").to_numpy(float), rcond=None)[
        0
    ]
    g = result("adjusted")
    u = g[(g.cohort == "F3") & (g.Abeta == "+") & (g["var"] == "half")].iloc[0]
    assert u.diff_pp == pytest.approx(100 * beta[0])


def test_independent_flux(result):
    df = result("rate_rebuilt")
    q = df.query(
        "fraction_attributed==.65 and occupancy==.01 and recovery_half_h==1"
    ).p_per_entry.item()
    published = pd.read_csv(s.HERE.parent / "results/first_spell.csv")
    old = published.query("recovery_half_h==1 and day==1").entry_risk.item()
    assert 1 / q == pytest.approx(3022.52033)
    assert old == pytest.approx(q, rel=1e-8)
    n = (
        result("rare_event_design")
        .query("chance_any_loss>=.95")
        .independent_complete_entries.min()
    )
    assert n == 9046 and (1 - 1 / 3020) ** (n - 1) > 0.05 >= (1 - 1 / 3020) ** n


def test_causal_witness(result):
    d = result("same_observations")
    assert np.allclose(
        d.true_failure * d.prob_cleared_given_failure, d.mean_disappearance
    )
    assert np.allclose(d.still_working + d.visible_but_failed + d.mean_disappearance, 1)
    g = d[d.arm == "PLX"]
    assert g.still_working.nunique() == 2 and g.mean_disappearance.nunique() == 1
    assert math.isclose(g.visible_but_failed.max(), 0.06330285424, abs_tol=1e-10)
