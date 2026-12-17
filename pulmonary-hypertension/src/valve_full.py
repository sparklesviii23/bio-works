"""Run the frozen complete-file analysis. No participant-level score is exported."""
from pathlib import Path
import math
import numpy as np
import pandas as pd
from common import save,bh,stats
from valve_files import files,panel
from assignment_exact import compile_engine,calc
from valve_verify import check

A="hsa-miR-550a-3p"
B="hsa-miR-550b-2-5p"


def design(m):
    v=m[m.groupby(["male","batch"]).case.transform("nunique")==2]
    x=pd.get_dummies(v.batch+"_"+v.male.astype(str),dtype=float).values
    g=v.case.values
    groups=v.groupby(["male","batch"]).indices
    assert len(v)==64 and sum(g)==35 and len(groups)==5
    def residual(u):
        return u-x@np.linalg.lstsq(x,u,rcond=None)[0]
    h=residual(g); info=h@h
    assert abs(g@h-info)<1e-10
    rng=np.random.default_rng(20261216)
    blocks=[]
    for j in range(50):
        u=np.tile(g,(500,1))
        for idx in groups.values():
            u[:,idx]=rng.permuted(u[:,idx],axis=1)
        blocks.append(u)
    perm=np.vstack(blocks)
    assert np.array_equal(perm@x,np.tile(g@x,(25000,1)))
    return v,groups,residual,g,info,perm


def tests(y,labels,model):
    v,groups,residual,g,info,perm=model
    m=y.loc[v.index]
    r=residual(m.to_numpy())
    scale=np.sqrt((r*r).sum(0)/(len(v)-len(groups)))
    usable=scale>1e-12
    raw=g@r/info
    effect=np.divide(raw,scale,where=usable,out=np.zeros_like(raw))
    inc=np.zeros(len(y.columns),np.int64)
    maximum=inc.copy()
    family=usable&y.columns.isin(labels)
    assert family.any()
    for block in np.array_split(perm,50):
        t=np.abs(block@r/info)
        inc+=(t>=abs(raw)-1e-10).sum(0)
        high=(t[:,family]/scale[family]).max(1)
        maximum+=(high[:,None]>=abs(effect)[None,:]-1e-10).sum(0)
    p=(inc+1)/25001
    q=np.full_like(p,np.nan);q[family]=bh(p[family])
    return pd.DataFrame(dict(measure=m.columns,n=len(m),cases=g.sum(),strata=len(groups),
                      family_size=family.sum(),residual_sd=scale,delta=raw,
                      standardized=np.where(usable,effect,np.nan),permutation=p,
                      max_p=np.where(family,(maximum+1)/25001,np.nan),q=q))


def strat(y,model):
    v,groups,residual,g,info,perm=model
    ys=y.loc[v.index].to_numpy()
    res=residual(ys);h=residual(g)
    out=[]
    for (male,batch),ix in sorted(groups.items()):
        z=ys[ix];case=g[ix].astype(bool)
        delta=z[case].mean(0)-z[~case].mean(0)
        weight=h[ix]@h[ix]
        assert np.allclose(delta,g[ix]@res[ix]/weight)
        exc=(g@res-g[ix]@res[ix])/(info-weight)
        out+= [dict(batch=batch,male=male,measure=k,cases=case.sum(),controls=(~case).sum(),
                     weight=weight/info,delta=d,omit=leave) for k,d,leave in zip(y.columns,delta,exc)]
    return pd.DataFrame(out)


def rho(a,b):
    if a.nunique()<=1 or b.nunique()<=1:return np.nan
    return stats.spearmanr(a,b).statistic


