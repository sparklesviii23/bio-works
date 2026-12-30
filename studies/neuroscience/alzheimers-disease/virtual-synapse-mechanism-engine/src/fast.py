"""Resolved millisecond perturbation and a compact impulse integral for slower scales."""
from .schema import F,D,L,FAST,vector
from .units import QUM,PARTICLES,geometry
from .native import library,ptr
from scipy.integrate import solve_ivp
import numpy as np

def drive(**options):
    d=dict(radius=.050,length=.5,volume=.1,align=.035,diff=100.,rho=1.5,shaft=2.,
           load=0.,receptor=1.,psd=1.,sensitization=1.,glia=1.,pv=1.,mitochondria=1.,
           pulse=0.,stimPV=0.,ip3=.25,actinCost=.10,flipCost=.001,
           pore=.0012,cleft=.004,annulus=.030)
    return vector('D',**{**d,**options})

def initial(release=3000.,atp=2.,bulk=.07,psi=145.,ros=.02):
    # Reversible CK buffer with PCr + Cr = 5 mM and adenylates = 3 mM.
    pcr=10*atp/(3+atp)
    return vector('F',vh=-65.,vd=-65.,vp=-65.,md=.05293249,hd=.59612075,nd=.31767691,
           mp=.05293249,hp=.59612075,np=.31767691,glu=release*1000./PARTICLES,
           nano=bulk,bulk=bulk,er=220.,mam=bulk,matrix=.15,
           atp=atp,adp=3.-atp,pcr=pcr,cr=5.-pcr,na=12.,psi=psi,ros=ros)

def trajectory(d=None,init=None,duration=60.,stimulus=14.,method='BDF',tol=1e-10,step=.20,sample=.025,pulse_end=6.):
    """External test pulse from 3 ms to pulse_end. Stop at discontinuities."""
    if duration<=0 or sample<=0 or step<=0:raise ValueError("time and sample intervals must be positive")
    if pulse_end<3:raise ValueError("pulse_end must be at least 3 ms")
    d=drive() if d is None else d.copy()
    y=initial() if init is None else init.copy()
    fun=library().fast_rhs
    dp=ptr(d)
    def rhs(t,state):
        val=np.empty_like(state)
        fun(ptr(np.ascontiguousarray(state)),dp,ptr(val))
        return val
    t=np.linspace(0,duration,int(np.ceil(duration/sample))+1)
    out=np.empty((len(t),len(y)))
    for a,b,cmd in ((0.,3.,0.),(3.,pulse_end,stimulus),(pulse_end,duration,0.)):
        b=min(b,duration)
        if b<=a:continue
        d[D['pulse']]=cmd
        sol=solve_ivp(rhs,(a,b),y,method=method,rtol=tol,atol=tol*.001,max_step=step,dense_output=True)
        if not sol.success:raise RuntimeError(sol.message)
        mask=(t>=a)&(t<=b)
        if mask.any():out[mask]=sol.sol(t[mask]).T
        y=np.ascontiguousarray(sol.y[:,-1])
    if not np.all(np.isfinite(out)):raise ArithmeticError('Nonfinite fast trajectory')
    return t,out

def invariants(x,d):
    """Independent ledgers for bath currents, transported ions and fuel."""
    q=lambda k:x[:,F[k]]
    v=d[D['volume']]
    cm=geometry(volume_um3=v)['head_pF']
    calcium=v*(.015*12*q('nano')+.985*21*q('bulk')+.03*6*q('er')+.015*10*q('mam')+.075*120*q('matrix'))
    h=cm*q('vh')+q('qhead')+q('qneck')
    tree=120*q('vd')+q('qdend')-q('qneck')
    check=dict(head_fC=h,dendrite_fC=tree,pv_fC=45*q('vp')+q('qpv'),
        total_charge_fC=h+tree+45*q('vp')+q('qpv'),
        ion_fC=q('qhead')+(q('naNet')+q('kNet')-q('clNet')+q('hNet')-2*q('caBath'))/QUM,
        calcium_uM_um3=calcium+q('caBath')+q('caShaft'),
        sodium_uM_um3=1000*v*q('na')-q('naNet')-q('naNeck'),
        glutamate_uM_um3=q('glu')+q('ann')+q('cleared'),
        astrocyte_uM_um3=q('astroNa')-3*q('astroHydro'),adenylate_mM=q('atp')+q('adp'),creatine_mM=q('pcr')+q('cr'),
        PCr_mM=q('pcr')+q('ck'),ATP_mM=q('atp')+q('hydro')-q('synth')-q('exchange')-q('ck'))
    return {k:float(np.max(abs(y-y[0]))) for k,y in check.items()}

def receptive(d=None,**args):
    """Open-circuit test of one glutamate quantum without imposed dendritic current."""
    t,x=trajectory(d,stimulus=0,**args)
    r=lambda k:float(x[-1,F[k]])
    return vector('L',ampa=r('qAMPA'),nmda=r('qNMDA'),extra=r('qExtra'),
         naA=r('qNaA'),naN=r('qNaN'),naX=r('qNaX'),
         probe=x[np.argmin(abs(t-3.)),F['qAMPA']],caN=r('caNMDA'),caX=r('caExtra'),caV=r('caVGCC'),
         peakArea=np.trapezoid(x[:,F['bulk']]-.07,t),coupling=r('qdend')/(r('qAMPA')+r('qNMDA')))

