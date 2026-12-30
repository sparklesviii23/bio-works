"""Forward robustness of a locked parameter vector. No refitting in any draw."""
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from scipy.special import betaincinv
import os
from .neptune_discovery import BOUNDS
from .empirical_constraints import evaluate
from .experiments import *
from .locked import selected
from .pause import schedule,summarize
from .io import write,budget,read

COUNT=512
SIX=64
SEED=258136

def record(p,mode=False,shape=None):
    ref=run(p=p,hours=0)
    assert not ref[0,S['lost']]
    loss,raw,checks=evaluate(p,False)
    rows={f'C{i+1}':bool(d==0.) for i,d in enumerate(loss)}
    obs=dict(dual_E=raw[2]['E_ratio'],dual_F=raw[2]['function'],KO_E=raw[3]['KO_E_ratio'],
          LTP_fraction=raw[0]['LTP_fraction'],wake_gain=raw[1]['gain_14d'],
          opposing_margin=raw[9]['opposite_min'],loop_direct=raw[9]['direct_abs_area'],
          loop_delayed=raw[9]['delayed_area'],retention=raw[9]['structural_retention'],narrow_pump=raw[6]['narrow_pump'],narrow_flip=raw[6]['narrow_flip'])
    rows['all_12']=bool(np.max(loss)==0.)
    rows['tag_and_recovery']=rows['C2'] and rows['C8']
    rows['late_reachable']='unavailable' not in raw[11]
    rows['available_90d']='unavailable' not in raw[9]
    rows['opposite_function']=bool(rows['available_90d'] and max(raw[9]['function_day'])<-.0001
            and min(raw[9]['direct_day'])>.0001)
    rows['paired_receptor']=bool(rows['available_90d'] and raw[9]['receptor_pair']<-.0001
            and raw[9]['direct_pair']>.0001)
    # Fixed experimental clock is different from triggering on progress.
    alt=pair_check(p,[(7,4),(4,7)],step=.05,late_at=156.5)
    rows['clock_reversal']=bool(alt[0]['end'][0] and not alt[1]['end'][0])
    rows['clock_both_saved']=bool(alt[0]['end'][0] and alt[1]['end'][0])
    rows['clock_both_failed']=bool(not alt[0]['end'][0] and not alt[1]['end'][0])
    rows['clock_inverse']=bool(not alt[0]['end'][0] and alt[1]['end'][0])
    pair=np.stack([contact(radius=r,length=.85) for r in [.019,.075]])
    final=run(pair,controls(7.),p,1080.,.10)
    rows['radius_only']=bool(final[0,S['lost']] and not final[1,S['lost']])
    # At the instant of a switch to an empty extracellular bath, all
    # molecular variables are preserved. Find the first change in outcome
    # by bisection on the frozen high-load trajectory, verified exhaustively
    # in the selected main run only.
    T=raw[10]['loss_h']
    rows['passive_deadline_before_loss']=False
    m=contact()[None,:]
    if T<=504.:
        high=run(m,controls(50.),p,504.,.1,ref)
        death=high[0,S['death']]
        if death>0:
            lo,hi=0,int(death/.1)+1
            while hi-lo>1:
                k=(hi+lo)//2
                y=run(m,controls(50.),p,k*.1,.1,ref)
                v=run(m,controls(),p,336.,.1,y)
                if v[0,S['lost']]:hi=k
                else:lo=k
            obs.update(removal_h=float(death),passive_switch_h=lo*.1,gap_h=float(death-lo*.1))
            rows['passive_deadline_before_loss']=bool(death-lo*.1>.2)
    if mode:
        probe=identity(p)
        tagged=probe['tag']['outer']>=.10 and probe['tag']['comp']>=.25
        rows['all_six']=bool(probe['passes_five_percent'])
        rows['tag_and_six']=bool(tagged and probe['passes_five_percent'])
        obs.update(probe_max=probe['worst_fraction'])
    # Re-test the favorable ordering even when the electrical measure
    # disagrees with the scheduling proxy. No outcome is imputed to a loss.
    rows['strict_reversal_14']=False
    rows['strict_reversal_28']=False
    if rows['C12']:
        from .strict_orders import measure
        y=stage_states(p)[1]['late']
        reference=measure(ref,p,m)
        for action in ('immune','brakePV'):
            advance(y,m,controls(50.,action),p,24.)
        for day in (14,28):
            advance(y,m,controls(),p,336.)
            if y[0,S['lost']]:continue
            checks=measure(y,p,m)
            gap=max(abs(v/reference[k]-1.) for k,v in checks.items())
            obs['reversal_probe_'+str(day)]=gap
            rows['strict_reversal_'+str(day)]=bool(gap<.05 and outcome(y,ref)[0])
    # Additional geometry and input jitter at the same parameter draws.
    if shape is not None:
        m=contact(radius=.05*shape[0],length=.5*shape[1],align=.035*shape[2],volume=.1*shape[3])[None]
        b=run(m,p=p,hours=0)
        if b[0,S['viability']]>0:
            y=run(m,controls(50.),p,72.,.05,b)
            rows['geometry_dual']=bool(y[0,S['viability']]/b[0,S['viability']]<=.25 and
                    y[0,S['eRate']]/b[0,S['eRate']]>=1.5 and not y[0,S['lost']])
            q=summarize(schedule(p,5.,m,dt=.08,agent_half=7.*shape[4],bath_half=2.*shape[5],ratio=19.*shape[6]))
            rows['geometry_signature']=bool(q['alive'] and min(q['readouts']['direct']['daily'])>.0001 and
                    max(q['readouts']['receptors']['daily'])<-.0001)
        else:
            rows['geometry_dual']=False
            rows['geometry_signature']=False
    return rows,obs

