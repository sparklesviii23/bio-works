"""Tier 2. A return through the same occupied fraction.

The late input crosses the early occupancy. A lower bound applies to each
admissible substep of the late pulse. It does not certify the warm-up.
"""
from __future__ import annotations
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
import math,os
import numpy as np
from .engine import S,P,L,links,contact,controls
from .locked import selected
from .pause import schedule,physical_block
from .ordinal_challenge import LEVEL,LATE_D,metrics,sample,probe,electrical
from .neptune_discovery import BOUNDS
from .io import write,budget

MINUTES=10.
WIDTH=.05
N=512
SEED=390129
ERROR=.01
PULSE_STEP=.00025
OFF=24.

def through(initial,earlier,steady,rate):
    if initial<earlier<steady:
        return math.log((steady-initial)/(steady-earlier))/rate
    return None

def segments(p,m,turn,slow_step=.025,switch_step=.0005,minutes=MINUTES):
    data=schedule(p,LEVEL,m,slow_step,*turn,np.array([-28.,0.,90.]))
    s=data['s'][-1].copy()
    b=data['bath'][-1].copy()
    u=controls()
    physical_block(s,m,u,p,b,LEVEL,True,minutes/60.,switch_step,*turn)
    first=s.copy()
    physical_block(s,m,u,p,b,LEVEL,True,24*LATE_D-minutes/60.,slow_step,*turn)
    return data['base'],first,s

def certificate(p,ref,early,late,finish,width=WIDTH,clock=OFF):
    """Assume the inputs are the stated checkpoint values.
    No extra operators, no clearance action inside the final clamped step.
    """
    assert p[P['shear']]==0
    assert ref[0,S['syn']]>0 and ref[0,S['viability']]>0
    first,start,last=[metrics(r,ref) for r in [early,late,finish]]
    assert min(first[4],start[4],last[4])==1
    kd=p[P['kd']]
    theta=LEVEL/(LEVEL+kd)
    rate=clock*(1+LEVEL/kd)
    t=through(start[0],first[0],theta,rate)
    # Synaptic loss is at most 2.75/h, capture is nonnegative. Alignment
    # cancels, cycle reference factors cancel except for the glial probe.
    # Bound probe relative to the reference glial factor exactly.
    table=links()[:,L['probe']]
    ref_glia=ref[0,S['glia']]
    factor=min(table)/np.interp(ref_glia,np.linspace(.1,1.,7),table)
    # Reference occupancy is zero under the warm-up.
    assert ref[0,S['direct']]==1.
    limit=max(start[0],theta)
    lower=(1.-.28*limit)*start[3]*np.exp(-2.75*width)*factor
    remaining=1.-late[0,S['progress']]-width/p[P['eatHours']]
    left=first[0]-start[0]
    right=last[0]-first[0]
    gain=lower-first[1]
    measured=min(start[1],last[1])-first[1]
    crossing=t is not None and 0<t<width
    return dict(crossing=crossing,crossing_h=t if crossing else None,
        initial_occ_gap=left,final_occ_gap=right,analytic_occ_end=theta+(start[0]-theta)*np.exp(-rate*width),
        steady_occ=theta,occupancy_rate_h=rate,probe_ratio_floor=factor,lower_gain=lower,
        progress_margin=remaining,gain_margin=gain,endpoint_margin=measured,
        bracket_radius=max(0.,min(left,right)/2.),
        endpoint_radius=max(0.,min(left,right,measured)/2.),
        certified_radius=max(0.,min(left,right,gain)/2.) if remaining>0 else 0.)

