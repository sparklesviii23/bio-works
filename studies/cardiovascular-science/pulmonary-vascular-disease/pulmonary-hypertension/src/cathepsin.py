"""Independent contrasts for CTSS in pulmonary lesions and ventricular biopsies."""
import gzip, hashlib, tarfile, re
from scipy.io import mmread
from common import *
from geo import geo, meta

my = 'LST1 TYROBP FCER1G AIF1 CSF1R'.split()
end = 'CDH5 KDR VWF CLDN5 EMCN'.split()
keys=['CTSS']+my+end
plans = {'ctss':'767396a24261dbf1992a3855efdbf01e3f8453c54c648e1fddf253a5c76120aa',
         'ctss_scale':'9b822e43abfaac00dde2aa795f7dbd09c21699c472eb070ac638eab97e22116b'}

def check():
    for k,v in plans.items():
        assert hashlib.sha256(Path('paper/plans',k+'.tex').read_bytes()).hexdigest()==v

def gene_rows(x):
    y=x.iloc[:,8:].copy()
    y.index=x.iloc[:,1]
    y=y.loc[keys].T
    assert y.shape[1]==len(keys)
    return y

def align(y,k):
    if k==291508:
        l,r='-RV','-IVS'
    else:
        l,r='-BL' if k==249696 else '-preBL','-FU'
    def sub(v):
        z=y.loc[y.index.str.contains(v)].copy()
        z.index=z.index.str.extract(r"(\d+)",expand=False).astype(int)
        assert z.index.is_unique
        return z
    a,b=sub(l),sub(r)
    j=a.index.intersection(b.index)
    return b.loc[j]-a.loc[j]

def bulk():
    data=PR/'p4/data'
    w=pd.read_excel(data/'tables4.xlsx',sheet_name=9).set_index("Patient ID")
    j=w.index[w.iloc[:,9].notna()].dropna().astype(int)
    ph=pd.read_csv(PR/'p4/results/linked.csv').set_index('Patient ID')
    assert set(ph.index[ph.paired])==set(j) and len(j)==21
    m=meta(data/'m249696.gz')
    assert (m.title.str.contains('-FU')==m.source_name_ch1.str.contains('septum')).all()
    pairs={}
    xref={}
    for k,v in [(249696,395),(249694,327),(291508,300)]:
        x=pd.read_table(data/f'GSE{k}_ext{v}_rnaseq.txt.gz',low_memory=False)
        y=gene_rows(x)
        a=x.iloc[:,8:]
        cp=y.div(a.sum(),axis=0)*1e6
        g=a[(a>0).all(axis=1)]
        mrat=g.div(np.exp(np.log(g).mean(axis=1)),axis=0).median()
        normalized=y.div(mrat,axis=0)
        xref[k]=a.set_axis(x.iloc[:,0])
        for method,b in [('supplied',y),('cpM',cp),('median ratio',normalized)]:
            z=align(np.log2(b+1),k)
            if k==249696:
                assert len(z)==22
                pairs['all title pairs',method]=z
                pairs['clinical pairs',method]=z.loc[j]
            else:
                pairs['septal' if k==249694 else 'anatomy',method]=z
    cols=xref[249694].columns.intersection(xref[249696].columns)
    idx=xref[249694].index.intersection(xref[249696].index)
    assert len(cols)==3
    vals=[]
    for c in cols:
        a,b=[xref[k].loc[idx,c] for k in (249694,249696)]
        ok=(a>50)&(b>50)
        vals.append(dict(common=len(idx),same=(a==b).sum(),n=ok.sum(),raw_vs_supplied=stats.spearmanr(a,b).statistic,
                  median_ratio=np.median(a[ok]/b[ok]),ratio_log_sd=np.log2(a[ok]/b[ok]).std()))
    save(vals,'ctss_overlap')
    rows=[]
    cor=[]
    def describe(q):
        return dict(n=len(q),up=(q>0).sum(),mean=q.mean(),sd=q.std(),**dict(zip(['lo','hi'],stats.ttest_1samp(q,0).confidence_interval())))
    for (group,method),z in pairs.items():
        a=z.CTSS
        d=z[my].mean(axis=1)
        for label,r in [('CTSS',a),('myeloid',d),('CTSS minus myeloid',a-d)]:
            rows.append(dict(group=group,method=method,measure=label,**describe(r)))
        if group=='clinical pairs':
            for label,b in [('myeloid',d),('PVR',ph.postPVR-ph.PVR)]:
                t=pd.concat([a,b],axis=1).dropna()
                rho,p=stats.spearmanr(*t.values.T)
                cor.append(dict(method=method,against=label,n=len(t),rho=rho,approx_p=p))
            for label,q,u in [('CTSS',a,pairs['anatomy',method].CTSS),
                 ('CTSS minus myeloid',a-d,pairs['anatomy',method].CTSS-pairs['anatomy',method][my].mean(axis=1))]:
                t=stats.ttest_ind(q,u,equal_var=False)
                lo,hi=t.confidence_interval()
                rows.append(dict(group='clinical minus anatomy',method=method,measure=label,n=len(q)+len(u),mean=q.mean()-u.mean(),lo=lo,hi=hi))
    save(rows,'ctss_pairs')
    save(cor,'ctss_association')


