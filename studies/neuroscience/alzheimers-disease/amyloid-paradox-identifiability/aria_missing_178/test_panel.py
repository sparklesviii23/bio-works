"""[INFERRED BOUND] Structural and numerical checks on the panel experiment."""

import numpy as np
import pytest

import panel


def test_four_distinct_generators_share_all_first_event_probabilities():
    rows, d = panel.equivalent_courses()
    f = np.array([[r[f"cum_M{j}"] for j in range(1, 5)] for r in rows])
    assert len(rows) == 19 and (np.diff(f, axis=0) > 0).all()
    np.testing.assert_allclose(f[2] * 2031, 259, atol=1e-9, rtol=0)
    np.testing.assert_allclose(f[-1] * 2031, 444, atol=1e-9, rtol=0)
    assert d["max_cdf_discrepancy"] < 1e-12
    assert min(r["input"] for r in rows) > 0
    assert all(0 <= r["detect"] <= 1 for r in rows)
    assert d["m4_min_latent_incidence"] > d["anchors_only_min_latent_incidence"] > 0.57
    den = np.mean([r["detect"] for r in rows[:3]])
    ratio = np.mean([r["detect"] for r in rows[3:]]) / den
    assert ratio == pytest.approx(d["anchors_only_late_early_detection_ratio"])
    with pytest.raises(ValueError):
        panel.equivalent_courses(d["max_retention"] + 0.001)


def test_controlled_offsets_and_ablations():
    raw = panel.raw_panel()
    beta = np.array([0.2, 0.3, 0.2, 0.3])
    obs = raw @ np.r_[beta, 10.0, 2.0, 0.32]
    corrected = np.r_[obs[0], obs[1::2] - obs[2::2]]
    np.testing.assert_allclose(corrected, panel.matrix() @ beta)
    ranks = [r["rank"] for r in panel.ablations()]
    assert ranks == [4, 3, 3, 3, 3, 3, 3, 3]


@pytest.mark.parametrize("rho", [0.0, 0.3, 0.7, 0.95, 1.0])
def test_closed_form_rank(rho):
    mat = panel.matrix(rho)
    assert np.linalg.det(mat) == pytest.approx((1 - rho) * (1 + rho - 0.08))
    assert panel.metrics(mat)["rank"] == (3 if rho == 1 else 4)
    if rho < 1:
        collinear = panel.matrix(rho=rho, beta=0.08 / (1 + rho))
        assert panel.metrics(collinear)["rank"] == 3
    else:
        np.testing.assert_allclose(mat[:, 1], mat[:, 2])


def test_attack_requires_no_change_to_primary_loadings():
    result = panel.unknown_loading_attack()
    assert result["full_rank_both"] and result["max_difference"] < 1e-14
    assert np.argmax(result["first"]) != np.argmax(result["second"])
    for name in ["calibration1", "calibration2"]:
        mat = np.array(result[name])
        np.testing.assert_allclose(mat.diagonal(), np.ones(4))
        assert np.all(mat.sum(axis=1) < 2) and mat.min() >= 0


def test_seeded_recovery_and_noise():
    first = panel.simulate(1000)
    assert first == panel.simulate(1000)
    for r in first:
        if r["scenario"] == "known" and r["sigma"] == 0 and r["rho"] < 1:
            assert r["rmse"] < 1e-11
            assert r["dominant_accuracy"] == 1
        if r["scenario"] == "known" and r["sigma"] == 0.05 and r["rho"] == 0.99:
            assert r["rmse"] > 1


def test_bounded_coupling_certificate_never_reverses_dominance():
    rng = np.random.default_rng(8149)
    for i, d, a, b, e1, e2 in rng.random((3000, 6)):
        u, v = i + 0.5 * a * d + 0.02 * (2 * e1 - 1), d + 0.5 * b * i + 0.02 * (2 * e2 - 1)
        if min(u, v) < 0:
            continue
        result = panel.dominant_pair(u, v, 0.5, 0.02)
        assert (
            result == "unresolved"
            or (result == "immune" and i > d)
            or (result == "drainage" and d > i)
        )
    assert panel.dominant_pair(0.55, 0.55, 0.5, 0.02) == "unresolved"
    assert panel.dominant_pair(0.8, 0.4, 0.5, 0.02) == "immune"
    with pytest.raises(ValueError):
        panel.dominant_pair(0.8, 0.4, 1, 0.02)
