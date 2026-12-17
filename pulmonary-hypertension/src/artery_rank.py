"""Separation of between-group and within-group association in the conduit artery data."""
import itertools
from collections import defaultdict
from functools import lru_cache
import statsmodels.api as sm
from artery import workbook,values,load,GROUPS,np,pd,stats,save
from common import bh


def clinical():
    w=workbook();s=w(1);r=w("S3")
    agepop=r[3:53,17:19].astype(float)
    q=s[41:91,23:25].astype(float)
    t=s[41:87,29:31].astype(float)
    assert np.array_equal(agepop[:,0],q[:,0])
    x=pd.DataFrame(dict(pressure=q[:,0],stiffness=q[:,1],age=agepop[:,1]))
    x["group"]=(x.pressure>=25).astype(int)
    assert x.group.sum()==22
    a=r[29:78,22:25]
    assert np.max(abs(a[:,1].astype(float)-np.delete(q[:,1],27)))<5e-10
    assert np.array_equal(np.delete(x.age.values,27),a[:,0])
    keep=[j for j in range(len(x)) if j==27 or a[j-(j>27),2]!="ND"]
    assert np.array_equal(q[keep,0],t[:,0])
    assert max(abs(a[i-(i>27),2]-v) for i,v in zip(keep,t[:,1]) if i!=27)<1e-6
    x["strain"]=np.nan;x.loc[keep,"strain"]=t[:,1]
    z=load()[2];x["grid"]=np.nan
    x.loc[keep,"grid"]=np.argmin(abs(z[None,:]-t[:,1,None]),axis=1)
    gaps=abs(z[x.grid.dropna().values.astype(int)]-t[:,1])
    assert np.flatnonzero(gaps>1e-6).tolist()==[2] and max(gaps)<.0005
    assert np.all((x.stiffness>=1).values==(x.grid<=263).values)
    x["sex"]=np.nan
    # Repeated values in distinct panels constrain a potential linkage.
    for i in [1,2]:
        ii=np.flatnonzero(x.group.values==i-1)
        for sex in [0,1]:
            e=values(r[63:82],2+2*i+sex)
            age=values(r[38:57],2+2*i+sex)
            delta=np.abs(e[:,None]-q[ii,1][None,:])
            assert np.all((delta<1e-6).sum(axis=1)==1)
            ids=ii[delta.argmin(axis=1)]
            assert np.array_equal(x.age.values[ids],age)
            assert x.sex.values[ids].size==len(set(ids)) and x.loc[ids,"sex"].isna().all()
            x.loc[ids,"sex"]=sex
    assert not x.sex.isna().any()
    return x


def contrast(x):
    gg=[x.group.to_numpy(),(x.pressure>20).astype(int).to_numpy()]
    rows=[];reg=[];pred=[]
    for field in ["stiffness","strain"]:
        for g,split in zip(gg,[25,20]):
            z=x.copy()
            z["high"]=g
            z=z.dropna(subset=[field])
            gr=z.high.to_numpy(int)
            p,y=z.pressure.to_numpy(),z[field].to_numpy()
            X=stats.rankdata(p);Y=stats.rankdata(y)
            a,b=(r-r.mean() for r in (X,Y))
            cov0=a@b
            w=sum((a[gr==k]-a[gr==k].mean())@(b[gr==k]-b[gr==k].mean()) for k in [0,1])
            denom=lambda v:sum((v[gr==k]-v[gr==k].mean())@(v[gr==k]-v[gr==k].mean()) for k in [0,1])
            wc=w/(denom(a)*denom(b))**.5
            u=stats.mannwhitneyu(y[gr==1],y[gr==0],method="asymptotic")
            for tag,mask in zip(["all","low","high"],[gr>=0,gr==0,gr==1]):
                r=stats.spearmanr(p[mask],y[mask])
                rows.append(dict(field=field,cut=split,subset=tag,n=mask.sum(),rho=r.statistic,p=r.pvalue,
                    mean=y[mask].mean(),median=np.median(y[mask]),within_cov=w,total_cov=cov0,
                    between_fraction=(cov0-w)/cov0,within_corr=wc,auc=u.statistic/gr.sum()/(1-gr).sum(),p_between=u.pvalue))
            target=np.log(y) if field=="stiffness" else y
            cov=np.stack([np.ones(len(z)),(z.age.values-50)/10,z.sex.values],axis=1)
            models={"base":cov,"group":np.c_[cov,gr],"pressure":np.c_[cov,p/10],
                    "both":np.c_[cov,gr,p/10],"hinge":np.c_[cov,p/10,np.maximum(0,(p-25)/10)]}
            for name,d in models.items():
                if name=="hinge" and split!=25:continue
                design={"base":[],"pressure":["pressure"],"group":["high"],"both":["high","pressure"],"hinge":["pressure","hinge"]}
                fit=sm.OLS(target,d).fit(cov_type="HC3",use_t=True)
                for j,k in enumerate(["constant","age","sex"]+design[name]):
                    low,high=fit.conf_int()[j];reg.append(dict(field=field,model=name,cut=split,n=len(z),
                        term=k,estimate=fit.params[j],se=fit.bse[j],low=low,high=high,p=fit.pvalues[j]))
                err=[]
                for l in range(len(z)):
                    tr=np.arange(len(z))!=l
                    value=d[l]@np.linalg.lstsq(d[tr],target[tr],rcond=None)[0]
                    err.append(target[l]-value)
                pred.append(dict(field=field,model=name,cut=split,n=len(z),rmse=np.mean(np.square(err))**.5,
                                 mae=np.mean(np.abs(err)),r2=1-np.sum(np.square(err))/np.sum((target-target.mean())**2)))
    save(rows,"artery_pressure");save(reg,"artery_covariates");save(pred,"artery_prediction")



