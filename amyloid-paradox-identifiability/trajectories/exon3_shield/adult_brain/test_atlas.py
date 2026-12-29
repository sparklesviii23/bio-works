"""Validation against the frozen public-data extracts."""
from pathlib import Path
import numpy as np
import pandas as pd
from scipy import stats
from atlas import DATA,OUT,ROOT,read,meta,BOUND,E,FOCUS,STD,MULTI
from paired import prepare,A,B

def out(name):
    return pd.read_csv(OUT/(name+'.csv'))

def test_data_and_result_evidence():
    for path in [*DATA.glob('*.csv*'),*OUT.glob('*.csv')]:
        v=pd.read_csv(path)
        assert len(v)>0 and set(v.evidence)<={E,BOUND},path.name

def test_counts():
    d=read('counts')
    assert (len(d),d.donor.nunique(),d.region.nunique(),d.nuclei.sum())==(13935,84,10,5279002)
    assert d.loc[d.class_name=='Immune','nuclei'].sum()==236002
    assert (d.loc[d.class_name=='Immune','type'].str.startswith('Micro-PVM')).all()
    assert (d.UMI>=d.loc[:,'MAPT':'SLC17A7'].sum(axis=1)).all()
    assert set(d.class_name)==set(read('source_objects').class_name)
    assert set(d.donor)==set(meta().index)
    assert not d.duplicated(['donor','region','method','type','class_name']).any()

def test_clinical_support():
    t=meta()
    assert len(t[t.high])==42 and len(t[t.stage5])==29
    assert t.loc[t.high,'no_dem'].sum()==t.loc[t.stage5,'no_dem'].sum()==11
    assert not t.loc[t.stage5,'v6'].any()

def test_gt_counts():
    v=read('gtex_donors')
    assert not v.duplicated(['region','donor']).any()
    assert (len(v),v.donor.nunique(),v.runs.sum(),v.region.nunique())==(2824,396,2931,13)
    assert set(v.donor).isdisjoint(set(meta().index))
    d=prepare().query('depth>=20')
    assert np.allclose(d.f0+d.f1+d.f2,1)

def test_pairs_independent_recalculation():
    d=read('gtex_donors')
    n=d.J14+d.J24+d.J34
    v=d.assign(y=d.J34/n).loc[n>=20].pivot(index='donor',columns='region',values='y')[[A,B]].dropna()
    x=(v[A]-v[B])*100
    r=out('junction_tests').query("reference_region=='Cerebellum' & feature=='f2' & check=='primary'").iloc[0]
    assert len(x)==r.n==156 and (x<0).sum()==127 and (x==0).sum()==1
    assert np.isclose(x.mean(),r.difference) and r.low<r.difference<r.high<0
    assert np.isclose(np.log(stats.wilcoxon(x).pvalue),np.log(r.p))
    assert out('junction_tests').query("reference_region=='Cerebellum' & feature=='f2'").high.max()<0

def test_short_read_nonidentification():
    t=out('phasing_bounds').set_index('scenario')
    assert t.n.eq(151).all() and t.loc['smallest','delta']<0<t.loc['largest','delta']
    v=prepare().query('depth>=20 and Rdepth>=20')
    a=v.f1;b=v.f4R
    for p in (np.maximum(a+b-1,0),np.minimum(a,b)):
        assert np.min(np.array([p,a-p,b-p,1-a-b+p]))>=-1e-12
    a=out('transcript_map').query("pattern=='1N4R'")
    assert a.groupby('datasetId').size().eq(2).all() and a.transcriptId.nunique()==3

def test_micro_paired_on_raw_counts():
    d=read('counts').query("class_name=='Immune'")
    t=d[d.method==MULTI].groupby(['donor','region']).sum(numeric_only=True)
    assert 'MEC' not in t.index.get_level_values('region')
    z=np.log2(1+t.C3*1e6/t.UMI).where(t.nuclei>=20).unstack()
    v=(z.HIP-z.V1C).dropna()
    assert len(v)==19 and (v<0).sum()==17
    r=out('paired_regions').query("region=='HIP' & pool=='Micro' & gene=='C3'").iloc[0]
    assert np.isclose(2**v.mean(),r.ratio)
    assert len(out('paired_regions').query("family=='primary'"))==18

def test_resilience_against_scipy():
    t=out('resilience_values').query("pool=='Micro' & gene=='C3'").set_index('donor')
    assert t.index.is_unique and meta().loc[t.index,'stage5'].all()
    a=t[t.cognition=='No dementia'].score;b=t[t.cognition=='Dementia'].score
    assert (len(a),len(b))==(10,15)
    r=out('resilience').query("pool=='Micro' & gene=='C3'").iloc[0]
    assert np.isclose(stats.ttest_ind(a,b,equal_var=False).pvalue,r.p)
    assert np.isclose(2**(a.mean()-b.mean()),r.ratio)
    q=out('multiplicity').query("pool=='Micro' & gene=='C3'").iloc[0]
    assert q.q_six<.05<q.q_all_21 and q.permutation_q>.05

def test_no_repeat_donors_as_independent():
    d=read('asym')
    assert (len(d),d.donor.nunique(),d.duplicated(['donor','region']).sum())==(401,112,49)
    s=out('asym_diagnosis').query("model=='age_sex' & region=='Entorhinal_Cortex' & subset=='all' & gene=='C3'").iloc[0]
    assert (s.n_no,s.n_dem)==(29,35) and s.high<1
    assert out('asym_interaction').query("gene=='C3' & subset=='all'").n.item()==46
    assert read('asym_probes').query("symbol=='MAPT'").hg38_MAPT_start.min()>45974471

def test_netherlands():
    assert read('nbb').condition.value_counts().to_dict()=={'AD':12,'Resilient':11,'Control':12}
    r=out('nbb_paper').query("symbol=='C3'").iloc[0]
    assert np.isclose(r.ratio,0.651919414) and r.padj>.8
    v=out('nbb_resilience').query("gene=='C3' & adjusted==True & mode=='median_ratio'").iloc[0]
    assert v.low<1<v.high

def test_figures_and_missing_tissues():
    for name in ['regions','cognition']:
        assert (ROOT/'figures'/(name+'.png')).read_bytes().startswith(b'\x89PNG')
        assert '[INFERRED BOUND]' in (ROOT/'figures'/(name+'.svg')).read_text()
    assert not read('gtex_donors').region.str.contains('entorhinal|visual',case=False).any()
