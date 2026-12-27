"""Calibration of five constrained working models. This module never reads AML outcomes."""
import json, hashlib
import numpy as np
import pandas as pd
from scipy.special import gammaln,ndtr,expit
from scipy.optimize import minimize
from cohorts import D,W,ROOT,save,classes

GRID,WEIGHT=np.polynomial.legendre.leggauss(32)
GRID=(GRID+1)/2
WEIGHT=WEIGHT/2
ND=len(classes)
BASIC=['s_'+g for g in classes]+['loglambda_'+g for g in classes]+['log_range_sd','log_shape','log_pair']
BOUNDS=[(.001,.55)]*4+[(-12,0)]*4+[(np.log(.3),np.log(8)),(-4,5),(-12,0)]
def hinge(t,center=65,width=5):
    return width*np.logaddexp(0,(np.asarray(t)-center)/width)
# A double-mutant probability for a reference exponentially growing clone,
# with cumulative secondary intensity exp(-6.5)(exp(.1 t)-1).
mesh=np.arange(0,121,.05)
epicdf=-np.expm1(-np.exp(-6.5)*np.expm1(.1*mesh))
epiclock=np.r_[0,np.cumsum(.025*(epicdf[:-1]+epicdf[1:]))]
def epi(t): return np.interp(t,mesh,epiclock)

def init(base,extra=False):
    key=BASIC.copy()
    p=[.055,.10,.18,.09,-3,-5,-6,-3,np.log(3),0,-5]
    b=BOUNDS.copy()
    if base in ['M1','M3']:
        key+=['common']; p+=[.03];b+=[(0,.18)]
    if base=='M2':
        key+=['late_'+g for g in classes];p+=[.04,.1,.20,.09];b+=[(.001,.55)]*4
    if extra:
        key+=['cooperation'];p+=[.01];b+=[(0,.2)]
    return key,np.array(p),b

def pars(x,base,extra):
    delta=np.zeros(4)
    if base in ['M1','M3']:delta+=x[11]
    if base=='M2':delta=x[11:15]-x[:4]
    return x[:4],np.exp(x[4:8]),*np.exp(x[8:11]),delta,x[-1] if extra else 0

def burden(t,x,base,extra=False,lod=.02,center=65,upto=None):
    s,lam,sigma,_,_,delta,e=pars(x,base,extra)
    a=np.atleast_1d(np.asarray(t,float))[:,None]
    length=a if upto is None else np.minimum(a,upto)
    u=length*GRID
    logchange=(a-u)[:,:,None]*s+(hinge(a,center)-hinge(u,center))[:,:,None]*delta
    if e:logchange+=e*(epi(a)-epi(u))[:,:,None]
    L=np.log((2*lod)/(1-2*lod)*99999.)
    return lam*length*np.einsum('ijk,j->ik',ndtr((logchange-L)/sigma),WEIGHT)

def tree_mean(t,x,base,extra=False,center=65,frac=.5):
    # Effective mean closure for pair sharing from drift plus sampled lineages.
    _,_,_,_,kap,d,_=pars(x,base,extra)
    growth=burden(t,x,base,extra,center=center,upto=None).sum(axis=1)
    a=np.asarray(t)[:,None]
    u=a*(frac+(1-frac)*GRID)
    rate=np.exp((d[0] if base=='M1' else 0)*(hinge(u,center)-hinge(0,center)))/1e5
    drift=(1-frac)*a[:,0]*(rate@WEIGHT)
    return -np.expm1(-drift-kap*growth)

def growth_mean(df,x,base,extra=False,center=65):
    s,_,_,_,_,d,e=pars(x,base,extra)
    i=pd.Categorical(df.group,categories=classes).codes
    a,b=df.start.to_numpy(),df.end.to_numpy()
    return s[i]+(d[i]*(hinge(b,center)-hinge(a,center))+e*(epi(b)-epi(a)))/(b-a)

