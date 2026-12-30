"""Tier 2. Two readings with an unknown monotone direct curve.

Higher occupancy denotes more acute stress. Numerical perturbations of
cultured-slice equations only. No human exposure model.
"""
from __future__ import annotations
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
import math,os
import numpy as np
from scipy.optimize import brentq
from .engine import S,P,F,contact,run,controls,fast,series
from .experiments import probe_drive,probe_initial
from .locked import selected
from .neptune_discovery import BOUNDS
from .pause import schedule,physical_block
from .io import write,budget

SEED=891604
N=512
LEVEL=5.
EARLY_H=2.
LATE_D=14.
PULSE_H=.1
B_EARLY=.4
B_LATE=4.5
OFF_RATE=12.
BAND=.01
PULSES=np.array([.005,.01,.025,.05,.1,.15,.25,.5,1.,2.,4.,8.,12.,24.])
DAYS=np.array([.25,.5,1.,1.5,2.,3.,5.,7.,10.,14.,21.,28.,56.])

def envelope(off=OFF_RATE,lo=8.,hi=42.,small=B_EARLY,large=B_LATE,width=PULSE_H,early_h=1.):
    """Both unknown initial occupancies and all bounded free inputs are allowed."""
    a=small/lo
    b=large/hi
    prior_upper=(a+math.exp(-off*(1+a)*early_h))/(1.+a)
    later_lower=b/(1.+b)*(-math.expm1(-off*(1+b)*width))
    return dict(early_max=prior_upper,late_min=later_lower,gap=later_lower-prior_upper)

def worst_bath():
    # Bound over clearance >= .75*19 times active baseline, unmodified
    # half-time <= 2.5 h and initial concentration <= nominal.
    mult=1.+19.*.75
    cap=LEVEL/mult
    return cap+(LEVEL-cap)*math.exp(-math.log(2)*mult/2.5)

def physical(p,m,turn,step,details=False):
    q=schedule(p,LEVEL,m,step,*turn,np.array([-28.,0.,90.]))
    s=q['s'][-1].copy()
    bath=q['bath'][-1].copy()
    u=controls()
    def go(t,increment=step):
        physical_block(s,m,u,p,bath,LEVEL,True,t,increment,*turn)
    switch=min(.00025,step/50.)
    go(EARLY_H-1.,switch)
    cap=float(bath[1])
    go(1.,switch)
    early=s.copy()
    late={}
    old=EARLY_H
    for d in (DAYS if details else [LATE_D]):
        go(24*d-old)
        old=24*d
        late[d]=s.copy()
    return q['base'],early,late,cap

def metrics(s,base):
    y=s[0]
    return np.array([y[S['occ']],y[S['viability']]/base[0,S['viability']],
       y[S['direct']],y[S['syn']]/base[0,S['syn']],y[S['locked']]])

def sample(p,m,at,width,step):
    return run(m,controls(LEVEL),p,width,step,initial=at)

def gap(x,y):
    # Late minus early. Both changes must beat twice their respective errors.
    a,b=y[:2]-x[:2]
    return dict(occ_change=a,gain_change=b,minimum_error=max(0.,min(a,b)/2.),
        direct_change=y[2]-x[2],synaptic_change=y[3]-x[3])

def probe(x,m,p,method='BDF',tol=1.e-9,carry=True):
    d=probe_drive(x[0],m[0],p)
    start=probe_initial(x[0],carry)
    t,z=fast.trajectory(d,start,stimulus=0,method=method,tol=tol,sample=.02)
    charge=z[np.argmin(abs(t-3.)),F['qAMPA']]
    epsp=np.max(z[:,F['vd']])-z[0,F['vd']]
    return np.array([charge,epsp])

def electrical(arms,m,p):
    results={}
    for method,carry in [('BDF',True),('Radau',True),('Radau',False)]:
        signal=np.stack([probe(x,m,p,method,carry=carry) for x in arms])
        normalized=signal/signal[0]
        results[method+('_carry' if carry else '_reset')]=dict(values=signal,relative=normalized,
              change=normalized[-1]-normalized[1],points=100.*(normalized[-1]-normalized[1]))
    return results

def selected_run(step=.0125,burst_step=.00025,details=True):
    p=selected()
    m=contact()[None,:]
    ref,first,states,cap=physical(p,m,(7.,2.,19.),step,details)
    before=states[LATE_D]
    after=sample(p,m,before,PULSE_H,burst_step)
    assert not any(t[0,S['lost']] for t in (ref,first,before,after))
    early=metrics(first,ref)
    late=metrics(after,ref)
    ans=dict(step_h=step,switch_step_h=min(.00025,step/50.),burst_step_h=burst_step,early=early,late=late,
             before=metrics(before,ref),max_early_bath=cap,comparison=gap(early,late))
    if details:
        pairs=[]
        for d in DAYS:
            seq=series(m,controls(LEVEL),p,PULSES,states[d],burst_step)
            pairs.append(np.array([metrics(z,ref)[:2]-early[:2] for z in seq]))
        grid=np.stack(pairs)
        minima=np.minimum(grid[:,:,0],grid[:,:,1])*.5
        row=np.flatnonzero(DAYS==LATE_D)[0]
        col=np.flatnonzero(PULSES==PULSE_H)[0]
        assert np.max(abs(grid[row,col]-(late-early)[:2]))<1.e-9
        ans.update(grid=dict(days=DAYS,pulse_h=PULSES,occ_gain_deltas=grid,
           radius=np.maximum(0.,minima),positive=int((minima>BAND).sum()),tested=int(minima.size)),
           electrical=electrical([ref,first,before,after],m,p))
    return ans


