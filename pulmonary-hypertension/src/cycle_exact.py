"""Exact interval certificates for a full range of phases and time constants.
Use the binary values of the preprocessed pressure as rational inputs.
No floating point inequality decides feasibility or excludes a region.
"""
from fractions import Fraction as F
import numpy as np
from common import save
from functools import lru_cache

ZERO=F(0);ONE=F(1)
def frac(x):
    return F.from_float(float(x))

def rootbound(a,d,upper):
    """Rigorous bound on a**(1/d); the float only proposes a starting point."""
    assert a>=0 and d>=1
    if a==0 or a==1 or d==1:return a
    den=2**24
    j=int(float(a)**(1/d)*den)
    if upper:
        while F(j,den)**d<a:j+=1
        assert F(j,den)**d>=a
    else:
        while F(j,den)**d>a:j-=1
        assert F(j,den)**d<=a
    return F(j,den)

def necessary(L,U):
    """Every feasible x satisfies x>=a by the chosen observed pair."""
    n=len(L)
    # Choose a strong inequality in floating point. Re-evaluate the selected inequality exactly.
    arr=np.array([list(map(float,L)),[float(1-y) for y in U]])
    end=np.array([list(map(float,U)),[float(1-y) for y in L]])
    dist=(np.arange(n)[None,:]-np.arange(n)[:,None])%n
    np.fill_diagonal(dist,n)
    with np.errstate(divide='ignore',invalid='ignore'):
        v=(np.log(arr)[:,:,None]-np.log(end)[:,None,:])/dist[None,:,:]
    choice,i,j=np.unravel_index(np.nanargmax(v),v.shape)
    ratio=L[i]/U[j] if choice==0 else (1-U[i])/(1-L[j])
    return max(ONE,rootbound(ratio,int(dist[i,j]),False))

@lru_cache(maxsize=256)
def powers(x,n):
    assert isinstance(x,F) and x>=1
    return tuple(x**i for i in range(n+1))

def four(L,U,d,a,b):
    # Index i=1,...,n relative to the preceding grid point. A starting phase
    # inside this cell lies between samples 0 and 1. Its duration is d grid steps.
    n=len(L)
    A=powers(a,n);B=powers(b,n)
    lower=max(max(L[i-1]*A[i] for i in range(1,d+1)),max(L[i-1]/B[n-i] for i in range(d+1,n+1)))
    upper=min(U[i-1]*B[i] for i in range(1,n+1))
    v=min((1-L[i-1])*B[i] for i in range(d+1,n+1))
    z=max((1-U[i-1])/B[n-i] for i in range(d+1,n+1))
    cap=(B[n]-B[d])/(B[n]-1) if b>1 else F(n-d,n)
    return lower,upper,v,z,cap,A[d]

def impossible(L,U,d,lo,hi):
    # Interval enclosure. P is a lower bound for the phase factor h.
    l,u,K,V,C,H=four(L,U,d,lo,hi)
    if l>u:return True
    P=max(ONE,l+V,l/C)
    return P>hi or P*H>K+u or P*(H-1)>K-V or P*(H-C)>K

def direct(L,U,d,x,h,c):
    """Forward interval reachability for the witness. The last point must return to c."""
    if not (x>1 and 1<=h<=x and 0<=c<=1):return False
    val=c*h
    for i in range(d):
        val/=x
        if not L[i]<=val<=U[i]:return False
    lo=hi=c/(x**d)
    for i in range(d,len(L)):
        r=h/x if i==d else 1/x
        lo=max(L[i],lo*r)
        hi=min(U[i],1-(1-hi)*r)
        if lo>hi:return False
    return lo/h<=c<=1-(1-hi)/h

def witness(L,U,d,x):
    if x<=1:return False
    l,u,K,V,C,H=four(L,U,d,x,x)
    if l>u:return False
    hmin=max(ONE,l+V,l/C)
    hmax=min(x,(K+u)/H,(K-V)/(H-1),K/(H-C))
    if hmin>hmax:return False
    h=(hmin+hmax)/2
    zmin=max(l,h*H-K)
    zmax=min(u,h-V,h*C)
    assert zmin<=zmax
    c=(zmin+zmax)/(2*h)
    # Any active pair constraints omitted from the proposal are checked here.
    return direct(L,U,d,x,h,c)

def quiet_failure(L,U,d,a):
    # Early exit for all x>=a. A later lower endpoint must decay from each earlier upper.
    bound=ONE
    for i in range(d):
        if L[i]>bound:return True
        bound=min(bound,U[i])/a
    return False

def upperbound(L,U,d):
    # At sample j in the quiet interval pressure is at most x**(1-j).
    opts=[(float(L[j])**(-1/j),j) for j in range(1,d) if L[j]>0]
    bounds=[]
    if opts:
        _,j=min(opts)
        bounds.append(rootbound(1/L[j],j,True))
    # At t=1 the pressure p1 is at least L[0]. The first active point at d+1
    # has pressure at most 1 - h/x + p1/x^d <= 1 - L[0]*(1-x^-d).
    if L[0]+L[d]>1:
        bounds.append(rootbound(L[0]/(L[0]+L[d]-1),d,True))
    return min(bounds) if bounds else None

