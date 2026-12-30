"""Tier 2. Challenge the ambiguous pairs with a different input.

Design only on three deliberately selected counterexamples. A new LHS not
used for this optimization measures loss of generality and attrition.
"""
from functools import lru_cache
import math
import numpy as np
from scipy.optimize import brentq
from .matched_readings import configuration,AXES
from .engine import S,M,P,run,controls,contact,series
from .experiments import functional_probe
from .structural_challenge import setup
from .neptune_discovery import BOUNDS
from .two_readings import independent_design
from .io import write,read,budget

LEVELS=[.25,.5,1,1.5,2,2.5,3,3.5,4,5,6,7.5,10,15,20,25,40,50,100]
HOURS=[6,12,24,48,72,96,120,168,240,336,504,720]
FEATURES=['psd','viability','syn','tauBound']
METRICS=('psd','viability')
LABELS=('tau','scaffold')

def ax(q):
    return tuple(q['axes'][k] for k in AXES)

def grid(x,dt=.05):
    ctx,p=configuration(np.asarray(x))
    m=contact()[None,:]
    with ctx:
        b=run(p=p,hours=0)
        blank=series(m,controls(),p,HOURS,b,dt)[:,0]
        z=np.stack([series(m,controls(l),p,HOURS,b,dt)[:,0] for l in LEVELS])
    indices=[S[k] for k in FEATURES]
    return z[:,:,indices]/blank[None,:,indices],z[:,:,S['lost']]==0.

def optimize(cases):
    memo={x:grid(x) for x in dict.fromkeys(ax(c[k]) for c in cases.values() for k in LABELS)}
    data=np.array([[memo[ax(c[k])][0] for k in LABELS] for c in cases.values()])
    alive=np.array([[memo[ax(c[k])][1] for k in LABELS] for c in cases.values()]).all(axis=(0,1))
    winners={}
    for i,name in enumerate(FEATURES):
        a,b=data[:,0,:,:,i],data[:,1,:,:,i]
        left=a.min(axis=0)
        right=b.max(axis=0)
        gap=left-right
        choose=np.where(alive,gap,-np.inf)
        s,t=np.unravel_index(choose.argmax(),choose.shape)
        winners[name]=dict(level=LEVELS[s],h=HOURS[t],min_tau=left[s,t],max_scaffold=right[s,t],
            uniform_gap=gap[s,t],threshold=.5*(left[s,t]+right[s,t]),
            per_pair=a[:,s,t]-b[:,s,t],valid_signed_gaps=np.where(alive,gap,0.))
    return dict(order=list(cases),levels=LEVELS,hours=HOURS,survive=alive,winners=winners,
                candidates=alive.size,eligible=int(alive.sum()))

def ligand_area(level,hours,k):
    """Integral in occupied hours for a constant input from o=0."""
    speed=24.*(1.+level/k)
    return level/(level+k)*(hours+math.expm1(-speed*hours)/speed)

def match_duration(level,k):
    target=ligand_area(50.,24.,k)
    return brentq(lambda h:ligand_area(level,h,k)-target,0.,1.e4)

def state_read(p,x,ref,m,level,t,step,probe=False):
    a=run(m,controls(level),p,t,step,ref)[0]
    b=run(m,controls(),p,t,step,ref)[0]
    assert not a[S['lost']] and not b[S['lost']]
    phase=lambda v:1./(1.+math.exp(-(m[0,M['crowding']]+.29*v[S['actin']]+.18*v[S['kinase']]
                           -x[2]*v[S['stress']]-x[0])/.068))
    d=dict(level=level,h=t,occupied_h=ligand_area(level,t,p[P['kd']]),
        phase=phase(a),stress=a[S['stress']],progress=a[S['progress']],
        **{k:a[S[k]]/b[S[k]] for k in FEATURES})
    if probe:
        raw=functional_probe(a,m[0],p,carry=True)
        normal=functional_probe(b,m[0],p,carry=True)
        d['evoked']={k:raw[k]/normal[k] for k in raw}
    return d

def protocols(w,k):
    r=w['psd'];s=w['viability']
    return {'pulse':(50.,24.),'short':(r['level'],24.),
      'equal_nominal':(r['level'],1200./r['level']),
      'equal_occupancy':(r['level'],match_duration(r['level'],k)),
      'psd':(r['level'],r['h']),'viability':(s['level'],s['h'])}

