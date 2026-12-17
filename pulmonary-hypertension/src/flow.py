"""Independent contrasts on the two studies of arterial cells. See paper/plans/loads.tex."""
from common import np,pd,S,stats,standard,save,multipletests
from geo import geo,meta
from pathlib import Path
import hashlib
from functools import lru_cache

PLAN='055fc2159cf374af5a521edf49177981de6222bd6c2aa895ec591aba087f3e29'
G=S+['KLF2','KLF4','NOS3']
P={'seven':S,'CCN':S[-2:],'shear_reference':G[-3:],'matrix':S[2:5],**{g:[g] for g in G}}

def score(raw,idmap):
    x=raw.T
    assert (x>=0).all().all() and (x.notna()).all().all()
    x=x.div(x.sum(axis=1),axis=0)*1.e6
    y=x.loc[:,[idmap[g] for g in G]]
    y.columns=G
    lcpm=np.log2(1+y)
    Z=standard(lcpm)
    res={}
    for scale,X in [('z',Z),('log',lcpm)]:
        for key,panel in P.items():
            res[scale+'.'+key]=X[panel].mean(axis=1,skipna=False)
    return pd.DataFrame(res)

def key(s,series):
    ident,group=s.split('_')[0].split('-',1)
    g=group.upper().replace('-','')
    category={'HIGH':'HFLP','LOW':'LFLP','STATIC':'STATIC'}.get(g,g)
    return ident,category,str(series)

def arterial():
    t=meta(geo(303084))
    t['source']=t.title.str.split().str[1]
    t['category']=np.where(t.shear=='Static','STATIC',t.shear.str[0]+'F'+t.pressure.str[0]+'P')
    t=t.set_index(['source','category','round'])
    assert len(t)==72 and t.index.is_unique
    tables=[];lookup=None;qc=[]
    for b in [1,2]:
        d=pd.read_table(geo(303084,f'GeneCounts{b}.tsv.gz'),low_memory=False)
        d.GeneName=d.GeneName.replace({'CTGF':'CCN2','CYR61':'CCN1'})
        f=d.loc[d.GeneName.isin(G),['GeneID','GeneName']].set_index('GeneName')
        assert len(f)==len(G)==len(f.index.unique())
        m=f.GeneID.to_dict()
        if lookup is not None:assert lookup==m
        lookup=m
        x=d.iloc[:,6:].copy()
        x.index=d.GeneID
        z=score(x,m)
        z.index=pd.MultiIndex.from_tuples([key(k,b) for k in z.index],names=t.index.names)
        tables.append(z)
        qc.append(dict(study=303084,round=b,genes=len(x),samples=x.shape[1],min_total=x.sum().min(),max_total=x.sum().max(),nonfinite=int(z.isna().sum().sum())))
    z=pd.concat(tables)
    assert z.index.is_unique and set(z.index)==set(t.index)
    phen=t.reset_index()[['source','disease','round']].drop_duplicates().set_index('source')
    assert len(phen)==18 and phen.index.is_unique
    z=z.droplevel('round').sort_index()
    def f(tag):return z.xs(tag,level='category')
    shear=f('HFLP')-f('LFLP')
    hi=(f('HFHP')-f('HFLP')).dropna(how='all')
    lo=(f('LFHP')-f('LFLP')).dropna(how='all')
    assert len(shear)==18 and len(hi)==len(lo)==9
    return {'shear':shear,'pressure':(hi+lo)/2,'interaction':hi-lo,'pressure_high_shear':hi,'pressure_low_shear':lo,'high_static':f('HFLP')-f('STATIC'),'low_static':f('LFLP')-f('STATIC')},phen,lookup,qc

def smc(idmap,qc):
    t=meta(geo(277556))
    raw=pd.read_csv(geo(277556,'counts.csv.gz'),index_col=0)
    assert set(raw.columns)==set(t.title) and raw.index.is_unique
    z=score(raw,idmap)
    qc.append(dict(study=277556,round=1,genes=len(raw),samples=raw.shape[1],min_total=raw.sum().min(),max_total=raw.sum().max(),nonfinite=int(z.isna().sum().sum())))
    z.index=pd.MultiIndex.from_tuples([(i.split('_')[0],i.split('_')[3]) for i in z.index],names=['source','arm'])
    def arm(k):return z.xs(k,level='arm')
    return {'antibody':arm('M200')-arm('IgG'),'compound':arm('MR5854')-arm('Veh')}

@lru_cache(maxsize=6)
def signs(n):
    assert 0<n<=18
    return (np.arange(2**n,dtype=np.int32)[:,None]>>np.arange(n,dtype=np.int32)&1)*2.-1.

def summaries(d,k,study,group):
    d=d.dropna(axis=1)
    n=len(d);est=d.mean()
    dlt=stats.t.ppf(.975,n-1)*d.std(ddof=1)/np.sqrt(n)
    v=d.to_numpy()
    count=np.zeros(v.shape[1],int)
    for start in range(0,2**n,16384):
        w=signs(n)[start:start+16384]@v
        count+=np.sum(abs(w)>=np.abs(v.sum(axis=0))-1.e-10,axis=0)
    for i,tag in enumerate(d):
        scale,measure=tag.split('.')
        yield dict(study=study,contrast=k,group=group,scale=scale,measure=measure,n=n,mean=est[tag],lo=est[tag]-dlt[tag],hi=est[tag]+dlt[tag],positive=(d[tag]>0).sum(),p=count[i]/2**n)

def main():
    assert hashlib.sha256(Path('paper/plans/loads.tex').read_bytes()).hexdigest()==PLAN
    out=[]
    fs,ph,gids,qc=arterial()
    for k,d in fs.items():
        out+=list(summaries(d,k,303084,'pooled'))
        for field in ['disease','round']:
            for name,r in d.groupby(ph.loc[d.index,field]):
                out+=list(summaries(r,k,303084,field+'_'+str(name)))
    for k,d in smc(gids,qc).items():
        out+=list(summaries(d,k,277556,'pooled'))
    dat=pd.DataFrame(out)
    test=(dat.group=='pooled')&(dat.scale=='z')&(dat.measure=='seven')&dat.contrast.isin(['pressure','interaction','shear'])
    assert test.sum()==3
    dat.loc[test,'holm_primary']=multipletests(dat.loc[test,'p'],method='holm')[1]
    save(qc,'flow_qc')
    save(dat,'flow')
    print(dat.loc[test].round(5).to_string(index=False))
if __name__=='__main__':main()
