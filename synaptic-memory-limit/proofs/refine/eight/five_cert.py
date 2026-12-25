"""Polynomial certificate over five independent positive rates."""
from itertools import product
from math import comb,factorial
from pathlib import Path
import json,time

file=Path(__file__).with_name('five_approx.json')
data=json.loads(file.read_text())
assert data['tan']=='69/50' and data['eps']=='1/44' and data['scale']==10
N=len(data['f'])-1
assert N==6 and len(data['q'])==N+1
m=N+1
n=N+2
def monomial(key):
    # q/f in variable x=(10-z)/(10+z).
    c=data[key]
    return [sum(c[i]*comb(i,k)*(-1)**k*comb(N-i,j-k)
                for i in range(m) for k in range(min(i,j)+1)) for j in range(m)]

F,Q=monomial("f"),monomial("q")
assert Q[0]>0 and F[0]==0

def det3(a,b,c):
    x,y,z=a;d,e,f=b;u,v,w=c
    return x*(e*w-f*v)-y*(d*w-f*u)+z*(d*v-e*u)

def det4(a,b,c,d):
    f=lambda i:det3(b[:i]+b[i+1:],c[:i]+c[i+1:],d[:i]+d[i+1:])
    return sum((-1)**i*x*f(i) for i,x in enumerate(a))

def sample(r):
    # A = diag(r) (I - shift) = physical generator divided by 10
    q=Q[0];f=F[0]
    A=[q*int(i==j) for i in range(5) for j in range(5)]
    B=[f*int(i==j) for i in range(5) for j in range(5)]
    power=[int(i==j) for i in range(5) for j in range(5)]
    for q,f in zip(Q[1:],F[1:]):
        power=[r[k//5]*(x-y) for k,(x,y) in enumerate(zip(power,power[5:]+power[:5]))]
        for j,h in enumerate(power):
            A[j]+=q*h;B[j]+=f*h
    # adj(Q) times F
    T=[]
    for j in range(5):
        R=[A[5*i:5*i+j]+A[5*i+j+1:5*i+5] for i in range(5)]
        T.append([(-1)**(i+j)*det4(*(R[:i]+R[i+1:])) for i in range(5)])
    d=sum(x*A[5*i] for i,x in enumerate(T[0]))
    assert d>0
    return [d]+[sum(x*B[5*i+j] for i,x in enumerate(v)) for v in T for j in range(5)]

def lagrange(k):
    # factorial(N) times the polynomial through the grid points 0,...,N
    p=[comb(N,k)*(-1)**(N-k)]
    for j in range(m):
        if j==k:continue
        p=[x-j*y for x,y in zip([0]+p,p+[0])]
    return p

def interpolate():
    P=list(zip(*(sample(r) for r in product(range(m),repeat=5))))
    L=list(map(lagrange,range(m)))
    for axis in range(5):
        stride=m**axis
        R=[]
        for row in P:
            v=[0]*len(row)
            for i,c in enumerate(row):
                k=(i//stride)%m
                off=i-k*stride
                for j,a in enumerate(L[k]):v[off+j*stride]+=c*a
            R.append(v)
        P=R
    # require the symbolic values at an off-grid point
    r=[11,14,9,13,7]
    v=sample(r)
    from math import prod
    U=[prod(x**j for x,j in zip(r,jj)) for jj in product(range(m),repeat=5)]
    for row,h in zip(P,v):
        assert sum(x*y for x,y in zip(row,U))==h*factorial(N)**5
    return P

def build(P):
    # Bound 7 times the absolute row sum at state 0, plus the four other rows.
    # Target 67/10 with a spare 3/10 for approximation error.
    from math import prod
    A=[[0]*26 for _ in range(n**5)]
    for i,idx in enumerate(product(range(m),repeat=5)):
        t=sum((j+1)*n**(4-k) for k,j in enumerate(idx))
        for a in range(5):
            v=A[t-n**(4-a)]
            v[0]+=67*P[0][i]
            for b in range(5):v[1+5*a+b]=10*(7 if a==0 else 1)*P[1+5*a+b][i]
    weights=[prod(comb(n-1,j)<<j for j in idx) for idx in product(range(n),repeat=5)]
    M=max(max(abs(x) for x in v)//t for v,t in zip(A,weights))+1
    out=[]
    for v,t in zip(A,weights):
        indep=M*t
        h=[(x<<53)//indep for x in v]
        h[0]-=sum(int((x<<53)%indep!=0) for x in v[1:])
        out.append(h)
    return out

def half(A):
    a,b=[],[]
    while True:
        a.append(A[0])
        b.append(A[-1])
        if len(A)==1:break
        p=A[1:]+A[:-1]
        p[...,0]-=(p[...,1:]&1).sum(axis=-1)
        A=p//2
    return np.stack(a),np.stack(b[::-1])

def verify(A,d=0):
    if np.all(A[...,0]>=np.abs(A[...,1:]).sum(axis=-1)):return 1
    assert d<35
    B=np.moveaxis(A,d%5,0)
    return sum(verify(np.moveaxis(x,0,d%5),d+1) for x in half(B))

if __name__=='__main__':
    import numpy as np
    D=build(interpolate())
    assert all(abs(x)<=2**53+26 for row in D for x in row)
    print('interpolated',flush=True)
    S=np.array(D,dtype=np.int64).reshape((n,)*5+(26,))
    print('PASS',verify(S),'pieces')
