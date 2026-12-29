"""[INFERRED PHYSICAL BOUND] Atlas workflow validation."""

import importlib.util
import sys
from pathlib import Path

import numpy as np
import pandas as pd
from scipy import stats

root = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("hub_atlas_module", root / "run.py")
atlas = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = atlas
sys.path.insert(0, str(root))
try:
    spec.loader.exec_module(atlas)
finally:
    sys.path.pop(0)


def result(name):
    return pd.read_csv(root / "results" / (name + ".csv"))


def test_sealed_plan_and_inputs():
    atlas.check()
    listed = {s.split(maxsplit=1)[1] for s in (root / "input.sha256").read_text().splitlines()}
    assert listed == {"data/" + s.name for s in atlas.DATA.iterdir() if not s.name.startswith(".")}
    for f in atlas.DATA.glob("*_sources.csv"):
        s = pd.read_csv(f)
        assert s.sha256.str.fullmatch("[a-f0-9]{64}").all()
        assert (s.bytes > 0).all()


def test_full_coverage():
    f = atlas.read("sea")
    assert f.donor.nunique() == 84 and f.region.nunique() == 10
    assert f.parent.nunique() == 15 and f.nuclei.sum() == 3722526
    assert len(atlas.GENES) == 23
    assert (f[atlas.GENES].sum(axis=1) <= f.UMI).all()
    assert not f.duplicated(["donor", "region", "method", "type"]).any()
    assert atlas.read("neurons").nuclei.sum() == 4531876
    u = atlas.read("pfc")
    assert u.donor.nunique() == 427 and u.nuclei.sum() == 2327742
    assert (u[atlas.GENES].sum(axis=1) <= u.umi).all()
    assert set(atlas.GENES) <= set(result("gtex_tpm").columns)


def test_disjoint_people():
    d = result("members")
    assert d.region.nunique() == 11 and not d.duplicated(["region", "donor"]).any()
    for r, s in d[d.study == "SEA-AD"].join(atlas.meta(), on="donor").groupby("region"):
        lo = s[s.role == "reference"]
        hi = s[s.role == "slope"]
        assert len(lo) == max(8, len(s) // 4)
        assert lo.CPS_Global.max() <= hi.CPS_Global.min()
    p = atlas.rosmap()
    assert len(p.ref) == 90 and len(p.test) == 315
    assert p.donors.loc[p.ref].path.sum() == 0
    assert p.donors.loc[p.test].path.sum() == 224


def test_full_primary_family_and_hip_guard():
    z = result("primary")
    assert len(z) == 33 and set(z.contrast) == set(atlas.PRIMARY)
    assert z[z.p.isna()].region.tolist() == ["HIP", "HIP"]
    np.testing.assert_allclose(z.q, stats.false_discovery_control(z.p.fillna(1)), rtol=1e-8)
    assert z.q.min() > 0.05 and (z.contrast.eq("disease_KCNT1") & z.estimate.lt(0)).sum() == 9


def test_rank_algorithm_rederived_from_subtypes():
    t = result("subtypes")
    d = result("primary")
    for region, s in t[t.eligible & t.pool.eq("Exc")].groupby("region"):
        if region == "HIP":
            continue

        def ranks(g):
            raw = s.groupby("parent")[g].rank(pct=True)
            return raw - raw.groupby(s.parent).transform("mean")

        def val(q):
            return d[(d.region == region) & (d.contrast == q)].estimate.item()

        assert np.isclose(ranks("KCNT1").corr(ranks("ANO3")), val("ANO3_KCNT1"))
        assert np.isclose(-ranks("KCNT1").corr(ranks("slope")), val("decline_KCNT1"))


def test_prior_comparison_and_exact_small_null():
    d = result("prior_scope")
    c = d[(d.axis == "decline") & d.region.eq("ITG") & d.feature.eq("ANO3")]
    assert np.isclose(c[c.scope == "prior"].r.item(), 0.6102502018)
    assert np.isclose(c[c.scope == "L23-IT"].r.item(), 0.4666666667)
    a = np.arange(5.0)
    _, p = atlas.score_pair(a, a, np.random.default_rng(42))
    assert np.isclose(p, 2 / 120)


def test_codetection_table_reconstructed_from_independence():
    v = atlas.read("codetection0")
    h = atlas.read("codetection8")
    np.testing.assert_allclose(v.null, v.A * v.B / v.N, rtol=1e-8)
    for t in (v, h):
        assert (t.both <= t[["A", "B"]].min(axis=1)).all()
        assert (t.N >= t.A + t.B - t.both).all()
    np.testing.assert_array_equal(v[["N", "A", "B", "both"]], h[["N", "A", "B", "both"]])
    raw = (
        result("codetection")
        .query("pool=='Exc' and partner=='KCNT1' and subset=='all'")
        .set_index("depth_bins")
    )
    assert raw.loc[8, "both"] == 501403 == raw.loc[0, "both"]
    assert raw.loc[0, "beta"] > 2 and abs(raw.loc[8, "beta"]) < 0.03
    sensitivity = result("depth_checks").query("partner=='KCNT1' and scale>0")
    assert sensitivity.beta.abs().max() < 0.03


def test_pooled_cluster_and_staging():
    d = result("pooled").query("model=='base' and pool=='Exc'").set_index("feature")
    assert d.n.eq(84).all() and d.rows.eq(527).all()
    assert np.isclose(
        d.loc["KCNT1", "ratio"] / d.loc["ANO3", "ratio"], d.loc["ratio_KCNT1_ANO3", "ratio"]
    )
    v = result("resilience")
    assert (v.n_no + v.n_dem == v.n).all()
    assert v.query("model=='pathology' and feature=='KCNT1'").n.eq(24).all()


def test_batch_robustness_and_assay_missingness():
    d = result("pfc_quality").query("feature=='KCNT1' and group=='Exc'").set_index("model")
    assert d.loc["base", "r"] > d.loc["quality", "r"] > 0.3
    h = result("rosmap_table8").query("population=='Exc' and gene=='KCNT1'").iloc[0]
    assert not h.available and np.isnan(h.p)
    assert len(result("gtex_tpm")) == 13


def test_labels():
    for path in (root / "results").glob("*.csv"):
        assert set(pd.read_csv(path).evidence) <= {atlas.B, atlas.E}, path
