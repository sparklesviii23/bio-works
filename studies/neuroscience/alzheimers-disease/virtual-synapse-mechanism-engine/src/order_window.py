"""Tier 2. Conditional regions of progress in which order alone changes fate.

The other contact variables and future inputs are fixed. Until absorption,
no other update reads the progress coordinate. A zero-start walk exposes
every signed increment needed for the two exact cutoffs. The result is a
slice through state space, not a population-wide treatment rule.
"""
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from itertools import product
import os
import numpy as np
from .engine import ACTIONS, S, P, ptr, library, links, controls, contact
from .experiments import stage_states, outcome
from .locked import selected
from .sensitivity import BOUNDS, SEED, COUNT, band
from .io import write, read, budget

def cutoff(initial,reference,p,pair,step=.05,slot=24.,wash=336.,load=50.):
    if initial is None or initial[0,S["lost"]]:
        raise ValueError('an intact initial state is needed')
    y=initial.copy()
    m=contact()[None,:]
    first,second=[controls(load,ACTIONS[i] if i is not None else None) for i in pair]
    res=np.zeros(14)
    periods=[round(h/step) for h in (slot,slot,wash)]
    assert np.max(abs(np.array(periods)*step-[slot,slot,wash]))<1e-10
    arrays=[y,m,p,links(),first,second,controls(),res]
    library().sequence_limit(*map(ptr,arrays),step,*periods)
    if res[0]:
        return dict(structure=0.,function=0.,zero_hits=True)
    good,gain,outer,final=outcome(y,reference)
    total,nadir,peak,rise=res[-4:]
    assert abs(final-(total-nadir))<1e-10 and rise<1.
    structural=1.-peak
    functional=min(structural,.10-total) if good else 0.
    return dict(structure=float(structural),function=float(functional),zero_hits=False,
        gain=gain,outer=outer,total=total,nadir=nadir,peak=peak,rise=rise,
        phases=res[1:10].reshape(3,3))

def sweep(p,step=.05):
    ref,st=stage_states(p,step=step)
    if st['late'] is None or st['late'][0,S['lost']]:return None
    y=st['late']
    initial=float(y[0,S['progress']])
    sham=cutoff(y,ref,p,(None,None),step)
    table={str(a)+str(b):cutoff(y,ref,p,(a,b),step) for a,b in product(range(8),repeat=2)}
    bands={}
    for k,q in table.items():
        low=max(sham['function'],table[k[::-1]]['function'])
        high=q['function']
        if high>low+1.e-12:
            bands[k]=[low,high]
    return dict(initial=initial,hour=float(y[0,S['time']]),step=step,sham=sham,orders=table,
        bands=bands,reversed_at_trigger=[k for k,(lo,hi) in bands.items() if lo<=initial<hi],
        passed=[k for k,q in table.items() if initial<q['function']])

def roll(p):
    q=sweep(p)
    if q is None:return None
    return q['reversed_at_trigger'], q['bands'], len(q['passed']), q['initial']<q['sham']['function']

def draws():
    rng=np.random.default_rng(SEED)
    values=np.tile(selected(),(COUNT,1))
    ids=[P[k] for k in BOUNDS]
    values[:,ids]*=rng.uniform(.75,1.25,(COUNT,len(ids)))
    return values

def proof_link(q):
    f,r=[q['orders'][k]['phases']*1000 for k in ('74','47')]
    data=dict(z=1000*q['initial'],down=-f[0,0],first=r[0,0],second=f[1,0],peak=f[2,1])
    ranges=dict(z=(850,853),down=(103,105),first=(156,160),second=(157,160),peak=(0,85))
    # Directly check interior maxima and floors. These are additional
    # premises when replacing a sampled phase by its signed total.
    assert f[0,1]<1.e-10 and abs(f[1,1]-f[1,0])<1.e-10 and f[1,2]>-1.e-10
    assert min(f[0,2]+data['z'],r[0,2]+data['z'])>0.
    return dict(thousandths=data,intervals=ranges,
                inside=all(lo<=data[k]<=hi for k,(lo,hi) in ranges.items()))

def main():
    current=sweep(selected())
    refined=sweep(selected(),.025)
    q=read('selected_orders')['stages']['late']['lengths']['2']
    assert [r[0] for r in q['records'] if r[1]]==current['passed']
    assert current['reversed_at_trigger']==q['reversed_pairs']
    link=proof_link(current)
    assert link['inside']
    print('Reversal window for 74',current['bands']['74'],refined['bands']['74'])
    workers=max(1,int(os.environ.get('SLICE_JOBS','4')))
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        out=[]
        for i,v in enumerate(pool.map(roll,draws(),chunksize=2)):
            if (i+1)%64==0:print('Order bands',i+1,'of',COUNT,flush=True)
            out.append(v)
    reachable=[x for x in out if x is not None]
    count=len(reachable)
    tally={k:sum(k in q[0] for q in reachable) for k in current['orders']}
    tests=dict(reachable=band(count,COUNT),
               any_reversal=band(sum(bool(q[0]) for q in reachable),COUNT),
               conditional_reversal=band(sum(bool(q[0]) for q in reachable),count),
               any_74_interval=band(sum('74' in q[1] for q in reachable),COUNT),
               at_trigger_74=band(tally['74'],COUNT),
               opposite_47=band(tally['47'],COUNT),
               sham_recovers=band(sum(bool(q[3]) for q in reachable),count))
    print(tests)
    assert tally['74']==read('sensitivity')['tests']['C12']['pass_count']
    refined_summary={k:v for k,v in refined.items() if k!='orders'}
    write('order_window',dict(tier=2,main=current,refined=refined_summary,proof=link,
          distribution=tests,seed=SEED,pair_success=tally,
          reversal_codes=[q[0] if q is not None else None for q in out],
          has_74_interval=[bool(q is not None and "74" in q[1]) for q in out],
          phases=['signed total','peak prefix','minimum prefix'],
          definition='Half-open intervals [lower, upper) require failure of matched sham and reverse.'))
    budget()

if __name__=='__main__':main()
