"""Automated mathematical and empirical regression tests for B11-B14."""
import json
import math
from fractions import Fraction as F
from pathlib import Path

import numpy as np
import pytest

R = Path(__file__).resolve().parents[1]


def exact_delta4(points_weights):
    total_w = sum(w for _, w in points_weights)
    assert total_w == 1
    mu = sum(x * w for x, w in points_weights)
    m2 = sum(((x - mu) ** 2) * w for x, w in points_weights)
    m3 = sum(((x - mu) ** 3) * w for x, w in points_weights)
    m4 = sum(((x - mu) ** 4) * w for x, w in points_weights)
    return m4 * m2 - m3 * m3 - m2 * m2 * m2


def test_b11_scale_invariance_and_certificate():
    # Exact scale-free overlap criterion: eta <= 2r and eta + (n-1)*max(0, eta-r) <= 1
    def overlaps(n, eta, r):
        return (eta <= 2 * r) and (eta + (n - 1) * max(0, eta - r) <= 1)

    for alpha in [-100, 0, 3.7]:
        for beta in [-5.0, 0.2, 42.0]:
            v = F(1, 4)  # m = 1/2
            Vy = F(3, 8) * F(str(beta)) ** 2
            ry = F(1, 8) * F(str(beta)) ** 2
            eta = (F(str(beta)) ** 2 * v) / Vy
            r = ry / Vy
            assert eta == F(2, 3) and r == F(1, 3)
            assert overlaps(2, eta, r) is True
            assert overlaps(3, eta, r) is False
    # Persistence regime eta <= r overlaps for arbitrarily large n
    for n in [2, 3, 5, 100, 10000]:
        assert overlaps(n, F(1, 2), F(3, 5)) is True


def test_b12_exact_delta4_characterization():
    # Every 2-point distribution has exact Delta_4 = 0
    for a, b, w in [(0, 1, F(1, 2)), (-3, 7, F(1, 5)), (F(1, 3), F(4, 9), F(7, 11))]:
        assert exact_delta4([(a, w), (b, 1 - w)]) == 0

    # Equal-weight 3-point certificate {0, 1/2, 1} has exact Delta_4 = 1/432
    p3 = [(F(0), F(1, 3)), (F(1, 2), F(1, 3)), (F(1), F(1, 3))]
    assert exact_delta4(p3) == F(1, 432)

    # Affine scaling: Delta_4(alpha + beta * Z) = beta^6 * Delta_4(Z)
    alpha, beta = F(-7, 3), F(5, 2)
    p3_aff = [(alpha + beta * x, w) for x, w in p3]
    assert exact_delta4(p3_aff) == (beta ** 6) * exact_delta4(p3)

    # Heteroscedastic conditionally independent 4-repeat recovery
    rng = np.random.default_rng(12345)
    z_vals = np.array([0.0, 0.5, 1.0])
    z = rng.choice(z_vals, size=80000)
    # Different noise variance by state and by visit (heteroscedastic, unbiased)
    eps = np.column_stack([
        rng.normal(0.0, 0.2 + 0.5 * z),
        rng.normal(0.0, 0.8 - 0.3 * z),
        rng.laplace(0.0, 0.3 + 0.2 * z),
        rng.uniform(-0.5 - z, 0.5 + z),
    ])
    Y = z[:, None] + eps
    mu = Y[:, 0].mean()
    W = Y - mu
    m2 = (W[:, 0] * W[:, 1]).mean()
    m3 = (W[:, 0] * W[:, 1] * W[:, 2]).mean()
    m4 = (W[:, 0] * W[:, 1] * W[:, 2] * W[:, 3]).mean()
    d4_est = m4 * m2 - m3 ** 2 - m2 ** 3
    assert math.isclose(d4_est, 1.0 / 432.0, abs_tol=2.5e-3)


