"""Reproducibility checks for the baseline audit."""

import numpy as np
from scipy.special import expit

import baseline as b


def test_rebuild_13_from_detailed_counts_and_resolve_total():
    for row in b.read("mri"):
        assert sum(int(row[f"n{i}"]) for i in range(3)) <= int(row["n_all"])
        assert sum(int(row[f"first{i}"]) for i in range(3)) <= int(row["first_all"])
    assert sorted(b.recode(), key=str) == sorted(b.cells(), key=str)
    assert len(b.cells()) == 13
    assert sum(d["n"] for d in b.cells()) == 2031
    assert sum(d["first"] for d in b.cells()) == 444
    assert b.recode("APOE") == [
        {"mri": "any", "copies": c, "n": n, "first": k, "label": b.OBS}
        for c, n, k in [("0", 682, 86), ("1", 1057, 239), ("2", 282, 117), ("unknown", 10, 2)]
    ]


def test_expectation_clock_and_endpoints():
    assert abs(b.expected() - 81.06065969918792) < 1e-10
    assert abs(b.expected(0.5407458289210128) - 259) < 1e-10
    assert abs(b.expected(1.0) - 444) < 1e-10
    assert b.expected(rows=b.recode("APOE_mCH_SS")) >= b.expected(rows=b.recode("APOE_mCH"))
    assert b.expected(rows=b.recode("unpooled")) >= b.expected()


def test_bounds_cover_nonbinary_draws():
    rng = np.random.default_rng(413)
    for K in (1.01, 1.73, 3.8, 20.0, 45.0):
        x = rng.random(7) * np.log(K)
        for a in (3 / 19, 0.45):
            lo, hi = b.odds_cap(K, a)
            total = 0.0
            for d in b.cells():
                p = d["first"] / d["n"]
                w = rng.dirichlet(np.ones(7))
                c = b.brentq(lambda m, x=x, w=w, p=p: expit(x + m) @ w - p, -50, 50)
                total += d["n"] * (b.g(expit(x + c), a) @ w)
            assert b.expected(a) <= total <= lo <= hi
            assert hi - lo < 0.1


def test_extreme_refinement_threshold():
    result = b.threshold()
    assert result["lower_K_maximum_bracket"][1] < 259
    assert result["upper_K_maximum_bracket"][0] > 259
    assert 0.5277 < result["point"]["minimum_effective_share_bracket"][0] < 0.5278
    for name in ("point", "wide"):
        lo, hi = result[name]["minimum_effective_share_bracket"]
        assert 0 < hi - lo < 0.00002


def test_marginal_medication_and_genotype_totals():
    assert abs(b.antithrombotic()["flag_plus_APOE"] - 79.73497116859423) < 1e-10
    assert b.antithrombotic()["flag_plus_13_conditional_independence"] > b.expected()
    for col in ("ever", "never"):
        n = sum(int(d[col + "_n"]) for d in b.read("antithrombotic"))
        cases = sum(int(d[col + "_first"]) for d in b.read("antithrombotic"))
        assert (n, cases) == ((883, 174) if col == "ever" else (1148, 270))


def test_fda_readback():
    fda, timing = b.fda_check()
    assert fda["controlled"] == [137, 207, 236]
    assert fda["controlled_homo"] == [41, 60, 69]
    assert fda["aaci"] == [116, 179, 201]
    assert fda["aaci_homo"] == [34, 51, 58]
    assert timing["conditional_table"] == [[41, 28], [96, 71]]
    assert 0.88 < timing["fisher_two_sided"] < 0.89


def test_moment_inequality_and_mass_witness():
    joint = b.fda_moments([137, 207, 236])
    assert abs(joint[0]["required_after6"] - 69.14937117245665) < 1e-9
    assert abs(joint[1]["required_after6"] - 11.263270458608389) < 1e-9
    w = joint[1]["witness"]
    assert np.isclose(sum(w["weights"]), 1.0)
    assert np.allclose(w["cumulative"], [137, 207, 236])
    rng = np.random.default_rng(59)
    for c, v in [(2, 19 / 3), (3, 35 / 3)]:
        for i in range(500):
            x = rng.random(7)
            mix = rng.dirichlet(np.ones(7))
            F = lambda t, mix=mix, x=x: 1 - mix @ (x**t)
            assert b.geometric_limit(F(1), F(c) - F(1), c, v) <= F(v) - F(c) + 1e-12
