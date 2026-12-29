"""[INFERRED PHYSICAL BOUND] Offline checks on frozen data and adult-brain analyses."""
from pathlib import Path
import importlib.util
import numpy as np
import pandas as pd

spec=importlib.util.spec_from_file_location('adult_analysis',Path(__file__).with_name('run.py'))
adult=importlib.util.module_from_spec(spec)
spec.loader.exec_module(adult)


def table(name):
    return pd.read_csv(adult.OUT/(name+'.csv'))


def test_identifiers_and_evidence():
    for path in [*adult.DATA.glob('*.csv*'),*adult.OUT.glob('*.csv')]:
        v=pd.read_csv(path)
        assert len(v) and set(v.evidence)<={adult.OBS,adult.SIM,adult.BOUND}
    assert set(adult.read('counts').donor).isdisjoint(set(adult.read('gtex_donors').donor))


def test_gtex_pairing_and_units():
    v=adult.read('gtex_donors')
    assert set(adult.PANEL)<=set(v.columns)
    assert not v.duplicated(['donor','region']).any()
    assert v.donor.nunique()==396 and v.runs.sum()==2931
    n=v.J14+v.J24+v.J34
    v['share']=100*v.J34/n
    w=v[n>=20].pivot(index='donor',columns='region',values='share')
    z=(w.Hippocampus-w.Cerebellum).dropna()
    r=table('gtex_paired').query("reference=='Cerebellum' & feature=='2N'").iloc[0]
    assert len(z)==156 and np.isclose(r.estimate,z.mean())
    assert len(table('portal'))==46
    assert (table('gtex_paired').query("reference=='Cerebellum' and feature in ['0N','1N','2N']").estimate.sum()**2)<1e-12


def test_sea_total_and_coverage():
    v=adult.read('counts')
    assert v.nuclei.sum()==5279002 and v.donor.nunique()==84
    assert not v.duplicated(adult.CELL_KEYS+['type','class_name']).any()
    assert v[v.class_name=='Immune'].nuclei.sum()==236002
    cov=table('sea_coverage')
    assert cov.neurons.sum()+cov.micro_pvm.sum()+cov.astro.sum()==v.nuclei.sum()
    assert (v[[g for g in adult.PANEL if g in v]].sum(axis=1)<=v.UMI).all()
    assert set(adult.INH).isdisjoint(adult.EXC)


def test_same_stage_between_groups():
    m=adult.metadata()
    assert m[m.highV].no_dementia.sum()==11
    assert len(m[m.highV])==29
    assert (m[(m.ADNC=='High')&(m.no_dementia==1)].braak=='Braak V').all()
    v=table('sea_resilience').query("pool=='Micro' and feature=='axis'")
    r=v.query("model=='pathology'").iloc[0]
    assert (r.n_no,r.n_dem)==(10,15)
    assert r.low<1<r.high and abs(r.estimate-.992)<.001
    assert np.isclose(v.query("model=='base'").estimate.item(),table('axis_control').fold.item())


def test_subtype_sensitivity():
    v=table('subtype_counts').query("region=='MTG' and denominator=='neurons'")
    assert v.n.eq(82).all()
    assert v[(v.q<.05)&(v.estimate<1)].pool.value_counts().to_dict()=={'L23-IT':7,'Pvalb':6,'Sst':3}
    assert len(v[(v.q<.05)&(v.estimate>1)])==2
    t=table('subtype_prediction')
    assert t.n_subtypes.eq(34).all() and (t.low_cps_donors+t.slope_donors).eq(82).all()
    assert (t.q>.05).all()


def test_mayo_data_vs_fitted_surface():
    t=table('mayo_regions')
    assert len(t)==42 and t.n.sum()==248 and t.n.min()==0
    assert table('mayo_stage').query("sample=='Braak_V_VI'").thal_lower.item()==4
    assert np.allclose(t.ERC-t.Calcarine,t.entorhinal_minus_calcarine)


def test_connectome_pairing_and_heldout_accuracy():
    a,t,y,graphs,labels=adult.get_network_inputs()
    assert len(labels)==33 and a.shape==y.shape==t.shape==(30,33)
    for w in graphs.values():
        assert w.shape==(33,33) and np.allclose(w,w.T) and (np.diag(w)==0).all()
    # Direct per-fold OLS confirms the batched calculation that excludes one person.
    x=np.stack([np.ones_like(a),a,t,t*a],axis=-1)
    predictions=[]
    for i in range(len(x)):
        tr=np.arange(len(x))!=i
        beta=np.linalg.lstsq(x[tr].reshape(-1,4),y[tr].ravel(),rcond=None)[0]
        predictions.append(x[i]@beta)
    expected=table('network').query("baseline=='local' and model=='no_network'").rmse.item()
    assert np.isclose(np.sqrt(np.mean((np.array(predictions)-y)**2)),expected)
    assert len(table('network_shams'))==499*6


def test_alternate_genes_and_bootstrap():
    x=adult.fine_counts()
    assert x[['ANO3','ITPR1']].notna().all().all()
    assert set(x.class_name)=={'Pvalb','Sst','L23-IT'}
    a=table('subtype_prediction').query("feature=='ANO3'").iloc[0]
    v=table('ano3_checks').query("outcome=='MTG' and n_reference==20 and profile=='pooled' and subtype_group=='all' and denominator=='neurons'")
    assert np.isclose(v.rank_association.item(),a.rank_association)
    b=table('split_bootstrap').query("feature=='ANO3'").iloc[0]
    assert b.low<0<b.high and b.draws==5000
