"""Finite moment constraints on the PAH ratio in Table 2. Extremal arrays are mathematical examples."""
from fractions import Fraction as F
import xml.etree.ElementTree as ET
from pathlib import Path
from functools import lru_cache
from scipy.optimize import minimize_scalar
from common import np,pd,save

n=148;Z=F(0);O=F(1)
cases=[
    (0,False,4,"7.39572","7.39573","17.51286","19.55"),
    (0,True, 4,"7.44128","7.44129","11.52235","14"),
    (130,False,2,"6.47809","6.47810","11.82289","13"),
    (130,True,2,"6.52867","6.52868","9.43160","10.85"),
]
def inputs():
    t=ET.parse("cache/geo/PMC12428362.1.xml").findall(".//table-wrap")[1]
    data=[' '.join(''.join(j.itertext()).split())for j in t.iter('tr')]
    for group in [("PAH","148"),("RDW","51.31","9.75"),("RGR","0.85","2.36"),
                  ("eGFR","85.1","63.62","110.32")]:
        assert any(all(s in line for s in group)for line in data)

def config(cap,rounded,k,t,inside=False):
    a=1 if not inside else F(9999999,10000000)
    delta=F(int(rounded),200)*a
    extremes=(F('51.31')-delta,F('51.31')+delta)
    d=extremes[int(not cap)]
    sd=F('9.75')+delta
    r=F('.85')+delta
    sr=F('2.36')-delta
    q1,q2,q3=F('63.62')+delta,F('85.1')+10*delta,F('110.32')+delta
    edge=1/F(cap)if cap else F(1,10**11) if inside else Z
    assert 2*(F('63.62')-delta)-q2>=42
    g=[t,q1,q2,q3]
    mult=[k,37-k,37,37,36,1]
    return (extremes,d,sd,r,sr,g,edge,mult,k,rounded,cap)

def values(case,p):
    extremes,d,sd,r,sr,g,edge,counts,*_=case
    z=[1/v for v in g]+[edge,1/p]
    D=n*d;R=n*r
    S=n*d*d+(n-1)*sd*sd;T=n*r*r+(n-1)*sr*sr
    return z,counts,D,R,S,T

def optimize(case,p):
    # Floating point suggests multipliers only. Atom sizes need not be rounded to an integer.
    z,N,D,R,S,T=values(case,p)
    z=np.array(z,float);N=np.array(N,float)
    t=np.array([D,R],float)
    M=np.c_[np.ones(6),z]
    def obj(a,details=False):
        w=N/(a-z*z)
        u,v=np.linalg.solve((M.T*w)@M,t)
        if details:return a,-2*u,-2*v
        return float(S)*a-u*t[0]-v*t[1]-float(T)
    x=minimize_scalar(obj,bounds=(z[0]**2+1.e-9,0.07),method="bounded",
                      options=dict(xatol=1.e-13)).x
    return tuple(F(round(1.e12*h),10**12)for h in obj(x,True))

def bound(case,coef,j,low,high):
    a,b,c=coef
    extremes,d,sd,r,sr,(t,q1,q2,q3),edge,counts,k,rounded,cap=case
    if not(a>1/t**2 and b<0 and c>2*r):return
    # h(z)=max over real cell widths of (z^2-a)D^2-(b+cz)D. Convex in z.
    def h(z):
        return (b+c*z)**2/(4*(a-z*z))
    # For every G >=42 a tangent at each quartile lies above h(1/G).
    def tangent(q):
        deriv=-(b*q+c)*(b+a*c*q)/(2*(a*q*q-1)**2)
        if deriv<=0 or h(1/q)+(42-q)*deriv<h(F(1,42)):return False
        # The cleared cubic has a double zero at q and positive leading coefficient.
        return True
    if not all(tangent(q)for q in (q1,q2,q3)):return
    # h(1/G) is increasing for G>=q1, including the unpaired upper tail.
    if b*q1+c>=0 or b+a*c*q1<=0:return
    top=h(1/t);a1=h(1/q1)
    if j<k:
        if top<a1:return
        first=k*top+(38-k)*a1
    elif j>k:
        if top>a1:return
        first=(k+1)*top+(37-k)*a1
    else:
        first=k*top+(37-k)*a1+max(h(1/low),h(1/high))
    v=first+37*h(1/q2)+37*h(1/q3)+36*h(edge)
    v+=n*max(a*z*z+b*z for z in extremes)+a*(n-1)*sd*sd
    v+=n*(c*r-r*r)-(n-1)*sr*sr
    return v

