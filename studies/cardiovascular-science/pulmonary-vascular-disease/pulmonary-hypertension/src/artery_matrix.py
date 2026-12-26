"""Molecular comparisons in the conduit artery study and two other arterial series."""
from artery import workbook, values, GROUPS, np, pd, stats, save
from common import PR,bh
from geo import geo,meta
from pathlib import Path
from statsmodels.stats.multitest import multipletests
from scipy.optimize import linear_sum_assignment
import gzip,tarfile,hashlib,itertools
from functools import lru_cache

KEY=["LOX","LOXL2"]
ENSG=["ENSG00000113083","ENSG00000134013"]


def original():
    d=meta(geo(236251)).set_index("geo_accession")
    with tarfile.open(geo(236251,"RAW.tar")) as f:
        dat={i.name.split("_")[0]:pd.read_table(gzip.GzipFile(fileobj=f.extractfile(i)),
                                      index_col=0,header=None)[1]for i in f}
    c=pd.DataFrame(dat).T.loc[d.index]
    w=workbook()
    tab=np.vstack([w("S4")[3:],w("S5")[3:],w("S6")[3:]])
    a=c[tab[:,0]].to_numpy()
    b=tab[:,16:].astype(float).T
    assert a.shape==b.shape==(28,220)
    assert len(set(tab[:,0]))==220
    assert list(tab[np.isin(tab[:,1],KEY),0])==ENSG
    errors=[];paths=[]
    for fit in ("odd","even","all"):
        idx={"odd":slice(0,None,2),"even":slice(1,None,2),"all":slice(None)}[fit]
        h,k=a[:,idx],b[:,idx]
        scale=(h@k.T)/(h*h).sum(axis=1,keepdims=True)
        residual=abs(a[:,None,:]*scale[:,:,None]-b[None,:,:])
        l2=np.linalg.norm(residual[:,:,idx],axis=2)
        ix,order=linear_sum_assignment(l2)
        assert np.array_equal(order,l2.argmin(axis=1))
        assert np.array_equal(ix,np.arange(28))
        paths.append(order)
        tmax=abs(residual[ix,order]).max()
        group=d.disease.str.startswith("left").astype(int)+2*d.disease.str.startswith("pulmonary").astype(int)
        assert np.array_equal(np.where(order<8,0,np.where(order<13,1,2)),group.values)
        errors.append(dict(fit=fit,n=len(a),values=a.size,genes=h.shape[1],max_error=tmax,
                      worst_norm=l2[ix,order].max(),second_min_norm=np.sort(l2)[:,1].min(),
                      min_scale=min(scale[ix,order]),max_scale=max(scale[ix,order])))
        assert tmax<.0001
    assert len({tuple(v)for v in paths})==1
    save(errors,"artery_counts")
    logs=[]
    for name in KEY+["COL1A1"]:
        row=tab[tab[:,1]==name][0]
        for j,g in enumerate(["LHD","PH_LHD"]):
            logs.append(dict(gene=name,group=g,reference="donor",reported_log2fc=row[9+3*j],
                  reported_q=row[10+3*j]))
    save(logs,"artery_reported")
    assert (c[ENSG].to_numpy()>0).all()
    return np.log2(c[ENSG].values),group.values