def profiles(tar,accession,rep):
    names=[x for x in tar.getnames() if x.startswith(accession+'_')]
    def file(s):
        name,=[n for n in names if n.endswith(s)]
        return gzip.GzipFile(fileobj=tar.extractfile(name))
    g=pd.read_table(file('features.tsv.gz'),header=None)
    # Count the barcodes in a stream. Only barcodes above the gene floor need a dense panel.
    with file('barcodes.tsv.gz') as f:
        n=sum(c.count(b"\n") for c in iter(lambda:f.read(1048576),b''))
    x=mmread(file('matrix.mtx.gz')).tocsc()
    assert x.shape==(len(g),n) and x.min()>=0 and np.issubdtype(x.dtype,np.integer)
    x.eliminate_zeros()
    rr=np.diff(x.indptr)
    sizes=np.empty(n,dtype=np.int32)
    for i in range(0,n,400000):
        z=x[:,i:i+400000]
        sizes[i:i+400000]=np.asarray(z.sum(axis=0)).ravel()
    extra=['PTPRC','CD68','CD14','PECAM1','RAMP2','ESAM']
    rows=g.index[g[1].isin(keys+extra)]
    assert len(rows)==len(keys+extra)
    a=np.flatnonzero(rr>=300)
    z=x[:,a].tocsr()
    y=pd.DataFrame(z[rows].toarray().T,columns=g[1].iloc[rows])
    assert set(y.columns)==set(keys+extra)
    y['total']=sizes[a]
    y['genes']=rr[a]
    y['mito']=np.asarray(z[g[1].str.startswith("MT-").values].sum(axis=0)).ravel()/y.total.clip(lower=1)
    idx,=g.index[g[1]=='CTSS']
    c=x[[idx]].tocoo()
    amb_genes={s:x[[g.index[g[1]==s][0]]].tocoo() for s in extra}
    blank=[]
    for lo,hi in [(1,9),(10,50),(51,100)]:
        bg=(sizes>=lo)&(sizes<=hi)
        total=sizes[bg].sum()
        cg=c.data[bg[c.col]].sum()
        blank.append(dict(specimen=rep,lower=lo,upper=hi,n=bg.sum(),total=total,CTSS=cg,pool_fraction=cg/total,**{s:m.data[bg[m.col]].sum() for s,m in amb_genes.items()}))
    y.attrs['n']=n
    y.attrs['blank']=blank
    assert g[1].str.startswith('MT-').sum()>5
    y['end']=(y[end]>0).sum(axis=1)
    y['my']=(y[my]>0).sum(axis=1)
    return y

