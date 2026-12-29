"""[INFERRED BOUND] Offline analysis of SEA-AD, GTEx and Netherlands Brain Bank extracts."""
from pathlib import Path
import numpy as np
import pandas as pd
from scipy import stats
from functools import lru_cache

ROOT=Path(__file__).resolve().parent
DATA=ROOT/'data';OUT=ROOT/'results';OUT.mkdir(exist_ok=True)
BOUND='[INFERRED BOUND]'
E='[OBSERVED HUMAN BRAIN]'
SEED=63451
STD='10Xv3.1';MULTI='10xMulti';HT='10xV3.1_HT'
FOCUS=[('Micro','C1q'),('Micro','C3'),('Astro','C3'),('Neuron','FYN'),('Neuron','TYK2'),('Micro','TYK2')]
AUX=[('Micro',gene) for gene in ['C1QA','C1QB','C1QC','TREM2','CD68','ITGAM','ITGB2','P2RY12','FYN','C3AR1']]+[('Neuron',g) for g in ['MAPT','SYP','SNAP25','DLG4']]
BASE=['MTG','MEC','DFC']
def read(table):
    p=DATA/(table+'.csv')
    return pd.read_csv(p if p.exists() else str(p)+'.gz').drop(columns='evidence')
def save(n,d,tag=BOUND):
    v=pd.DataFrame(d).copy()
    v['evidence']=tag
    v.to_csv(OUT/(n+'.csv'),index=False,float_format='%.9g')
    return v
def bh(d,by=None):
    if by is None:
        d['q']=stats.false_discovery_control(d.p)
    else:
        d['q']=d.groupby(by).p.transform(lambda x:stats.false_discovery_control(x))
    return d

def gtex():
    gene=read('gtex_genes'); exon=read('gtex_exons');junction=read('gtex_junctions');tr=read('gtex_transcripts')
    assert set(gene.unit)=={'TPM'} and set(tr.unit)=={'TPM'}
    keys=['datasetId','tissueSiteDetailId']
    g=gene.pivot(index=keys,columns='geneSymbol',values='median')
    g['C1q']=(g.C1QA*g.C1QB*g.C1QC)**(1/3)
    junction['coord']=junction.junctionId.str.extract(r'chr17[:_](\d+[-_]\d+)')[0].str.replace('_','-')
    j=junction.pivot(index=keys,columns='coord',values='median')
    j=j.rename(columns={'45962471-45978374':'J14','45971946-45978374':'J24','45974472-45978374':'J34',
                        '45971946-45974384':'J23','45996665-46010309':'J9_10','45996665-46014242':'J9_11'})
    j=j[['J14','J24','J34','J23','J9_10','J9_11']].copy()
    assert j.notna().all().all()
    tot=j.J14+j.J24+j.J34
    j['f0']=j.J14/tot;j['f1']=j.J24/tot;j['f2']=j.J34/tot
    j['f2_conditional']=j.J34/(j.J24+j.J34)
    j['f2_other_side']=j.J23/(j.J23+j.J24+j.J14)
    j['f4R']=j.J9_10/(j.J9_10+j.J9_11)
    j['lower_1N4R']=np.maximum(0,j.f1+j.f4R-1);j['upper_1N4R']=np.minimum(j.f1,j.f4R)
    # Exact internal junction pattern from coding exon 1 to terminal exon, excluding large/peripheral inserts.
    labels=[]
    for (ds,tx),t in exon.groupby(['datasetId','transcriptId']):
        t=t.sort_values('start')
        path=list(zip(t.end.values[:-1]+1,t.start.values[1:]-1))
        path=[(int(l),int(h)) for l,h in path if l>=45962471 and h<=46023955]
        first={0:[(45962471,45978374)],1:[(45962471,45971858),(45971946,45978374)],
               2:[(45962471,45971858),(45971946,45974384),(45974472,45978374)]}
        rest=[(45978441,45987039),(45987096,45991459),(45991587,45996398)]
        last={3:[(45996665,46014242)],4:[(45996665,46010309),(46010403,46014242)]}
        label='other'
        for N,x in first.items():
            for R,y in last.items():
                if path==x+rest+y+[(46014325,46018617),(46018731,46023955)]:
                    label=f'{N}N{R}R'
        labels.append(dict(datasetId=ds,transcriptId=tx,pattern=label))
    label=save('transcript_map',labels)
    tr=tr.merge(label[['datasetId','transcriptId','pattern']],on=['datasetId','transcriptId'],validate='m:1')
    ts=tr.pivot_table(index=keys,columns='pattern',values='median',aggfunc='sum')
    ts.columns=['TPM_'+c for c in ts.columns]
    out=g.join(j).join(ts).reset_index()
    out['relative_1N4R']=out.TPM_1N4R/out.MAPT
    save('gtex_regions',out)
    ratios=[]
    for ds,t in out.groupby('datasetId'):
        t=t.set_index('tissueSiteDetailId')
        for denom in ['Brain_Cerebellum','Brain_Cerebellar_Hemisphere']:
            for key in ['MAPT','FYN','TYK2','C1QA','C1QB','C1QC','C1q','C3','f1','f2','f2_conditional','f4R','TPM_1N4R','relative_1N4R']:
                a,b=t.loc['Brain_Hippocampus',key],t.loc[denom,key]
                ratios.append(dict(dataset=ds,denominator=denom,feature=key,hip=a,reference=b,ratio=a/b if b else np.nan))
    save('gtex_comparisons',ratios)

