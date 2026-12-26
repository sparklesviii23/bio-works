"""Utility of a matrix release. Simulated values are public test results."""
from common import np,pd,save
from site_sum import sites
from scipy.special import ndtr
from scipy.optimize import brentq
from itertools import product
from math import sqrt,log,exp

delta=1.e-6
sensitivity=sqrt(2)
r,c=np.triu_indices(6)
scale=np.where(r==c,1.,sqrt(2))

def sigma(eps):
    def discrepancy(s):
        a,b=sensitivity/(2*s),eps*s/sensitivity
        return ndtr(a-b)-exp(eps)*ndtr(-a-b)-delta
    s=brentq(discrepancy,.001,10000.,xtol=1.e-13)
    # Choose the safe upper side in this floating-point check.
    while discrepancy(s)>0:
        s+=1.e-11
    assert -1.e-12<discrepancy(s)<=0
    return s

def matrix(rows):
    x=np.array([np.ones(len(rows)),rows.center*2.-1.,(rows.age-50)/50,rows.female*2.-1.,
                (rows.sPAP-75)/75,(rows.CI-2.5)/2.5]).T
    return np.clip(x,-1,1)/sqrt(6),np.sum(np.abs(x)>1,axis=0)

def features(x):
    return x[...,r]*x[...,c]*scale

def recover(s):
    out=np.zeros((*s.shape[:-1],6,6))
    out[...,r,c]=out[...,c,r]=s/scale
    return out

def sensitivity_check():
    a=np.array([[1.,-1.,*x] for x in product([-1,1],repeat=4)])/sqrt(6)
    d=np.linalg.norm(features(a)[:,None]-features(a)[None],axis=-1)
    assert np.isclose(d.max(),sensitivity)
    u=features(a).sum(axis=0)
    np.testing.assert_allclose(recover(u),a.T@a,atol=1.e-14)
    return d.max()

def study(tr,te,name,rng,B=4096):
    x,clipped=matrix(tr)
    t,testclips=matrix(te)
    y=te.CI.to_numpy()
    base=np.sqrt(np.mean((y-tr.CI.mean())**2))
    s=features(x).sum(axis=0)
    # Repeat over offsets with the same standard normal vectors.
    z=rng.standard_normal(size=(B,len(s)))
    errors=[]
    noise=[]
    for e in [None,log(2),2.,4.,8.]:
        sd=sigma(e) if e else 0.
        noisy=s+sd*z if sd else s[None]
        w,v=np.linalg.eigh(recover(noisy))
        H=(v*np.maximum(0.,w)[:,None,:])@v.transpose(0,2,1)
        coef=np.linalg.solve(H[:,:-1,:-1]+np.eye(5),H[:,:-1,-1,None])[:,:,0]
        if not e:
            ref=np.linalg.solve(x[:,:-1].T@x[:,:-1]+np.eye(5),x[:,:-1].T@x[:,-1])
            np.testing.assert_allclose(coef[0],ref,atol=1.e-13)
        p0=(coef@t[:,:-1].T)*sqrt(6)*2.5+2.5
        p=np.clip(p0,0.,5.)
        err=p-y[None,:]
        rmse=np.sqrt(np.mean(err**2,axis=1))
        r2=1.-rmse**2/np.var(y)
        bias=err.mean(axis=1)
        low,med,high=np.quantile(rmse,[.025,.5,.975])
        meta=dict(split=name,training=len(tr),test=len(te),eps=e,delta=delta if e else 0,sd=sd,replicates=len(p))
        errors.append(dict(**meta,train_clips=sum(clipped),test_clips=sum(testclips),
                           raw_mean_RMSE=base,median_RMSE=med,lower_RMSE=low,
                           upper_RMSE=high,mean_RMSE=rmse.mean(),
                           mean_mc_se=rmse.std()/sqrt(len(p)),better_than_mean=(rmse<base).mean(),
                           median_R2=np.median(r2),mean_bias=bias.mean(),median_bias=np.median(bias),
                           projection_rate=(w[:,0]<-1.e-12).mean(),clip_predictions=(p0!=p).mean()))
        for nm,b,b0 in zip(["constant","site","age","female","sPAP"],coef.T,ref):
            left,middle,right=np.quantile(b,[.025,.5,.975])
            noise.append(dict(**meta,term=nm,unprotected=b0,lower=left,median=middle,upper=right,
                            RMSE=np.sqrt(np.mean((b-b0)**2))))
    return errors,noise

def run():
    sensitivity_check()
    rng=np.random.default_rng(2026121639)
    a,b=sites()
    pooled=pd.concat([a,b])
    mask=pooled.index%5==0
    errors=[];coef=[]
    for i,j,n in [(pooled[~mask],pooled[mask],"both"),(a,b,"CTEPH to LVF"),(b,a,"LVF to CTEPH")]:
        e,m=study(i,j,n,rng)
        errors.extend(e)
        coef.extend(m)
    save(errors,"site_gaussian")
    save(coef,"site_coef")

if __name__=="__main__":
    run()
