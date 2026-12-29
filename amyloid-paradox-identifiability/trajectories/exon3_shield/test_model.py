"""Numerical, extraction, inference and conservation checks."""
import numpy as np
import pandas as pd
import pytest
from scipy.integrate import solve_ivp
from scipy.optimize import minimize_scalar
from scipy.stats import t
from model import (ROOT, DATA, OUT, H, C, A, EC, EA, P, KD, LN2, fit, mapping, pulse,
                   bound, local_for, trajectory, endpoint, factors, BOUND, SIM)
from brain import regions, anchors, mixture

def read(n):
    return pd.read_csv(OUT/(n+'.csv'))

def test_human_points():
    assert len(pd.read_csv(DATA/'symbols.csv'))==91
    x=read('audit')
    assert x['count'].sum()==91
    assert x.query("form=='2N4R' and condition=='control'")['count'].item()==5
    assert x[['delta','se_delta']].abs().max().max()<.04
    m=read('omissions').gap_pp
    assert len(m)==320 and (m>0).all()
    np.testing.assert_allclose([m.min(),m.max()],[7.545167,25.698951],atol=1e-5)

def test_contrasts():
    d=read('contrasts').set_index('contrast')
    assert d.loc['gap_4R','pp']==pytest.approx(17.469427)
    assert d.loc['gap_4R','se']==pytest.approx(np.linalg.norm(np.r_[EA[4:6],EC[4:6]]))
    assert d.loc['interaction','pp']==pytest.approx(d.loc['gap_4R','pp']-d.loc['gap_3R','pp'])
    assert d.loc['gap_4R','low']>0 and d.loc['gap_3R','low']<0
    assert np.isclose(d.loc['gap_4R','p_welch'],2*t.sf(17.469427/d.loc['gap_4R','se'],d.loc['gap_4R','df']))

def test_fyn_chemistry():
    for kd in (1.4,KD,37.6):
        T=np.geomspace(.01,10,20)
        F=T[::-1]
        z=bound(T,F,kd)
        assert np.all((z>=0)&(z<=np.minimum(T,F)))
        np.testing.assert_allclose((T-z)*(F-z),kd*z)
        for s in [0,.03,.7,1]:
            np.testing.assert_allclose(bound(T*local_for(s,T,F,kd),F,kd),s*z,atol=1e-12)

def test_solution():
    rates=np.array([0.,.0004,.01,.16,1.0])
    def ode(t,x):
        return rates*pulse(t)*(1-x)-LN2*x/120
    x=solve_ivp(ode,[0,60],np.zeros(len(rates)),atol=1e-12,rtol=1e-10,max_step=.05)
    np.testing.assert_allclose(endpoint(rates),x.y[:,-1],atol=3e-6)
    assert np.all(np.diff(endpoint(rates))>0)
    assert np.all((x.y>=0)&(x.y<=1))

def test_independent_profile():
    r=fit(H[0]);m,q,_=mapping(H[0],r['g'],r['k'],r['s'])
    def chi(i,b):
        return ((b-C[i])/EC[i])**2+((m[i]*b+q[i]-A[i])/EA[i])**2
    z=[minimize_scalar(lambda b:chi(i,b),bounds=(0,100),method='bounded') for i in range(8)]
    np.testing.assert_allclose([v.x for v in z],r['latent_C'],atol=1e-5)
    assert sum(v.fun for v in z)==pytest.approx(r['rss'])

def test_equivalence():
    rng=np.random.default_rng(42)
    for _ in range(60):
        s,t,f,kd=rng.uniform(size=4)
        rates=[np.prod(np.array(factors(h,s,t+.01,f+.01,kd+.1))[[0,1,3]]) for h in H]
        np.testing.assert_allclose(rates,s,atol=1e-12)
    z=read('traces').query('s<0.1').pivot(index='minute',columns='model',values='extra_pp')
    assert np.max(np.ptp(z.to_numpy(),axis=1))<1e-8
    assert list(read('ranks')['rank'])==[1,2,3,3]
    assert np.ptp([fit(h)['rss'] for h in H])<1e-8

