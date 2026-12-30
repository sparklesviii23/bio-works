"""Tier 2. Matched restart control and sharp residual-activity sensitivity tests.

Every branch starts from the same paused contact. A direct factor D and
total response Y are dimensionless. Q=Y/D is unconstrained in magnitude.
A persistent loss alone may keep Q constant or decrease it. The tests
below let the unmeasured D vary independently at every time point.
"""
from __future__ import annotations
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
import os, math
import numpy as np
from .engine import S,P,contact,controls
from .pause import schedule,chart_grid,physical_block
from .neptune_discovery import BOUNDS
from .locked import selected
from .io import write,read,budget

DAYS=np.array([0.,1.5,2.5,3.5,4.5,5.5,14.,28.,56.])
EARLY=np.array([17.5,25.5])
COLUMNS=['direct','receptors','gain','occupancy','activity','bath_nM','retained']
FLOOR=.72
LOADS=[5.,6.,7.]
NOISE=.01
N=512
SEED=116208

def feasibility(lower,upper,constant=False):
    """Return a feasible Q curve or a conflicting ordered pair of indices."""
    L,U=map(lambda v:np.asarray(v,float),(lower,upper))
    if L.ndim!=1 or U.shape!=L.shape or not len(L) or np.any(~np.isfinite(L+U)):
        raise ValueError('Input intervals')
    q=np.repeat(U.min(),len(L)) if constant else np.minimum.accumulate(U)
    bad=np.flatnonzero(q<L-1.e-12)
    if len(bad):
        j=int(bad[0])
        return None,(int(np.argmin(U if constant else U[:j+1])),j)
    return q,None

def radius(y,d=None,floor=FLOOR,constant=False):
    """Sharp L-infinity radius for nonnegative gains.

    With direct readout, equal independent absolute errors on d and y and
    no further cap on the true direct factor. Without d, allow any direct
    factor in [floor,1] and absolute errors only on y. The best ordered
    pair gives the full-panel bound, including ties.
    """
    y=np.asarray(y,float)
    if y.ndim!=1 or not len(y) or np.min(y)<0 or not 0<floor<=1:raise ValueError('gain or floor')
    a,b=y[:,None],y[None,:]
    if d is None:err=(floor*b-a)/(1+floor)
    else:
        d=np.asarray(d,float)
        if d.shape!=y.shape or np.min(d)<=0:raise ValueError('direct readings')
        c,f=d[:,None],d[None,:]
        err=(b*c-a*f)/(a+b+c+f)
    # Negatives are feasible. Mask invalid time orders even when the radius is zero.
    if not constant:err[np.tril_indices(len(y),-1)]=-np.inf
    i,j=np.unravel_index(err.argmax(),err.shape)
    e=max(float(err[i,j]),0.)
    if d is not None and e>=d.min():raise ValueError('direct interval may contain zero')
    return e,int(i),int(j)

def intervals(y,d=None,epsilon=0.,floor=FLOOR):
    assert epsilon>=0.
    y=np.asarray(y,float)
    if d is None:return np.maximum(0.,y-epsilon),(y+epsilon)/floor
    d=np.asarray(d,float)
    if d.min()<=epsilon:raise ValueError('direct interval may contain zero')
    return np.maximum(0.,y-epsilon)/(d+epsilon),(y+epsilon)/(d-epsilon)

def critical_floor(y,epsilon=0.):
    y=np.asarray(y,float)
    # Minimum over all i<=j. A zero later observation cannot force recovery.
    positive=y>epsilon
    if not positive.any():return 1.
    return float(min(1.,np.min((np.minimum.accumulate(y)[positive]+epsilon)/(y[positive]-epsilon))))

def panel(y,d,days):
    rows={}
    for title,direct,constant in [('constant',None,True),('declining',None,False),
                                  ('paired_constant',d,True),('paired_declining',d,False)]:
        e,i,j=radius(y,direct,constant=constant)
        q,err=feasibility(*intervals(y,direct,e),constant)
        assert err is None
        rows[title]=dict(radius=e,points=100*e,pair=[i,j],days=[days[i],days[j]],witness=q)
    rows.update(floor_zero_error=critical_floor(y),floor_with_error=critical_floor(y,NOISE))
    return rows

def signals(state,bath,ref):
    # No individual post-loss inference from archived chemical coordinates.
    s=state[:,0,:]
    return np.column_stack([s[:,S['direct']],s[:,S['syn']]/ref[0,S['syn']],
        s[:,S['viability']]/ref[0,S['viability']],s[:,S['occ']],bath[:,0],bath[:,1],s[:,S['locked']]])

