"""Aggregate contrasts for three Metabolomics Workbench studies. See paper/plans/metabolites.tex."""
from common import np,pd,stats,standard,save,multipletests
from geo import grab
import hashlib,json
from pathlib import Path
from scipy.optimize import linear_sum_assignment
from itertools import combinations
PLAN='751370f04764726d43934e07ac5b54fdc46680e13cde91908ed71623014f008a'
TCA=['citrate','2-oxoglutarate','succinate','fumarate','malate']
EXTRA=['l-glutamate','l-glutamine','glutamine','glutamate','2-oxoglutaramate','lactate','glucose','d-glucose']
def read(study):
    url='https://www.metabolomicsworkbench.org/rest/study/study_id/'+study+'/mwtab'
    f=grab(url,study+'_mwtab.json')
    context=json.loads(f.read_text())
    context=context if isinstance(context,list) else [context]
    for d in context:assert d['METABOLOMICS WORKBENCH']['STUDY_ID']==study
    return context

def encode(d):
    table=pd.DataFrame([{'id':i['Sample ID'],**i['Factors']} for i in d['SUBJECT_SAMPLE_FACTORS']]).set_index('id')
    assert table.index.is_unique
    return table

def exact(y,g):
    assert len(y)==10 and g.sum()==5
    delta=np.mean(y[g])-np.mean(y[~g])
    z=np.array([np.sum(y[list(i)]) for i in combinations(range(len(y)),5)])
    return np.mean(np.abs((2*z-y.sum())/5)>=abs(delta)-1.e-10)

def estimate(y,g):
    y=np.asarray(y,dtype=float);g=np.asarray(g)
    assert np.isfinite(y).all()
    result=stats.ttest_ind(y[g],y[~g],equal_var=False);ci=result.confidence_interval()
    return dict(n1=g.sum(),n0=(~g).sum(),mean1=y[g].mean(),mean0=y[~g].mean(),delta=y[g].mean()-y[~g].mean(),lo=ci.low,hi=ci.high,p=exact(y,g) if len(y)==10 else result.pvalue,auc=stats.mannwhitneyu(y[g],y[~g]).statistic/(g.sum()*(~g).sum()))

def concentrations(study,qc):
    plasma=study=='ST005219'
    groupkey='Group' if plasma else 'Treatment'
    base='Healthy Control' if plasma else 'control'
    arms=['PAH Cohort 1','PAH Cohort 2'] if plasma else ['IPAH']
    design=None;matrices=[];scaled=[]
    for obj in read(study):
        table=encode(obj)
        source=obj['METABOLOMICS WORKBENCH']['ANALYSIS_ID']
        x=pd.DataFrame(obj['MS_METABOLITE_DATA']['Data']).set_index('Metabolite').T
        x.columns=x.columns.str.lower()
        x=x.apply(pd.to_numeric,errors='coerce')
        assert x.columns.is_unique and x.index.is_unique and set(x.index)<=set(table.index)
        groups=table.loc[x.index,groupkey]
        use=groups.isin(arms+[base])
        sample=x[use].copy();labels=groups[use].copy()
        if plasma:
            key=sample.index.str.replace(r'_(positive|negative)$','',regex=True)
            assert len(set(key))==478
            labels.index=key;sample.index=key
        if design is not None:assert labels.sort_index().equals(design.sort_index())
        design=labels
        for g in x.columns.intersection(TCA+EXTRA):
            ref=x.loc[groups=='QC',g]
            blank=x.loc[groups=='Blank',g]
            qc.append(dict(study=study,assay=source,analyte=g,total=len(x),samples=len(sample),zero=(sample[g]==0).sum(),missing=sample[g].isna().sum(),controls=len(ref),blank_n=len(blank),QC_cv=ref.std()/ref.mean() if len(ref) else None,blank_to_sample=blank.median()/sample[g].median() if len(blank) else None))
        v=sample.dropna(axis=1)
        assert v.ge(0).all().all()
        v=np.log2(v.mask(v==0,v.where(v>0).min()/2,axis=1))
        assert np.isfinite(v.to_numpy()).all()
        matrices.append(v);scaled.append(v.sub(v.median(axis=1),axis=0))
    rows=[]
    for model,vs in [('log2',matrices),('within mode median',scaled)]:
        M=pd.concat(vs,axis=1).loc[design.index]
        assert set(TCA)<=set(M.columns) and M.columns.is_unique
        features=M.columns.intersection(TCA+EXTRA)
        z=standard(M[features])
        z['TCA5']=z[TCA].mean(axis=1)
        for group in arms:
            use=design.isin([base,group]);g=design[use].eq(group).to_numpy()
            for name in z.columns:
                info=estimate(z.loc[use,name],g)
                beta=np.nan if name=='TCA5' else M.loc[use,name].to_numpy()[g].mean()-M.loc[use,name].to_numpy()[~g].mean()
                rows.append(dict(study=study,comparison=group,model=model,measure=name,log2_difference=beta,**info))
    return rows

