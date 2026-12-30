"""Within-model attribution of the restart loop and slow post-rescue response.

Interchange whole conserved state blocks at a common input and rerun the
coupled future. These synthetic replacements are diagnostics, not therapy.
"""
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from itertools import product
from math import comb
import os
import numpy as np
from .engine import S,D,F,controls,links,run,contact,advance,library,ptr,fast,ACTIONS,defaults
from .pause import schedule,sparse_grid,physical_block
from .locked import selected
from .order_window import draws
from .experiments import stage_states,outcome,probe_drive,probe_initial
from .strict_orders import measure
from .io import write,read,budget

BLOCKS={
    'tau':['tauBound','tauP','tauD'],
    'structure':['actin','monomer','psd','scaffold'],
    'receptors':['kinase','phosphatase','plasticity','syn','extra','endo'],
    'metabolism':['mito','psi','pore','ros','atp','adp','pcr','cr'],
    'uptake_PV':['glia','pvSupport'],
    'recognition':['inner','outer','comp','progress','checkpoint']}
FIELDS=['direct','receptors','gain','tau_bound','outer_PS']
DAYS=[1.5,2.5,3.5,4.5,5.5]

def exchange(state,reference,bits,m,p,bath,groups=BLOCKS):
    # A zero-duration map refreshes algebraic diagnostics after swapping
    # a whole block. The ligand occupancy and bath are never exchanged.
    x=state.copy()
    for bit,keys in zip(bits,groups.values()):
        if bit:
            for k in keys:x[0,S[k]]=reference[0,S[k]]
    u=controls(bath[1])
    library().advance_slice(*map(ptr,[x,m,u,p,links()]),1,0.,1)
    assert abs(x[0,S['occ']]-state[0,S['occ']])<1.e-13
    for group in [('tauBound','tauP','tauD'),('inner','outer'),('actin','monomer'),
                  ('syn','extra','endo'),('psd','scaffold'),('atp','adp'),('pcr','cr')]:
        ids=[S[k] for k in group]
        assert abs(state[0,ids].sum()-x[0,ids].sum())<1.e-10
    return x

def shapley(mapping,groups=BLOCKS):
    # An exhaustive factorial contrast. Average the marginal effects over
    # all orders in which entire blocks can enter the replacement set.
    n=len(groups)
    assert len(mapping)==2**n
    out={}
    for i,k in enumerate(groups):
        contribution=0.
        for bits,v in mapping.items():
            if bits[i]:continue
            plus=list(bits)
            plus[i]=1
            contribution+=(mapping[tuple(plus)]-v)/(n*comb(n-1,sum(bits)))
        out[k]=contribution
    change=mapping[(1,)*n]-mapping[(0,)*n]
    assert np.max(abs(sum(out.values())-change))<1.e-11
    return out

def decomposition(p,step=.05,level=5.,groups=BLOCKS):
    grid=sparse_grid()
    trial=schedule(p,level,dt=step,grid=grid)
    m=contact()[None,:]
    ref=trial['base']
    z=trial['s']
    if z[-1,0,S['lost']]:return None
    def endpoints(x):
        return np.array([x[0,S['direct']],x[0,S['syn']]/ref[0,S['syn']],
             x[0,S['viability']]/ref[0,S['viability']],x[0,S['tauBound']],x[0,S['outer']]])
    at=lambda d:np.where(grid==d)[0].item()
    i=at(90.)
    cmp=.5*(endpoints(z[at(17.5)])+endpoints(z[at(25.5)]))
    mapping={}
    n=len(groups)
    for bits in product([0,1],repeat=n):
        bath=trial['bath'][i].copy()
        state=exchange(z[i],ref,bits,m,p,bath,groups)
        prev=0.
        values=[]
        u=controls()
        for day in DAYS:
            physical_block(state,m,u,p,bath,level,True,24*(day-prev),step)
            if state[0,S['lost']]:return None
            values.append(endpoints(state)-cmp)
            prev=day
        mapping[bits]=np.asarray(values)
    q=shapley(mapping,groups)
    original=mapping[(0,)*n]
    target=np.array([endpoints(z[at(90+d)])-cmp for d in DAYS])
    diff=float(np.max(abs(original-target)))
    # Zero-duration refresh removes just the one-tick lag on the readout.
    assert diff<1.e-5
    return dict(control=original,all_reset=mapping[(1,)*n],
        one_reset={k:mapping[b] for k,b in zip(groups,tuple(tuple(int(i==j) for i in range(n)) for j in range(n)))},
        attribution=q,check=diff)

