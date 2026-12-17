"""Closure of the sampled common-input pressure model with no fixed upper bound on the input."""
from decay import poly_upper,records,frac,F,np,pd,save
from site_offset import plan
from scipy.optimize import linprog
from math import comb
from functools import lru_cache

Z=F(0);O=F(1)

def column(r,n,signed):
    if signed:
        g=[Z]
        for j in range(1,n):g.append(r*g[-1]-O)
    else:
        g=[O]
        for j in range(1,n):g.append(r*g[-1])
    return g

def primal(y,signed,nodes,res,den):
    n=len(y);d=n//2
    b=F(round(float(res.x[-2])*den),den)if signed else Z
    atoms=[(r,F(round(float(z)*den),den)) for z,r in zip(res.x,nodes)if z>0]
    assert all(0<=r<=1 and mass>=0 for r,mass in atoms)
    pressure=[b]*n
    for r,q in atoms:
        pressure=[v+q*u for v,u in zip(pressure,column(r,n,signed))]
    extra=[max(Z,u-v)if j>=d else Z for j,(u,v)in enumerate(zip(y,pressure))]
    err=max(abs(p+e-t)for p,e,t in zip(pressure,extra,y))
    return err,(b,atoms,extra)

def dual(y,signed,res,den):
    n=len(y);d=n//2
    marg=res.ineqlin.marginals
    c=[round(den*float(v)) for v in marg[:n]-np.r_[marg[n:],np.zeros(n-d)]]
    assert max(c[d:])<=0
    if signed:
        c[0]=-sum(c[1:])
        raw=[-sum(c[j+1:]) for j in range(n-1)]
    else:raw=c[:]
    penalty=max(Z,poly_upper(raw,den))
    p=[F(v,den) for v in c]
    p[0]-=penalty
    if signed:
        p[1]+=penalty
        assert sum(p)==0
    norm=sum(map(abs,p))
    bound=sum(t*x for t,x in zip(p,y))/norm if norm else Z
    return max(Z,bound),raw

def propose(y,signed,goal=F(1,100000)):
    n=len(y);d=n//2
    points=set(F(i,64) for i in range(65))
    lo=Z
    hi=None;best=None
    for it in range(22):
        nodes=sorted(points)
        r=np.array(nodes,dtype=float)
        V=r[None,:]**np.arange(n)[:,None]
        if signed:V=np.c_[-np.vstack([np.zeros(len(r)),np.cumsum(V[:-1],axis=0)]),np.ones(n)]
        A=np.c_[np.vstack([V,-V[:d]]),-np.ones(n+d)]
        rhs=np.array(y+[-v for v in y[:d]],dtype=float)
        bounds=[(0,None)]*len(nodes)+([(None,None)]if signed else[])+[(0,None)]
        res=linprog(np.r_[np.zeros(V.shape[1]),1],A_ub=A,b_ub=rhs,bounds=bounds,method="highs-ds",
                     options={'dual_feasibility_tolerance':1.e-9,'primal_feasibility_tolerance':1.e-9})
        assert res.success,res.message
        ub,witness=primal(y,signed,nodes,res,10**11)
        lb,coeff=dual(y,signed,res,10**11)
        lo=max(lo,lb)
        if hi is None or ub<hi:hi,best=ub,witness
        assert lo<=hi
        if hi-lo<=goal and (lo>2 or hi<2 or hi==lo):break
        poly=np.polynomial.Polynomial(np.array(coeff,float)/1.e11)
        candidates=[float(t.real)for t in poly.deriv().roots()if 0<=t.real<=1 and abs(t.imag)<1.e-5]
        for t in candidates:
            if poly(t)>1.e-11:points.add(F(round(t*1.e10),10**10))
        if len(points)==len(nodes):break
    return lo,hi,best,it+1

def elementary(y,signed):
    # The common quiet segment is nonincreasing. The tail has no lower constraint.
    v=Z;m=y[0]
    for j,u in enumerate(y):
        if not signed:v=max(v,-u)
        if j<len(y)//2:
            v=max(v,(u-m)/2)
            m=min(m,u)
    return v

def bound(y,signed):
    n=len(y)
    order=sorted((elementary(y[i:]+y[:i],signed),i) for i in range(n))
    low=high=best=None
    tried=steps=0
    for a,i in order:
        if high is not None and a>=high:break
        u,v,witness,rounds=propose(y[i:]+y[:i],signed)
        tried+=1;steps+=rounds
        u=max(u,a)
        low=min(low,u) if low is not None else u
        if high is None or v<high:
            high=v;best=(i,witness)
    assert low<=high
    return low,high,best,tried,steps