def certify(case,end):
    extremes,d,sd,r,sr,(t,q1,q2,q3),edge,counts,k,rounded,cap=case
    trials=[]
    @lru_cache(None)
    def coeff(p):return optimize(case,p)
    def prove(j,l,h,depth=0):
        for p in ([end] if j<k else [t+F(1,100),t+F(1,10),t+F(1,2)] if j>k else [(l+h)/2,end,t+F(1,100),t+F(1,2),l,h]):
            co=coeff(p)
            v=bound(case,co,j,l,h)
            if v is not None and v<0:
                trials.append(dict(cap=cap,rounded=rounded,test=str(t),mode=j-k,
                    left=str(l),right=str(h),alpha=str(co[0]),beta=str(co[1]),gamma=str(co[2]),gap=float(-v)))
                return
        if j!=k or depth>23:raise ArithmeticError((cap,rounded,j,float(l),float(h),float(p),str(v)[:70]))
        mid=(l+h)/2
        prove(j,l,mid,depth+1)
        prove(j,mid,h,depth+1)
    for j in (k-1,k+1,k):prove(j,t,q1)
    return trials

def allocations(case,p):
    # A and B impose the two exact first moments. Parameter a controls both second moments.
    z,m,D,R,S,T=values(case,p)
    def attempt(a):
        w=[c/(a-v*v)for c,v in zip(m,z)]
        H=sum(w); J=sum(c*u for c,u in zip(w,z));K=sum(c*u*u for c,u in zip(w,z))
        det=H*K-J*J
        A=(D*K-R*J)/det;B=(R*H-D*J)/det
        widths=[(A+B*v)/(a-v*v) for v in z]
        ss=S-sum(c*d*d for c,d in zip(m,widths))
        tt=T-sum(c*(v*d)**2 for c,d,v in zip(m,widths,z))
        up=(tt-z[4]**2*ss)/(z[0]**2-z[4]**2)
        low=ss-up
        if min(widths)>0 and 0<=up<2*widths[0]**2 and 0<=low<2*widths[4]**2:
            return widths,up,low
        return None
    alpha=optimize(case,p)[0]
    for j in range(1,16):
        for multiple in range(1,10):
            a=alpha+F(multiple,10**j)
            w=attempt(a)
            if w:
                widths,up,low=w
                assert sum(c*d for c,d in zip(m,widths))==D
                assert sum(c*d*v for c,d,v in zip(m,widths,z))==R
                assert sum(c*d*d for c,d in zip(m,widths))+up+low==S
                assert sum(c*(d*v)**2 for c,d,v in zip(m,widths,z))+up*z[0]**2+low*z[4]**2==T
                assert min(m[0],m[4])>=2
                g=sorted(t for c,v in zip(m,z)for t in [1/v]*c)
                assert [(g[i-1]+g[i])/2 for i in [37,74,111]]==case[5][1:]
                return a,w
    raise ArithmeticError(("No allocation",case[-1],case[-2],float(alpha),float(p)))

def run():
    inputs()
    checks=[];solutions=[];out=[]
    for cap,rounded,k,low,high,partial,end in cases:
        upper=config(cap,rounded,k,F(high))
        trials=certify(upper,F(end))
        checks.extend(trials)
        print(cap,rounded,"certified",len(trials),flush=True)
        lower=config(cap,rounded,k,F(low),True)
        a,(centers,up,lo)=allocations(lower,F(partial))
        z,m,*_=values(lower,F(partial))
        for i in range(len(m)):
            solutions.append(dict(cap=cap,rounded=rounded,multiplicity=m[i],G=str(1/z[i]),
                    central_D=str(centers[i]),D_numeric=float(centers[i]),
                    paired_squared_change=str((up if i==0 else lo if i==4 else Z)/2)))
        out.append(dict(cap=cap,rounded=rounded,threshold_low=low,threshold_high=high,
                    high_ratio_count=k,partial=partial,boxes=len(trials),least_gap=min(u['gap']for u in trials)))
    save(out,"ratio_filter")
    save(checks,"ratio_filter_checks")
    save(solutions,"ratio_filter_witness")

if __name__=="__main__":
    run()
