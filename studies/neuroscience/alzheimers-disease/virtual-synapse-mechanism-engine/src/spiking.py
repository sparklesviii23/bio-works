"""Tier 2. Test evoked firing of both cells with identical injected currents.

The sustained PV input was explored after the original E-only sweep.
The following grid is a post hoc challenge. The exposure and all primary
model coefficients are held fixed. No trajectory files are saved.
"""
import ctypes as ct
import os,itertools
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from functools import lru_cache
import numpy as np
from .engine import S,F,D,ptr,run,contact,controls,fast,links
from .native import V,compile_code,source
from .experiments import probe_drive,probe_initial
from .locked import selected
from .order_window import draws
from .io import write,read,ROOT,budget

DEND=list(range(17))
PV=list(range(25))
POINT=(7.,16.)
BRANCHES=['healthy','exposed','PV_both','PV_sodium','PV_inhibition','no_extra','tau_zero']
FAST_STEP=.0025

@lru_cache(maxsize=1)
def kernel():
    x=source()
    line='y[F_inhib]*d[D_pv]*(vd+74.0)'
    assert x.count(line)==1
    x=x.replace(line,'y[F_inhib]*d[DN]*(vd+74.0)')
    lib=compile_code(x+'\n'+(ROOT/'src/spike.inc').read_text())
    lib.train_probe.argtypes=[V,V,ct.c_double,ct.c_int,V]
    lib.train_probe.restype=None
    return lib

def states(p):
    initial=run(p=p,hours=0.)
    h=run(p=p,u=controls(),hours=72.,initial=initial)[0]
    a=run(p=p,u=controls(50.),hours=72.,initial=initial)[0]
    zero=run(p=p,u=controls(50.,tauSupply=0.),hours=72.)[0]
    def make(row):
        d=probe_drive(row,contact(),p)
        return np.r_[d,d[D['pv']]],probe_initial(row,True)
    if a[S['lost']] or h[S['lost']]:return None,None
    arms={'healthy':make(h),'exposed':make(a)}
    if not zero[S['lost']]:arms['tau_zero']=make(zero)
    for k in ('PV_both','PV_sodium','PV_inhibition','no_extra'):
        d,y=map(np.copy,arms['exposed'])
        if k in ('PV_both','PV_sodium'):d[D['pv']]=arms['healthy'][0][D['pv']]
        if k in ('PV_both','PV_inhibition'):d[-1]=arms['healthy'][0][-1]
        if k=='no_extra':d[D['sensitization']]=0.
        arms[k]=(d,y)
    return arms,dict(gain=a[S['viability']]/initial[0,S['viability']],
        ratio=a[S['eRate']]/initial[0,S['eRate']],brake=a[S['pvSupport']],
        healthy_brake=h[S['pvSupport']],same_occupancy=abs(zero[S['occ']]-a[S['occ']]))

def events(t,y):
    # Crossing time is for solver comparison, interpolated from voltage.
    i=np.where((y[:-1]<0)&(y[1:]>=0))[0]
    return t[i]-y[i]*(t[i+1]-t[i])/(y[i+1]-y[i])

def measure(t,x,d):
    e=events(t,x[:,F['vd']]);v=events(t,x[:,F['vp']])
    balances=fast.invariants(x,d)
    assert np.isfinite(x).all()
    return dict(counts=[len(e),len(v)],exc=e,pv=v,drift=max(balances.values()),
        spacing=float(min(np.diff(e))) if len(e)>=2 else None,
        integrated_gaba=x[-1,F['qGABA']],peak_e=float(max(x[:,F['vd']])))

def trial(args,e,pv,dt=FAST_STEP):
    d,y=map(np.copy,args)
    d[D['stimPV']]=pv
    out=np.empty((2001,len(F)))
    ticks=round(.05/dt)
    assert abs(ticks*dt-.05)<1.e-14
    kernel().train_probe(ptr(y),ptr(d),e,ticks,ptr(out))
    v=measure(np.arange(2001)*.05,out,d)
    assert v['drift']<1.e-10,v
    return v

