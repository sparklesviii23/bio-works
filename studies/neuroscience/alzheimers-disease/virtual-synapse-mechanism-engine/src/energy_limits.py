"""Tier 2. Finite-input stress grid and a cross-scale ATP difference identity."""
from concurrent.futures import ThreadPoolExecutor
from itertools import product
import math,os
import numpy as np
from .engine import S,P,M,links
from .energy_bridge import changed
from .periodic import simulate,freeze,kernel,score,RADII,LOADS
from .io import write,budget,read

RATES=[.75,1.,1.25]
DURATION=20
STEP=.01

def flux_gap(frozen,r):
    """ATP + PCr gives a differential decomposition of the fast vs slow gap.

    All terms in mM after division by the neck exchange coefficient (1/s).
    Use the actual midpoint current ledger. No equilibrium is assumed.
    """
    s,m,p=frozen
    k=p[P['diff']]*math.pi*m[M['radius']]**2/(m[M['length']]*m[M['volume']])
    x,y=r['slow'],r['late']
    made=(y['synth_mM_s']-x['synth_mM_s'])/k
    cost=(x['hydro_mM_s']-y['hydro_mM_s'])/k
    storage=-(y['dATP_mM_s']+y['dPCr_mM_s'])/k
    delta=y['ATP_mM']-x['ATP_mM']
    return dict(conductance_s=k,change=delta,production=made,avoided_usage=cost,
        storage=storage,error=abs(delta-made-cost-storage),
        slow_mM=x['ATP_mM'],fast_mM=y['ATP_mM'])

def details(frozen,spike,release,step=STEP,phase=0.,duration=DURATION):
    s=frozen[0]
    return simulate(frozen,duration_s=duration,dt_ms=step,phase=phase,
        e_hz=s[S['eRate']]*spike,release_hz=s[S['release']]*release)

def screen(ds,workers):
    states={(d,r,a):freeze(changed(d),r,a) for d,r,a in product(ds,RADII,LOADS)}
    jobs=list(product(ds,RATES,RATES,RADII,LOADS))
    def one(j):
        d,e,b,r,a=j
        frozen=states[d,r,a]
        data=details(frozen,e,b)
        return data,flux_gap(frozen,data)
    result=[]
    worst=0.;drift=0.;rows={};balance={}
    with ThreadPoolExecutor(workers) as pool:
        for i,(job,(data,flux)) in enumerate(zip(jobs,pool.map(one,jobs))):
            d,e,b,r,a=job
            worst=max(worst,flux['error'])
            drift=max(drift,max(data['residuals'].values()))
            rows[r,a]=data
            if r==19 and e==b==1.:balance.setdefault(str(d),{})[str(a)]=flux
            if len(rows)==len(RADII)*len(LOADS):
                v=score(rows,'late')
                result.append([d,e,b,v['narrow_pump'],v['narrow_flip'],v['wide_min'],
                        v['slope_ratio'],int(v['all_pass'])])
                rows={}
            if (i+1)%72==0:print('Mobility stress',i+1,'of',len(jobs),flush=True)
    by_diff={}
    for d in ds:
        group=[v for v in result if v[0]==d]
        by_diff[str(d)]=dict(passed=sum(q[-1] for q in group),n=len(group),
           max_pump=max(q[3] for q in group),max_flip=max(q[4] for q in group),
           min_wide=min(q[5] for q in group),min_slope=min(q[6] for q in group))
    return dict(rows=result,by_diff=by_diff,flux=balance,max_identity_error=worst,max_drift=drift)

def main():
    data=read('energy_bridge')
    ds=data['passes_narrow']+[95]
    workers=max(1,int(os.environ.get('SLICE_JOBS','6')))
    kernel();links()
    res=screen(ds,workers)
    robust=[int(d) for d,v in res['by_diff'].items() if v['passed']==v['n']]
    print('All nine schedules',robust,'maximum identity error',res['max_identity_error'],flush=True)
    # Post hoc numerical verification on the highest available mobility.
    tests=[]
    if robust:
        d=max(robust)
        states={(r,a):freeze(changed(d),r,a) for r,a in product(RADII,LOADS)}
        jobs=list(product(RATES,RATES,RADII,LOADS))
        def verify(job):
            u,v,r,a=job
            return details(states[r,a],u,v,.005,.5,40.)
        with ThreadPoolExecutor(workers) as pool:
            rows={}
            for job,data in zip(jobs,pool.map(verify,jobs)):
                u,v,r,a=job
                rows[r,a]=data
                if len(rows)==len(RADII)*len(LOADS):
                    t=score(rows)
                    tests.append([d,u,v,t['narrow_pump'],t['narrow_flip'],t['wide_min'],t['slope_ratio'],int(t['all_pass'])])
                    rows={}
                    print('Longer drive',d,u,v,t['passed'],flush=True)
    assert res['max_identity_error']<1e-10
    write('energy_limits',dict(tier=2,protocol=dict(rates=RATES,duration_s=DURATION,dt_ms=STEP,
        test_dt_ms=.005,test_phase=.5,test_duration_s=40,case_count=len(res['rows']),
        combinations=len(RATES)**2,untreated_nM=0,stressed_nM=200,
        columns=['diff','relative_E','relative_release','pump','flip','wide_min','slope','all']),
        all_pass=robust,all_pass_count=len(robust),verification=tests,verified=sum(r[-1] for r in tests),
        **res))
    budget()

if __name__=='__main__':main()