class Train:
    def __init__(self,lod=.01,exclude='',frac=.5):
        d=pd.read_csv(W/'trajectories.csv')
        d=d[(d.study.isin(['Fabre','BioVU']))&(d.peak>=lod)&(d.study!=exclude)]
        self.g=d.reset_index(drop=True)
        self.y=self.g.growth.values
        self.i=pd.Categorical(self.g.group,categories=classes).codes
        self.a=self.g.start.to_numpy()
        self.b=self.g.end.to_numpy()
        self.coh=[(self.g.study.values==c) for c in sorted(self.g.study.unique())]
        self.tr=pd.read_csv(D/'mitchell.csv').query('fraction==@frac').sort_values('age')
        self.ta=self.tr.age.values
        # Half of one unordered pair only for empty sections in the sensitivity run.
        n=self.tr.n.values
        self.ty=np.log(np.maximum(self.tr.shared.values,1/(n*(n-1))))
        self.frac=frac
        m=pd.read_csv(D/'msk_train.csv').sort_values('age')
        self.ms=m
        self.ma=m.age.values+.5
        self.Y=m[['DNMT3A','TET2','Splice']].to_numpy()
        self.Y=np.column_stack([self.Y,m.total.values-self.Y.sum(1)])
        assert np.min(self.Y)>=0
        self.comb=(gammaln(self.Y.sum(1)+1)-gammaln(self.Y+1).sum(1)).sum()
        if (D/'msk_hist.csv').exists():
            h=pd.read_csv(D/'msk_hist.csv')
            self.ks=h.k.values
            self.nh=h.n.values
            assert np.dot(self.ks,self.nh)==m.total.sum() and h.n.sum()==m.n.sum()
        else:
            raise RuntimeError('Need exact MSK count histogram.')
        self.n=len(d)+len(self.tr)+int(m.n.sum())
        self.args=None
    def objective(self,base,extra=False,center=65):
        X=(hinge(self.b,center)-hinge(self.a,center))/(self.b-self.a)
        Z=(epi(self.b)-epi(self.a))/(self.b-self.a)
        def ll(x,parts=False):
            s,lam,sd,alpha,kap,d,e=pars(x,base,extra)
            residual=self.y-s[self.i]-d[self.i]*X-e*Z
            # Gaussian scale profiled separately for each study.
            def norm(r):
                return -.5*len(r)*(np.log(2*np.pi*np.mean(r*r))+1)
            long=sum(norm(residual[mask]) for mask in self.coh)
            mg=burden(self.ma,x,base,extra,center=center)
            mu=mg.sum(1)
            # K|frailty is Poisson. Integrated frailty gives NB. Condition on
            # age-specific total K for the observed four-class mark counts.
            ll_nb=np.dot(self.nh,gammaln(self.ks+alpha)-gammaln(alpha)-gammaln(self.ks+1))
            ll_nb+=np.dot(self.ms.n.values,alpha*np.log(alpha/(alpha+mu)))
            ll_nb+=np.dot(self.ms.total.values,np.log(mu/(mu+alpha)))
            ll_marks=self.comb+np.sum(self.Y*np.log(mg/mu[:,None]))
            pred=tree_mean(self.ta,x,base,extra,center,self.frac)
            tree=norm(self.ty-np.log(pred))
            if parts:return dict(longitudinal=long,msk_counts=ll_nb,msk_marks=ll_marks,trees=tree)
            return -(long+ll_nb+ll_marks+tree)
        return ll

def optimize(fun,p,b,seed=0):
    # Natural parameter units differ by orders of magnitude.
    scale=np.array([.1 if high<=.55 and low>=0 else 1. for low,high in b])
    if seed:
        noise=np.random.default_rng(seed).normal(0,.35,len(p))*scale
        p=np.clip(p+noise,*np.asarray(b).T)
    opt=minimize(lambda v:fun(v*scale),p/scale,bounds=np.array(b)/scale[:,None],
                 method='L-BFGS-B',options={'ftol':1e-11,'gtol':1e-6,'maxiter':600,'maxls':40})
    return opt.x*scale,float(opt.fun),bool(opt.success)

def fit(train,model,base=None,seeds=(0,43,123),center=65):
    extra=model=='M4'
    base=base if extra else model
    names,p,b=init(base,extra)
    fn=train.objective(base,extra,center)
    multiple=[optimize(fn,p,b,s) for s in seeds]
    x,nll,ok=min(multiple,key=lambda z:z[1])
    terms=fn(x,True)
    P=len(x)+len(train.coh)+1
    return dict(model=model,base=base,extra=extra,center=center,n=train.n,k=P,
                params=dict(zip(names,x.tolist())),train_loglik=-nll,aic=2*(P+nll),bic=P*np.log(train.n)+2*nll,
                terms=terms,ok=ok,starts=[dict(seed=seed,nll=q,ok=v) for seed,(_,q,v) in zip(seeds,multiple)])

def unpack(f):
    return np.array(list(f['params'].values())),f['base'],f['extra']

def calibrate():
    train=Train()
    results=[fit(train,m) for m in ['M0','M1','M2','M3']]
    base=min(results,key=lambda f:f['bic'])
    results.append(fit(train,'M4',base['model']))
    for f in results:print(f['model'],round(f['bic'],2),f['ok'],np.round(list(f['params'].values()),3),flush=True)
    (D/'frozen.json').write_text(json.dumps(results,indent=2))
    save('calibration',[{**{k:f[k] for k in ['model','base','k','n','train_loglik','aic','bic','ok']},**f['terms']} for f in results])
    save('starts',[dict(model=f['model'],**v) for f in results for v in f['starts']])
    manifest=[W/'trajectories.csv',D/'mitchell.csv',D/'msk_hist.csv',D/'msk_train.csv',D/'frozen.json',ROOT/'fit.py']
    (D/'freeze.sha256').write_text(''.join(hashlib.sha256(p.read_bytes()).hexdigest()+'  '+str(p.relative_to(ROOT))+'\n' for p in manifest))

if __name__=='__main__':
    from cohorts import ROOT
    calibrate()