def sea():
    x=read('counts')
    assert x.donor.nunique()==84 and x.class_name.nunique()==24
    x['pool']=x.class_name.map({'Immune':'Micro','Astrocyte':'Astro'}).fillna('Neuron')
    assert x.loc[x.pool=='Micro','type'].str.startswith('Micro-PVM').all()
    save('cohort_totals',x.groupby('pool',as_index=False).agg(donors=('donor','nunique'),nuclei=('nuclei','sum'),UMI=('UMI','sum')),E)
    subsets=[x]
    for name in ['Micro-PVM_2','Pvalb','Sst']:
        subsets.append(x[x.type==name].assign(pool=name))
    s=pd.concat(subsets).groupby(['pool','donor','region','method'],as_index=False).sum(numeric_only=True)
    s['rin']=s.RIN_sum/s.RIN_n
    genes=x.columns[x.columns.get_loc('MAPT'):x.columns.get_loc('SLC17A7')+1]
    # log2(CPM+1) score per donor and tissue. C1q is a predefined three-chain average.
    s[genes]=np.log2(1+s[genes].div(s.UMI,axis=0)*1e6)
    s['C1q']=s[['C1QA','C1QB','C1QC']].mean(axis=1)
    s['complement']=s[['C1q','C3']].mean(axis=1)
    s=s.drop(columns=['RIN_n','RIN_sum'])
    evidence=save('coverage',s.groupby(['pool','region','method'],as_index=False).agg(n=('donor','size'),at_least20=('nuclei',lambda v:(v>=20).sum()),nuclei=('nuclei','sum'),median=('nuclei','median')),E)
    return s

def meta():
    m=read('donors').set_index('donor')
    m['no_dem']=(m.cognition=='No dementia').astype(int)
    m['f']=(m.sex=='Female').astype(int);m['t5']=(m.thal=='Thal 5').astype(int)
    m['act']=(m.cohort=='ACT').astype(int)
    m['adv_late']=m.late.isin(['LATE Stage 2','LATE Stage 3']).astype(int)
    m['lb']=(~m.lewy.str.startswith('Not Identified')).astype(int)
    m['v6']=(m.braak=='Braak VI').astype(int)
    m['high']=m.ADNC=='High';m['stage5']=m.high & (m.braak=='Braak V')
    return m.join(read('pathology').groupby('donor')[['CPS_Global','CPS_Global_pTau','CPS_Global_ABeta']].first())
