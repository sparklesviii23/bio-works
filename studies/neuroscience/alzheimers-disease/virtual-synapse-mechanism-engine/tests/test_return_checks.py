"""Independent counterexamples and positive controls for return inference."""
import numpy as np
import pytest
from src.io import read
from src import residual_bounds as r
from src.history_limit import frontier
from src.ordinal_challenge import envelope,worst_bath,stress_params
from src.crossing import through
from audit.returns import measured_bisection,residual_lp,verify

def test_against_general_lp_and_noisy_ratios():
    rng=np.random.default_rng(10890)
    for n in (1,2,4,11):
        for _ in range(10):
            g=rng.uniform(.25,1.05,n)
            d=rng.uniform(.72,1.,n)
            for const in (True,False):
                a,u,v=r.radius(g,constant=const)
                b,w,x=r.radius(g,d,constant=const)
                assert const or (u<=v and w<=x)
                assert a==pytest.approx(residual_lp(g,constant=const),abs=1.e-9)
                assert b==pytest.approx(measured_bisection(g,d,const),abs=1.e-10)
                for error,direct in [(a,None),(b,d)]:
                    q,bad=r.feasibility(*r.intervals(g,direct,error),const)
                    assert bad is None and np.max(np.abs(q))<10
                    if error>1.e-5:
                        assert r.feasibility(*r.intervals(g,direct,error-1.e-6),const)[0] is None

def test_ragged_noisy_continuation():
    q,bad=r.feasibility([2,4,3],[6,4,5])
    assert bad is None and list(q)==[6,4,4]
    assert r.feasibility([1,0,3],[2,4,6])[1]==(0,2)
    assert r.feasibility([1,0,3],[3,4,6],True)[1] is None

def test_irreversible_and_direct_nulls():
    rng=np.random.default_rng(22872)
    for _ in range(20):
        d=rng.uniform(.72,1.,19)
        g=d*np.minimum.accumulate(rng.uniform(.25,1.,19))
        assert r.radius(g)[0]<1.e-10 and r.radius(g,d)[0]<1.e-10
        assert r.radius(.8*d,d,constant=True)[0]<1.e-10
    assert r.radius([.9,.45])[0]==0.
    assert r.radius([.9,.45],constant=True)[0]>.10
    assert r.critical_floor([.4,.8])==pytest.approx(.50)
    assert r.critical_floor([.01,0],.02)==1.

def test_restart_comparator_keeps_state():
    result=read('residual_bounds')
    for v in result['selected'].values():
        assert v['restart'][0]==v['continued'][0]
        assert max(abs(w[2]) for w in v['restart'])<2
        for branch in [v['restart'],v['continued']]:
            for row in branch:
                if row[6]:assert row[0]==pytest.approx(1.-.28*row[3],abs=1.e-12)
                else: assert row[2]==0 and row[3] is None
    d=result['selected']['5']['contrast']
    assert max(d['receptors']['early_pp'][1:6])<0<min(d['receptors']['continued_pp'][1:6])

def test_arbitrary_input_kinetic_envelope():
    rng=np.random.default_rng(95643)
    v=envelope()
    assert worst_bath()<.4 and v['gap']>.02
    assert envelope(1.)['gap']<0
    for _ in range(250):
        kd=rng.uniform(8.,42.)
        for direction in [-1,1]:
            x=rng.random()
            t=rng.dirichlet(np.ones(18))*(1. if direction<0 else .10)
            for dt in t:
                b=rng.uniform(0.,.4) if direction<0 else rng.uniform(4.5,50.)
                a=b/(b+kd)
                x=a+(x-a)*np.exp(-dt*rng.uniform(12.,60.)*(1+b/kd))
            if direction<0: assert x<=v['early_max']
            else: assert x>=v['late_min']

def test_ordinal_falsifiers():
    assert through(.10,.09,.11,10.) is None
    assert through(.10,.11,.11,10.) is None
    assert through(0.,.5,1.,1.)==pytest.approx(np.log(2.))
    for k in ['inside','wide']:
        z=read('ordinal_challenge')['stress'][k]
        assert z['direct_false_call']['count']==z['retention_false_call']['count']==0
    # Two high endpoints can flank a trough of an arbitrary instantaneous
    # response. Checking occupancy order alone does not reject this case.
    f=lambda o: .75+(o-.5)**2
    assert f(0.)>f(.5)<f(1.)
    assert f(.5)==.75

def test_clamp_ties_and_hidden_time_course():
    t=np.array([0.,1.,2.,4.,8.,12.])
    g=1.-.4*np.exp(-t/3.)
    f=frontier(t,g,0.,.4)
    assert f['tau_days']<=3. and f['finite']['days'][0]==8.
    assert frontier(t,1.-g,0.)['finite'] is None
    assert frontier([1.,2.],[.50,.52],.01)['finite'] is None
    assert frontier([1.,2.],[.5,.9],.01,.20)['scale_insufficient']
    with pytest.raises(ValueError):frontier([0.,1.,1.],[.1,.2,.3])

def test_aggregate_second_pass():
    assert verify()['lp_panels']==12

