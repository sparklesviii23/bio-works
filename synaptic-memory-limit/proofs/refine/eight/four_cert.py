"""Polynomial certificate over four independent positive rates."""
from itertools import product
from math import comb,factorial
from pathlib import Path
import json,time

file=Path(__file__).with_name('four_approx.json')
data=json.loads(file.read_text())
assert data['tan']=='1' and data['eps']=='1/125' and data['scale']==10
N=len(data['f'])-1
assert N==8 and len(data['q'])==N+1
m=N+1
n=N+2
def monomial(key):
    # q/f in variable x=(10-z)/(10+z).
    c=data[key]
    return [sum(c[i]*comb(i,k)*(-1)**k*comb(N-i,j-k)
                for i in range(m) for k in range(min(i,j)+1)) for j in range(m)]

F,Q=monomial("f"),monomial("q")
assert Q[0]>0

def det3(a,b,c):
    x,y,z=a;d,e,f=b;u,v,w=c
    return x*(e*w-f*v)-y*(d*w-f*u)+z*(d*v-e*u)

def sample(r):
    # A = diag(r) (I - shift) = physical generator divided by 10
    q=Q[0];f=F[0]
    A=[q*int(i==j) for i in range(4) for j in range(4)]
    B=[f*int(i==j) for i in range(4) for j in range(4)]
    power=[int(i==j) for i in range(4) for j in range(4)]
    for q,f in zip(Q[1:],F[1:]):
        power=[r[k//4]*(x-y) for k,(x,y) in enumerate(zip(power,power[4:]+power[:4]))]
        for j,h in enumerate(power):
            A[j]+=q*h;B[j]+=f*h
    # adj(Q) times F
    T=[]
    for j in range(4):
        R=[A[4*i:4*i+j]+A[4*i+j+1:4*i+4] for i in range(4)]
        T.append([(-1)**(i+j)*det3(*(R[:i]+R[i+1:])) for i in range(4)])
    d=sum(x*A[4*i] for i,x in enumerate(T[0]))
    assert d>0
    return [d]+[sum(x*B[4*i+j] for i,x in enumerate(v)) for v in T for j in range(4)]

def lagrange(k):
    # factorial(N) times the polynomial through the grid points 0,...,N
    p=[comb(N,k)*(-1)**(N-k)]
    for j in range(m):
        if j==k:continue
        p=[x-j*y for x,y in zip([0]+p,p+[0])]
    return p

def interpolate():
    P=list(zip(*(sample(r) for r in product(range(m),repeat=4))))
    L=list(map(lagrange,range(m)))
    for axis in range(4):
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
    r=[11,14,9,13]
    v=sample(r)
    from math import prod
    U=[prod(x**j for x,j in zip(r,jj)) for jj in product(range(m),repeat=4)]
    for row,h in zip(P,v):
        assert sum(x*y for x,y in zip(row,U))==h*factorial(N)**4
    return P

def cases():
    for tail in product([-1,1],repeat=3):
        w=[1,*tail]
        if min(w)==1:continue
        for base in product((-1,1),repeat=4):
            for d in (-1,1):
                g=[b+d*(8*int(i==0)-4) for i,b in enumerate(base)]
                assert max(map(abs,g))<=5
                yield w,g

def build(P,w,g):
    # target 69/10 allowing 1/10 for approximation
    A=[0]*n**4
    for i,idx in enumerate(product(range(m),repeat=4)):
        t=sum((j+1)*n**(3-k) for k,j in enumerate(idx))
        for a,d in enumerate(g):
            val=69*P[0][i]-10*d*sum(c*P[1+4*a+b][i] for b,c in enumerate(w))
            A[t-n**(3-a)]+=val*10**(4*N-sum(idx))
    return A

def split(A,axis):
    stride=n**axis
    L=[0]*len(A);R=[0]*len(A)
    for i,a in enumerate(A):
        j=i//stride%n
        t=i-j*stride
        for k,b in LE[j]:L[t+k*stride]+=b*a
        for k,b in RI[j]:R[t+k*stride]+=b*a
    return L,R
LE=[[(k,comb(n-1-j,k-j)*2**(n-1-k)) for k in range(j,n)] for j in range(n)]
RI=[[(k,comb(j,k)*2**k) for k in range(j+1)] for j in range(n)]

def verify(A,d=0):
    if min(A)>=0:return 1
    assert d<22
    return sum(verify(X,d+1) for X in split(A,3-d%4))

if __name__=='__main__':
    P=interpolate()
    print('interpolated',flush=True)
    leaves=0;count=0
    for w,g in cases():
        A=build(P,w,g)
        ns=verify(A)
        leaves+=ns;count+=1
    print('PASS',count,'cases',leaves,'leaves')