def experiment(p,level=5.,dt=.025,full=True,turnover=(7.,2.,19.)):
    m=contact()[None,:]
    grid=chart_grid() if full else np.unique(np.r_[-28.,0.,EARLY,90.+DAYS])
    agent,pool,mult=turnover
    orig=schedule(p,level,m,dt,agent,pool,mult,grid)
    loc=np.searchsorted(grid,90.+DAYS)
    assert np.array_equal(grid[loc],90.+DAYS)
    a=signals(orig['s'],orig['bath'],orig['base'])
    early=a[np.searchsorted(grid,EARLY)]
    start=loc[0]
    s=orig['s'][start].copy()
    bath=orig['bath'][start].copy()
    u=controls()
    paused=[s.copy()]
    concentrations=[bath.copy()]
    for k in range(start+1,len(grid)):
        physical_block(s,m,u,p,bath,level,False,24.*(grid[k]-grid[k-1]),dt,agent,pool,mult)
        paused.append(s.copy())
        concentrations.append(bath.copy())
    continued=signals(np.stack(paused),np.stack(concentrations),orig['base'])
    r=a[loc]
    c=continued[loc-start]
    assert np.array_equal(r[0],c[0])
    mass=np.array(concentrations)
    balance=mass[:,1]-level/(1+mult)-mass[:,2]+mass[:,3]
    return early,r,c,max(abs(balance).max(),orig['mass_error'])

def summarize_run(level,dt):
    pre,r,c,bal=experiment(selected(),level,dt)
    assert r[:,-1].min()==1 and c[0,-1]==1
    diff=r[:,:3]-pre[:,:3].mean(axis=0)
    v=r[:,:3]-r[0,:3]
    causal=r[:,:3]-c[:,:3]
    metrics={}
    for idx,title in enumerate(COLUMNS[:3]):
        metrics[title]=dict(early_pp=diff[:,idx]*100,pre_restart_pp=v[:,idx]*100,
            continued_pp=[float(x*100) if retained or idx==2 else None
                          for x,retained in zip(causal[:,idx],c[:,-1])])
    tags={
        'all':np.arange(len(r)),
        'early':np.arange(6),
        'missing_trough':np.arange(1,len(r)),
        'two_points':np.array([0,len(r)-1])}
    windows={k:panel(r[idx,2],r[idx,0],DAYS[idx]) for k,idx in tags.items()}
    for i in np.flatnonzero(c[:,-1]==0):
        c[i,0:2]=np.nan
        c[i,3]=np.nan
    continued=[[float(x) if np.isfinite(x) else None for x in row] for row in c]
    return dict(level_nM=level,step_h=dt,early=pre,restart=r,continued=continued,contrast=metrics,
                windows=windows,mass_error_nM=bal)


def stress_params():
    # Held-out draws uniform on the intersection of search and +/- 25% boxes.
    # This is not a posterior or an animal distribution.
    p=selected()
    rng=np.random.default_rng(SEED)
    values=np.tile(p,(N,1))
    for k,(lo,hi,_) in BOUNDS.items():
        j=P[k]
        values[:,j]=rng.uniform(max(.75*p[j],lo),min(1.25*p[j],hi),N)
    kinetics=rng.uniform(.75,1.25,(N,3))*np.array([7.,2.,19.])
    return values,kinetics

def stress_one(job):
    p,kinetics,step=job
    out=[]
    for level in LOADS:
        pre,r,c,bal=experiment(p,level,step,False,kinetics)
        ok=bool(r[:,-1].min())
        d=dict(available=ok,both_alive_early=bool(ok and c[:6,-1].min()),
            prevented=bool(ok and not c[-1,-1]),early_death=not bool(r[0,-1]),
            eligible_causal=bool(r[0,-1]),mass_error=bal)
        # Gain of an absent contact is zero on either branch.
        if d['eligible_causal']:
            d['gain_positive']=bool(np.all(r[1:6,2]>c[1:6,2]+1.e-4))
            d['gain_negative']=bool(np.any(r[1:6,2]<c[1:6,2]-1.e-4))
        if ok:
            y,direct=r[:,2],r[:,0]
            d.update(radius=radius(y)[0],paired=radius(y,direct)[0],
                     without_trough=radius(y[1:])[0],early=radius(y[:6])[0],
                     early_paired=radius(y[:6],direct[:6])[0],
                     direct_only=radius(direct)[0],floor=critical_floor(y,NOISE),
                     early_receptor_opposed=bool(np.all(r[1:6,0]>pre[:,0].mean()+1.e-4)
                                and np.all(r[1:6,1]<pre[:,1].mean()-1.e-4)))
        if d['both_alive_early']:
            d['receptors_positive']=bool(np.all(r[1:6,1]>c[1:6,1]+1.e-4))
        out.append(d)
    return out

