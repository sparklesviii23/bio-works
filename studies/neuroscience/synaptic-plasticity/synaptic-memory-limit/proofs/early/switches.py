"""Exact crossing isolation with derivative comparisons, for the finite rule table."""
from certify import rules, mask, multiply
from fractions import Fraction as Q
from math import comb, factorial
from functools import lru_cache

# Time-cell endpoints in thousandths, root floor in ten-billionths.
# The final two integers are witnesses in billionths of event probability.
cases = [
    (2,1,811,812,8112543737,424648112,333333333),
    (1,3,815,816,8155421210,333333333,467890727),
    (3,4,826,827,8260342866,467799455,500000000),
    (4,5,1296,1297,12966728160,500000000,482954011),
    (5,7,1415,1420,14165948774,483084091,491870024),
    (7,6,1440,1450,14467818806,491819040,500000000),
]


@lru_cache(None)
def pivots(r):
    n=len(rules[r][0])
    pats=list(map(mask,rules[r]))
    def yes(k):return any(k&p==p for p in pats)
    table=[[0]*(n+2) for _ in range(n)]
    for i in range(n):
        for k in range(1<<n):
            if k&(1<<i)==0 and not yes(k) and yes(k|(1<<i)):
                table[i][1+k.bit_count()]+=4
    return table


def compose(r,t,dt=0):
    A=pivots(r)
    return [sum(A[i][j]*t**(i-dt)/factorial(i-dt) for i in range(dt,len(A)))
            for j in range(len(A[0]))]


def value(poly,x):
    return sum(c*x**j*(1-x)**(len(poly)-1-j) for j,c in enumerate(poly))


@lru_cache(None)
def powers(a,b,n):
    if n==0: return (1,)
    return tuple(multiply(powers(a,b,n-1),[a,b]))


def coefficients(poly,a,b):
    n=len(poly)-1
    B=[0]*(n+1)
    for j,c in enumerate(poly):
        if not c: continue
        row=multiply(powers(a,b,j),powers(1-a,1-b,n-j))
        for i,k in enumerate(row):B[i]+=k*c
    return [Q(v,comb(n,i)) for i,v in enumerate(B)]


def below(poly,goal,a=Q(0),b=Q(1,2),depth=0):
    if max(coefficients(poly,a,b))<goal:return
    assert depth<48
    mid=(a+b)/2
    below(poly,goal,a,mid,depth+1)
    below(poly,goal,mid,b,depth+1)


def slopes(r,l,h,f):
    # A maximizing frequency must lie within the retained subintervals.
    # A cell is discarded only if the witness dominates for all t in [l,h].
    A=pivots(r)
    def visit(a,b,n):
        if n>1:
            upper=[max(coefficients(row,a,b))-value(row,f) for row in A]
            # Each time power is increasing. Respect signs of the differences.
            if sum(v*(h if v>0 else l)**i/factorial(i) for i,v in enumerate(upper))<0:
                return []
        if n==12:
            return [(min(coefficients(compose(r,l,1),a,b)),
                     max(coefficients(compose(r,h,1),a,b)))]
        m=(a+b)/2
        return visit(a,m,n+1)+visit(m,b,n+1)
    out=visit(Q(0),Q(1,2),0)
    return min(x for x,y in out),max(y for x,y in out)


if __name__=='__main__':
    for i,j,L,H,m,p,q in cases:
        l,h=Q(L,1000),Q(H,1000)
        x,y=Q(m,10**10),Q(m+1,10**10)
        a,b=Q(p,10**9),Q(q,10**9)
        assert l<x<y<h and 0<=a<=Q(1,2) and 0<=b<=Q(1,2)
        below(compose(j,x),value(compose(i,x),a))
        below(compose(i,y),value(compose(j,y),b))
        gap=slopes(j,l,h,b)[0]-slopes(i,l,h,a)[1]
        assert gap>0,(i,j,float(gap))
        print("PASS rules",i,j,"root times 10^10 in",m,m+1,"slope gap times 10000 >",int(gap*10000)-1)
