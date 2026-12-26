"""Independent finite tests for whole-cycle certificates."""
from fractions import Fraction as F
import numpy as np
from common import save
from flow_segments import parts,steady,U
from parallel_rc import dual
from flow_two import N,S,box
from decay import poly_upper
from math import floor,ceil

def direct(r,segments,u):
    # Explicit integration as discounted input history in periodic extension.
    signals=[z for seg,z in zip(segments,u) for j in range(seg[1])]
    n=len(signals)
    base=sum(r**(n-j-1)*t for j,t in enumerate(signals))*(1-r)/(1-r**n)
    out=[]
    x=base
    for (_,m,_,rem),t in zip(segments,u):
        for _ in range(m):x=r*x+(1-r)*t
        if not rem:out.append(x)
    assert x==base
    return out


def checks():
    rows=[]
    rng=np.random.default_rng(591344)
    # A quiet half-cycle common to two components. Exact rational input.
    for j in range(50):
        n=32;m=4;phase=F(1+(j%2),4)
        segments=parts(n,m,phase)
        u=[F(int(rng.integers(10,100)),100) if active else F(0) for _,_,active,_ in segments]
        r=F(int(rng.integers(50,90)),100);s=F(int(rng.integers(91,100)),100)
        x=direct(r,segments,u)
        z=direct(s,segments,u)
        for rate,xv in [(r,x),(s,z)]:
            v=steady(n,int(rate*U),segments,[int(h*U) for h in u])
            assert all(a<=y*U<=b for y,(a,b) in zip(xv,v))
        y=[F(12)*u+F(24)*v for u,v in zip(x,z)]
        L=[floor(t*S) for t in y]
        H=[ceil(t*S) for t in y]
        assert not box((L,H),floor(N*r**m),ceil(N*r**m),floor(N*s**m),ceil(N*s**m))
        p=rng.normal(size=n)
        # No direction can certify exclusion for a true solution.
        assert not dual(y,F(36),p,F(0))[0]
        # An observation outside the cap has a direct certificate.
        assert dual([F(40)]*n,F(36),np.ones(n),F(2))[0]
        c=list(map(int,rng.integers(-100,101,16)))
        v=poly_upper(c,1)
        assert all(sum(a*F(t,32)**i for i,a in enumerate(c))<=v for t in range(33))
        rows.append(dict(trial=j,steps=len(segments),enclosure=True,box_safe=True,support_pass=True,support_fail=True,polynomial=True))
    save(rows,'flow_checks')


if __name__=='__main__':checks()
