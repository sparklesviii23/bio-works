"""Rigorous sector certificate checker using integer matrix arithmetic."""
import json, sys
from pathlib import Path
from fractions import Fraction as F
from math import lcm

ROOT=Path(__file__).parent
ranges={"low":("1/1000","1/5"),"mid":("1/5","109/200"),
        "high":("109/200","16/25"),"top":("16/25","13/20")}


def load(path):
    return json.loads(Path(path).read_text())


def positive(A):
    """Prove strict positivity by a downward-rounded Schur complement."""
    m=len(A)
    assert all(len(row)==m and all(x==A[j][i] and type(x)==int
                      for j,x in enumerate(row)) for i,row in enumerate(A))
    B=[[x<<140 for x in row] for row in A]
    for k in range(m):
        p=B[k][k]
        if p<=0:
            return False
        for i in range(k+1,m):
            row=B[i]
            v=row[k]
            for j in range(k+1,i+1):
                row[j]-=v*B[j][k]//p
            # Rounding errors lie in [0,1) entrywise (symmetric completion).
            # Subtract a multiple of I to dominate their maximum row sum.
            row[i]-=m-k-1
    return True


def ingredients(a,b,x):
    """Integer matrices at parameter x of the linear segment from a to b."""
    name=a['name']
    assert name==b['name']
    data=load(ROOT/('approx_'+name+'.json'))
    f,r,q=[data[k] for k in ['f','r','q']]
    n=len(q)-1
    assert len(f)==len(r)==n+1
    u=(1-x)*F(a['u'])+x*F(b['u'])
    angle=F(data['tan'])
    assert 0<u<1 and u<=(1-u)*angle**2
    lam=(1-x)*F(a['l'])+x*F(b['l'])
    assert lam==F(43,100) and F(a['l'])==F(b['l'])
    assert all(type(z['D'])==int and z['D']>0 for z in (a,b))
    assert data['scale']==10 and all(type(z)==int for z in f+r+q)
    kappa=1-F(2,3)*(u+max(2*u-1,0)**2)
    delta=5*F(data['eps'])
    # kappa <= 1 over the entire interval, and lam is fixed.
    assert F(24143,10000)*(1+2*lam)<=5
    assert 0<kappa<=1 and F(24143,10000)*(kappa+2*lam)<=5
    wa=(1-x)/a['D']; wb=x/b['D']
    assert isinstance(wa,F) and isinstance(wb,F)
    N=2*n
    d=lcm(wa.denominator,wb.denominator)
    def data_matrix(key):
        left,right=a[key],b[key]
        for table in [left,right]:
            assert len(table)==N and all(len(row)==N for row in table)
        la,lb=int(wa*d),int(wb*d)
        return [[la*A+lb*B for A,B in zip(p,s)] for p,s in zip(left,right)]
    P,V=map(data_matrix,('P','V'))
    assert all(P[i][j]==P[j][i] and V[i][j]==-V[j][i] for i in range(N) for j in range(N))
    un,ud=u.numerator,u.denominator
    M=[[v*(ud-un) for v in p]+[v*un for v in z] for p,z in zip(P,V)]
    M+=[[-v*un for v in z]+[v*un for v in p] for p,z in zip(P,V)]
    den0=10**26
    den1=den0*lcm(lam.denominator,kappa.denominator,delta.denominator)
    # Construct 2*den1 times the symmetric part of B
    c=int((1-delta)*den1/den0)
    g=int(kappa*den1/den0)
    l=int(lam*den1/den0)
    def block(i,j):
        a,b=divmod(i,n+1)
        h,k=divmod(j,n+1)
        U=q[b]*q[k]*c
        W=q[b]*f[k]*g
        Z=q[b]*r[k]*l
        if a==0: return U-W if h==0 else W+Z
        return -W-Z if h==0 else U+W-2*Z
    dim=N+2
    Q=[[(block(i,j)+block(j,i))*d for j in range(dim)] for i in range(dim)]
    X=[i+i//n for i in range(N)]
    for i,xi in enumerate(X):
        for j,xj in enumerate(X):
            p=P[i][j]*2*den1
            v=V[i][j]*2*den1
            Q[xi][xj]-=p
            Q[xi+1][xj+1]+=p
            Q[xi+1][xj]-=v
            Q[xi][xj+1]+=v
    return (M,d*ud),(Q,2*d*den1)


def verify_leaf(pair):
    for (matrix,d),name in zip(pair,('angular','residual')):
        assert d>0 and positive(matrix), name+' failed'


def midpoint_controls(a,b,c):
    out=[]
    for (A,p),(B,q),(C,r) in zip(a,b,c):
        d=lcm(p,q,r)
        x,y,z=d//p,4*(d//q),d//r
        out.append(([[y*v-x*u-z*w for u,v,w in zip(U,V,W)]
                     for U,V,W in zip(A,B,C)],2*d))
    return out


def check(a,b=None,depth=7):
    if b is None:
        verify_leaf(ingredients(a,a,F(0)))
        return 1
    assert a['name']==b['name'] and F(a['u'])<F(b['u'])
    def walk(l,h,A,C,n):
        t=(l+h)/2
        B=ingredients(a,b,t)
        try:
            verify_leaf(midpoint_controls(A,B,C))
            return 1
        except AssertionError:
            if n==0:
                raise
            verify_leaf(B)
            return walk(l,t,A,B,n-1)+walk(t,h,B,C,n-1)
    cuts=[F(0),F(1)]
    if F(a['u'])<F(1,2)<F(b['u']):
        cuts.insert(1,(F(1,2)-F(a['u']))/(F(b['u'])-F(a['u'])))
    mats=[ingredients(a,b,t) for t in cuts]
    for item in mats: verify_leaf(item)
    return sum(walk(l,h,A,C,depth) for l,h,A,C in zip(cuts,cuts[1:],mats,mats[1:]))


def main(args):
    if not __debug__:
        raise RuntimeError("The exact verifier requires assertions enabled.")
    complete="--complete" in args
    items=[load(path) for path in args if path!="--complete"]
    assert items
    names=set(d['name'] for d in items)
    if complete: assert names==set(ranges)
    for name in sorted(names):
        rows=sorted((d for d in items if d['name']==name),key=lambda d:F(d['u']))
        if complete:
            assert (F(rows[0]['u']),F(rows[-1]['u']))==tuple(map(F,ranges[name]))
        total=0
        if len(rows)==1: total=check(rows[0])
        for a,b in zip(rows,rows[1:]):
            try:
                total+=check(a,b)
            except AssertionError:
                print("Failed",name,a['u'],b['u'],flush=True)
                raise
        print(name,len(rows),'nodes',rows[0]['u'],rows[-1]['u'],total,'certified pieces',flush=True)


if __name__=="__main__":
    main(sys.argv[1:])
