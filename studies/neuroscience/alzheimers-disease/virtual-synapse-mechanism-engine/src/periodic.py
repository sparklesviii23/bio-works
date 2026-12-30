"""Tier 2. Compare C7's steady ATP closure with the resolved current equations.

The input rates come from a single frozen slow state. Each release adds a full
packet to the extant cleft pool. One command per expected excitatory spike
drives the parent cell. All fast states including ATP, sodium, creatine, ER and
mitochondrial variables evolve between events. This is a mixed-timescale
stress test with prescribed event timing, not a fully coupled 72 h simulation.
"""
from __future__ import annotations
from concurrent.futures import ThreadPoolExecutor
from functools import lru_cache
import ctypes as ct
import math
import os

import numpy as np
from scipy.integrate import solve_ivp

from .engine import S, F, D, P, contact, controls, run, links
from .experiments import probe_drive, probe_initial
from .locked import selected
from .native import V, compile_code, source, ptr
from .units import PARTICLES
from .io import ROOT, budget, write, read
from .empirical_constraints import CRITERIA

RADII=(19,24,50,55)
LOADS=(0,200)
HOURS=72.
LENGTH=.85
STEP=.005
SECONDS=20.
AMPLITUDE=14.
WIDTH=3.
PACKET=3000.
SCHEDULE=.005
DRIFT_NAMES=('head_fC','dendrite_fC','pv_fC','total_charge_fC','ion_fC','calcium_uM_um3',
    'sodium_uM_um3','glutamate_uM_um3','astrocyte_uM_um3','adenylate_mM','creatine_mM',
    'PCr_mM','ATP_mM')
OBS=('ATP_mM','pump','flip','Ca_uM','Na_mM','potential_mV','ROS','ER_uM','matrix_uM')
FLUX=('hydro','synth','neck','ck','dATP','dPCr')


@lru_cache(maxsize=1)
def kernel():
    obj=compile_code(source()+'\n'+(ROOT/'src/periodic.inc').read_text())
    obj.replay_current.restype=ct.c_int
    obj.replay_current.argtypes=[V,V,ct.c_double]+[ct.c_int]*5+[ct.c_double]*3+[V,V]
    return obj


def freeze(p=None,radius_nm=19,level_nM=200,*,length_um=LENGTH,hours=HOURS,table=None):
    """Return one slow snapshot, its geometry and the parameter vector."""
    if p is None:p=selected()
    if not all(math.isfinite(x) for x in (radius_nm,length_um,hours,level_nM)):
        raise ValueError('Nonfinite slow input')
    if min(radius_nm,length_um)<=0 or min(hours,level_nM)<0:raise ValueError('Invalid slow input')
    m=contact(radius=radius_nm/1000.,length=length_um)
    x=run(m[None],controls(level_nM),p,hours,.05,table=table)[0]
    if x[S['lost']]:raise ValueError('Removed contact has no electrical probe')
    return x,m,p


def _clock(dt_ms,duration_s,phase,e_hz,release_hz):
    # Hold pulse and packet edges fixed under time refinement. The default
    # period uses the nearest multiple of 5 microseconds, so no cumulative
    # difference in the event sequence contributes to a half-step comparison.
    if min(dt_ms,duration_s,e_hz,release_hz)<=0 or not 0<=phase<1:
        raise ValueError('Positive rates, duration and time step, with 0 <= phase < 1')
    tick=max(SCHEDULE,dt_ms)
    if dt_ms>.01 or abs(round(tick/dt_ms)*dt_ms-tick)>1.e-12:
        raise ValueError('Time step must evenly subdivide the event grid')
    def exact(milliseconds):
        n=round(milliseconds/dt_ms)
        if abs(n*dt_ms-milliseconds)>1.e-8 or not 1<=n<2**31:
            raise ValueError('Time is not a representable number of steps')
        return n
    nt=4*exact(duration_s*250.)
    if nt>=2**31:raise ValueError('Too many steps')
    def period(hz):return exact(round(1000./(hz*tick))*tick)
    ap=period(e_hz)
    packet=period(release_hz)
    offset=round(phase*ap*dt_ms/tick)*round(tick/dt_ms)
    return nt,ap,packet,offset,exact(WIDTH)


