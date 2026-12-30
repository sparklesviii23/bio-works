"""Check the full decision rule against independent calculations and edge cases."""
from lab.config import *
from lab.metrics import (bvn,Rule,nuisance,gaussian_mismatch,locked_normal,reference,accuracy,
                         need,design_d,Bank,inf)
from lab.experiment import load_model,setup
from lab.surface import pack,unpack
from lab.ranktest import cutoff,assess
from lab.biology import response
from lab.observations import assemble
from lab.frozen_limits import weights,score_path
from scipy.integrate import quad
from scipy.special import ndtr
import pytest

@pytest.mark.parametrize('rho',[-.99,-.48,0,.65,.95,.9999])
def test_bivariate_integral_against_conditioning(rho):
    for a,b in [(-1.,1.4),(.77,-.32),(.03,.1),(0.,0.)]:
        def func(v):return np.exp(-v*v/2)/np.sqrt(2*np.pi)*ndtr((b-rho*v)/np.sqrt(1-rho*rho))
        ref=quad(func,-11.,a,epsabs=1.e-12,points=[min(a,max(-11.,b/(rho or 1.)))])[0]
        assert abs(bvn(a,b,rho)-ref)<1.e-8
    assert bvn(.5,-1.,1.)==pytest.approx(ndtr(-1))
    assert bvn(.5,-1.,-1.)==pytest.approx(0)

def test_rule_residualizes_trend_and_matches_reference():
    for d,sd in SIGMA.items():
        for m in load_model(d):
            r=Rule.fit(m,sd)
            assert np.max(abs(r.P@nuisance(m.days,m.nchan)))<1.e-8
            x,v=gaussian_mismatch(r,m,sd,RESIDUAL)
            result=locked_normal(x,v,NREF)
            nominal=reference(r.d,NREF)
            for k,val in result.items():assert abs(val-nominal[k])<3.e-7,(d,k)
            for mult,floor in [(1,.15),(.1,0.),(2.5,.8),(4.,1.)]:
                a,b=unpack(pack(r,m),sd*mult,floor)
                u,z=gaussian_mismatch(r,m,sd*mult,floor)
                assert np.allclose(a,u,atol=1.e-12)
                assert np.allclose(b,z,atol=1.e-12)
                if floor==1.:
                    q=locked_normal(a,b,NREF)
                    assert abs(q['ac_accuracy']-.5)<1.e-12
                    assert abs(q['three_accuracy']-1/3)<1.e-6

def test_empirical_and_analytic_ties():
    x=accuracy(np.zeros((3,26,3)))
    assert np.isclose(x['three_accuracy'],1/3) and x['ac_accuracy']==.5 and x['hand_till_auc']==.5
    p=reference([0.,0.,0.],100000)
    assert p['three_accuracy']==1/3 and p['ac_accuracy']==.5 and p['three_power']==0
    assert need([0.,0.,0.],.95,'three_power')==inf
    assert np.isclose(reference([1,0,1],1.e6)['three_accuracy'],2/3)

def test_every_planning_sample_is_minimal():
    metrics=['ac_accuracy','three_accuracy','worst_recall','ac_power','three_power']
    for d,sd in SIGMA.items():
        for m,h in zip(load_model(d),HS):
            v=design_d(m,sd)
            tab=[r for r in read_csv('requirements') if r['design']==d and float(r['h_days'])==h]
            assert len(tab)==3
            for row in tab:
                goal=float(row['target'])
                for k in metrics:
                    n=int(row['N_'+k])
                    assert abs(n-need(v,goal,k))==0
                    assert reference(v,n)[k]>=goal-1.e-12
                    assert reference(v,n-1)[k]<=goal+1.e-12

def test_nominal_tolerance_crossings():
    for d in DESIGNS:
        sd=SIGMA[d]
        for m,h in zip(load_model(d),HS):
            for r in read_csv('tolerance'):
                if r['design']!=d or float(r['h_days'])!=h:continue
                for k in ['ac_accuracy','three_accuracy','worst_recall']:
                    for axis in ['sigma','residual']:
                        u=float(r[axis+'_'+k])
                        if not np.isfinite(u):continue
                        args=(max(u,1.e-7),RESIDUAL) if axis=='sigma' else (sd,max(u,0))
                        score=reference(design_d(m,*args),int(r['N']))[k]
                        if u<0:assert score<float(r['target'])
                        else:assert abs(score-float(r['target']))<1.e-7

def test_projected_bootstrap_equivalent_to_raw_resampling():
    e,v=setup('D4',Scenario(),401,203)
    s=assemble(response(e,14),v)
    b=Bank.from_models(load_model('D4'),SENSOR)
    w=weights(401,23,41,12);f=score_path(s,b,w)
    for sd,r in [(.2,.3),(1.6,.15),(.8,1)]:
        raw=np.stack([m@x for m,x in zip(w,b.predict(s.noisy(sd,r)))])
        assert np.allclose(raw,f(sd,r))

def test_finite_rank_control_and_abstention():
    # Exhaust all possible leave-one-out ranks including a case with ties.
    for a in [np.arange(100),np.repeat(np.arange(20),5)]:
        for alpha in [.05,.025]:
            p=np.mean([v>cutoff(np.delete(a,i),alpha) for i,v in enumerate(a)])
            assert p<=alpha
    assert np.isinf(cutoff(np.arange(17),.025))
    p=assess(np.zeros((3,600,3)),np.zeros((3,3)),0)
    assert p['worst_false_declaration']==0. and p['mean_abstain']==1.
