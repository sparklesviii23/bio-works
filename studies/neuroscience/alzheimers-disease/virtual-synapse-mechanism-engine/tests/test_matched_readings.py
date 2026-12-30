"""Recheck the panel collision, the error boxes and the two reset definitions."""
import numpy as np

from src.discriminate import FEATURES, TIMES, probe_rows
from src.io import read
from src.matched_readings import AXES, RATES, configuration


def test_matched_endpoints_and_error_intersections():
    data = read('matched_readings')
    assert data['features'] == FEATURES and data['wash_h'] == TIMES
    assert set(data['cases']) == {'same_clock', 'same_rates', 'slope_only'}
    for name, pair in data['cases'].items():
        tau, scaffold = pair['tau'], pair['scaffold']
        assert tau['axes']['tau_h'] == scaffold['axes']['tau_h']
        changed = [k for k in AXES if tau['axes'][k] != scaffold['axes'][k]]
        assert changed == pair['changed']
        if name == 'slope_only':
            assert changed == ['slope']
        if name != 'same_clock':
            assert not set(RATES).intersection(changed)
        for field, summary in [('signals', 'gap'), ('signals_fine', 'fixed_fine')]:
            x, y = np.asarray(tau[field]), np.asarray(scaffold[field])
            assert x.shape == y.shape == (11, 7)
            assert abs(x - y).max() == pair[summary]['panel_max']
            if name != 'same_clock':
                middle = (x + y) / 2
                assert max(abs(middle - x).max(), abs(middle - y).max()) < .005
            if name != 'slope_only':
                tolerance = 1.e-10 if field == 'signals' else 1.e-4
                assert abs(x[0] - y[0]).max() < tolerance
        if name != 'slope_only':
            fine_fit = np.asarray(pair['refit_tau']['signals_fine'])
            assert abs(fine_fit[0] - scaffold['signals_fine'][0]).max() < 1.e-10


def test_matched_contacts_have_opposite_exclusive_resets():
    data = read('matched_readings')
    for pair in data['cases'].values():
        for role in ('tau', 'scaffold', 'refit_tau'):
            if role not in pair:
                continue
            arm = pair[role]
            assert arm['healthy_gain'] >= .80 and arm['drift'] <= .002
            assert len(arm['checks']) == arm['benchmark_count'] == 12
            for row in arm['checks']:
                assert row and all(c['residual'] == 0. for c in row)
            for step in ('restart', 'restart_fine'):
                for block in ('structure', 'scaffold'):
                    reset = arm[step][block]
                    assert reset['control'] < 0 and reset['replay_error'] < 1.e-5
                    key = block if role == 'scaffold' else 'tau'
                    assert {k for k, v in reset['one_reset'].items() if v > 0} == {key}


def test_replay_matched_pulse_through_original_detector():
    pair = read('matched_readings')['cases']['same_rates']
    for role in ('tau', 'scaffold'):
        arm = pair[role]
        x = np.array([arm['axes'][k] for k in AXES])
        context, params = configuration(x)
        with context:
            replay = probe_rows(params)
        np.testing.assert_allclose(replay, arm['signals'], atol=1.e-9, rtol=0.)
