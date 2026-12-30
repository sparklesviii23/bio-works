"""Tier 2 synthetic observability. Can one more measurement help?

Train on the failed one-read stress test. Hold out a new 20-dimensional
design. Keep mixed outcomes in a separate three-way evaluation.
"""
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from collections import Counter
import os
import numpy as np
from scipy.stats import qmc
from .rate_challenge import independent_jobs
from .challenge_rule import DOMAIN
from .discriminate import TIMES, FEATURES, EPSILON, probe_rows, verify_one
from .structural_challenge import setup
from .neptune_discovery import BOUNDS
from .engine import P
from .io import write, read, budget

SEED=3658042
HOLDOUT=12288
FOLLOW=[0,6,24,72,168]
KEEP=[(TIMES.index(t),i) for t in FOLLOW for i in range(6)]
NAMES=[FEATURES[i]+' at +'+str(TIMES[j])+' h' for j,i in KEEP]
CATEGORIES=['scaffold','mixed','tau']
WEIGHT_STEPS=24

def panel(x):
    return [float(x[j,i]) for j,i in KEEP]

def prepare(job):
    _,index,base,multipliers=job
    ctx,p=setup(base)
    for k,f in zip(BOUNDS,multipliers):p[P[k]]*=f
    with ctx:x=panel(probe_rows(p))
    return index,x

def independent_design():
    gen=qmc.LatinHypercube(d=len(BOUNDS)+7,seed=SEED)
    for i,arr in enumerate(gen.random(HOLDOUT)):
        a,b,c,t=[lo+x*(hi-lo) for (lo,hi),x in zip(DOMAIN.values(),arr)]
        q=[a,b,c,t,95.,*(.75+.50*arr[4:8])]
        factors=iter(.75+.50*arr[8:])
        yield 'joint',i,q,[next(factors) if k!='tauHours' else 1. for k in BOUNDS]

def independent_reading(job):
    v=verify_one(job)
    if 'signals' in v:
        v['values']=panel(v.pop('signals'))
        v['clock']=job[2][3]
        del v['center']
    return v

def cuts(x,y,n):
    """Optimal ordered split for fixed scalar scores and class order.
    Training objective is average of the class recalls. Each boundary
    must separate distinct samples. Cumulative sums handle ties.
    """
    order=np.argsort(x,kind='stable')
    z=x[order]
    at=np.where(z[:-1]<z[1:])[0]
    a=np.eye(n)[y[order]]
    b=np.cumsum(a,axis=0)[at]/a.sum(axis=0)
    h=b[:,0]-b[:,1]
    if n==2:ids=[int(np.argmax(h))]
    else:
        running=np.maximum.accumulate(h)
        j=1+int(np.argmax(running[:-1]+b[1:,1]-b[1:,2]))
        ids=[int(np.argmax(h[:j])),j]
    return [.5*(z[at[k]]+z[at[k]+1]) for k in ids]

def assess(score,labels,limits):
    names=CATEGORIES if len(limits)==2 else CATEGORIES[::2]
    targets=np.full(len(labels),-1)
    for i,k in enumerate(names):targets[labels==k]=i
    ok=targets!=-1
    def classify(v):return np.searchsorted(limits,v,side='right')
    guess=classify(score)
    good=(classify(score-EPSILON)==targets)&(classify(score+EPSILON)==targets)
    mat=np.array([np.bincount(guess[targets==i],minlength=len(names)) for i in range(len(names))])
    fractions=mat.diagonal()/mat.sum(axis=1)
    return dict(order=names,accepted=int(ok.sum()),correct=int(mat.trace()),
        confusion=mat,balanced=float(fractions.mean()),worst_class=float(min(fractions)),
        robust=float(np.mean([good[targets==i].mean() for i in range(len(names))])),
        mixed_calls=np.bincount(guess[targets==-1],minlength=len(names)))

def value(x,d):
    return x[:,0]*d['weight_tau']+x[:,d['column']]*d['weight_other']

def learn(features,labels):
    candidates={}
    for n in (2,3):
        names=CATEGORIES if n==3 else CATEGORIES[::2]
        y=np.array([names.index(q) if q in names else -1 for q in labels])
        group=str(n)
        def record(key,row):
            t=row['training']
            rank=(t['balanced'],t['robust'],t['worst_class'])
            if key not in candidates or rank>candidates[key][0]:
                candidates[key]=(rank,row)
        for k in range(1,len(NAMES)):
            for step in range(-WEIGHT_STEPS,WEIGHT_STEPS+1):
                if not step and k!=1:continue
                beta=step/WEIGHT_STEPS
                name='tau' if step==0 else 'single' if abs(beta)==1 else 'pair'
                item=dict(column=k,other=NAMES[k],weight_tau=1.-abs(beta),weight_other=beta)
                score=value(features,item)
                lim=cuts(score[y>=0],y[y>=0],n)
                row=dict(**item,thresholds=lim,training=assess(score,labels,lim))
                record(group+'_'+name,row)
                if name=='tau':record(group+'_single',row)
                if name=='pair' and k<6:record(group+'_same_time',row)
    return {k:x[1] for k,x in candidates.items()}

def main():
    old=read('rate_challenge')['accepted']
    lookup={x['index']:x for x in old}
    labels=[q['status'] for q in old]
    assert set(labels)==set(CATEGORIES)
    with ProcessPoolExecutor(max_workers=int(os.environ.get('SLICE_JOBS','6')),
                             mp_context=get_context('spawn')) as pool:
        parts=pool.map(prepare,(v for v in independent_jobs() if v[1] in lookup),chunksize=12)
        train=dict(parts)
        x=np.array([train[v['index']] for v in old])
        assert max(abs(x[:,0]-[v['value'] for v in old]))<1e-10
        plans=learn(x,np.array(labels))
        columns=sorted({0}|{p['column'] for p in plans.values()})
        print('Plan locked',[(k,v['other'],v['weight_other']) for k,v in plans.items()],flush=True)
        statuses=Counter()
        accepted=[]
        for i,v in enumerate(pool.map(independent_reading,independent_design(),chunksize=4)):
            statuses[v['status']]+=1
            if 'values' in v:accepted.append(v)
            if (i+1)%1024==0:print('New joint design',i+1,'of',HOLDOUT,flush=True)
    y=np.asarray([r['status'] for r in accepted])
    assert set(y)==set(CATEGORIES)
    a=np.asarray([r['values'] for r in accepted])
    for key,v in plans.items():
        v['holdout']=assess(value(a,v),y,v['thresholds'])
        print(key,v['holdout']['balanced'],v['holdout']['robust'],v['holdout']['confusion'])
    fixed=read('challenge_rule')['threshold']
    controls={'locked':assess(a[:,0],y,[fixed]),'clock':assess(np.array([r['clock'] for r in accepted]),y,[30.])}
    for r in accepted:r['values']=[r['values'][k] for k in columns]
    write('two_readings',dict(tier=2,seed=SEED,draws=HOLDOUT,axes=len(BOUNDS)+7,
        status=dict(statuses),accepted=len(accepted),names=NAMES,selected_columns=columns,
        weight_denominator=WEIGHT_STEPS,errors=EPSILON,
        plans=plans,controls=controls,winning_training_features=x[:,columns],
        heldout=accepted,training=len(old),test_labels=CATEGORIES))
    budget()

if __name__=='__main__':main()
