"""Aggregate digitization sensitivity for the three published RV mass scatter panels.

No identifiers are inferred. Output consists of cross-panel correlation ranges.
"""
from pathlib import Path
from pypdf import PdfReader
from scipy import ndimage as ndi,stats
from itertools import product
from scipy.optimize import least_squares
from common import np,pd,save
from geo import grab
base='https://pmc-oa-opendata.s3.amazonaws.com/PMC13792361.1/'
def study():
    names=['PMC13792361.1.pdf','cir-154-2124-s001.pdf']
    return [PdfReader(grab(base+f)) for f in names]

def centers(img,which,col):
    # Fixed panel limits in each embedded source figure. No conversion to patient units.
    a=np.asarray(img.convert('RGB'))
    r,g,b=a.astype(float).transpose(2,0,1)
    red=((r>160)&(g<90)&(b<90));green=((g>60)&(g>1.6*r)&(g>1.6*b))
    low,high,bot=[(0,810,690),(0,610,560),(610,1215,560)][which]
    mask=red if col=='red' else green
    mat,num=ndi.label(mask);boxes=ndi.find_objects(mat)
    blobs=[]
    for j,(iy,ix) in enumerate(boxes,1):
        if not (iy.stop-iy.start>=5 and low<=ix.start<high and 60<=iy.start<bot):continue
        blobs.append((j,iy,ix))
    need=(7 if col=='red' else 21)-len(blobs)
    sizes=[(i.stop-i.start)*(j.stop-j.start) for _,i,j in blobs]
    extra=set(np.argsort(sizes)[::-1][:need])
    rad=9.1 if which==0 else 6.8
    out=[]
    for cnt,(j,iy,ix) in enumerate(blobs):
        if col=='red':
            out.append([(ix.start+ix.stop)/2,(iy.start+iy.stop)/2])
            continue
        sx=slice(ix.start-3,ix.stop+3);sy=slice(iy.start-3,iy.stop+3)
        y,x=np.mgrid[sy,sx]+.5
        observed=mat[sy,sx]==j
        known=~red[sy,sx]
        def res(params):
            p=params.reshape(-1,2)
            dist=np.hypot(x[None,:,:]-p[:,0,None,None],y[None,:,:]-p[:,1,None,None]).min(axis=0)
            model=1/(1+np.exp((dist-rad)*2.5))
            return (model-observed)[known]
        mid=[(ix.start+ix.stop)/2,(iy.start+iy.stop)/2]
        if cnt in extra:
            dx=max(0.1,(ix.stop-ix.start)/2-rad)
            dy=max(0.1,(iy.stop-iy.start)/2-rad)
            fits=[least_squares(res,np.r_[np.array(mid)-[dx,sg*dy],np.array(mid)+[dx,sg*dy]]) for sg in (-1,1)]
            fit=min(fits,key=lambda v:v.cost)
        else:fit=least_squares(res,mid)
        out.extend(fit.x.reshape(-1,2).tolist())
    return np.array(sorted(out,key=lambda v:v[1]))

def recover():
    a,b=study()
    ims=[a.pages[11].images[0].image,b.pages[5].images[0].image]
    assert [im.size for im in ims]==[(1572,2289),(1215,1751)]
    pts={}
    for col in ['green','red']:
        pts[col]=[centers(ims[0] if j==0 else ims[1],j,col) for j in range(3)]
    joint=np.stack([np.vstack([pts[c][j] for c in ['green','red']]) for j in range(3)])
    # All panels share a vertical variable. Convert to the supplemental pixel scale.
    for j in range(1):
        fit=stats.linregress(joint[j,:,1],joint[1,:,1])
        joint[j,:,1]=fit.intercept+joint[j,:,1]*fit.slope
    return joint

def matches(target,source,eps):
    """Enumerate all color-preserving assignments under a vertical error limit."""
    n=len(target)
    candidates=[[k for k in range(n) if (k<21)==(i<21) and abs(source[k]-v)<=eps] for i,v in enumerate(target)]
    order=sorted(range(n),key=lambda j:len(candidates[j]))
    q=np.full(n,-1)
    def visit(i,taken):
        if i==n:
            yield q.copy()
        else:
            j=order[i]
            for k in candidates[j]:
                if k not in taken:
                    q[j]=k
                    yield from visit(i+1,taken|{k})
    return np.array(list(visit(0,set())))