def check(L,U,d,limit=800):
    n=len(L);assert len(U)==n and 0<d<n
    if any(l>u for l,u in zip(L,U)):return 'boundary',0,0
    if max(L)==0:return 'feasible',0,0
    if min(U)<=0 or max(L)>=1:return 'boundary',0,0
    a=necessary(L,U)
    assert a>=1
    unknown=False;visits=0;deepest=0
    for i in range(n):
        l=L[i:]+L[:i];u=U[i:]+U[:i]
        if quiet_failure(l,u,d,a):continue
        hi=upperbound(l,u,d)
        if hi is not None and hi<=1:continue
        if hi is None:
            unknown=True
            hi=max(F(2),a*2)
        if hi<a:continue
        stack=[(a,hi,0)];used=0
        while stack:
            left,right,dep=stack.pop()
            visits+=1;used+=1;deepest=max(dep,deepest)
            if impossible(l,u,d,left,right):continue
            mid=(left+right)/2
            if witness(l,u,d,mid) or (dep==0 and (witness(l,u,d,left) or witness(l,u,d,right))):
                return 'feasible',visits,deepest
            if used>=limit or dep>=42:
                unknown=True;break
            stack.append((left,mid,dep+1))
            stack.append((mid,right,dep+1))
    return 'unresolved' if unknown else 'excluded',visits,deepest

def decide(y,wedge,tol,factor,D):
    v=[frac(z)-frac(wedge) for z in y]
    H=frac(factor)*sum(v)/len(v)
    if H<=0:return 'boundary',0,0
    L=[max(ZERO,(z-frac(tol))/H) for z in v]
    U=[min(ONE,(z+frac(tol))/H) for z in v]
    d=frac(D)*len(v)
    assert d.denominator==1
    return check(L,U,int(d))

def clinical(only_first=False):
    from scg import reference,times,window,cycle_average,scenarios,average,pd
    from cycle import solve
    ref=reference()
    rows=[]
    for rec in times():
        for phase in ['BL','VI']:
            row=ref.loc[(rec,phase)]
            w=pd.to_numeric(row.PCWM,errors='coerce')
            if not (times()[rec]['PA_'+phase]['datetime'] and np.isfinite(w)):continue
            pa=window(rec,'PA_'+phase)[0]
            pcw=window(rec,'PCW_'+phase)[0] if times()[rec]['PCW_'+phase]['datetime'] else np.full(len(pa),np.nan)
            traces={}
            for name,start,cut,n,tol,factor,D,change in scenarios():
                if only_first and name!='primary':continue
                key=(start,cut,n)
                if key not in traces:
                    y=cycle_average(pa[start*500:(start+20)*500],row.PAHR,cut,n)[0]
                    measured=average(pcw[start*500:(start+20)*500])
                    traces[key]=(y,measured)
                y,m=traces[key]
                wedge=m if change=='measured' else w+change
                status,visits,depth=('missing',0,0) if y is None or not np.isfinite(wedge) else decide(y,wedge,tol,factor,D)
                if status=='missing':other='missing'
                else:
                    p=y-wedge
                    other=solve(p,factor*p.mean(),D,tol,refinement=16)['status']
                rows.append(dict(phase=phase,scenario=name,status=status,visits=visits,depth=depth,mismatch=status!=other))
        if not only_first:print('records screened',len(rows),flush=True)
    results=[]
    for (p,s),g in pd.DataFrame(rows).groupby(['phase','scenario'],sort=False):
        counts=g.status.value_counts()
        results.append(dict(phase=p,scenario=s,n=len(g),**{k:int(counts.get(k,0)) for k in ['boundary','excluded','feasible','missing','unresolved']},disagreements=int(g.mismatch.sum()),max_depth=g.depth.max(),max_boxes=g.visits.max(),total_boxes=g.visits.sum()))
    out=pd.DataFrame(results)
    prior=pd.read_csv('results/scg_scenarios.csv')
    cols=['phase','scenario']
    both=out.merge(prior,on=cols,suffixes=('','_numerical'),validate='1:1')
    both['same_counts']=np.logical_and.reduce([both[k]==both[k+'_numerical'] for k in ['feasible','boundary','excluded','missing','unresolved']])
    out=both[list(out.columns)+['same_counts']]
    print(out[out.scenario=='primary'].to_string(index=False),flush=True)
    if not only_first:
        print('unresolved',out.unresolved.sum(),'disagree',(~out.same_counts).sum(),flush=True)
        save(out,'scg_certificates')
if __name__=='__main__':
    import sys
    clinical('--primary' in sys.argv)
