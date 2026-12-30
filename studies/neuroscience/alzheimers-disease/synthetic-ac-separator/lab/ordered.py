"""One-sided test of every nondecreasing instantaneous response on ordered intervals.

Only observed sensor values, bounded-error exposure reports, event times
and the calibrated time constant enter the rule in the forward experiments.
"""
from __future__ import annotations
from dataclasses import dataclass
from itertools import product
from functools import lru_cache
import numpy as np
from scipy.special import ndtr
from scipy.stats import binom
from .config import Scenario,HS,START,SENSOR,write_csv,plan,rng
from .biology import people,exposure,response,LN2
from .observations import obs,ar

TAU=.75
ERR=.10
BUDGET=(128,256,512,768,1024,1536,2048,3072,4096)
ALPHA=.005
BLOCK=16384
LOCKED=(13,4,0,2)
RANGE=range(5,24)
GAPS=(2,3,4,5,6,8,10,12)
RETURNS=((0,1),(0,2),(0,3),(0,4),(1,3),(1,4),(2,5))
PILOT_N=6144

@dataclass
class Study:
    e: object
    returned: np.ndarray
    availability: np.ndarray
    jitter: np.ndarray
    chemistry: np.ndarray
    signal: np.ndarray
    lag: float

def study(seed,n,sc=Scenario(),half=HS):
    e=exposure(people(n,seed,sc),plan('gap90'),sc)
    s=e.schedule
    j=np.flatnonzero(s.planned==90)[0]
    ret=s.delivered[j]
    g=rng(seed,612)
    avail=(g.random((n,4))>=sc.miss)&(~s.skipped[j][:,None])
    jitter=np.rint(g.triangular(-1.,0.,1.,(n,4))).astype(int)
    # First return sample is triggered by the actual event. A one-day
    # pair has fixed spacing. Longer pairs allow one day of timing error.
    jitter[:,2]=0
    err=g.uniform(-1,1,(n,2))
    arr=[]
    for h in half:
        a,_,c=response(e,h).read_sensor()
        if sc.hidden_delay:assert np.array_equal(a,c)
        arr.append(a.copy())
    # One shared C for ordinary instantaneous curves. Under the alias
    # challenge each speed's C instead has to be read from its own A.
    arr.append(c.copy())
    return Study(e,ret,avail,jitter,err,np.stack(arr),sc.sensor_lag)

def intervals(a,design):
    s,g,b,c=design
    t=a.jitter+np.array([s,s+g,b,c])
    if g==2:t[:,1]=s+g
    if c-b==1:t[:,3]=c
    t[:,2:]+=a.returned[:,None]
    return t

def coeff(t,lag):
    g=t[:,[1,3]]-t[:,[0,2]]
    assert np.min(g)>0
    r=1./np.expm1(g*LN2/lag) if lag else np.zeros_like(g,dtype=float)
    a,c=r.T
    return np.stack((a,-1-a,-c,1+c),axis=1)

def screen_dates(a,t,err=ERR,assume=None):
    if assume is None:assume=err
    ok=a.availability.all(1)&(t[:,-1]<a.e.schedule.exit)
    # A probe of the falling concentration near the beginning of the early
    # interval and the end of the return interval bounds every midpoint.
    c=obs(a.e.conc[a.e.loc::len(a.e.dt)],t[:,[0,3]])
    measured=c*(1+err*a.chemistry)
    order=measured[:,1]*(1-assume)>=measured[:,0]*(1+assume)
    if assume>=err:assert (c[ok&order,1]>=c[ok&order,0]).all()
    return ok&order

def signals(a,t,w):
    i=np.arange(len(t))[:,None]
    y=a.signal[:,t-START,i].astype(float)
    return (np.einsum('hnk,nk->hn',y,w)*(1-a.e.sc.residual)*a.e.p.sensor_gain)

def noise_sd(a,t,w):
    # The design criterion integrates over visit noise and random slow drift.
    out=np.sum(w*w,axis=1)
    for i in range(3):
        for j in range(i+1,4):
            out+=.8*w[:,i]*w[:,j]*np.exp(-abs(t[:,j]-t[:,i])/3.8)
    return np.sqrt(out*(SENSOR*a.e.p.variability)**2+(.0005*(t*w).sum(1))**2)

