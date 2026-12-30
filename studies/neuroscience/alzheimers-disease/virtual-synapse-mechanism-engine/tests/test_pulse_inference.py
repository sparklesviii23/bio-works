"""Stationary and interrupted controls, order restrictions and optical bounds."""
import numpy as np
import pytest
from src.io import read
from src.pulse_order import hidden,PRIMARY,PURE,SMALL,FAST,OPTICAL
from src.stationary import flat_delay,theta,needed,LOW,WASH,fit_response
from src.optical_bridge import H,END,TAU,limit,envelope,equivalence
from audit.pulses import direct_fit,verify

def test_constant_exposure_reaches_target():
    for k in (8,18,40,42):
        for x in [theta(LOW,k),.12,.73,1.]:
            t=flat_delay(x,k)
            assert x*np.exp(-24.*t)==pytest.approx(theta(LOW,k))
    with pytest.raises(ValueError):flat_delay(0.,42.)

def test_partial_wash_sharpness():
    rng=np.random.default_rng(349)
    for k in [42.,*rng.uniform(.01,42,99)]:
        assert needed(k)<=needed()
        assert needed(k,partial=0.)<needed(k)
        assert needed(k,rate=24.)<needed(k)
    for h in [-1.e-7,1.e-7]:
        x=theta(WASH,42.)+(1-theta(WASH,42.))*np.exp(-12*(1+WASH/42.)*(needed()+h))
        assert (x>theta(LOW,42))==(h<0)
    with pytest.raises(ValueError):needed(partial=.4)

def test_best_direct_curve():
    assert fit_response([0.,1.],[.3,.8]) is None
    assert fit_response([.1,.1],[.2,.23]) is None
    assert fit_response([.2,.2],[.4,.42])['slope']==0
    rng=np.random.default_rng(1113)
    for n in range(2,20):
        x=rng.random(n);y=1-x**2+rng.uniform(-.01,.01,n)
        result=fit_response(x,y,.01)
        assert result['slope']==pytest.approx(direct_fit(x,y,.01),abs=1.e-8)
        assert result['max_error']<=.01+1.e-12

def test_arbitrarily_slow_pools():
    # Theorem has no kinetic-rate floor. Confirm using the explicit recurrence.
    for case in [PRIMARY,PURE,SMALL,(20.,1,1.,0.)]:
        for k in np.geomspace(.00001,10000.,45):
            for d in [.15,8.,42.,500.]:
                x,y=hidden(case,k,24.,.05,d)
                assert -.0000001<=x<=y+1.e-12 and y<=1.+1.e-12

def test_necessity_of_gap_assumption():
    # A resting interval that *increases* toxic burden reverses the order,
    # even with monotone ON and no increase in capacity.
    on=lambda x:.75*x+.1
    gap=lambda x:x+.3
    assert 1.-on(gap(on(0.)))<1.-on(on(0.))

def test_optical_covariance_envelope():
    rng=np.random.default_rng(321441)
    for _ in range(250):
        kd=rng.uniform(40.,100.,12)
        rate=np.exp(rng.uniform(-5,5,len(kd)))
        lam=rate*(1.+H/kd)
        weights=rng.dirichlet(np.ones(len(kd)))
        t=rng.uniform(.03,.13)
        a=1.-np.exp(-lam*t)
        r=END/((1+H/40.)*t)
        assert 0<r<1
        accumulated=-np.expm1(-lam*rng.uniform(.03,.7))
        residual=(weights*accumulated)@np.exp(-END*rate)/(weights@accumulated)
        assert residual<=(1.-weights@a)**r+1.e-12
    m=.868;kd=limit(TAU,m)['ceiling_nM']
    assert envelope(kd)['retention_max']==pytest.approx(m)
    assert envelope(40.)['retention_max']<m
    with pytest.raises(ValueError):equivalence(m,30.,42.)

def test_exact_curve_match_with_opposite_predictions():
    d=read('optical_bridge')
    t=np.linspace(0,.5,50)
    for key in ['single','within','outside']:
        q=d['identical_rise'][key]
        kd,off,site=[np.array(q[k]) for k in ['kd_nM','off_h','site']]
        z=(1.+H/kd)*off
        signal=site*(H/(H+kd))
        curve=(signal@(-np.expm1(-z[:,None]*t)))/sum(signal)
        assert np.allclose(curve,1.-np.exp(-t*60/TAU),atol=1.e-12,rtol=0.)
        assert signal@np.exp(-off*END)/sum(signal)==pytest.approx(.868)
    assert d['variants']['outside']['main']['points']<0<d['variants']['single']['main']['points']
    assert d['identical_rise']['outside']['kd_nM'][0]<8.

def test_plateau_is_not_an_identified_time_constant():
    v=read('optical_bridge')
    x=v['pooling']['unmatched_tau_min']
    assert x>TAU and np.exp(-END*60/(x*(1+H/40.)))==pytest.approx(.868)
    assert v['timepoint']['minimum_sensitivity_gap']>0

def test_replication():
    d=verify()
    assert d['response_programs']==6 and d['pulse_pairs']>15

