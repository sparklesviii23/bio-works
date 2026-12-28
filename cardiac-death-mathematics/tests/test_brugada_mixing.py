"""Automated mathematical and empirical regression tests for B15-B16."""
import json
import math
from pathlib import Path

import numpy as np

from scripts.brugada_mixing_analysis import compute_h6, recover_slopes_from_nullvec

R = Path(__file__).resolve().parents[1]


def test_b15_h6_singular_for_pure_subgroups_and_pd_for_coexistence():
    # Pure disjoint subgroups (u*v == 0) under arbitrary unknown invertible M & baseline alpha
    M = np.array([[1.3, 0.4], [-0.5, 1.1]])
    alpha = np.array([12.0, -3.5])
    pts_uv = np.array([[0.0, 0.0], [1.0, 0.0], [2.5, 0.0], [4.0, 0.0],
                       [0.0, 1.2], [0.0, 2.7], [0.0, 3.8]])
    Z = alpha[None, :] + pts_uv @ M.T
    # Noiseless 4 repeats -> exact H6
    A4 = np.repeat(Z[:, 0:1], 4, axis=1)
    R4 = np.repeat(Z[:, 1:2], 4, axis=1)
    H, eigs, vecs = compute_h6(A4, R4)
    assert abs(eigs[0]) < 1e-11
    # B16b: Recover exact mixing-matrix ray slopes from nullvector!
    muA, muR = Z[:, 0].mean(), Z[:, 1].mean()
    sA = np.sqrt(np.mean((Z[:, 0] - muA) ** 2))
    sR = np.sqrt(np.mean((Z[:, 1] - muR) ** 2))
    q_std = vecs[:, 0]
    q_raw = np.array([q_std[0], q_std[1] / sA, q_std[2] / sR,
                      q_std[3] / (sA * sA), q_std[4] / (sA * sR), q_std[5] / (sR * sR)])
    slopes = recover_slopes_from_nullvec(q_raw)
    expected = sorted([M[1, 0] / M[0, 0], M[1, 1] / M[0, 1]])
    assert slopes is not None
    assert np.allclose(slopes, expected, atol=1e-9)

    # 6-point coexistence certificate {(1,1),(2,1),(3,1),(1,2),(2,2),(1,3)} -> strictly PD H6
    pts_c = np.array([[1, 1], [2, 1], [3, 1], [1, 2], [2, 2], [1, 3]], dtype=float)
    Zc = alpha[None, :] + pts_c @ M.T
    Hc, eigsc, _ = compute_h6(np.repeat(Zc[:, 0:1], 4, axis=1), np.repeat(Zc[:, 1:2], 4, axis=1))
    assert eigsc[0] > 1e-4


def test_b16a_perturbation_recovery():
    betaA, gammaA, gammaR, betaR = 1.4, 0.3, -0.5, 1.2
    du1, dv2 = 2.5, -1.7
    kR = (gammaR * du1) / (betaA * du1)
    kA = (gammaA * dv2) / (betaR * dv2)
    assert math.isclose(kR, gammaR / betaA, rel_tol=1e-12)
    assert math.isclose(kA, gammaA / betaR, rel_tol=1e-12)
    for u, v in [(0.0, 2.0), (3.1, 0.0), (1.7, 2.3)]:
        a = betaA * u + gammaA * v
        r = gammaR * u + betaR * v
        assert math.isclose((a - kA * r) / (1.0 - kA * kR), betaA * u, rel_tol=1e-12)
        assert math.isclose((r - kR * a) / (1.0 - kA * kR), betaR * v, rel_tol=1e-12)


def test_brugada_mixing_json_consistency():
    data = json.loads((R / 'results/brugada_mixing_analysis.json').read_text())
    assert data['synthetic_benchmark']['label'] == 'SYNTHETIC_BIOPHYSICAL_BENCHMARK_NOT_HUMAN_DATA'
    pw = {r['n']: r for r in data['synthetic_benchmark']['power_curve']}
    assert pw[1200]['coex_power_alpha05'] > pw[60]['coex_power_alpha05']
    assert pw[1200]['coex_power_alpha05'] >= 0.80
    hr = {r['feature']: r for r in data['human_b16a_hr_perturbation']['features']}
    assert hr['jt_mean']['within_r']['estimate'] < -0.4
    assert abs(data['human_b16a_hr_perturbation']['implied_qrs_to_jt_crosstalk_ratio']) < 0.05
