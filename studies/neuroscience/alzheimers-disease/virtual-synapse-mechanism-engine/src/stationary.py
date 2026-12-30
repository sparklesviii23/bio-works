"""Tier 2. A constant free bath AND stationary occupancy on one trajectory.

A calibrated pulse exactly reaches the target equilibrium in the real
binding equation. An overlong partial wash gives a one-sided comparison
for many unknown suppressive pools. A slower pool is a counterexample.
"""
from __future__ import annotations
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
import math, os
import numpy as np
from scipy.integrate import solve_ivp
from .engine import S,P,contact,controls,run,series
from .locked import selected
from .pause import schedule
from .ordinal_challenge import electrical,probe,reduce_runs
from .io import write,budget

HIGH=5.
LOW=.25
WASH=.10
DURATION=.5
OFF=24.
LOWER=12.
MIN_K=8.
MAX_K=42.
TIMES=np.array([0.,.25,.5,1.,2.,4.,8.,12.,24.,36.,48.,72.,120.,168.,240.,336.,504.,672.,1008.,1344.])
I=4
J=15
ERROR=.01
N=512
SEED=301119
TURN=(7.,2.,19.)
COLS=['hours','occupancy','direct','gain','synaptic','glia','tau_dendritic','outer','complement']

def theta(c,kd):return c/(c+kd)

def flat_delay(occupied,kd):
    target=theta(LOW,kd)
    if not target<=occupied<=1.:raise ValueError('Need an approach from above')
    return math.log(occupied/target)/OFF

def needed(kd=MAX_K,rate=LOWER,partial=WASH,target=LOW):
    """Time (hours) to reach the final equilibrium from full saturation
    with maximal wash concentration. Increases with K. Sharp at K_max."""
    if not(kd>0 and rate>0 and 0<=partial<target):raise ValueError('Kinetic bounds')
    return math.log((kd+target)/(target-partial))/(rate*(1.+partial/kd))

def setup(p,m,turn,step):
    v=schedule(p,HIGH,m,step,*turn,np.array([-28.,0.,90.]))
    return v['base'],v['s'][-1].copy()

def states(p,m,s,mode,step=.025,fine=.00025,times=TIMES):
    if mode=='exact':
        amount=0.
        wait=flat_delay(s[0,S['occ']],p[P['kd']])
    elif mode=='ordered':amount,wait=WASH,DURATION
    elif mode=='unwashed':amount,wait=LOW,0.
    else:raise ValueError(mode)
    start=run(m,controls(amount),p,wait,fine,initial=s)
    # Both segments are prescribed external reservoirs. No internal state
    # reset, no follow-up clamping of bound sites, no drug turnover here.
    t=series(m,controls(LOW),p,times,start,step)
    return amount,wait,t

def panel(p,mode,step=.0125,fine=.00025,check=True):
    m=contact()[None,:]
    ref,s=setup(p,m,TURN,step)
    c,w,rows=states(p,m,s,mode,step,fine)
    v=rows[:,0]
    assert np.max(v[:,S['lost']])==0
    e=theta(LOW,p[P['kd']])
    g=v[:,S['viability']]/ref[0,S['viability']]
    o=v[:,S['occ']]
    direct=v[:,S['direct']]
    pred=e+(theta(c,p[P['kd']])+(s[0,S['occ']]-theta(c,p[P['kd']]))*
             math.exp(-OFF*(1+c/p[P['kd']])*w)-e)*np.exp(-OFF*(1+LOW/p[P['kd']])*TIMES)
    arr=np.column_stack([TIMES,o,direct,g,v[:,S['syn']]/ref[0,S['syn']],
                         v[:,[S['glia'],S['tauD'],S['outer'],S['comp']]]])
    out=dict(steps_h=[step,fine],wash_nM=c,wait_min=60*w,original_occ=s[0,S['occ']],
             equilibrium=e,readings=arr,occ_error=max(abs(o-pred)),
             max_target_error=max(abs(o-e)),direct_span=np.ptp(direct),
             gain_delta=g[J]-g[I],points=100*(g[J]-g[I]),radius=(g[J]-g[I])/2.,
             first_day_to_late_points=100*(g[J]-g[8]),
             receptor_points=100*(arr[J,4]-arr[I,4]),minimum_constant_error=1./2.*np.ptp(g[I:]))
    if check:out['electrical']=electrical([ref,rows[I],rows[J]],m,p)
    return out

