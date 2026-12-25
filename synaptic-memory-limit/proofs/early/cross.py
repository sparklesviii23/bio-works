"""Rigorous M=3 envelope, integer interval checker."""
from fractions import Fraction as Q
from functools import lru_cache
from math import factorial, comb
from certify import Cover, multiply
from collections import Counter
import sys
S=10**12
def floor(x): return x.numerator*S//x.denominator
def ceil(x): return -floor(-x)
def mul(a,b): return a*b//S
def up(a,b): return -((-a*b)//S)
def div(a,b): return -((-a*S)//b)   # upward division
@lru_cache(maxsize=256)
def el(t): return sum(t**i/factorial(i) for i in range(16))
def eh(t): return el(t)+2*t**16/factorial(16)
@lru_cache(maxsize=2048)
def parameters(a,b,c,d):
    l=Q(a,S); h=Q(b,S); f=Q(c,S); g=Q(d,S)
    assert Q(632,1000)<=l<h<=Q(785,1000) and Q(37,100)<=f<g<=Q(480,1000)
    # Bernstein upper bound for delta, using the serial witness on later cells.
    ff=[f,g]; qq=[1-f,1-g]
    prod=multiply(ff,qq)
    time=h if l<Q(6568,10000) else l
    witness=Q(1,4)
    if l>=Q(6568,10000):
        u0=Q(6,25)
        witness=u0/(1-u0)*sum(Q(3,5)*u0**j*l**(2*j)/factorial(2*j)
                             +u0**(j+1)*l**(2*j+1)/factorial(2*j+1) for j in range(4))
    core=[x-y+(time+time*time/2)*z for x,y,z in zip([1,2,1],multiply(ff,ff),prod)]
    delta=ceil(max(x/comb(4,i) for i,x in enumerate(multiply(prod,core)))-witness)
    U=g*(1-g); un=f*(1-f)
    # a is increasing in t, b is decreasing. d is bounded without monotonicity.
    A=floor(l+l*l/2-g*eh(l))
    B=floor(1+h*h/2-(1-f)*eh(h))
    C=floor(1-g*eh(h))
    D=floor(1+l-(1-f)*eh(h))
    K=floor(l**3/6-l**4/24); L=floor(l**4/24)
    assert min(B,C,D,K,L)>0
    assert f*el(h)-h-h**3/6>h**4/24
    H=ceil((g*eh(l)-l-l**3/6)/(1-U))
    return (delta,A,B,C,D,K,L,H, floor(un),ceil(U), floor(1-g), floor(f*f),
            ceil(g*g), floor(f**3), floor(un*f), ceil(U*g), ceil((1-f)**3*g*g),
            ceil(U*U), c)

@lru_cache(maxsize=4096)
def gap(a,b,c,d):
    t=Q(b,S)
    f=Q(c,S); g=Q(d,S); u=g*(1-g)
    upper=u/(1-u)*sum((1 if j<6 else 2)*((1-f)*u**j*t**(2*j)/factorial(2*j)
                             +u**(j+1)*t**(2*j+1)/factorial(2*j+1)) for j in range(7))
    l=Q(a,S)
    u0=Q(6,25)
    lower=u0/(1-u0)*sum(Q(3,5)*u0**j*l**(2*j)/factorial(2*j)
                             +u0**(j+1)*l**(2*j+1)/factorial(2*j+1) for j in range(4))
    return floor(max(Q(1,4),lower)-upper)
counts=Counter()
def test(P,z,Z,a,b,c,d,i=0,n=1):
    delta,A,B,C,D,K,L,H,u,U,q,f2,F2,f3,uf,UF,cap,UU,f=P
    if z>UF: return 'range'
    Z=min(Z,UF)
    r=delta-mul(A, z if A>=0 else Z)-mul(L,max(0,z-cap))
    s=r-mul(K,max(0,z-UU))
    if s<0: return 'base'
    v=(div(s,B)*(i+1)+n-1)//n
    s0=s*i//n
    x=div(s-s0,C); y=div(s-s0,D)
    r-=s0
    d2=max(S-div(div(Z,q)+x,f2), S-div(div(r,mul(q,K))+x,f3))
    if d2<=0: return ''
    Qd=mul(q,d2)
    if Qd<=0: return ''
    rho=max(u-x-div(v,Qd),f-x-div(max(0,F2-z*S//(S-f)+div(v,q)),d2))
    if rho<=0: return ''
    eta=uf-Z+y-div(y,Qd)
    if eta>0 and div(Z,mul(u,rho))+div(v,mul(u,eta+v)) < S:
        return 'counts'
    # Renewal comparison. Positive H dominates the discounted tail error.
    L1=A-up(U,H)+mul(u,L)
    H0=H-L
    if (L1>=0 and H0>=0 and mul(rho,L1)>=up(UF-z,H0)+up(v,H)
        and mul(D,Qd)>=up(U,H)):
        return 'renewal'
    if L1>=0 and H0>=0 and mul(D,Qd)>=up(U,H):
        gain=up(UF-z,H0)+up(v,H)-mul(rho,L1)
        if up(div(Z,rho),gain)<=gap(a,b,c,d):
            return 'slack'
    return ''

def search(a,b,c,d,z,Z):
    P=parameters(a,b,c,d)
    key=test(P,z,Z,a,b,c,d)
    if not key and Z-z<20_000_000_000:
        if all(test(P,z,Z,a,b,c,d,i,8) for i in range(8)):
            key='split'
    if key:
        counts[key]+=1
        return
    if (d-c)<5000 and (b-a)<5000 and (Z-z)<50000:
        print('failed cell',a,b,c,d,z,Z,P,counts)
        raise ValueError('failed')
    # Balance the three cell widths, shrinking broad z intervals before f,t.
    if Z-z>max(12*(d-c),3*(b-a)):
        j=(z+Z)//2
        search(a,b,c,d,z,j); search(a,b,c,d,j,Z)
    elif b-a>4*(d-c):
        j=(a+b)//2
        search(a,j,c,d,z,Z); search(j,b,c,d,z,Z)
    else:
        j=(c+d)//2
        search(a,b,c,j,z,Z); search(a,b,j,d,z,Z)


def serial_witness(n,T):
    c=Cover(n,1000,T,[0])
    c.scale*=19
    c.vectors=[tuple(19*x for x in v) for v in c.vectors]
    u=Q(6,25); q=Q(3,5)
    vec=[c.scale*u**(1+i//2)*(q if i%2==0 else u)/(1-u) for i in range(n)]+[Q(0)]
    assert all(x.denominator==1 for x in vec)
    c.vectors.append(tuple(map(int,vec)))
    return c

if __name__=='__main__':
    cover=Cover(5,1000,657,[0])
    for q in list(range(74))+list(range(96,100)):
        cover.check(632,657,1000,q,200)
    print('outside frequencies PASS',cover.count,flush=True)
    search(632*S//1000,6568*S//10000,370*S//1000,480*S//1000,0,S//8)
    print(6568,'PASS',counts,parameters.cache_info(),flush=True)
    for t in range(660,731,5):
        lo=max(6568,(t-5)*10)
        T=Q(t,1000)
        f=int(1000*(1-(1+T*T/2)/eh(T)))+1
        c=serial_witness(8,t)
        for q in range(7):
            c.check(lo,t*10,10000,q,20)
        for q in list(range(350,f))+list(range(480,500)):
            c.check(lo,t*10,10000,q,1000)
        search(lo*S//10000,t*S//1000,f*S//1000,480*S//1000,0,S//8)
        print(t,'PASS',counts,parameters.cache_info(),flush=True)
