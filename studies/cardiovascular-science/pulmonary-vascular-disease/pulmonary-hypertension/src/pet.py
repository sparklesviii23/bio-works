"""Trace paired lines in PAHTCH Figure 3 and test what the summaries identify."""
from geo import grab
from common import np,pd,stats,save
from animal_names import trial
from pypdf import PdfReader
from pathlib import Path
import hashlib, itertools

def source():
    def check(p,digest):
        assert hashlib.sha256(Path(p).read_bytes()).hexdigest()==digest
    check("paper/plans/pahtch.tex","ab125435c0db680f315306ca85a8821d68a980e4ddf73741d391c54c5fb0c256")
    _,r=trial("NCT01586156")
    check("cache/geo/NCT01586156.json","6505b21f970ed088d37b8833a140acb184faf22a435914876503aa4b22ec4563")
    p=r['outcomeMeasuresModule']['outcomeMeasures'][0]
    assert p["analyses"][0]["statisticalMethod"]=="ANOVA"
    assert p["analyses"][0]["pValue"]=="0.04" and len(p["analyses"][0]["groupIds"])==3
    vals=np.array([[[float(v[k]) for k in ("lowerLimit","value","upperLimit")] for v in group['categories'][0]['measurements']] for group in p['classes']])
    assert np.array_equal(vals,np.array([[[.6,1,1.4],[.5,.6,.9],[.5,.9,1.5]],[[.7,.8,1.1],[.4,.6,.8],[.4,.7,1.]]]))
    path=grab("https://insight.jci.org/articles/view/95240/version/1/pdf/render.pdf","JCI95240.v1.pdf")
    check(path,"31dafd0e0627e4ec30da9c4e2432b595db405c3785563b64338bd87492fc751d")
    r=PdfReader(path)
    arr=np.array(r.pages[9].images[0].image)
    assert arr.shape==(917,966)
    return (255.-arr)/(255-18),vals

def extract(arr):
    # Seeds from the two sets of visible centers. The lines include two crossings.
    seed=np.array([[138,248],[254,285],[367,505],[399,467],[481,524],[513,633],[606,542],[624,790],[673,689],[695,651]],float)
    xx=np.arange(310,803)
    edge=np.clip(arr,0,1)
    def positions(col):
        z=edge[:,col]
        seg=np.where(z>.08)[0]
        spans=np.split(seg,np.where(np.diff(seg)>1)[0]+1)
        return np.array([a@z[a]/z[a].sum() for a in spans if len(a) in [4,5,6]])
    pts=[positions(x) for x in xx]
    xx0=np.array([274.5,838])
    def weight(x):
        f=(x-xx0[0])/np.ptp(xx0)
        return np.column_stack((1-f,f))
    B=weight(xx)
    d=seed.copy()
    checks=[]
    for j in range(len(d)):
        for _ in range(5):
            p=B@d[j]
            y=np.array([v[np.argmin(abs(v-y))] if len(v)>0 else np.nan for v,y in zip(pts,p)])
            keep=np.abs(y-p)<(8 if _==0 else 1.5)
            assert keep.sum()>=130
            d[j]=np.linalg.lstsq(B[keep],y[keep],rcond=None)[0]
        residual=(B@d[j]-y)[keep]
        checks.append((keep.sum(),np.sqrt(np.mean(residual**2)),np.abs(residual).max()))
    return seed,d,np.array(checks)

def calibrate(arr):
    ticks=np.array([6,5,4,3,2,1,.8,.6,.4,.2])
    z=arr[:,136:146].mean(axis=1)
    s=np.flatnonzero(z>.05)
    y=np.array([v@z[v]/z[v].sum() for v in np.split(s,np.where(np.diff(s)>1)[0]+1)])
    assert len(y)==10
    X=np.column_stack((np.ones(len(y)),-np.log2(ticks)))
    loc,scale=np.linalg.lstsq(X,y,rcond=None)[0]
    return np.column_stack((ticks,y,y-X@np.array([loc,scale]))),loc,scale


def tvalue(d):
    return abs(d.mean())*np.sqrt(len(d))/d.std(ddof=1)

