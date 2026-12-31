"""Generate and check exact finite certificates for orders 1 through 20."""
from fractions import Fraction as Q
from math import comb
from pathlib import Path
import json

if not __debug__: raise RuntimeError('Assertions required')
def dot(u,v):
    assert len(u)==len(v)
    return sum(a*b for a,b in zip(u,v))

def tableau(A,b):
    # The last block of columns records elementary row operations for the dual.
    m,n=len(b),len(A[0])
    rows=[list(map(Q,A[i]))+[Q(i==j) for j in range(m)]+[b[i]] for i in range(m)]
    basis=list(range(n,n+m))
    def pivot(i,j):
        r=[t/rows[i][j] for t in rows[i]]
        for k,w in enumerate(rows):
            if k!=i and w[j]: rows[k]=[u-w[j]*v for u,v in zip(w,r)]
        rows[i]=r
        basis[i]=j
    def maximize(c):
        for _ in range(5000):
            cb=[c[k] for k in basis]
            j=next((j for j in range(len(c)) if j not in basis and
                    c[j]>sum(a*w[j] for a,w in zip(cb,rows))),None)
            if j is None:
                x=[Q(0)]*len(c)
                for k,row in zip(basis,rows): x[k]=row[-1]
                y=[sum(a*w[k] for a,w in zip(cb,rows)) for k in range(n,n+m)]
                return x,y
            i=min((w[-1]/w[j],basis[i],i) for i,w in enumerate(rows) if w[j]>0)[-1]
            pivot(i,j)
        raise ArithmeticError('iteration limit')
    x,y=maximize([0]*n+[-1]*m)
    if sum(x[n:]):return None,y
    for i in reversed(range(m)):
        if basis[i]>=n:
            j=next((j for j in range(n) if rows[i][j]),None)
            if j is None:
                rows.pop(i);basis.pop(i)
            else: pivot(i,j)
    return maximize,None

def problem(r,mode):
    A=[[comb(s,j) for s in range(21)] for j in range(r+1)]
    b=[comb(20,j)*Q(13,20)**j for j in range(r+1)]
    for k,t,slack in ([(12,'.712',0),(13,'.5',-1),(14,'.5',1)] if mode=='exact'
                      else [(12,'.67865',-1),(12,'.74376',1)]):
        row=[int(s>=k) for s in range(21)]+[0]*(len(A[0])-21)
        if slack:
            for a in A:a.append(0)
            row.append(slack)
        A.append(row);b.append(Q(t))
    obj=[int(17<=s<=20) for s in range(len(A[0]))]
    return A,b,obj

def generate(r,mode):
    A,b,obj=problem(r,mode)
    solve,y=tableau(A,b)
    if solve is None:return {'infeasible':list(map(str,y))}
    out={}
    for sign,key in [(-1,'min'),(1,'max')]:
        x,y=solve([sign*i for i in obj])
        out[key]={'primal':list(map(str,x)),'dual':list(map(str,y))}
    return out

def verify(r,mode,cert):
    # This portion is independent of the simplex algorithm.
    A,b,obj=problem(r,mode)
    if 'infeasible' in cert:
        y=list(map(Q,cert['infeasible']))
        assert dot(y,b)<0 and all(dot(y,col)>=0 for col in zip(*A))
        return None
    vals=[]
    for sign,key in [(-1,'min'),(1,'max')]:
        x,y=[list(map(Q,cert[key][s])) for s in ('primal','dual')]
        assert min(x)>=0 and [dot(a,x) for a in A]==b
        assert all(dot(y,col)>=sign*c for col,c in zip(zip(*A),obj))
        assert dot(y,b)==sign*dot(obj,x)
        vals.append(dot(obj,x))
    assert vals[0]<=vals[1]
    return vals

if __name__=='__main__':
    import sys
    path=Path(__file__).with_name('finite.json')
    if '--generate' in sys.argv:
        data={mode:[generate(r,mode) for r in range(1,21)] for mode in ('exact','box')}
        path.write_text(json.dumps(data,indent=1)+'\n')
    data=json.loads(path.read_text())
    for mode in ('exact','box'):
        print(mode)
        prev=(Q(0),Q(1))
        for r in range(1,21):
            vals=verify(r,mode,data[mode][r-1])
            if vals is None: print(r,'infeasible')
            else:
                lo,hi=vals
                assert prev is not None and prev[0]<=lo<=hi<=prev[1]
                print(f'{r:2d} {float(lo):.10f} {float(hi):.10f}')
            prev=vals
