"""[INFERRED BOUND] Alternative denominators, multiplicity, array and robustness checks."""
from atlas import read,bh,save,stats_t,SEED,BASE,OUT,STD,FOCUS
from resilience import at_base,compare
import numpy as np
import pandas as pd
from scipy import stats

def asym():
    x=read('asym')
    probes=read('asym_probes')
    assert all(x.groupby('donor')[g].nunique().max()==1 for g in ['condition','sex','age'])
    x['replicates']=x.groupby(['donor','region']).gsm.transform('size')
    x['no_dem']=(x.condition=='AsymAD').astype(int)
    x['f']=(x.sex=='FEMALE').astype(int)
    t=x.groupby(['donor','region','condition'],as_index=False).mean(numeric_only=True)
    for k,j in probes.groupby('symbol'):t[k]=t[j.probe.tolist()].mean(axis=1)
    t['C1q']=t[['C1QA','C1QB','C1QC']].mean(axis=1)
    saves=['C1q','C3','FYN','TYK2','C1QA','C1QB','C1QC']+probes[probes.symbol.isin(['C3','FYN'])].probe.tolist()
    rows=[];paired=[];inter=[]
    for subset,d in [('all',t),('one_array',t[t.replicates==1])]:
        for g in saves:
            for region,v in d.groupby('region'):
                a=v[v.condition!='control'].copy()
                for adj,c in [('age_sex',['age','f']),('unadjusted',[])]:
                    k=a.dropna(subset=c)
                    if k.no_dem.value_counts().min()>=4:
                        rows.append(dict(subset=subset,gene=g,region=region,model=adj,**compare(k,g,cov=c)))
            for status in ['all','AD','AsymAD','control']:
                v=d if status=='all' else d[d.condition==status]
                z=v.pivot(index='donor',columns='region',values=g)
                delta=(z.Entorhinal_Cortex-z.Cerebellum).dropna()
                if status=='all':
                    y=v[v.region=='Entorhinal_Cortex'].set_index('donor').join(delta.rename('difference'))
                    y=y[y.condition!='control'].dropna(subset=['age','difference'])
                    inter.append(dict(subset=subset,gene=g,**compare(y,'difference',cov=['age','f'])))
                if len(delta)>=5:paired.append(dict(subset=subset,gene=g,status=status,**stats_t(delta)))
    save('asym_interaction',bh(pd.DataFrame(inter),'subset'))
    save('asym_regions',bh(pd.DataFrame(paired),['subset','status']))
    save('asym_diagnosis',bh(pd.DataFrame(rows),['subset','region','model']))
    save('array_coverage',t.groupby(['region','condition'],as_index=False).agg(n=('donor','size'),arrays=('replicates','sum'),age=('age','mean'),female=('f','sum')))

def quality(s,m):
    sub=s[(s.pool=='Micro')&s.region.isin(BASE)&(s.method==STD)&(s.nuclei>=20)].copy()
    sub['log_depth']=np.log2(sub.UMI/sub.nuclei)
    sub['log_nuclei']=np.log2(sub.nuclei)
    for g in ['C3','C1q']:
        sub[g+'_ACTB']=sub[g]-sub.ACTB
        sub[g+'_GAPDH']=sub[g]-sub.GAPDH
    sub['C3_raw']=np.log2((2**sub.C3-1)*sub.UMI/sub.nuclei/1e6)
    sub['C3_minus_C1q']=sub.C3-sub.C1q
    w=sub[sub.donor.map(sub.donor.value_counts())==3].groupby('donor').mean(numeric_only=True)
    w=w.join(m[m.stage5],how='inner')
    w['C3_micro_vs_astro']=w.C3-at_base(s,'Astro','C3')
    out=[]
    for name in ['C3','C1q','C3_micro_vs_astro','C3_minus_C1q','C3_raw','C3_ACTB','C1q_ACTB','C3_GAPDH','C1q_GAPDH','rin','log_depth','log_nuclei']:
        for cs in ([[],['rin'],['rin','log_depth'],['rin','log_depth','log_nuclei'],['rin','age','f','t5']] if name in ['C3','C1q'] else [[]]):
            out.append(dict(feature=name,adjustment='+'.join(cs) or 'none',**compare(w,name,cov=cs)))
    rows=pd.DataFrame(out)
    # RIN is in its original units. Difference is shown in log2 column for the other outcomes.
    rows.loc[rows.feature=='rin',['ratio','low','high']]=np.nan
    rows['rin_difference']=np.where(rows.feature=='rin',rows.log2,np.nan)
    rows.loc[rows.feature=='rin','log2']=np.nan
    save('quality',rows)
    original=pd.read_csv(OUT/'resilience.csv')
    original['q_all_21']=stats.false_discovery_control(original.p)
    extra=[]
    for group,gene in FOCUS:
        r=original[(original.pool==group)&(original.gene==gene)].iloc[0]
        v=m[m.stage5].join(at_base(s,group,gene).rename('score'),how='inner')
        a=v.loc[v.no_dem==1,'score'].values;b=v.loc[v.no_dem==0,'score'].values
        def student(a,b,axis=0):
            return (a.mean(axis)-b.mean(axis))/np.sqrt(a.var(axis=axis,ddof=1)/a.shape[axis]+b.var(axis=axis,ddof=1)/b.shape[axis])
        test=stats.permutation_test((a,b),student,n_resamples=99999,batch=1000,rng=np.random.default_rng(SEED))
        extra.append(dict(pool=group,gene=gene,p=r.p,q_six=r.q,q_all_21=r.q_all_21,permutation_p=test.pvalue))
    save('multiplicity',bh(pd.DataFrame(extra).rename(columns={'p':'welch_p','permutation_p':'p'})).rename(columns={'p':'permutation_p','q':'permutation_q'}))

def bulk():
    from paired import prepare,A,B
    v=prepare()
    out=[]
    for g in ['C1q','C3','FYN','TYK2']:
        for ref in ['AIF1','P2RY12','GFAP','RBFOX3']:
            z=v.assign(score=v[g]-v[ref]).pivot(index='donor',columns='region',values='score')
            out.append(dict(gene=g,denominator=ref,**stats_t((z[A]-z[B]).dropna())))
    save('bulk_markers',bh(pd.DataFrame(out)))
if __name__=='__main__':
    from atlas import sea,meta
    asym();quality(sea(),meta());bulk()