def stress_aggregate(rows):
    out={}
    for level,panelrows in zip(LOADS,zip(*rows)):
        masks={}
        measures={}
        for k in sorted(set().union(*(row.keys() for row in panelrows))):
            data=[row[k] for row in panelrows if k in row]
            if isinstance(data[0],bool):
                masks[k]=dict(count=sum(data),tested=len(data),
                    mask=''.join('-' if k not in row else ('1' if row[k] else '0') for row in panelrows))
            else:
                measures[k]=dict(n=len(data),above_error=int(np.sum(np.array(data)>NOISE+1.e-12)),
                    minimum=min(data),maximum=max(data),quantiles=np.quantile(data,[.05,.50,.95]),
                    mask=''.join('-' if k not in r else ('1' if r[k]>NOISE+1.e-12 else '0') for r in panelrows))
        out[str(int(level))]=dict(events=masks,measures=measures)
    return out

def range_check():
    data=read('sensitivity')
    assert data['parameters']==list(BOUNDS)
    n=data['draws']
    p=selected()
    rng=np.random.default_rng(data['seed'])
    factors=rng.uniform(data['lower_factor'],data['upper_factor'],(n,len(BOUNDS)))
    valid=np.ones(n,bool)
    violations={}
    for j,(k,(low,high,_)) in enumerate(BOUNDS.items()):
        v=p[P[k]]*factors[:,j]
        flag=(v<low)|(v>high)
        violations[k]=int(flag.sum())
        valid&=~flag
    def subset(which):
        return dict(n=int(which.sum()),passed={k:int(np.sum(which&np.array(list(bits),int).astype(bool)))
              for k,bits in data['events'].items() if len(bits)==n})
    return dict(in_domain=subset(valid),outside=subset(~valid),outside_by_key=violations,kd_ceiling=BOUNDS['kd'][1],
                constant_checks=['C6'])

def main():
    runs={};checks={}
    for level in LOADS:
        k=str(int(level))
        tests=[summarize_run(level,dt) for dt in [.05,.025,.0125]]
        final=tests[-1]
        runs[k]=final
        a=lambda d:np.r_[np.array(d['early']).flatten(),np.array(d['restart']).flatten(),
                [v for row in d['continued'] for v in row if v is not None]]
        checks[k]=[dict(step_h=d['step_h'],max_readout_change=float(np.max(abs(a(d)-a(final)))),
              max_radius_change=max(abs(v[s]['radius']-final['windows'][w][s]['radius'])
              for w,v in d['windows'].items() for s in ('declining','paired_declining'))) for d in tests[:-1]]
        print('Restart',k,'nM',[(t,round(final['windows']['all'][t]['points'],5))
              for t in ['declining','paired_declining']],flush=True)
    params,turn=stress_params()
    rows=[]
    workers=max(1,int(os.environ.get('SLICE_JOBS','5')))
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        designs=[(p,t,step) for step in (.08,.04) for p,t in zip(params,turn)]
        for i,row in enumerate(pool.map(stress_one,designs,chunksize=2)):
            rows.append(row)
            if (i+1)%128==0:print('New residual-activity screens',i+1,'of',len(designs),flush=True)
    out=stress_aggregate(rows[:N])
    refit=stress_aggregate(rows[N:])
    flips={k:{field:{name:sum(a!=b for a,b in zip(u['mask'],refit[k][field][name]['mask']))
                   for name,u in v.items()} for field,v in study.items()} for k,study in out.items()}
    for k,r in out.items():
        print('Stress',k,'nM',r['events']['available']['count'],r['measures']['radius']['above_error'],
              r['measures']['paired']['above_error'],flush=True)
    write('residual_bounds',dict(tier=2,protocol=dict(days=DAYS,early=EARLY,loads=LOADS,
        columns=COLUMNS,floor=FLOOR,error=NOISE,error_pp=100*NOISE,half_days=7.,bath_half_h=2.,
        multiplier=19.,grid_step_h=.08,perturbation=.25,sign_threshold=.0001),
        seed=SEED,n=N,screen=out,refined_screen=refit,refined_step_h=.04,changes=flips,
        selected=runs,convergence=checks,domain=range_check()))
    budget()

if __name__=='__main__':main()

