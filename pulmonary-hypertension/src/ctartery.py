"""Exploratory CTSS contrasts in arterial tissue. Only anonymous summaries leave the script."""
from common import *
from cathepsin import my,keys
import gzip,tarfile,io,itertools
from geo import meta,geo

def gpl570(d):
    with gzip.open(d/'p570.gz','rt',errors='ignore') as f:
        for s in f:
            if s.startswith('ID\t'):
                break
        ids={c[0]:c[2] for r in f if len(c:=r.strip().split('\t'))>=3 and c[2] in keys}
    with gzip.open(d/'m130391.gz','rt') as f:
        for s in f:
            if s.startswith('!series_matrix_table_begin'):
                break
        t=pd.read_table(f,index_col=0,comment="!").loc[list(ids)]
    m=meta(d/'m130391.gz').set_index('geo_accession').loc[t.columns].diagnosis
    assert np.isfinite(t).all().all() and t.max().max()<25
    a=t.set_axis([ids[x] for x in t.index])
    y=a.groupby(level=0).mean().T
    for i in [x for x in ids if ids[x]=='CTSS']:
        y[i]=t.loc[i]
    return y,m

def star(d):
    p=d/'GSE84538_RAW.tar'
    m=meta(d/'m84538.gz').set_index('geo_accession')['sample type']
    g=dict(zip(keys,["ENSG00000163131","ENSG00000204482","ENSG00000011600","ENSG00000158869","ENSG00000204472","ENSG00000182578"]))
    arrays={}
    with tarfile.open(p) as tar:
        for n in tar.getnames():
            sample=n.split('_')[0]
            x=pd.read_table(gzip.GzipFile(fileobj=tar.extractfile(n)),index_col=0,header=None,skiprows=4)
            assert x.index.is_unique and x.shape[1]==3
            if m.loc[sample]=='Aorta':
                continue
            assert len(x)>40000 and x[3].sum()>x[2].sum()
            for k in (3,1):
                arrays.setdefault(k,{})[sample]=np.log2(1+1e6*x.loc[list(g.values()),k]/x[k].sum())
    for k,data in arrays.items():
        t=pd.DataFrame(data).T
        assert t.shape==(11,6)
        yield t.set_axis(list(g),axis=1),m.loc[t.index],k

def exact(d,a):
    order=list(itertools.combinations(range(len(a)),int(a.sum())))
    w=np.zeros((len(order),len(a)))
    w[np.arange(len(w))[:,None],np.array(order)]=1
    diffs=(w/a.sum()-(1-w)/(~a).sum())@d.values
    obs=(a.astype(float)/a.sum()-(~a).astype(float)/(~a).sum())@d.values
    assert np.isfinite(diffs).all()
    return dict(zip(d.columns,zip(obs,(np.abs(diffs)>=abs(obs)-1e-10).mean(axis=0))))

def report(z,m,label,ref):
    idx=m.isin(['CTEPH',ref])
    a=m.loc[idx].eq('CTEPH').values
    u=z.loc[idx]
    t=pd.DataFrame({'CTSS':u.CTSS,'myeloid':u[my].mean(axis=1)})
    t['CTSS minus myeloid']=t.CTSS-t.myeloid
    for k in u.columns:
        if k.endswith('_at'):
            t[k]=u[k]
    info=exact(t,a)
    for k,(b,p) in info.items():
        yield dict(series=label,reference=ref,measure=k,n_case=a.sum(),n_ref=(~a).sum(),diff=b,permutation_p=p,case_mean=t[k][a].mean(),reference_mean=t[k][~a].mean())

if __name__=="__main__":
    d=PR/"p3/data"
    rows=[]
    y,m=gpl570(d)
    for ref in ['Control','IPAH']:
        rows.extend(report(y,m,'GSE130391',ref))
    for y,m,k in star(d):
        for ref in ['Control','PAH']:
            rows.extend(report(y,m,'GSE84538 STAR '+str(k),ref))
    save(rows,"ctss_artery")
