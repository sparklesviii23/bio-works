"""Exact integer convolution and information for a fixed composition of trial strata."""
from common import *
from fractions import Fraction as F
import math,sympy as sp

def polynomial(numerators):
    a=[1]
    for v in numerators:
        a=[(20-v)*x+v*y for x,y in zip(a+[0],[0]+a)]
    return a

def power(p,n):
    # Differentiate B=P^n and compare coefficients in P B'=n P' B.
    b=[p[0]**n]
    for k in range(1,(len(p)-1)*n+1):
        a=sum(((n+1)*j-k)*p[j]*b[k-j] for j in range(1,min(k,len(p)-1)+1))
        v,r=divmod(a,k*p[0])
        assert r==0 and v>0
        b.append(v)
    assert sum(b)==sum(p)**n
    return b

def fisher(nums,n):
    p=polynomial(nums)
    f=power(p,n)
    g=power(p,n-1)
    D=sum(f)
    cols=[]
    for i in range(len(nums)):
        # Differentiate one factor by its probability, not its integer numerator.
        coef=polynomial(nums[:i]+nums[i+1:])
        t=[-coef[0]]+[r-s for r,s in zip(coef[:-1],coef[1:])]+[coef[-1]]
        col=np.convolve(np.asarray(t,dtype=object),np.asarray(g,dtype=object))
        assert sum(col)==0
        cols.append([int(r)*n*20 for r in col])
    z=np.array([[float(col[i]/f[i])*math.sqrt(f[i]/D) for col in cols] for i in range(len(f))])
    sv=np.linalg.svd(z,compute_uv=False)
    rank=sp.Matrix(cols).rank() if n<=5 else len(set(nums))
    assert rank==len(set(nums))
    if n==1 and rank==4:
        M=sp.Matrix(cols)
        I=M*sp.diag(*[sp.Rational(1,D*v) for v in f])*M.T
        assert I.det()>0
    return dict(n=n,distinct=len(set(nums)),rank=rank,singular_1=sv[0],singular_2=sv[1],singular_3=sv[2],singular_4=sv[3],
             method='integer rows' if n<=5 else 'factor independence')

def main():
    a=[2,9,11,18]
    b=[3,6,14,17]
    p,q=map(polynomial,(a,b))
    assert [x-y for x,y in zip(p,q)]==[-720,2880,-4320,2880,-720]
    assert sum(p)==sum(q)==20**4
    for j in range(4):
        assert sum(i**j*(x-y) for i,(x,y) in enumerate(zip(p,q)))==0
    # Limit via the L1 norm of the fourth derivative of a normal density.
    v=27/40
    delta=720/(20**4)
    roots=np.sqrt([3-np.sqrt(6),3+np.sqrt(6)])
    integral=4*np.sum(abs(roots**3-3*roots)*stats.norm.pdf(roots))
    limit=delta/(2*v**2)*integral
    rows=[]
    for n in [1,2,3,4,5,10,20,50,100,200,500,1000,2500]:
        x,y=power(p,n),power(q,n)
        D=sum(x)
        l1=sum(abs(r-s) for r,s in zip(x,y))
        # Sum of the positive coefficient differences gives a second calculation.
        assert l1==2*sum(max(0,r-s) for r,s in zip(x,y))
        if n>1:
            upper=F(9,2000)*n*F(22,7)**2/(8*(n-1)**2*F(9,100)*F(21,100))
            assert l1*upper.denominator<=2*D*upper.numerator
            theory=delta*n*np.pi**2/(8*(n-1)**2*.09*.21)
        else:theory=1.
        tv=l1/(2*D)
        rows.append(dict(n=n,total=4*n,tv=tv,optimal_accuracy=(1+tv)/2,upper=theory,n_tv=n*tv,limit=limit))
    save(rows,"count_law")
    save([dict(setting=name,**fisher(w,n)) for name,w in [('A',a),('B',b),('equal',[10]*4),('two pairs',[5,5,15,15])]
          for n in [1,2,5,10,50,100]],"count_fisher")

if __name__=="__main__":main()