def compare(first,later,m,c,members):
    model=design(m)
    full=first+later
    assert first.index.equals(later.index)
    assert set(m.index)==set(full.index)==set(c.index)
    assert (c[A]==c[B]).all() and len(members)==236
    c=c.loc[full.index]
    complete={};report=[];out=[];details=[];corr=[];orient=[];summ=[]
    for period,u in [("later",later),("whole",full),("first",first)]:
        other=[k for k in u.columns if k not in members and k not in ["n","denominator"]]
        assert len(other)==20
        labels=list(members)
        pdist=u[labels].sum(1)
        assert (pdist>=u.denominator).all()
        summ.append(dict(period=period,reads=int(u.n.sum()),panel_hits=int(pdist.sum()),
                       panel_unique_reads=int(u.denominator.sum()),multiple_extra_hits=int((pdist-u.denominator).sum()),
                       median_panel_rate=(u.denominator/u.n).median()))
        for k in labels+other:
            target=c[k] if k in members else c[A]
            if k.startswith("16-5p"): target=c["hsa-miR-16-5p"]
            if k.startswith("451a"): target=c["hsa-miR-451a"]
            x=u[k]
            corr.append(dict(period=period,measure=k,samples=len(u),total=int(x.sum()),positive=int((x>0).sum()),
                           supplied=int(target.sum()),rho_raw=rho(x,target),rho_per_read=rho(x/u.n,target/full.n),
                           median_rpm=(x/u.n*1e6).median(),rho_panel=rho(x/u.denominator,target/c.sum(1))))
        for a,b in [("A22_start","B22_start"),("A22_window","B22_window"),
                  ("Anew_start","Bnew_start"),("Anew_window","Bnew_window")]:
            x,y=u[a],u[b]
            orient.append(dict(period=period,measure=a,matched=b,only_first=int(((x>0)&(y==0)).sum()),
                      only_second=int(((y>0)&(x==0)).sum()),both=int(((x>0)&(y>0)).sum()),
                      neither=int(((x==0)&(y==0)).sum()),first_reads=x.sum(),second_reads=y.sum()))
        for denom in ("n","denominator"):
            y=np.log2(1+u[labels+other].div(u[denom],axis=0)*1e6)
            if denom=="n":
                z=np.log2(u+.5)
                ctrl=.5*(z["16-5p_sense_start"]+z["451a_sense_start"])
                for k in (A,B):
                    y["relative_"+k]=z[k]-ctrl
                y["supplied_per_total_reads"]=np.log2(1+1e6*c[A]/full.n)
                y["supplied_per_matrix_total"]=np.log2(1+1e6*c[A]/c.sum(1))
            test=tests(y,labels,model)
            out.append(test.assign(period=period,denominator=denom))
            val=strat(y[[k for k in y.columns if k not in members or k in (A,B)]],model)
            details.append(val.assign(period=period,denominator=denom))
            k=test.set_index("measure").loc[A]
            assert np.isclose(k.delta,(val[val.measure==A].delta*val[val.measure==A].weight).sum())
            report.append(dict(period=period,denominator=denom,
                 estimable=int(k.family_size),BH_hits=int((test.q<.05).sum()),maximum_hits=int((test.max_p<.05).sum()),
                 delta=k.delta,permutation=k.permutation,q=k.q,max_p=k.max_p))
        complete[period]=u
    primary=pd.concat(out,ignore_index=True)
    ref=pd.read_csv("results/mirna_read_strata.csv").set_index("measure")
    v=primary[(primary.period=="first")&(primary.denominator=="n")].set_index("measure")
    shared=sorted(set(ref.index)&set(v.index))
    assert len(shared)==12
    assert np.allclose(v.loc[shared,"delta"],ref.loc[shared,"delta"])
    assert np.allclose(v.loc[shared,"permutation"],ref.loc[shared,"permutation_p"])
    save(summ,"mirna_whole_counts");save(report,"mirna_whole_primary")
    save(pd.concat(details,ignore_index=True),"mirna_whole_strata")
    save(primary,"mirna_whole_tests");save(corr,"mirna_whole_correlations")
    save(orient,"mirna_whole_orientation")
    return complete


def contrast(first,later,m,c,model):
    # Secondary checks in the same participants. Differences in response to measurement.
    full=first+later
    y=pd.DataFrame(index=full.index)
    norm=lambda z:np.log2(1+1e6*z[A]/z.n)
    supplied=np.log2(1+1e6*c[A]/full.n)
    pp=norm(full)
    y["supplied_minus_whole"]=supplied-pp
    y["supplied_minus_later"]=supplied-norm(later)
    y["later_minus_first"]=norm(later)-norm(first)
    y["supplied_minus_whole_panel"]=np.log2(1+1e6*c[A]/c.sum(axis=1))-np.log2(1+1e6*full[A]/full.denominator)
    out=tests(y,list(y.columns),model)
    save(out,"mirna_measurement")


def run():
    first,later=files()
    check()
    m,c,members,_=panel()
    complete=compare(first,later,m,c,members)
    contrast(first,later,m,c,design(m))
    compile_engine()
    rows=[]
    for label in ["later","whole","first"]:
        for denom in ("n","denominator"):
            x=complete[label]
            rows.append(calc(label+" / "+denom,m,x[A],x[denom]))
    v=pd.read_csv("results/mirna_assignment.csv").iloc[0]
    assert v.extreme==rows[-2]["extreme"]
    save(rows,"mirna_whole_exact")


if __name__=="__main__":
    run()
