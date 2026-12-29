"""[IN-SILICO SIMULATION] Fast lipid gate, conserved contact states, PV/SST reserve and feedback."""
from dataclasses import dataclass,asdict,replace
import numpy as np
from scipy.stats import spearmanr
from molecular.run import ps_peak
import pandas as pd
from observations import write,OUT

@dataclass(frozen=True)
class Gear:
    amyloid: float=1.
    iso: float=1.
    direct: float=.15
    calcium: float=.8
    minutes: float=.45
    scramble: float=1.
    flip: float=1.
    receptor: float=1.
    complement: float=1.
    shield: float=0.
    brake: float=0.
    feedback: float=.22
    pv_loss: float=.32
    sst_loss: float=.11
    x_gain: float=4.
    hyper: float=.34
    pruning: float=.18
    repair: float=.042
    bias: float=.18
    symptom: float=0.
    window: float=1.
    residual_ps: float=0.
    amyloid_gain: float=.4
    tau_gain: float=.7
    intrinsic: float=.002
    duration: float=48.
    autonomous: float=0.

def policy(p,arm):
    if arm in ['untreated','sham']:return p
    if arm=='off':return replace(p,amyloid=0.)
    if arm=='block':return replace(p,receptor=0.,complement=0.)
    if arm=='TREM2_only':return replace(p,receptor=0.)
    if arm=='clear':return replace(p,amyloid=p.amyloid*(1-p.amyloid_gain))
    if arm=='select':return replace(p,shield=.85,brake=.85)
    if arm=='brake':return replace(p,brake=.85)
    if arm=='gate':return replace(p,scramble=.35*p.scramble,flip=2*p.flip)
    if arm=='local':return replace(p,calcium=.4*p.calcium)
    if arm=='combo':return policy(policy(p,'clear'),'select')
    raise ValueError(arm)
ARMS=['untreated','block','TREM2_only','clear','select','gate','local','brake','combo']
def peak(ca,minutes,scramble,flip):
    return ps_peak(ca,minutes,scramble,flip)
def simulate(p=Gear(),dt=.5,history=False,hours=48):
    """No stochastic individuals. Time in hours. Each competing exit is exponential within one step."""
    h=np.ones_like(np.array(p.amyloid,dtype=float)+p.iso)
    q=x=lost_q=lost_x=pv=sst=e=area=flux=debris=h*0.
    a=p.amyloid
    rec=[]
    for i in range(round(hours/dt)+1):
        t=i*dt
        drive=(p.direct+(1-p.direct)*p.iso)*a
        ca=p.calcium*drive*(1+p.feedback*e)
        ps=peak(ca,p.minutes,p.scramble,p.flip)
        marked=p.window*ps*ps/(ps*ps+.1**2)+(1-p.window)*p.residual_ps
        avail=h+q+x
        # The rate is excess over a normalized baseline. Silent contacts contribute only 10%.
        e=np.maximum(0,(p.x_gain*x-.90*q)/np.maximum(avail,1.e-10)+.67*pv+.33*sst+p.symptom*drive)*(1-p.brake)
        if history:
            rec.append(dict(hour=t,healthy=float(h),quiet=float(q),hyper=float(x),lost_quiet=float(lost_q),
                            lost_hyper=float(lost_x),excess=float(e),PS=float(ps),amyloid=float(a),PV=float(1-pv),SST=float(1-sst)))
        if i==round(hours/dt):break
        ext=p.amyloid*(t<p.duration)
        a=a+(1-np.exp(-dt/6))*(ext*(1+p.feedback*e/(1+e))+p.autonomous*e/(1+e)-a)
        pv=pv+(1-np.exp(-dt/16))*(p.pv_loss*e/(1+e)-pv)
        sst=sst+(1-np.exp(-dt/24))*(p.sst_loss*e/(1+e)-sst)
        # Both routes compete with recovery. PS recognition does not itself cause the initial disturbance.
        micro=.78*p.receptor+.22*p.complement
        turn=p.pruning*(1-np.exp(-max(t-15,0)/7))*micro*marked
        quiet_loss=p.intrinsic+turn*p.bias*(1-p.shield)
        hyper_loss=p.intrinsic+turn
        exits=lambda u,k:u*(-np.expm1(-dt*k))
        excite=exits(h,.026*drive*(1+p.feedback*e))
        share=np.minimum(.92,p.hyper*(1+.4*e/(1+e)))
        qexit=exits(q,quiet_loss+p.repair)
        xexit=exits(x,hyper_loss+.32*p.repair+.06*p.brake)
        lq=qexit*quiet_loss/np.maximum(quiet_loss+p.repair,1.e-14)
        lx=xexit*hyper_loss/np.maximum(hyper_loss+.32*p.repair+.06*p.brake,1.e-14)
        h=h-excite+qexit+xexit-lq-lx
        q=q+excite*(1-share)-qexit
        x=x+excite*share-xexit
        lost_q=lost_q+lq
        lost_x=lost_x+lx
        area=area+dt*e/hours
        flux=flux+dt*drive/hours
        debris=debris+dt*marked*(q+x)/hours
    result=dict(healthy=h,quiet=q,hyper=x,lost_quiet=lost_q,lost_hyper=lost_x,retained=h+q+x,excess=e,
                mean_excess=area,drive=flux,marked_load=debris,ps_peak=ps,pv=1-pv,sst=1-sst,
                tau_release=1+p.tau_gain*area,conservation=h+q+x+lost_q+lost_x-1)
    return (result,rec) if history else result

