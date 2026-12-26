"""Exact exclusion of an early threshold using the mean and squared standard error."""
import math
from math import comb
from fractions import Fraction as Q
import csv
from pathlib import Path
from artery_gram import coefficients,curves,cheb,np,J,PRECISION,verify
from common import save
from scipy.optimize import brentq

def plus(a,b,t=Q(1)):
    return [(a[i] if i<len(a) else Q())+t*(b[i] if i<len(b) else Q()) for i in range(max(len(a),len(b)))]


def times(a,b):
    v=[Q(0)]*(len(a)+len(b)-1)
    for i,x in enumerate(a):
        for j,y in enumerate(b):
            v[i+j]+=x*y
    return v


def evaluate(a,x):
    r=Q()
    for v in reversed(a):r=x*r+v
    return r


def compose(a,x):
    r=[]
    for v in reversed(a):
        r=plus(times(r,x),[v]) if r else [v]
    return r


def real_poly(p):
    items=[[Q(1)],[Q(-1),Q(2)]]
    for k in range(2,len(p)):
        items.append(plus(times(items[-1],[Q(-2),Q(4)]),items[-2],-1))
    v=[]
    for c,t in zip(p,items):v=plus(v,t,Q(c,J))
    return v


def bernstein(a,length):
    n=len(a)-1
    return [sum(c*length**k*Q(comb(i,k),comb(n,k))for k,c in enumerate(a[:i+1])) for i in range(n+1)]


def negative(box,level=0):
    if max(box)<0:return 1
    assert min(box)<0 and level<40
    left=[box[0]];right=[box[-1]]
    while len(box)>1:
        box=[(a+b)/2 for a,b in zip(box,box[1:])]
        left.append(box[0]);right.append(box[-1])
    return negative(left,level+1)+negative(right[::-1],level+1)


def window(n,m,p):
    # The variable is true strain divided by its maximum.
    mean=real_poly(m);var=real_poly(p)
    def terms(sign):
        a=plus([Q(1)-sign*Q(6,PRECISION)],mean,-1)
        b=plus([(n-1)**2*sign*Q(11,PRECISION)],var,(n-1)**2)
        return a,plus(times(a,a),b,-1)
    def rough(x,sign):
        h=cheb.chebval(2*x-1,np.asarray(m)/J)+sign*6/PRECISION
        v=cheb.chebval(2*x-1,np.asarray(p)/J)+sign*11/PRECISION
        return float(h-1+(n-1)*math.sqrt(max(0.,v)))
    def root(sign):
        xx=np.linspace(0,1,1001)
        j=next(j for j,x in enumerate(xx) if rough(x,sign)>=0)
        if j==0:return Q(0)
        w=brentq(lambda z:rough(z,sign),xx[j-1],xx[j])
        return Q(round(w*10**10)-2*sign,10**10)
    l,r=root(1),root(-1)
    assert 0<=l<=r<=1
    a,b=terms(1)
    count=sum(negative(bernstein([-v for v in u],l)) for u in (a,b)) if l else 0
    a,b=terms(-1)
    assert evaluate(a,r)<=0 or evaluate(b,r)<0
    return l,r,count


def run():
    from artery import workbook, values
    w=workbook()
    tab={(r["group"],int(r["sign"])):r for r in csv.DictReader(Path("input/artery_gram.tsv").open(),delimiter="\t")}
    rows=[];proof=[]
    for i,(name,n,z,y,err,u,v) in enumerate(curves()):
        p=[int(t)for t in tab[name,1]["target"].split()]
        assert max(abs(j-k) for j,k in zip(p,coefficients(z,v)))<=1
        m=[round(float(t)*J) for t in cheb.chebfit(2*z/z[-1]-1,u,5)]
        assert max(abs(u-cheb.chebval(2*z/z[-1]-1,np.array(m)/J)))<1e-11
        obs=values(w(1)[4:38],28+i) if i<4 else values(w("S9")[4:9],24+i-4)
        l,r,k=window(n,m,p)
        early=min(obs)
        j=int(np.argmin(abs(z-early)))
        lo,hi=float(l)*z[-1],float(r)*z[-1]
        m0=u[j];se0=v[j]
        nxt=int(np.flatnonzero(u+(n-1)*v>=1)[0])
        rows.append(dict(group=name,n=n,n_obs=len(obs),earliest=early,position=j,
            observed_mean=m0,observed_sem=se0,upper_value=m0+(n-1)*se0,needed_se=(1-m0)/(n-1),
            lower=lo,upper=hi,excluded=int(z[j+1]<lo),first_grid=z[nxt],next_position=nxt,
            tolerance=1/PRECISION,bernstein_intervals=k,max_strain=z[-1]))
        proof.append(dict(group=name,mean=" ".join(map(str,m)),var=" ".join(map(str,p)),lo=str(l),hi=str(r)))
    save(rows,"artery_window")
    save(proof,"artery_polynomial")


if __name__=="__main__":
    run()
