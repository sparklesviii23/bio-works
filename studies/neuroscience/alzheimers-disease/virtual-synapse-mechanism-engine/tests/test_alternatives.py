"""Falsification controls for kinetic variants and synthetic predictions."""
import itertools
import numpy as np
import pytest
from src.io import read
from src.engine import run,library,S
from src.structural_challenge import setup
from src.locked import selected
from src.discriminate import classify
from src.memory import shapley
from src.two_readings import assess,cuts,CATEGORIES

def test_frozen_prediction_failed_in_both_directions():
    r=read('rate_challenge')
    threshold=read('challenge_rule')['threshold']
    failures=[q for q in r['accepted'] if q['status']!='mixed' and
        (q['status']=='scaffold')!=(q['value']<=threshold)]
    assert r['error_count']==len(failures)>0
    assert {q['status'] for q in failures}=={'tau','scaffold'}
    for label,q in r['witnesses'].items():
        for key in ['split','split_fine']:
            w=q[key]
            assert classify(w['control'][0][2],w['one_reset']['tau'][0][2],
                            w['one_reset']['scaffold'][0][2])==label

def test_rate_library_scope_and_no_change_at_identity():
    production=library()
    base=run(p=selected(),hours=48.)
    ctx,p=setup([.78,1.,.66,76.,95.,1.,1.,1.,1.])
    with pytest.raises(IndexError):
        with ctx:
            assert library() is not production
            np.testing.assert_allclose(run(p=p,hours=48.),base,atol=2e-13,rtol=0.)
            raise IndexError('scope guard test')
    assert library() is production

def test_mixed_and_no_deficit_are_not_positive_controls():
    assert classify(0,1,-1)=='no_deficit'
    assert classify(-1,-1,0)=='mixed'
    assert classify(-1,1,1)=='mixed'

def test_interactions_split_equally():
    f={(a,b,c):np.array([a+b+2*a*b+6*a*b*c,3.-2*c])
            for a,b,c in itertools.product([0,1],repeat=3)}
    out=shapley(f,{'a':0,'b':1,'c':2})
    np.testing.assert_allclose(sum(out.values()),[10.,-2.])
    np.testing.assert_allclose(out['a'],[4.,0.])
    np.testing.assert_allclose(out['b'],[4.,0.])
    np.testing.assert_allclose(out['c'],[2.,-2.])

@pytest.mark.parametrize('n',[2,3])
def test_dynamic_cut_optimizer_against_brute_force(n):
    rng=np.random.default_rng(42)
    for _ in range(10):
        x=rng.integers(10,size=32)/10.
        y=np.arange(32)%n
        labels=np.array(CATEGORIES if n==3 else CATEGORIES[::2])[y]
        vals=np.unique(x)
        options=.5*(vals[:-1]+vals[1:])
        get=lambda t:assess(x,labels,t)['balanced']
        assert get(cuts(x,y,n))==pytest.approx(max(map(get,itertools.combinations(options,n-1))))

def test_no_mixed_rows_hidden_in_performance():
    values=np.array([.15,.85,.55])
    labels=np.array(['scaffold','tau','mixed'])
    binary=assess(values,labels,[.50])
    assert binary['correct']==binary['accepted']==2 and sum(binary['mixed_calls'])==1
    inclusive=assess(values,labels,[.30,.60])
    assert inclusive['correct']==inclusive['accepted']==3 and inclusive['robust']==1.

def test_uncertainty_touching_cut_uses_correct_closed_side():
    a=assess(np.array([-.01,.01]),np.array(['scaffold','tau']),[0.])
    assert a['balanced']==1. and a['robust']==.5