def comparison(y,rule,rep):
    d,b,mc,mito,lo,hi=rule
    t=y.loc[y.genes.between(lo,hi)&(y.mito<=mito)&(y.total>0)].copy()
    m=t.my.ge(d)
    e=t.end.ge(d)
    if b=='strict':
        a=m&t.end.eq(0)
        f=e&t.my.eq(0)
    else:
        a=m&~e
        f=e&~m
    row=dict(rule=b,threshold=d,min_cells=mc,max_mito=mito,min_genes=lo,max_genes=hi,specimen=rep,
             n_total=y.attrs["n"],retained=len(t),ambiguous=(e&m).sum(),ctss=t.CTSS.sum(),leftout=t.CTSS[~(a|f)].sum()/t.CTSS.sum())
    assert not (a&f).any()
    for k,u in [('my',a),('end',f)]:
        w=t.loc[u]
        row.update({k+'_'+key:item for key,item in dict(n=len(w),detection=(w.CTSS>0).mean(),
            fraction=w.CTSS.sum()/t.CTSS.sum(),log2=np.log2(1+1e6*w.CTSS.sum()/w.total.sum()) if len(w) else np.nan,
            median_depth=w.total.median()).items()})
    row['eligible']=min(row['my_n'],row['end_n'])>=mc
    row['difference']=row['my_log2']-row['end_log2']
    return row

def holdout(y,rep):
    t=y.loc[y.genes.between(300,6000)&(y.mito<=.2)]
    a=t[(t.my>=2)&(t.end<2)]
    b=t[(t.end>=2)&(t.my<2)]
    u=a.CTSS.sum()/a.total.sum()
    v=b.CTSS.sum()/b.total.sum()
    for symbol in ['CTSS','PTPRC','CD68','CD14','PECAM1','RAMP2','ESAM']:
        m=a[symbol].sum()/a.total.sum()
        e=b[symbol].sum()/b.total.sum()
        yield dict(specimen=rep,symbol=symbol,my_cpm=1e6*m,end_cpm=1e6*e,ratio=e/m if m else np.nan,
                   total_my=a.total.sum(),total_end=b.total.sum(),my_counts=a[symbol].sum(),end_counts=b[symbol].sum(),log2diff=np.log2((1+1e6*m)/(1+1e6*e)))
    for row in y.attrs['blank']:
        c=row['pool_fraction']
        row.update(end_fraction=v,my_fraction=u,required_ambient=v/c if c else np.inf,required_myeloid=v/u)

def pea():
    records=[]
    controls=[]
    ambient=[]
    rules=[(2,'primary',20,.2,300,6000),(3,'sensitivity',10,.2,300,6000),
           (2,'strict',20,.2,300,6000),(2,'alternate',20,.1,500,5000)]
    with tarfile.open(geo(271435,"RAW.tar")) as f:
        ids=meta(geo(271435)).geo_accession.tolist()
        assert len(set(ids))==5
        for rep,acc in enumerate(ids,1):
            t=profiles(f,acc,rep)
            controls.extend(holdout(t,rep))
            ambient.extend(t.attrs["blank"])
            records.extend(comparison(t,r,rep) for r in rules)
    save(controls,"ctss_controls")
    save(ambient,"ctss_ambient")
    save(records,'ctss_cells')
    out=[]
    for k,d in pd.DataFrame(records).groupby("rule"):
        v=d[d.eligible]
        s=v.difference
        nt=(s!=0).sum()
        out.append(dict(rule=k,retained=d.retained.sum(),ambiguous=d.ambiguous.sum(),n=len(s),pos=(s>0).sum(),
           p_sign=stats.binomtest((s>0).sum(),nt).pvalue if nt else np.nan,
           lo=s.min(),median=s.median(),hi=s.max(),
           my_median_detect=v.my_detection.median(),end_median_detect=v.end_detection.median(),
           my_fraction=np.average(v.my_fraction,weights=v.ctss) if len(s) else np.nan,
           end_fraction=np.average(v.end_fraction,weights=v.ctss) if len(s) else np.nan,
           my_median=v.my_fraction.median(),end_median=v.end_fraction.median()))
    save(out,'ctss_specimens')

if __name__=="__main__":
    check()
    bulk()
    pea()
