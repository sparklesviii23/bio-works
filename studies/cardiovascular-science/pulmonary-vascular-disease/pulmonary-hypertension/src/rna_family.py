"""Condition on each selected site set. Compare the TGFBI mean to gene- and depth-selected statistics."""
from pseudouridine import read,perm
from common import np,pd,bh,save

def test(X,W):
    z=X.to_numpy()
    valid=z.std(axis=1,ddof=1)>1.e-12
    std=z[valid]/z[valid].std(axis=1,ddof=1)[:,None]
    T=np.abs(W@std.T)
    p=(T>=T[0]-1.e-10).mean(axis=0)
    values=pd.DataFrame(dict(raw=p,bh=bh(p),max_p=(T.max(axis=1)[:,None]>=T[0]-1.e-10).mean(axis=0),diff=z[valid]@W[0],stat=T[0]),index=X.index[valid])
    return T.max(axis=1),values

def main():
    m,tags=read()
    rate=[];depth=[]
    for chan in ['Treat','Input']:
        h,n=[m[[key+'_'+chan+'_'+col for key in tags]].to_numpy(dtype=float) for col in ['gap','depth']]
        depth.append(n.min(axis=1))
        rate.append(np.divide(h,n,out=np.full_like(h,np.nan),where=n>0))
    d=pd.DataFrame(rate[0]-rate[1])
    W=perm(10,5);level=np.minimum(*depth)
    labels=m.SYMBOL
    known=labels.notna()&labels.str.fullmatch('[A-Za-z0-9._-]+',na=False)
    assert d.shape==(65736,10) and W.shape==(252,10)
    rows=[];maxima=[]
    depths=[1,5,10,20]
    sites=[]
    for nmin in depths:
        allow=level>=nmin
        # The site sets are nested and each site statistic uses all ten people.
        # The maximum over all thresholds is exactly the maximum at the first one.
        X=d.loc[allow]
        upper,s=test(X,W)
        sites.append(upper)
        for floor in [1,3,5,11]:
            z=d.loc[allow&known].groupby(labels)
            y=z.mean().loc[z.size()>=floor]
            if len(y)==0:continue
            u,dat=test(y,W)
            maxima.append(u)
            target=dat.loc['TGFBI'] if 'TGFBI' in dat.index else pd.Series(dtype=float)
            rows.append(dict(min_depth=nmin,sites_per_gene=floor,genes=len(dat),min_raw=dat.raw.min(),min_BH=dat.bh.min(),BH_hits=(dat.bh<.05).sum(),min_maxT=dat.max_p.min(),maxT_hits=(dat.max_p<.05).sum(),perfect_label_separation=(dat.raw<=2/252+1.e-12).sum(),TGFBI_delta=target.get('diff'),TGFBI_raw=target.get('raw'),TGFBI_BH=target.get('bh'),TGFBI_maxT=target.get('max_p'),TGFBI_stat=target.get('stat')))
    z=np.max(sites,axis=0)
    assert np.allclose(z,sites[0],atol=1.e-10)
    gene=np.max(maxima,axis=0)
    out=pd.DataFrame(rows)
    out['TGFBI_across_depth_and_gene_filters']=[np.mean(gene>=v-1.e-10) if np.isfinite(v) else np.nan for v in out.TGFBI_stat]
    out['site_omnibus_p']=np.mean(z>=z[0]-1.e-10)
    out['gene_omnibus_p']=np.mean(gene>=gene[0]-1.e-10)
    assert np.isclose(out.iloc[0].TGFBI_delta,.0683559,atol=1.e-6)
    save(out,'rna_gene_tests')
    # Describe the largest statistics in the first family after the global checks.
    allow=level>=1
    subset=d.loc[allow&known].groupby(labels)
    upper,allgenes=test(subset.mean(),W)
    leads=[]
    for gene in list(allgenes.nlargest(4,'stat').index)+['TGFBI']:
        r=allgenes.loc[gene];sel=(allow&known&labels.eq(gene))
        v=m.loc[sel]
        a,b=[v[[x+'_Treat_'+k for x in tags]].to_numpy(dtype=float) for k in ['gap','depth']]
        leads.append(dict(gene=gene,available=len(v),all_sites=labels.eq(gene).sum(),min_treat_depth=b.min(),median_treat_depth=np.median(b),PH_gaps=a[:,:5].sum(),PH_opportunities=b[:,:5].sum(),control_gaps=a[:,5:].sum(),control_opportunities=b[:,5:].sum(),delta=r['diff'],raw=r['raw'],q=r['bh'],maxT=r['max_p'],maxT_across_filters=np.mean(np.max(maxima,axis=0)>=r['stat']-1.e-10)))
    save(leads,'rna_gene_followup')

if __name__=='__main__':main()
