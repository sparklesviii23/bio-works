"""Tier 2. How much external history must a fixed-input rebound retain?

The switch to a concentration clamp is a separate model challenge. Constant
external inputs need not reset occupied sites, receptors or other hidden states.
"""
from __future__ import annotations
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
import math,os
import numpy as np
from .engine import S,P,contact,controls,series
from .locked import selected
from .pause import schedule
from .ordinal_challenge import probe
from .residual_bounds import stress_params
from .io import write,read,budget

DAYS=np.arange(0.,56.001,.25)
ERRORS=[.001,.005,.01,.025,.05]
BUDGETS=[.28,1.,2.]
DEFAULT=.01

def frontier(t,g,epsilon=.01,scale=1.):
    """Late minus early endpoints may each err by epsilon, adversarially.
    For the early sample i the largest possible contrast uses the largest
    later observation. No assumption of monotone *observed* recovery.
    """
    t=np.asarray(t,float);g=np.asarray(g,float)
    if t.ndim!=1 or g.shape!=t.shape or np.any(np.diff(t)<=0) or min(t)<0 or \
          epsilon<0 or scale<=0 or not np.isfinite(t+g).all():raise ValueError('invalid panel')
    best=np.maximum.accumulate(g[::-1])[::-1]
    excess=best-g-2*epsilon
    def witness(i):
        j=i+int(np.argmax(g[i:]))
        return dict(i=int(i),j=j,days=[t[i],t[j]],observed=g[j]-g[i],gap=excess[i],
                    values=[g[i],g[j]])
    bad=np.flatnonzero(excess>1.e-12)
    start=int(bad[-1])+1 if len(bad) else 0
    # The upper envelope gives a valid nonincreasing continuation of the
    # suffix. At earlier times the history still contains the switch.
    q=np.minimum.accumulate(g[start:]+epsilon)
    assert np.min(q-g[start:]+epsilon)>=-1.e-12
    feasible=dict(first_day=t[start],max_error=float(np.max(abs(q-g[start:]))))
    if len(bad)==0:
        return dict(epsilon=epsilon,scale=scale,finite=None,contraction=None,tau_days=0.,
                    scale_insufficient=False,compatible_suffix=feasible)
    # Any autonomous hidden state contracting from an arbitrary starting
    # diameter gives late minus early <= M exp(-t_i/tau) at a constant
    # input if all irreversible contributions are nonincreasing.
    violates=np.any((excess>scale+1.e-12)|((excess>=scale)&(t>0)))
    if violates:
        return dict(epsilon=epsilon,scale=scale,finite=witness(bad[-1]),contraction=None,
             tau_days=None,scale_insufficient=True,compatible_suffix=feasible)
    ids=bad[(excess[bad]<scale)&(t[bad]>0)]
    tau=0.;control=None
    if len(ids):
        vals=t[ids]/np.log(scale/excess[ids])
        j=int(np.argmax(vals))
        tau=float(vals[j]);control=witness(ids[j])
    return dict(epsilon=epsilon,scale=scale,finite=witness(bad[-1]),contraction=control,
                scale_insufficient=False,tau_days=tau,compatible_suffix=feasible)

def experiment(p,level=5.,dt=.025,turn=(7.,2.,19.)):
    m=contact()[None,:]
    prior=schedule(p,level,m,dt,*turn,np.array([-28.,0.,90.]))
    initial=prior['s'][-1]
    bath=level/(1+turn[2])
    s=series(m,controls(bath),p,DAYS*24,initial,dt)
    return prior['base'],s,bath

def analyze_run(p,level=5.,dt=.025,check=False):
    m=contact()[None]
    ref,s,b=experiment(p,level,dt)
    x=s[:,0]
    assert x[:,S['lost']].max()==0.
    gain=x[:,S['viability']]/ref[0,S['viability']]
    direct=x[:,S['direct']]
    tests=[frontier(DAYS,gain,e) for e in ERRORS]
    d=frontier(DAYS,gain,DEFAULT)
    ids=sorted({0,*[k for key in ['finite','contraction'] for k in (d[key]['i'],d[key]['j'])]})
    actual=dict()
    if check:
        for method in ('BDF','Radau'):
            base=probe(ref,m,p,method=method)
            values=np.array([probe(s[i],m,p,method=method)/base for i in ids])
            a,b1=ids.index(d['finite']['i']),ids.index(d['finite']['j'])
            actual[method]=dict(days=DAYS[ids],values=values,change=values[b1]-values[a])
    return dict(level_nM=level,clamp_nM=b,step_h=dt,tests=tests,main=d,
       scales=[frontier(DAYS,gain,DEFAULT,q) for q in BUDGETS],
       direct=frontier(DAYS,direct,DEFAULT),equilibrium_occ=b/(b+p[P['kd']]),
       reduced_slope=np.max(abs(np.diff(np.minimum.accumulate(gain+DEFAULT)))),
       electrical=actual,columns=['days','gain','direct','bound_fraction','glial_capacity'],
       trace=np.column_stack([DAYS,gain,direct,x[:,S['occ']],x[:,S['glia']]]))

def stress_one(job):
    p,turn=job
    base,s,b=experiment(p,5.,.04,turn)
    if np.max(s[:,0,S['lost']])>0:return None
    d=frontier(DAYS,s[:,0,S['viability']]/base[0,S['viability']],DEFAULT)
    return [d['finite']['days'][0] if d['finite'] else -1.,d['tau_days'],
            float(bool(d['scale_insufficient']))]

def main():
    p=selected()
    primary=analyze_run(p,dt=.0125,check=True)
    ref=analyze_run(p,dt=.025)
    change=np.abs(primary['trace']-ref['trace']).max()
    assert ref['main']['finite']['days']==primary['main']['finite']['days']
    variants=[]
    for level in [6.,7.]:
        extra=analyze_run(p,level,dt=.025)
        variants.append({k:extra[k] for k in ['level_nM','clamp_nM','main']})
    p2=p.copy();p2[P['diff']]=max(read('energy_limits')['all_pass'])
    alt=analyze_run(p2,dt=.025,check=True)
    params,turn=stress_params()
    workers=max(1,int(os.environ.get('SLICE_JOBS','6')))
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        out=list(pool.map(stress_one,zip(params,turn),chunksize=2))
    arr=np.array([v[:2] for v in out if v is not None and v[-1]==0.])
    stress=dict(draws=len(out),available=sum(v is not None for v in out),
       scale_rejected=sum(bool(v[-1]) for v in out if v is not None),eligible=len(arr),
       positive=int(np.sum(arr[:,0]>=0)),beyond_day=int(np.sum(arr[:,0]>=1.)),
       beyond_week=int(np.sum(arr[:,0]>=7.)),tau_above_day=int(np.sum(arr[:,1]>1.)),
       min=arr.min(0),max=arr.max(0),quantiles=np.quantile(arr,[.05,.5,.95],axis=0))
    write('history_limit',dict(tier=2,protocol=dict(step_days=DAYS[1],until_day=DAYS[-1],
         errors=ERRORS,default_error=DEFAULT,error_points=100*DEFAULT,scales=BUDGETS,screen_step_h=.04,
         subset='same parameter and turnover draws as residual_bounds, nominal 5 nM'),
         selected=primary,changes=change,other_loads=variants,secondary=alt,secondary_D=p2[P['diff']],stress=stress))
    print('Constant-input bounds',primary['main'],stress)
    budget()

if __name__=='__main__':main()

