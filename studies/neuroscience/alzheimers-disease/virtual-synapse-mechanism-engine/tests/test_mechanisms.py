"""Falsification, timing, order and counterfactual integrity."""
import itertools
import numpy as np
from src.io import read
from src.engine import *
from src.landscape import reflected_limit
from src.experiments import pair_check
from src.empirical_constraints import residual

def test_twelve_outcomes_and_missed_prediction():
    q=read('constraints')
    assert q['parameters']==as_dict('P',defaults())
    assert len(q['rows'])==12
    passed=[]
    for r in q['rows']:
        checks=residual(r['metrics'],r['id'])
        assert checks==r['checks']
        assert r['pass_model']==all(c['margin']>=0. for c in checks)
        passed.append(r['pass_model'])
    assert sum(passed)==q['count'] and not passed[9]
    assert not q['external']['low_dose']['enhancement']
    assert all(r['lost']==0 for r in q['external']['unmatched_inputs'].values())
    assert q['external']['public']['retained_total']==[1201,1831]

def test_relative_response_and_still_tagged():
    q=read('same_contact')
    assert q['tag']['outer']>.1 and q['tag']['comp']>.25 and not q['tag']['lost']
    assert q['long_after']['lost']==1 and q['long_after']['viability']==0.
    for k,v in q['relative_change'].items():
        assert abs(v-(q['probe']['after'][k]/q['probe']['control'][k]-1))<1e-12
    assert q['worst_fraction']==max(abs(v) for v in q['relative_change'].values())
    assert q['passes_five_percent'] and q['worst_fraction']<.05

def test_order_exhaustion_and_same_control():
    q=read('orders')
    assert tuple(q['actions'])==ACTIONS
    for name,g in q['stages'].items():
        for i in [1,2,3]:
            a=g['lengths'][str(i)]
            codes={z[0]:z[1] for z in a['records']}
            assert set(codes)=={''.join(k) for k in itertools.product('01234567',repeat=i)}
            assert a['passed']==sum(codes.values()) and a['total']==8**i
            assert a['unique']==len(list(itertools.permutations(range(8),i)))
            assert a['unique_passed']==sum(v for k,v in codes.items() if len(set(k))==i)
            assert set(a['reversed_pairs'])=={k for k,v in codes.items() if v and not codes[k[::-1]]}
            if name=='removed':assert not a['passed']
    a=q['stages']['late']['lengths']['2']
    assert not a['sham'][0] and '74' in a['reversed_pairs'] and '21' in a['reversed_pairs']
    r=pair_check(defaults(),[(7,4),(4,7)],step=.0125)
    assert r[0]['end'][0] and not r[1]['end'][0]

def test_reflected_threshold_on_alternating_paths():
    rng=np.random.default_rng(2160)
    for _ in range(120):
        delta=rng.normal(.004,.11,200)
        bound=reflected_limit(delta)
        for init in rng.uniform(0.,1.,10):
            z=init
            for d in delta:
                z=max(0.,z+d)
                if z>=1:break
            assert (z>=1)==(init>=bound['boundary'])
    q=read('landscape')['boundary']
    assert q[1]['exhaustive']
    for h in q:
        assert h['last_safe_h']<h['first_unsafe_h']<h['absorption_h']
        assert all(w['predicted_loss']==w['observed_loss'] for w in h['probes'])
        assert not h['immune_at_first_unsafe']['observed_loss']
    assert abs(q[-1]['last_safe_h']-q[1]['last_safe_h'])<.1

def test_bath_balance_and_loss_decomposition():
    p=read('pause')
    for q in p['loads'].values():
        assert q['mass_error']<1e-10
        if q['alive']:assert abs(q['readouts']['direct']['signed_area'])<1e-12
    for m in ['protected','pause','unprotected']:
        assert p['ensemble'][m]['mass_error']<1e-10
        assert np.max(np.diff(p['ensemble'][m]['surviving']))<=0
    assert np.allclose(np.array(p['same_contact']['trace'])[:,1:].sum(1),1.)
    a=read('landscape')['pair']['loss']
    assert a[0]>0 and a[1]<0

