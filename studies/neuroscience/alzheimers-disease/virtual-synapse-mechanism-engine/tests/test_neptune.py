"""Inverse-search replay, held-out failures and competing explanations."""
import numpy as np
from src.neptune_discovery import *
from src.locked import selected
from src.io import read
from src.units import geometry

def test_independent_selection_and_coordinates():
    q=read('neptune')
    p=selected()
    assert np.allclose(p,decode(encode(p)))
    assert np.all(encode(p)>=0) and np.all(encode(p)<=1)
    assert q['global_total']==LATIN+GENERATIONS*NP+q['axis_total']
    assert np.count_nonzero(p!=defaults())==2
    assert not any(p[P[k]] for k in OPS)
    full=evaluate(p,False)
    assert np.max(full[0])==0.
    assert read('candidate')['count']==12
    assert np.allclose(full[1][9]['receptor_day'],read('candidate')['rows'][9]['metrics']['receptor_day'])
    assert full[1][9]['opposite_min']>.005

def test_necessity_and_cost():
    x=read('neptune')['grammar']
    assert len(x['factorial'])==128
    for term in x['operations']:
        assert term['removed']['passed']==12
        assert term['screen_passes']<=term['tested']
    entries=read('theoretical_atlas')
    assert not entries['accepted_tier3']
    assert len(entries['tested'])==6
    for row in entries['tested']:
        assert not row['qualifies_for_tier_3'] and len(row['tests'])==3
        for t in row['tests']:assert abs(t['difference']-t['on']+t['off'])<1.e-12
    ref=[q for q in x['factorial'] if q['anchor']==1]
    best=min(ref,key=lambda q:q['cost'])
    assert best['mask']=='000000' and best['cost']==0.0

def test_timing_and_transport_impossibilities():
    c=read('obstructions')
    a=c['timing']
    assert a['max_added']+a['starting_z_max']<1.
    assert all(r['loss']==0 for r in a['sweeps'] if r['hours']>=24.)
    assert a['observed_loss']>a['control_loss']>0.
    e=c['energy']
    for r in e['map']:
        expected=geometry(r['radius_um'],r['length_um'],.1,selected()[P['diff']])
        assert abs(r['net_sink_molecules_s']/expected['molecules_per_s_per_mM']-r['drop_mM'])<1.e-10
    z=[r['net']/geometry(r['radius'],.5,.1,r['D'])['molecules_per_s_per_mM'] for r in e['equivalent_examples']]
    assert np.ptp(z)<1.e-12
    assert c['ablations']['active_PS']<c['ablations']['initial_PS']<c['ablations']['passive_PS']
    assert c['held_out']['function_all']<c['held_out']['receptor_all']<60

def test_ensemble_and_recovery_under_one_parameter_vector():
    z=read('selected_contact')
    assert z['passes_five_percent'] and z['tag']['outer']>.10 and z['tag']['comp']>.25
    assert z['tag']['viability']<.35 and z['long_after']['lost']==1.
    paths=read('selected_landscape')
    assert paths['pair']['loss'][0]>0>paths['pair']['loss'][1]
    assert paths['boundary'][1]['exhaustive']
    for b in paths['boundary']:
        assert 8.<b['remaining_h']<11.
        assert not b['immune_at_first_unsafe']['observed_loss']
    a=read('selected_orders')['stages']
    assert all(x['passed']==0 for x in a['removed']['lengths'].values())
    assert '74' in a['late']['lengths']['2']['reversed_pairs']
    assert all(r['mass_error']<1.e-10 for r in read('selected_pause')['loads'].values())

