"""Exact finite minimax coverage for an integer count at a pure privacy factor of at least two."""
from fractions import Fraction as F
import numpy as np
from common import save
from scipy.optimize import linprog
from scipy.sparse import coo_matrix
from site_sum import verify_plan

def step(p,g):
    return min(g*p,1-(1-p)/g)

def extend(p,d,g):
    for _ in range(d):
        p=step(p,g)
    return p

def formula(n,r,g):
    assert g>=2 and n>=0 and r>=0
    m=n//(2*r+1)
    g=F(g)
    x=g**(-r)/(g+1)
    t=g**(-(m//2))
    if m%2:q=x*(2*g-(g+1)*t)/(g-t)
    else:q=x*2*(g+1)*(1-t)/(g+1-2*t)
    assert 0<=q<2*x
    v=[q]
    for j in range(m):
        v.append(q-1+extend(v[-1],2*r+1,g))
        assert 0<=v[-1]<v[-2]
    assert v[-1]==0 and all(u+z==q for u,z in zip(v,reversed(v)))
    return q,v

def kernel(n,r,g):
    g=F(g)
    q,v=formula(n,r,g)
    d=2*r+1
    # T_i(t) = P_i(Y > t) for t=-1,...,n. Constant columns are at the ends.
    if d>n:
        row=[F(int(t==min(n,r)))for t in range(n+1)]
        return [row]*(n+1)
    cols=[]
    for t in range(-1,n+1):
        if t<r or t>=n-r:
            col=[F(int(t<r))]*(n+1)
        else:
            anchor=t-r
            col=[None]*(n+1)
            col[anchor]=v[anchor//d]
            for j in range(anchor+1,n+1):
                col[j]=step(col[j-1],g)
            for j in range(anchor-1,-1,-1):
                col[j]=1-step(1-col[j+1],g)
        cols.append(col)
    return [[a-b for a,b in zip(u,u[1:])]for u in zip(*cols)]

def factor(x,g):
    # Recover a stochastic map of the clamped geometric channel.
    lam=1/F(g)
    n=len(x)-1
    assert n>=1
    B=[]
    for i in range(n+1):
        if i in (0,n):
            v=[(a-lam*b)/(1-lam) for a,b in zip(x[i],x[1] if i==0 else x[-2])]
        else:
            v=[((1+lam**2)*b-lam*(a+c))/(1-lam)**2 for a,b,c in zip(x[i-1],x[i],x[i+1])]
        assert sum(v)==1 and min(v)>=0
        B.append(v)
    # Verify the full product G B by a sweep in each direction.
    for j in range(n+1):
        z=[v[j]*(1 if i in (0,n) else 1-lam)/(1+lam)for i,v in enumerate(B)]
        left=z.copy();right=z.copy()
        for i in range(1,n+1):
            left[i]+=lam*left[i-1]
            right[-1-i]+=lam*right[-i]
        assert all(left[i]+right[i]-z[i]==x[i][j] for i in range(n+1))
    return B

def certified(n,r,g):
    x=kernel(n,r,g)
    factor(x,g)
    risk=[]
    for i,row in enumerate(x):
        assert min(row)>=0 and sum(row)==1
        risk.append(sum(p for j,p in enumerate(row)if abs(j-i)>r))
        if i:
            for a,b in zip(x[i-1],row):
                assert a<=g*b and b<=g*a
    q,_=formula(n,r,g)
    assert q==max(risk)
    return q

def numerical(n,r,g):
    # No monotonicity restriction or assumed structure in this optimization.
    width=n+1
    k=width**2
    i,j,y,b=[],[],[],[]
    for z in range(n):
        for t in range(width):
            l=z*width+t
            for u,v in [(l,l+width),(l+width,l)]:
                i.extend([len(b)]*2);j.extend([u,v]);y.extend([1,-float(g)])
                b.append(0)
    for z in range(width):
        for t in range(width):
            if abs(t-z)>r:
                i.append(len(b));j.append(z*width+t);y.append(1)
        i.append(len(b));j.append(k);y.append(-1)
        b.append(0)
    A=coo_matrix((y,(i,j)),shape=(len(b),k+1)).tocsr()
    E=coo_matrix((np.ones(k),(np.arange(k)//width,np.arange(k))),shape=(width,k+1)).tocsr()
    res=linprog(np.r_[np.zeros(k),1],A,b,E,np.ones(width),method="highs")
    assert res.success
    return res.fun

def run():
    verify_plan()
    out=[]
    for g in [2,F(5,2),3]:
        for n in range(1,17):
            for r in range(min(n//2+2,6)):
                v=certified(n,r,g)
                sim=numerical(n,r,g)
                assert abs(float(v)-sim)<2.e-8
                out.append(dict(n=n,radius=r,factor=float(g),failure=float(v),lp=sim,error=abs(float(v)-sim)))
    save(out,"site_minimax_check")
    out=[]
    for n in [69,112,177,181]:
        for r in range(0,7):
            q=certified(n,r,2)
            out.append(dict(n=n,radius=r,blocks=n//(2*r+1),optimal=float(1-q),factor_verified=True,
                      numerator=str((1-q).numerator),denominator=str((1-q).denominator),
                      geometric=1-2**(1-r)/3,coverage95=q<=F(1,20)))
    save(out,"site_minimax")

if __name__=="__main__":
    run()