def tail_bounds(d,eps):
    # Each endpoint may move by eps. An upward ordinate gives lower glucose uptake.
    n=len(d)
    m=np.array(list(itertools.product([0,1],repeat=n)))
    low=d-2*eps
    high=d+2*eps
    assert min(low.sum(),high.sum())>0
    q=low[None,:]+m*(4*eps)
    z=q.mean(axis=1)/q.std(axis=1,ddof=1)*np.sqrt(n)
    tmin=z.min()
    def f(t):
        v=np.clip(t,low,high)
        return v@(v-t)
    a=0
    b=2*(high@high+low@low)/low.sum()
    assert f(a)>0 and f(b)<0
    for _ in range(90):
        t=(a+b)/2
        if f(t)>0:a=t
        else:b=t
    y=np.clip((a+b)/2,low,high)
    tmax=tvalue(y)
    assert tmax>=z.max()-1.e-10
    return dict(p_low=2*stats.t.sf(tmax,n-1),p_high=2*stats.t.sf(tmin,n-1),
          signflip_low=2*((m@high)<=1.e-9).mean(),signflip_high=2*((m@low)<=1.e-9).mean())

def summarize(arr):
    seed,d,score=extract(arr)
    ticks,loc,scale=calibrate(arr)
    assert np.abs(d-seed).max()<5.5 and score[:,0].min()>360 and score[:,1].max()<.16
    save(pd.DataFrame(ticks,columns=['ratio','pixel_y','residual']),"pet_axis")
    rows=[]
    for label,q in [('paired_lines',d),('marker_reading',seed)]:
        u=(loc-q)/scale
        diff=q[:,1]-q[:,0]
        for eps in [0,.5,1,2,4,6]:
            drop=[tail_bounds(np.delete(diff,i),eps) for i in range(len(diff))]
            allstat=tail_bounds(diff,eps)
            hits=sum(z["p_high"]>=.005 and z["p_low"]<.015 for z in drop)
            rows.append(dict(method=label,endpoint_error=eps,log2_change=-diff.mean()/scale,
                             geometric_ratio=2**(-diff.mean()/scale),
                             fraction_decreasing=(diff>0).mean(),paired_t=tvalue(diff),
                             **allstat,omit_min=min(z['p_low'] for z in drop),omit_max=max(z['p_high'] for z in drop),
                             compatible_rounded_subsets=hits,axis_origin=loc,pixels_per_doubling=scale,
                             maximum_axis_error=abs(ticks[:,2]).max(),min_support=int(min(score[:,0])),
                             max_rmse=max(score[:,1]),max_seed_offset=np.abs(d-seed).max()))
    save(rows,"pet_pair")
    return seed,d,loc,scale

def group_check(d,seed,origin,scale,calibrate_cached):
    # The nine-person medians and quartiles are order statistics under type 7.
    # A lower bound with arbitrary within-visit order. No clinical label is assigned.
    from scipy.optimize import linprog
    raw_lower=np.array([[.45,.85,1.45],[.35,.65,.95]])
    raw_upper=raw_lower+.1
    logmid=np.array([[-1,-.2,.6],[-1.2,-.5,-.08]])
    logeps=np.array([[.05]*3,[.05,.05,.005]])
    out=[]
    ticks=np.array([6,5,4,3,2,1,.8,.6,.4,.2])
    for name,q in [("paired_lines",d),("marker_reading",seed)]:
        for combined in [False,True]:
            lo=np.log2(raw_lower);hi=np.log2(raw_upper)
            if combined:
                lo=np.maximum(lo,logmid-logeps)
                hi=np.minimum(hi,logmid+logeps)
            if not np.all(hi>=lo):
                out.append(dict(reading=name,calibration="no common value",include_log2=combined,
                   best_error=np.nan,possible_at_4=0,possible_at_6=0,possible_at_10=0,
                   incompatible_count=int((hi<lo).sum()),shortfall=(lo-hi).max()))
                continue
            for calibration in ["fixed","ticks"]:
                losses=[]
                for j in range(len(q)):
                    y=np.sort(np.delete(q,j,axis=0),axis=0)[::-1][[2,4,6]].T
                    if calibration=="fixed":
                        best=np.maximum(0,np.maximum(y-origin+scale*lo,origin-scale*hi-y)).max()
                    else:
                        # L_infty distance from a common fitted axis (a,b) at all ten
                        # tick marks and the corresponding subset order statistics.
                        A=[];B=[]
                        for v,h,l in zip(y.ravel(),hi.ravel(),lo.ravel()):
                            A.extend([[1,-h,-1],[-1,l,-1]])
                            B.extend([v,-v])
                        for x,v in zip(np.log2(ticks),calibrate_cached[:,1]):
                            A.extend([[1,-x,-1],[-1,x,-1]])
                            B.extend([v,-v])
                        z=linprog([0,0,1],A_ub=A,b_ub=B,bounds=[(None,None),(1,None),(0,None)],method="highs")
                        assert z.success and max(np.array(A)@z.x-B)<1e-6
                        best=z.fun
                    losses.append(best)
                out.append(dict(reading=name,calibration=calibration,include_log2=combined,
                             best_error=min(losses),possible_at_4=sum(t<=4 for t in losses),
                             possible_at_6=sum(t<=6 for t in losses),possible_at_10=sum(t<=10 for t in losses)))
    save(out,"pet_group")


