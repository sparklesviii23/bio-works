"""Certified approximation of a pressure segment by any positive exponential mixture.

The LP and polynomial roots propose candidates only. Exact rational arithmetic
validates each upper bound and dual witness, including between grid points.
"""
from fractions import Fraction as F
from math import comb,factorial
from functools import lru_cache
import numpy as np
from scipy.optimize import linprog
from common import pd,save
from cycle_exact import decide,frac

Z=F(0); O=F(1)
def monotone(y):
    # Exact distance to the cone of nonnegative non-increasing vectors.
    a=Z;m=y[0]
    for v in y:
        a=max(a,-v,(v-m)/2)
        m=min(m,v)
    return a


def single(y,e):
    if min(y)<-e:return False
    if max(y)<=e:return True
    lower=(Z,1);upper=(O,1)
    for i,x in enumerate(y):
        lo,hi=max(x-e,Z),x+e
        for j in range(i+1,len(y)):
            d=j-i
            if y[j]>e:
                if not hi:return False
                t=(y[j]-e)/hi
                if t**lower[1]>lower[0]**d:lower=t,d
            if lo>0:
                t=(y[j]+e)/lo
                if t**upper[1]<upper[0]**d:upper=t,d
    return lower[0]**upper[1]<=upper[0]**lower[1]


def one_bounds(y,tol):
    lo,hi=monotone(y),max(map(abs,y))
    if lo==hi:return lo,hi
    while hi-lo>tol:
        t=(lo+hi)/2
        if single(y,t):hi=t
        else:lo=t
    return lo,hi