def complete_ranks(p,y,strict_lower=-float("inf")):
    """Minimum and maximum Spearman correlation. Ties are admissible."""
    rx=(stats.rankdata(p)*2-len(y)-1).astype(int).tolist()
    h=np.flatnonzero(np.isnan(y))
    u=np.unique(y[~np.isnan(y)])
    cells=[np.flatnonzero(y==v) for v in u]
    before=[0]+np.cumsum(list(map(len,cells))).tolist()
    sx=sum(x*x for x in rx)
    m=len(h);allm=(1<<m)-1
    @lru_cache(None)
    def visit(k,used):
        if k==len(cells) and used==allm:
            return {0:((0,()),(0,()))}
        limits={}
        offset=before[k]+used.bit_count()
        for mask in range(1<<m):
            if (mask&used) or (mask and k<len(u) and u[k]<=strict_lower):
                continue
            add=[j for j in range(m)if (mask>>j)&1]
            for known in [0,1]:
                if (known and k==len(u)) or not (known or mask):continue
                idx=([int(i) for i in cells[k]] if known else [])+[int(h[j]) for j in add]
                ry=2*offset+len(idx)-len(y)
                term=ry*sum(rx[i] for i in idx)
                square=len(idx)*ry*ry
                for old,(lo,hi) in visit(k+known,used|mask).items():
                    q=old+square
                    ev=tuple((j,ry)for j in add)
                    lower=(lo[0]+term,ev+lo[1]);upper=(hi[0]+term,ev+hi[1])
                    if q not in limits:limits[q]=lower,upper
                    else:limits[q]=min(limits[q][0],lower),max(limits[q][1],upper)
        return limits
    allq=visit(0,0)
    answers=[]
    for i,op in enumerate([min,max]):
        def value(t):
            s,(c,ev)=t
            return c/(s*sx)**.5
        win=op([(s,x[i]) for s,x in allq.items() if s>0],key=value)
        s,(c,ev)=win
        witness=" ".join(str(a) for j,a in sorted(ev))
        answers.append((value(win),c,s,witness))
    return sx,len(allq),answers


def check_ranks():
    rng=np.random.default_rng(20261216)
    n=0
    for m in [1,2,3]:
        for _ in range(6):
            l=m+4
            x=rng.permutation(l)//2
            y=np.r_[np.arange(4)//2*(m+1),np.full(m,np.nan)]
            if rng.random()<.5:
                y[:4]=np.arange(4)*(m+1)
            for threshold in [-m-1,0,y[3]]:
                sx,k,v=complete_ranks(x,y,threshold)
                q=np.array(list(itertools.product(range(int(threshold)+1,int(max(y[:4]))+m+1),repeat=m)))
                w=stats.rankdata(np.c_[np.tile(y[:4],(len(q),1)),q],axis=1)
                w-=w.mean(axis=1,keepdims=True)
                z=stats.rankdata(x)-(l+1)/2
                r=w@z/(np.linalg.norm(w,axis=1)*np.linalg.norm(z))
                assert max(abs(v[0][0]-r.min()),abs(v[1][0]-r.max()))<1e-12
                n+=1
    return n


def bounds(x):
    tests=check_ranks()
    rows=[]
    for tag,a in [("all",x),("below25",x[x.pressure<25]),("at_most20",x[x.pressure<=20])]:
        for mode,limit in zip(["any","above_grid_point","after_last"],[-np.inf,.5004010741456749,.587787]):
            s,k,v=complete_ranks(a.pressure.values,a.strain.values,limit)
            for name,(rho,c,t,code) in zip(["min","max"],v):
                rows.append(dict(group=tag,n=len(a),observed=a.strain.notna().sum(),
                    mode=mode,bound=name,rho=rho,pressure_ss=s,n_squares=k,
                    numerator=c,strain_ss=t,missing_centered_twice=code,toy_checks=tests))
    save(rows,"artery_missing")


if __name__=="__main__":
    x=clinical()
    contrast(x)
    bounds(x)