def single(p,step=.0125,switch=.00025,dt=PULSE_STEP,extra=True):
    m=contact()[None]
    ref,x,y=segments(p,m,(7.,2.,19.),step,switch)
    end=sample(p,m,y,WIDTH,dt)
    z=certificate(p,ref,x,y,end)
    assert z['crossing'] and z['progress_margin']>0
    t=z['crossing_h']
    match=sample(p,m,y,t,dt)
    one,two,three,four=[metrics(r,ref) for r in [x,y,match,end]]
    obj=dict(diff=p[P['diff']],slow_step_h=step,switch_step_h=switch,pulse_step_h=dt,
        early=one,begin=two,matched=three,end=four,bound=z,crossing_min=t*60.,
        gain_change_pp=(three[1]-one[1])*100.,error_occ=abs(one[0]-three[0]),
        direct_gap=abs(one[2]-three[2]),receptor_pp=(three[3]-one[3])*100.)
    if extra:
        obj['electrical']=electrical([ref,x,y,match],m,p)
        # Plot only short sampled segments, never a stored raw trajectory.
        times=np.unique(np.r_[np.linspace(0,WIDTH,41),t])
        obj['pulse']=[[v*60.,*metrics(sample(p,m,y,v,dt),ref)[:2]] for v in times]
        obj['timing_sensitivity']=[]
        for delta_s in (-30,-15,-5,-1,0,1,5,15,30):
            w=sample(p,m,y,t+delta_s/3600.,dt)
            delta=metrics(w,ref)-one
            obj['timing_sensitivity'].append([delta_s,delta[0],delta[1]])
    return obj

def stress_params(n=N):
    rng=np.random.default_rng(SEED)
    values=np.tile(selected(),(n,1))
    for k,(lo,hi,logscale) in BOUNDS.items():
        j=P[k]
        values[:,j]=np.exp(rng.uniform(np.log(lo),np.log(hi),n)) if logscale else rng.uniform(lo,hi,n)
    turns=rng.uniform(.75,1.25,(n,3))*np.array([7.,2.,19.])
    shapes=rng.uniform(.75,1.25,(n,7))*contact()
    for i in range(n):yield values[i],shapes[i:i+1].copy(),turns[i],i<128

def stress_one(job):
    p,m,turn,check=job
    ref,x,y=segments(p,m,turn,.04,.0005)
    end=sample(p,m,y,WIDTH,.0005)
    ok=not any(t[0,S['lost']] for t in (ref,x,y,end))
    result=dict(available=ok,requested=check)
    if not ok:return result
    v=certificate(p,ref,x,y,end)
    result.update(crossing=bool(v['crossing']),bracket=bool(v['bracket_radius']>ERROR),
         endpoints=bool(v['endpoint_radius']>ERROR),tube=bool(v['certified_radius']>ERROR),
         positive_tube=bool(v['certified_radius']>0),margin=float(v['gain_margin']))
    if not v['crossing']:return result
    match=sample(p,m,y,v['crossing_h'],.0005)
    a=metrics(match,ref)-metrics(x,ref)
    result.update(matched_gain=a[1],matched=bool(a[1]>2*ERROR),occ_error=abs(a[0]))
    if check:
        r,q,t=[probe(z,m,p,tol=3.e-8) for z in [ref,x,match]]
        assert np.min(r)>0
        change=(t-q)/r
        result.update(charge=change[0],epsp=change[1],charge_ok=bool(change[0]>2*ERROR),
                      epsp_ok=bool(change[1]>2*ERROR))
    return result


def main():
    from .ordinal_challenge import reduce_runs
    from .io import read
    p=selected()
    best=single(p)
    refined=single(p,.00625,.000125,.000125,False)
    shifted=p.copy()
    shifted[P['diff']]=read('energy_bridge')['chosen']
    other=single(shifted)
    diff=max(np.max(abs(best[k]-refined[k])) for k in ('early','begin','matched','end'))
    print('Matched occupancy and gain',best['early'],best['matched'],best['bound'],flush=True)
    jobs=list(stress_params())
    workers=max(1,int(os.environ.get('SLICE_JOBS','5')))
    rows=[]
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        for i,r in enumerate(pool.map(stress_one,jobs,chunksize=2)):
            rows.append(r)
            if (i+1)%128==0:print('Return tests',i+1,'of',N,flush=True)
    out=reduce_runs(rows)
    print([(k,v['count'],v['tested']) for k,v in out.items() if 'count' in v])
    write('crossing',dict(tier=2,protocol=dict(early_min=MINUTES,late_days=LATE_D,width_min=60*WIDTH,
          level_nM=LEVEL,seed=SEED,draws=N,error=ERROR,screen_step_h=.04,switch_and_pulse_h=.0005,
          loss_rate_cap_h=2.75,off_rate_h=OFF,sensitivity_columns=['delay_s','occ_gap','gain_gap'],
          state_order=['occupancy','normalized_gain','direct_factor','relative_synaptic_AMPAR','retained']),
          selected=best,refined=refined,mobility_challenge=other,step_effect=diff,stress=out))
    budget()

if __name__=='__main__':main()

