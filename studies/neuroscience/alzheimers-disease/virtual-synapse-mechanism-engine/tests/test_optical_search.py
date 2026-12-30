"""Verify the optical compatibility search and the locked kinetic assumptions."""
import numpy as np

from src.empirical_constraints import evaluate
from src.engine import P
from src.io import read
from src.native import alternative
from src.neptune_discovery import BOUNDS, OPS
from src.optical_search import anchor, grid, neighbors, parameters
from src.pulse_order import physics
from src.schema import as_dict


def test_optical_grid_counts_and_anchor():
    d = read('optical_search')
    kd, off = anchor()
    assert d['anchor'] == read('optical_bridge')['timepoint']['raw']
    assert abs(off * (1. + 500. / kd) - 60. / 3.62) < 1.e-12
    assert abs(np.exp(-off / 4.) - .868) < 1.e-12
    q, jobs = d['search'], grid()
    masks = q['failed_masks']
    assert len(set(jobs)) == q['tested'] == len(masks) == 384
    assert len({tuple(parameters(j)) for j in jobs}) == len(jobs)
    assert q['passed'] == masks.count(0) > 0
    assert q['c10_and_c12'] == sum((m & ((1 << 9) | (1 << 11))) == 0 for m in masks)
    for i in range(12):
        assert q['failure_counts'][f'C{i+1}'] == sum(bool(m & (1 << i)) for m in masks)
    for table in ('by_family', 'by_changes'):
        assert sum(row['tested'] for row in q[table].values()) == len(jobs)
        assert sum(row['passed'] for row in q[table].values()) == q['passed']
    job = jobs[q['index']]
    assert masks[q['index']] == 0
    assert q['passing_neighbors'] == sum(masks[jobs.index(j)] == 0 for j in neighbors(job))
    assert len(q['changes']) == min(int(k) for k, v in q['by_changes'].items() if v['passed'])


def test_optical_winner_replays_with_fixed_rates():
    d = read('optical_search')
    kd, off = anchor()
    p = parameters(grid()[d['search']['index']])
    assert as_dict('P', p) == d['candidate']['parameters']
    assert p[P['kd']] == kd
    assert all(lo < p[P[k]] < hi for k, (lo, hi, _) in BOUNDS.items())
    assert all(p[P[k]] == 0. for k in OPS)
    with alternative(physics(off)):
        losses, raw, _ = evaluate(p)
    assert losses.shape == (12,) and not losses.any()
    assert abs(raw[9]['opposite_min'] - d['candidate']['restart'][0]['opposite_min']) < 1.e-9
    assert d['baseline']['failed'] == ['C10', 'C12']
    assert d['baseline']['count'] == 10 and d['candidate']['count'] == 12


def test_optical_refined_restart_order_and_pulses():
    q = read('optical_search')['candidate']
    assert q['healthy_retained'] and q['healthy_drift_90d'] <= .002
    assert q['stable_c10_c12']
    assert len(q['restart']) == len(q['paired']) == 3
    for loop, order in zip(q['restart'], q['paired']):
        assert loop['alive'] and loop['peak_progress'] < 1.
        assert min(loop['direct_day']) >= .0001 and max(loop['receptor_day']) <= -.0001
        assert order['74']['retained'] and order['74']['passed']
        assert not order['47']['passed'] and not order['sham']['passed']
        assert not order['47']['retained'] and not order['sham']['retained']
        assert order['start_h'] < order['47']['death_h'] < order['start_h'] + 24.
    for trial in q['pulses'].values():
        for res in (trial['standard'], trial['refined']):
            assert res['retained_through_last_read']
            assert res['occupancy_error'] < 1.e-9
            assert res['second'][1] >= res['first'][1]
            assert abs(100. * (res['second'][0] - res['first'][0]) - res['points']) < 1.e-10
            assert res['points'] > 2.
        assert trial['change_on_refinement_pp'] < .05
        probes = trial['standard']['electrical']
        assert min(probes['Radau_carry']['points']) > 2.
        np.testing.assert_allclose(probes['BDF_carry']['points'],
                                   probes['Radau_carry']['points'], atol=.01, rtol=0.)
