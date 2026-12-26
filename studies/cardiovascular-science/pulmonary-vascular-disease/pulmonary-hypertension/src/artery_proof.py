"""Exact lower and upper bounds for the force and mean stress comparison."""
from artery import GROUPS,coefficients,load,systems
from fractions import Fraction as Q
import csv
from functools import lru_cache
import numpy as np
from pathlib import Path

T=10**11
H=10**15
D=10**9
CUT=151
LOW=54846140
HIGH=54846150
# One candidate solution. The branch proof supplies the lower bound without this candidate.
SEED=frozenset([0,1,4,5,6,7,8,9,10,17,19,20,21,23,24,26,27,28,29,32,34,37,38,42,43,46,47])
U=frozenset(range(50))


def write(rows,f):
    with Path("results",f+".csv").open("w",newline="") as stream:
        w=csv.DictWriter(stream,fieldnames=rows[0].keys(),lineterminator="\n")
        w.writeheader();w.writerows(rows)


def comma(x):
    return " ".join(map(str,x))


def sparse(x):
    return " ".join(str(i)+"="+str(v) for i,v in enumerate(x) if v)


def dot(a,b):
    return sum(i*j for i,j in zip(a,b,strict=True))


def convert(v,h):
    return [int(round(float(t)*h)) for t in v]


def lower_grid(x):
    return (x.numerator*D)//x.denominator


def generate():
    data=list(systems())
    dx,y,z,s,*_=load()
    F=[[convert(w,100)for w in f] for f,_ in data]
    B=[convert(t,T)for _,t in data]
    payload=[]
    for j in range(len(y)):
        u=[str(int(round(dx[j]*10**9))),*(str(a)for a in s[j])]
        for i in range(4):
            expr=Q(u[1+i])/(1+Q(u[0])/(5*10**9))
            assert abs(expr*T-B[i][j])<1
        payload.append(dict(pos=j,dx_pm=u[0],stress_kPa=comma(u[1:]),normalized=comma(b[j] for b in B),
                            force_centi_mN=comma(convert(y[j],100))))
    write(payload,"artery_input")
    logs=[];tree=[]
    @lru_cache(None)
    def fit(i,dropped=frozenset(),start=CUT,offset=False):
        y,t=data[i]
        j=tuple(k for k in range(y.shape[1]) if k not in dropped)
        r=coefficients(y[:,j],t,start,offset)
        return r,j

    def audit(i,start,offset,r,j):
        b=B[i][start:]
        g=F[i][start:]
        n=len(b)
        w=convert(r.x[:len(j)],H)
        w[np.argmax(w)]+=H-sum(w)
        q,c=int(round(r.x[len(j)]*H)),int(round(r.x[-2]*H)) if offset else 0
        assert min(w)>=0 and q>0
        ma=max(abs((dot([row[k] for k in j],w)+100*c)*(T//100)-q*v)+q for row,v in zip(g,b))
        hi=Q(ma,H*T)
        marg=r.ineqlin.marginals
        v=convert(marg[n:]-marg[:n],H)
        if offset:v[0]-=sum(v)
        denom=b[-1]-1-int(offset)*(b[0]+1)
        pos=dot(v,b)+sum(map(abs,v))
        if pos>0:
            fix=(pos+denom-1)//denom
            v[-1]-=fix
            if offset:v[0]+=fix
        assert dot(v,b)+sum(map(abs,v))<=0
        assert not offset or sum(v)==0
        den=sum(map(abs,v))
        support=[(k,o)for k,o in enumerate(v)if o]
        lo=Q(min(sum(g[d][k]*o for d,o in support) for k in j),100*den)
        assert lo<=hi and hi-lo<Q(2,10**7),(i,start,float(lo),r.fun,float(hi))
        return dict(low=lower_grid(lo),high=-lower_grid(-hi),b=q,c=c,weights=comma(w),dual=sparse(v))

    def record(label,i,start,omitted=frozenset(),off=False):
        r,j=fit(i,omitted,start,off)
        pr=audit(i,start,off,r,j)
        logs.append(dict(model=label,group=GROUPS[i],start=start,offset=int(off),keep=comma(j),**pr))
        return pr

    for i,(y,t) in enumerate(data):
        record("whole",i,0)
        record("shift",i,0,off=True)
        record("positive_part",i,71)
        r,j=fit(i)
        record("late",i,CUT)
        a,b=0,300
        while b-a>1:
            mid=(a+b)//2
            if fit(i,frozenset(),mid)[0].fun>.005:a=mid
            else:b=mid
        assert record("last_exclusion",i,a)["low"]>5000000
        assert record("first_fit",i,b)["high"]<=5000000
        keep=frozenset(k for k,w in zip(j,r.x) if w>.005)
        assert record("support",i,CUT,frozenset(j)-keep)["high"]<5000000
        for k in sorted(keep):
            assert record("omit_"+str(k),i,CUT,frozenset([k]))["low"]>5000000
    best,extra=min((max(fit(1,U-SEED-{k})[0].fun,fit(2,SEED|{k})[0].fun),k) for k in U-SEED)
    assert LOW/D<best<HIGH/D
    assert record("partition",1,CUT,U-SEED-{extra})["high"]<=HIGH
    assert record("partition",2,CUT,SEED|{extra})["high"]<=HIGH
    write(logs,"artery_certificate")

    def branch(a=frozenset(),b=frozenset(),path="r"):
        if len(a)==28:b=U-a
        if len(b)==22:a=U-b
        assert a.isdisjoint(b) and len(a)<=28 and len(b)<=22
        fits=[fit(1,b),fit(2,a)]
        worst=int(fits[1][0].fun>fits[0][0].fun)
        r,j=fits[worst]
        if r.fun>=LOW/D:
            cert=audit(worst+1,CUT,False,r,j)
            assert cert["low"]>=LOW
            tree.append(dict(path=path,split="",group=worst+1,dual=cert["dual"]))
            return
        w=np.zeros((2,50))
        for idx,(r,j) in enumerate(fits):
            w[idx,list(j)]=r.x[:len(j)]
        undecided=U-a-b
        assert undecided
        price=w.prod(axis=0)
        if price.max()<=1e-16:
            price=w[int(len(set(np.flatnonzero(w[0]))|a)<=28)]
        k=int(max(sorted(undecided),key=lambda j: price[j]))
        tree.append(dict(path=path,split=k,group="",dual=""))
        branch(a|{k},b,path+"0")
        branch(a,b|{k},path+"1")
    branch()
    write(tree,"artery_partition")
    print(len(logs),len(tree),best,extra,fit.cache_info(),flush=True)


if __name__=="__main__":
    generate()
