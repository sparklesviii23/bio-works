"""Falsification tests for the drift-corrected three-window sign."""
from itertools import product
import numpy as np
from lab.config import read_csv,LABEL,ROOT,Scenario
from lab import bracket as b,bracket_read as ref

def example(n=1024,sc=Scenario(),sub=1):
    return b.prep(sc,n,229014,sub=sub)

def test_ordered_falls_bound_all_intermediate_nodes():
    for sub in (1,2,4):
        st=example(256,b.ALL['joint'][0],sub)
        t,keep,y,_,_=b.observe(st,b.LOCKED)
        k=st.e.loc
        for i in np.flatnonzero(keep):
            indices=(np.floor(t[i]).astype(int)-b.START)*len(st.e.dt)+k
            a,c,r,s,e,f=indices
            r-=sub
            z=st.e.conc[:,i]
            assert min(z[r+1:s+1])>=z[s+1]
            assert max(z[a+1:c+1])<=z[a]
            assert max(z[e+1:f+1])<=z[e]
            assert z[s+1]>=max(z[a],z[e])
        assert keep.sum()>60
        w=b.coefficients(t,.75)
        z=np.einsum('hnk,nk->hn',y,w)
        assert np.min(z[-1,keep])>=-1.e-6
        assert np.max(z[:-1,keep].mean(1))<-.15

def test_contrast_removes_each_affine_trend_at_every_corner():
    st=example()
    t,ok,y,*_=b.measured(st)
    g=np.random.default_rng(1160)
    for lag in list(product((.5,1.),repeat=3))+[(.55,.72,.90)]:
        w=b.coefficients(t,lag)
        assert np.abs(w.sum(1)).max()<1.e-14
        assert np.abs((t*w).sum(1)).max()<1.e-11
        x=y+g.normal(size=(1,len(t),1))*100+t*g.normal(size=(1,len(t),1))*10.
        assert np.max(abs(np.einsum('hnk,nk->hn',x-y,w)))<1.e-9
        z=np.array([ref.contrast(r,q,lag) for r,q in zip(t,y[0])])
        assert np.max(abs(z-(w*y[0]).sum(1)))<1.e-11
    m=b.decide(t,ok,y,(128,),extra=True)
    again=b.decide(t,ok,y+.3*t/180,(128,),extra=True)
    for j in m:
        assert np.array_equal(m[j][0],again[j][0])
        assert np.allclose(m[j][1],again[j][1])

def test_entire_calibration_box_contained_by_corner_tests():
    st=example()
    t,ok,y,*_=b.measured(st)
    z=b.corners(t,y,(.5,1.))
    certified=b.evidence(z,ok,128)
    separate=b.evidence(np.stack([z.min(0),z.max(0)]),ok,128)
    assert np.all(separate<=certified+1.e-10)
    r=np.random.default_rng(187)
    for lag in r.uniform(.5,1.,size=(60,3)):
        raw=(y*b.coefficients(t,lag)).sum(-1)
        assert np.min(raw-z.min(0))>=-1.e-10
        assert np.min(z.max(0)-raw)>=-1.e-10
        assert np.min(b.evidence(raw[None],ok,128)-certified)>=-1.e-9

def test_product_calibration_by_exhaustive_noise_signs():
    # A deliberately extreme distribution hits the bound closely for 8
    # fair observations. Enumerate at every sign, with arbitrary magnitudes.
    for n in (4,8,11):
        z=np.array(list(product([-1.,1.],repeat=n)))
        d=z*np.linspace(60,200,n)
        for u in (0.,5.,90.):
            e=np.exp(np.log(2)-np.logaddexp(0.,(d+u)/4.)).prod(-1)
            assert e.mean()<=1.+1.e-12
            assert np.mean(e>=200.)<=.005
            if u==0:
                assert np.isclose(e.mean(),1.)
                if n==8:assert np.mean(e>=200.)==1./256

def test_six_observable_fields_only_reader():
    from math import isclose
    tab=read_csv('bracket_example',ROOT/'charts')
    assert len(tab)==4096 and all(q['label']==LABEL for q in tab)
    for k in ref.CHANNELS:
        assert len(ref.unpack(tab,k))==1787
        for v in ref.VISITS:
            assert all(bool(r[k+'_'+v])==bool(r[v]) for r in tab)
    data=list(ref.replay())
    index=read_csv('bracket_replay')
    assert len(data)==len(index)==14
    for r,q in zip(data,index):
        assert r['result']==q['result'] and str(r['eligible'])==q['eligible']
        assert isclose(float(q['min_log_drop']),r['min_log_drop'],abs_tol=1.e-8)
        assert isclose(float(q['min_log_rise']),r['min_log_rise'],abs_tol=1.e-8)

def test_bracket_stress_and_confirmation():
    rows=read_csv('bracket_search')
    assert len(rows)==len(b.CANDIDATES)==810
    assert tuple(int(rows[0][k]) for k in ('start','span','return_hour','return_end'))==b.LOCKED
    assert all(abs(min(float(r[k+'_objective']) for k in b.CONDITIONS)-float(r['criterion']))<1e-10
                 for r in rows)
    confirm=read_csv('bracket_confirmation')
    assert len(confirm)==4*3*6*5
    main=[r for r in confirm if r['simultaneous_min_lower']]
    assert len(main)==40
    assert all(b.CONFIRM[r['method']]==int(r['N']) for r in main)
    assert all(int(r['groups'])*int(r['N'])==4194304 for r in main)
    assert min(float(r['simultaneous_min_lower']) for r in main)>.95
    attacks=read_csv('bracket_stress')
    s={(r['scenario'],r['method'],r['N'],r['h_days']):r for r in attacks}
    for r in attacks:
        if r['scenario'] in ('up','down','joint_up'):
            base='joint' if r['scenario']=='joint_up' else 'reference'
            x=s[base,r['method'],r['N'],r['h_days']]
            assert all(r[j]==x[j] for j in ('A_negative','B_middle','C_positive','C_called_A','ac_forced'))
        if r['scenario']=='all_residual':
            assert float(r['ac_forced'])==.5 and abs(float(r['three_pattern_accuracy'])-1/3)<1.e-10
    assert float(s['batch1','shared10','4096','3.5']['B_middle'])<.5
    assert float(s['outside','shared10','4096','3.5']['C_called_A'])>.90

