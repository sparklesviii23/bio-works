"""Observed charts, within-person changes and estimated moment families.

No subject-specific PK, noiseless baseline slope or mechanism indicator is
used by the scoring algorithm. Time alignment uses recorded dates. The
first visit is required. Later unavailable changes contribute zero.
"""
from __future__ import annotations
from dataclasses import dataclass
import numpy as np
from scipy.special import ndtr
from .config import START,DIGITAL,CDR,SENSOR,GAIN,DECLINE,SIGMA,rng
from .biology import State,Exposure

def ar(t,seed,part,decay=18.,prop=.50):
    """Continuous-time correlation with additional independent visit error."""
    if np.any(np.diff(t,axis=1)<0):
        idx=np.argsort(t,axis=1,kind="stable")
        vals=ar(np.take_along_axis(t,idx,axis=1),seed,part,decay,prop)
        return np.take_along_axis(vals,np.argsort(idx,axis=1),axis=1)
    gen=rng(seed,part)
    shape=t.shape
    a=np.exp(-np.diff(t.astype(float),axis=1)/decay)
    if np.max(a)>1+1e-10:raise ValueError('unsorted measurement times')
    # innovation order patient, visit. White component is separable.
    v=gen.normal(size=shape)
    z=np.sqrt(np.maximum(0,1-a*a))
    for j in range(1,shape[1]):
        v[:,j]=a[:,j-1]*v[:,j-1]+z[:,j-1]*v[:,j]
    return np.sqrt(prop)*v+np.sqrt(1-prop)*gen.normal(size=shape)

def round_score(x):
    return np.clip(.5*np.floor(2*x+.5),0,18)

def mean_score(u,sigma):
    """Exact E[round_to_half(clip(N(u,sigma^2),0,18))]."""
    m=np.zeros_like(u,dtype=float)
    for k in range(36):m+=ndtr((u-(k+.5)*.5)/sigma)
    return .5*m

def diff(x,available):
    return (x[:,1:]-x[:,0:1])*available[:,1:]

def obs(a,day):
    return a[day-START,np.arange(len(day))[:,None]].astype(float)

def rotation(days,drift=True):
    """Map two raw channel differences onto within-patient linear contrasts.
    A basis for removal of a linear term, when enabled, is applied downstream.
    """
    t=np.asarray(days,dtype=float)
    return (t[1:]-t[0])/max(1,t[-1]-t[0])

@dataclass
class Panel:
    name:str
    days:np.ndarray
    date:np.ndarray
    seen:np.ndarray
    base:np.ndarray
    white:np.ndarray
    adjustment:np.ndarray
    sensitivity:np.ndarray
    unit:float
    # additive offsets in the original outcome units, before registration
    def changes(self,sign=1.):
        a=sign*self.base+self.adjustment
        return diff(a,self.seen),diff(self.white*sign,self.seen)


def panel(e:Exposure,days,name):
    days=np.array(days,dtype=int)
    p=e.p
    s=e.sc
    index={'cdr':3,'digital':4,'marker':5}[name]
    gen=rng(p.seed,index)
    n=p.n
    m=len(days)
    # Clinical visits allow +/-8 days. Dense acquisitions are event-timed.
    # Preserve order when a wide timing offset affects a dense recording block.
    width=8 if name=='cdr' else s.jitter
    if width and (width==1 or min(np.diff(days))>2*width):
        delta=np.rint(gen.triangular(-width,0,width,(n,m))).astype(int)
    elif width:
        delta=np.rint(gen.triangular(-width,0,width,(n,1))).astype(int)
    else:delta=0
    t=days[None,:]+np.zeros((n,1),int)+delta
    assert t.min()>=START and (t.max()-START)<len(e.schedule.pulses) 
    if np.min(np.diff(days))>=3:assert np.all(np.diff(t)>0)
    # Dropout is shared across modalities. Isolated missed measurements differ.
    seen=(t<e.schedule.exit[:,None])&(gen.random((n,m))>=s.miss)
    seen[:,0]=True
    elapsed=t+.5
    noise=p.variability[:,None]
    if name=='marker':
        b=p.marker_offset[:,None]+p.drift[:,None]*elapsed*.0005+s.marker_drift*(elapsed/180)
        nu=ar(t,p.seed,7,3.8,.40)*noise
        return Panel(name,days,t,seen,b,nu,np.zeros_like(b),p.sensor_gain[:,None],SENSOR)
    # Realized background progression includes random patient trends. The
    # classifier removes a population trend only. Higher raw CDR means worse.
    slope=p.decline-GAIN*p.response-s.drift/546.
    severity=p.baseline[:,None]+slope[:,None]*elapsed
    adjust=(DECLINE-GAIN)*elapsed
    if name=='cdr':
        nu=ar(t,p.seed,8,28,.32)*noise
        return Panel(name,days,t,seen,severity,nu,adjust,p.response[:,None]*GAIN,CDR)
    # Familiarization depends on time since a standardized pre-study run-in.
    learn=-np.expm1(-(elapsed-START)/21.)
    digital=-severity+p.digital_offset[:,None]+p.practice[:,None]*learn
    nu=ar(t,p.seed,9,16,.47)*noise
    return Panel(name,days,t,seen,digital,nu,adjust-.10*learn,p.response[:,None]*GAIN,DIGITAL)

