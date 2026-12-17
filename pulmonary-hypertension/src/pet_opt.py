"""Search for mathematical witnesses. These values are not estimates of hidden records."""
import numpy as np
from scipy import optimize as so
from pet import source,extract,calibrate
from pathlib import Path
import json

def criterion(z,fixed,goal,arm,direction,registry=True,paired=True):
    free=z.reshape(2,2,10)
    data=np.concatenate((free,fixed[None,:,:]),axis=0)
    pen=0.
    grad=np.zeros_like(data)
    for k in range(2):
        for j in range(2):
            x=data[k,j]
            idx=np.argsort(x)
            v=np.exp2(x)
            for i,t in enumerate([2.25,4.5,6.75]):
                m=int(t)
                a=idx[m:m+2]
                weights=np.array([1+m-t,t-m])
                h=float(weights@v[a]-goal[j,k,i])
                err=h-np.clip(h,-.038,.038)
                pen+=err**2*250
                grad[k,j,a]+=500*err*weights*v[a]*np.log(2)
    for u,p,scale in [(np.array([1.,0.]),.70,2),(np.array([0.,1.]),.70,2),(np.array([-1.,1.]),.04,8)]:
        x=u@data
        means=x.mean(axis=1)
        res=x-means[:,None]
        dif=means-means.mean()
        A=(res**2).sum()
        B=10*(dif**2).sum()
        if u[0]>=0 or registry:
            ratio=B/A
            h=(1+ratio)**(-13.5)-p
            h=h-np.clip(h,-.002 if p<.1 else -.028,.002 if p<.1 else .028)
            pen+=scale*scale*h*h
            g=-54*scale*scale*h*(1+ratio)**(-14.5)/A
            grad+=g*(dif[:,None]-ratio*res)[:,None,:]*u[None,:,None]
        if u[0]<0:
            # Positive direction means a larger numerical change on the plotted arm.
            h=min(0,direction*(means[2]-means[arm])-.094)
            pen+=20*h*h
            grad[arm]-=4*direction*h*u[:,None]
            if paired:
                for k in range(2):
                    sd=np.linalg.norm(res[k])
                    c=2.12/np.sqrt(90.)
                    h=max(0,abs(means[k])-c*sd)
                    pen+=25*h*h
                    grad[k]+=50*h*(np.sign(means[k])/10-c*res[k]/sd)*u[:,None]
    return pen,grad[:2].ravel()

def solve(fix,q,arm,direction,reg,paired,seed):
    rng=np.random.default_rng(seed)
    best=1e9
    for it in range(56):
        x=np.zeros((2,2,10))
        for i,j in np.ndindex(2,2):
            a,b,c=np.log2(q[j,i,:])
            u,v=rng.uniform(.25,1.4,2)
            x[i,j]=np.interp(np.arange(10),[0,2.25,4.5,6.75,9],[a-u,a,b,c,c+v])
            x[i,j]+=rng.normal(0,.093,10)
            if j and it%5!=0:
                x[i,j]=x[i,j,np.argsort(np.arange(10)+rng.normal(0,1.4,10))]
        ans=so.minimize(criterion,x.ravel(),args=(fix,q,arm,direction,reg,paired),
                 jac=True,method='L-BFGS-B',bounds=[(np.log2(.16),np.log2(5.8))]*40,
                 options=dict(maxiter=420,ftol=1.e-14,gtol=1e-8))
        if ans.fun<best:
            best=ans.fun
            if best<1e-10:
                return dict(arm=arm,direction=direction,registry=reg,paired=paired,
                    values=ans.x.reshape(2,2,10).round(8).tolist())
    print('No fit',arm,direction,reg,paired,best,flush=True)
    return None

if __name__=="__main__":
    a,q=source()
    s,d,stats=extract(a)
    _,loc,scale=calibrate(a)
    fix=((loc-2.1-d)/scale).T
    out=[]
    for arm in [0,1]:
        for direction in [-1,1]:
            for reg,paired in [(True,True),(True,False),(False,True),(False,False)]:
                t=solve(fix,q,arm,direction,reg,paired,20261216+13*arm+direction)
                if t is not None:
                    print('Verified candidate',arm,direction,reg,paired,flush=True)
                    out.append(t)
                    break
    Path("tmp/pet_candidates.json").write_text(json.dumps(out,indent=2))
