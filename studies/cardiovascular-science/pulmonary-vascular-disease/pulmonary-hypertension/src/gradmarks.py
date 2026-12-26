"""Independent measurements of the two GDF2 panels, from the public figure."""
from geo import grab
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from scipy.optimize import minimize
from common import save

BASE="https://cdn.ncbi.nlm.nih.gov/pmc/blobs/2c20/12784310/"
FIG=BASE+"099e509f0286/nihms-2118652-f0002.jpg"
VOL=BASE+"c1c56742a84e/nihms-2118652-f0001.jpg"


def colors(url):
    x=np.asarray(Image.open(grab(url))).astype(int)
    return x.transpose(2,0,1)


def peaks(r,g,b,which):
    y0,y1=(90,202) if which=="B" else (700,1044)
    t=(r-np.maximum(g,b))[y0:y1,767:851]
    yy,xx=np.mgrid[-4:5,-4:5]
    t=ndi.correlate(t.astype(float),((xx*xx+yy*yy)<10.3).astype(float))
    centers=np.array(np.where((ndi.maximum_filter(t,size=7)==t)&(t>85*37))).T
    h=np.array([(int(y+y0),int(u+767)) for y,u in centers])
    if which=="F":
        # Centers through the dark mean line and the two touching diagonal markers.
        assert len(h)==38
        h=np.vstack([h,[[910,794],[906,803]]])
    assert len(h)==40
    return h.astype(float)


def fit(r,g,b,which,starts):
    # Model disks with soft edges. Exclude the summary lines and the zero axis.
    y0,y1,low,mid,high=((94,183,114,135.5,157) if which=="B" else (803,1017,871,909,948))
    yy,xx=np.mgrid[y0:y1,766:852]
    obs=(r-.5*(g+b))[yy,xx]
    mask=ndi.distance_transform_edt(obs<82)<=2.8
    mask&=(abs(yy-mid)>2.0)&(abs(yy-883.5)>1.3)
    mask&=((abs(xx-808)>1.9)|(yy<low-1)|(yy>high+1))
    mask&=((abs(xx-808)>18)|((abs(yy-low)>1.4)&(abs(yy-high)>1.4)))
    pos=np.c_[yy[mask],xx[mask]]
    signal=np.clip(obs[mask]/218.,0,1)
    # The nearest marker determines the maximum predicted color at the pixel.
    from scipy.spatial import cKDTree
    def objective(t):
        s=t[:-1].reshape(-1,2)
        d,j=cKDTree(s).query(pos)
        raw=(t[-1]+.89-d)/1.78
        res=np.clip(raw,0,1)-signal
        coeff=res*((raw>0)&(raw<1))/1.78
        unit=(pos-s[j])/np.maximum(d[:,None],1e-8)
        grad=np.stack([np.bincount(j,coeff*h,minlength=len(s)) for h in unit.T],axis=1)
        return (.5*res@res+.005*((s-starts)**2).sum(),np.r_[(grad+.01*(s-starts)).ravel(),coeff.sum()])
    z=minimize(objective,np.r_[starts.ravel(),3.4],jac=True,method="L-BFGS-B",
               bounds=[(h-2.7,h+2.7) for h in starts.ravel()]+[(2.8,3.8)],
               options={"ftol":1e-11,"maxiter":200})
    assert z.success,z.message
    xy=z.x[:-1].reshape(-1,2)
    return xy,float(z.x[-1]),float((2*z.fun/len(signal))**.5)


def anchors(g,which):
    y0,y1=(90,422) if which=="B" else (710,1055)
    z=(255-g[y0:y1,525:531]).mean(axis=1)
    v=np.flatnonzero(z>55)
    yy=np.array([j@z[j]/z[j].sum()+y0 for j in np.split(v,np.where(np.diff(v)>1)[0]+1)])
    tick=np.arange(10,-1,-2) if which=="B" else np.arange(1,-1.1,-.5)
    coeff=np.polyfit(tick,yy,1)
    return coeff[1],-coeff[0],max(abs(np.polyval(coeff,tick)-yy))


def marks():
    r,g,b=colors(FIG)
    out={}
    rows=[]
    for k in ("B","F"):
        start=peaks(r,g,b,k)
        xy,rad,rmse=fit(r,g,b,k,start)
        origin,scale,err=anchors(g,k)
        val=np.sort((origin-xy[:,0])/scale)
        out[k]=val
        rows.append(dict(panel=k,n=len(val),origin=origin,pixels_per_unit=scale,tick_error=err,
            disk_radius=rad,optical_rmse=rmse,move=max(abs(start[:,0]-xy[:,0])),
            mean=val.mean(),sd=val.std(ddof=1),min=val.min(),max=val.max(),above_zero=sum(val>0),
            below_zero=sum(val<0),definite_negative=sum(val<-1/scale),definite_positive=sum(val>1/scale),
            fitted_bar=xy[:,0].mean(),sd_pixels=xy[:,0].std(ddof=1)))
    save(rows,"gradient_marks")
    return out,rows


if __name__=="__main__":
    print(marks()[1])