def stress_params(n=N):
    # Independent random draw over intersected ranges, and a second wider box.
    # No filtering by successful benchmark scores.
    rng=np.random.default_rng(SEED)
    for wide in (False,True):
        p=selected()
        draws=np.tile(p,(n,1))
        for key,(a,b,logscale) in BOUNDS.items():
            j=P[key]
            if not wide:a,b=max(a,.75*p[j]),min(b,1.25*p[j])
            draws[:,j]=np.exp(rng.uniform(np.log(a),np.log(b),n)) if wide and logscale else rng.uniform(a,b,n)
        turns=rng.uniform(.75,1.25,(n,3))*np.array([7.,2.,19.])
        shapes=rng.uniform(.75,1.25,(n,7))*contact()
        for i in range(n):
            yield draws[i],shapes[i:i+1].copy(),turns[i],i<96

def stress_one(job):
    p,m,turn,electrical_test=job
    base,x,states,cap=physical(p,m,turn,.04)
    start=states[LATE_D]
    result=dict(bath_max=cap,stable=not bool(base[0,S['lost']]),requested_probe=electrical_test)
    if base[0,S['lost']]:return result
    y=sample(p,m,start,PULSE_H,.001)
    result['available']=not bool(x[0,S['lost']] or y[0,S['lost']])
    if not result['available']:return result
    early,late=metrics(x,base),metrics(y,base)
    out=gap(early,late)
    result.update(out,early_occ=early[0],late_occ=late[0])
    result['detected']=bool(out['minimum_error']>BAND)
    # Negative controls are the model's immediate and absorbing factors.
    result['direct_false_call']=bool(out['occ_change']>2*BAND and out['direct_change']>2*BAND)
    result['retention_false_call']=bool(out['occ_change']>2*BAND and late[4]-early[4]>2*BAND)
    if electrical_test:
        z0,z1,z2=[probe(z,m,p,'BDF',tol=3.e-8) for z in [base,x,y]]
        if np.min(z0)<=0:raise ValueError('Undefined electrical baseline')
        for k,r in zip(('charge','epsp'),(z2-z1)/z0):
            result[k]=float(r)
            result[k+'_detect']=bool(r>2*BAND and out['occ_change']>2*BAND)
    return result

def reduce_runs(rows):
    out={}
    for k in sorted(set().union(*(row.keys() for row in rows))):
        vals=[row[k] for row in rows if k in row]
        if isinstance(vals[0],bool):
            out[k]=dict(tested=len(vals),count=sum(vals),mask=''.join(
                   '-' if k not in r else ('1' if r[k] else '0') for r in rows))
        else:
            out[k]=dict(n=len(vals),minimum=min(vals),maximum=max(vals),quantiles=np.quantile(vals,[.05,.5,.95]))
    return out

def main():
    s=selected_run()
    fine=selected_run(.00625,.000125,False)
    diff=max(np.max(abs(s[k]-fine[k])) for k in ['early','late','before'])
    b=envelope()
    b.update(early_ceil_nM=B_EARLY,late_floor_nM=B_LATE,bath_upper_nM=worst_bath(),
        rate_floor_h=OFF_RATE,rate_simulated_h=24.,kd_nM=[8.,42.],early_interval_h=1.,
        minimum_rate_for_order_h=brentq(lambda v:envelope(v)['gap'],0.,100.),
        minimum_rate_for_margin_h=brentq(lambda v:envelope(v)['gap']-2*BAND,0.,100.),
        at_slow_rate=envelope(1.))
    assert b['bath_upper_nM']<B_EARLY and b['gap']>2*BAND
    print('Input bounds',b,flush=True)
    jobs=list(stress_params())
    workers=max(1,int(os.environ.get('SLICE_JOBS','5')))
    rows=[]
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        for i,r in enumerate(pool.map(stress_one,jobs,chunksize=2)):
            rows.append(r)
            if (i+1)%128==0:print('Ordinal tests',i+1,'of',len(jobs),flush=True)
    out={}
    for label,group in [('inside',rows[:N]),('wide',rows[N:])]:
        v=reduce_runs(group)
        assert v['early_occ']['maximum']<=b['early_max'] and v['late_occ']['minimum']>=b['late_min']
        assert v['bath_max']['maximum']<=b['bath_upper_nM']
        out[label]=v
        print(label,[(k,v[k]['count'],v[k]['tested']) for k in ['stable','available','detected','charge_detect','epsp_detect']])
    protocol=dict(seed=SEED,draws_per_box=N,level_nM=LEVEL,early_h=EARLY_H,late_days=LATE_D,
        pulse_h=PULSE_H,pulse_min=60*PULSE_H,noise=BAND,error_points=100*BAND,
        duration_scale=1.25,lower_factor=.75,test_step_h=.04,switch_step_h=.00025,pulse_step_h=.001,
        state_order=['occupancy','normalized_gain','direct_factor','relative_synaptic_AMPAR','retained'],
        electrical_order=['early_AMPA_fC','peak_dendritic_EPSP_mV'],
        electrical_conditions=['healthy','early','before_pulse','after_pulse'])
    write('ordinal_challenge',dict(tier=2,protocol=protocol,selected=s,refined=fine,refinement_error=diff,
                envelope=b,stress=out))
    budget()

if __name__=='__main__':main()

