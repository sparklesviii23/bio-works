"""Numerical checks for the baseline sensitivity analysis."""
import numpy as np
import pandas as pd
import pytest
from scipy import stats
from scipy.optimize import linprog, minimize
from tau_model import C,A,EC,EA,DATA,OUT,fit,H
from match import points,weights,extremes,adjusted,slope_search,X,Y
from hybrid import hybrid

def get(table):
    return pd.read_csv(OUT/(table+'.csv'))

def test_actual_arm_shapes():
    for index,name in [(4,'1N4R'),(5,'2N4R')]:
        c,a=[points(name,p) for p in ['5B','5C']]
        assert len(a)==4 and len(c)==index
        np.testing.assert_allclose([c.mean(),a.mean(),stats.sem(c),stats.sem(a)],
                                   [C[index],A[index],EC[index],EA[index]],atol=.04)

def test_welch():
    assert X+Y==pytest.approx(17.469427)
    z=adjusted(0)
    w=stats.ttest_ind_from_stats(A[5],EA[5]*2,4,A[4],EA[4]*2,4,equal_var=False)
    assert w.pvalue==pytest.approx(z['p2'])
    assert z['low']<0<adjusted(.5)['low']
    assert adjusted(-Y/X)['estimate']==pytest.approx(0)
    b=get('slope_summary').lower_zero_slope.item()
    assert abs(adjusted(b)['low'])<1e-8

def test_exposed_permutation():
    v=get('label_test')
    assert len(v)==70 and v.extreme.sum()==6
    np.testing.assert_allclose(np.sort(v.gap),-np.sort(v.gap)[::-1],atol=1.e-7)
    a,b=(points(n,'5C') for n in ('1N4R','2N4R'))
    p=stats.permutation_test([a,b],lambda x,y:x.mean()-y.mean(),vectorized=False,n_resamples=100).pvalue
    assert p==pytest.approx(v.extreme.mean())

def test_weights_all():
    r=get('control_weights')
    assert r.weight.min()>-1e-9
    for (t,o,f),g in r.groupby(['target','omitted_2N','form']):
        assert len(g)==4
        np.testing.assert_allclose([g.weight.sum(),g.weight@g.control],[1,t],atol=1e-7)
    assert weights([1.,2.,3.,5.],6.) is None

@pytest.mark.parametrize('t',[58.,59.,59.5,60.,62.])
def test_weight_solver(t):
    x=points('1N4R','5B')
    y=points('1N4R','5C')
    w=weights(x,t)
    opt=minimize(lambda a:a@a,np.ones(4)/4,method='SLSQP',bounds=[(0,1)]*4,
                 constraints=[{'type':'eq','fun':lambda a:a.sum()-1},{'type':'eq','fun':lambda a:a@x-t}],
                 options={'ftol':1.e-12})
    assert opt.success and w@w==pytest.approx(opt.fun,abs=1e-8)
    lp=linprog(y,A_eq=np.array([np.ones(4),x]),b_eq=[1.,t])
    assert min(v@y for v in extremes(x,t))==pytest.approx(lp.fun)

def test_assignments():
    g=get('hypothetical_links')
    z=get('proxy_ranges').set_index('target')
    for t,n in [(59,2880),(59.5,2880),(60,2304)]:
        v=g[g.target==t]
        assert len(v)==n and len(v.drop_duplicates())==n
        assert v.gap.min()==pytest.approx(z.loc[t,'min_gap'])
        assert v.gap.max()==pytest.approx(z.loc[t,'max_gap'])
        assert z.loc[t,'unrestricted_low']<0
    assert z.loc[59.5,'min_gap']<0<z.loc[59,'min_gap']
    w=get('extreme_examples')
    for (t,o,e),r in w.groupby(['target','omitted_2N','case']):
        s=r[r.form=='1N4R'];q=r[r.form=='2N4R']
        np.testing.assert_allclose([s.weight@s.hypothetical_proxy,q.weight@q.hypothetical_proxy],[t,t])
        assert q.weight@q.assigned_outcome-s.weight@s.assigned_outcome==pytest.approx(r.contrast.iloc[0])

def test_model_training():
    for ix in [[0,1,2,3],[0,1,2,3,6],[0,1,2,3,6,7]]:
        b,cost=slope_search(C,A,ix,np.linspace(0,1,201))
        m=fit('H4_baseline',idx=ix)
        assert abs(b[0]-(1-m['k']))<.0026
        assert cost[0]>=m['rss']-1.e-9
        perturbed=A.copy();perturbed[4:6]+=[12,-12]
        assert hybrid(ix,'free',obs=perturbed)['gap60']==pytest.approx(hybrid(ix,'free')['gap60'])

def test_hybrid():
    z=get('hybrid')
    for _,rows in z.groupby(['rule','held_pair']):
        x=rows.set_index('model')
        assert x.loc['free','rss']<=x.loc['common','rss']+1e-7
        assert x.loc['common','rss']<=x.loc['baseline','rss']+1e-7
        assert x.loc['baseline','gap60']==0
    assert z.query("rule=='WT_rescues' and held_pair and model=='free'").gap60.item()<1.e-6
    assert z.query("rule=='WT_rescues' and not held_pair and model=='free'").gap60.item()==pytest.approx(9.3708,abs=.001)

def test_original_simulator():
    x=get('simulator')
    for _,v in x[x.model.isin(H)].groupby(['rule','held_pair','target']):
        assert np.ptp(v.simulated_gap)<1.e-5
    assert x[x.model.str.startswith('H4')].simulated_gap.abs().max()<1.e-9
    assert x.query("model=='H1_access' and rule=='all' and not held_pair and target==60").simulated_gap.item()==pytest.approx(15.3331,abs=.001)

def test_evidence():
    for path in [*DATA.glob('*.csv'),*OUT.glob('*.csv')]:
        assert set(pd.read_csv(path).evidence)<={'[INFERRED BOUND]','[IN-SILICO SIMULATION]','[OBSERVED HUMAN NEURON]','[OBSERVED BIOCHEMISTRY]'}