def check(args,e,pv,method):
    d,y=map(np.copy,args)
    assert d[-1]==d[D['pv']]
    d=d[:-1].copy()
    d[D['stimPV']]=pv
    # Integrate local increments in short blocks. This avoids growth in
    # adaptive finite-difference factors for zero columns of accumulator
    # variables, and avoids adding tiny charges to large reference voltages.
    from scipy.integrate import solve_ivp
    from .native import library
    fun=library().fast_rhs
    inc=np.zeros_like(y)
    t=np.arange(2001)*.05
    x=np.empty((len(t),len(y)))
    dp=ptr(d)
    def rhs(time,delta):
        out=np.empty_like(y)
        fun(ptr(y+delta),dp,ptr(out))
        return out
    cuts=sorted({0,3,90,100,*range(0,101,5)})
    for a,b in zip(cuts,cuts[1:]):
        d[D['pulse']]=e if 3<=a<90 else 0.
        sol=solve_ivp(rhs,(a,b),np.zeros_like(y),method=method,rtol=1.e-9,atol=1.e-11,
                     max_step=.05,t_eval=t[a*20:b*20+1])
        assert sol.success and np.isfinite(sol.y).all()
        x[a*20:b*20+1]=sol.y.T+y
        jump=sol.y[:,-1]-inc
        new=y+jump
        inc=(new-y)-jump
        y=new
    return measure(t,x,d)

def dual(row):
    x,y=row[:2]
    return y>=x+2 and y>=1.5*x

def validate_single(pair):
    (e,pv),args=pair
    fixed=trial(args,e,pv,.00125)
    checks={k:check(args,e,pv,k) for k in ('Radau','BDF')}
    for k,q in checks.items():
        assert q['counts']==fixed['counts'],(e,pv,k,q['counts'],fixed['counts'])
        q['time_error']=max([0.]+[max(abs(q[j]-fixed[j]),default=0.) for j in ('pv','exc')])
    return dict(inputs=[e,pv],fixed=fixed,alternatives=checks)

def grid_job(a):
    (e,pv),arms=a
    results={k:trial(arms[k],e,pv) for k in BRANCHES}
    extra=[trial(arms[k],e,pv,.005) for k in BRANCHES[:2]]
    changed=[bool(x['counts']!=results[k]['counts']) for k,x in zip(BRANCHES,extra)]
    refined={k:trial(arms[k],e,pv,.00125) for k in BRANCHES[:2]}
    changed_fine=[refined[k]['counts']!=results[k]['counts'] for k in BRANCHES[:2]]
    vals=[refined[k] if k in refined else results[k] for k in BRANCHES]
    return dict(e=[q['counts'][0] for q in vals],pv=[q['counts'][1] for q in vals],
        worst=max(x['drift'] for x in list(results.values())+extra+list(refined.values())),
        changed=changed,changed_fine=changed_fine,short=min(x['spacing'] if x['spacing'] else 100. for x in vals[:2]))

def random_job(item):
    p,commands=item
    arms,stats=states(p)
    if arms is None:return None
    h=trial(arms['healthy'],*POINT)
    v=trial(arms['exposed'],*POINT)
    clamp=trial(arms['PV_sodium'],*POINT)
    low=trial(arms['exposed'],POINT[0],0.)
    low_h=trial(arms['healthy'],POINT[0],0.)
    e=[h['counts'][0],v['counts'][0],clamp['counts'][0],low_h['counts'][0],low['counts'][0]]
    a=trial(arms['healthy'],*commands)
    b=trial(arms['exposed'],*commands)
    return [*e,float(stats['gain']),float(stats['ratio']),max(q['drift'] for q in (h,v,clamp,low,low_h,a,b)),
            *commands,a['counts'][0],b['counts'][0]]