def metrics(Z,y):
    # Refit on deletion by the exact linear model identity.
    b,n,p=Z.shape
    X=Z-Z.mean(axis=1,keepdims=True)
    X=X/np.linalg.norm(X,axis=1,keepdims=True)
    y=y-y.mean(axis=1,keepdims=True)
    y=y/np.linalg.norm(y,axis=1,keepdims=True)
    A=X.transpose(0,2,1)@X
    B=np.linalg.solve(A,X.transpose(0,2,1))
    h=1/n+(X*B.transpose(0,2,1)).sum(axis=2)
    beta=B@y[:,:,None]
    e=y-(X@beta).squeeze(-1)
    r2=1-(e**2).sum(axis=1)
    cv=1-((e/(1-h))**2).sum(axis=1)*(1-1/n)**2
    r={'r2':r2,'r2_loo':cv,'max_h':h.max(axis=1)}
    if p==3:
        # Nonnegative slopes: minimum RSS on each of the 8 faces.
        best=np.zeros_like(cv)
        for mask in range(1,8):
            idx=[j for j in range(p) if mask>>j&1]
            D=X[:,:,idx]
            C=D.transpose(0,2,1)
            t=np.linalg.solve(C@D,C@y[:,:,None])
            val=((D@t)**2).sum(axis=(1,2))
            best=np.maximum(best,np.where(t.min(axis=(1,2))>=0,val,0))
        r.update(ab=A[:,0,1],ac=A[:,0,2],bc=A[:,1,2],nonnegative=best,b_mpap=beta[:,0,0],b_pvr=beta[:,1,0],b_ea=beta[:,2,0])
    return pd.DataFrame(r)
def run():
    x=recover()
    n=x.shape[1];assert x.shape==(3,28,2)
    base=x[0,:,1]
    y=-base[None,:]
    approx=x[:,:,0].T
    qc=[]
    for j,key in enumerate(['mPAP','PVR','Ea']):
        a=x[j,:,0];b=-x[j,:,1]
        r=stats.pearsonr(a,b).statistic
        q=stats.spearmanr(a,b).statistic
        assert np.round(r,2)==[.01,.15,.19][j]
        qc.append(dict(predictor=key,n=n,r=r,spearman=q,largest_sorted_gap_px=np.max(abs(b+base)),**metrics(a[None,:,None],b[None,:]).iloc[0].to_dict()))
    save(qc,'pv_image_qc')
    ref=metrics(approx[None,:,:],y)
    # Independent check of the PRESS formula by 28 refits.
    zs=np.c_[np.ones(n),approx]
    err=[]
    for i in range(n):
        m=np.arange(n)!=i
        fit=np.linalg.lstsq(zs[m],y[0,m],rcond=None)[0]
        err.append((y[0,i]-zs[i]@fit)**2)
    assert np.isclose(1-sum(err)/(np.var(y)*n*(n/(n-1))**2),ref.r2_loo[0])
    out=[]
    for eps in range(1,6):
        a,b=[matches(base,x[j,:,1],eps) for j in (1,2)]
        ia,ib=np.repeat(a,len(b),axis=0),np.tile(b,(len(a),1))
        s=np.stack([np.broadcast_to(approx[:,0],ia.shape),approx[ia,1],approx[ib,2]],axis=-1)
        v=metrics(s,np.broadcast_to(y,ia.shape))
        for k in v.columns:
            out.append(dict(tolerance_px=eps,metric=k,maps_pvr=len(a),maps_ea=len(b),combinations=len(v),minimum=v[k].min(),sorted_value=ref.at[0,k],maximum=v[k].max()))
    save(out,'pv_image_ranges')
    rng=np.random.default_rng(10893)
    rows=[]
    for delta in [0.5,1,2,5]:
        # Random bounded jitter is only a stress test, not a sampling distribution.
        Z=approx[None,:,:]+rng.uniform(-delta,delta,size=(4096,n,3))
        Y=y+rng.uniform(-delta,delta,size=(4096,n))
        v=metrics(Z,Y)
        for k in v.columns:
            rows.append(dict(radius_px=delta,metric=k,draws=len(v),minimum=v[k].min(),median=v[k].median(),maximum=v[k].max()))
    save(rows,'pv_image_jitter')
if __name__=='__main__':run()
