"""Falsification and cross-implementation checks on the two-window experiment."""
import numpy as np
from scipy.stats import binom,beta
from lab.config import read_csv,ROOT,LABEL,HS,viewer_cache
from lab import ordered as o, order_read as raw
from lab.biology import LN2

def test_filter_cancellation_any_monotone_curve():
    # Unrelated sensor start values, heterogeneous response, irregular grids
    # and unequal measurement speeds. No biological simulator used.
    g=np.random.default_rng(7633)
    n=8192
    threshold=g.uniform(-2,3,(n,1))
    first=threshold-g.exponential(1,(n,10))
    second=threshold+g.exponential(1,(n,10))
    cut=g.normal(size=(n,1,7))
    w=g.exponential(1,(n,1,7))
    w[::17]=0.
    gain=g.lognormal(size=(n,1))
    offset=g.normal(size=(n,1))
    def instrument(x):
        y=offset+gain*((x[:,:,None]>=cut)*w).sum(axis=2)
        d=g.uniform(.001,.6,x.shape)
        rate=LN2/g.uniform(.05,10,(n,))
        a=g.normal(0,12,n)
        z=a
        for u,dt in zip(y.T,d.T):
            p=np.exp(-rate*dt)
            z=p*z+(1-p)*u
        b=np.exp(-rate*d.sum(1))
        return (z-b*a)/(1-b)
    diff=instrument(second)-instrument(first)
    assert np.min(diff)>-1.e-10
    assert np.max(abs(diff[::17]))<1.e-10
    assert np.mean(diff>0.1)>.75

def test_concentration_reporting_and_input_extrema():
    a=o.study(440004,1024,half=(3.5,))
    t=o.intervals(a,o.LOCKED)
    ok=o.screen_dates(a,t)
    assert .6<ok.mean()<.8
    for i in np.flatnonzero(ok):
        ja,jb,jc,jd=(t[i]-o.START)*len(a.e.dt)+a.e.loc
        E=a.e.conc[ja+1:jb+1,i]
        R=a.e.conc[jc+1:jd+1,i]
        assert E.max()<=a.e.conc[ja,i]<=a.e.conc[jd,i]<=R.min()
        assert np.all(np.diff(E)<=0) and np.all(np.diff(R)<=0)
    # Adversarial reports, each at the allowed endpoint.
    a.chemistry[:,0]=-1
    a.chemistry[:,1]=1
    for e in [0,.10,.25,.45]:
        selected=o.screen_dates(a,t,e)
        assert np.all(selected[ok])
        assert o.signals(a,t,o.coeff(t,.75))[-1,selected].min()>=-1.e-6

def test_carryover_intervals_are_tight_at_corners_and_nested():
    g=np.random.default_rng(9940)
    y=g.normal(size=(3,101,4))
    t=np.array([13,17,90,93])+g.integers(-1,2,size=(101,4))
    def corrected(x,z,span,tau):
        return z if tau==0 else z+(z-x)/np.expm1(span*LN2/tau)
    for lower,upper in [(0,1.5),(.50,1.),(.75,.75)]:
        lo,hi=o.envelope(y,t,lower,upper)
        d=[corrected(y[...,2],y[...,3],t[:,3]-t[:,2],s)-
           corrected(y[...,0],y[...,1],t[:,1]-t[:,0],r)
           for s in (lower,upper) for r in (lower,upper)]
        assert np.allclose(lo,np.min(d,axis=0)) and np.allclose(hi,np.max(d,axis=0))
        v=o.envelope(y,t,.75,.75)[0]
        assert (lo<=v+1.e-12).all() and (hi>=v-1.e-12).all()
        lv,hv=o.envelope(y+g.normal(size=(1,101,1)),t,lower,upper)
        assert np.allclose(lv,lo) and np.allclose(hv,hi)

def test_replay_with_exact_integer_tails_and_unobserved_fields():
    r=read_csv('ordered_example',ROOT/'charts')
    assert len(r)==1024 and all(t['label']==LABEL for t in r)
    assert len(set(q['record'] for q in r))==1024
    for row in r:
        for i,k in enumerate(raw.WINDOWS):
            assert all(bool(row[k])==bool(row[f'{c}_{k}']) for c in raw.EXAMPLES)
        assert bool(row['early_bound'])==bool(row['early_start'])
        assert bool(row['return_bound'])==bool(row['return_end'])
    replay=read_csv('order_replay')
    assert len(replay)==28
    for row in replay:
        result=raw.signed_counts(raw.records(r,row['channel']),float(row['band']))
        assert all(str(y)==row[k] for k,y in result.items())
        assert result['eligible']==689 and result['cutoff']==379
    k=o.cuts(4096)
    for i in [0,1,2,7,8,66,100,147,233,355,689,1023,1024]:
        assert k[i]==raw.integer_cut(i)
    assert np.all(binom.sf(k-1,np.arange(len(k)),.5)<=.005+1.e-14)
    assert viewer_cache()['ordered']==raw.viewer()

def test_confirmation_and_alias():
    r=read_csv('order_search')
    assert len(r)==1064
    assert tuple(int(r[0][k]) for k in ('start','duration','return_begin','return_end'))==o.LOCKED
    assert max(float(t['objective']) for t in r)==float(r[0]['objective'])
    tab=read_csv('order_confirmation')
    assert len(tab)==len(HS)*len(o.BUDGET)
    for row in tab:
        if row['N']!='1024':
            assert not row['simultaneous_min_lower']
            continue
        assert int(row['groups'])==4096 and float(row['C_called_A'])==0.
        assert float(row['three_pattern_accuracy'])>.99
        k=round(float(row['worst_pattern_recall'])*4096)
        bound=beta.ppf(.05/15,k,4096-k+1)
        assert .975<bound<.99 and abs(bound-float(row['simultaneous_min_lower']))<1e-10
    test=read_csv('order_stress')
    for s in test:
        if s['scenario']=='response_copies_A':
            assert s['true_mean_A']==s['true_mean_C']
            assert s['C_called_A']==s['A_negative'] and s['C_positive']==s['A_called_C']
            assert float(s['ac_forced'])==float(s['ac_auc'])==.5
    def worst(key,metric):
        return min(float(u[metric]) for u in test if u['scenario']==key and u['N']=='1024')
    assert worst('band_75','A_negative')<.05
    assert worst('four_hill','A_negative')>.95
    assert worst('joint','A_negative')<.4
    assert worst('lag3_wrong','C_called_A')>.05

