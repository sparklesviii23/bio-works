"""Tier 2. Challenge the apparent ATP mismatch with one common mobility.

A secondary, explicitly post hoc, search. Retain the original engine and
all original thresholds. This does not refit the primary figures.
"""
from concurrent.futures import ThreadPoolExecutor
import numpy as np
import os
from .engine import S,P,as_dict,links
from .experiments import identity,sequences
from .empirical_constraints import evaluate
from .locked import selected
from .periodic import simulate,freeze,kernel,score,RADII,LOADS
from .ordinal_challenge import physical,metrics,sample,contact,gap,electrical
from .io import write,budget

GRID=list(range(52,71))+[95]
RESERVE=.02

def changed(d):
    p=selected()
    p[P['diff']]=d
    return p

def narrow(d):
    p=changed(d)
    loss,raw,_=evaluate(p)
    b,y=[simulate(freeze(p,19,a),duration_s=20,dt_ms=.01)['late'] for a in LOADS]
    return dict(diff=d,passed=int(np.count_nonzero(loss==0.)),
        reduced_pump=raw[6]['narrow_pump'],slope=raw[6]['slope_ratio'],
        atp=[b['ATP_mM'],y['ATP_mM']],pump=y['pump']/b['pump'],flip=y['flip']/b['flip'])

def panel(states,duration,dt,phase,workers,rate_factor=1.):
    def one(f):
        x=f[0]
        return simulate(f,duration_s=duration,dt_ms=dt,phase=phase,
               e_hz=x[S['eRate']]*rate_factor,release_hz=x[S['release']]*rate_factor)
    with ThreadPoolExecutor(workers) as pool:
        rows=dict(zip(states,pool.map(one,states.values())))
    result=dict(duration_s=duration,dt_ms=dt,phase=phase,rate_factor=rate_factor,
         scores={name:score(rows,name) for name in ['slow','early','late']},
         drift=max(max(q['residuals'].values()) for q in rows.values()),
         atp={name:[rows[k][name]['ATP_mM'] for k in rows] for name in ['slow','early','late']},
         demand=[r['late']['hydro_mM_s'] for r in rows.values()],
         made=[r['late']['synth_mM_s'] for r in rows.values()],
         end_gap=max(abs(r['late']['ATP_mM']-r['final_quarter_ATP_mM']) for r in rows.values()))
    print('Replay',duration,dt,phase,rate_factor,result['scores']['late']['passed'],
          result['scores']['late']['narrow_pump'],flush=True)
    return result

def crosschecks(p):
    loss,raw,checks=evaluate(p)
    assert np.max(loss)==0
    count,held={},{}
    for k,row in sequences(p)['stages'].items():
        if row is None:continue
        sizes=row['lengths']
        count[k]=dict(start_h=row['hour'],total=sum(r['total'] for r in sizes.values()),
             passed=sum(r['passed'] for r in sizes.values()),
             reversals=sum(len(r['reversed_pairs']) for r in sizes.values()),
             forward=bool(sizes[2]['records'][60][1]),reverse=bool(sizes[2]['records'][39][1]))
    a=identity(p)
    m=contact()[None,:]
    ref,first,states,cap=physical(p,m,(7.,2.,19.),.0125)
    before=states[14.]
    after=sample(p,m,before,.1,.0005)
    first_read,last_read=metrics(first,ref),metrics(after,ref)
    assert first_read[4]==last_read[4]==1
    return dict(pass_count=int(np.sum(loss==0)),constraints=checks,order=count,
       same_contact=dict(tag=a['tag']['comp'],outer=a['tag']['outer'],deviations=a['relative_change'],
           passed=a['passes_five_percent'],worst_fraction=a['worst_fraction']),
       ordinal=dict(early=first_read,late=last_read,change=gap(first_read,last_read),
          electrical=electrical([ref,first,before,after],m,p)))

def main():
    workers=max(1,int(os.environ.get('SLICE_JOBS','6')))
    kernel();links()
    with ThreadPoolExecutor(workers) as pool:rows=list(pool.map(narrow,GRID))
    passed=[r['diff'] for r in rows if r['passed']==12 and max(r['pump'],r['flip'])<=.75]
    choices=[r['diff'] for r in rows if r['passed']==12 and max(r['pump'],r['flip'])<=.75-RESERVE]
    chosen=max(choices)
    print('Post hoc grid',passed,'with extra margin',choices,'selected',chosen,flush=True)
    p=changed(chosen)
    states={(r,a):freeze(p,r,a) for r in RADII for a in LOADS}
    tests={}
    configs=[('standard',20,.005,0.,1.),('refined',20,.0025,0.,1.),
        ('offset',20,.005,.5,1.),('long',60,.005,0.,1.),
        ('slower',20,.005,0.,.75),('faster',20,.005,0.,1.25)]
    for name,dur,dt,phase,factor in configs:tests[name]=panel(states,dur,dt,phase,workers,factor)
    gap_step=max(abs(a-b) for a,b in zip(tests['standard']['atp']['late'],tests['refined']['atp']['late']))
    checks=crosschecks(p)
    write('energy_bridge',dict(tier=2,protocol=dict(post_hoc=True,screen_dt_ms=.01,
        screen_duration_s=20,added_reserve=RESERVE,threshold=.75,radii_nm=RADII,load_nM=LOADS,
        atp_order=[[r,a] for r,a in states],rule='largest tested mobility meeting reduced suite and reserve'),
        grid=rows,passes_narrow=passed,narrow_n=len(passed),candidates=choices,chosen=chosen,
        second_vector=as_dict('P',p),replays=tests,max_step_effect_mM=gap_step,further=checks))
    budget()

if __name__=='__main__':main()