def stats_t(v):
    x=np.asarray(v,dtype=float);n=len(x)
    mean=x.mean();se=stats.sem(x);h=stats.t.ppf(.975,n-1)*se
    return dict(n=n,log2=mean,ratio=2**mean,low=2**(mean-h),high=2**(mean+h),p=2*stats.t.sf(abs(mean)/se,n-1),
                positive=int((x>0).sum()),median=2**np.median(x),wilcoxon=stats.wilcoxon(x).pvalue)
def at(s,group,g,r,mode,minimum=20):
    a=s[(s.pool==group)&(s.region==r)&(s.method==mode)&(s.nuclei>=minimum)]
    return a.set_index('donor')[g]
def diffs(s,pool,g,r,bridge='DFC',minimum=20):
    def val(reg,mt):return at(s,pool,g,reg,mt,minimum)
    v=val('V1C',MULTI)
    if r in ['HIP','LEC','AnG','FI']:
        return (val(r,MULTI)-v).dropna()
    if r=='MEC':
        return (val(r,STD)-val(bridge,STD)+val(bridge,MULTI)-v).dropna()
    if r=='MEC_DFC':
        return (val('MEC',STD)-val('DFC',STD)).dropna()
    if r=='MEC_MTG':
        return (val('MEC',STD)-val('MTG',STD)).dropna()
    if r=='MEC_unbridged':
        return (val('MEC',STD)-v).dropna()
    raise ValueError(r)

def regions(s,m):
    coverage=[];sens=[];raw=[]
    for pool,g in FOCUS+AUX:
        for region in ['HIP','LEC','MEC']:
            d=diffs(s,pool,g,region)
            group='primary' if (pool,g) in FOCUS else 'additional'
            row=dict(family=group,region=region,pool=pool,gene=g)
            coverage.append(dict(**row,**stats_t(d)))
            raw.extend([{**row,'donor':k,'log_difference':t} for k,t in d.items()])
            if group=='primary':
                for threshold in [1,50]:
                    w=diffs(s,pool,g,region,minimum=threshold)
                    if len(w)>=5:sens.append(dict(**row,check='min_'+str(threshold),**stats_t(w)))
                if pool=='Micro':sub=['Micro-PVM_2']
                elif pool=='Neuron':sub=['Pvalb','Sst']
                else:sub=[]
                for p in sub:
                    w=diffs(s,p,g,region)
                    if len(w)>=5:sens.append(dict(**row,check=p,**stats_t(w)))
                for status,ids in [('not_high',m.index[~m.high]),('high',m.index[m.high])]:
                    w=d[d.index.isin(ids)]
                    if len(w)>=3:sens.append(dict(**row,check=status,**stats_t(w)))
                if region=='MEC':
                    for r,br in [('MEC','MTG'),('MEC_DFC','DFC'),('MEC_MTG','DFC'),('MEC_unbridged','DFC')]:
                        w=diffs(s,pool,g,r,bridge=br)
                        sens.append(dict(**row,check='MTG_bridge' if br=='MTG' else r,**stats_t(w)))
    save('paired_regions',bh(pd.DataFrame(coverage),'family'))
    save('paired_values',raw);save('region_checks',sens)
    # Validate that the intended regional ordering holds on a measured pathology score.
    y=read('pathology')
    checks=[]
    for metric in ['CPS_Local_pTau','CPS_Local_ABeta']:
        v=y.pivot(index='donor',columns='region',values=metric)
        for r in ['HIP','MEC']:
            d=(v[r]-v.V1C).dropna()
            checks.append(dict(region=r,feature=metric,n=len(d),mean_delta=d.mean(),positive=(d>0).sum(),
                               p=stats.wilcoxon(d).pvalue))
    save('local_pathology',checks)

if __name__=='__main__':
    gtex()
    regions(sea(),meta())