def search():
    a=study(130000,PILOT_N)
    r=[]
    for d,g,(s,t0) in product(RANGE,GAPS,RETURNS):
        design=(d,g,s,t0)
        t=intervals(a,design)
        ok=screen_dates(a,t)
        w=coeff(t,TAU)
        delta=signals(a,t,w)
        assert delta[-1,ok].min()>=-1.e-6
        noise=noise_sd(a,t,w)
        z=delta[:,ok]/noise[ok]
        z[:-1]*=-1
        p=ndtr(z).mean(1)
        J=np.sqrt(ok.mean())*(2*min(p)-1)
        r.append(dict(start=d,duration=g,return_begin=s,return_end=t0,
                n=a.e.p.n,eligible=int(ok.sum()),yield_fraction=ok.mean(),
                objective=J,**{'pneg_A_'+str(h):v for h,v in zip(HS,p[:-1])},
                ppos_C=p[-1]))
    r=sorted(r,key=lambda q:-q['objective'])
    write_csv('order_search',r)
    x=r[0]
    design=tuple(x[k] for k in ('start','duration','return_begin','return_end'))
    print('Ordered intervals',len(r),'calendars',design,'criterion',round(x['objective'],5),flush=True)
    return design



def envelope(y,t,lower,upper):
    """Bounds valid even for different calibrated lags on the two intervals."""
    assert 0<=lower<=upper
    # Shape of y ends in (person,visit), optional leading axes are classes.
    if lower==upper:
        z=(coeff(t,lower)*y).sum(-1)
        return z,z
    lo=coeff(t,lower)[:,[0,3]].copy()
    hi=coeff(t,upper)[:,[0,3]].copy()
    lo[:,1]-=1
    hi[:,1]-=1
    d=y[...,[0,3]]-y[...,[1,2]]
    base=y[...,3]-y[...,1]
    return (base+np.minimum(d*lo,d*hi).sum(-1),
            base+np.maximum(d*lo,d*hi).sum(-1))

def records(a,design=LOCKED):
    t=intervals(a,design)
    p=a.e.p
    s=a.e.sc
    noise=SENSOR*p.variability[:,None]*ar(t,p.seed,761,3.8,.40)
    offset=p.marker_offset[:,None]+.0005*p.drift[:,None]*(t+.5)
    drift=s.marker_drift*(t+.5)/180
    base=offset+noise+drift
    i=np.arange(p.n)[:,None]
    direct=a.signal[:,t-START,i].astype(float)
    y=(1-s.residual)*p.sensor_gain[:,None]*direct+base
    return t,y,base

def features(a,design=LOCKED,lower=TAU,upper=TAU,err=ERR):
    t,y,b=records(a,design)
    ok=screen_dates(a,t,err)
    shifts=signals(a,t,coeff(t,a.lag))
    if not a.e.sc.hidden_delay:assert shifts[-1,ok].min()>=-1.e-6
    low,high=envelope(np.concatenate([y,b[None]],axis=0),t,lower,upper)
    signs=(high<0).astype(np.int8)-(low>0).astype(np.int8)
    return signs*ok,ok,shifts

@lru_cache(maxsize=32)
def cuts(n):
    # Smallest k for which P(Bin(m,.5) >= k) <= ALPHA, for all m=0..n.
    m=np.arange(n+1)
    k=1+binom.isf(ALPHA,m,.5).astype(int)
    assert np.all(binom.sf(k-1,m,.5)<=ALPHA+1e-14)
    assert np.all(binom.sf(k-2,m,.5)>ALPHA-1e-14)
    return k

def classify(signs,ok,n):
    # For A, B and C respectively select A if negative, C if positive.
    # The middle outcome means that neither direction met the sign threshold.
    m=len(ok)//n
    eligible=ok[:m*n].reshape(m,n).sum(-1)
    z=signs[:,:m*n].reshape(len(signs),m,n)
    kp=(z<0).sum(-1);kn=(z>0).sum(-1)
    assert np.all(kp+kn<=eligible)
    k=cuts(n)[eligible]
    assert np.all(k*2>eligible)
    # Row order A(h), C, B. Binary ties count as half.
    result=(kp>=k).astype(int)-(kn>=k).astype(int)
    margin=kn-kp
    return result,margin,eligible

