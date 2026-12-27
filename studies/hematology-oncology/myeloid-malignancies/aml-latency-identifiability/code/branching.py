"""Exact Yule threshold sensitivity for the counts, using the same reduced tree and
secant observation models. Fit uses CH data only. Evaluation is separate."""
import numpy as np
from pathlib import Path
import pandas as pd
import json
import fit as cal
from fit import GRID,WEIGHT,pars,hinge,epi,init,optimize,D,save

def yule(t,x,base,extra=False,lod=.02,center=65,upto=None):
    s,lam,cv,_,_,delta,e=pars(x,base,extra)
    a=np.atleast_1d(np.asarray(t,float))[:,None]
    length=a if upto is None else np.minimum(a,upto)
    u=length*GRID
    clock=(a-u)[:,:,None]*s+(hinge(a,center)-hinge(u,center))[:,:,None]*delta
    if e:clock+=e*(epi(a)-epi(u))[:,:,None]
    # At integrated birth intensity G a unit Yule family has geometric size
    # with success parameter exp(-G). Threshold 1+Poisson(cZ) is crossed
    # with probability exp(-c Z exp(-G)). Average over Z ~ Gamma(1/cv²,cv²).
    c=2*lod/(1-2*lod)*99999
    visible=np.exp(-np.log1p(cv*cv*c*np.exp(-clock))/(cv*cv))
    return lam*length*np.einsum('ijk,j->ik',visible,WEIGHT)

def train_yule():
    train=cal.Train()
    old=cal.burden
    cal.burden=yule
    try:
        results=[cal.fit(train,m,seeds=(0,43)) for m in ['M0','M1','M2','M3']]
        best=min(results,key=lambda f:f['bic'])
        results.append(cal.fit(train,'M4',best['model'],seeds=(0,43)))
        (D/'yule_fit.json').write_text(json.dumps(results,indent=2))
    finally:cal.burden=old

def score():
    from transfer import tab,center,rms,ROOT
    observed=tab('seer_all').query('20<=lo<85').both.to_numpy()
    a=np.arange(20,85)+.5
    ages=pd.read_csv(ROOT/'data/diagnosis_ages.csv')
    t=np.repeat(ages.age,ages.n)
    sc=[]
    for f in json.loads((D/'yule_fit.json').read_text()):
        x,b,e=cal.unpack(f)
        mu=yule(a,x,b,e).sum(1).reshape(-1,5).mean(1)
        p20=yule(t,x,b,e,upto=20).sum(1)/yule(t,x,b,e).sum(1)
        sc.append(dict(model=f['model'],base=b,bic=f['bic'],ll=f['train_loglik'],aic=f['aic'],
                  seer=rms(center(mu)-center(observed)),age20=p20.sum(),cv=np.exp(x[8]),
                  deltaD=pars(x,b,e)[5][0],deltaS=pars(x,b,e)[5][2],ok=f['ok']))
    save('yule',sc)

if __name__=='__main__':
    train_yule()
    score()