def main():
    arms,stats=states(selected())
    assert set(arms)==set(BRANCHES)
    coords=list(itertools.product(DEND,PV))
    points={k:trial(arms[k],*POINT,.00125) for k in BRANCHES}
    print('Focal case',stats,[points[k]['counts'] for k in BRANCHES],flush=True)
    variations=draws()
    seed=4851003
    settings=np.asarray(POINT)*np.random.default_rng(seed).uniform(.75,1.25,(len(variations),2))
    jobs=list(zip(variations,settings))
    workers=int(os.environ.get('SLICE_JOBS','6'))
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        grid=[]
        for i,row in enumerate(pool.map(grid_job,((c,arms) for c in coords),chunksize=2)):
            grid.append(row)
            if (i+1)%50==0:print('Drive pairs',i+1,flush=True)
        checks=[(coord,k) for coord in [POINT,(7.,0.),(8.,16.),(8.,20.),(4.,12.),(13.,6.)]
                for k in ['healthy','exposed']]
        vals=list(pool.map(validate_single,[(a,arms[k]) for a,k in checks]))
        for a,k in zip(vals,checks):a['branch']=k[1]
        print('Validated',len(vals),'adaptive comparisons',flush=True)
        mc=[]
        for i,result in enumerate(pool.map(random_job,jobs,chunksize=4)):
            mc.append(result)
            if (i+1)%128==0:print('Drive sensitivity',i+1,flush=True)
    alive=[v for v in mc if v is not None]
    summary=dict(eligible=len(alive),sampled=len(mc),larger=sum(m[1]>m[0] for m in alive),
        reversal=sum(dual(row) for row in alive),weak_and_more=sum(dual(v) and v[5]<=.25 for v in alive),
        both_readouts=sum(dual(v) and v[5]<=.25 and v[6]>=1.5 for v in alive),
        eliminated_by_pv=sum(dual(v) and not dual([v[0],v[2]]) for v in alive),
        without_pv_drive=sum(dual(v[3:5]) for v in alive),
        jitter_seed=seed,jittered_dual=sum(dual(v[10:]) for v in alive),
        jittered_and_weak=sum(dual(v[10:]) and v[5]<=.25 for v in alive),
        columns=['healthy','exposed','PV_sodium','no_input_healthy','no_input_exposed','gain','rate_ratio','residual','random_E','random_PV','random_healthy','random_exposed'])
    pos=[i for i,z in enumerate(grid) if dual(z['e'])]
    worst=max([max(row['worst'] for row in grid),max(v[7] for v in alive)])
    meta=dict(total=len(grid),more=sum(v['e'][1]>v['e'][0] for v in grid),
        fewer=sum(v['e'][1]<v['e'][0] for v in grid),dual=len(pos),
        no_drive=sum(coords[i][1]==0. for i in pos),no_exc=sum(coords[i][0]==0. for i in pos),
        no_pv_or_exc=grid[0]['e'][:2],
        removed_by={key:sum(not dual([grid[i]['e'][0],grid[i]['e'][j]]) for i in pos)
                    for j,key in enumerate(BRANCHES) if j>=2},
        min_isi_ms=min(z['short'] for z in grid),max_drift=worst,
        changed=sum(any(z['changed']) for z in grid),
        changed_fine=sum(any(z['changed_fine']) for z in grid),
        adaptive_drift=max(z['drift'] for row in vals for z in row['alternatives'].values()),
        max_crossing_error_ms=max(z['time_error'] for row in vals for z in row['alternatives'].values()),
        checked=len(vals))
    print('Inputs',meta,'MC',summary)
    assert worst<1.e-10 and meta['adaptive_drift']<1.e-10
    write('spiking',dict(tier=2,protocol=dict(horizon_ms=100,command_ms=[3,90],coarse_ms=.005,dt_ms=FAST_STEP,
        fine_ms=.00125,units='pA/pF',e=DEND,pv=PV,focus=POINT,branches=BRANCHES,load_nM=50,hours=72),
        state=stats,grid=grid,focal=points,controls=vals,metrics=meta,sensitivity=summary,draws=mc,
        scope='Exploratory evoked counts at fixed current, not spontaneous activity. E outer loop, PV inner loop.'))
    budget()

if __name__=='__main__':main()