def _inputs(frozen,dt_ms,duration_s,phase,e_hz=None,release_hz=None):
    x,m,p=frozen
    d=probe_drive(x,m,p)
    y=probe_initial(x,True)
    y[F['glu']]=0.
    clock=_clock(dt_ms,duration_s,phase,
             x[S['eRate']] if e_hz is None else e_hz,
             x[S['release']] if release_hz is None else release_hz)
    return d,y,clock


def _summary(parts,duration):
    # Midpoint quadrature for exposures, exact incremental ledgers for flux.
    means=dict(zip(OBS,map(float,parts[:,:9].mean(axis=0))))
    sums=parts.sum(axis=0)
    rates={k+'_mM_s':float(v/duration) for k,v in zip(FLUX,sums[14:])}
    return dict(**means,**rates,ATP_min_mM=float(min(parts[:,9])),ATP_max_mM=float(max(parts[:,10])),
        packets=int(sums[11]),commands=int(sums[12]),spikes=int(sums[13]),
        storage_error_mM=abs(float(sums[15]+sums[16]-sums[14]-sums[18]-sums[19])))


def _slow(frozen):
    x,m,p=frozen
    v=lambda k:float(x[S[k]])
    return dict(ATP_mM=v('atp'),pump=v('pump'),flip=v('flipDrive'),Ca_uM=v('ca'),
         hydro_mM_s=v('ATPdemand'),synth_mM_s=v('ATPmade'),neck_mM_s=v('ATPneck'),
         potential_mV=v('psi'),ROS=v('ros'),E_Hz=v('eRate'),release_Hz=v('release'),
         slow_balance_mM_s=v('balance'))


def _run(frozen,duration_s,dt_ms,phase,amplitude,packet,e_hz=None,release_hz=None):
    x,m,p=frozen
    d,y,clock=_inputs(frozen,dt_ms,duration_s,phase,e_hz,release_hz)
    out=np.zeros((4,20))
    drifts=np.zeros(13)
    if not math.isfinite(amplitude+packet) or packet<0:raise ValueError('Command or release')
    result=kernel().replay_current(ptr(y),ptr(d),dt_ms,*clock,amplitude,packet*1000./PARTICLES,
                                 p[P['isoformA']],ptr(out),ptr(drifts))
    if result:raise ArithmeticError({-1:'pulse schedule',-2:'nonfinite state',-3:'gate outside unit interval',
                                     -4:'negative concentration or potential'}[result])
    if not np.isfinite(out).all():raise ArithmeticError('Nonfinite time average')
    early=_summary(out[1:2],duration_s/4)
    late=_summary(out[2:],duration_s/2)
    if max(*drifts,early['storage_error_mM'],late['storage_error_mM'])>=1.e-10:
        raise ArithmeticError(('Periodic replay drift',drifts))
    return dict(early=early,late=late,final_quarter_ATP_mM=float(out[3,0]),
        residuals=dict(zip(DRIFT_NAMES,map(float,drifts))),
        period_ms=clock[1]*dt_ms,packet_ms=clock[2]*dt_ms,offset_ms=clock[3]*dt_ms),y


def simulate(frozen,*,duration_s=SECONDS,dt_ms=STEP,phase=0.,amplitude=AMPLITUDE,
             packet=PACKET,e_hz=None,release_hz=None):
    """Replay a freeze() result. Phase is the initial packet delay in spike periods.

    The 'early' and 'late' summaries span the second quarter and second half.
    For 20 seconds these are the final halves of the 10 and 20 second runs.
    Fluxes are mM/s. Spike counts and packet counts refer to each window only.
    """
    summary,_=_run(frozen,duration_s,dt_ms,phase,amplitude,packet,e_hz,release_hz)
    return dict(slow=_slow(frozen),**summary)


def replay(p=None,radius_nm=19,level_nM=200,*,length_um=LENGTH,hours=HOURS,table=None,**kwargs):
    """Single-setting API. Use table=links() to share the impulse calculation."""
    return simulate(freeze(p,radius_nm,level_nM,length_um=length_um,hours=hours,table=table),**kwargs)


