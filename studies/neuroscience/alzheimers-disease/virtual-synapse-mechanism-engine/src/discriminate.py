"""Synthetic model discrimination with a held-out perturbation stream.

Choose one scalar reading from a separate 24 h pulse + wash experiment on
the structural screen only. Keep the resulting threshold, time and sign
fixed throughout validation. No observational data or patient labels enter.
"""
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from math import sqrt
import os,itertools
import numpy as np
from .engine import S,P,defaults,run,controls,series,contact
from .memory import decomposition
from .structural_challenge import setup
from .empirical_constraints import evaluate
from .neptune_discovery import BOUNDS
from .io import write,read,budget

SEED=1207183
NCLASS=1024
TIMES=[0,2,6,12,24,48,72,96,168,240,336]
FEATURES=['bound_tau','PSD','synaptic_receptors','gain','outer_PS','tag','bound_minus_PSD']
LABELS=['tau','scaffold','mixed']
EPSILON=.01

def classify(control,tau,structure):
    if control>=0:return 'no_deficit'
    if tau>0 and structure<=0:return 'tau'
    if structure>0 and tau<=0:return 'scaffold'
    return 'mixed'

def probe_rows(p,ref=None):
    m=contact()[None,:]
    if ref is None:ref=run(m,p=p,hours=0.)
    exposed=run(m,controls(50.),p,24.,.025,ref)
    rows=series(m,controls(),p,TIMES,exposed,.05)[:,0]
    if rows[-1,S['lost']]:return None
    scale=lambda k:rows[:,S[k]]/ref[0,S[k]]
    return np.column_stack([scale('tauBound'),scale('psd'),scale('syn'),scale('viability'),
        rows[:,S['outer']],rows[:,S['comp']],scale('tauBound')-scale('psd')])

def training():
    groups={k:[] for k in LABELS};inputs=[];labels=[]
    for row in read('structural_fine')['confirmed']:
        label=classify(row['control'],row['reset_tau'],row['reset_structure'])
        groups[label].append(row['coeff'])
        context,p=setup(row['coeff'])
        with context:x=probe_rows(p)
        assert x is not None
        inputs.append(x)
        labels.append(label)
    return groups,np.asarray(inputs),np.asarray(labels)

def predict(x,labels,sign,threshold):
    u=sign*np.asarray(x)-threshold
    left=u[labels=='tau'];right=u[labels=='scaffold']
    if not len(left) or not len(right):return None
    lo=len(left);hi=len(right)
    left_ok=int(np.sum(left<0.));right_ok=int(np.sum(right>=0.))
    return dict(tau=lo,scaffold=hi,tau_correct=left_ok,scaffold_correct=right_ok,
        balanced=.5*(left_ok/lo+right_ok/hi),
        robust=.5*(np.mean(left < -EPSILON)+np.mean(right>=EPSILON)),
        worst_margin=min(float(-np.max(left)),float(np.min(right))),
        auc=float(np.mean((right[None,:]>left[:,None])+.5*(right[None,:]==left[:,None]))))

def choose(inputs,labels):
    candidates=[]
    for j,k in itertools.product(range(len(TIMES)),range(len(FEATURES))):
        x=inputs[:,j,k]
        options=[]
        for sign in (-1,1):
            values=np.unique(sign*x[labels!='mixed'])
            cuts=.5*(values[1:]+values[:-1])
            # Candidate thresholds are pairs of consecutive training readings.
            l=np.sort(sign*x[labels=='tau']);r=np.sort(sign*x[labels=='scaffold'])
            rate=lambda a:np.searchsorted(l,a,side='left')/len(l)
            right=lambda a:1.-np.searchsorted(r,a,side='left')/len(r)
            bal=.5*(rate(cuts)+right(cuts))
            worst=.5*(rate(cuts-EPSILON)+right(cuts+EPSILON))
            margin=np.minimum(cuts-max(l),min(r)-cuts)
            best=np.lexsort((np.arange(len(cuts)),-margin,-worst,-bal))[0]
            options.append(dict(time_index=j,feature_index=k,hours=TIMES[j],name=FEATURES[k],
                    sign=sign,threshold=float(cuts[best]),**predict(x,labels,sign,cuts[best])))
        rank=lambda q:(q['balanced'],q['robust'],q['worst_margin'],q['auc'])
        candidates.append(max(options,key=rank))
    return max(candidates,key=rank),candidates

