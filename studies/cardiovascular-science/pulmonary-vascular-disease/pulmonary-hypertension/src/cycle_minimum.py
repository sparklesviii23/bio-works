"""Minimum tolerance for the complete range of phases, with a fixed observed cap.
Only group summaries are written. No waveform or individual identifiers are exported.
"""
from cycle_exact import decide,frac
from scg import reference,times,window,cycle_average,average,pd,np,save

def bracket(y,wedge,factor,D):
    # A nested family of interval observations. No search of fitted means.
    v=[frac(z)-frac(wedge) for z in y];H=factor*sum(v)/len(v)
    if H<=0:return None
    boundary=float(max(0,-min(v),max(v)-H))
    lo,hi=0.,8.
    while True:
        state,_,_=decide(y,wedge,hi,factor,D)
        if state=='feasible':break
        assert hi<256
        hi*=2.
    for i in range(20):
        if hi-lo<=.00390625:break
        progress=False
        for fracstep in [.5,.375,.625,.25,.75]:
            t=lo+(hi-lo)*fracstep
            result,_,_=decide(y,wedge,t,factor,D)
            if result in ['boundary','excluded']:lo=t;progress=True;break
            if result=='feasible':hi=t;progress=True;break
        if not progress:break
    assert hi+1.e-10>=boundary
    assert decide(y,wedge,hi,factor,D)[0]=='feasible'
    assert lo==0. or decide(y,wedge,lo,factor,D)[0] in ['boundary','excluded']
    return lo,hi,boundary

def main():
    ref=reference()
    rows=[]
    for rec in times():
        for phase in ['BL','VI']:
            row=ref.loc[(rec,phase)]
            w=pd.to_numeric(row.PCWM,errors='coerce')
            if not (times()[rec]['PA_'+phase]['datetime'] and np.isfinite(w)):continue
            cycle,_,quality=cycle_average(window(rec,'PA_'+phase)[0][10000:20000],row.PAHR,12,32)
            if cycle is None:continue
            observed=average(window(rec,'PCW_'+phase)[0][10000:20000])
            for setting,wedge,h,d in [('primary',w,4,.5),('measured wedge',observed,4,.5),('short',w,4,.25),('long',w,4,.625),('tight cap',w,2,.5)]:
                if not np.isfinite(wedge):continue
                ans=bracket(cycle,wedge,h,d)
                if ans is None:continue
                lo,hi,base=ans
                rows.append(dict(phase=phase,setting=setting,factor=h,D=d,low=lo,high=hi,baseline_infimum=base,within=quality['within_mad']))
    out=[]
    dist=[]
    for (phase,setting),g in pd.DataFrame(rows).groupby(['phase','setting']):
        x=dict(phase=phase,setting=setting,n=len(g),cap_multiple=g.factor.iloc[0],D=g.D.iloc[0],max_width=(g.high-g.low).max(),median_no_quiet=g.baseline_infimum.median(),larger_than_boundary=(g.low>g.baseline_infimum+0.01).sum(),above_cycle_mad=(g.low>g.within).sum(),below_cycle_mad=(g.high<g.within).sum())
        for q in [.0,.25,.5,.75,1.]:
            for bound in ['low','high']:x[bound+str(round(100*q))]=g[bound].quantile(q)
        out.append(x)
        for t in np.arange(0.,8.01,.25):
            dist.append(dict(phase=phase,setting=setting,n=len(g),tolerance=t,at_least_fit=(g.high<=t).sum(),at_most_fit=(g.low<=t).sum()))
    result=pd.DataFrame(out)
    save(result,'scg_minimum');save(dist,'scg_cumulative')
    print(result[['phase','setting','n','low50','high50','max_width','larger_than_boundary']].to_string(index=False),flush=True)
if __name__=='__main__':main()
