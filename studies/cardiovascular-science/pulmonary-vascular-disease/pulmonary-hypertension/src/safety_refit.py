"""Repeated estimation across four fixed trials under separate binomial sampling."""
from bleed_exposure import d, np, pd, n, y, q, W, PG, exposures, cop, base, save
from scipy.optimize import minimize_scalar

def binned(x):
    # Precompute risk and its scale derivative. Grids are used only for the
    # heterogeneous model. Every sample gets a separate coefficient and score.
    b=np.geomspace(1e-8,.08,12289)
    p=np.empty((4,len(b)))
    dp=np.empty_like(p)
    for i,xi in enumerate(x):
        for j in range(0,len(b),256):
            v=xi[:,None]*b[j:j+256]
            surv=np.exp(-v)
            p[i,j:j+256]=-np.expm1(-v).mean(0)
            dp[i,j:j+256]=(v*surv).mean(0)
    assert np.all((p>0)&(p<1)) and (np.diff(p,axis=1)>0).all()
    return b,p,dp

def aggregate(x,z,h):
    # x is one row of four exposures per sample. No nuisance multiplier
    # constant over trials is required, since the free scale absorbs it.
    keep=np.arange(4)!=h
    a=x[:,keep]
    s=z[:,keep]
    cnt=n[keep]
    lo=0.
    hi=.5
    for _ in range(38):
        mid=(lo+hi)*.5
        v=mid[:,None]*a if np.ndim(mid) else mid*a
        sc=(a*(s/np.expm1(np.minimum(v,700))-(cnt-s))).sum(1)
        lo=np.where(sc>0,mid,lo)
        hi=np.where(sc>0,hi,mid)
    assert lo.min()>0 and hi.max()<.5
    return -np.expm1(-hi*x[:,h])

def hetero(table,z,h):
    grid,p,dr=table
    assert np.all(p[:,-1]>z/n) and np.all(p[:,0]<z.sum(1).min()/n.sum())
    d1=dr/p
    d2=dr/(1-p)
    keep=np.arange(4)!=h
    lo=np.zeros(len(z),int)
    hi=np.full(len(z),len(grid)-1)
    def score(j):
        s=z*d1[:,j].T-(n-z)*d2[:,j].T
        return s[:,keep].sum(1)
    assert np.all(score(lo)>0) and np.all(score(hi)<0)
    while np.max(hi-lo)>1:
        m=(lo+hi)//2
        ok=score(m)>0
        lo=np.where(ok,m,lo)
        hi=np.where(ok,hi,m)
    assert (hi-lo==1).all()
    t=score(lo)/(score(lo)-score(hi))
    assert t.min()>=0 and t.max()<=1
    # Check against the maximum on a second grid throughout the parameter range.
    pp=p[keep,:][:,lo]*(1-t)+p[keep,:][:,hi]*t
    new=(np.log(pp.T)*z[:,keep]+np.log1p(-pp.T)*(n-z)[:,keep]).sum(1)
    gridp=p[keep,::32]
    matrix=np.vstack([np.log(gridp),np.log1p(-gridp)])
    for j in range(0,len(z),512):
        y1=z[j:j+512,keep]
        value=(np.hstack([y1,n[keep]-y1])@matrix).max(1)
        assert np.all(value<=new[j:j+len(y1)]+.0001)
    pred=p[h,lo]*(1-t)+p[h,hi]*t
    return pred

def direct(x,z,h):
    train=np.arange(4)!=h
    def predict(k):
        return (-np.expm1(-x*np.exp(k))).mean(1)
    def loss(k):
        a=predict(k)
        return -(np.log(a)*z+np.log1p(-a)*(n-z))[train].sum()
    o=minimize_scalar(loss,bounds=(-18,np.log(.08)),method="bounded",options={"xatol":1e-10})
    return predict(o.x)[h]

def main():
    m,i=exposures()
    contrast=d.days.to_numpy()*(1+d.fc34+d.infusion).values
    X=cop()*m[:,None]/base[:,None]
    tab=binned(X)
    rng=np.random.default_rng(6815901)
    B=30000
    z=rng.binomial(n,q,size=(B,4))
    a=rng.binomial(65,16/65,size=B)
    b=rng.binomial(98,20/98,size=B)
    z[:,1]=a+b
    assert (a>0).all() and (b>0).all()
    z=np.vstack([y,z])
    ratio=np.r_[PG,(a/65)/(b/98)]
    models=['independent refit','independent fixed ratio','time only','time and two margins','BMP','copula']
    preds={k:np.empty_like(z,dtype=float) for k in models}
    errors=[]
    for h in range(4):
        for key,x in zip(models[:-1],[i,i,d.days.to_numpy(),contrast,m]):
            v=np.broadcast_to(x,z.shape)
            if h!=1 and "independent" in key:
                if key=="independent refit":v=v*(1+W*(ratio[:,None]-1))
                else:v=v*(1+W*(PG-1))
            yh=aggregate(v,z,h)
            preds[key][:,h]=yh
        yh=hetero(tab,z,h)
        preds["copula"][:,h]=yh
        for j in range(0,len(z),1000):
            delta=abs(direct(X,z[j],h)-yh[j])
            errors.append(delta)
    assert max(errors)<2e-6
    v=pd.read_csv("results/safety_folds.csv")
    for key,ref in zip(models,["Independent","Independent","constant hazard","time and two margins","BMP","Copula"]):
        assert np.max(abs(preds[key][0]-v[ref].to_numpy()))<2e-6
    rows=[]
    for metric in ["MAE_pp","weighted_MAE_pp","logloss"]:
        def loss(u):
            if metric=="logloss":
                return -(np.log(u)*z+np.log1p(-u)*(n-z)).sum(1)/n.sum()
            err=100*abs(u-z/n)
            return err.mean(1) if metric=="MAE_pp" else err@n/n.sum()
        for key,p in preds.items():
            gain=loss(p)-loss(preds['copula'])
            rows.append(dict(metric=metric,model=key,B=B,observed=loss(p)[0],gain=gain[0],
                             mean=loss(p)[1:].mean(),lo=np.quantile(gain[1:],.025),hi=np.quantile(gain[1:],.975),
                             fraction=(gain[1:]>0).mean(),probability_error_max=max(errors),
                             direct_n=len(errors)))
    save(rows,"safety_refit")
    print(pd.DataFrame(rows).head(6).round(5).to_string(index=False))
if __name__=="__main__":main()