def test_clamps_and_time():
    r=read('rescue_test').query('match_basal_gate==True')
    for h in H:
        z=r[r.model==h].set_index('restored').gap_pp
        assert z[h.split('_')[1]]==0 and z['none']>10
        assert (z==0).sum()==1
    assert (r[r.model=='H4_baseline'].gap_pp==0).all()
    v=read('traces').query('s==0.25')
    assert np.ptp(v.query('minute==60').extra_pp)<1e-6
    assert np.ptp(v.query('minute==1').phospho_per_tau)>.5
    assert np.allclose(read('saturation').achieved,fit(H[0])['s'])

def test_models_and_holdout():
    r=read('background')
    v=r.query("scope=='separate_KO'").set_index('model')
    assert abs(v.loc['H1_access','rss']-v.loc['H4_baseline','rss'])<.1
    assert v.loc['H4_baseline','cv7']<v.loc['H1_access','cv7']
    ix=np.delete(np.arange(8),4)
    a=A.copy();a[4]+=30.
    assert fit(H[0],idx=ix,a=a)['loss'][4]==pytest.approx(fit(H[0],idx=ix)['loss'][4])
    assert fit(H[0],idx=ix)['loss'][4]==pytest.approx(6.516,abs=.002)
    v=read('profiles').query('ratio==1').set_index('case')
    assert v.loc['primary','delta']>3.84>v.loc['sorting','delta']
    assert v.loc['twice_variance','delta']==pytest.approx(v.loc['primary','delta']/2)
    assert read('baseline_grid')['all'].min()==pytest.approx(fit('H4_unbounded')['rss'],abs=.001)

def test_bulk():
    m=regions()
    assert len(m)==13
    np.testing.assert_allclose(m.f0+m.f1+m.f2,1)
    assert m.loc['Brain_Cortex','f2']==pytest.approx(9/200)
    assert m.loc['Brain_Hippocampus','f2']==pytest.approx(2/99)
    assert m.loc['Brain_Cerebellum','f2']==pytest.approx(12/209)
    assert m.loc['Brain_Frontal_Cortex_BA9','four']==pytest.approx(71/180)
    assert m.loc['Brain_Spinal_cord_cervical_c-1','f2_alt']>0
    assert len(pd.read_csv(DATA/'junctions.csv').junctionId.unique())==7

@pytest.mark.parametrize('case',['exchange','all_ratios','from_zero','4R_only','3R_only'])
def test_haplotype_conservation(case):
    for name,w in anchors():
        aa,bb=mixture(w,np.array([1.19,1.03,1.96]),.2,case)
        np.testing.assert_allclose(aa.sum(axis=1),bb.sum(axis=1))
        assert np.isclose(bb.sum(),1) and np.min(bb)>=0 and np.min(aa)>=0
        if case in ['exchange','all_ratios']:
            np.testing.assert_allclose((bb[:,2]/bb[:,1])/(aa[:,2]/aa[:,1]),1.96/1.03)
        if case=='from_zero':
            np.testing.assert_allclose(aa[:,1],bb[:,1])
        same=mixture(w,np.ones(3),.2,case)
        np.testing.assert_allclose(*same)

def test_haplotype_predictions():
    f=read('brain_effects')
    x=f.query("area=='BA46' and anchor=='Frontal_Cortex_BA9' and case=='exchange' and q==0.2").set_index('model')
    np.testing.assert_allclose(x.loc[H,'one_copy_pp'],-.13541289,atol=1e-6)
    assert x.loc['H4_baseline','one_copy_pp']==0
    assert x.loc['raw_drops','one_copy_pp']==pytest.approx(-.103116)
    assert read('risk_bridge').relative_to_AD.iloc[1]==pytest.approx(np.log(.2)/np.log(.94))

def test_package():
    for base in [OUT,DATA]:
        for table in base.glob('*.csv'):
            v=pd.read_csv(table)
            assert len(v)>0 and set(v.evidence)<={SIM,BOUND,'[OBSERVED HUMAN BRAIN]','[OBSERVED HUMAN NEURON]','[OBSERVED BIOCHEMISTRY]'}
    assert len(list((ROOT/'figures').glob('*.png')))==3
    assert len(list((ROOT/'figures').glob('*.svg')))==3
