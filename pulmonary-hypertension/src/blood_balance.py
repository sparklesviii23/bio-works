"""Primal and dual witnesses for worst-cohort correlation. The final bounds use integers."""
from pathlib import Path
import math,hashlib
from fractions import Fraction
from itertools import combinations
import numpy as np
from scipy.optimize import minimize
from sympy import Matrix
from blood_matrix import G,D,ids,assemble,save

SCALE=10**10
ACC=10**10
plan="f3a79f86fc96c01199553d8cdcd0d74845be5306dcfb53cd6d900c34c7d0ee2d"

def center(x):
    v=np.array(x,float)
    v-=v.mean(axis=0)
    return np.rint(SCALE*v/np.linalg.norm(v,axis=0)).astype(np.int64).astype(object)

class Series:
    def __init__(self,x,y):
        self.x=x
        self.n=len(y)
        self.s=self.n*SCALE**2
        self.y=y
        u=x.sum(axis=0)
        self.g=self.n*(x.T@x)-np.outer(u,u)
        self.d=self.n*(y@y)-y.sum()**2
        G0=Matrix(self.g.tolist())
        assert G0.det()>0 and all(G0[:j,:j].det()>0 for j in range(1,len(self.g)))
        inv=G0.inv()
        self.div=int(G0.det())
        self.adj=np.array((self.div*inv).tolist(),object)
        self.adj=np.vectorize(int,otypes=[object])(self.adj)
        assert np.array_equal(self.adj@self.g,self.div*np.eye(len(self.g),dtype=object))
        self.A=self.g.astype(float)/float(self.s)
        self.mult=np.sqrt(self.d/self.s)
        self.permute(None)
    def permute(self,rng):
        y=self.y if rng is None else rng.permutation(self.y)
        self.c=self.n*(self.x.T@y)-self.x.sum(axis=0)*y.sum()
        self.b=self.c.astype(float)/(float(self.s)*self.mult)
    def score(self,w):
        t=self.c@w
        assert t>0
        return Fraction(t**2,self.d*(w@self.g@w))
    def dual(self,v,r):
        return Fraction(v@self.adj@v,self.div*r*r*self.d)

def proposal(series,tol=2e-13):
    A=np.stack([q.A for q in series])
    b=np.stack([q.b for q in series])
    e=b.mean(axis=0)
    x=np.linalg.lstsq(b,np.ones(len(b)),rcond=None)[0]
    def sigma(w):return np.sqrt((A@w)@w)
    def fun(z):
        w=z[:-1]
        return b@w-z[-1]*sigma(w)
    def jac(z):
        w=z[:-1]
        s=sigma(w)
        return np.column_stack((b-z[-1]*(A@w)/s[:,None],-s))
    start=np.r_[x,1/sigma(x).max()]
    cons=[dict(type="ineq",fun=fun,jac=jac),dict(type="eq",fun=lambda z:e@z[:-1]-1,jac=lambda z:np.r_[e,0])]
    fit=minimize(lambda z:-z[-1],start,jac=lambda z:np.r_[np.zeros(len(e)),-1],method="SLSQP",
                 constraints=cons,options=dict(ftol=tol,maxiter=500))
    w=fit.x[:-1]
    w=w/np.linalg.norm(w)
    t=min((b@w)/sigma(w))
    # Solve first order stationarity. Only the exact dual check below supports a bound.
    H=jac(np.r_[w,t])[:,:-1].T
    active=np.where(fun(np.r_[w,t])<1e-6)[0]
    m=np.zeros(len(A))
    m[active]=np.linalg.lstsq(np.vstack([H[:,active],np.ones(len(active))]),np.r_[np.zeros(len(w)),1],rcond=None)[0]
    m=np.maximum(0,m)/np.array([q.n*q.mult for q in series])
    return np.rint(w*1e12).astype(np.int64).astype(object),[round(x*1e12/m.max()) for x in m],t

def certify(series):
    w,m,t=proposal(series)
    values=[q.score(w) for q in series]
    lo=min(values)
    z=[np.array([round(mj*t*math.sqrt(q.d/(w@q.g@w))*k) for k in q.g@w],dtype=object)
          for mj,q in zip(m,series)]
    total=sum(mj*q.c for mj,q in zip(m,series))
    z[np.argmax(m)]+=total-sum(z)
    assert np.array_equal(sum(z),total) and min(m)>=0 and max(m)>0
    assert all(mj or not any(v) for mj,v in zip(m,z))
    hi=max(q.dual(v,mj) for q,mj,v in zip(series,m,z) if mj)
    assert hi>=lo>0
    def down(x):
        return math.isqrt((ACC**2*x.numerator)//x.denominator)
    L=down(lo)
    H=down(hi)+1
    assert L>0 and H-L<ACC//100000,(L,H,m)
    return L,H,w,m,z

def row(z,k):
    return [Series(center(p.loc[p.case==1,G]),center(p.loc[p.case==1,k])) for p in z]

def run():
    assert hashlib.sha256(Path("paper/plans/common_blood.tex").read_bytes()).hexdigest()==plan
    Z=assemble()
    table,cert,grams=[],[],[]
    for k in D:
        allq=row(Z,k)
        for q,study in zip(allq,ids):
            for j,g in enumerate(G):
                grams.append(dict(target=k,study=study,gene=g,c=q.c[j],d=q.d,**dict(zip(G,q.g[j]))))
        for h in [None,0,1,2]:
            index=[i for i in range(len(allq))if h!=i]
            series=[allq[i]for i in index]
            L,H,w,m,z=certify(series)
            key="all" if h is None else str(ids[h])
            for i,j in enumerate(index):
                for gene,c,u in zip(G,w,z[i]):
                    cert.append(dict(target=k,omit=key,study=ids[j],gene=gene,w=c,m=m[i],z=u))
            metrics={"r"+str(a):(q.c@w)/math.sqrt(q.d*(w@q.g@w)) for a,q in zip(ids,allq)}
            rec=dict(target=k,omit=key,lo=L/ACC,hi=H/ACC,**metrics)
            print(rec,flush=True)
            table.append(rec)
            if k=='lock' and h is None:low,high=L,H
    save(table,'blood_balance')
    save(cert,'blood_certificate')
    save(grams,'blood_moments')
    rng=np.random.default_rng(20261216)
    a=row(Z,'lock')
    check=[]
    for i in range(999):
        for q in a:q.permute(rng)
        l,h,*_=certify(a)
        check.append(dict(draw=i+1,lo_int=l,hi_int=h,scale=ACC,above=int(l>high),possible=int(h>=low)))
    print('Tail bounds',(1+sum(q["above"] for q in check))/1000,(1+sum(q["possible"] for q in check))/1000,flush=True)
    save(check,'blood_common_null')
if __name__=="__main__":run()