def archive():
    base=PR/"p3";d=base/"data"
    out=[]
    with gzip.open(d/"p570.gz","rt",errors="ignore") as f:
        ids={v[0]:v[2] for line in f if len(v:=line.rstrip("\n").split("\t"))>2 and v[2] in KEY}
    with gzip.open(d/"m130391.gz","rt") as f:
        for line in f:
            if "series_matrix_table_begin" in line:break
        mat=pd.read_table(f,index_col=0,comment="!").loc[list(ids)]
    x=mat.set_axis([ids[k]for k in mat.index]).groupby(level=0).mean().T
    m=meta(d/"m130391.gz").set_index("geo_accession").diagnosis
    out.append(("130391","IPAH","donors",x,m))
    m=meta(d/"m84538.gz").set_index("geo_accession")["sample type"]
    data={}
    with tarfile.open(d/"GSE84538_RAW.tar") as f:
        for i in f:
            y=pd.read_table(gzip.GzipFile(fileobj=f.extractfile(i)),index_col=0,header=None,skiprows=4)
            assert y.index.is_unique and set(ENSG)<=set(y.index)
            data[i.name[:10]]=np.log2(1+1e6*y.loc[ENSG,1]/y[1].sum())
    x=pd.DataFrame(data).T.set_axis(KEY,axis=1)
    out.append(("84538","PAH","additional_donors",x,m))
    for k,target,f,x,m in out:
        s=pd.read_csv(base/"results"/(f+".csv"),index_col=0)
        s=s[s.contrast.eq(k+" artery "+target)]
        assert set(s.index)==set(m[m.isin([target,"Control"])].index)
        assert np.array_equal(s.case.values,m.loc[s.index].eq(target).values)
        err=abs(s[KEY].values-x.loc[s.index,KEY].values).max()
        assert err<1e-8,err
        yield k,s[KEY].values,s.case.values==1,err


@lru_cache(None)
def assignment(n,k):
    return np.fromiter(itertools.chain.from_iterable(itertools.combinations(range(n),k)),
                       dtype=np.int16).reshape(-1,k)


def test(y,g):
    v=np.asarray(y,dtype=float);k=sum(g)
    ix=assignment(len(v),min(k,len(g)-k))
    delta=v[g].mean()-v[~g].mean()
    total=v[ix].sum(axis=1)
    diff=total/ix.shape[1]-(v.sum()-total)/(len(v)-ix.shape[1])
    obs=int((abs(diff)>=abs(delta)-1e-10).sum())
    u=stats.mannwhitneyu(v[g],v[~g],method="asymptotic")
    return dict(n0=sum(~g),n1=sum(g),delta=delta,mean0=v[~g].mean(),mean1=v[g].mean(),
                auc=u.statistic/sum(g)/sum(~g),at_least=obs,allocations=len(ix),p=obs/len(ix))


def contrast():
    assert hashlib.sha256(Path("paper/plans/lox.tex").read_bytes()).hexdigest()=="6e360c5ac4280a010ce7990991a1500180a8caa3a6f50e61c14a4235d260a172"
    t,g=original();rows=[]
    def record(series,ref,v,case,err):
        standardized=(v-v.mean(axis=0))/v.std(axis=0,ddof=1)
        for k,r in [("difference",v[:,1]-v[:,0]),("standard",standardized[:,1]-standardized[:,0])]:
            rows.append(dict(series=series,reference=ref,measure=k,input_error=err,**test(r,case)))
    for i,ref in enumerate(["donor","LHD"]):
        ok=(g==i)|(g==2)
        record("236251",ref,t[ok],g[ok]==2,0)
    for k,v,y,e in archive():record(k,"control",v,y,e)
    d=pd.DataFrame(rows)
    ok=(d.series!="236251")&d.measure.eq("difference")
    d.loc[ok,"holm"]=multipletests(d.loc[ok,"p"],method="holm")[1]
    save(d,"artery_lox")


def matrix():
    w=workbook();c=w(4);l=w("S8")
    rows=[]
    for name,v,k in [("collagen_parts",c[5:14],1),("collagen_area",c[5:14],5),
          ("collagen_volume",c[5:14],9),("type_I",c[17:25],1),("type_V_145",c[17:25],5),
          ("type_V_32",c[17:25],9),("AGE_area",c[28:],1),("LOX_intensity",l[4:16],1),
          ("LOX_area",l[4:16],5),("LOX_beta",l[20:],1)]:
        data=[values(v,k+j) for j in range(3)]
        assert min(map(len,data))>=5
        for a,b in [(0,1),(0,2),(1,2)]:
            x,y=data[a],data[b]
            y0=np.r_[x,y]
            r=test(y0,np.arange(len(y0))>=len(x))
            rows.append(dict(measure=name,reference=GROUPS[a],group=GROUPS[b],ratio=y.mean()/x.mean(),**r))
    t=pd.DataFrame(rows)
    t["bh30"]=bh(t.p)
    save(t,"artery_protein")


if __name__=="__main__":
    contrast()
    matrix()
