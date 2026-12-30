"""Falsification under independent parameter axes and protocol shifts."""
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from scipy.stats import qmc
import os
import numpy as np
from .engine import S,P,run,contact,controls,series
from .neptune_discovery import BOUNDS
from .structural_challenge import setup
from .memory import decomposition
from .separate import SPLIT
from .discriminate import classify,synthetic_draws,LABELS,verify_one,predict
from .io import write,read,budget
COUNT=6144
SEED=616251
DOMAIN={'theta':[.70,1.05],'slowing':[.50,6.],'slope':[.55,3.20],'tau_h':[12.,90.]}
TIMES=[12.,18.,24.,30.,36.]
LEVELS=[25.,37.5,50.,62.5,75.,100.]

def cloud():
    gen=qmc.LatinHypercube(d=len(BOUNDS)+3,seed=SEED)
    for i,arr in enumerate(gen.random(COUNT)):
        a,b,c,t=[lo+x*(hi-lo) for (lo,hi),x in zip(DOMAIN.values(),arr)]
        q=[a,b,c,t,95.]
        factors=iter(.75+.5*arr[4:])
        yield 'uniform',i,q,[next(factors) if k!='tauHours' else 1. for k in BOUNDS]

def independent(item):
    result=verify_one(item)
    if 'signals' in result:
        result['value']=float(result.pop('signals')[0,0])
        result['clock']=item[2][3]
    return result

def original_jobs():
    groups={k:[] for k in LABELS}
    for r in read('structural_fine')['confirmed']:
        groups[classify(r['control'],r['reset_tau'],r['reset_structure'])].append(r['coeff'])
    return {(k,i):(k,i,q,f) for k,i,q,f in synthetic_draws(groups)}

def perturb(job):
    _,_,q,f=job
    context,p=setup(q)
    for k,mult in zip(BOUNDS,f):p[P[k]]*=mult
    with context:
        m=contact()[None,:]
        ref=run(m,p=p,hours=0.)
        x=np.stack([series(m,controls(level),p,TIMES,ref,.025)[:,0,S['tauBound']]/ref[0,S['tauBound']]
                           for level in LEVELS])
        g=decomposition(p,groups=SPLIT)
        y=classify(g['control'][0,2],g['one_reset']['tau'][0,2],g['one_reset']['scaffold'][0,2])
    return x,y,p[P['tauHours']]

def test(values,classes):
    return predict(values,np.asarray(classes),-1.,read('discriminator_plan')['winner']['threshold'])

def main():
    records=read('discriminator')['accepted']
    locked=read('discriminator_plan')['winner']
    assert locked['name']=='bound_tau' and locked['hours']==0 and locked['sign']==-1
    jobs=original_jobs()
    workers=int(os.environ.get('SLICE_JOBS','6'))
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        measures=list(pool.map(perturb,[jobs[q['center'],q['index']] for q in records]))
        vals=np.stack([m[0] for m in measures]);split=[m[1] for m in measures]
        labels=np.array([r['status'] for r in records])
        clock=np.array([m[2] for m in measures])
        original=np.asarray([r['signals'][0][0] for r in records])
        assert np.max(abs(vals[:,2,2]-original))<1e-10
        changed=[[test(vals[:,i,j],labels) for j in range(len(TIMES))] for i in range(len(LEVELS))]
        print('Perturbation timing checked',test(original,split),flush=True)
        status={};valid=[]
        for i,r in enumerate(pool.map(independent,cloud(),chunksize=2)):
            status[r['status']]=status.get(r['status'],0)+1
            if 'value' in r:valid.append(r)
            if (i+1)%512==0:print('Unlinked draws',i+1,'of',COUNT,flush=True)
    broad=test([r['value'] for r in valid],[r['status'] for r in valid])
    print('Independent parameter axes',status,broad)
    split_counts={k:split.count(k) for k in sorted(set(split))}
    w=dict(tier=2,seed=SEED,count=COUNT,domain=DOMAIN,accepted=valid,statuses=status,
       broad=broad,split_labels=split,split_score=test(original,split),split_counts=split_counts,
       altered=changed,levels=LEVELS,hours=TIMES,threshold=-locked['threshold'],
       clock_control=predict(clock,labels,-1,-30.),
       clock_ranges={k:[min(clock[labels==k]),max(clock[labels==k])] for k in LABELS},
       broad_control=predict([r['clock'] for r in valid],np.array([r['status'] for r in valid]),-1,-30.))
    write('challenge_rule',w)
    budget()

if __name__=='__main__':main()