def stats(signs,ok,delta,n,scene,confirm=False):
    from .metrics import auc_pos
    from scipy.special import betaincinv
    pred,margin,m=classify(signs,ok,n)
    out=[]
    for i,h in enumerate(HS):
        ci=i if scene=='response_copies_A' else -2
        a,b,c=pred[[i,-1,ci]]
        na,nb,nc=margin[[i,-1,ci]]
        g=len(m)
        correct=np.array([(a==-1).mean(),(b==0).mean(),(c==1).mean()])
        j=int(np.rint(correct.min()*g))
        lower=betaincinv(j,g-j+1,.05/15) if confirm and j else ''
        ac=(np.mean(na>0)+np.mean(nc<0)+.5*(np.mean(na==0)+np.mean(nc==0)))/2
        out.append(dict(scenario=scene,h_days=h,N=n,groups=g,nominal_size=ALPHA,
            mean_eligible=m.mean(),min_eligible=m.min(),p_A_negative=np.mean(signs[i,ok]>0),
            p_B_negative=np.mean(signs[-1,ok]>0),p_C_positive=np.mean(signs[ci,ok]<0),
            true_mean_A=delta[i,ok].mean(),true_mean_C=delta[i if ci==i else -1,ok].mean(),
            A_negative=correct[0],B_middle=correct[1],C_positive=correct[2],
            C_called_A=np.mean(c==-1),B_called_A=np.mean(b==-1),A_called_C=np.mean(a==1),
            ac_forced=ac,ac_auc=auc_pos(na,nc),three_pattern_accuracy=correct.mean(),
            worst_pattern_recall=correct.min(),simultaneous_min_lower=lower))
    return out

def forward():
    batches=[]
    for seed in range(130100,130356):
        a=study(seed,BLOCK)
        batches.append(features(a))
        if (seed-130099)%32==0:print('Ordered test blocks',seed-130099,'/ 256',flush=True)
    arg=[np.concatenate(q,axis=-1) for q in zip(*batches)]
    out=[]
    for n in BUDGET:out.extend(stats(*arg,n,'reference',n==1024))
    write_csv('order_confirmation',out)
    q=[r for r in out if r['N']==1024]
    print('1024, minimum pattern accuracy and lower limit',
          min(r['three_pattern_accuracy'] for r in q),min(r['simultaneous_min_lower'] for r in q),flush=True)

def stress():
    # Same cohort indices across conditions deliberately share the people.
    # An uncalibrated sensor and a time-dependent drift violate assumptions.
    from .stress import ALL
    result=[]
    tests={'reference':[('known',TAU,TAU,ERR),('band_10',.65,.85,ERR),('band_25',.50,1.,ERR),
              ('band_75',0,1.5,ERR),('accurate_exposure',TAU,TAU,0.),('wide_exposure',TAU,TAU,.25)],
        'joint':[('joint',TAU,TAU,ERR)],'two_speed':[('two_speed',TAU,TAU,ERR)],
        'four_hill':[('four_hill',TAU,TAU,ERR)],'informative':[('informative',TAU,TAU,ERR)],
        'sensor3':[('lag3_known',3.,3.,ERR),('lag3_wrong',TAU,TAU,ERR)],
        'alias':[('response_copies_A',TAU,TAU,ERR)],
        'sensor_trend':[('trend_up',TAU,TAU,ERR)],'downward':[('trend_down',TAU,TAU,ERR)]}
    for key,modes in tests.items():
        sc=ALL.get(key,(Scenario(),))[0]
        if key=='downward':sc=Scenario(marker_drift=-.30)
        bag={mode[0]:[] for mode in modes}
        for seed in range(131000,131032):
            a=study(seed,BLOCK,sc)
            for name,lo,hi,err in modes:
                bag[name].append(features(a,lower=lo,upper=hi,err=err))
        for mode,pack in bag.items():
            arrays=[np.concatenate(z,axis=-1) for z in zip(*pack)]
            for n in (256,1024,2048):
                result.extend(stats(*arrays,n,mode))
        print('Ordered robustness',key,flush=True)
    write_csv('order_stress',result)

def run():
    assert search()==LOCKED
    forward()
    stress()
if __name__=='__main__':run()
