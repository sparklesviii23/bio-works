"""Exact finite-mixture counterexamples and sharp free-antigen intervals."""
from fractions import Fraction as F
from math import prod
from common import save

def check(m):
    # The rational functions agree at the first 2m readings.
    a=[F(2)**(j-m+1) for j in range(2*m)]
    x=[F(j,2*m-1) for j in range(2*m)]
    def numerator(t):return prod(t-u for u in x)
    c=[numerator(-1/v)/prod(1-w/v for w in a if w!=v) for v in a]
    const=1/prod(a)
    for t in x+[F(3,2),F(2)]:
        assert const+sum(z/(1+t*v) for z,v in zip(c,a))==numerator(t)/prod(1+t*v for v in a)
    out=[]
    for sign in [1,-1]:
        C=[(v,sign*z) for v,z in zip(a,c) if z*sign>0]
        assert len(C)==m
        B=1+max(sign*const,0)
        T=B+sum(z for v,z in C)
        baseline=sum(z/(1+v) for v,z in C)
        # Shared visibility gives one particular allocation of the hidden total.
        lo=(baseline+B/(1+max(v for v,z in C)))/T
        hi=(baseline+B/(1+min(v for v,z in C)))/T
        common=baseline/(T-B)
        assert 0<lo<=common<=hi<=1
        curve=lambda t:(B+sum(z/(1+t*v) for v,z in C))/T
        out.append(dict(classes=m,case='A' if sign==1 else 'B',equal=len(x),unseen_x=1.5,unseen=float(curve(F(3,2))),free_min=float(lo),free_max=float(hi),free_shared=float(common),visible=float(B/T),visible_exact=str(B/T),lower_exact=str(lo),upper_exact=str(hi),weights=' '.join(str(v)+':'+str(z/T) for v,z in C)))
        if sign==1:
            ref=[curve(t) for t in x];extra=curve(F(3,2))
        else:
            assert ref==[curve(t) for t in x] and extra!=curve(F(3,2))
    return out

if __name__=='__main__':
    save(sum((check(m) for m in range(1,7)),[]),'bmp_visibility')
