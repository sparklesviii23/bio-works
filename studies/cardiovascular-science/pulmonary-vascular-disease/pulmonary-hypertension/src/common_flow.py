"""Constructive fits with two time constants and one common bounded flow."""
from parallel_rc import records,monotone,frac,single,decide,propose,solve
from common import np,pd,save
from fractions import Fraction as F
from functools import lru_cache
from scipy.optimize import linprog
from scipy.stats import qmc
import itertools

@lru_cache(maxsize=32)
def dist(n,m):
    return ((np.arange(1,n+1)*m)[:,None]-np.arange(1,n*m+1)[None,:])%(n*m)


def column(r,n,m):
    return ((1-r)/(1-r**(n*m)))*r**dist(n,m)


def test(y,H,m,phase,params,mean):
    n=len(y);M=n*m
    if len(params)==3:
        r,s,w=params
        B=w*column(r,n,m)+(1-w)*column(s,n,m)
    else:
        r,t,s,w,v=params
        B=w*column(r,n,m)+v*column(t,n,m)+(1-w-v)*column(s,n,m)
    keep=(np.arange(M)-phase)%M>=M//2
    P=B[:,keep]*H; C=np.zeros(P.shape[1]+1);C[-1]=1.
    A=np.c_[np.vstack([P,-P]),-np.ones(n*2)]
    mask=dict(A_eq=np.r_[np.ones(M//2),0][None,:],b_eq=[M/4]) if mean else {}
    v=linprog(C,A_ub=A,b_ub=np.r_[y,-y],bounds=[(0,1)]*(M//2)+[(0,None)],method='highs-ds',**mask)
    assert v.success
    return v.fun,v.x[:-1]


def verify(y,H,m,phase,params,mean,f):
    n=len(y);M=n*m
    den=10**9
    rates=[F(round(t*den),den) for t in params]
    if len(params)==3:
        r,s,w=rates
        modes=[(r,w),(s,1-w)]
    else:
        r,t,s,w,v=rates
        assert r<t<s and 0<v<1-w
        modes=[(r,w),(t,v),(s,1-w-v)]
    assert 0<r<s<1 and 0<w<1
    ints=[max(0,min(den,round(float(z)*den))) for z in f]
    if mean:
        diff=(M*den)//4-sum(ints)
        for i,v in enumerate(ints):
            d=min(den-v,max(-v,diff))
            ints[i]+=d;diff-=d
            if not diff:break
        assert not diff
    it=iter(ints)
    u=[F(next(it),den)*H if (i-phase)%M>=M//2 else F(0) for i in range(M)]
    if mean:assert sum(u)==M*H/4
    assert min(u)>=0 and max(u)<=H and all(u[(phase+i)%M]==0 for i in range(M//2))
    ans=[F(0)]*n
    for v,b in modes:
        x=F(0)
        for a in u:x=v*x+(1-v)*a
        x=initial=x/(1-v**M)
        for j,a in enumerate(u):
            x=v*x+(1-v)*a
            if j%m==m-1:ans[j//m]+=b*x
        assert x==initial
    err=max(abs(x-v) for x,v in zip(ans,y))
    return err,dict(components=len(modes),error=float(err),fast=-1/(n*m*np.log(float(r))),slow=-1/(n*m*np.log(float(s))),fraction=float(w),relative_mean=float(4*sum(u)/(M*H)),substeps=m,active_fraction=float(np.mean([t>0 for t in u])))


def gaps(y,H):
    out=[]
    n=len(y)
    for i in range(n):
        z=y[i:]+y[:i]
        if monotone(z[:n//2])>2:continue
        loss=propose(z,H,None,36)[0]
        if loss<=2.01:out.append((loss,i))
    return sorted(out)


def tryfit(y,H,G,mean=True,budget=180):
    best=1e6
    key=None
    n=len(y)
    H0=float(H)
    engine=qmc.Halton(d=4,seed=8048,scramble=True)
    grid=engine.random(budget)
    y0=np.array(y,dtype=float)
    candidates=[]
    for j in range(len(G)):
        i=G[j][1]
        z=y[i:]+y[:i]
        candidates.append((j,i,z,np.roll(y0,-i)))
    assert candidates
    rates=[]
    for j,(f,t,w,a) in enumerate(grid):
        m=2 if j<40 else 4
        if j<4:
            f0,t0,w0,a0=[(.01,.9,.42,0),(.03,.6,.35,.5),(.005,.45,.6,1),(.1,2,.5,.5)][j]
            r,s,w=f0,t0,w0
            phase=round(a0*m)
        else:
            r,s=10**(-2.6+f*1.9),10**(-.65+1.6*t)
            phase=round(a*m)
        q=(np.exp(-1/(n*m*r)),np.exp(-1/(n*m*s)),w)
        for rank,i,z,z0 in candidates[:4]:
            val,inp=test(z0,H0,m,phase,q,mean)
            if val<best:
                best=val
                key=(i,m,phase,q,inp)
                if best<1.999999:
                    err,info=verify(z,H,m,phase,q,mean,inp)
                    if err<=2:return info,best,key
    return None,best,key


