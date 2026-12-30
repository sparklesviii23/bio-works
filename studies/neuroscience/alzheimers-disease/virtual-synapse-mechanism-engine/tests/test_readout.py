"""Falsification tests for the proof interface, missing data and recovery."""
import numpy as np
from src.io import read
from src.experiments import *
from src.locked import selected
from src.order_window import cutoff,proof_link,sweep
from audit.observations import matrix,matched,mc

def test_observed_experiment_bounds():
    assert matrix()['public_rows']==1831
    assert matched()['evoked_pairs']>0

def test_mc_recount():
    assert mc(False)['all_pairs']==64

def test_independent_conditional_boundary():
    p=selected()
    ref,st=stage_states(p)
    q=read('order_window')['main']
    y=st['late']
    for code in ('47','74','00','22','01','11','07','33'):
        expected=q['orders'][code]
        for z in np.arange(0.,1.,.04):
            a=y.copy()
            a[0,S['progress']]=z
            for event in code:advance(a,contact()[None],controls(50.,ACTIONS[int(event)]),p,24.)
            advance(a,contact()[None],controls(),p,336.)
            assert outcome(a,ref)[0]==bool(z<expected['function'])
            assert a[0,S['locked']]==(z<expected['structure'])

def test_phase_witness_and_refinement():
    x=read('order_window')
    assert x['proof']['inside']
    for grid in ('main','refined'):
        a,b=x[grid]['bands']['74']
        assert a<=x[grid]['initial']<b and b-a<.02 and b-a>.01
    assert np.max(abs(np.subtract(x['main']['bands']['74'],x['refined']['bands']['74'])))<.0002

def test_removed_is_unavailable_for_rechallenge():
    p=selected()
    y=run(p=p,u=controls(50.),hours=240.)
    assert y[0,S['lost']]==1.
    import pytest
    with pytest.raises(ValueError):functional_probe(y[0],contact(),p)
    with pytest.raises(ValueError):cutoff(y,run(p=p,hours=0),p,[4,7])

def test_three_six_readout_endpoints():
    x=read('rechallenge')['states']
    for code in ['reset','carry']:
        assert x['after_short_wash'][code+'_max']<.05
        assert x['rescued_order'][code+'_max']>.1
        assert abs(x['dual'][code+'_relative']['early_AMPA_fC']+1.)<.25

def test_lag_and_input_axis_are_distinct():
    q=read('rechallenge')['matched']
    direct=q['occ']['rows']['direct']
    physical=q['occ']['rows']['function']
    assert direct['maximum_abs']<1.e-12
    assert physical['maximum_abs']>.15
    assert q['free_nM']['rows']['direct']['maximum_abs']>.001

def test_subthreshold_current_change_does_not_imply_spike_train():
    ev=read('rechallenge')['evoked']
    assert ev['more']==0
    assert ev['exposed']['rate_Hz']>1.5*ev['control']['rate_Hz']
    assert ev['exposed']['gain']<.25