def worker(job):return record(*job)

def band(k,n):
    lo=float(betaincinv(k,n-k+1,.025)) if k else 0.
    hi=float(betaincinv(k+1,n-k,.975)) if k<n else 1.
    return dict(pass_count=k,n=n,fraction=k/n,interval=[lo,hi])

def run_sensitivity():
    p=selected()
    rng=np.random.default_rng(SEED)
    values=np.tile(p,(COUNT,1))
    ids=[P[k] for k in BOUNDS]
    factors=rng.uniform(.75,1.25,(COUNT,len(ids)))
    values[:,ids]*=factors
    shapes=rng.uniform(.75,1.25,(COUNT,7))
    points=[]
    for name in BOUNDS:
        for change in (.75,1.25):
            variant=p.copy()
            variant[P[name]]*=change
            points.append((variant,False,None))
    runs=[(v,i<SIX,shape) for i,(v,shape) in enumerate(zip(values,shapes))]
    workers=max(1,int(os.environ.get('SLICE_JOBS','4')))
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        out=[]
        for i,z in enumerate(pool.map(worker,runs+points,chunksize=1)):
            if (i+1)%32==0:print('Forward tests',i+1,'of',len(runs)+len(points),flush=True)
            out.append(z)
    masks,obs=zip(*out[:COUNT])
    tests={k:band(sum(q[k] for q in masks if k in q),sum(k in q for q in masks)) for k in sorted(masks[0])}
    num={}
    for k in sorted(set().union(*(q.keys() for q in obs))):
        vals=np.array([q[k] for q in obs if k in q])
        num[k]=dict(n=len(vals),median=np.median(vals),range_05_95=np.quantile(vals,[.05,.95]))
    one_by_one=[dict(key=k,factor=r,passed=row[0],metrics=row[1]) for row,(k,r) in zip(out[COUNT:],itertools.product(BOUNDS,[.75,1.25]))]
    for k in ['all_12','C3','C4','C10','C12','clock_reversal','all_six','tag_and_six','radius_only']:
        print(k,tests[k])
    result=dict(tier=2,seed=SEED,draws=COUNT,full_probe_draws=SIX,parameters=list(BOUNDS),
         lower_factor=.75,upper_factor=1.25,tests=tests,stats=num,isolated=one_by_one,
         events={k:"".join("1" if q[k] else "0" for q in masks if k in q) for k in tests},
         continuous={k:[q.get(k) for q in obs] for k in num})
    write('sensitivity',result)
    budget()

if __name__=='__main__':run_sensitivity()

