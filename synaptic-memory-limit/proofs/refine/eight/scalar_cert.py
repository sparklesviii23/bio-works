"""Exact integer checks of uniform errors on a complex sector. See sector.md."""
from fractions import Fraction as Q
from math import comb, factorial
from pathlib import Path
import sys, json

def add(a,b):
    return a[0]+b[0], a[1]+b[1]

def mul(a,b):
    x,y=a; z,w=b
    return x*z-y*w,x*w+y*z

def conj(a):
    return a[0],-a[1]

def scale(a,k):
    return a[0]*k,a[1]*k

def product(a,b):
    out=[(0,0)]*(len(a)+len(b)-1)
    for i,x in enumerate(a):
        if x!=(0,0):
            for j,y in enumerate(b):
                out[i+j]=add(out[i+j],mul(x,y))
    return out

def expansion(a,b,n):
    # Polynomial (a+bx)^n in ascending powers.
    x=[(1,0)]; y=[(1,0)]
    for _ in range(n):
        x.append(mul(x[-1],a)); y.append(mul(y[-1],b))
    return [scale(mul(x[n-i],y[i]),comb(n,i)) for i in range(n+1)]

def rational(data,z0,z1,den,projective=False):
    # x=(scale−z)/(scale+z), z=(z0+z1*t)/den
    n=len(data['q'])-1
    r=data.get('r',[0]*(n+1))
    assert len(data['f'])==len(r)==n+1
    a=den*data['scale'],0
    b=a if projective else (0,0)
    C=[product(expansion(add(a,scale(z0,-1)),add(b,scale(z1,-1)),j),
               expansion(add(a,z0),add(b,z1),n-j)) for j in range(n+1)]
    def lift(row):
        return [(sum(row[j]*C[j][i][0] for j in range(n+1)),
                 sum(row[j]*C[j][i][1] for j in range(n+1))) for i in range(n+1)]
    return C[0],lift(data['q']),lift(data['f']),lift(r)

def shift(a):
    # (1+x) substitution in integer polynomial by triangular additions
    b=a[:]
    for j in range(len(b)-1,0,-1):
        for i in range(j-1,len(b)-1):
            b[i]+=b[i+1]
    return b

def positive(a,depth=0):
    # Check homogeneous polynomial for 0<=x<infinity including infinity.
    if min(a)>=0 and a[0]>0 and a[-1]>0: return 1
    assert depth<22 and a[0]>0 and a[-1]>0, ("failed scalar bound",depth)
    return positive(shift(a),depth+1)+positive(shift(a[::-1]),depth+1)

def winding(data):
    # Projective t in [0,infinity] on upper boundary, z=(1+i*tan)*t.
    slope=Q(data['tan'])
    base,q,_,_=rational(data,(0,0),(slope.denominator,slope.numerator),slope.denominator)
    w=product(q,[conj(x) for x in base])
    def polygon(X,Y,depth=0):
        assert depth<48
        if min(X)>0 or max(X)<0 or min(Y)>0 or max(Y)<0:
            return [(X[0],Y[0]),(X[-1],Y[-1])]
        a=polygon(shift(X[::-1])[::-1],shift(Y[::-1])[::-1],depth+1)
        b=polygon(shift(X),shift(Y),depth+1)
        return a+b[1:]
    points=polygon([x for x,y in w],[y for x,y in w])
    assert points[0][1]==points[-1][1]==0
    points+=list(map(conj,reversed(points)))
    count=0
    for (x,y),(u,v) in zip(points,points[1:]):
        if y<=0<v and x*v-y*u>0: count+=1
        if v<=0<y and x*v-y*u<0: count-=1
    assert count==0,("poles",count)

def norm2(a):
    return [v[0] for v in product(a,[conj(x) for x in a])]

def compare(err,den,eps):
    e=norm2(err); q=norm2(den)
    assert len(e)==len(q)
    return positive([x*eps.numerator**2-y*eps.denominator**2 for x,y in zip(q,e)])

def check(data):
    if 'r' not in data:
        assert data['tan']=='69/50' and data['eps']=='1/44'
    winding(data)
    slope=Q(data['tan']); eps=Q(data['eps'])-Q(1,10**8)
    assert 0<slope<=Q(21,10) and eps>0
    a,b=slope.denominator,slope.numerator
    # z=Z*t/(d*(1+t)), t>=0. For the tail use z=Z*(1+t)/d instead.
    # exp(-delta*z) for delta=1 or 3/20. Truncate at delta*Re z=24.
    # |delta*z|<=56. The remainder on the segment is <=56^(m+1)/(m+1)!.
    m=200
    assert 160*Q(56**(m+1),factorial(m+1))<Q(1,10**9)
    assert 160*Q(1000,2718)**24<Q(1,10**8)
    exp_den=factorial(32); exp_num=sum(exp_den//factorial(j) for j in range(33))
    assert 100*Q(1,exp_den)<Q(1,10**9)
    # Taylor represented homogeneously with (1+t)^m denominator
    taylor=[(0,0)]*(m+1); weight=factorial(m)*a**m; power=(1,0)
    for j in range(m+1):
        coeff=scale(power,weight//(a**j*factorial(j)))
        for k in range(m-j+1):
            taylor[k+j]=add(taylor[k+j],scale(coeff,comb(m-j,k)))
        power=mul(power,(-24*a,-24*b))
    cells=0
    for mulz in ([1,Q(20,3)] if 'r' in data else [1]):
        Z=(24*a*mulz.numerator,24*b*mulz.numerator)
        d=a*mulz.denominator
        _,q,f,r=rational(data,(0,0),Z,d,True)
        if mulz==1:
            # exp(1) z exp(-z)
            L=expansion((1,0),(1,0),m+1)
            L=[scale(v,weight*d*exp_den) for v in L]
            F=product(q,[(0,0)]+[scale(mul(Z,v),exp_num) for v in taylor])
            err=[add(x,scale(y,-1)) for x,y in zip(product(f,L),F)]
        else:
            L=[scale(v,weight) for v in expansion((1,0),(1,0),m)]
            err=[add(x,y) for x,y in zip(product([add(u,scale(v,-1)) for u,v in zip(r,q)],L),product(q,taylor))]
        cells+=compare(err,product(q,L),eps)
        _,q,f,r=rational(data,Z,Z,d)
        cells+=compare(f if mulz==1 else [add(u,scale(v,-1)) for u,v in zip(r,q)],q,eps)
    return cells

if __name__=="__main__":
    root=Path(__file__).parent
    for name in sys.argv[1:] or sorted((root).glob("approx_*.json")):
        data=json.loads(Path(name).read_text())
        print(Path(name).name, "slope",data['tan'],"error",data['eps'],"leaves",check(data),"PASS",flush=True)
