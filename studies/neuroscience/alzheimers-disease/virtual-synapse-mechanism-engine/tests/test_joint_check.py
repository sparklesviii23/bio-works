"""Verify the frozen optical and energy comparison and its exploratory fallback."""
import numpy as np

from src.empirical_constraints import evaluate
from src.engine import S, as_dict
from src.io import read
from src.joint_check import vector
from src.native import alternative
from src.periodic import LOADS, RADII, freeze
from src.pulse_order import physics


def test_joint_primary_and_fallback_are_distinct():
    d = read('joint_check')
    optical = read('optical_search')
    assert d['protocol']['exploratory']
    primary = d['primary']
    assert d['optical'] == optical['anchor']
    assert primary['parameters']['diff'] == max(read('energy_limits')['all_pass']) == 59
    assert not primary['joint_pass']
    assert primary['suite']['failed'] == ['C7']
    assert primary['suite']['slow_slope'] < 2.
    assert [r['diff'] for r in d['scan']] == d['protocol']['candidates']
    assert sorted(d['protocol']['candidates']) == read('energy_bridge')['passes_narrow']
    assert primary['shared_table']['standard']['scores']['late']['all_pass']
    alternative_run = d['alternatives'][0]
    assert alternative_run['parameters']['diff'] == next(
        q['diff'] for q in d['scan'] if q['passed'] == 12)
    assert alternative_run['joint_pass']
    for row in [primary, alternative_run]:
        params = row['parameters']
        assert {k for k, v in params.items() if v != optical['candidate']['parameters'][k]} == {'diff'}
        p = vector(params['diff'], optical)
        assert params == as_dict('P', p)
        with alternative(physics(d['optical']['off_per_h'])):
            losses, raw, _ = evaluate(p)
        assert np.count_nonzero(losses == 0.) == row['suite']['passed']
        assert abs(raw[6]['slope_ratio'] - row['suite']['slow_slope']) < 1.e-9


def test_joint_frozen_inputs_and_resolved_criteria():
    d = read('joint_check')
    assert d['protocol']['replay_s'] == 20. and d['protocol']['steps_ms'] == [.005, .0025]
    assert d['protocol']['c7_order'] == [[r, a] for r in RADII for a in LOADS]
    for case in [d['primary'], *d['alternatives']]:
        p = vector(case['parameters']['diff'], read('optical_search'))
        with alternative(physics(d['optical']['off_per_h'])):
            states = [freeze(p, r, a) for r in RADII for a in LOADS]
        atp = [x[S['atp']] for x, _, _ in states]
        np.testing.assert_allclose(atp, case['shared_table']['slow_atp_mM'], atol=1.e-9, rtol=0.)
        for label in ('shared_table', 'geometry_tables'):
            group = case[label]
            assert group['max_step_effect']['ATP_mM'] < 1.e-4
            for step in ('standard', 'refined'):
                panel = group[step]
                assert panel['max_drift'] < 1.e-10 and panel['max_storage_error'] < 1.e-10
                assert len(panel['late_atp_mM']) == 8
                a, b, c, e = panel['late_atp_mM'][1::2]
                score = panel['scores']['late']
                assert abs(abs(a - b) / abs(c - e) - score['slope_ratio']) < 1.e-9
                assert score['all_pass'] == all(x >= 0. for x in score['margins'].values())
    rate = d['alternatives'][0]['rate_check']
    assert rate['tested'] == len(rate['rows']) == 9
    assert rate['passed'] == sum(r[6] for r in rate['rows'])
    assert all(r[7] < 1.e-10 for r in rate['rows'])


def test_joint_restart_survival_and_function_are_scored_separately():
    d = read('joint_check')
    for case in [d['primary'], *d['alternatives']]:
        assert case['drift_90d'] <= .002
        for r in case['restart']:
            assert r['alive'] and r['opposite_min'] >= .0001 and r['delayed_area'] >= .001
        for q in case['paired']:
            assert q['74']['retained'] and q['74']['passed']
            assert not q['47']['retained'] and not q['sham']['retained']
        brief = case['same_contact']
        assert brief['retained'] and brief['long_lost']
        assert len(brief['relative']) == 6 and brief['worst'] == max(map(abs, brief['relative'].values()))
        assert brief['within'] == (brief['worst'] < .05)
        assert not brief['within']
        for extension in case['short_extension']:
            first, second = extension['trials']
            assert first['day'] == 14 and not first['within']
            assert abs(first['max_gap'] - brief['worst']) < .0001
            assert second['day'] == 28 and second['max_gap'] < first['max_gap']
        arms = case['six_response']['orders']
        for r in arms['74']:
            assert len(r['relative']) == 6 and r['retained']
            assert r['strict'] == (r['proxy'] and max(map(abs, r['relative'].values())) < .05)
        for arm in ('47', '--'):
            assert all(not q['retained'] and not q['strict'] for q in arms[arm])
        pulse = case['pulse']
        for k in ('standard', 'refined'):
            assert pulse[k]['retained_through_last_read']
            assert pulse[k]['occupancy_error'] < 1.e-9
            assert pulse[k]['second'][1] >= pulse[k]['first'][1]
        assert abs(pulse['standard']['points'] - pulse['refined']['points']) < .05
