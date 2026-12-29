"""Cross-layer numerical invariants, negative controls and offline integrity checks."""
from dataclasses import replace
import re
import numpy as np
import pandas as pd
import pytest
from observations import ROOT,DATA,OUT,OBS,SIM,BOUND
from circuit import Gear,simulate,policy,ensemble,ARMS,peak
from bridge import spread,cap,GAP,loadpath
from memory import GRAPH,auc,recover
from molecular.run import ps_peak

def read(x):
    return pd.read_csv(OUT/(x+'.csv'))

def test_trial_and_raw_provenance():
    for path in OUT.glob('*.csv'):
        x=pd.read_csv(path)
        assert len(x)>0 and set(x.evidence)<={SIM,OBS,BOUND},path.name
    assert (DATA/'2G-H.xlsx').read_bytes()[:2]==b'PK'
    assert len(pd.read_csv(DATA/'Fig5Data_PsVue_changes.csv'))==2959
    assert np.allclose(pd.read_csv(DATA/'clarity.csv').gap,[.067,.172,.228,.366,.390,.451])

def test_mouse_blocks_and_endpoints():
    x=read('mouse_activity')
    assert x.n.sum()==2524 and len(x)==27
    assert np.allclose(x.query("hour==48").groupby('arm')['median'].mean(),[17,19+1/3,1])
    z=read('ps_active').query("ps=='positive'")
    assert (z.active.sum(),z.n.sum())==(97,157)
    t=read('mouse_fate').query("quantile==0.9").iloc[0]
    assert (t.n_high,t.retained_high,t.n_mice,t.negative)==(910,543,11,11)
    assert np.allclose(read('mouse_electrical').query("genotype=='WT'").relative,[.29295,.56740,.81523],atol=1e-5)
    assert len(read('field_windows'))==5
    assert read('field_alignment').groupby('channel').apply(lambda t:t.loc[t.correlation.idxmax(),'offset_px']==0).all()

def test_optogenetic_context():
    d=read('roy_freezing').query("group=='AD'").set_index('panel')
    assert 8<d.loc['1w_off','freezing_pct_approx']<11
    assert 25<d.loc['1w_on','freezing_pct_approx']<29
    assert d.loc['1x','freezing_pct_approx']<d.loc['1v','freezing_pct_approx']

@pytest.mark.parametrize('name',ARMS)
def test_each_fast_model_conserves_contacts(name):
    v=simulate(policy(ensemble(16),name))
    assert np.max(np.abs(v['conservation']))<1e-10
    for k in ['healthy','quiet','hyper','lost_quiet','lost_hyper','retained','ps_peak']:
        assert np.min(v[k])>=0 and np.max(v[k])<=1

def test_sham_and_identifiability():
    assert simulate(policy(Gear(),'off'))['healthy']==1
    assert simulate(policy(Gear(),'sham'))==simulate()
    assert np.isclose(peak(.8,.45,1,1),ps_peak(.8,.45,1,1))
    w=read('end_to_end').query("hypothesis in ['local_availability','kinase','downstream']")
    assert len(w)==54 and w.groupby(['arm','RNA_bound']).gap79.nunique().max()==1
    assert np.ptp(read('activity_twins').total)==0 and np.ptp(read('activity_twins').retention_gain)>.2
    assert read('binding_twins').drive.min()<1<read('binding_twins').drive.max()

def test_rebound_can_disappear():
    a=Gear(hyper=0)
    assert simulate(policy(a,'block'))['excess']==0
    assert simulate(policy(Gear(),'block'))['excess']>simulate()['excess']
    assert np.isclose(simulate(Gear(scramble=0))['excess'],simulate(policy(Gear(),'block'))['excess'])
    assert abs(simulate(dt=.25)['healthy']-simulate()['healthy'])<.01

def test_connectome_and_dynamics():
    assert [len(g) for g in GRAPH.values()]==[68,18,78]
    for k,w in GRAPH.items():
        assert np.allclose(w.sum(1),1) and np.all(w>=0) and np.all(np.diag(w)==0)
        t=spread(k,simulate(),rep=0,months=72)
        assert np.allclose(t[:,2],t[0,2]) and np.all(np.diff(t[:,1])>0)
        assert np.allclose(t[:,1],spread(k,simulate(),rep=0,months=72)[:,1])
    a=spread('human',simulate(),feedback=False)
    b=spread('human',simulate(Gear(tau_gain=0)))
    assert np.allclose(a,b)

def test_memory_recovery():
    v=read('earlier_memory')
    assert np.allclose(v.fraction,[255/306,64/1917])
    t=read('memory_seeds')
    assert (t.restored<=t.eligible).all() and (t.harm<=t.n).all()
    assert np.all(t.query("method=='damage'").restored==0)
    assert np.all(t.accuracy.between(0,1))
    case,marks=recover(19300,'human',0.)
    assert all(r['eligible']==0 for r in case)
    assert np.isclose(auc([0,1],[.5,.5]),.5)
    assert np.isclose(auc([0,1],[0.,1.]),1.)

def test_bridges_and_residual_ceiling():
    v=read('linked_trials').query("arm=='clear'").set_index('week')
    assert np.isclose(v.loc[79,'gap'],.451)
    assert np.isclose(v.loc[27,'gap'],.626*GAP)
    assert np.isclose(cap(GAP,1,1),1) and np.isclose(cap(GAP,0,.7),GAP)
    assert np.isclose(loadpath(simulate()),1)
    assert np.isclose(cap(GAP,1,(.36-GAP)/(1-GAP)),.36)
    assert read('antibody_transfer').covered.sum()==3
    d=read('memory_limited_combo').query("graph=='human' & start_loss==.70")
    assert d.conditional.min()>=GAP-1e-9 and d.conditional.max()<=d.model_only.max()
    d=read('combo_sweep')
    assert len(d)==1024 and 0<d.feasible.sum()<1024 and d.loc[~d.feasible,'net'].isna().all()

def test_identical_clinical_outcomes():
    q=read('identical_endpoints')
    assert len(q)==4 and q.neural_loss.min()<0<q.neural_loss.max()
    assert np.allclose(q.clinical_gap,.451)
    assert np.allclose(q[['plaque','interstitial_fluid','glia','neuropil','soma']].sum(axis=1),4.077)

def test_artifacts():
    s=(ROOT/'lab.html').read_text()
    assert '##DATA##' not in s and not re.search(r'https?://|<script[^>]+src=|fetch\(',s)
    for path in (ROOT/'figures').glob('*.pdf'):
        assert path.read_bytes().startswith(b'%PDF')
        assert path.with_suffix('.png').read_bytes().startswith(b'\x89PNG')
    assert len(list((ROOT/'figures').glob('*.pdf')))==4

def test_persistent_activity_needs_extra_loop():
    t=read('feedback_stability')
    u=t[t.arm=='untreated'].set_index('beta')
    assert u.loc[.35,'max_real_per_hour']<0<u.loc[.4,'max_real_per_hour']
    assert u.loc[0,'excess_14d']<.01 and u.loc[.75,'excess_14d']>.10
    assert t[t.arm=='select'].max_real_per_hour.max()<0

def test_clocks_are_conditional():
    t=read('episode_clock').query('occupancy==0.01 and half_hours==1')
    assert 3000<t[t.decline==.06].episodes_per_loss.item()<3040
    assert 2480<t[t.decline==.072].episodes_per_loss.item()<2520
