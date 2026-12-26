"""Largest feasible nonnegative pressure reference and drift of the time averages."""
from site_cone import elementary,propose,column,poly_upper,np,pd,save,F,Z,O,frac,linprog,plan
from scgdata import times,clockseconds,window
from scg import cycle_average,reference,average

def sector(y,inside,eps=F(2),goal=F(1,10000)):
    """Bound the supremum of the wedge value for a sector with strict slack at zero."""
    n=len(y);d=n//2
    err,(_,baseatoms,_)=inside
    assert err<eps
    point=set(F(i,64) for i in range(65))
    point.update(t for t,_ in baseatoms)
    lower=Z
    upper=min(y)+eps
    den=10**11
    for it in range(24):
        nodes=sorted(point)
        V=np.array(nodes,dtype=float)[None,:]**np.arange(n)[:,None]
        A=np.c_[V,np.ones(n)]
        res=linprog(np.r_[np.zeros(len(nodes)),-1],A_ub=np.vstack([A,-A[:d]]),
                    b_ub=np.array([v+eps for v in y]+[eps-v for v in y[:d]],float),method='highs-ds',
                    options={'dual_feasibility_tolerance':1.e-9,'primal_feasibility_tolerance':1.e-9})
        assert res.success
        # The LP proposed a level. The exact support function gives the upper bound.
        marg=res.ineqlin.marginals
        c=[round(den*float(v)) for v in marg[:n]-np.r_[marg[n:],np.zeros(n-d)]]
        assert max(c[d:])<=0
        penalty=max(Z,poly_upper(c,den))
        p=[F(v,den)for v in c];p[0]-=penalty
        assert sum(p)<0
        ub=(sum(a*b for a,b in zip(p,y))-eps*sum(map(abs,p)))/sum(p)
        upper=min(upper,ub)
        # Interpolate with a strict solution at zero to absorb every rounding error.
        wedge=F(round(float(res.x[-1])*den),den)
        level=[wedge]*n
        for r,q in zip(nodes,res.x[:-1]):
            if q>0:
                v=F(round(float(q)*den),den)
                level=[m+v*a for m,a in zip(level,column(r,n,False))]
        loss=max(max(x-z for x,z in zip(level,y)),max(z-x for x,z in zip(level[:d],y[:d])))
        delta=max(Z,loss-eps)+F(1,den)
        retained=(eps-err)/(eps-err+delta)
        assert retained*loss+(1-retained)*err<eps
        lower=max(lower,retained*wedge)
        assert lower<=upper
        if upper-lower<goal:break
        poly=np.polynomial.Polynomial(np.array(c,float)/den)
        for t in poly.deriv().roots():
            if abs(t.imag)<1.e-5 and 0<t.real<1 and poly(t.real)>1.e-12:
                point.add(F(round(float(t.real)*1.e10),10**10))
        if len(point)==len(nodes):break
    return lower,upper,it+1

def maximum(y):
    n=len(y)
    out=[]
    for i in range(n):
        v=y[i:]+y[:i]
        if elementary(v,False)>2:continue
        lo,hi,best,_=propose(v,False)
        if lo>2:continue
        assert hi<2
        out.append(sector(v,(hi,best)))
    if not out:return None
    return max(a for a,_,_ in out),max(b for _,b,_ in out),len(out),sum(c for _,_,c in out)

def run():
    plan()
    ref=reference()
    results=[]
    for rec,v in times().items():
        for phase in ["BL","VI"]:
            pa="PA_"+phase;pcw="PCW_"+phase
            row=ref.loc[(rec,phase)]
            w=pd.to_numeric(row.PCWM,errors="coerce")
            if not (v[pa]["datetime"] and np.isfinite(w)):continue
            cycle,_,_=cycle_average(window(rec,pa)[0][10000:20000],row.PAHR,12,32)
            if cycle is None:continue
            assert v[pcw]["datetime"]
            m=average(window(rec,pcw)[0][10000:20000])
            dt=frac(abs(clockseconds(v[pa]['datetime'])-clockseconds(v[pcw]['datetime'])))
            assert dt>=20
            distance=dt-F(9999,1000)
            q=maximum(list(map(frac,cycle)))
            part=dict(phase=phase,window=np.isfinite(m))
            if q is None:
                part.update(status="excluded")
            else:
                lo,hi,gaps,it=q
                assert hi-lo<F(1,500)
                part.update(status="compatible",maximum_low=float(lo),maximum_high=float(hi),
                        width=float(hi-lo),gaps=gaps,steps=it,reference_above=frac(w)>hi,
                        reference_lower=float(max(Z,frac(w)-hi)),reference_upper=float(max(Z,frac(w)-lo)))
                if np.isfinite(m):
                    assert frac(m)>0
                    a,b=max(Z,frac(m)-hi),max(Z,frac(m)-lo)
                    part.update(window_above=a>0,window_lower=float(a),window_upper=float(b),
                                rate_lower=float(60*a/distance),rate_upper=float(60*b/distance))
            results.append(part)
            print(len(results),phase,part["status"],round(part.get("width",0),7),flush=True)
    t=pd.DataFrame(results)
    out=[];needed=[]
    assert len(t)==38
    for phase,p in t.groupby("phase"):
        a=p[p.status=="compatible"]
        b=a[a.window]
        c=a[a.reference_above==True]
        d=b[b.window_above==True]
        out.append(dict(phase=phase,n=len(p),fit=len(a),excluded=len(p)-len(a),windows=p.window.sum(),
            both=len(b),above_reference=len(c),above_window=len(d),largest_width=a.width.max(),
            median_ceiling_lower=a.maximum_low.median(),median_ceiling_upper=a.maximum_high.median(),
            ref_median_lower=c.reference_lower.median(),ref_median_upper=c.reference_upper.median(),
            window_median_lower=d.window_lower.median(),window_median_upper=d.window_upper.median(),
            rate_median_lower=d.rate_lower.median(),rate_median_upper=d.rate_upper.median(),
            rate_max_lower=d.rate_lower.max(),rate_max_upper=d.rate_upper.max()))
        for r in [0,.5,1,2,5,10]:
            needed.append(dict(phase=phase,finite=len(b),rate_per_minute=r,compatible_min=(b.rate_upper<=r).sum(),
                               compatible_max=(b.rate_lower<=r).sum()))
    save(out,"site_ceiling")
    save(needed,"site_drift")
if __name__=="__main__":
    run()
