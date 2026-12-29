"""Clinical units, sham controls, identifiability and data consistency."""
import numpy as np
import pandas as pd
from . import run


def result(name):
    return pd.read_csv(run.OUT/(name+'.csv'))


def test_observation_labels_and_clinical_units():
    for path in run.DATA.glob('*.csv'):
        assert set(pd.read_csv(path).evidence)=={'[OBSERVED HUMAN TRIAL]'}
    t=run.read('clarity')
    assert t.week.to_list()==[13,27,39,53,65,79]
    assert np.max(abs(t.placebo-t.treated-t.gap))<.00101
    assert t.iloc[1].gap==.172 and t.iloc[-1].gap==.451
    x=run.read('volume')
    assert x.drug.nunique()==6
    assert set(x[x.drug=='umibecestat'].unit)=={'pp_per_year'}
    assert np.isnan(x[x.study=='EMERGE'].excess_loss.item())


def test_offset_and_shams():
    assert run.advantage(1.)==0.
    assert run.advantage(1.,progression=1.,engagement=.926,accessible=0.)==0.
    assert np.isclose(run.advantage(1.,progression=.6,intercepted=.4,
        engagement=.5,accessible=.8),.6*(1-.6*.6))
    assert np.isclose(run.reversible_offset(2.8,3.5,3.5/np.log(5.6)),.5)
    assert run.reversible_offset(2.8,3.5,5.,reversible=0.)==2.8
    assert run.advantage(1.,offset=2.)==-2.


def test_decomposition_nonidentification():
    x=result('volume_witnesses')
    assert np.allclose(x[run.VOLUMES].sum(axis=1),x.excess)
    assert x.groupby(['study','visit']).size().eq(4).all()
    assert x[x.drug.isin(['umibecestat','verubecestat'])].plaque.eq(0.).all()
    s=x[(x.study=='CLARITY')&(x.visit=='week 79')].neural_loss
    assert s.min()<0<s.max()
    assert result('volume_sweep').max_residual.max()<1.e-10
    assert np.linalg.matrix_rank(np.ones((1,len(run.VOLUMES))))==1


def test_registry_independent_volume_signs():
    a=result('registry_checks')
    b=a[a.visit=='WB Week 26']
    assert len(b)==2 and b.excess_from_arm_means.between(.46,.51).all()
    assert np.isclose(a[a.study=='NCT04437511'].excess_from_arm_means.item(),6.67)
    assert run.read('volume').query("drug=='donanemab'").excess_loss.item()==6.66


def test_transport_negative_controls():
    a=result('clinical_bridge')
    p=a[(a.study=='CLARITY')&(a.week==27)]
    assert np.isclose(p[p.model=='proportional'].predicted.item(),.451*.626/1.663)
    assert not p[p.model=='instant_offset'].inside_interval.item()
    assert not a[a.study=='ENGAGE'].inside_interval.item()
    n=result('rbans').iloc[-1]
    assert np.isclose(n.gap,2.3) and n.low>0.
    assert np.allclose(result('washout_equivalent').predicted_cost,.5)


def test_lp_contains_all_sampled_model_shares():
    a=result('mixture_sweep').merge(result('mixture_limits'),on=['anchor','component'])
    assert (a.min_share_x>=a.min_share_y-1e-8).all() and (a.max_share_x<=a.max_share_y+1e-8).all()
    i=a[a.component=='instant']
    assert .345<i[i.anchor=='fixed endpoint'].max_share_y.item()<.347
    assert a[a.component=='delayed'].max_share_y.eq(1.).all()
