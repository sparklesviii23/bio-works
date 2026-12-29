"""[INFERRED PHYSICAL BOUND] Coverage, cohort separation and algebra checks for the adult analyses."""

from pathlib import Path
import importlib.util
import numpy as np
import pandas as pd
from scipy import stats

spec = importlib.util.spec_from_file_location(
    "adult_tissue_solver", Path(__file__).with_name("run.py")
)
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)


def result(name):
    return pd.read_csv(mod.OUT / (name + ".csv"))


def test_sealed_plan_and_sources():
    mod.check()
    listed = {s.split(maxsplit=1)[1] for s in (mod.ROOT / "input.sha256").read_text().splitlines()}
    assert listed == {"data/" + s.name for s in mod.DATA.iterdir() if not s.name.startswith(".")}
    for name in ["gtex_sources", "pfc_sources", "rosmap_sources", "source_ledger"]:
        t = pd.read_csv(mod.DATA / (name + ".csv"))
        assert t.sha256.str.fullmatch("[a-f0-9]{64}").all()
        assert (t.bytes > 0).all()


def test_disjoint_people_and_protocols():
    n = mod.read("neurons")
    assert n.donor.nunique() == 84 and n.nuclei.sum() == 4531876
    d = result("split")
    assert d.region.nunique() == 10
    assert not d.duplicated(["donor", "region"]).any()
    assert d.groupby("region").method.nunique().max() == 1
    k = d.join(mod.meta(), on="donor")
    for reg, a in k.groupby("region"):
        early = a[a.role == "reference"]
        other = a[a.role == "slope"]
        assert len(early) == max(8, len(a) // 4)
        assert early.CPS_Global.max() <= other.CPS_Global.min()


def test_frozen_30_test_family_and_sparse_region():
    t = result("regions").query("family=='primary'")
    assert len(t) == 30
    assert t.loc[t.region == "HIP", "p"].isna().all()
    np.testing.assert_allclose(t.q, stats.false_discovery_control(t.p.fillna(1)), rtol=1e-8)
    assert t.query("q<.05")[["region", "feature"]].values.tolist() == [["ITG", "ANO3"]]
    assert (t.query("feature=='ITPR1'").r.dropna() < 0).sum() == 9
    checks = result("region_checks")
    assert checks.query("coverage=='relaxed' and region=='HIP'").r.notna().all()
    assert checks.query("coverage=='primary'").q_donor.min() > 0.05


def test_within_class_ranking():
    v = result("subtypes")
    d = result("regions")
    for reg, t in v.groupby("region"):

        def ranks(f):
            r = t.groupby("pool")[f].rank(pct=True)
            return r - r.groupby(t.pool).transform("mean")

        for feature in mod.TARGET:
            r = ranks(feature).corr(-ranks("relative_slope"))
            stored = d[(d.region == reg) & (d.feature == feature)].r.item()
            assert np.isclose(r, stored)


def test_separate_rosmap_orientations():
    d = mod.read("mathys8").set_index(["population", "gene"])
    t = result("rosmap").set_index(["pool", "feature"])
    assert d.loc[("Exc", "RELN"), "effect"] < 0 < d.loc[("Inh", "RELN"), "effect"]
    assert t.loc[("Exc", "ANO3"), "oriented"] > 0 > t.loc[("Exc", "ITPR1"), "oriented"]
    assert np.isnan(t.loc[("Inh", "ANO3"), "p"])
    assert t.loc[("Exc", "conjunction"), "p"] == 1
    assert t.loc[("Inh", "conjunction"), "q"] == 1


def test_independent_pfc_subtype_split():
    d = mod.read("pfc")
    assert d.donor.nunique() == 427 and d.nuclei.sum() == 2327742
    assert (d.groupby("donor").AD.nunique() == 1).all()
    assert (d[["ANO3", "ITPR1", "ANO6"]].sum(axis=1) <= d.umi).all()
    t = result("pfc")
    assert (t.reference + t.n_nonAD + t.n_AD == 405).all()
    j = result("pfc_resplits").query("split==0").merge(t, on=["pool", "feature"])
    assert len(j) == 12
    np.testing.assert_allclose(j.r_x, j.r_y)
    assert t.q.min() > 0.05


def test_glial_pairing_and_genotype():
    u = result("resilience")
    assert len(u) == 32 and u.q.min() > 0.05
    ast = u[(u.pool == "Astrocyte") & (u.feature == "C3")].iloc[0]
    mic = u[(u.pool == "Micro-PVM") & (u.feature == "C3")].iloc[0]
    z = result("paired").query("feature=='delta' and model=='base'").iloc[0]
    assert np.isclose(z.ratio, mic.ratio / ast.ratio)
    assert z.lower < 1 < z.upper
    assert ast.n_e4_preserved / ast.n_preserved == mic.n_e4_dementia / mic.n_dementia == 0.4
    np.testing.assert_allclose(u.q, mod.bh(u.p))


def test_probe_mapping_and_donor_aggregation():
    t = mod.read("gse118553")
    assert len(t) == 401 and t.donor.nunique() == 112
    assert t.duplicated(["donor", "region"]).sum() == 49
    assert set(mod.read("geo_probes").query("gene=='ANO3'").symbol) == {"TMEM16C", "ANO3"}
    b = result("bulk").query("family=='depletion'")
    assert len(b) == 12 and b.q.min() > 0.05
    assert len(result("gtex_tpm")) == 13


def test_hc3_against_leave_one_out_residuals():
    rng = np.random.default_rng(42)
    d = pd.DataFrame(rng.normal(size=(25, 3)), columns=["target", "x", "z"])
    col = mod.fit(d, "target", "x", ["z"])
    X = np.column_stack([np.ones(len(d)), d.x, d.z])
    y = d.target.to_numpy()
    errors = []
    for j in range(len(d)):
        keep = np.arange(len(d)) != j
        b = np.linalg.lstsq(X[keep], y[keep], rcond=None)[0]
        errors.append(y[j] - X[j] @ b)
    q = np.linalg.solve(X.T @ X, X.T)
    se = np.sqrt(((q[1] * errors) ** 2).sum())
    assert np.isclose(col["hi"] - col["beta"], se * stats.t.ppf(0.975, 22))
