"""Independent checks for one calendar rule applied to two populations."""
from math import erfc, sqrt
import numpy as np
from lab.config import HS, OUT, read_csv, read_json
from lab import clock_confirm as validation
from lab import combined_clock as pilot


def test_separated_calendar_calibration_and_validation():
    stage=read_csv('combined_clock')
    assert len(stage)==20
    assert {r['scenario'] for r in stage}=={'reference','joint'}
    assert {r['groups'] for r in stage}=={'6'}
    assert {r['start_days'] for r in stage}=={'196'}
    assert validation.FIRST>=156000+40*pilot.COUNT
    assert validation.SIZE==2*pilot.N0
    assert validation.GROUPS==64
    for scenario in pilot.MIX:
        def worst(n):
            return min(float(r['worst_recall']) for r in stage
                       if r['scenario']==scenario and int(r['N'])==n)
        assert worst(20000)<.95<worst(40000)


def independent_bound(w,b,labels,m,cov,truth):
    # Evaluate each linear inequality in independent standard-normal
    # coordinates, using an explicit scalar normal tail.
    L=np.linalg.cholesky(cov)
    upper=0.
    for rival in np.flatnonzero(labels!=truth):
        losses=[]
        for correct in np.flatnonzero(labels==truth):
            diff=w[correct]-w[rival]
            gap=diff@m+b[correct]-b[rival]
            sd=np.linalg.norm(L.T@diff)
            losses.append(.5*erfc(gap/(sd*sqrt(2))))
        upper+=min(losses)
    return max(0.,1.-upper)


def test_independent_conditional_bounds_for_every_group():
    q=read_json('combined_clock_rule')
    w,b,labels=(np.array(q[k]) for k in ('coef','offset','group'))
    assert labels.tolist()==([0]*5+[2])*2+[1]
    truth=[0]*5+[2,1]
    with np.load(OUT/'clock_moments.npz',allow_pickle=False) as data:
        mu,v,lo=(data[k] for k in ('mean','cov','lower'))
        assert data['scenario'].tolist()==['reference','joint']
        assert int(data['cohort_size'])==40000
        assert mu.shape==(64,2,7,6) and v.shape==(64,2,6,6)
        assert lo.shape==(64,2,7)
        assert np.allclose(v,v.swapaxes(-1,-2))
        assert np.all(mu[:,:,-1]==0.)
        assert np.isfinite(lo).all() and lo.min()>=0 and lo.max()<=1
        for z,j,i in np.ndindex(lo.shape):
            lower=independent_bound(w,b,labels,mu[z,j,i],v[z,j],truth[i])
            assert abs(lo[z,j,i]-lower)<1.e-10
        # The rule takes only six observed features in either setting.
        expected=np.stack([(mu@w[labels==k].T+b[labels==k]).max(-1)
                           for k in (0,1,2)],-1)
        actual=pilot.score(validation.get_rule(),mu)
        assert np.allclose(expected,actual,atol=1.e-13)


def test_calendar_results_use_groups_as_independent_units():
    rows=read_csv('clock_bounds')
    stats=read_csv('clock_confirm')
    assert len(rows)==640 and len(stats)==10
    key=lambda row: (row['scenario'],float(row['h_days']))
    with np.load(OUT/'clock_moments.npz',allow_pickle=False) as data:
        lower,raw=data['lower'],data['raw_scores']
    assert raw.shape==(64,2,7,3)
    passes=lower.min(axis=(1,2))>.95
    for r in rows:
        k,h=key(r)
        z,j=int(r['block'])-1,pilot.MIX.index(k)
        assert np.allclose([float(r['lower_'+s]) for s in 'ABC'],
                           lower[z,j,[HS.index(h),6,5]],rtol=0.,atol=1.e-10)
        assert bool(int(r['pass_all_conditions']))==passes[z]
        assert float(r['max_shared_residual'])<1.e-8
    for r in stats:
        k,h=key(r)
        j=pilot.MIX.index(k)
        idx=[HS.index(h),6,5]
        assert int(r['groups'])==64 and int(r['noise_draws'])==2048
        assert int(r['all_scenarios_pass'])==int(passes.sum())
        assert abs(float(r['min_conditional_bound'])-lower[:,j,idx].min())<1.e-10
        if passes.all():
            assert abs(float(r['group_fraction_lower'])-.05**(1/64))<1.e-10
        pred=raw[:,j][:,idx].argmax(-1)
        assert abs(float(r['raw_three'])-(pred==np.arange(3)).mean())<1.e-10
        assert float(r['worst_recall'])>.95 and float(r['ac_accuracy'])>.97
        assert float(r['ac_auc'])>=.99

