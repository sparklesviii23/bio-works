"""Shared mechanistic parameters, spine ensembles, stimulus events and time integration."""
from __future__ import annotations
from functools import lru_cache
import math
import numpy as np
from .schema import vector,S,M,C,P,L,D,F,as_dict,OUT
from .native import library,ptr
from . import fast

def defaults(**options):
    # Effective scales, intentionally subject to uncertainty checks.
    pars=dict(diff=100.,kd=40.,poreG=.0012,scramble=1.,flip=1.,shield=.27,tauGain=2.2,
              pvLoss=1.,bioGain=1.,tauHours=26.,tagHours=16.,eatHours=48.,isoformA=.5)
    return vector('P',**{**pars,**options})

ACTIONS=('clearance','energy','blockScr','boostFlip','brakePV','blockX','uncouple','immune')
def controls(abeta=0.,action=None,**options):
    base=dict(abeta=abeta,packing=1.,reserve=1.,gaba=1.,uptake=1.,baselineStimulation=1.,
              tauSupply=1.,shaft=2.,duty=.03)
    if action is not None:
        for x in ([action] if isinstance(action,str) else action):
            if x not in ACTIONS:raise KeyError(x)
            base[x]=1.
    z=vector('C',**{**base,**options})
    if not np.all(np.isfinite(z)) or np.min(z)<0:raise ValueError('negative or undefined input')
    if not (0.<z[C['shaft']]<3.):raise ValueError('Shaft ATP must be inside the open adenylate interval.')
    if any(z[C[k]]>1. for k in ACTIONS+('tauSupply','duty')):raise ValueError('fraction outside range')
    return z

def contact(**options):
    return vector('M',**{**dict(radius=.05,length=.5,volume=.1,align=.035,
                  capacity=1.,defense=1.,crowding=1.),**options})

def neighbors(n=12,seed=58441):
    """Fixed heterogeneous contacts sharing one dendritic supply and local circuit."""
    gen=np.random.default_rng(seed)
    q=gen.normal(size=(n,len(M)))
    def scale(i,v,a,lo,hi):return np.clip(v*np.exp(a*q[:,i]),lo,hi)
    return np.column_stack([scale(0,.05,.38,.019,.115),scale(1,.50,.30,.15,.86),
          scale(2,.035,.56,.005,.105),scale(3,.095,.34,.028,.235),
          scale(4,1.,.22,.55,1.45),scale(5,1.,.34,.50,2.1),scale(6,1.,.095,.80,1.24)])

def fresh(m,tau=1.):
    y=vector('S',tauBound=tau,syn=.60,extra=.25,endo=.15,inner=.99,outer=.01,
        actin=1.,psd=1.,mito=1.,psi=145.,ros=.01,glia=1.,pvSupport=1.,atp=2.,adp=1.,
        pcr=4.,cr=1.,ca=.07,hot=.07,eGain=1.,inhibitory=1.,viability=1.,
        locked=1.,direct=1.,alignment=1.,death=-1.)
    return np.tile(y,(len(m),1))

def impulse_table(method='BDF',tol=1e-10):
    t,x=fast.trajectory(method=method,tol=tol,init=fast.initial(0.))
    spike=x[-1,F['caVGCC']]
    table=np.stack([fast.receptive(fast.drive(glia=float(g)),method=method,tol=tol)
                for g in np.linspace(.1,1.,7)])
    table[:,L['caV']]=spike
    return table

@lru_cache(maxsize=1)
def links():
    # Always derive from the electrical model in memory, never from a saved fit.
    return impulse_table()

def advance(s,m,u,p,hours,dt=.05,table=None):
    if hours<0 or dt<=0:raise ValueError('time interval')
    if not hours:return s
    if s.shape!=(len(m),len(S)) or m.shape!=(len(s),len(M)) or len(m)<1:raise ValueError('shape')
    if u.shape!=(len(C),) or p.shape!=(len(P),):raise ValueError('parameter dimensions')
    if np.max(abs(s[:,S['tauBound']]+s[:,S['tauP']]+s[:,S['tauD']]-u[C['tauSupply']]))>1.e-8:
        raise ValueError('Tau availability is a conserved initial condition. Set it at initialization.')
    if min(m[:,M['volume']])<=0 or np.min(m[:,[M['radius'],M['length']]])<=0:raise ValueError('geometry')
    z=links() if table is None else table
    if z.shape!=(7,len(L)):raise ValueError('event table')
    n=math.ceil(hours/dt-1.e-10)
    if n==0:n=1
    library().advance_slice(ptr(s),ptr(m),ptr(u),ptr(p),ptr(z),len(m),hours/n,n)
    if not np.all(np.isfinite(s)):raise FloatingPointError('invalid slow state')
    return s

def run(m=None,u=None,p=None,hours=24,dt=.05,initial=None,warm=240.,table=None):
    if m is None:m=contact()[None,:]
    if p is None:p=defaults()
    if u is None:u=controls()
    if initial is None:
        state=fresh(m,u[C['tauSupply']])
        if warm:
            advance(state,m,controls(tauSupply=u[C['tauSupply']]),p,warm,max(dt,.1),table)
            state[:,S['time']]=0.
    else:state=initial.copy()
    return advance(state,m,u,p,hours,dt,table)

def series(m,u,p,times,initial,dt=.05,table=None):
    """Sample a single interval in memory at the provided elapsed hours."""
    samples=[]
    prev=0.
    s=initial.copy()
    for current in times:
        advance(s,m,u,p,float(current-prev),dt,table)
        samples.append(s.copy())
        prev=current
    return np.array(samples)

