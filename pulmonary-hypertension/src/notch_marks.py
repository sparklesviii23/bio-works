"""Independent coordinate extraction for two published graphs. Only group summaries leave the analysis."""
from itertools import product
from PIL import Image
from common import np,pd,stats,save
from geo import grab

def load(fig):
    ext="ESM" if fig==10 else "HTML"
    p=grab(f"https://pmc-oa-opendata.s3.amazonaws.com/PMC12823441.1/41591_2025_4134_Fig{fig}_{ext}.jpg")
    return np.array(Image.open(p).convert("RGB"),float)

def km():
    a=load(4)
    r,g,b=a.transpose(2,0,1)
    v=a.mean(2)
    result=[]
    for panel,left,right,xmark in [("death",70,267,67),("composite",395,592,392)]:
        def curve(first,last):
            y,x=np.nonzero((b[:38,first:last]-r[:38,first:last]>23)&(b[:38,first:last]>g[:38,first:last]))
            x=x+first
            assert np.unique(x).size>=last-first-2
            return float(np.average(y,weights=(b-r)[y,x]))
        rows=[]
        for m in [13,46,79,112,145]:
            z=np.arange(m-2,m+3)
            ink=np.maximum(0,(246-v[z,xmark]))
            rows.append(np.average(z,weights=ink))
        top,zero=np.polyval(np.polyfit([1,.75,.5,.25,0],rows,1),[1,0])
        assert abs(top-13.25)<1 and abs(zero-145)<1
        early=curve(left+37,left+57)
        end=curve(right-18,right-2)
        assert abs(early-17)<1 and abs(end-29)<1
        for radius in [1,1.5,2]:
            def interval(y):
                t=[(zero+c-y-a)/(zero+c-top-b)for a,b,c in product([-radius,radius],repeat=3)]
                return min(t),max(t)
            l,h=interval(end)
            # If at most 4 of 34 exit, then with j deaths, 30/(30+j)<=survival<=(34-j)/34.
            possible=[j for j in range(5) if 30/(30+j)<=h and l<=(34-j)/34]
            assert possible
            result.append(dict(endpoint=panel,pixels=radius,top=top,zero=zero,first=early,last=end,
                  max_before_one=interval(early)[1],survival=(zero-end)/(zero-top),low=l,high=h,
                  min_events=min(possible),max_events=max(possible)))
    save(result,"notch_curve")

def chunks(z):
    return [b for b in np.split(z,np.flatnonzero(np.diff(z)>1)+1)if len(b)]

def atrium():
    v=load(10)
    r,g,b=v.transpose(2,0,1)
    shade=v.mean(axis=2)
    y=np.flatnonzero(np.percentile(shade[35:362,77:698],85,axis=1)<244)+35
    axis=[t.mean() for t in chunks(y)]
    assert len(axis)==10
    slope,zero=np.polyfit(np.arange(45,-1,-5),axis,1)
    shift=max(abs(np.polyval([slope,zero],np.arange(45,-1,-5))-axis))
    assert shift<.65
    centers=[104,166,229,292,354,417,480,542,604,667]
    def marker(x,red):
        sel=(r[:,x]-g[:,x]>70) if red else (shade[:,x]<65)
        sel[:62]=False;sel[280:]=False
        cand=[z for z in chunks(np.flatnonzero(sel))if len(z)>=7]
        assert len(cand)==1
        return float(cand[0].mean())
    def span(x,red):
        k=marker(x,red)
        u=slice(x-3,x+4)
        y=np.flatnonzero((((np.ptp(v[:,u],axis=2)<29)&(shade[:,u]<191)).sum(axis=1))>=5)
        y=y[(y>=65)&(y<=280)]
        lo=max(t for t in y if t<k-5.8)
        hi=min(t for t in y if t>k+5.8)
        assert abs((lo+hi)/2-k)<1.9,(lo,k,hi)
        return k,lo,hi
    B=np.array([span(x,True) for x in centers]);A=np.array([span(x,False)for x in centers])
    a=(A[:,0]-zero)/slope;b=(B[:,0]-zero)/slope
    assert (b>a).all()
    # Read each end cap from its own position. No independent sampling law for the whiskers is assumed.
    summary=[];sensitivity=[]
    for model,(k,j) in {"markers":(0,0),"one whisker":(1,2)}.items():
        for radius in [0,1,2]:
            # Numerator y-axis zero is shared. A positive concentration ratio >1 decreases as the zero coordinate increases.
            ar=A[:,k];br=B[:,j]
            lower=(zero+radius-br-radius)/(zero+radius-ar+radius)
            upper=(zero-radius-br+radius)/(zero-radius-ar-radius)
            delta=ar-br
            assert np.all(delta>2*radius)
            # Use explicit enumeration to check all corners.
            corners=[(zero+x-br-y)/(zero+x-ar-z) for x,y,z in product((-radius,radius),repeat=3)]
            assert np.allclose(lower,np.min(corners,axis=0)) and np.allclose(upper,np.max(corners,axis=0))
            summary.append(dict(model=model,pixels=radius,n=len(a),scale=-slope,intercept=zero,tick_residual=shift,
               artery=a.mean(),atrium=b.mean(),difference=(b-a).mean(),min_difference=min(delta)/(-slope)-2*radius/(-slope),
               mean_ratio=(b/a).mean(),min_ratio_lower=lower.min(),min_ratio_upper=upper.min(),
               max_ratio_lower=lower.max(),max_ratio_upper=upper.max(),min_positive=int(sum(lower>1)),sign_p=2/2**len(a),
               constant_ratio_possible=bool(max(lower)<=min(upper))))
            for rmax,eta,f in product((1,1.25,1.5,2),(1,1.10),(.25,.5,.75)):
                crit=eta*(f+(1-f)*rmax)
                sensitivity.append(dict(model=model,pixels=radius,max_other=rmax,penalty=eta,fraction=f,threshold=crit,
                     certain=int(sum(lower>crit)),minimum_relative_margin=(lower/crit-1).min(),
                     all_max_other=(lower.min()/eta-f)/(1-f)))
    save(summary,"notch_atrium")
    save(sensitivity,"notch_flow")

if __name__=="__main__":
    km()
    atrium()
