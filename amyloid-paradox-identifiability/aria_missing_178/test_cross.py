"""[IN-SILICO SIMULATION] Data linkage and predictive separation checks."""

import numpy as np
from scipy.special import expit

import cross


def test_genotype_partition_and_no_overlap():
    data = cross.inputs()
    names, y, n = cross.genotype_data(data)
    assert len(set(names)) == len(names) == 5
    assert (y <= n).all()
    for idx, row in enumerate(r for r in data if r["n0"]):
        assert y[idx].sum() == int(row["events"])
        assert n[idx].sum() == int(row["n"])
        assert row["fc"] == "IgG1"
    assert sorted(r["events"] for r in data if r["antibody"] == "Donanemab") == ["205", "236"]


def test_shared_fit_score_and_sensitivity():
    rows = cross.inputs()
    _names, y, n = cross.genotype_data(rows)
    b, cov, dev = cross.shared_fit(y, n)
    residual = y - n * expit(b[:-1, None] + b[-1] * np.arange(3))
    assert np.abs(residual.sum(axis=1)).max() < 1e-6
    assert abs((residual * np.arange(3)).sum()) < 1e-6
    assert np.linalg.eigvalsh(cov).min() > 0 and dev > 0
    cells, estimates = cross.genotype_models(rows)
    assert sum(c["held_out"] for c in cells) == 10
    assert np.allclose([e["odds_ratio"] for e in estimates], [2.545844, 2.490823], atol=1e-6)
    assert all(e["carrier_mae"] < e["no_gradient_mae"] for e in estimates)


def test_no_carrier_leakage():
    names, y, n = cross.genotype_data(cross.inputs())
    for i in range(len(names)):
        masked = y.copy()
        masked[i, 1:] = 0
        for a, b in zip(cross.held_fit(y, n, i), cross.held_fit(masked, n, i)):
            np.testing.assert_array_equal(a, b)


def test_incidence_limits_and_unavailable_comparators():
    result = cross.incidence(cross.inputs())
    for r in result:
        assert 0 <= r["lo"] <= r["risk"] <= r["hi"] <= 1
        if r["antibody"] == "Trontinemab":
            assert r["difference"] == r["placebo_risk"] == ""
        else:
            assert -1 <= r["difference_lo"] <= r["difference"] <= r["difference_hi"] <= 1


def test_pet_holdout():
    data = cross.inputs()
    original = cross.ecological(data)
    assert len(original) == 12
    assert len({r["antibody"] for r in original}) == 4
    for row in data:
        if not row["pet_reduction_cl_1"]:
            continue
        events = row["events"]
        row["events"] = "1"
        for a, b in zip(original, cross.ecological(data)):
            if a["antibody"] == row["antibody"]:
                assert a["flat"] == b["flat"] and a["proportional"] == b["proportional"]
        row["events"] = events
