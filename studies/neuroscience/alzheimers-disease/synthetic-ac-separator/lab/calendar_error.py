"""Digital test with a nuisance specific to a calendar date, shared across people."""
from __future__ import annotations
import numpy as np
from .config import Scenario,DIGITAL,rng,write_csv
from .digital import (DECAY,PROP,RHO,PRIMARY,K,HS,START,DAY,END,LOCK,panel,
    people,exposure,population,templates,repeated,calendar,nuisance,collapse,accuracy)

SPREADS=(1,14,56,112)
ERROR_LEVELS=(0.,.002,.005,.01,.02)
TIMES=END-DAY+3
DRAWS=8192

def inverse_times(t,seen,a):
    """Apply the exact observed precision matrix. The reverse pass is
    the adjoint of the prediction-error transform. Missing slots get zero.
    """
    assert np.all(np.diff(t,axis=1)>=0)
    n,m,d=a.shape
    x=np.zeros((n,d))
    v=np.ones(n)
    out=np.empty_like(a)
    k=np.empty((n,m))
    decay=np.empty((n,m))
    for j in range(m):
        r=np.exp(-(t[:,j]-t[:,j-1])/DECAY) if j else 0.
        decay[:,j]=r
        v=1-(1-v)*r*r
        if j:x*=r[:,None]
        s=PROP*v+(1-PROP)
        u=(a[:,j]-RHO*x)*seen[:,j,None]
        out[:,j]=u/s[:,None]
        f=RHO*v/s*seen[:,j]
        k[:,j]=f
        x+=f[:,None]*u
        v*=1-RHO*f
    z=np.zeros_like(x)
    for j in range(m-1,-1,-1):
        out[:,j]+=k[:,j,None]*z
        z=(z-RHO*out[:,j])*decay[:,j,None]
    return out

def sensitivity(t,seen,predicted):
    u=nuisance(t+.5)
    v=inverse_times(t,seen,np.concatenate([u,predicted],-1))
    gram=u.transpose(0,2,1)@v
    remove=np.linalg.pinv(gram[:,:,:3],hermitian=True)@gram[:,:,3:]
    return v[:,:,3:]-v[:,:,:3]@remove

def project(seed,n=1000):
    d=repeated(*LOCK)
    sc=Scenario()
    p=people(n,seed,sc)
    e=exposure(p,d,sc)
    v=panel(e,calendar(d),'digital')
    perm=np.argsort(v.date,kind='stable')
    t=np.take_along_axis(v.date,perm,axis=1)
    seen=np.take_along_axis(v.seen,perm,axis=1)
    actual=templates(e,t)
    predicted=templates(population(e),t)
    W=sensitivity(t,seen,predicted)
    assert np.max(abs(nuisance(t+.5).transpose(0,2,1)@W))<1.e-7
    a=actual.transpose(0,2,1)@W
    variance=(predicted.transpose(0,2,1)@W)*(DIGITAL*p.variability[:,None,None])**2
    agg={}
    uniform=rng(seed,14731).random(n)
    for spread in SPREADS:
        enrollment=np.floor(spread*uniform).astype(int)
        idx=(t-DAY+1+enrollment[:,None]).ravel()
        agg[spread]=np.stack([np.bincount(idx,weights=W[:,:,j].ravel(),
                            minlength=TIMES+spread-1) for j in range(K)],axis=1)
    return a.sum(0),variance.sum(0),agg

def group(seed):
    items=[project(seed+j) for j in range(PRIMARY//1000)]
    signals=np.sum([q[0] for q in items],axis=0)/PRIMARY
    mu=np.concatenate([signals,np.zeros((1,K))])
    cov=np.sum([q[1] for q in items],axis=0)/PRIMARY**2
    w={s:np.sum([q[2][s] for q in items],axis=0)/PRIMARY for s in SPREADS}
    return mu,cov,w

def shock_covariance(weight,decay):
    if decay==0:return weight.T@weight
    grid=np.arange(len(weight))
    v=np.exp(-np.abs(grid[None,:]-grid[:,None])/decay)
    return weight.T@v@weight

def safe_radius(mu,weight,rule):
    """Smallest bounded calendar offset that puts any A template level
    with C, at the mean of a given C cohort prior to measurement errors.
    """
    c=rule.predict(mu)[K-1]
    margins=c[K-1]-c[:K-1]
    w=weight@(rule.coef[:K-1]-rule.coef[K-1]).T
    radii=margins/np.sum(np.abs(w),axis=0)
    i=int(np.argmin(radii))
    assert radii[i]>0.
    at=rule.predict(mu[K-1]+radii[i]*np.sign(w[:,i])@weight)
    assert abs(at[i]-at[K-1])<1.e-10 and at[:K-1].max()<=at[K-1]+1.e-10
    return radii[i],HS[i]

def run():
    from .digital_read import frozen
    rule=frozen()
    parts={}
    limits=[]
    for block in range(4):
        seed=149000+block*20
        mu,cov,w=group(seed)
        gen=rng(seed,15007)
        z=gen.normal(size=(DRAWS,K))
        for spread,weight in w.items():
            eps,h=safe_radius(mu,weight,rule)
            limits.append(dict(block=block+1,enrollment_days=spread,N=PRIMARY,
                               min_peak_error_to_tie_C=eps,closest_A_days=h))
            for decay in [0.,16.]:
                V=shock_covariance(weight,decay)
                for sd in ERROR_LEVELS:
                    L=np.linalg.cholesky(cov+sd**2*V)
                    x=mu[:,None,:]+(z@L.T)[None,:,:]
                    sc=collapse(rule.predict(x))
                    parts.setdefault((spread,decay,sd),[]).append(sc)
        print('Calendar error cohort',block+1,'of 4',flush=True)
    rows=[]
    for (spread,decay,sd),pack in parts.items():
        scores=np.concatenate(pack,axis=1)
        for i,h in enumerate(HS):
            stats=accuracy(scores[[i,K,K-1]])
            rows.append(dict(N=PRIMARY,h_days=h,groups=len(pack),noise_replicates=DRAWS,
                enrollment_days=spread,decay_days=decay,shared_day_sd=sd,**stats))
    write_csv('calendar_errors',rows)
    write_csv('calendar_radius',limits)
if __name__=='__main__':run()