def synthetic_draws(groups):
    g=np.random.default_rng(SEED)
    for k in LABELS:
        for i in range(NCLASS):
            center=groups[k][g.integers(len(groups[k]))]
            coeff=list(center)
            factors=g.uniform(.75,1.25,3+len(BOUNDS))
            coeff[:3]=np.multiply(coeff[:3],factors[:3]).tolist()
            yield k,i,coeff,factors[3:]

def verify_one(item):
    group,j,coeff,factors=item
    context,p=setup(coeff)
    for name,value in zip(BOUNDS,factors):p[P[name]]*=value
    base=dict(center=group,index=j)
    with context:
        ref=run(p=p,hours=0.)
        if ref[0,S['lost']] or ref[0,S['viability']]<.80:return {**base,'status':'initial'}
        end=run(p=p,hours=2160.,dt=.10,initial=ref)
        if abs(end[0,S['viability']]-ref[0,S['viability']])>.002:return {**base,'status':'drift'}
        residuals,raw,_=evaluate(p)
        if max(residuals)>0:return {**base,'status':'benchmarks'}
        a=decomposition(p,.05)
        if a is None:return {**base,'status':'incomplete'}
        y=classify(a['control'][0,2],a['one_reset']['tau'][0,2],a['one_reset']['structure'][0,2])
        signals=probe_rows(p,ref)
        if signals is None:return {**base,'status':'removed'}
        return {**base,'status':y,'signals':signals,
                'deltas':[a['control'][0,2],a['one_reset']['tau'][0,2],a['one_reset']['structure'][0,2]]}

def main():
    groups,inputs,labels=training()
    top,all_candidates=choose(inputs,labels)
    print('Locked one-point test',top,flush=True)
    by_feature={k:max((q for q in all_candidates if q['name']==k),
          key=lambda q:(q['balanced'],q['robust'],q['worst_margin'],q['auc'])) for k in FEATURES}
    write('discriminator_plan',dict(tier=2,seed=SEED,training_counts={k:len(g) for k,g in groups.items()},
          per_group=NCLASS,epsilon=EPSILON,times_h=TIMES,features=FEATURES,winner=top,by_feature=by_feature,
          candidates=all_candidates,classes=labels.tolist(),signals=inputs))
    workers=max(1,int(os.environ.get('SLICE_JOBS','6')))
    results=[]
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        for i,z in enumerate(pool.map(verify_one,synthetic_draws(groups),chunksize=2)):
            results.append(z)
            if (i+1)%256==0:print('Model discrimination',i+1,'of',NCLASS*len(groups),flush=True)
    statuses={k:sum(u['status']==k for u in results) for k in sorted({r['status'] for r in results})}
    eligible=[r for r in results if 'signals' in r]
    y=np.array([r['status'] for r in eligible])
    x=np.array([r['signals'] for r in eligible])
    def test(q):
        return predict(x[:,q['time_index'],q['feature_index']],y,q['sign'],q['threshold'])
    counts={k:test(v) for k,v in by_feature.items()}
    for j,r in enumerate(eligible):
        r['signals']=x[j].tolist()
    report=dict(tier=2,seed=SEED,total=len(results),statuses=statuses,retained=len(eligible),
        axes=list(BOUNDS)+['threshold','lag','slope'],winner=test(top),by_feature=counts,accepted=eligible)
    print('Held out',statuses,report['winner'])
    write('discriminator',report)
    budget()

if __name__=='__main__':main()
