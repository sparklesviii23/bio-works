"""Summarize partial read counts across samples and strata without exporting identifiers."""
from mirna_reads import acquire
from valve import sample,source
from common import *

def stratify(meta,counts):
    m=meta.copy()
    m=m[m.groupby(['male','batch']).case.transform("nunique")==2]
    assert len(m)==64 and m.case.sum()==35
    strata=m.groupby(['male','batch']).indices
    X=pd.get_dummies(m.batch+'_'+m.male.astype(str),dtype=float).values
    y=counts.loc[m.index].values
    g=m.case.values
    assert len(strata)==5
    def residual(a):
        return a-X@np.linalg.lstsq(X,a,rcond=None)[0]
    z=residual(y)
    d=residual(g)
    stat=g@z/(d@d)
    rng=np.random.default_rng(20261216)
    n=np.zeros(len(stat),int)
    for k in range(50):
        u=np.tile(g,(500,1))
        for idx in strata.values():
            u[:,idx]=rng.permuted(u[:,idx],axis=1)
        vals=abs(u@z/(d@d))
        n+=(vals>=abs(stat)-1e-10).sum(axis=0)
    return pd.DataFrame(dict(measure=counts.columns,n=len(m),cases=g.sum(),strata=len(strata),delta=stat,permutation_p=(n+1)/25001))

def main():
    q=acquire().set_index('alias')
    m=sample(325416,'cell type')
    c=pd.read_csv(source(325416),sep=";",index_col=0)
    assert m.index.is_unique and set(m.index)==set(c.index)==set(q.index)
    c=c.loc[m.index]
    q=q.loc[m.index]
    b=c["hsa-miR-550a-3p"]
    assert np.array_equal(b,c["hsa-miR-550b-2-5p"]) and (q.n<q.read_count).all()
    rows=[]
    t=pd.DataFrame(index=q.index)
    for key in ['A22_start','B22_start','A22_window','B22_window','Anew_window','Bnew_window','16-5p_sense_start','16-5p_antisense_start','451a_sense_start','451a_antisense_start']:
        v=q[key]
        target=b
        for marker in ('16-5p','451a'):
            if key.startswith(marker):target=c['hsa-miR-'+marker]
        t[key]=np.log2(1+v/q.n*1e6)
        rho=stats.spearmanr(v/q.n,target/q.read_count).statistic if v.nunique()>1 else np.nan
        rows.append(dict(match=key,n=len(q),total_reads=q.n.sum(),whole_reads=q.read_count.sum(),
                         matches=v.sum(),positive=sum(v>0),deposited=target.sum(),rho=rho,median_per_million=(v/q.n*1e6).median()))
    save(rows,"mirna_read_support")
    out=[]
    for a,h in [('A22_start','B22_start'),('A22_window','B22_window'),('Anew_window','Bnew_window')]:
        u=q[a]
        v=q[h]
        t[a+"+B"]=np.log2(1+(u+v)/q.n*1e6)
        out.append(dict(first=a,second=h,both=sum((u>0)&(v>0)),only_first=sum((u>0)&(v==0)),only_second=sum((u==0)&(v>0)),
                        neither=sum((u==0)&(v==0)),first_fraction=u.sum()/(u+v).sum()))
    t['supplied_per_total_reads']=np.log2(1+1e6*b/q.read_count)
    t['supplied_per_matrix_total']=np.log2(1+1e6*b/c.sum(axis=1))
    save(out,"mirna_orientation")
    save(stratify(m,t),"mirna_read_strata")

if __name__=="__main__":main()
