"""One fixed classifier calibrated on two populations and tested on new groups."""
import numpy as np
from . import calendar_balance as c
from . import digital as d
from .config import Scenario,HS,write_csv,write_json,rng
from .stress import ALL

MIX=('reference','joint')
COUNT=6
N0=20000
DRAWS=4096

def summarize(seed,key):
    sc=ALL.get(key,(Scenario(),))[0]
    return c.summary([c.block(seed+i,c.LOCKED,sc) for i in range(20)])

def calibrate():
    items=[summarize(155000,k) for k in MIX]
    means=np.concatenate([q[0][:-1] for q in items]+[items[0][0][-1:]])
    ref=np.mean([q[1] for q in items],0)*N0
    coef=means@np.linalg.pinv(ref,hermitian=True)
    rule=d.Bank(coef,-.5*(coef*means).sum(1),np.array(([0]*5+[2])*2+[1]))
    write_json('combined_clock_rule',dict(coef=rule.coef,offset=rule.offset,group=rule.group))
    return rule

def score(rule,rows):
    s=rule.predict(rows)
    return np.stack([s[...,rule.group==k].max(-1) for k in range(3)],-1)

def run():
    rule=calibrate()
    out=[]
    for key in MIX:
        bank={1:[],2:[]}
        for j in range(COUNT):
            seed=156000+40*j
            blocks=[summarize(seed+20*k,key) for k in range(2)]
            z=rng(seed,15644).normal(size=(DRAWS,d.K))
            for k in [1,2]:
                mu=np.mean([p[0] for p in blocks[:k]],0)
                cov=sum(p[1] for p in blocks[:k])/k**2
                noise=z@np.linalg.cholesky(cov).T
                bank[k].append(score(rule,mu[:,None,:]+noise[None,:,:]))
            print('Dual calibration',key,j+1,'of',COUNT,flush=True)
        for k,raw in bank.items():
            val=np.concatenate(raw,1)
            rows=[]
            for i,h in enumerate(HS):
                obs=d.accuracy(val[[i,d.K,d.K-1]])
                rows.append(dict(scenario=key,N=k*N0,start_days=c.LOCKED,h_days=h,groups=COUNT,
                                 noise_draws=DRAWS,**obs))
            print(key,k*N0,*[round(min(t[j] for t in rows),5) for j in
                  ['ac_accuracy','three_accuracy','worst_recall']],flush=True)
            out+=rows
    write_csv('combined_clock',out)

def certified_bounds(rule,mu,cov):
    """Lower bounds for classification in a realized group. Each rival
    must win against *every* template of the correct class to cause an
    error. Upper-bound that event by its smallest pairwise loss probability.
    """
    from scipy.special import ndtr
    scores=rule.predict(mu)
    delta=rule.coef[:,None,:]-rule.coef[None,:,:]
    sd=np.sqrt(np.maximum(0,(delta@cov*delta).sum(-1)))
    out=[]
    for i,truth in enumerate([0]*len(HS)+[2,1]):
        correct=np.flatnonzero(rule.group==truth)
        loss=[]
        for j in np.flatnonzero(rule.group!=truth):
            adv=scores[i,correct]-scores[i,j]
            scales=sd[correct,j]
            assert min(scales)>0.
            loss.append(float(np.min(ndtr(-adv/scales))))
        out.append(max(0.,1.-sum(loss)))
    return np.array(out)

if __name__=='__main__':run()
