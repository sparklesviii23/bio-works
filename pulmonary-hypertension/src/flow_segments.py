"""Variable-length flow intervals. Integer enclosures for the cyclic response."""
from common_flow import np,pd,frac,F,linprog
from functools import lru_cache

U=10**30
def up(a,b=U):
    return -((-a)//b)


@lru_cache(maxsize=6000)
def power(x,n):
    if n==0:return U,U
    if n==1:return x,x
    l,h=power(x,n//2)
    a,b=l*l//U,up(h*h)
    if n%2:return a*x//U,up(b*x)
    return a,b


def parts(n,m,phase):
    # Time per sample interval is m, last unit on active intervals is free.
    a=round(m*phase)
    assert 0<a<m-1
    v=[]
    for i in range(n):
        if i==0:
            s=[(a,True),(m-a,False)]
        elif i<n//2:
            s=[(m,False)]
        elif i==n//2:
            s=[(a,False),(m-a-1,True),(1,True)]
        else:
            s=[(m-1,True),(1,True)]
        for j,(k,b) in enumerate(s):
            v.append((i,k,b,sum(z for z,_ in s[j+1:])))
    return v


def steady(n,r,segments,u):
    # Each step maps x to q*x+(1-q)*u. x and u have unit cap.
    def cycle(l,h):
        out=[]
        for (i,t,_,rem),f in zip(segments,u):
            a,b=power(r,t)
            l=f+min((l-f)*a,(l-f)*b)//U
            h=f+up(max((h-f)*a,(h-f)*b))
            if rem==0:out.append((l,h))
        return out
    l,h=cycle(0,0)[-1]
    a,b=power(r,sum(t for _,t,_,_ in segments))
    initial=(l*U//(U-a),up(h*U,U-b))
    z=cycle(*initial)
    assert len(z)==n and z[-1][0]<=initial[1] and z[-1][1]>=initial[0]
    return z


