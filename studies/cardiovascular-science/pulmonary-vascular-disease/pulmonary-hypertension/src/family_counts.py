"""Recheck GSE79613 with source counts and two library size corrections."""
from common import np,pd,PR,save
from itertools import product
from geo import geo,meta

def load():
    a=pd.read_table(geo(79613,"DESeq2_vsd_exp.txt.gz"),index_col=0)
    b=pd.read_table(geo(79613,"RNA-seq_raw_read_counts.txt.gz"),index_col=0)
    u=pd.read_table(PR/"uni/data/carrier.gz",index_col=0)
    z=meta(geo(79613))
    assert a.equals(u) and a.shape==(55870,11) and len(z)==11
    assert b.columns.equals(u.columns) and not b.index.duplicated().any()
    assert b.shape==(34706,11) and (b.values>=0).all()
    assert (b.values==np.rint(b.values)).all()
    a=a.groupby(level=0).mean()
    use=b[(b>0).all(axis=1)]
    sf=use.div(np.exp(np.log(use).mean(axis=1)),axis=0).median(axis=0)
    norm=b.div(sf,axis=1);cpm=b.div(b.sum(),axis=1)*1.e6
    cols=a.index.intersection(b.index)
    common=cols[(cpm.loc[cols]>=1).sum(axis=1)>=6]
    return a,b,sf,{'source transformed':a.loc[common],'log2 CPM+1':np.log2(1+cpm.loc[common]),'log2 median ratio+1':np.log2(1+norm.loc[common])}
def analysis():
    a,b,sf,matrices=load()
    qc=dict(public_vsd_equals_archive=True,vsd_features=55870,symbols=len(a),unique_count_features=len(b),n_samples=11,positive_everywhere=(b>0).all(axis=1).sum(),min_library=b.sum().min(),max_library=b.sum().max(),min_factor=sf.min(),max_factor=sf.max(),min_BIRC3=b.loc['BIRC3'].min(),retained=len(next(iter(matrices.values()))))
    save([qc],'family_count_qc')
    rows=[];checks=[]
    prior=pd.read_csv('results/family_replay.csv')
    for key,p in matrices.items():
        labels=list(p.columns)
        f=[];fm=[];ctrl=[]
        for i in range(1,4):
            u=[f'Fam{i}_Carrier'];z=[v for v in labels if v.startswith(f'Fam{i}_HPAH')]
            g=p[u+z].values
            f.append((g*g.shape[1]-g.sum(axis=1,keepdims=True))/(g.shape[1]-1))
            fm.append(g[:,0]-g[:,1:].max(axis=1))
            ctrl.append(g[:,0]-p[f'Fam{i}_Ctrl'].values)
        vals=np.column_stack([x[:,0] for x in f])
        h=np.column_stack(ctrl)
        above=np.min(np.column_stack(fm),axis=1)>0
        test=vals.mean(axis=1)
        alt=np.column_stack([np.mean(e,axis=0) for e in product(*(x.T for x in f))])
        assert alt.shape==(len(p),16) and np.allclose(alt[:,0],test)
        i=p.index.get_loc('BIRC3')
        names=['BIRC3','LRP1','CAV1','GREM1','FKBP1A','BMPR2','ID1','ID2','ID3']
        for k in names:
            if k not in p.index:continue
            u=p.index.get_loc(k)
            rows.append(dict(scale=key,gene=k,mean=test[u],minimum=vals[u].min(),maximum=vals[u].max(),positive=(vals[u]>0).sum(),higher_than_every_case=above[u],vs_control=h[u].mean(),above_controls=(h[u]>0).sum(),role_p=(abs(alt[u])>=abs(test[u])-1.e-10).mean()))
        eps=1.e-10;gene_set=[p.index.get_loc(g) for g in prior.gene if g in p.index]
        matched=np.argsort(np.abs(p.mean(axis=1).values-p.iloc[i].mean()),kind='stable')[1:1001]
        assert i not in matched
        checks.append(dict(scale=key,genes=len(test),all_higher=above.sum(),all_higher_and_effect_ge_BIRC3=(above&(test>=test[i]-eps)).sum(),min_family_ge_BIRC3=(vals.min(axis=1)>=vals[i].min()-eps).sum(),effect_ge_BIRC3=(test>=test[i]-eps).sum(),matched_n=len(matched),matched_joint=(above[matched]&(test[matched]>=test[i]-eps)).sum(),prior_retained=len(gene_set),prior_max_p=(np.abs(alt[gene_set]).max(axis=0)>=abs(test[i])-eps).mean(),all_max_p=(np.abs(alt).max(axis=0)>=abs(test[i])-eps).mean()))
    save(rows,'family_counts');save(checks,'family_specificity')
if __name__=='__main__':analysis()
