"""Specificity and sensitivity of the plasma finding, post hoc."""
from metabolites import np,pd,save,read,encode,standard,TCA,estimate
from itertools import combinations,islice
from math import comb

def contrast(g):
    return g/g.sum()-(~g)/(~g).sum()

def main():
    obj,=[a for a in read('ST005219') if a['METABOLOMICS WORKBENCH']['ANALYSIS_ID']=='AN008920']
    x=pd.DataFrame(obj['MS_METABOLITE_DATA']['Data']).set_index('Metabolite').T
    x=x.apply(pd.to_numeric)
    x.columns=x.columns.str.lower()
    t=encode(obj).loc[x.index,'Group']
    cases=['PAH Cohort 1','PAH Cohort 2']
    include=t.isin(cases+['Healthy Control'])
    obs=x[include]
    log=np.log2(obs.mask(obs==0,obs.where(obs>0).min()/2,axis=1))
    assert len(log)==478 and len(log.columns)==45
    groups=t[include];qc=[];tests=[]
    for model,z in [('log2',log),('within mode median',log.sub(log.median(axis=1),axis=0))]:
        M=standard(z)
        other=M.columns.difference(TCA)
        assert len(other)==40 and np.isfinite(M.to_numpy()).all()
        w=[]
        for cohort in cases:
            keep=groups.isin([cohort,'Healthy Control'])
            g=groups[keep].eq(cohort).to_numpy()
            w.append((groups==cohort).to_numpy()/g.sum()-(groups=='Healthy Control').to_numpy()/(~g).sum())
            for key in ['all']+TCA:
                chosen=[i for i in TCA if i!=key]
                xscore=M.loc[keep,chosen].mean(axis=1)
                result=estimate(xscore,g)
                qc.append(dict(model=model,comparison=cohort,omit=key if key!='all' else 'none',**result))
        # One statistic per panel. Both groups must be high relative to the same control subjects.
        def statistic(columns):
            v=M[columns].to_numpy()
            return np.array(w)@v,np.cov(v,rowvar=False)
        B,G=statistic(other)
        b,m=statistic(TCA)
        target=np.min(b.sum(axis=1))/np.sqrt(m.sum())
        target_raw=np.min(b.mean(axis=1))
        blocks=combinations(range(len(other)),5);n=flat=ge=absge=0
        while True:
            idx=np.array(list(islice(blocks,8192)))
            if not len(idx):break
            num=B[:,idx].sum(-1)
            den=np.sqrt(G[idx[:,:,None],idx[:,None,:]].sum(axis=(1,2)))
            value=num.min(axis=0)/den
            flat+=np.sum(num.min(axis=0)/5>=target_raw)
            ge+=np.sum(value>=target)
            absge+=np.sum((np.abs(num).min(axis=0)/den>=target)&(num[0]*num[1]>0))
            n+=len(idx)
        assert n==comb(40,5)
        tests.append(dict(model=model,sets=n,observed_min_delta=target_raw,observed_min_scaled=target,count_ge=ge,proportion_ge=ge/n,count_abs_concordant=absge,proportion_abs=absge/n,count_unscaled=flat,proportion_unscaled=flat/n))
    save(tests,'metabolite_specificity')
    save(qc,'metabolite_omit')
if __name__=='__main__':main()
