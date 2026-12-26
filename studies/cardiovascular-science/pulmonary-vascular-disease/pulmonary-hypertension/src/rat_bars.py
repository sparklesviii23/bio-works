"""Read the displayed intervals in Figure 7 and invert the two possible definitions."""
import numpy as np
from scipy import stats
from scipy.optimize import brentq
from math import hypot,sqrt
from itertools import product,combinations
from xml.etree import ElementTree as ET
from pypdf import PdfReader
from common import save
from geo import grab

def graphical():
    base='https://pmc-oa-opendata.s3.amazonaws.com/PMC11608234.1/PMC11608234.1'
    doc=ET.parse(grab(base+'.xml'))
    text=' '.join(''.join(doc.getroot().itertext()).split())
    assert 'mean ± SE' in text and 'n = 5 each group, t-test' in text
    assert 'standard deviations (± SD)' in text and 'Biochemical analyses were performed using Student t-test' in text
    page=PdfReader(grab(base+'.pdf')).pages[11]
    assert '522 common' in ' '.join(page.extract_text().split())
    im=np.array(page.images[0].image.convert('L'),dtype=float)
    assert im.shape==(2362,1596)
    return im

def bars(im):
    r=[]
    for arm,top,bottom in [('MCT',156,336),('SuHx',684,870)]:
        for j,x in enumerate([906,950,1210,1254,1514,1558]):
            local=im[:,x-16:x+17]
            shade=np.median(local[:,[2,3,4,-3,-4,-5]],axis=1)
            ink=shade-local[:,11:22].mean(axis=1)
            y0=bottom+6*int(top==156 and j in [2,3])
            ix=np.arange(top,y0-4)
            dark=ix[shade[ix]<235]
            edge=next(int(t[0]) for t in np.split(dark,np.flatnonzero(np.diff(dark)>1)+1)if len(t)>6)
            def cap(side):
                ok=ix[(ix-edge)*side>5]
                best=ok[ink[ok].argmax()]
                assert ink[best]>80,(x,ink[best])
                g=np.arange(best-1,best+2)
                return np.average(g,weights=np.maximum(0,ink[g]-27))
            u,l=cap(-1),cap(1)
            assert u<edge<l and abs(.5*(u+l)-edge)<1.9
            r.append(dict(model=arm,protein=['AMPK','mTOR','SERCA2'][j//2],treated=j%2,center_x=x,edge_y=edge,
                 top=u,bottom=l,mean=(u+l)/2,half=(l-u)/2,baseline=y0))
    return r

def margin(a,b,d,k,r):
    # For |change of mean|+|change of half-width|<=r in each group, maximize the rejection margin.
    m,n=max(a-r,0),max(b-r,0)
    points=list(product((m,a),(n,b)))
    if k>1:
        w=sqrt(k*k-1)
        for x in (m,a):
            if n<=x/w<=b:points.append((x,x/w))
        for y in (n,b):
            if m<=y/w<=a:points.append((y/w,y))
    val,x,y=max((x+y-k*hypot(x,y),x,y)for x,y in points)
    return d+2*r-a-b+val,x,y

def compare(s):
    out=[]
    for j,(u,v,alpha)in enumerate(zip(s[::2],s[1::2],[.05,.05,.05,.001,.05,.01])):
        d=abs(u['mean']-v['mean'])
        a=u['half'];b=v['half']
        for scale,factor in [('SE',1),('SD',sqrt(5))]:
            t=d*factor/hypot(a,b)
            for sides in [2,1]:
                k=stats.t.isf(alpha/sides,8)/factor
                f=lambda r:margin(a,b,d,k,r)[0]
                r=0 if f(0)>=0 else brentq(f,0,50,xtol=1e-12)
                m,x,y=margin(a,b,d,k,r)
                assert abs(m)<1.e-7 or (m>=0 and r==0)
                assert (a-x)<=r+1e-8 and (b-y)<=r+1e-8
                out.append(dict(model=u['model'],protein=u['protein'],scale=scale,sides=sides,alpha=alpha,
                        half_control=a,half_disease=b,gap=d,t=t,df=8,p=sides*stats.t.sf(t,8),limit_factor=k,
                        px_min=r,min_half_control=x,min_half_disease=y,
                        meets_at_1=f(1)>0,meets_at_2=f(2)>0,meets_at_3=f(3)>0,
                        paired_perfect_min_p=sides*stats.t.sf(factor*d/abs(a-b),4)))
    save(out,"rat_bar_tests")
    return out

def validate():
    # Alternative lower-dimensional edge check with numerical optimization.
    from scipy.optimize import minimize_scalar
    rng=np.random.default_rng(20261216)
    rows=[]
    for j in range(200):
        a,b,d,k,h=rng.uniform([0.1,0.1,0,0.5,0],[30,30,50,6,40])
        f=lambda t:min(t,a)+min(t,b)
        opt,x,y=margin(a,b,d,k,h)
        maximum=-np.inf
        for sign in [0,1]:
            u,v=(a,b) if sign else (b,a)
            for w in [u,max(0,u-h)]:
                loss=lambda z:k*hypot(w,z)-w-z
                m=max(0,v-h)
                r=minimize_scalar(loss,bounds=(m,v),method='bounded',options={'xatol':1e-12})
                maximum=max(maximum,-min(r.fun,loss(m),loss(v)))
        assert abs(opt-(d+2*h-a-b+maximum))<1e-9
        rows.append(dict(test=j,formula=opt,edge=d+2*h-a-b+maximum))
    save(rows,"rat_bar_test_check")

def run():
    x=bars(graphical())
    save(x,"rat_bar_positions")
    t=compare(x)
    validate()
    for r in t:
        if r['sides']==2:print(r['model'],r['protein'],r['scale'],r['p'],r['px_min'])
if __name__=="__main__":run()
