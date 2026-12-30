"""Tier 2. Carry the mobility surviving the rate grid through the same tests.

The single-contact projection additionally uses an impulse table recalculated
at each tested neck geometry. This is diagnostic, outside the primary fit.
"""
from concurrent.futures import ThreadPoolExecutor
import os
import numpy as np
from .engine import S,P,L,F,as_dict,contact,run,controls,links,fast
from .energy_bridge import changed,crosschecks
from .periodic import simulate,freeze,kernel,score,RADII,LOADS
from .crossing import single
from .strict_orders import measure,dose,stage_states
from .io import write,read,budget

def impulses(p,r):
    shape=dict(radius=r/1000.,length=.85,diff=p[P['diff']])
    def row(glia):
        return fast.receptive(fast.drive(**shape,glia=glia))
    a=np.stack([row(g) for g in np.linspace(.1,1.,7)])
    v=fast.trajectory(fast.drive(**shape),init=fast.initial(0.))[1]
    a[:,L['caV']]=v[-1,F['caVGCC']]
    return a

def signals(p,workers):
    # The reference-scale conductance multipliers still operate on each
    # table. Single-contact only. Mixed geometries require separate tables.
    default=links()
    tables={r:impulses(p,r) for r in RADII}
    ratios={str(r):{k:t[-1,L[k]]/default[-1,L[k]] for k in ('probe','caN','caX','caV','naA')}
                  for r,t in tables.items()}
    for key in ('naA','probe','caN','caX','caV'):
        assert all(t[:,L[key]].min()>0 for t in tables.values())
    frozen={(r,a):freeze(p,r,a,table=tables[r]) for r in RADII for a in LOADS}
    kernel()
    def measure_one(pair):
        return simulate(frozen[pair],duration_s=20,dt_ms=.005)
    with ThreadPoolExecutor(workers) as pool:
        outcome=dict(zip(frozen,pool.map(measure_one,frozen)))
    local={}
    for table_name,t in [('standard',default),('radius_specific',tables[19])]:
        m=contact(radius=.019,length=.85)[None]
        case=run(m,controls(7.),p,1080.,.05,table=t)
        local[table_name]=dict(removed=bool(case[0,S['lost']]),time_h=case[0,S['death']])
    return dict(impulse_ratio=ratios,loss=local,
        scores={k:score(outcome,k) for k in ('slow','early','late')},
        max_drift=max(max(v['residuals'].values()) for v in outcome.values()),
        atp_mM={k:[v[k]['ATP_mM'] for v in outcome.values()] for k in ['slow','late']})

def check_order(p):
    ref,states=stage_states(p)
    m=contact()[None]
    baseline=measure(ref,p,m)
    out={}
    for code in ('74','47'):
        y=dose(states['late'],code,p,m)
        rows=[]
        for d in (14,28):
            y=run(m,controls(),p,336.,.05,y)
            if y[0,S['lost']]:rows.append(dict(days=d,intact=False));continue
            vals=measure(y,p,m)
            gap=max(abs(v/baseline[k]-1.) for k,v in vals.items())
            rows.append(dict(days=d,intact=True,gap=gap,within=bool(gap<.05)))
        out[code]=rows
    return out

def main():
    d=max(read('energy_limits')['all_pass'])
    data={}
    for value in [95,d]:
        p=changed(value)
        block=signals(p,max(1,int(os.environ.get('SLICE_JOBS','6'))))
        print(value,block['scores']['slow']['passed'],block['scores']['late']['passed'],
                block['impulse_ratio']['19'],flush=True)
        data[str(value)]=block
    p=changed(d)
    source=crosschecks(p)
    extra=single(p)
    print(source['pass_count'],source['order']['late'],extra['gain_change_pp'],flush=True)
    write('coherence',dict(tier=2,protocol=dict(radii_nm=RADII,levels_nM=LOADS,
       exposure_h=72,recording_s=20,dt_ms=.005,loss_nM=7,loss_window_h=1080,neck_length_um=.85),
       chosen=d,parameters=as_dict('P',p),original=95,projected=data,
       suite=source,paired=check_order(p),crossing=extra))
    budget()

if __name__=='__main__':main()

