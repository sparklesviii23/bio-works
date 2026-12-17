"""Sharp bounds for an irreversible fraction under a positive mixture of time constants."""
from common import np,pd,save
from fractions import Fraction as F
from itertools import product
from scipy.optimize import linprog

def fraction(s,t,h):
    assert 0<=s<1 and s*s<=t<s and 0<h<=1
    # h=1 denotes an open upper endpoint for all finite time constants.
    lo=max(0,(t-h*s)/(1-h)) if h<1 else F(0)
    hi=(t-s*s)/(1-2*s+t)
    return lo,hi

def distribution(s,t,m):
    if s==m:
        return [(F(0),1-m),(F(1),m)]
    b=(t-m)/(s-m)
    weight=(s-m)/b
    return [(F(0),1-m-weight),(b,weight),(F(1),m)]

def check(s,t,h):
    lo,hi=fraction(s,t,h)
    if lo>hi:return None
    grid=set([F(1),F(0),h])
    for m in {lo,hi,(lo+hi)/2}:
        atoms=distribution(s,t,m)
        for z,w in atoms:
            assert w>=0 and 0<=z<=1 and (z==1 or z<=h)
            grid.add(z)
        assert [sum(z**i*w for z,w in atoms) for i in [0,1,2]]==[1,s,t]
    pts=np.array(sorted(float(z) for z in grid.union({h*F(i,10) for i in range(10)})))
    for sign,truth in [(1,lo),(-1,hi)]:
        fit=linprog(sign*(pts==1).astype(float),A_eq=np.vstack([np.ones(len(pts)),pts,pts**2]),b_eq=[1,float(s),float(t)],bounds=(0,None),method='highs')
        assert fit.success and abs(sign*fit.fun-float(truth))<1.e-7
    return lo,hi
def run():
    rows=[];verified=invalid=0
    for i,j,k in product(range(1,10),range(1,10),range(1,11)):
        s=F(i,10);t=s*s+F(j,10)*(s-s*s);h=F(k,10)
        pair=check(s,t,h)
        if pair is None:invalid+=1
        else: verified+=1
    for e in [0,1,2]:
        for cap in [100,90,80,75,60,55,50,40]:
            ll=[];uu=[];h=F(cap,100)
            for i,j in product([-1,1],repeat=2):
                s=F(70+i*e,100);t=F(55+j*e,100);x=check(s,t,h)
                if x:
                    l,u=x;ll.append(l);uu.append(u)
            # On the stated boxes, first moment squared is below every
            # second moment. Feasibility adds the half-plane t >= (1+h)s-h.
            left,right=F(70-e,100),F(70+e,100)
            bottom,top=F(55-e,100),F(55+e,100)
            assert right**2<bottom<=top<left
            r=check(left,top,h)
            if r:
                sx=min(right,max(left,(bottom+h)/(1+h)))
                tx=max(bottom,(1+h)*sx-h)
                q=check(sx,tx,h)
                assert q and q[0]<=min(ll) and r[1]==max(uu)
                ll.append(q[0])
                label='sharp'
            else:
                assert not ll
                label='incompatible'
            rows.append(dict(mean1=.7,mean2=.55,tolerance=e/100,cap=cap/100,status=label,lower=float(min(ll)) if label=='sharp' else None,upper=float(max(uu)) if label=='sharp' else None,lp_extrema_checked=2*verified,incompatible_grid=invalid))
    save(rows,'matrix_bounds')
if __name__=='__main__':run()
