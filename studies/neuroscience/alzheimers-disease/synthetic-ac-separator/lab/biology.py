"""Biological input, synthetic participants and mechanism responses."""
from __future__ import annotations
from dataclasses import dataclass
from math import log
import numpy as np
from .config import Scenario, Plan, START, rng, DECLINE, GAIN
LN2=log(2.)
# CL, Vcentral, Vperipheral, Q, eta_CL, eta_V1, eta_V2, correlation, reference kg
PK={'late':(.0154,3.24,2.,.00718,.349,.122,.946,.144,72.),
    'early':(.0181,3.22,2.19,.0349,.389,.140,.995,0.,73.7)}
HILL={'A':([.182127,23.207944,25.160797,161.339956],
           [9.775602692827e-6,.004767063051501,.00244515072422,.008891848949283]),
      'C':([.05,1.167861,37.68452,40.855517],
           [1.920847717629e-6,.001077411546193,.007002738932767,.002177495496117])}

@dataclass
class People:
    n:int
    seed:int
    cl:np.ndarray
    v1:np.ndarray
    v2:np.ndarray
    q:float
    kg:float
    baseline:np.ndarray
    decline:np.ndarray
    response:np.ndarray
    potency:np.ndarray
    timefactor:np.ndarray
    digital_offset:np.ndarray
    marker_offset:np.ndarray
    sensor_gain:np.ndarray
    practice:np.ndarray
    variability:np.ndarray
    dropout_risk:np.ndarray
    drift:np.ndarray

def people(n:int,seed:int,sc:Scenario)->People:
    gen=rng(seed,1)
    z=gen.normal(size=(16,n))
    cl,v1,v2,q,s1,s2,s3,r,kg=PK[sc.serum]
    # Two-compartment PK at published reference body size. Terminal half-life
    # follows from random clearances and volumes; it is not the response h.
    cl=cl*np.exp(s1*z[0]);v1=v1*np.exp(s2*(r*z[0]+np.sqrt(1-r*r)*z[1]))
    v2=v2*np.exp(s3*z[2])
    severity=z[3]
    b=np.clip(3.2+1.24*severity,.5,8.)
    slope=DECLINE+.00225*(severity*.29+np.sqrt(1-.29**2)*z[4])
    gain=np.exp(.38*z[5]-.38**2/2)
    potency=75*np.exp(.32*z[6])
    h=np.exp(.22*z[7])
    if sc.mixture:h*=np.where(z[8]>0,3.5,.24)
    return People(n,seed,cl,v1,v2,q,kg,b,slope,gain,potency,h,
        .45*z[9],.75*z[10],np.exp(.28*z[11]-.28**2/2)*gain,.10+.06*z[12],
        np.exp(.16*z[13]-.16**2),z[14],z[15])

def modes(p:People):
    x=(p.cl+p.q)/p.v1
    y=p.q/p.v2
    total=x+y;disc=np.sqrt(np.maximum(0,total**2-4*y*p.cl/p.v1))
    fast=12*(total+disc)
    slow=24*24*y*p.cl/(fast*p.v1)
    mix=(fast-24*y)/(fast-slow)
    if not ((fast>slow).all() and (slow>0).all() and (mix>=0).all() and (mix<=1).all()):
        raise ArithmeticError('unstable PK rates')
    return fast,slow,mix

@dataclass
class Schedule:
    planned:np.ndarray
    delivered:np.ndarray
    skipped:np.ndarray
    factors:np.ndarray
    exit:np.ndarray
    early:np.ndarray
    pulses:np.ndarray