def lift(y,witness,signed,err):
    """Enclose the error of a finite common pressure input. Time is in sample intervals."""
    from math import isqrt
    b,atoms,extra=witness
    n=len(y);d=n//2
    assert min(extra)>=0 and not any(extra[:d])
    assert err<2
    spare=min(F(1,10**5),(F(2)-err)/4)
    for bits in (32,48,64,96,128):
        D=1<<bits
        modes=[];offset=b
        for r,q in atoms:
            if not q:continue
            u=min(D-1,max(1,isqrt((D*D*r.numerator)//r.denominator)))
            t=F(u,D);s=t*t
            x=q/(1-s) if signed else q
            if signed:offset-=x
            amplitude=x*(1-s**n)/(t-s)
            assert amplitude>0 and 0<s<1
            modes.append((s,t,amplitude))
        pred=[offset+v for v in extra]
        for s,t,a in modes:
            # Pulse of unit height in (0, 1/2), periodically extended.
            u=a*(t-s)/(1-s**n)
            for i in range(n):
                pred[i]+=u
                u*=s
        measured=max(abs(v-u)for v,u in zip(pred,y))
        if measured<=err+spare:break
    else:raise ArithmeticError("Finite rate approximation")
    # Extra nonnegative input ends at each active sample. Its width is at most 1/4.
    M=max(O,max(extra))
    coeff=sum((a*(1-s)/s/(1-s**n)for s,t,a in modes),Z)*sum(extra)
    h=F(1,4)
    while coeff*h>spare:h/=2
    L=1
    while M/2**L>spare:L+=1
    # The last component has time constant h/L, weight one before normalization.
    total=measured+coeff*h+M/2**L
    assert total<2
    assert signed or offset==0
    return dict(upper=float(total),components=len(modes)+1,
             pulse_width=float(h),fast_scale=float(h/L),rounding=bits)

def controls():
    out=[]
    for n in [8,12,16,24,32]:
        d=n//2
        y=[F(j) for j in range(d)]+[F(d+1)]*d
        for sign in [False,True]:
            for kind,t,truth in [('increasing',y,F(d-1,2)),('interrupt',[F(12)]*d+[Z]*d,None),
                                 ('constant offset',[F(-4)]*n,Z if sign else F(4))]:
                a,b,_,_=propose(t,sign)
                if truth is not None:assert a<=truth<=b
                assert b-a<F(1,1000)
                out.append(dict(n=n,signed=sign,kind=kind,lo=float(a),hi=float(b),truth=float(truth)if truth is not None else None))
            zero=[F(12)-2*i for i in range(d)]+[F(25)]*d
            lo,hi,_,_=propose(zero,True)
            assert lo==0 and hi<F(1,1000)
    save(out,"site_cone_controls")

def run():
    plan()
    controls()
    fitted=[]
    out=[]
    for num,(pop,Y,wedge) in enumerate(records()):
        for name,offset,signed in [('reference',wedge,False),('nonnegative',0,False),('free',0,True)]:
            y=[frac(t)-frac(offset)for t in Y]
            a,b,(i,witness),gaps,steps=bound(y,signed)
            if b<2:
                fitted.append(dict(source=pop,offset=name,**lift(y[i:]+y[:i],witness,signed,b)))
            rec=dict(source=pop,offset=name,lo=float(a),hi=float(b),width=float(b-a),gaps=gaps,steps=steps,
                     status="fit"if b<2 else "excluded" if a>2 else "boundary")
            print(num,pop,name,round(float(a),6),round(float(b),6),gaps,steps,rec["status"],flush=True)
            out.append(rec)
        assert out[-1]["lo"]<=out[-2]["hi"]+1.e-9 and out[-2]["lo"]<=out[-3]["hi"]+1.e-9
    p=pd.DataFrame(out)
    assert len(p)==141
    q=p.groupby(["source","offset"],as_index=False).agg(n=("status","size"),
            fit=("status",lambda a:(a=="fit").sum()),excluded=("status",lambda a:(a=="excluded").sum()),
            boundary=("status",lambda a:(a=="boundary").sum()),median_lower=("lo","median"),median_upper=("hi","median"),
            max_lower=("lo","max"),max_upper=("hi","max"),max_width=("width","max"),gaps=("gaps","sum"),steps=("steps","sum"))
    save(q,"site_cone")
    assert len(fitted)==q.fit.sum()
    save(pd.DataFrame(fitted).groupby(["source","offset"],as_index=False).agg(
            n=("components","size"),max_components=("components","max"),max_error=("upper","max"),
            min_pulse_width=("pulse_width","min"),min_scale=("fast_scale","min"),max_bits=("rounding","max")),"site_lift")
    t=pd.DataFrame(dict(source=p.source.values[::3],reference=p.status.values[::3],nonnegative=p.status.values[1::3],free=p.status.values[2::3]))
    save(t.value_counts().rename("n").reset_index(),"site_cone_changes")

if __name__=="__main__":
    run()
