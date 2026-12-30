"""Tier 2. Joint association and washout restrictions on residual binding.

The optical data are summaries from a specific preparation. Treat a fitted
time constant as a fractional rise for one calculation, and the complete
normalized exponential as a separate, stronger, idealization. Neither is
a measured signaling occupancy. No optical data enter the primary search.
"""
from __future__ import annotations
from functools import lru_cache
import ctypes as ct
import math
import numpy as np
from .engine import S,P,contact,controls,run,links,series
from .native import V,ptr,alternative,source,compile_code
from .locked import selected
from .pulse_order import FAST,OPTICAL,ADJUSTED,PRIMARY,PURE,SMALL,EXTRA,physics,PARTIAL,T,SEARCH_DELAY,timeline
from .ordinal_challenge import electrical
from .binding_evidence import evidence,analyze,LOSS,LOSS_SEM,T as END
from .io import write,budget
from .empirical_constraints import evaluate

H=500.
TAU=3.62
SEM=.47
AT=1.-math.exp(-1.)
MIN=8.
MAX=42.
E=0.01
# One optical observation at a fitted association time, plus one exit moment.
def limit(tau_min,m,level=H):
    lam=60./tau_min
    loss=-math.log(m)/END
    if not 0<loss<lam:raise ValueError('No finite positive single-rate identification')
    return dict(association_per_h=lam,off_per_h=loss,on_per_nM_h=(lam-loss)/level,
        ceiling_nM=level*loss/(lam-loss),tau_min=tau_min,retained=m)

def envelope(lower_kd,tau_min=TAU,level=H):
    """All sites at or above lower_kd. Concavity form when r<=1."""
    r=END/((1+level/lower_kd)*tau_min/60)
    if not 0<r<=1:raise ValueError('This form requires concavity')
    return dict(kd_nM=lower_kd,power=r,retention_max=math.exp(-r),loss_min=-math.expm1(-r))

def equivalence(m,low_kd,high_kd,tau=TAU):
    """Identical normalized rise at H and retention at END. Constant light
    output per bound site. Signal weights differ from site fractions."""
    lam=60./tau
    K=np.array([low_kd,high_kd],float)
    off=lam*K/(H+K)
    occ=H/(H+K)
    left,right=np.exp(-off*END)
    if not 0<low_kd<high_kd or not right<=m<=left:raise ValueError('Incompatible rate support')
    share=(m-right)/(left-right)
    optical=np.array([share,1.-share])
    site=optical/occ
    site/=site.sum()
    return dict(kd_nM=K,off_h=off,on_per_nM_h=off/K,site=site,signal=optical,plateau=site@occ,
           wash_at_T=optical@np.exp(-off*END),rise_at_tau=AT,
           later={str(t):dict(minimum=m**(t/END),maximum=optical@np.exp(-off*t))
               for t in (2,24,336)})

def coherent(kd,off):
    """Hold both optical parameters fixed for the full old suite."""
    p=selected();p[P['kd']]=kd
    with alternative(physics(off)):
        v,r,c=evaluate(p)
        failed=['C'+str(i+1) for i in np.flatnonzero(v)]
    return dict(kd_nM=kd,off_per_h=off,count=int((v==0.).sum()),failed=failed,
           deficits=v,details={k:c[int(k[1:])-1] for k in failed},restart=r[9])

# Two extra occupancies live in a distinct array during this challenge.
# Feed their positive weighted sum into the original single-spine step.
# Each value uses its own exact frozen-bath update. The original model is
# left unchanged. This branch is used only with a prescribed external bath.
MIX=r"""
void optical_step(double *s, const double *m,const double *u,const double *p,
 const double *z,double *o,const double *q,int n,double dt){
    double load=u[C_abeta];
    for(int i=0;i<n;i++){
        for(int j=0;j<2;j++){
            o[j]=approach(o[j],hill(load,q[j]),dt*q[j+2]*(1.0+load/q[j]));
        }
        s[S_occ]=q[4]*o[0]+q[5]*o[1];
        macro_step(s,m,u,p,z,1,dt);
    }
}
"""

@lru_cache(maxsize=1)
def mixed_library():
    code=source()
    eq='double occ=approach(s[b+S_occ],target,dt*24.0*(1.0+load/p[P_kd]));'
    assert code.count(eq)==1
    code=code.replace(eq,'(void)target; double occ=s[b+S_occ];')
    lib=compile_code(code+'\n'+MIX)
    lib.optical_step.restype=None
    lib.optical_step.argtypes=[V]*7+[ct.c_int,ct.c_double]
    return lib