def poly_upper(c,den):
    """Dyadic subdivisions of the Bernstein coefficients. All inputs are integers."""
    d=len(c)-1
    fact=factorial(d)
    row=[sum(c[j]*comb(i,j)*(fact//comb(d,j)) for j in range(i+1)) for i in range(d+1)]
    # Only the upper bound needs proof. Positive endpoint values at any
    # subdivision give candidates for pruning other branches.
    def rec(row,depth,cut):
        if max(row)<=cut:return cut
        if depth==0:return max(row)
        scale=1<<d
        left=[];right=[]
        for j in range(d+1):
            left.append(row[0]<<(d-j))
            right.append(row[-1]<<(d-j))
            row=[u+v for u,v in zip(row,row[1:])]
        limit=max(cut*scale,left[-1],left[0],right[0])
        b=rec(left,depth-1,limit)
        r=rec(right[::-1],depth-1,b)
        return (r+scale-1)//scale
    return F(rec(row,18,0),den*fact)


def mixture(y,maximum=O,goal=F(1,10000)):
    # Column generation uses the largest violated dual value on [0,1].
    # Output is an a posteriori bound, independent of global root finding.
    d=len(y)
    q=np.array(y,dtype=float)
    points=set(F(i,64) for i in range(65))
    bestlow,besthigh=monotone(y),max(map(abs,y))
    den=10**11
    for attempt in range(10):
        grid=sorted(maximum*r for r in points)
        V=np.array(grid,dtype=float)[None,:]**np.arange(d)[:,None]
        A=np.c_[np.vstack([V,-V]),-np.ones(2*d)]
        res=linprog(np.r_[np.zeros(len(grid)),1],A_ub=A,b_ub=np.r_[q,-q],method='highs-ds',options={'primal_feasibility_tolerance':1e-9,'dual_feasibility_tolerance':1e-9})
        assert res.success
        weights=[(r,F(round(float(w)*den),den)) for w,r in zip(res.x,grid) if w>0]
        err=max(abs(y[j]-sum((w*r**j for r,w in weights),Z)) for j in range(d))
        besthigh=min(besthigh,err)
        b=res.ineqlin.marginals
        c=[round(float(t)*den) for t in (b[:d]-b[d:])]
        h=maximum.denominator
        m=maximum.numerator
        scaled=[v*m**i*h**(d-1-i) for i,v in enumerate(c)]
        penalty=poly_upper(scaled,den*h**(d-1))
        dual=[F(v,den) for v in c]
        dual[0]-=penalty
        val=sum((p*t for p,t in zip(y,dual)),Z)/max(O,sum(map(abs,dual)))
        bestlow=max(bestlow,val)
        assert bestlow<=besthigh
        if besthigh-bestlow<=goal:break
        poly=np.polynomial.Polynomial(np.array(c,float)*float(maximum)**np.arange(d)/den)
        before=len(grid)
        for t in poly.deriv().roots():
            if abs(t.imag)<1e-7 and 0<t.real<1 and poly(t.real)>1e-10:
                points.add(F(round(float(t.real)*10**9),10**9))
        if before==len(points):break
    return bestlow,besthigh,attempt+1


def analyze(y):
    d=len(y)//2
    segs=[]
    for i in range(len(y)):
        z=y[i:i+d] if i+d<=len(y) else y[i:]+y[:i+d-len(y)]
        segs.append((monotone(z),z))
    segs.sort(key=lambda t:t[0])
    best=segs[0][0]
    top=max(map(abs,y))
    a=b=l=h=top
    tried=0;single_count=0;lp_steps=0
    for x,z in segs:
        if x<b:
            v,w,j=mixture(z)
            a,b=min(a,v),min(b,w)
            tried+=1;lp_steps+=j
        else:v=x
        if v<h:
            vl,wh=one_bounds(z,F(1,10000))
            l,h=min(l,vl),min(h,wh)
            single_count+=1
    assert a<=b and l<=h and best<=a<=h
    return dict(order=float(best),mixture_low=float(a),mixture_high=float(b),single_low=float(l),single_high=float(h),lp_windows=tried,lp_steps=lp_steps,single_windows=single_count)


def checks():
    # Analytic solutions. A sequence with constant drop has a known optimum
    # on three samples by the log-convexity of the middle sample.
    rows=[]
    for t in range(2,20):
        y=[F(t+2),F(t+1),F(t)]
        # (t+1-e)^2 = (t+2+e)*(t+e)
        ans=1/F(4*(t+1))
        lo,hi,n=mixture(y)
        assert lo<=ans<=hi
        rows.append(dict(t=t,kind='three',truth=float(ans),lo=float(lo),hi=float(hi),n=n))
    for j in range(1,13):
        y=[F(11)*F(j,13)**i+F(22)*F(12,13)**i for i in range(16)]
        lo,hi,n=mixture(y)
        assert lo==0 and hi<F(1,1000)
        rows.append(dict(t=j,kind='mixture',truth=0.,lo=float(lo),hi=float(hi),n=n))
    save(rows,'decay_check')


def records():
    from cdg import observations
    from scg import reference,times,cycle_average,window
    ref=reference()
    for rec in times():
        for phase in ['BL','VI']:
            row=ref.loc[(rec,phase)]
            w=pd.to_numeric(row.PCWM,errors='coerce')
            if not (times()[rec]['PA_'+phase]['datetime'] and np.isfinite(w)):continue
            cycle,_,_=cycle_average(window(rec,'PA_'+phase)[0][10000:20000],row.PAHR,12,32)
            if cycle is None:continue
            yield phase,cycle,w
    for row in observations(32):yield 'PH',row['pa'],row['wedge']


def main():
    checks()
    data=[]
    for pop,Y,w in records():
        y=[frac(t)-frac(w) for t in Y]
        v=analyze(y)
        state=decide(Y,w,2,4,.5)[0]
        data.append(dict(group=pop,state=state,**v))
    data=pd.DataFrame(data)
    assert data.group.value_counts().to_dict()=={'BL':20,'VI':18,'PH':9}
    rows=[]
    for (pop,g) in list(data.groupby('group'))+[(pop+'_'+state,g) for (pop,state),g in data.groupby(['group','state'])]:
        if not len(g):continue
        for name in ['order','mixture','single']:
            l=g['order' if name=='order' else name+'_low']
            h=g['order' if name=='order' else name+'_high']
            rows.append(dict(group=pop,n=len(g),model=name,at_most_two=int((h<=2).sum()),above_two=int((l>2).sum()),unknown=int(((h>2)&(l<=2)).sum()),median_lower=l.median(),median_upper=h.median(),max_width=(h-l).max(),LPs=g.lp_steps.sum()))
    save(rows,'decay_bounds')


if __name__=='__main__':main()