def schedule(p:People,design:Plan,sc:Scenario)->Schedule:
    gen=rng(p.seed,2)
    a,size=design.pulses()
    shape=(len(a),p.n)
    # First cycle is a steady-state reference. Day zero is a known delivered
    # index pulse except under the informative early-pause attack.
    risk=np.clip(np.exp(.34*p.dropout_risk-.34**2/2),.2,2.4)
    eligible=((a>START)&(a!=0))[:,None]
    skipped=(gen.random(shape)<sc.skip*risk)*eligible
    late=(gen.random(shape)<sc.delay)*eligible
    days=a[:,None]+late*gen.integers(1,7,size=shape)
    early=np.zeros(p.n,dtype=bool)
    if sc.informative or sc.nonrestart:
        # Informative early cessation: correlated with the latent response,
        # using a single assignment shared by all three potential outcomes.
        prob=1/(1+np.exp(1.65-4*(p.response-1)))
        early=gen.random(p.n)<prob
        if sc.informative:
            # Remove the index pulse so the last nominal exposure is one
            # interval earlier. Later pulses can still occur after the gap.
            skipped|=early[None,:]&(a[:,None]==0)
        if sc.nonrestart:
            j=np.where(early,gen.integers(3,29,size=p.n),10000)
            skipped|=(a[:,None]>=j)
    drop=np.minimum(.75,sc.dropout*risk+early*.5)
    leaves=gen.random(p.n)<drop
    last=np.where(leaves,gen.integers(3,design.end+1,p.n),10000)
    pulses=np.zeros((design.end-START+11,p.n),np.float32)
    for i,t in enumerate(days):
        valid=(~skipped[i])&(t-START<len(pulses))
        pulses[t[valid]-START,np.flatnonzero(valid)]+=size[i]
    return Schedule(a,days,skipped,size,last,early,pulses)

@dataclass
class Exposure:
    p:People
    plan:Plan
    sc:Scenario
    schedule:Schedule
    dt:np.ndarray
    conc:np.ndarray
    # dimensionless centered pressure for unit modulation
    a:np.ndarray
    c:np.ndarray
    muA:np.ndarray
    muC:np.ndarray
    loc:int

def target(conc,p,nonlinear,model):
    if not nonlinear:return conc/(conc+p.potency.astype(conc.dtype))
    knots,w=HILL[model]
    result=np.zeros_like(conc)
    c3=conc**3
    for level,weight in zip(knots,w):
        result+=c3/(level**3+c3)*(weight/sum(w))
    return result

def exposure(p:People,design:Plan,sc:Scenario,sub=1,*,observed_schedule=None)->Exposure:
    """Exact rectangular one-hour infusion, two exponential modes.
    Concentrations are sampled at interval midpoints. Edges include the end
    of infusion, half-day observation and next dose slot. sub doubles or
    quadruples every subinterval without moving an observation time.
    """
    sched=schedule(p,design,sc) if observed_schedule is None else observed_schedule
    inf=1/24
    dt=np.repeat([inf,.5-inf,.5],sub)/sub
    times=np.cumsum(dt)-dt/2
    nstep=len(dt);cycle=design.cycle*nstep
    fast,slow,mix=modes(p)
    q=sched.pulses
    conc=np.zeros((len(q),nstep,p.n),dtype=np.float32)
    for k,m in ((fast,mix),(slow,1-mix)):
        A=10.*p.kg*m/p.v1
        end=A*(-np.expm1(-k*inf))/(inf*k)
        decay=np.exp(-k)
        tail=end*np.exp(-k*(1-inf))
        before=end*np.exp(-k*(design.cycle-inf))/(-np.expm1(-k*design.cycle))
        survive=np.exp(-k[None,:]*times[:,None])
        added=np.stack([A*(-np.expm1(-k*t))/(inf*k) if t<inf
                        else end*np.exp(-k*(t-inf)) for t in times])
        for i,r in enumerate(q):
            conc[i]+=before*survive+r*added
            before=decay*before+tail*r
    conc=conc.reshape(-1,p.n)
    def normalize(x):
        mu=(np.tile(dt,design.cycle)@x[:cycle].astype(float))/design.cycle
        assert np.min(mu)>0
        x/=mu.astype(x.dtype);x-=1.
        return x,mu
    a,muA=normalize(target(conc,p,sc.nonlinear,'A'))
    c,muC=normalize(target(conc,p,True,'C')) if sc.nonlinear else (a,muA)
    return Exposure(p,design,sc,sched,dt,conc,a,c,muA,muC,2*sub-1)


