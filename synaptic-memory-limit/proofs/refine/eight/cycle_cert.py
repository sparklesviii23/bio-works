"""A uniform eight-state bound on the sensitive three-stage cycle family.
Only integers and fractions are used. See cycle.md.
"""
from fractions import Fraction as F
from math import comb, factorial

N=60
L=F(7,8)
DEG=N+2
E=F(271829,100000)
assert sum(F(1,factorial(i)) for i in range(13))+F(2,factorial(13))<E
# Beyond order N the exponential majorant coefficients are all positive.
assert (4*L*L-1)/3<F(83,100)**2
assert E*12*(N+1)*F(83,100)**(N-1)<1
assert F(N+2,N+1)*F(83,100)<1

def add(a,b):
    v=[F(0)]*max(len(a),len(b))
    for j,c in enumerate(a):v[j]+=c
    for j,c in enumerate(b):v[j]+=c
    return v

def mul(a,b):
    v=[F(0)]*(len(a)+len(b)-1)
    for i,c in enumerate(a):
        for j,d in enumerate(b):
            v[i+j]+=c*d
    return v

X=[F(-1,3),0,F(4,3)]
powX=[[F(1)]]
for _ in range(N//2):powX.append(mul(powX[-1],X))

def bernstein(R,A,C):
    # Prove R exp(a) >= e a [A cosh(a sqrt X)+C sinh(a sqrt X)/sqrt X].
    # We majorize e only if the bracket is nonnegative, otherwise automatic.
    coeff=[]
    for n in range(N+1):
        p=R
        if n>0:
            s=mul(A if n%2 else C,powX[(n-1)//2])
            p=add(R,mul([-E*n],s))
        assert len(p)<=DEG+1
        # a=6t/(1-t), multiply by (1-t)^N
        fac=F(6**n,factorial(n)*comb(N,n))
        q=[c*L**j*fac*2**180/comb(DEG,j) for j,c in enumerate(p)]
        row=[sum(comb(k,j)*v for j,v in enumerate(q[:k+1]))//1
             for k in range(DEG+1)]
        coeff.append(row)
    return coeff

def half(row):
    x,y=[],[]
    while row:
        x.append(row[0]);y.append(row[-1])
        row=[(a+b)//2 for a,b in zip(row,row[1:])]
    return x,y[::-1]

def certify(grid,dep=0):
    if min(map(min,grid))>0:return 1
    assert dep<30
    g=list(zip(*grid)) if dep%2==0 else grid
    a,b=zip(*(half(row) for row in g))
    if dep%2==0:a,b=list(zip(*a)),list(zip(*b))
    return certify(a,dep+1)+certify(b,dep+1)

if __name__=='__main__':
    r=[F(21,16),F(21,16)]
    p=[1,1,-2]
    print('negative difference',certify(bernstein(r,[-a for a in p],p)))
    for s in (-1,1):
        # C = +/- (11+22.3 ell)/3. A normalization is (1+2 ell)(1-ell).
        R=[F(63,8),F(63,8)]
        A=[1,1,-2]
        C=mul(A,[s*F(11,3),s*F(223,30)])
        print('same-label edge',s,certify(bernstein(R,A,C)))
        for b in (-1,1):
            # upper bound on the absolute numerical radius
            A=[b,s*b]
            C=mul([-b],add(X,[0,s]))
            print('numerical radius',s,b,certify(bernstein([F(7,6)],A,C)))
    print('PASS')
