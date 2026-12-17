"""Nested transfer of the GTEx whole blood profile to a lung score. Aggregate output only."""
from gtex import values,rankcorr
from common import np,pd,save
from pathlib import Path
from sklearn.model_selection import KFold,GroupKFold
import hashlib

PLAN="8338529520f8862863d96361256baf048fff9ce7f108d950942e944e8115ecdb"
PENALTIES=[.001,.01,.1,1,10,100,1000,float("inf")]
OUT={"seven":list(range(7)),"matrix":[2,3,4],"receptors":[7,8,9],"XIST":[17]}
SEED=20261216


def inputs():
    assert hashlib.sha256(Path("paper/plans/gtex_wide.tex").read_bytes()).hexdigest()==PLAN
    tpm,a,genes,idx,_,x=values()
    valid=a[["SMRIN0","SMTSISCH0"]].notna().all(axis=1).to_numpy()
    c=a[valid].reset_index(drop=True).copy()
    assert len(c)==460 and genes[17]=="XIST" and tpm.shape==(56200,2,467)
    assert c[["SMNABTCH0","SMCENTER0"]].notna().all().all()
    for name in ["DTHHRDY","AGE","SEX","SMCENTER0"]:c[name]=c[name].astype("string").fillna("other")
    k=np.zeros((len(c),len(c)))
    for i in range(0,tpm.shape[0],4000):
        m=np.log2(1+tpm[i:i+4000,0,:][:,valid])
        k+=m.T@m
    return c,x[:7,0,:][:,valid].T,x[:,1,:][:,valid].T,k


def design(c,train,adjust):
    parts=[np.ones((len(c),1))]
    if adjust:
        for i in ("DTHHRDY","AGE","SEX","SMCENTER0"):
            vals=c[i].to_numpy(dtype=str)
            vocab=np.unique(vals[train])
            if len(vocab)==1:continue
            u=(vals[:,None]==vocab[None,:]).astype(float)
            a=u[train].mean(axis=0)
            u=u-a
            u[~np.isin(vals,vocab)]=0.
            parts.append(u)
        for i in ["SMRIN0","SMTSISCH0"]:
            u=c[i].to_numpy(float)
            parts.append(((u-u[train].mean())/u[train].std())[:,None])
    return np.column_stack(parts)


def truth(y,tr):
    z=(y-y[tr].mean(axis=0))/y[tr].std(axis=0,ddof=1)
    w=np.stack([z[:,cols].mean(axis=1) for cols in OUT.values()],axis=1)
    assert np.isfinite(w).all() and abs(w[tr].mean(0)).max()<1e-10
    return w


def kernel(k,x,y,tr,te):
    # Train-only projection on the unpenalized terms, including the intercept.
    p=np.linalg.pinv(x[tr],rcond=1e-10)
    r=np.eye(len(tr))-x[tr]@p
    xt=x[te]@p
    k0=k[np.ix_(tr,tr)]
    gram=r@k0@r.T
    block=(k[np.ix_(te,tr)]-xt@k0)@r.T
    val,vec=np.linalg.eigh((gram+gram.T)/2)
    avg=np.trace(gram)/len(tr)
    assert avg>0 and val.min()>-avg*1e-8
    val=val.clip(0)
    base=xt@y[tr]
    right=vec.T@(r@y[tr])
    left=block@vec
    return np.array([base+left@(right/(val+avg*q)[:,None]) for q in PENALTIES])


def checks(c,y,x):
    # Compare the dual predictor with direct augmented least squares on seven columns.
    rows=[]
    for tr,te in list(splits(c)["forward"])+list(splits(c)["random"])[:1]:
        t=truth(y,tr)
        for adj in (False,True):
            d=design(c,tr,adj);combo=np.c_[d,x]
            error=[]
            out=kernel(x@x.T,d,t,tr,te)
            resid=x[tr]-d[tr]@np.linalg.lstsq(d[tr],x[tr],rcond=1e-10)[0]
            scale=(resid**2).sum()/len(tr)
            for i,lam in enumerate(PENALTIES[:-1]):
                add=np.c_[np.zeros((7,d.shape[1])),np.eye(7)*np.sqrt(scale*lam)]
                direct=combo[te]@np.linalg.lstsq(np.r_[combo[tr],add],np.r_[t[tr],np.zeros((7,t.shape[1]))],rcond=1e-10)[0]
                error.append(abs(out[i]-direct).max())
            assert max(error)<1e-7
            rows.append(dict(training=len(tr),test=len(te),covariates=adj,comparisons=len(error)*len(te)*len(OUT),
                         max_difference_below_1e_7=True))
    save(rows,"gtex_kernel_check")