def worker(p):
    q=decomposition(p,.08)
    if q is None:return None
    original=q['control']
    sizes={k:float(v[0,2]) for k,v in q['attribution'].items()}
    top=max(sizes,key=lambda k:abs(sizes[k]))
    return dict(tau_largest=top=='tau',
           tau_flips=bool(original[0,2]<0<q['one_reset']['tau'][0,2]),
           receptors_flip=bool(original[0,2]<0<q['one_reset']['receptors'][0,2]),
           negative=bool(original[0,2]<0),
           original=float(original[0,2]),tau=float(q['one_reset']['tau'][0,2]),
           resetting_receptors=float(q['one_reset']['receptors'][0,2]),
           tau_attribution=sizes['tau'],sum_attribution=sum(sizes.values()))

def late_state(p):
    m=contact()[None,:]
    ref,st=stage_states(p)
    y=st['late']
    for code in (7,4):advance(y,m,controls(50.,ACTIONS[code]),p,24.)
    return m,ref,y

def crossing(p):
    m,ref,y=late_state(p)
    reference=measure(ref,p,m)
    cache={}
    def point(tick):
        if tick not in cache:
            at=run(m,controls(),p,tick/20.,.05,y)
            readings=measure(at,p,m)
            delta={k:x/reference[k]-1. for k,x in readings.items()}
            key=max(delta,key=lambda k:abs(delta[k]))
            cache[tick]=dict(h=tick/20.,days=tick/480.,metrics=delta,
              proxy=outcome(at,ref)[0],outer=at[0,S['outer']],tau=at[0,S['tauD']],worst=key,error=abs(delta[key]))
        return cache[tick]
    # Daily checks verify persistence after the first observed daily pass.
    # Bisection localizes that crossing on the fixed 3-min integration grid.
    daily=[point(day*480) for day in range(43)]
    results={}
    for frac in [.10,.05,.025,.01]:
        ok=lambda val:val['proxy'] and val['error']<frac
        passes=[ok(v) for v in daily]
        assert passes[-1] and passes==sorted(passes)
        first=passes.index(True)
        lo,hi=(first-1)*480,first*480
        while hi-lo>1:
            mid=(lo+hi)//2
            if ok(point(mid)):hi=mid
            else:lo=mid
        results[str(frac)]=dict(last_failed=point(lo),first_pass=point(hi),
                               daily_first=first)
    # A probe-only swap of the sensitization factor isolates the part of
    # extrasynaptic calcium mediated by this one multiplicative term.
    swaps=[]
    for day in [14,21,28]:
        at=run(m,controls(),p,day*24.,.05,y)[0]
        d=probe_drive(at,m[0],p)
        base_d=probe_drive(ref[0],m[0],p)
        def readout(args):
            _,x=fast.trajectory(args,probe_initial(at,True),stimulus=0.,method='Radau',tol=5.e-9)
            return float(x[-1,F['caExtra']]/reference['extra_Ca_uM_um3']-1.)
        variants={}
        for name in ('sensitization','glia','receptor','psd','ip3'):
            q=d.copy()
            q[D[name]]=base_d[D[name]]
            variants[name]=readout(q)
        swaps.append(dict(day=day,unmodified=readout(d),isolated_reset=variants))
    return dict(daily=daily,cutoffs=results,probe_swaps=swaps)

def main():
    p=selected()
    # Full factorial for every perturbation. No stochastic sampling of subsets.
    workers=max(1,int(os.environ.get('SLICE_JOBS','5')))
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        out=[]
        for i,v in enumerate(pool.map(worker,draws(),chunksize=2)):
            if (i+1)%64==0:print('Attribution screens',i+1,flush=True)
            out.append(v)
    usable=[v for v in out if v is not None]
    counts={k:sum(r[k] for r in usable) for k in ('tau_largest','tau_flips','receptors_flip','negative')}
    print('Available',len(usable),counts,flush=True)
    mid=decomposition(p)
    fine=decomposition(p,.025)
    error=max(np.max(abs(fine['attribution'][k]-mid['attribution'][k])) for k in BLOCKS)
    recovery=crossing(p)
    print('Timed checks',[(k,v['first_pass']['days']) for k,v in recovery['cutoffs'].items()])
    write('memory',dict(tier=2,days=DAYS,fields=FIELDS,blocks=BLOCKS,
          subsets=2**len(BLOCKS),selected=mid,reference=decomposition(defaults()),refinement_max=error,
          sensitivity=dict(total=len(out),usable=len(usable),counts=counts,draws=out),
          recovery=recovery))
    budget()

if __name__=='__main__':main()