def ensemble(n=1024,seed=214):
    rng=np.random.default_rng(seed)
    ranges=dict(iso=(.35,1.3),direct=(0,.7),calcium=(.2,3),minutes=(.1,1.2),scramble=(.25,2.0),flip=(.25,2),
        feedback=(0,.65),pv_loss=(0,.7),sst_loss=(-.4,.45),x_gain=(1.5,6),hyper=(.11,.60),
        pruning=(.025,.35),repair=(.015,.09),bias=(.05,1.5),tau_gain=(0,1.6),amyloid_gain=(.12,.7),
        intrinsic=(0,.008))
    return Gear(**{k:rng.uniform(a,b,n) for k,(a,b) in ranges.items()})
def instability(p):
    # Positive-excess side of the healthy equilibrium after external drive is removed.
    # States in order: active exposure, quiet, hyperactive, PV deficit, SST deficit.
    d=p.direct+(1-p.direct)*p.iso
    e=(1-p.brake)*np.array([0.,-.9,p.x_gain,.67,.33])
    M=-np.diag([1/6,p.intrinsic+p.repair,p.intrinsic+.32*p.repair+.06*p.brake,1/16,1/24])
    M[1,0]=.026*(1-p.hyper)*d
    M[2,0]=.026*p.hyper*d
    M+=np.outer([p.autonomous/6,0,0,p.pv_loss/16,p.sst_loss/24],e)
    return np.max(np.linalg.eigvals(M).real)

def delayed_feedback():
    rows=[]
    for arm in ['untreated','block','select']:
        for beta in [0,.15,.25,.35,.40,.45,.55,.75,1,1.5]:
            p=policy(Gear(duration=1,autonomous=beta),arm)
            _,seq=simulate(p,dt=.5,history=True,hours=336)
            last=seq[-1]
            rows.append(dict(arm=arm,beta=beta,max_real_per_hour=instability(p),excess_48h=seq[96]['excess'],
                             excess_14d=last['excess'],a_14d=last['amyloid'],healthy_14d=last['healthy']))
    write('feedback_stability',rows)

def evaluate():
    delayed_feedback()
    hist=[];emp=[];ref=[]
    for name in ARMS+['off','sham']:
        out,track=simulate(policy(Gear(),name),history=True)
        ref.append(dict(arm=name,**out))
        hist.extend(dict(arm=name,**r) for r in track)
    write('circuit_trace',hist);write('circuit',ref)
    # Calibrate the event-rate conversion at masked 24 h only. All other contrasts are withheld.
    m=pd.read_csv(OUT/'mouse_activity.csv')
    v=m.groupby(['arm','hour'])['mean'].mean()
    z=pd.DataFrame(hist).set_index(['arm','hour'])
    scale=(v['masked',24]-v['masked',0])/z.loc[('block',24),'excess']
    for group,arm in [('masked','block'),('microglia','untreated'),('alone','block')]:
        for t in (24,48):
            measured=v[group,t]-v[group,0];expect=scale*z.loc[(arm,t),'excess']
            emp.append(dict(group=group,hour=t,measured_delta=measured,model_delta=expect,residual=measured-expect,
                            calibration=(group=='masked' and t==24)))
    write('mouse_holdouts',emp)
    p=ensemble()
    cases={name:simulate(policy(p,name)) for name in ARMS}
    base=cases['untreated']
    out=[];sens=[]
    for name,case in cases.items():
        err=case['conservation']
        assert np.max(np.abs(err))<1.e-11
        delta=case['healthy']-base['healthy']
        safer=(case['excess']<=base['excess']+1e-10)
        for key in ['healthy','retained','excess','lost_quiet','hyper','tau_release','mean_excess']:
            a=case[key]
            lo,mid,hi=np.percentile(a,[5,50,95])
            out.append(dict(arm=name,feature=key,lo=lo,median=mid,hi=hi,n=len(a),both=np.mean((delta>0)&safer),
                            healthy_gain=np.mean(delta>0),no_higher_activity=safer.mean()))
            for var,values in asdict(p).items():
                if np.ndim(values):
                    sens.append(dict(arm=name,feature=key,parameter=var,rho=spearmanr(values,a).statistic))
    write('circuit_uncertainty',out);write('circuit_sensitivity',sens)
    # Stress-test an alternative where masking changes activity without removing any extra contacts.
    test=[]
    for name,p in [('reference',Gear()),('no_feedback',Gear(feedback=0)),
        ('compensating_SST',Gear(sst_loss=-.45)),('activity_normal',Gear(hyper=0)),
        ('indifferent',Gear(bias=1)),('no_PS',Gear(scramble=0)),('constant_tag',Gear(window=0,residual_ps=.7)),('short_pulse',Gear(duration=1)),
        ('2N_weaker',Gear(iso=.6286551322)),('2N_equal',Gear()),('2N_stronger',Gear(iso=1.3))]:
        for arm in ['untreated','block','clear','select','gate','combo']:
            test.append(dict(scenario=name,arm=arm,**simulate(policy(p,arm))))
    write('circuit_challenges',test)
    # Equal contact survival with a readout offset yields the same 48 h *mean* contrast.
    z=pd.DataFrame(ref).set_index('arm')
    contrast=float(v['masked',48]-v['masked',0]-v['microglia',48]+v['microglia',0])
    rows=[]
    for pct in [0,.5,1.]:
        dz=pct*(z.loc['block','excess']-z.loc['untreated','excess'])
        rows.append(dict(pruning_contribution=pct,retention_gain=pct*(z.loc['block','retained']-z.loc['untreated','retained']),
            signal_effect=scale*dz,unmeasured_effect=contrast-scale*dz,total=contrast))
    write('activity_twins',rows)
    return cases
if __name__=='__main__':evaluate()