def splits(c):
    center=c.SMCENTER0.to_numpy(dtype=str)
    top=c.SMCENTER0.value_counts().index[:2]
    a,b=[np.flatnonzero(center==k) for k in top]
    assert len(a)==325 and len(b)==130
    return {"forward":[(a,b)],"reverse":[(b,a)],
            "random":list(KFold(5,shuffle=True,random_state=SEED).split(c)),
            "batch":list(GroupKFold(5).split(c,groups=c.SMNABTCH0))}


def fit(c,x,y,k,tr,te,adj,split,index):
    cost=np.zeros((len(PENALTIES),len(OUT)))
    if split=="batch":
        folds=GroupKFold(5).split(c.iloc[tr],groups=c.SMNABTCH0.iloc[tr])
        assert not set(c.SMNABTCH0.iloc[tr])&set(c.SMNABTCH0.iloc[te])
    else:folds=KFold(5,shuffle=True,random_state=SEED+index).split(tr)
    for a,b in folds:
        u,v=tr[a],tr[b]
        t=truth(y,u)
        d=design(c,u,adj)
        arr=kernel(k,d,t,u,v)
        cost+=np.sum((arr-t[v])**2,axis=1)
    best=np.argmin(cost,axis=0)
    t=truth(y,tr)
    d=design(c,tr,adj)
    arr=kernel(k,d,t,tr,te)
    # Ordinary least squares on the seven separate blood genes.
    f=np.c_[d,x]
    simple=f[te]@np.linalg.lstsq(f[tr],t[tr],rcond=1e-10)[0]
    return np.stack([t[te],arr[-1],simple,arr[best,np.arange(len(te))[:,None],np.arange(len(OUT))]]),best


def evaluate(pred,split,adj,seed):
    z,ref=pred[:2];rows=[]
    rng=np.random.default_rng(seed)
    ids=rng.integers(len(z),size=(5000,len(z))) if split in ("forward","reverse") else None
    for j,key in enumerate(OUT):
        y=z[:,j]
        for k,hat in zip(("baseline","seven blood","all blood"),pred[1:]):
            w=hat[:,j]
            change=(ref[:,j]-y)**2-(w-y)**2
            diff=change.sum()/(y@y)
            lo=hi=np.nan
            if ids is not None:
                eff=change[ids].sum(1)/(y[ids]**2).sum(1)
                lo,hi=np.quantile(eff,[.025,.975])
            m=1-np.sum((w-y)**2)/(y@y)
            rho=rankcorr(y,w) if w.std()>1.e-10 else np.nan
            rows.append(dict(split=split,adjusted=adj,model=k,target=key,n=len(y),r2=m,
                             rho=rho,increment=diff,lo=lo,hi=hi,criterion=int(m>=.25 and diff>=.05)))
    return rows


def run():
    c,x,y,k=inputs();checks(c,y,x)
    allrows=[];details=[];neg=[]
    for name,folds in splits(c).items():
        for adj in (True,False):
            predictions=[]
            for j,(tr,te) in enumerate(folds):
                pred,opt=fit(c,x,y,k,tr,te,adj,name,j)
                predictions.append(pred)
                for target,penalty in zip(OUT,opt):
                    details.append(dict(split=name,fold=j,train=len(tr),test=len(te),
                        adjusted=adj,target=target,penalty=str(PENALTIES[penalty])))
            full=np.concatenate(predictions,axis=1)
            rows=evaluate(full,name,adj,SEED+len(allrows))
            allrows.extend(rows)
            print(name,adj,[(r["target"],round(r["r2"],5),round(r["increment"],5))
                          for r in rows if r["model"]=="all blood"],flush=True)
    save(allrows,"gtex_transfer");save(details,"gtex_penalties")
    rng=np.random.default_rng(20261217)
    for rep in range(32):
        p=np.arange(len(c))
        for ix in c.groupby(["SMCENTER0","SEX"]).indices.values():p[ix]=rng.permutation(p[ix])
        assert np.array_equal(np.sort(p),np.arange(len(c)))
        tr,te=splits(c)["forward"][0]
        u,b=fit(c,x[p],y,k[np.ix_(p,p)],tr,te,True,"forward",0)
        t,ref,_,z=u[:,:,0]
        delta=(((ref-t)**2-(z-t)**2).sum()/(t@t))
        neg.append(dict(rep=rep,increment=delta,r2=1-((z-t)**2).sum()/(t@t),penalty=str(PENALTIES[b[0]])))
    save(neg,"gtex_shuffle")


if __name__=="__main__":
    run()