def advance(u,k,dt,period):
    """Solve x'=k(u-x) including the unique initial periodic state.
    Returns both the filtered values at right endpoints and initial state.
    """
    k=np.asarray(k)
    a=np.exp(-k[...,None]*dt)
    rev=np.moveaxis(a,-1,0)
    initial=np.zeros(u.shape[1],dtype=np.float64)
    for i in range(period*len(dt)):
        initial+= (1-rev[i%len(dt)])*(u[i]-initial)
    initial/= -np.expm1(-k*period)
    x=initial.copy()
    out=np.empty_like(u)
    for i,v in enumerate(u):
        x+=(1-rev[i%len(dt)])*(v-x)
        out[i]=x
    return out,initial

def marker(u,rate,dt,period,x=None,start=None,k=None):
    """Observation filter. With x, use the exact cascade under constant u.
    The limit for identical response and sensor time constants is continuous.
    """
    if rate==0:return x if x is not None else u
    ell=LN2/rate
    if x is None:return advance(u,ell,dt,period)[0]
    k=np.asarray(k)
    delta=ell-k
    m=np.abs(delta)<1.e-6
    ratios=[]
    for d in dt:
        b=np.exp(-ell*d)
        term=ell*(np.exp(-k*d)-b)/np.where(m,1,delta)
        c=np.where(m,ell*d*b*(1+delta*d/2),term)
        ratios.append(c/(1-b))
    eff=np.empty_like(x)
    for i,z in enumerate(u):
        prev=start if i==0 else x[i-1]
        eff[i]=z+ratios[i%len(dt)]*(prev-z)
    return advance(eff,ell,dt,period)[0]


def daily_integral(u,dt,idx):
    # Evaluate continuous cumulative benefit on the observation clock t+.5.
    U=u.reshape(-1,len(dt),u.shape[1])
    weight=dt.astype(float)
    whole=np.einsum('tkn,k->tn',U,weight)
    partial=np.einsum('tkn,k->tn',U[:,:idx+1],weight[:idx+1])
    full=np.cumsum(whole,axis=0)+(partial-whole)
    return full.astype(np.float32)

@dataclass
class State:
    e:Exposure
    h:float
    k:np.ndarray
    x:np.ndarray
    x0:np.ndarray
    c:np.ndarray
    integralA:np.ndarray
    integralC:np.ndarray

    def read_sensor(self,lag=None):
        e=self.e
        tau=e.sc.sensor_lag if lag is None else lag
        A=marker(e.a,tau,e.dt,e.plan.cycle,self.x,self.x0,self.k)
        cs=marker(self.c,tau,e.dt,e.plan.cycle)
        obs=slice(e.loc,None,len(e.dt))
        A,cs=A[obs],cs[obs]
        if e.sc.hidden_delay:cs=A.copy()
        q=e.sc.coupling
        if q==1:return A,None,cs
        return q*A+(1-q)*cs,(1-q)*cs,cs

def response(e:Exposure,h:float)->State:
    # Linear in 1-residual. Arrays return centered changes at residual zero.
    k=LN2/(h*e.p.timefactor)
    x,x0=advance(e.a,k,e.dt,e.plan.cycle)
    c=e.c
    if e.sc.calendar:
        t=np.cumsum(np.tile(e.dt,len(c)//len(e.dt)))+START+182
        ramp=np.exp(-np.outer(t,k).astype(np.float32))
        c=(1+c)*(1-ramp)-1
    IA=daily_integral(e.a,e.dt,e.loc)
    IC=IA if c is e.a else daily_integral(c,e.dt,e.loc)
    # Integrating x'=k(u-x) gives the cumulative A response exactly.
    IA=IA-(x[e.loc::len(e.dt)]-x0).astype(np.float32)/k.astype(np.float32)
    return State(e,h,k,x,x0,c,IA,IC)

