"""[INFERRED PHYSICAL BOUND] Validate input fingerprints, gates, labels and donor-level inference."""

from functools import lru_cache

import numpy as np
from pytest import approx, mark
from scipy.stats import hypergeom

from analyze import GROUPS, MIN_N, RULES, groups, load, read
from depth import hit
from markers import DATA, FIGURES, GENES, INFER, OBS, PANELS, RESULTS, TARGETS


@lru_cache(maxsize=1)
def inputs():
    return load()


def test_atlas_sample_metadata():
    x, s, l, rows = inputs()
    assert x.shape == (319449, 162) and len(rows) == 25
    assert len(set(GENES)) == 162 and len(TARGETS) == 14
    assert int(l[:, 0].sum()) == 405049026
    assert all(len(r["sha256"]) == 64 for r in rows)
    assert np.min(x) >= 0 and (x.sum(1) <= l[:, 0]).all()
    assert [r["region"] for r in rows] == ["HPC"] * 17 + ["SFC"] * 8
    assert sum(r["status"] == "AD" for r in rows[:17]) == 9
    assert sum(r["status"] == "AD" for r in rows[17:]) == 4
    assert list(np.bincount(s)) == [int(r["n_barcodes"]) for r in rows]
    assert list(np.bincount(s, weights=l[:, 0])) == [int(r["all_umi"]) for r in rows]


@mark.parametrize("rule", RULES)
def test_atlas_gates(rule):
    x, s, l, rows = inputs()
    qc, a = groups(x, l, rule)
    assert set(TARGETS).isdisjoint(set(g for v in PANELS.values() for g in v))
    assert np.all(~a["arteriole_like_EC"] | a["arterial_EC"])
    union = sum(m.astype(int) for k, m in a.items() if k != "arteriole_like_EC")
    assert union.max() == 1
    assert not union[~qc].any()
    if rule == "reference":
        assert qc.sum() == 314176 and union.sum() == 76219
    quality = [r for r in read(RESULTS / "quality.csv") if r["rule"] == rule]
    for g, m in a.items():
        assert list(np.bincount(s[m], minlength=len(rows))) == [int(r[g]) for r in quality]


def test_atlas_pseudobulk():
    x, s, l, rows = inputs()
    arr = read(RESULTS / "by_donor.csv")
    g = "PVM_like"
    r = next(i for i in arr if i["group"] == g and i["gene"] == "FCGR2A")
    index = next(i for i, k in enumerate(rows) if k["sample"] == r["sample"])
    mask = groups(x, l, "reference")[1][g] & (s == index)
    assert mask.sum() >= MIN_N
    target = x[mask, GENES.index("FCGR2A")]
    assert float(r["pct_detected"]) == approx(100 * np.mean(target > 0))
    assert float(r["cpm"]) == approx(1e6 * target.sum() / l[mask, 0].sum())
    for y in read(RESULTS / "expression.csv"):
        keep = [i for i in arr if all(i[f] == y[f] for f in ("region", "gene", "group"))]
        assert len(keep) == len(set(i["sample"] for i in keep)) == int(y["n_donors"])
        assert float(y["mean_pct_detected"]) == approx(
            np.mean([float(i["pct_detected"]) for i in keep])
        )
        assert float(y["mean_cpm"]) == approx(np.mean([float(i["cpm"]) for i in keep]))


def test_atlas_reference():
    z = read(RESULTS / "paired.csv")

    def find(k, comp):
        return next(
            r
            for r in z
            if r["gene"] == k
            and r["comparator"] == comp
            and r["rule"] == "reference"
            and r["region"] == "HPC"
            and r["metric"] == "pct_detected"
        )

    r = find("TFRC", "arterial_EC")
    assert (int(r["n_pairs"]), int(r["n_greater"])) == (17, 16)
    assert float(r["diff"]) == approx(17.76873, abs=0.00001)
    assert float(find("any_FCGR", "arterial_EC")["mean_a"]) == approx(24.42, abs=0.01)
    assert float(find("any_C1Q", "microglia_like")["mean_b"]) == approx(28.35, abs=0.01)


def test_atlas_independent_reference():
    ref = read(DATA / "walchli.csv")
    d = {r["group"]: float(r["pct_in"]) for r in ref if r["gene"] == "TFRC"}
    assert d == approx({"Arteriole": 63.96126, "Capillary": 55.74719}, abs=0.00001)


def test_atlas_depth():
    total = np.array([200, 200, 201, 420, 1200, 30000, 800])
    k = np.array([0, 5, 1, 1, 3, 7, 160])
    assert np.allclose(hit(total, k), 1 - hypergeom.pmf(0, total, k, 200), atol=1e-8)
    d = read(RESULTS / "depth.csv")[0]
    assert float(d["diff"]) == approx(5.33313, abs=0.00001)


def test_atlas_source_tags():
    for path in [*DATA.glob("*.csv"), *RESULTS.glob("*.csv")]:
        assert set(r["label"] for r in read(path)) in ({OBS}, {INFER})
    assert len(read(RESULTS / "expression.csv")) == len(GROUPS) * len(TARGETS) * 2
    for fmt in ["png", "pdf"]:
        assert (FIGURES / ("atlas." + fmt)).stat().st_size > 10000
