"""Audit study boundaries, direct source checks and sensitivity controls."""

import numpy as np
import pandas as pd
import pytest

import analyze_ps as ps


@pytest.fixture(scope="module")
def table(tmp_path_factory):
    old = ps.OUT
    try:
        ps.OUT = tmp_path_factory.mktemp("new")
        ps.main()
        yield lambda name: pd.read_csv(ps.OUT / (name + ".csv"))
    finally:
        ps.OUT = old


def test_masked_effects_direct_cells(table):
    e = table("mask_effects").set_index(["arm", "outcome"])
    v = e.loc[("WT", "mEPSC_Hz")]
    assert v.n_bare == 18 and v.n_masked == 15
    assert v.masked == pytest.approx(2.86)
    assert v["diff"] == pytest.approx(1.28444444)
    assert v.loo_min > 1 and e.loc[("KO", "mEPSC_Hz"), "diff"] == pytest.approx(0.007)
    assert e.loc[("WT", "spines_per_um"), "relative_percent"] == pytest.approx(29.29468)
    sources = table("mask_cells")
    assert set(sources.cell.str[0]) == set("BCPQJKYZ")
    ref = pd.read_csv(ps.BASE / "development/comparisons.csv")
    for (arm, k), row in e.iterrows():
        a = "WT" if arm == "WT" else "Trem2_KO"
        t = "total_per_um" if k == "spines_per_um" else k
        assert row["diff"] == pytest.approx(
            ref[(ref.arm == a) & (ref.metric == t)].masked_minus_unmasked.item(),
            abs=1e-7,
        )


def test_same_mean_constructions(table):
    v = table("same_means")
    assert np.allclose(v.frequency_ratio, v.predicted_frequency_ratio)
    assert v.extra_rate_relative.min() == 0 and v.extra_rate_relative.max() > 2.7
    assert np.allclose(
        v.predicted_frequency_ratio,
        v.original_rate_relative + (v.density_ratio - 1) * v.extra_rate_relative,
    )


def test_ps_selection_and_nonlinkage(table):
    x = table("ps_sites")
    assert len(x) == 1831 and x.high.sum() == 910
    assert not x.duplicated(["Animal_ID", "Slice_ID", "ROI"]).any()
    assert x.loc[x.high, "Survived_at_24h"].eq("Y").sum() == 543
    f = pd.read_csv(ps.BASE.parent / "results/trajectories.csv")
    assert set(x.Slice_ID).isdisjoint(f.Slice_ID)
    v = table("ps_survival")
    assert (v.possible_functional_and_retained_lower == 0).all()
    assert np.allclose(v.retention, v.possible_functional_and_retained_upper)
    assert np.allclose(v.retained / v.n, v.retention)


def test_cutoffs_and_mouse_selection(table):
    x = table("ps_matched").set_index("quantile")
    assert x.loc[0.90, "paired_mice"] == x.loc[0.90, "negative"] == 11
    assert (x.omit_max < 0).all()
    z = table("ps_reclassify")
    assert len(z) == 14 and z.within_mouse_gap_pp.max() < -14
    assert z.high_frac.min() > 0.54 and z.high_frac.max() < 0.63


def test_direct_tagged_calcium(table):
    p = table("ps_activity").groupby("arm")[["n", "nonzero"]].sum()
    assert tuple(p.loc["PS+"]) == (157, 97)
    assert tuple(p.loc["PS-"]) == (126, 60)
    c = table("rueda_cells")
    assert len(c[c.panel == "2G"]) == 2524
    assert (
        c[c.panel.isin(["2J", "2K"])].groupby(["panel", "arm", "block"]).size() == 16
    ).all()
    assert (table("row_order").down_steps == 0).sum() >= 4


def test_calcium_reanalysis(table):
    c = table("calcium_blocks")
    assert len(c) == 9 and c.w1_0.eq(0).all()
    panel = table("calcium_comparison").set_index("outcome")
    for name in [
        "high_pooled_cut48",
        "high_block_cut48",
        "w1_48",
        "median48",
        "field_median_2J",
    ]:
        assert panel.loc[name, ["block1", "block2", "block3"]].min() > 0
    q = table("high_activity_audit")
    y = q[q.hour == 48].set_index("arm")
    assert (
        y.loc["microglia", "high_count"] == 3
        and y.loc["microglia_AnnV", "high_count"] == 80
    )
    assert y.loc["microglia_AnnV", "source_pct"] == 32.4
    assert y.loc["microglia_AnnV", "gap_pp"] > 2


def test_distribution_metric_against_empirical_cdf(table):
    d = table("rueda_cells")
    for row in table("calcium_blocks").itertuples():
        x = d[(d.panel == "2G") & (d.block == row.block) & (d.arm == row.arm)]
        cdfs = []
        for h in [0, 48]:
            counts = np.bincount(x[x.hour == h].value.astype(int), minlength=65)
            cdfs.append(np.cumsum(counts) / counts.sum())
        assert np.abs(cdfs[1] - cdfs[0]).sum() == pytest.approx(row.w1_48)


def test_digitization_controls(table):
    d = table("wu_coordinates")
    assert len(d) == 104 and d.split.sum() == 2
    for level in [87, 122]:

        def means(x):
            return x.groupby(["panel", "arm"]).value.mean()

        assert (means(ps.dots(level)) - means(d)).abs().max() < 0.06
    z = table("wu_contrasts")
    effects = z[z.comparison == "genotype_x_Abeta"].set_index("panel")
    assert (
        effects.loc["E", "omit_one_min"] > 46 and effects.loc["J", "omit_one_min"] > 2.2
    )
    assert effects.loc["C", "omit_one_max"] < 0
    assert effects.loc["I", "omit_one_min"] < 0 < effects.loc["I", "omit_one_max"]
