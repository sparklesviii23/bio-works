"""Independent checks for the conditional first-day removal bound."""
from fractions import Fraction as F
import math
import numpy as np
import pytest
from src import kinetic_bound as kb
from src.engine import P, S, contact, controls, neighbors, run, advance
from src.locked import selected
from src.io import read


def test_mesh_free_speed_and_integer_crossing_records():
    q = read('kinetic_bound')
    assert q['constants']['scale_Q'] == kb.Q
    pc = (1+kb.EPS)/2
    for name in ['reference', 'neighbors']:
        group = q[name]
        for j, (outer, comp, actin, defense) in enumerate(group['initial_Q']):
            assert F(outer, kb.Q) <= pc
            cc = max(F(comp, kb.Q), pc**2/(pc**2+F(115, 1000)**2))
            pro = (F(74, 100)*cc+F(26, 100)*pc/(pc+F(18, 100)))*pc/(pc+F(85, 1000))
            speed = pro-F(27, 100)*F(52, 100)*F(defense, kb.Q)
            a = group['certified']['arbitrary_steps'][j]
            assert F(a['max_drive_Q'], kb.Q) >= speed
            assert F(str(a['no_loss_before_h'])) <= 48/speed
            assert F(str(a['necessary_z'])) <= 1-speed/2
            for key in ['uniform', 'variable', 'conditional_ATP']:
                c = group['certified'][key][j]
                assert 0 <= c['peak_Q'] <= c['drawup_Q'] < kb.Q
                delta = c['crossing_increment_Q']
                assert c['prior_Q'] < kb.Q <= c['prior_Q']+delta
                t = (c['crossing_bin']-1+F(kb.Q-c['prior_Q'], delta))/40
                assert 0 <= t-F(str(c['no_loss_before_h'])) < F(1, 10**9)
                assert 0 <= 1-F(c['peak_Q'], kb.Q)-F(str(c['necessary_z'])) < F(1, 10**9)
            for field in ['necessary_z', 'no_loss_before_h']:
                v = {k:rows[j][field] for k, rows in group['certified'].items()}
                assert v['arbitrary_steps'] < v['variable'] < v['uniform'] < v['conditional_ATP']


def test_irregular_extreme_comparison_paths():
    """Run the fastest permitted lipid exchange, actin collapse and tagging.

    Use a mesh deliberately incommensurate with the certificate, in addition
    to the largest allowed uniform step. No coupled model is assumed to reach
    the simultaneous rate extremes.
    """
    q = read('kinetic_bound')
    rng = np.random.default_rng(92173)
    for name in ['reference', 'neighbors']:
        g = q[name]
        for key, a in [('variable', 0.), ('conditional_ATP', .5)]:
            f = .27*(a/(a+.20)+a/(a+1.44))
            k = .125*a/(a+.25)
            ps_eq = .2097/(.4194+f)
            act_eq = k/(k+.25)
            for irregular in (False, True):
                inputs = np.array(g['initial_Q'], dtype=float).T/kb.Q
                p0, c, act0, defense = inputs
                signed = np.zeros_like(c)
                reflected = np.zeros_like(c)
                peak = np.zeros_like(c)
                crossing = np.full_like(c, np.inf)
                t = 0.
                while t < 24. or not np.all(np.isfinite(crossing)):
                    h = rng.uniform(.002, .05) if irregular else .05
                    if t < 24.:
                        h = min(h, 24.-t)
                    end = t+h
                    p = ps_eq+(p0-ps_eq)*math.exp(-(.4194+f)*end)
                    act = act_eq+(act0-act_eq)*math.exp(-(k+.25)*end)
                    tag = p**2/(p**2+.115**2)
                    c = c+(tag-c)*(-math.expm1(-h/16))
                    drive = (.74*c+.26*p/(p+.18))*p/(p+.085)-.27*defense*(.52+.48*act)
                    inc = h*drive/48
                    newly = (reflected < 1.) & (reflected+inc >= 1.)
                    crossing[newly] = t+h*(1.-reflected[newly])/inc[newly]
                    reflected = np.maximum(0., reflected+inc)
                    if end <= 24.:
                        signed += inc
                        peak = np.maximum(peak, signed)
                    t = end
                    assert t < 300.
                for j, cert in enumerate(g['certified'][key]):
                    assert crossing[j] >= cert['no_loss_before_h']
                    assert 1.-peak[j] >= cert['necessary_z']


def test_replay_and_halving():
    stored = read('kinetic_bound')
    assert stored == kb.evaluate()
    for name in ['reference', 'neighbors']:
        g = stored[name]
        runs = g['numerical']
        assert [x['step_h'] for x in runs] == [.05, .025, .0125]
        for metric in ('necessary_z', 'no_loss_before_h'):
            seq = [r['actin'][metric] for r in runs]
            assert 0 < seq[2]-seq[1] < seq[1]-seq[0]
            assert abs(seq[1]-g['summary']['uniform'][metric]) < 1.e-7
        for row in runs:
            assert row['actin']['necessary_z'] > row['constant_brake_floor']['necessary_z']
            for trace in row['traces']:
                assert min(trace['min_gaps']) > 0.
                assert trace['max_progress_error'] < 1.e-10


def test_actual_first_loss_bracket_and_uneven_inputs():
    """Changing initial progress alone realizes the sharp fixed-input switch."""
    p = selected()
    m = contact()[None, :]
    b = run(m, p=p, hours=0)
    y = read('kinetic_bound')['reference']['numerical'][1]['traces'][2]
    assert y['load_nM'] == 50.
    for sign in (-1, 1):
        x = b.copy()
        x[0, S['progress']] = y['first_loss_necessary_z'] + sign*1.e-6
        advance(x, m, controls(50.), p, 24., .025)
        assert bool(x[0, S['lost']]) == (sign == 1)
    group = neighbors()
    states = run(group, p=p, hours=0)
    rng = np.random.default_rng(1357)
    lower = [r['necessary_z'] for r in read('kinetic_bound')['neighbors']['certified']['variable']]
    states[:, S['progress']] = np.array(lower)-1.e-7
    t = 0.
    while t < 24.:
        duration = min(rng.uniform(.25, 1.), 24.-t)
        u = controls(rng.uniform(0., 250.), blockScr=rng.random(), immune=.2*rng.random(),
                     reserve=rng.uniform(.1, 1.5), shaft=rng.uniform(.02, 2.95))
        advance(states, group, u, p, duration, dt=rng.uniform(.015, .05))
        assert not states[:, S['lost']].any()
        t += duration


def test_changed_kinetics_are_rejected():
    for key in ['proof', 'transducer', 'scramble', 'tagHours', 'shield', 'eatHours']:
        p = selected()
        p[P[key]] += .003
        with pytest.raises(ValueError):
            kb.check_model(p)