def test_b13_rank_and_pure_subgroup_sign():
    # Single latent factor with arbitrary linear cross-talk and same-visit timing error
    # Exact analytical finite-law cancellation (shared same-visit error c in {-1, +1} independent across visits)
    u_vals = np.array([0.0, 1.0, 3.0])
    c_vals = np.array([-4.0, 4.0])
    grid = np.array([(u, c1, c2) for u in u_vals for c1 in c_vals for c2 in c_vals])
    u, c1, c2 = grid[:, 0], grid[:, 1], grid[:, 2]
    A1 = 10.0 + 1.5 * u + c1
    R1 = -3.0 + 0.8 * u - 1.2 * c1
    A2 = 10.0 + 1.5 * u + c2
    R2 = -3.0 + 0.8 * u - 1.2 * c2
    cAA = np.cov(A1, A2, ddof=0)[0, 1]
    cRR = np.cov(R1, R2, ddof=0)[0, 1]
    cAR = 0.5 * (np.cov(A1, R2, ddof=0)[0, 1] + np.cov(A2, R1, ddof=0)[0, 1])
    rlat = cAR / math.sqrt(cAA * cRR)
    assert math.isclose(1.0 - rlat ** 2, 0.0, abs_tol=1e-12)
    # Same-visit correlation is strongly negative despite positive latent factor!
    assert np.corrcoef(A1, R1)[0, 1] < -0.8

    # Pure disjoint subgroups (u * v == 0) -> strictly nonpositive covariance
    pts = [(0.0, 0.0), (2.0, 0.0), (0.0, 2.0)]
    w = [0.5, 0.25, 0.25]
    eu = sum(p[0] * wi for p, wi in zip(pts, w))
    ev = sum(p[1] * wi for p, wi in zip(pts, w))
    cov_uv = sum((p[0] - eu) * (p[1] - ev) * wi for p, wi in zip(pts, w))
    assert math.isclose(cov_uv, -eu * ev, abs_tol=1e-12) and cov_uv < 0


def test_b14_unknown_crosstalk_covariance_equivalence():
    # Both pure (u*v == 0) and 100%-coexistence (u>0, v>0) reproduce arbitrary SPD covariance
    C_pure = np.array([[0.75, -0.25], [-0.25, 0.75]])
    C_coex = np.array([[0.25, 0.0], [0.0, 0.25]])
    L_pure_inv = np.array([[2.0 / math.sqrt(3.0), 0.0],
                           [1.0 / math.sqrt(6.0), math.sqrt(1.5)]])
    assert np.allclose(L_pure_inv @ C_pure @ L_pure_inv.T, np.eye(2), atol=1e-12)

    for s11, s12, s22 in [(1.0, 0.5, 1.0), (2.5, -1.0, 1.5), (0.8, 0.7, 0.9)]:
        S = np.array([[s11, s12], [s12, s22]])
        L = np.linalg.cholesky(S)
        M_pure = L @ L_pure_inv
        M_coex = 2.0 * L
        assert np.allclose(M_pure @ C_pure @ M_pure.T, S, atol=1e-12)
        assert np.allclose(M_coex @ C_coex @ M_coex.T, S, atol=1e-12)


def test_brugada_panel_json_consistency():
    data = json.loads((R / 'results/brugada_panel_analysis.json').read_text())
    assert data['counts']['nominal_people'] == 102
    assert data['counts']['people_ge2_days'] == 84
    assert data['counts']['people_ge4_days'] == 59
    # Verify exact B12 sign/LOO integrity on recorded features
    b12 = {row['feature']: row for row in data['b12_four_day_delta4']}
    for k in ['qrs_mean', 'tamp_v1v3', 'jt_mean']:
        assert b12[k]['norm_delta4']['ci95'][0] > 0
        assert b12[k]['loo_positive_count'] == 59
        assert b12[k]['winsor5_norm_delta4'] > 0
    # Verify B13 rank-2 separation on QRS vs JT and QRS vs ST80
    b13 = {(r['fA'], r['fR']): r for r in data['b13_bivariate_cross_visit']}
    qj = b13[('qrs_mean', 'jt_mean')]
    assert qj['orth']['ci95'][0] > 0.7
    assert qj['loo_det_positive_count'] == 84
    qs = b13[('qrs_mean', 'st80_v1v3')]
    assert qs['cAR_cross']['ci95'][1] < 0
    assert qs['orth']['ci95'][0] > 0.3
