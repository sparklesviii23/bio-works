"""Regression and design checks for the PS pre-mask experiments."""
import itertools
from statistics import mean

import pytest

import ps_development as ps


def test_identify_potentially_mixed_reference():
    v, rows = ps.culture()
    assert len(rows) == 22
    assert v['Fig2', 'A'] == v['EV1', 'X'] + v['EV1', 'W']
    assert v['Fig2', 'A'] == v['Fig2', 'O'][:47]
    assert sum(a == b for a,b in zip(v['Fig2', 'E'], v['Fig2', 'S'])) == 46
    assert [len(v['Fig2', k]) for k in 'OPQSTU'] == [64, 40, 17, 47, 17, 17]
    assert [len(v['Fig2', k]) for k in 'LJKXYZ'] == [16, 18, 15, 20, 12, 15]


def test_wt_ko_and_neuron_only():
    values, _ = ps.culture()
    rows, _ = ps.contrasts(values)
    diff = {(r['panel'],r['metric']): r['masked_minus_unmasked'] for r in rows}
    assert diff['2A','total_per_um'] == pytest.approx(0.13250769)
    assert diff['2A','mushroom_per_um'] == pytest.approx(0.15823958)
    assert diff['2B','mEPSC_Hz'] == pytest.approx(1.28444444)
    assert diff['2D','mEPSC_Hz'] == pytest.approx(0.007)
    assert diff['EV1D','mEPSC_Hz'] == pytest.approx(0.26667401)
    assert diff['EV1D','total_per_um'] == pytest.approx(-0.08631626)
    # Main comparisons must not depend on potentially mixed neuron-only controls.
    for col in 'AELOSX':
        values['Fig2', col] = [999]
    assert ps.contrasts(values)[0] == rows


@pytest.mark.parametrize('balanced', [True, False])
def test_sharp_cluster_extrema_against_enumeration(balanced):
    data = [1., 2., 4., 7., 8.]
    for k in (1, 2, 3, 5):
        possible = []
        for allocation in itertools.product(range(k), repeat=len(data)):
            sizes = [allocation.count(i) for i in range(k)]
            if 0 in sizes or (balanced and max(sizes)-min(sizes) > 1):
                continue
            possible.append(mean(mean(x for x,j in zip(data, allocation) if j==i) for i in range(k)))
        assert ps.bounds(data, k, balanced) == pytest.approx((min(possible), max(possible)))


def test_dynamics_denom_and_digitization_sensitivity():
    rows = ps.digitized()
    d = {(r['panel'],r['metric']):r for r in rows}
    row = d['6D','retention_ratio_of_means_pct']
    assert row['EPT'] == pytest.approx(83.761428)
    assert row['difference'] == pytest.approx(3.897374)
    assert d['6G','retention_ratio_of_means_pct']['difference'] == pytest.approx(4.506685)
    assert d['8K_inset','interval_CDF_approx_0.5s']['difference'] == pytest.approx(-0.05227723)
    assert all(r['max_delta_shift_3px'] < abs(r['difference']) for r in rows)


def test_frozen_files_are_reproducible():
    for path, rows in ps.outputs().items():
        assert ps.as_csv(rows) == (ps.ROOT / path).read_text(encoding='utf-8')
        assert all(r['evidence'] in {ps.OBS, ps.INF} for r in rows)