def hidden_initial(off=.005,kd=40.,method='Radau'):
    """Illustrative nuisance binding pool, driven by continuous prehistory.
    The added coordinate is a possible observation model only. It never
    feeds into the coupled equations that generate the target readings.
    """
    source=HIGH/20.
    init=theta(source,kd)*(-math.expm1(-off*(1.+source/kd)*28.*24))
    def rhs(t,y):
        f,o=y
        u=1.+19.*math.exp(-math.log(2)*t/(7.*24))
        return [math.log(2)/2*(HIGH-u*f),off*(f/kd*(1.-o)-o)]
    z=solve_ivp(rhs,[0.,90.*24],[source,init],method=method,rtol=1.e-10,atol=1.e-12)
    if not z.success:raise RuntimeError(z.message)
    assert 0<z.y[1,-1]<1
    return z.y[:,-1]

def hidden_curve(panel,start,off=.005,kd=40.):
    b=panel['wash_nM']
    w=panel['wait_min']/60.
    o=theta(b,kd)+(start-theta(b,kd))*math.exp(-off*(1+b/kd)*w)
    return theta(LOW,kd)+(o-theta(LOW,kd))*np.exp(-off*(1+LOW/kd)*TIMES)

def fit_response(x,y,err=ERROR):
    """Sharp Lipschitz constant for one stable nonincreasing response.
    h(x)=max_j [y_j-e-L max(x-x_j,0)] is the minimal majorant of
    the lower intervals. Clip negative output to zero if necessary.
    """
    x,y=np.asarray(x,float),np.asarray(y,float)
    if x.shape!=y.shape or x.ndim!=1 or not len(x) or err<0:raise ValueError('panel')
    drop=x[:,None]-x[None,:]
    gain=y[None,:]-y[:,None]-2.*err
    if np.any((drop<=0)&(gain>1.e-12)):return None
    r=np.divide(gain,drop,where=drop>0,out=np.zeros_like(gain))
    cap=float(np.max(r))
    fit=np.maximum(0.,np.max(y[None,:]-err-cap*np.maximum(drop,0.),axis=1))
    assert np.max(abs(fit-y))<=err+1.e-10
    return dict(slope=cap,pair=list(np.unravel_index(r.argmax(),r.shape)),
                max_error=np.max(abs(fit-y)),values=fit)

def nuisance(panels):
    off=.005
    kd=40.
    f,o=hidden_initial(off,kd)
    chol=hidden_initial(off,kd,'BDF')
    # Fit the same response across both perturbations and the unwashed arm.
    names=['exact','ordered','unwashed']
    x=np.stack([hidden_curve(panels[k],o,off,kd) for k in names])
    y=np.stack([panels[k]['readings'][:,3] for k in names])
    tests=[]
    for begin in [0,I,8]:
        xx=x[:,begin:].reshape(-1);yy=y[:,begin:].reshape(-1)
        order=xx[:,None]<=xx[None,:]
        need=max(0.,np.max(np.where(order,yy[None,:]-yy[:,None],0.))*.5)
        tests.append(dict(start_h=TIMES[begin],n=len(xx),least_error=need,
                   at_error=fit_response(xx,yy),at_minimum=fit_response(xx,yy,need)))
    return dict(arms=names,off_rate_h=off,kd_nM=kd,initial_bath=f,initial_occ=o,
             max_initial_change=np.max(abs(chol-[f,o])),occupancy=x,tests=tests,
             single=fit_response(x[0],y[0]),single_zero=fit_response(x[0],y[0],0.))

