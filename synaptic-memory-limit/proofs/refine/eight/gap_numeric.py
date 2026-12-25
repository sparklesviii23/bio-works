"""Rational scalar inequalities in gap2.md. Run with Python 3."""
from fractions import Fraction as Q
from math import isqrt, factorial
from functools import lru_cache

if not __debug__:
    raise RuntimeError("Enable assertions")
D=10**9
def up(x):
    return Q(-(-x*D//1),D)
def down(x):
    return -up(-x)
def root(x):
    return Q(1+isqrt(x*D**2//1),D)
@lru_cache(None)
def expup(x):
    if x<0:
        return up(1/sum((-x)**k/factorial(k) for k in range(24)))
    assert x<=1
    return up(sum(x**k/factorial(k) for k in range(16))+2*x**16/factorial(16))
def F(x):
    return up(x*expup(1-x))

gamma=Q(14,5)
c0=Q(4,7)
k=Q(321,500)
la=Q(3,2)
nu=Q(9,5)
C=expup(1/(gamma*Q('2.71828')))
def eigen(a,b):
    # u in [a,b]
    n=1/(1-k*b)
    q=1/(1-c0*a)
    r=1/(1-c0*b)
    d=7*k*b
    assert 2*q>C*n
    hx=up(gamma*q*(C*n-q))
    best=Q(1000)
    for i in range(100,200):
        # t in [i/200,(i+1)/200]
        l=Q(i,200)
        h=Q(i+1,200)
        rho=(root(h*d/(1-(1-h)*d))+root((1-l)*d/(1-l*d)))/2
        # delta >= 4 a, its maximum individual deficit <= t d
        v=1-2*(1-h*d)/(7-4*a)
        m=up((1-(r/n)**2)/(1-v*v))
        s=down(q-m*(1+v)**2*n*n/(2*q))
        assert s>0 and rho<1
        L=down(s*s*(1-b)*(1-rho)/(Q('2.71829')*m*(1+rho)*hx))
        best=min(best,L)
    assert best>nu and F(la)*n<1
    t=b*la/(1-b)
    assert la+t/(1-nu/best)<nu
    H=down(best/(1+t/best/(1-nu/best)**2))
    assert H>nu
    B=up(F(H)*n)
    assert B<1
    for i in range(360):
        l=Q(i,200)
        h=Q(i+1,200)
        f=min(1,F(l) if l>=1 else F(h))
        R=4*h*H*(f+B)**2/((H-h)**2*(1-B*B))
        assert R<=(1-f**2)/b+(q*q-1)/a,(b,best,H,i,float(R),float((1-f**2)/b+(q*q-1)/a))
    return H

if __name__=="__main__":
    vals=[eigen(Q(i,1000),Q(i+1,1000)) for i in range(20,95)]
    print("PASS 75 bands, 100 cut splits and 360 eigenvalue intervals per band. H >=",min(vals))