def validate(d,origin,scale,values):
    import json
    candidates=Path("input/pet_witness.json")
    assert hashlib.sha256(candidates.read_bytes()).hexdigest()=="5886ebc506c8db6236790550a1127a16c4e61a82f5da2cd2aa43031e5bd4b70d"
    active=((origin-2.1-d)/scale).T
    logmid=np.array([[-1,-.2,.6],[-1.2,-.5,-.08]])
    logeps=np.array([[.05]*3,[.05,.05,.005]])
    assert np.all(np.abs(np.quantile(active,[.25,.5,.75],axis=1).T-logmid)<logeps)
    rows=[]
    for i,w in enumerate(json.loads(candidates.read_text())):
        j=w["arm"]
        assert w["paired"] and w["registry"]
        t=np.concatenate((np.array(w['values']),active[None,:,:]))
        assert t.shape==(3,2,10)
        delta=t[:,1]-t[:,0]
        quartiles=np.quantile(np.exp2(t),[.25,.5,.75],axis=2,method="linear").T
        assert np.all(abs(quartiles-values)<.05)
        p0,p1,p2=(stats.f_oneway(*u).pvalue for u in [t[:,0],t[:,1],delta])
        assert abs(p0-.7)<.05 and abs(p1-.7)<.05 and abs(p2-.04)<.005
        pa,pb,pc=stats.ttest_1samp(delta,0,axis=1).pvalue
        assert min(pa,pb)>.05 and abs(pc-.04)<.005
        deletion=[stats.ttest_1samp(np.delete(delta[2],k),0).pvalue for k in range(10)]
        assert any(abs(h-.01)<.005 for h in deletion)
        change=delta.mean(axis=1)
        effect=change[2]-change[j]
        assert w["direction"]*effect>.09
        rows.append(dict(example=i+1,compared_to=["placebo","fixed"][j],mean_log2_placebo=change[0],
                   mean_log2_fixed=change[1],mean_log2_plotted=change[2],contrast=effect,
                   ratio_of_ratios=np.exp2(effect),placebo_p=pa,fixed_p=pb,plotted_p=pc,
                   baseline_anova=p0,end_anova=p1,change_anova=p2,
                   quartile_max_error=abs(quartiles-values).max(),shift_px=2.1,
                   marginal_min=np.exp2(t).min(),marginal_max=np.exp2(t).max()))
    save(rows,"pet_examples")
    assert len(rows)==4
    for g,x in pd.DataFrame(rows).groupby("compared_to"):
        assert x.contrast.min()<0<x.contrast.max()

def run():
    img,values=source()
    s,d,u,w=summarize(img)
    group_check(d,s,u,w,calibrate(img)[0])
    validate(d,u,w,values)
    # A power-of-two change of scale cannot reconcile the two rounded
    # upper quartiles when the quartile is an observed value.
    assert 20**40<8*19**40

if __name__=="__main__":run()