def pulse(spec,pattern=PURE,dt=.000125,step=.00025,probe=True):
    high,n,on,gap=pattern
    p=selected()
    m=contact()[None]
    lib=mixed_library()
    z=links()
    ref=run(m,p=p,hours=0.)
    s=ref.copy()
    o=np.zeros(2,dtype=float)
    parameters=np.r_[spec['kd_nM'],spec['off_h'],spec['site']].astype(float)
    assert parameters.shape==(6,) and abs(parameters[4:].sum()-1.)<1.e-12
    assert np.min(parameters)>=0 and min(parameters[:4])>0
    def move(c,h,cap):
        ticks=math.ceil(h/cap-1.e-10)
        if ticks>0:
            control=controls(c)
            lib.optical_step(ptr(s),ptr(m),ptr(control),ptr(p),ptr(z),ptr(o),ptr(parameters),ticks,h/ticks)
        assert not s[0,S['lost']] and np.isfinite(s).all()
    arms=[]
    readings=[]
    for group in range(2):
        for i in range(n):
            if group==0 and i:move(0.,gap/3600.,dt)
            move(high,on/3600.,dt)
        move(0.,PARTIAL[T],step)
        arms.append(s.copy())
        readings.append(dict(gain=s[0,S['viability']]/ref[0,S['viability']],bound=s[0,S['occ']],
             relative_syn=s[0,S['syn']]/ref[0,S['syn']],pools=o.copy()))
        if group==0:move(0.,SEARCH_DELAY-PARTIAL[T],step)
    a,b=readings
    assert min(b['pools']-a['pools'])>=-1.e-12
    obj=dict(first=a,second=b,points=100.*(b['gain']-a['gain']),step_h=step,on_step_h=dt)
    if probe:
        obj['electrical']=electrical([ref,*arms],m,p)
    return obj

def identical(kd,off):
    return dict(kd_nM=np.array([kd,kd]),off_h=np.array([off,off]),site=np.array([.5,.5]))

def trials(spec):
    full=pulse(spec)
    alt=pulse(spec,SMALL)
    refined=pulse(spec,dt=.0000625,step=.000125,probe=False)
    return dict(main=full,eight=alt,refined=refined,step_change_pp=abs(refined['points']-full['points']))

def wash_design(m,within,outside):
    # Compare three prespecified alternatives at each additional minute.
    # No interpolation of the published image is used.
    minutes=np.arange(16,1441)
    def summary(v):
        return np.array([v['signal']@np.exp(-v['off_h']*q/60) for q in minutes])
    values=np.vstack([m**(minutes/15.),summary(within),summary(outside)]).T
    gap=np.min(np.diff(values,axis=1),axis=1)
    assert gap.min()>0.
    k=int(gap.argmax())
    loc=[i for i in range(len(minutes)) if minutes[i]%15==0 or i in (0,k)]
    return dict(order=['single','within','outside'],grid=[minutes[0],minutes[-1]],n=len(minutes),
                winner_min=minutes[k],values=values[k],min_gap=gap[k],radius=gap[k]/2.,
                minute_samples=[[minutes[j],*values[j],gap[j]] for j in loc])

def create():
    d=analyze()
    source=d['published']
    rapid=d['raw']['equivalent_per_h'];corrected=d['corrected']['equivalent_per_h']
    assert rapid==OPTICAL and corrected==ADJUSTED
    m=d['raw']['retained']
    main=limit(TAU,m)
    adjust=limit(TAU,d['corrected']['retained'])
    low=limit(TAU-SEM,m+LOSS_SEM);high=limit(TAU+SEM,m-LOSS_SEM)
    baseline=selected()[P['kd']]
    direct=envelope(baseline)
    near=envelope(baseline,TAU+SEM)
    within=equivalence(m,MIN,MAX)
    outside=equivalence(m,.005*H/(main['association_per_h']-.005),MAX)
    calibrations=dict(single=identical(main['ceiling_nM'],rapid),within=within,outside=outside,
                      adjusted=identical(adjust['ceiling_nM'],corrected))
    sweep={}
    for name,q in calibrations.items():
        v=trials(q)
        print(name,'binding challenge',v['main']['points'],v['eight']['points'],flush=True)
        sweep[name]=v
    suites={}
    for key,kd,k in [('raw',main['ceiling_nM'],rapid),('corrected',adjust['ceiling_nM'],corrected),
                     ('rate_only',baseline,rapid)]:
        suites[key]=coherent(kd,k)
        print('Old suite',key,suites[key]['count'],suites[key]['failed'],flush=True)
    return dict(tier=2,source=dict(tier=1,url=source['article'],doi=source['doi'],
          location='Results near Fig. 1A–G. Reported spine association fit and 15 min loss.',
          concentration_nM=H,tau_min=TAU,sem_min=SEM,source_signal='labeled puncta',
          rise_neurons=10,rise_cultures=4,washed_frap=.059,washed_frap_sem=.015,
          ligand_frap=.25,ligand_frap_sem=.02,
          note='Transcribed group summaries. Normalized rise is an idealization.'),
       protocol=dict(T_h=END,target=AT,lo_kd=MIN,hi_kd=MAX,threshold_pp=200*E,
           t_h=[2,24,336],hours_day=24,original_off_h=FAST),
       timepoint=dict(reference=direct,conservative=near,gap=m-direct['retention_max'],
          minimum_sensitivity_gap=m-LOSS_SEM-near['retention_max'],
          raw=main,corrected=adjust,low=low,high=high,
          original_rise_s=3600./(FAST*(1+H/baseline))),
       pooling=dict(unmatched_tau_min=60./(rapid*(1.+H/baseline)),replacement=(m-direct['retention_max'])/(1-direct['retention_max']),
           favorable=(m-LOSS_SEM-near['retention_max'])/(1-near['retention_max'])),
       design=wash_design(m,within,outside),
       identical_rise=calibrations,variants=sweep,suite=suites)

def main():
    write('optical_bridge',create())
    budget()

if __name__=='__main__':main()