def score(pairs,window='late'):
    """Four C7 tests. Pairs maps (radius in nm, dose in nM) to replay() outputs."""
    y=[pairs[r,200][window] for r in RADII]
    b=[pairs[r,0][window] for r in RADII]
    pump=[a['pump']/z['pump'] for a,z in zip(y,b)]
    flip=[a['flip']/z['flip'] for a,z in zip(y,b)]
    a=[t['ATP_mM'] for t in y]
    slope=abs(a[1]-a[0])/max(1.e-9,abs(a[3]-a[2]))
    values=dict(narrow_pump=pump[0],narrow_flip=flip[0],wide_min=min(pump[2],flip[2]),slope_ratio=slope)
    margins={k:(values[k]-target)*(1 if op=='>=' else -1) for k,op,target,scale in CRITERIA[6]}
    return dict(**values,pump_ratios=pump,flip_ratios=flip,margins=margins,
                passed=sum(q>=0 for q in margins.values()),all_pass=all(q>=0 for q in margins.values()))


def validate(frozen,duration_s=1.6):
    """Stop independent adaptive integrations at each pulse and packet edge.

    Integrate deviations on each segment for stable numerical differentiation
    of long-running charge and matter ledgers. Only final values are compared.
    """
    dt=STEP/2
    _,end=_run(frozen,duration_s,dt,0.,AMPLITUDE,PACKET)
    d,y0,clock=_inputs(frozen,dt,duration_s,0.)
    nt,ap,delay,offset,width=clock
    releases=set(range(offset,nt,delay))
    pulses=set(range(0,nt,ap))
    cuts=sorted(releases|pulses|set(range(width,nt,ap))|{nt})
    report=dict(duration_s=duration_s,packets=len(releases),commands=len(pulses),
                final_ATP_mM=end[F['atp']],methods={})
    # Reuse the original production fast RHS, never the periodic stepper.
    from .native import library
    fun=library().fast_rhs
    dp=ptr(d)
    for method in ('BDF','Radau'):
        y=y0.copy()
        for start,stop in zip(cuts,cuts[1:]):
            if start in releases:y[F['glu']]+=PACKET*1000./PARTICLES
            d[D['pulse']]=AMPLITUDE if start%ap<width else 0.
            def rhs(t,delta):
                z=np.empty_like(y)
                fun(ptr(y+delta),dp,ptr(z))
                return z
            span=(stop-start)*dt
            sol=solve_ivp(rhs,(0.,span),np.zeros_like(y),method=method,rtol=3.e-9,atol=3.e-11,
                          max_step=1.,t_eval=[span])
            assert sol.success
            y+=sol.y[:,-1]
        assert np.isfinite(y).all()
        def gap(*names):
            return float(max(abs(y[F[k]]-end[F[k]]) for k in names))
        report['methods'][method]=dict(ATP_mM=float(y[F['atp']]),ATP_error_mM=gap('atp'),
               max_fuel_error_mM=gap('atp','adp','pcr','cr','hydro','synth','exchange','ck'),
               max_voltage_error_mV=gap('vh','vd','vp'),bulk_error_uM=gap('bulk'))
    return report


def _case_name(key):
    return str(key[0])+'_'+str(key[1])


def _ensemble(inputs,dt_ms,phase,workers):
    kernel()
    keys=list(inputs)
    def one(key):
        return simulate(inputs[key],dt_ms=dt_ms,phase=phase)
    with ThreadPoolExecutor(max_workers=workers) as pool:
        pairs=dict(zip(keys,pool.map(one,keys)))
    scores={name:score(pairs,name) for name in ('early','late')}
    drifts={k:max(q['residuals'][k] for q in pairs.values()) for k in DRIFT_NAMES}
    drifts['storage_mM']=max(q[t]['storage_error_mM'] for t in ('early','late') for q in pairs.values())
    def extremes(k,fmt):
        return max(abs(fmt(q,k)) for q in pairs.values())
    gaps={k:extremes(k,lambda q,t:q['late'][t]-q['slow'][t])
          for k in ('ATP_mM','pump','flip','hydro_mM_s','synth_mM_s','neck_mM_s','Ca_uM')}
    duration_gap={k:extremes(k,lambda q,t:q['late'][t]-q['early'][t])
                  for k in ('ATP_mM','pump','flip','Ca_uM')}
    mismatches=[]
    for key,value in pairs.items():
        for window in ('early','late'):
            item=value[window]
            if item['commands']!=item['spikes']:
                mismatches.append([_case_name(key),window,item['commands'],item['spikes']])
    digest=dict(dt_ms=dt_ms,release_offset_spike_periods=phase,scores=scores,
        max_residuals=drifts,max_fast_vs_slow=gaps,max_early_vs_late=duration_gap,
        rate_count_mismatches=mismatches,max_drift=max(drifts.values()),
        max_ATP_last_quarter_gap_mM=max(2*abs(q['final_quarter_ATP_mM']-q['late']['ATP_mM'])
                                       for q in pairs.values()),
        cases={_case_name(k):{a:b for a,b in q.items() if a not in ('slow','residuals')} for k,q in pairs.items()})
    return digest