def boxes():
    from .neptune_discovery import BOUNDS
    rng=np.random.default_rng(SEED)
    values=np.tile(selected(),(N,1))
    for k,(lo,hi,logscale) in BOUNDS.items():
        values[:,P[k]]=np.exp(rng.uniform(np.log(lo),np.log(hi),N)) if logscale else rng.uniform(lo,hi,N)
    turn=rng.uniform(.75,1.25,(N,3))*np.array(TURN)
    shapes=rng.uniform(.75,1.25,(N,7))*contact()
    for i in range(N):yield values[i],shapes[i:i+1].copy(),turn[i],i<128

def trial(job):
    p,m,turn,check=job
    base,s=setup(p,m,turn,.04)
    r=dict(requested=check,available=not bool(s[0,S['lost']]))
    if not r['available']:return r
    for mode in ('exact','ordered'):
        _,wait,v=states(p,m,s,mode,.04,.00025,[0.,TIMES[I],TIMES[J]])
        ok=not bool(v[-1,0,S['lost']])
        r[mode+'_retained']=ok
        if not ok:continue
        obs=v[:,0,S['occ']]
        th=theta(LOW,p[P['kd']])
        if mode=='exact':
            r['max_error']=max(abs(obs-th))
            assert r['max_error']<1.e-12
            r['minutes']=wait*60
        else:assert np.min(np.diff(obs))>=-1.e-12 and obs[0]<=th
        delta=(v[2,0,S['viability']]-v[1,0,S['viability']])/base[0,S['viability']]
        r[mode+'_gain']=delta
        r[mode+'_detect']=bool(delta>2*ERROR)
        if check:
            x,y,z=[probe(t,m,p,tol=3.e-8) for t in (base,v[1],v[2])]
            assert np.min(x)>0.
            for k,w in zip(['_charge','_epsp'],(z-y)/x):
                r[mode+k]=w
                r[mode+k+'_detect']=bool(w>2*ERROR)
    return r

def main():
    p=selected()
    names=['exact','ordered','unwashed']
    selected_runs={k:panel(p,k) for k in names}
    refined={k:panel(p,k,.00625,.000125,False) for k in names}
    delta=max(np.max(abs(selected_runs[k]['readings']-refined[k]['readings'])) for k in names)
    z=nuisance(selected_runs)
    rules=dict(upper_kd_nM=MAX_K,lower_kd_nM=MIN_K,min_off_h=LOWER,
               worst_min=60*needed(),zero_min=60*needed(partial=0.),
               rate_needed=LOWER*needed()/DURATION,
               lhs_norm_bound=theta(LOW,MIN_K)*math.exp(-LOWER*TIMES[I]))
    rules['slope_needed']=(selected_runs['ordered']['gain_delta']-2*ERROR)/rules['lhs_norm_bound']
    print('Stationary experiment',[(k,v['points']) for k,v in selected_runs.items()],rules,flush=True)
    jobs=list(boxes())
    workers=max(1,int(os.environ.get('SLICE_JOBS','5')))
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        out=reduce_runs(list(pool.map(trial,jobs,chunksize=2)))
    print('Rejections',[(k,v['count'],v['tested']) for k,v in out.items() if 'count' in v],flush=True)
    write('stationary',dict(tier=2,protocol=dict(nominal_nM=HIGH,clamp_nM=LOW,off_h=OFF,
        wash_nM=WASH,wash_min=60*DURATION,hours=TIMES,early_h=TIMES[I],later_day=TIMES[J]/24.,
        first_index=I,last_index=J,columns=COLS,draws=N,seed=SEED,error=ERROR,screen_step_h=.04,
        screen_wash_h=.00025,electrical_order=['healthy','early','late']),
        selected=selected_runs,refined=refined,step_change=delta,conditions=rules,
        nuisance=z,stress=out))
    budget()

if __name__=='__main__':main()

