"""[INFERRED BOUND] GTEx paired anatomical contrasts and within-region coupling."""
from atlas import read,bh,save,stats_t,SEED
import numpy as np
import pandas as pd
from scipy import stats
from resilience import hc3
GENES='MAPT FYN TYK2 C1QA C1QB C1QC C3 AIF1 GFAP RBFOX3 P2RY12'.split()
A='Hippocampus';B='Cerebellum'
def prepare():
    d=read('gtex_donors')
    d['depth']=d.J14+d.J24+d.J34
    d['f0']=d.J14/d.depth;d['f1']=d.J24/d.depth;d['f2']=d.J34/d.depth
    d['f2_cond']=d.J34/(d.J24+d.J34)
    d['f2_alt']=d.J23/(d.J14+d.J24+d.J23)
    d['f4R']=d.J9_10/(d.J9_10+d.J9_11)
    d['Rdepth']=d.J9_10+d.J9_11
    # Gene coverage divided by all-read area, constant factor cancels in paired ratios.
    assert (d[GENES[:7]]>0).all().all()
    d[GENES]=np.log2(d[GENES].clip(lower=1).div(d.area,axis=0)*1e6)
    d['C1q']=d[['C1QA','C1QB','C1QC']].mean(axis=1)
    return d
def splice_stats(v,rng):
    a,b=v.T.to_numpy()*100
    x=a-b
    draws=rng.choice(x,(20000,len(x))).mean(axis=1)
    lo,hi=np.percentile(draws,[2.5,97.5])
    return dict(n=len(x),hip=a.mean(),reference=b.mean(),difference=x.mean(),low=lo,high=hi,
                lower_pairs=(x<0).sum(),higher_pairs=(x>0).sum(),p=stats.wilcoxon(x).pvalue)
def run_pairs():
    d=prepare()
    rng=np.random.default_rng(SEED)
    # Even treating observed junction shares as exact marginals, two valid joint
    # tables can make opposite predictions about the 1N4R difference.
    match=d[(d.depth>=20)&(d.Rdepth>=20)&d.region.isin([A,B])].copy()
    match['lower']=np.maximum(0,match.f1+match.f4R-1)
    match['upper']=np.minimum(match.f1,match.f4R)
    match['product']=match.f1*match.f4R
    mat=match.pivot(index='donor',columns='region',values=['lower','upper','product']).dropna()
    bounds=[]
    for scenario,k,l in [('smallest','lower','upper'),('independent','product','product'),('largest','upper','lower')]:
        h=mat[k,A].mean()*100
        b=mat[l,B].mean()*100
        bounds.append(dict(scenario=scenario,n=len(mat),hip=h,cerebellum=b,delta=h-b))
    save('phasing_bounds',bounds)
    by=[]
    for reg,v in d[d.depth>=20].groupby('region'):
        by.append(dict(region=reg,n=len(v),median_depth=v.depth.median(),mean_f2=v.f2.mean(),
            median_f2=v.f2.median(),mean_f1=v.f1.mean(),mean_f0=v.f0.mean(),zero_J34=(v.J34==0).sum()))
    save('junction_map',pd.DataFrame(by).sort_values('mean_f2'))
    trials=[];raw=[];expr=[]
    for other in [B,'Cerebellar Hemisphere','Cortex','Frontal Cortex (BA9)','Amygdala','Caudate (basal ganglia)']:
        def pairs(x,g):
            return x.pivot(index='donor',columns='region',values=g)[[A,other]].dropna()
        for feature in ['f2','f1','f0','f2_cond','f2_alt','f4R']:
            for check,cut in [('primary',20),('any',1),('depth50',50),('depth100',100),('single_run',20),('rin_matched',20)]:
                if other!=B and check!='primary':continue
                x=d[d.Rdepth>=cut] if feature=='f4R' else d[d.depth>=cut]
                if feature=='f2_alt':x=d[d.J14+d.J24+d.J23>=cut]
                if check=='single_run':x=x[x.runs==1]
                v=pairs(x,feature)
                if check=='rin_matched':
                    w=pairs(x,'rin').loc[v.index]
                    v=v.loc[(w[A]-w[other]).abs()<=.5]
                if len(v)<5:continue
                trials.append(dict(reference_region=other,feature=feature,check=check,**splice_stats(v,rng)))
                if other==B and check=='primary':
                    raw.extend(dict(donor=i,feature=feature,hip=a,reference=b) for i,(a,b) in v.iterrows())
        for g in ['C1q','C3','FYN','TYK2','MAPT','C1QA','C1QB','C1QC','AIF1','P2RY12','GFAP','RBFOX3']:
            v=pairs(d,g)
            expr.append(dict(reference_region=other,gene=g,**stats_t(v[A]-v[other])))
    save('junction_tests',bh(pd.DataFrame(trials),['reference_region','check']))
    save('junction_pairs',raw)
    save('gene_pairs',bh(pd.DataFrame(expr),'reference_region'))
    # Between-person test of the putative link in the same tissue.
    associations=[]
    for reg in [A,B]:
        x=d[(d.depth>=20)&(d.region==reg)].copy()
        x['log_depth']=np.log2(x.depth)
        for marker in ['f2','f2_alt','f2_cond','f1']:
            x['pct']=x[marker]*100
            for g in ['C1q','C3','FYN','TYK2']:
                for name,c in [('unadjusted',[]),('quality',['rin','log_depth']),
                               ('markers',['rin','log_depth','AIF1','GFAP','RBFOX3'])]:
                    r=stats.spearmanr(x[g],x.pct,nan_policy='omit')
                    associations.append(dict(region=reg,marker=marker,gene=g,model=name,spearman=r.statistic,
                        **hc3(x,g,'pct',c)))
    save('within_region',bh(pd.DataFrame(associations),['region','marker','model']))
if __name__=='__main__':run_pairs()
