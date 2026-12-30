"""Independent checks for the sensor-free analysis, including a dense GLS calculation."""
import numpy as np
from scipy.special import ndtr
from lab.config import read_csv,LABEL,Scenario
from lab import digital as d, digital_read as dr
from lab.biology import people,exposure
from lab.observations import panel

def test_innovation_covariance_with_missing_and_repeated_times():
    gen=np.random.default_rng(4512)
    t=np.sort(gen.integers(-28,50,(20,25)))
    mask=gen.random(t.shape)>.25
    z=gen.normal(size=(20,25,7))
    a=np.concatenate([d.nuisance(t+.5),z],axis=-1)
    g=d.whitened_gram(t,mask,a)
    ans=d.schur(g)
    for i,ok in enumerate(mask):
        s=d.covariance(t[i,ok])
        white=np.linalg.solve(np.linalg.cholesky(s),a[i,ok])
        assert np.allclose(g[i],white.T@white,atol=1.e-10)
        q=np.linalg.qr(white[:,:3])[0]
        u=white[:,3:]-q@(q.T@white[:,3:])
        assert np.allclose(ans[i],u.T@u,atol=1.e-9)
    # Arbitrary missing values carry zero weight.
    a[~mask]=1000.
    assert np.allclose(g,d.whitened_gram(t,mask,a))

def test_exact_projected_noise_and_raw_chart_reconstruction():
    sc=Scenario()
    n=48
    seed=1000333
    plan=d.repeated(56,0)
    p=people(n,seed,sc)
    e=exposure(p,plan,sc)
    v=panel(e,d.calendar(plan),'digital')
    arr=d.generate(n,seed,plan,raw=True)
    truth=d.templates(e,v.date)
    x=d.templates(d.population(e),v.date)
    for i in [3,20,45]:
        ok=v.seen[i]
        t=v.date[i,ok]+.5
        w=np.linalg.cholesky(d.covariance(t))
        z0=np.linalg.solve(w,np.column_stack([d.nuisance(t),x[i,ok],truth[i,ok]]))
        q=np.linalg.qr(z0[:,:3])[0]
        z=z0[:,3:]-q@(q.T@z0[:,3:])
        k=d.K
        sd=d.DIGITAL*p.variability[i]
        assert np.allclose(arr.var[i],(z[:,:k].T@z[:,:k])*sd**2,atol=1e-8)
        assert np.allclose(arr.mu[i],z[:,k:].T@z[:,:k],atol=1e-8)
        assert np.allclose(arr.oracle[i],np.sum((z0[:,3+k:-1]-z0[:,[-1]])**2,axis=0)/sd**2,atol=1e-8)
        assert np.all(arr.oracle[i]+1.e-10>=arr.residual[i])
        y=v.base[i,ok]+v.white[i,ok]*d.DIGITAL+truth[i,ok,0]
        events=e.schedule.delivered[~e.schedule.skipped[:,i],i]
        obs=dr.read_observations(t,y,events)
        assert np.allclose(arr.mu[i,0]+arr.direct[i],obs,atol=1.e-8)
        altered=dr.read_observations(t[::-1],(y+30.-.18*t+4*np.exp(-t/21))[::-1],events)
        assert np.allclose(obs,altered,atol=1.e-8)

def test_profiled_data_use_recorded_events_only():
    # Keep the pulses and change the synthetic truth behind them.
    n=50
    p=people(n,93809,Scenario())
    plan=d.repeated(56,0)
    e=exposure(p,plan,Scenario())
    v=panel(e,d.calendar(plan),'digital')
    x=d.templates(d.population(e),v.date)
    e.p.response[:]=100.
    e.p.cl[:]=100.
    e.p.timefactor[:]=100.
    e.p.potency[:]=100.
    e.a[:]=0.
    assert np.array_equal(x,d.templates(d.population(e),v.date))

def test_saved_raw_charts_and_group_features():
    with np.load(dr.ARCHIVE,allow_pickle=False) as t:
        assert str(t['label'])==LABEL
        assert t['projected'].shape==(20000,7,6)
        assert t['raw_digital'].shape==(10,575,7)
        assert np.array_equal(np.isnan(t['raw_digital']),np.broadcast_to(
             np.isnan(t['raw_times'])[:,:,None],t['raw_digital'].shape))
        for i,j in [(0,0),(2,5),(9,6)]:
            x=dr.read_observations(t['raw_times'][i],t['raw_digital'][i,:,j],t['raw_events'][i])
            assert np.max(abs(x-t['projected'][i,j]))<1e-8
    for q,r in zip(dr.replay(),read_csv('digital_replay'),strict=True):
        assert q['decision']==r['decision']
        for k in ('A_score','B_score','C_score'):
            assert abs(float(q[k])-float(r[k]))<1.e-7

def test_noise_bound_and_zero_signal():
    rows=read_csv('digital_ceiling')
    assert len(rows)==180
    for r in rows:
        n=int(r['N'])
        assert float(r['projected_bound'])<=float(r['oracle_bound'])+1e-10
        assert np.isclose(float(r['oracle_bound']),ndtr(np.sqrt(n*float(r['mean_oracle_d2']))/2))
        if n==128 and float(r['h_days'])==3.5:assert float(r['oracle_bound'])<.62
    for r in read_csv('digital_stress'):
        if r['scenario']=='no_signal':
            for prefix in ('','direction_'):
                assert float(r[prefix+'ac_accuracy'])==.5
                assert abs(float(r[prefix+'three_accuracy'])-1./3)<1e-9

def test_fixed_digital_confirmation():
    screen=read_csv('digital_search')
    assert len(screen)==40
    assert (int(screen[0]['gap']),int(screen[0]['short']))==d.LOCK
    assert max(float(s['minimum']) for s in screen)==float(screen[0]['minimum'])
    rows=read_csv('digital_confirmation')
    assert len(rows)==30
    groups=read_csv('digital_conditional')
    assert len(groups)==500
    assert all(0<=float(z['AC_lower'])<=float(z['oracle_AC'])+1.e-9 for z in groups)
    primary=[r for r in rows if int(r['N'])==d.PRIMARY]
    assert len(primary)==5
    for row in primary:
        same=[g for g in groups if g['h_days']==row['h_days']]
        lo=min(float(g[k+'_lower']) for g in same for k in ('A','B','C'))
        assert np.isclose(lo,float(row['max_rule_min_bound']))
        assert int(row['groups'])==len(same)==100
        assert int(row['conditional_draws'])==512
        assert float(row['ac_accuracy'])>.95 and float(row['three_accuracy'])>.95
        assert float(row['worst_recall'])>.95
        assert float(row['mean_AC_lower'])<=float(row['mean_projected_oracle'])+1.e-8