def nmr():
    obj,=read('ST000464')
    d=encode(obj)
    x=pd.DataFrame(obj['Data']).set_index('Bin range(ppm)').T
    x=x.apply(pd.to_numeric,errors='coerce').dropna(axis=1,how='all')
    assert x.shape==(159,121) and set(x.index)==set(d.index)
    assert (x>=0).all().all() and np.max(np.abs(x.sum(axis=1)-1000))<.01
    rows=[]
    for label in ['PAH','PVH','no PH']:
        g=d[d.Phenotype==label]
        pa=x.loc[g.index[g.Plasma_Type=='PA']]
        pc=x.loc[g.index[g.Plasma_Type=='PCW']]
        k=len(pc);assert len(pa)>=k>0
        for j in x:
            a=pa[j].to_numpy();b=pc[j].to_numpy()
            dif=b[:,None]-a[None,:]
            def opt(cost,maximize):
                return cost[linear_sum_assignment(cost,maximize=maximize)].sum()
            low=b.mean()-np.sort(a)[-k:].mean()
            high=b.mean()-np.sort(a)[:k].mean()
            assert np.isclose(low,opt(dif,False)/k) and np.isclose(high,opt(dif,True)/k)
            lo=opt((dif>0).astype(float),False)
            hi=opt((dif>0).astype(float),True)
            possible=opt((dif>=0).astype(float),True)
            rows.append(dict(group=label,ppm=j,pa=len(pa),pcw=k,margin=b.mean()-a.mean(),low=low,high=high,min_positive=int(lo),max_positive=int(hi),max_nondecrease=int(possible),zero_pairs=(dif==0).sum(),strict_majority=int(lo>k/2)-int(possible<k/2)))
    p=pd.DataFrame(rows)
    save(p,'nmr_bounds')
    out=[]
    for label,v in p.groupby('group'):
        out.append(dict(group=label,pa=int(v.pa.iloc[0]),pcw=int(v.pcw.iloc[0]),bins=len(v),mean_always_positive=(v.low>1.e-10).sum(),mean_always_negative=(v.high< -1.e-10).sum(),majority_always_positive=(v.strict_majority>0).sum(),majority_always_negative=(v.strict_majority<0).sum(),zero_ties=(v.zero_pairs>0).sum()))
    save(out,'nmr_summary')

def main():
    assert hashlib.sha256(Path('paper/plans/metabolites.tex').read_bytes()).hexdigest()==PLAN
    qc=[]
    d=pd.DataFrame(concentrations('ST005219',qc)+concentrations('ST003455',qc))
    primary=(d.model=='log2')&(d.measure=='TCA5')
    assert primary.sum()==3
    d.loc[primary,'holm']=multipletests(d.loc[primary,'p'],method='holm')[1]
    save(d,'metabolites')
    save(qc,'metabolite_quality')
    nmr()
    print(d[d.measure=='TCA5'][['study','comparison','model','delta','p','holm','auc']].to_string(index=False),flush=True)

if __name__=='__main__':main()