def compare_panels(a,b):
    keys=a['cases'].keys()
    assert keys==b['cases'].keys()
    rows=[(a['cases'][k][t],b['cases'][k][t]) for k in keys for t in ('early','late')]
    compare={f:max(abs(x[f]-y[f]) for x,y in rows)
             for f in ('ATP_mM','pump','flip','hydro_mM_s','synth_mM_s','Ca_uM','spikes','packets')}
    compare['pass_changes']=sum((a['scores'][t]['margins'][k]>=0)!=(b['scores'][t]['margins'][k]>=0)
                            for t in ('early','late') for k in a['scores'][t]['margins'])
    return compare


def main():
    p=selected()
    table=links()
    workers=max(1,min(8,int(os.environ.get('SLICE_JOBS','6'))))
    states={(r,a):freeze(p,r,a,table=table) for r in RADII for a in LOADS}
    slow={k:dict(slow=_slow(v)) for k,v in states.items()}
    baseline=score(slow,'slow')
    matched=read('candidate')['rows'][6]['metrics']
    slow_shift={key:baseline[key]-matched[key] for key,_,_,_ in CRITERIA[6]}
    results={}
    for name,dt,phase in [('standard',STEP,0.),('refined',STEP/2,0.),('offset',STEP,.5)]:
        group=_ensemble(states,dt,phase,workers)
        results[name]=group
        print(name,group['scores']['late'],'max residual',group['max_drift'],flush=True)
    adaptive={str(level):validate(states[19,level]) for level in LOADS}
    print('Adaptive endpoint checks',adaptive,flush=True)
    step=compare_panels(results['standard'],results['refined'])
    shift=compare_panels(results['standard'],results['offset'])
    assert step['pass_changes']==0 and step['ATP_mM']<1.e-4
    assert max(r['ATP_error_mM'] for row in adaptive.values() for r in row['methods'].values())<5.e-5
    worst=max(r['max_drift'] for r in results.values())
    assert worst<1.e-10
    protocol=dict(hours=HOURS,level_nM=LOADS,radius_nm=RADII,length_um=LENGTH,
        run_s=SECONDS,windows_s=dict(early=[SECONDS/4,SECONDS/2],late=[SECONDS/2,SECONDS]),
        schedule_ms=SCHEDULE,command_pA_pF=AMPLITUDE,width_ms=WIDTH,quantum_molecules=PACKET,
        case_key='radius_nm_level_nM',initial='Carry bulk, local Ca, ATP, psi, ROS. Reset remaining fast coordinates.',
        averaging='Midpoint time averages. Pump and flippase are ATP availability factors evaluated per step.',
        exposure='At 72 h freeze slow fields. Prescribe spike and release intervals using E and 0.11 E. No return to slow fields.',
        health='All steps finite, gates in [0,1] and unsigned inventories nonnegative within 1e-11.',
        criteria=CRITERIA[6],criteria_fields=['name','direction','threshold','residual_scale'],
        integration='Corrected midpoint on fast_rhs with implicit neck predictor and compensated increments.',
        timing='Each period rounded to nearest schedule tick. Offset is a fraction of the spike period.',
        interpretation='One event schedule per phase, finite horizons. Neither a proven equilibrium nor experimental evidence.')
    obj=dict(tier=2,protocol=protocol,slow={_case_name(k):v['slow'] for k,v in slow.items()},
        matched_slow=baseline,matched_minus_original=slow_shift,adaptive=adaptive,
        max_step_effect=step,max_phase_effect=shift,max_drift=worst,**results)
    write('periodic',obj)
    assert (ROOT/'results/periodic.json').stat().st_size<65000
    budget()


if __name__=='__main__':main()