def retest(x,w):
    ctx,p=configuration(np.asarray(x))
    m=contact()[None]
    with ctx:
        ref=run(p=p,hours=0.)
        assert abs(ref[0,S['occ']])<1e-14
        plans=protocols(w,p[P['kd']])
        return {key:dict(coarse=state_read(p,x,ref,m,l,t,.05),
             refined=state_read(p,x,ref,m,l,t,.0125,probe=(key in METRICS or key=='pulse')))
             for key,(l,t) in plans.items()}

def challenge(job):
    item,label,w=job
    _,index,base,mults=item
    ctx,p=setup(base)
    for k,f in zip(BOUNDS,mults):p[P[k]]*=f
    m=contact()[None,:]
    with ctx:
        b=run(p=p,hours=0.)
        records={}
        for name in METRICS:
            level,t=w[name]['level'],w[name]['h']
            out=run(m,controls(level),p,t,.05,b)[0]
            control=run(m,controls(),p,t,.05,b)[0]
            records[name]=None if out[S['lost']] else out[S[name]]/control[S[name]]
    return dict(index=index,status=label,**records)

def grade(records,key,threshold):
    groups={}
    for label in [*LABELS,'mixed']:
        raw=[r[key] for r in records if r['status']==label]
        vals=np.asarray([a for a in raw if a is not None])
        groups[label]=dict(n=len(raw),live=len(vals),high=int((vals>=threshold).sum()),
            low=int((vals<threshold).sum()),removed=len(raw)-len(vals))
    a,b=groups['tau'],groups['scaffold']
    bal=lambda k:.5*(a['high']/a[k]+b['low']/b[k])
    return dict(groups=groups,conditional=bal('live'),with_losses=bal('n'))

def main():
    from concurrent.futures import ProcessPoolExecutor
    from multiprocessing import get_context
    import os
    cases=read('matched_readings')['cases']
    design=optimize(cases)
    w=design['winners']
    unique={x:retest(x,w) for x in dict.fromkeys(ax(c[k]) for c in cases.values() for k in LABELS)}
    outcomes={}
    for key,c in cases.items():
        branch={n:unique[ax(c[n])] for n in LABELS}
        for name in branch['tau']:
            r,s=[branch[k][name]['refined'] for k in LABELS]
            assert abs(r['occupied_h']-s['occupied_h'])<1.e-10
        outcomes[key]=branch
    gaps={}
    for k in METRICS:
        x=[o['tau'][k]['refined'] for o in outcomes.values()]
        y=[o['scaffold'][k]['refined'] for o in outcomes.values()]
        gaps[k]=dict(refined=min(m[k] for m in x)-max(m[k] for m in y),
            min_voltage=min(m['evoked']['peak_EPSP_mV'] for m in x),
            max_voltage=max(m['evoked']['peak_EPSP_mV'] for m in y),
            min_current=min(m['evoked']['early_AMPA_fC'] for m in x),
            max_current=max(m['evoked']['early_AMPA_fC'] for m in y))
        print(k,w[k]['level'],w[k]['h'],w[k]['uniform_gap'],gaps[k],flush=True)
    tested={z['index']:z['status'] for z in read('two_readings')['heldout']}
    constants={k:{i:w[k][i] for i in ['level','h']} for k in METRICS}
    jobs=[(a,tested[a[1]],constants) for a in independent_design() if a[1] in tested]
    with ProcessPoolExecutor(max_workers=int(os.environ.get('SLICE_JOBS','6')),
                             mp_context=get_context('spawn')) as pool:
        out=list(pool.map(challenge,jobs,chunksize=8))
    scores={k:grade(out,k,w[k]['threshold']) for k in METRICS}
    print('Other kinetic families',scores)
    write('redesign',dict(tier=2,design=design,challenge=outcomes,refined_gap=gaps,
        heldout=out,scores=scores,level_unit='nM',time_unit='h',
        note='Selected across three related adversarial pairs. Same independent evaluation design as the two-reading study.'))
    budget()

if __name__=='__main__':main()