def panels(e:Exposure,days,design):
    if design=='D1':return [panel(e,days,'cdr')]
    if design in ('D2','D3'):return [panel(e,days,'digital')]
    if design=='D4':return [panel(e,days,'digital'),panel(e,days,'marker')]
    if design=='rapid':return [panel(e,days,'marker')]
    raise ValueError(design)


@dataclass
class Sample:
    days:np.ndarray
    nchan:int
    base:np.ndarray          # N by d, centered response under no perturbation
    signal:np.ndarray        # 3 by N by d per unit of (1-residual)
    fixed:np.ndarray         # fixed error, e.g. digital channel with rapid pair
    scaled:np.ndarray        # errors per unit of noise on the varied channel
    raw:tuple|None           # exact quantized validation retains the raw panel and signal
    def noisy(self,sigma,residual,exact=True):
        if exact and self.raw is not None:
            b,g=self.raw
            a=b.base+sigma*b.white
            return np.stack([diff(-round_score(a-(1-residual)*x)+b.adjustment,b.seen) for x in g])
        return self.base+self.fixed+sigma*self.scaled+(1-residual)*self.signal

def measure(state:State,view,*,lag=None):
    e=state.e
    raw=[]
    for panel0 in view:
        p=panel0
        marker=p.name=='marker'
        y=state.read_sensor(lag) if marker else (state.integralA,None,state.integralC)
        # Keep raw values until after visit alignment. A separate baseline
        # measurement is used for each channel, including the rapid probe.
        m=p.seen
        g=np.stack([obs(x,p.date)*p.sensitivity if x is not None else
                     np.zeros_like(p.base) for x in y])
        raw.append(g)
    return raw

def assemble(state:State,view,*,lag=None):
    raw=measure(state,view,lag=lag)
    s=state.e.sc
    p=state.e.p
    m=len(view)
    blocks=[]
    for j,(g,b) in enumerate(zip(raw,view)):
        if b.name=='cdr':
            # Integrate the exact marginal rounding operator over Gaussian
            # visit noise. This prevents a 0.001-point difference from being
            # estimated by counting a handful of half-point threshold hits.
            sd=CDR*p.variability[:,None]
            base_mean=mean_score(b.base,sd)
            baseline=diff(-base_mean+b.adjustment,b.seen)
            effects=np.stack([diff(base_mean-mean_score(b.base-x,sd),b.seen) for x in g])
            base_raw=b.base+CDR*b.white
            fixed=diff(-round_score(base_raw)+base_raw,b.seen)
            error=diff(-b.white,b.seen)
            return Sample(b.days,m,baseline,effects,fixed,error,(b,g))
        base,white=b.changes()
        eff=np.stack([diff(x,b.seen) for x in g])
        fixed=(b.unit*white if j<m-1 else np.zeros_like(white))
        var=(white if j==m-1 else np.zeros_like(white))
        blocks.append((base,eff,fixed,var))
    out=[np.concatenate(v,axis=-1) for v in zip(*blocks)]
    return Sample(view[0].days,m,*out,None)

