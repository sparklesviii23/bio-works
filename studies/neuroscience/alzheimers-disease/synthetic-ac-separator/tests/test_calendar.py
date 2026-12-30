"""Independent least-squares and sensitivity audits for shared calendar errors."""
import numpy as np
from lab import digital as d, calendar_error as ce, calendar_balance as cb, memory_pair as mp
from lab.config import read_csv

def test_reverse_precision_and_calendar_design_against_dense_solve():
    g=np.random.default_rng(5151)
    n,m,k=14,32,5
    t=np.sort(g.integers(0,49,(n,m)))
    ok=g.random(t.shape)>.13
    x=g.normal(size=(n,m,k))
    z=ce.inverse_times(t,ok,x)
    w=ce.sensitivity(t,ok,x)
    assert np.max(abs(w[~ok]))==0.
    for i,seen in enumerate(ok):
        cov=d.covariance(t[i,seen])
        direct=np.linalg.solve(cov,x[i,seen])
        assert np.allclose(z[i,seen],direct)
        U=d.nuisance(t[i,seen]+.5)
        V=np.linalg.solve(cov,U)
        sol=direct-V@np.linalg.solve(U.T@V,U.T@direct)
        assert np.max(abs(sol-w[i,seen]))<1.e-8
    idx=t+g.integers(0,9,(n,1))
    total=idx.max()+2
    adj=cb.balance(t,ok,idx,total,w)
    day=np.eye(total)[idx[ok]]
    person=np.einsum('ijk,il->ijlk',d.nuisance(t+.5),np.eye(n)).reshape(n,m,n*3)[ok]
    X=np.column_stack([day,person])
    ref=w[ok]-X@np.linalg.pinv(X)@w[ok]
    assert np.max(abs(adj[ok]-ref))<1.e-7
    assert np.max(abs(adj[~ok]))<1.e-10
    assert np.max(abs(X.T@adj[ok]))<1.e-7
    assert np.max(abs(cb.balance(t,ok,idx,total,adj)-adj))<1.e-7
    b=g.normal(size=total)*1.e4
    before=np.einsum('ij,ijk->k',x[:,:,1],adj)
    after=np.einsum('ij,ijk->k',x[:,:,1]+b[idx],adj)
    assert np.max(abs(before-after))<1.e-6
    c=cb.exact_covariance(t,adj)
    for i,seen in enumerate(ok):
        q=adj[i,seen]
        assert np.allclose(q.T@d.covariance(t[i,seen])@q,c[i],atol=1.e-9)

def test_day_error_radius_and_covariance():
    from lab.digital_read import frozen
    rule=frozen()
    mu,cov,weights=ce.project(229020,400)
    mu=np.concatenate([mu/400,np.zeros((1,d.K))])
    for span,v in weights.items():
        w=v/400
        assert np.max(abs(w.sum(0)))<1.e-9
        val,h=ce.safe_radius(mu,w,rule)
        assert val>0 and h in d.HS
        mat=ce.shock_covariance(w,16.)
        assert np.linalg.eigvalsh(mat)[0]>-1.e-10
        assert np.allclose(ce.shock_covariance(w,0),w.T@w)
        slopes=(rule.coef[:-2]-rule.coef[-2])@w.T
        s=rule.predict(mu)[-2]
        slack=s[-2]-s[:-2]-.999*val*np.abs(slopes).sum(1)
        assert min(slack)>0
    assert min(np.linalg.eigvalsh(cov))>=0

def test_same_day_pair_replay_cancels_even_large_arbitrary_shocks():
    data=mp.readings(155300,n=64)
    g=np.random.default_rng(3751)
    for delta in [0,42,56]:
        clean=mp.compare(data,delta)
        bias=g.standard_t(3,size=(32,data[0].shape[1]-delta))*1000.
        noisy=mp.compare(data,delta,bias=bias)
        assert np.max(abs(clean.direct-noisy.direct))<1.e-7
        assert np.array_equal(clean.visits,noisy.visits)
        assert 0<np.mean(clean.visits)<500

def test_repeated_decisions_and_failure_cases():
    pair=read_csv('memory_pair')
    assert len(pair)==30 and all(int(t['N'])==2*int(t['pairs']) for t in pair)
    a=[t for t in pair if t['scenario']=='reference' and t['N']=='40000']
    assert min(float(t['worst_recall']) for t in a)>.95
    assert min(float(t['worst_recall']) for t in pair if t['scenario']=='joint' and t['N']=='64000')<.7
    x=read_csv('balanced_confirmation')
    assert len(x)==15
    assert max(float(t['maximum_shift_residual']) for t in x)<1.e-8
    got={(t['scenario'],t['start_days'],t['h_days']):t for t in x}
    assert max(float(t['min_conditional_bound']) for t in x if t['start_days']=='1')<.9
    assert min(float(t['min_conditional_bound']) for t in x
        if t['scenario']=='reference' and t['start_days']=='196')>.95
    assert float(got['joint','196','90']['recall_A'])<.8
    shocks=read_csv('calendar_errors')
    assert len(shocks)==200
    assert len(read_csv('calendar_radius'))==16
    assert len(set(t['ac_accuracy'] for t in shocks if t['shared_day_sd']=='0' and t['h_days']=='3.5'))==1
    assert len(read_csv('bracket_ablation'))==300
    seq=[t for t in read_csv('bracket_ablation') if t['windows']=='three' and t['N']=='2048'
        and t['h_days']=='3.5' and t['span']=='3' and t['return_hour']=='1' and t['return_end']=='1']
    assert len(seq)==3 and len(set(t['A_negative'] for t in seq))==1
    assert all(int(z['gained'])-int(z['lost'])==round(int(z['groups'])*float(z['paired_difference'])) for z in seq)

