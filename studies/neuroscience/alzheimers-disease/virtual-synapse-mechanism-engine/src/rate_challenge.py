"""Try to falsify a fixed one-sample decision by untying four tau rates."""
import numpy as np
from scipy.stats import qmc
from multiprocessing import get_context
from concurrent.futures import ProcessPoolExecutor
import os
from .io import write,read,budget
from .challenge_rule import cloud,independent,test,COUNT
from .structural_challenge import setup
from .neptune_discovery import BOUNDS
from .discriminate import predict
from .memory import decomposition
from .empirical_constraints import evaluate,matrix
from .engine import S,P,run,controls
from .separate import SPLIT

N=16
SEED=812693

def independent_jobs():
    survivors={r['index'] for r in read('challenge_rule')['accepted']}
    gen=qmc.LatinHypercube(d=4,seed=SEED)
    values=.75+.50*gen.random(len(survivors)*N)
    i=0
    for group,j,base,multipliers in cloud():
        if j not in survivors:continue
        for k in range(N):
            yield group,j*N+k,[*base,*values[i]],multipliers
            i+=1

def detail(job):
    _,index,base,multipliers=job
    ctx,p=setup(base)
    for k,f in zip(BOUNDS,multipliers):p[P[k]]*=f
    with ctx:
        confirms=matrix(p)
        assert confirms['count']==12
        fine=decomposition(p,.025,groups=SPLIT)
        q=decomposition(p,.05,groups=SPLIT)
        ref=run(p=p,hours=0.)
        x=run(u=controls(50.),p=p,hours=24.,dt=.0125,initial=ref)
        return dict(index=index,coeff=base,multipliers=multipliers,checks=confirms,
             value=x[0,S['tauBound']]/ref[0,S['tauBound']],split_fine=fine,split=q)

def main():
    jobs=list(independent_jobs())
    threshold=read('challenge_rule')['threshold']
    workers=int(os.environ.get('SLICE_JOBS','6'))
    results=[]
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        for i,r in enumerate(pool.map(independent,jobs,chunksize=2)):
            if (i+1)%512==0:print('Untied rates',i+1,'of',len(jobs),flush=True)
            results.append(r)
    counts={k:sum(r['status']==k for r in results) for k in sorted({v['status'] for v in results})}
    chosen=[r for r in results if 'value' in r]
    status=np.array([r['status'] for r in chosen])
    scores=test([r['value'] for r in chosen],status)
    controls=predict([r['clock'] for r in chosen],status,-1.,-30.)
    errors=[r for r in chosen if r['status'] in ['tau','scaffold'] and
        (r['value']<=threshold)!=(r['status']=='scaffold')]
    print('New kinetic assumptions',counts,scores,controls,'errors',len(errors))
    detail_table={}
    lookup={r[1]:r for r in jobs}
    for k in ['tau','scaffold']:
        items=[r for r in errors if r['status']==k]
        if items:
            error=max(items,key=lambda q:min(abs(q['value']-threshold),*map(abs,q['deltas'])))
            detail_table[k]=detail(lookup[error['index']])
            print(k,error)
    intervals={k:[min(v['value'] for v in chosen if v['status']==k),
                     max(v['value'] for v in chosen if v['status']==k)] for k in ('tau','scaffold')}
    write('rate_challenge',dict(tier=2,seed=SEED,samples=len(jobs),per_parent=N,counts=counts,
       accepted=chosen,score=scores,control=controls,witnesses=detail_table,
       rate_labels=['phosphorylation','dephosphorylation','recruitment','return'],
       error_count=len(errors),intervals=intervals))
    budget()

if __name__=='__main__':main()
