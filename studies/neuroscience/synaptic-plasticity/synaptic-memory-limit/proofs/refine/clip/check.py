"""Near-reversibility certificate using only Python rationals and integers."""
from fractions import Fraction as Q
from functools import lru_cache
from math import factorial
if not __debug__: raise RuntimeError("Enable assertions for this verifier")
beta=Q("0.2694"); lam=Q("0.4887"); alpha=Q("0.2325"); c=Q(1,7)
S=10**30
def exp(x):
    # Return bounds on e^x by subdivision and Taylor's formula.
    assert -64<=x<=1
    t=x/64
    term=y=Q(1)
    for k in range(1,22):
        term=term*t/k
        y+=term
    err=Q(3,factorial(22))
    lo=(y-err)*S//1
    hi=-((err-y)*S//1)
    assert lo>0
    for _ in range(6):
        lo=lo*lo//S
        hi=-((-hi*hi)//S)
    return Q(lo,S),Q(hi,S)

a1,b1=exp(-beta)
assert Q(".75")<a1<b1<Q(".77")
assert 64*exp(Q(-63))[1]<Q(".001") and exp(-64*beta)[1]<Q(".01")

@lru_cache(None)
def endpoint(x):
    e,f=exp(1-x)
    h,j=exp(-beta*x)
    d=x-1
    F0=x*e; F1=x*f
    if not d:
        return F0,1-j,Q(1,2),Q(1,2),beta*a1,beta*b1
    G0=(1-F1)/(d*d);G1=(1-F0)/(d*d)
    L0=(a1-j)/d;L1=(b1-h)/d
    return F0,1-j,G0,G1,min(L0,L1),max(L0,L1)

count=0
worst=0
least=1
def check(l,h,depth=0):
    global count,worst,least
    _,_,_,g,_,t=endpoint(l)
    _,_,G,_,T,_=endpoint(h)
    assert 0<G<=g and 0<T<=t and (h<=1 or l>=1)
    fmin=endpoint(l if h<=1 else h)[0]
    rmax=1-exp(-beta*h)[0]
    u,v=((l-1)*g,(h-1)*G) if h<=1 else ((l-1)*G,(h-1)*g)
    C=max(abs(c*u-alpha*t),abs(c*v-alpha*T))
    D=1+(1-2*c)*fmin-2*lam*rmax-C*C/G
    if D>Q(1,100):
        diff=max(abs((1-c)*u-lam*t),abs((1-c)*v-lam*T))
        B=h*(g+diff*diff/D)
        if B<=Q("0.5712"):
            count+=1
            worst=max(worst,B)
            least=min(least,D)
            return
    assert depth<30,(l,h)
    m=(l+h)/2
    check(l,m,depth+1)
    check(m,h,depth+1)

check(Q(0),Q(1))
check(Q(1),Q(64))
print("intervals",count,"D lower floor *10^9",least*10**9//1,
      "upper ceil *10^9",-((-worst*10**9)//1))
print("PASS")
