"""One prospective group-size check for the dual-population calendar rule.

Each replicate passes only when all correct class probabilities are bounded
above 95% for both simulated populations and every speed. A whole replicate
is the unit for the exact binomial lower limit across groups.
"""
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from scipy.special import betaincinv
import numpy as np
import os
from .combined_clock import MIX,summarize,certified_bounds,score,d
from .config import read_json,write_csv,rng
SIZE=40000
GROUPS=64
DRAWS=2048
FIRST=158000

def get_rule():
    q=read_json('combined_clock_rule')
    return d.Bank(*[np.array(q[k]) for k in ('coef','offset','group')])

def replicate(i):
    seed=FIRST+40*i
    rule=get_rule()
    results=[]
    for key in MIX:
        groups=[summarize(seed+20*j,key) for j in range(2)]
        mu=.5*(groups[0][0]+groups[1][0])
        v=.25*(groups[0][1]+groups[1][1])
        direct=score(rule,mu+.5*(groups[0][2]+groups[1][2]))
        noise=rng(seed,15880).normal(size=(DRAWS,d.K))@np.linalg.cholesky(v).T
        pred=score(rule,mu[:,None,:]+noise[None,:,:])
        lb=certified_bounds(rule,mu,v)
        results.append((lb,direct,pred,mu,v,max(g[-1] for g in groups)))
    return results

def run():
    from .config import OUT,write_arrays
    workers=min(3,max(1,int(os.environ.get('SEPARATOR_JOBS','3'))))
    out=[]
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        for i,item in enumerate(pool.map(replicate,range(GROUPS))):
            out.append(item)
            if (i+1)%4==0:print('Common calendar confirmation',i+1,'of',GROUPS,flush=True)
    lo,raw,sim,mu,v,errs=[np.asarray(z) for z in zip(*(q for x in out for q in x))]
    lo=lo.reshape(GROUPS,len(MIX),d.K+1)
    raw=raw.reshape(GROUPS,len(MIX),d.K+1,3)
    sim=sim.reshape(GROUPS,len(MIX),d.K+1,DRAWS,3)
    mu=mu.reshape(GROUPS,len(MIX),d.K+1,d.K)
    v=v.reshape(GROUPS,len(MIX),d.K,d.K)
    errs=errs.reshape(GROUPS,len(MIX))
    # Cohort moments permit independent rechecking without retaining
    # millions of long individual series.
    write_arrays(OUT/'clock_moments.npz',mean=mu,cov=v,lower=lo,scenario=np.array(MIX),
                 cohort_size=np.array(SIZE),raw_scores=raw)
    passed=(lo.min(axis=(1,2))>.95)
    n=int(passed.sum())
    lower=betaincinv(n,GROUPS-n+1,.05) if n else 0.
    rows=[];stats=[]
    for j,key in enumerate(MIX):
        for i,h in enumerate(d.HS):
            idx=[i,d.K,d.K-1]
            new=sim[:,j][:,idx].transpose(1,0,2,3).reshape(3,-1,3)
            direct=d.accuracy(raw[:,j][:,idx].transpose(1,0,2))
            lb=lo[:,j,idx]
            stats.append(dict(scenario=key,N=SIZE,h_days=h,groups=GROUPS,noise_draws=DRAWS,
                 **d.accuracy(new),min_conditional_bound=lb.min(),all_scenarios_pass=n,
                 group_fraction_lower=lower,raw_ac=direct['ac_accuracy'],raw_three=direct['three_accuracy']))
            for z in range(GROUPS):
                rows.append(dict(scenario=key,N=SIZE,h_days=h,block=z+1,lower_A=lb[z,0],lower_B=lb[z,1],
                     lower_C=lb[z,2],pass_all_conditions=int(passed[z]),max_shared_residual=errs[z,j]))
        print('Worst probability bound',key,lo[:,j].min(),flush=True)
    write_csv('clock_confirm',stats)
    write_csv('clock_bounds',rows)
    print('All-condition successes',n,'out of',GROUPS,'lower limit',lower,flush=True)

if __name__=='__main__':run()
