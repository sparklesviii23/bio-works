"""One fixed three-comparison rule over a continuous response-speed interval.

The raw pressure histories are the stored piecewise-constant generator inputs.
The two cascaded filters are solved in double precision with explicit periodic
initial states. Bounds on the curvature in log h cover the gaps between nodes.
"""
from __future__ import annotations
from dataclasses import dataclass
import numpy as np
from scipy.special import exprel,betaincinv
from .config import Scenario,OUT,LABEL,HS,write_arrays,write_csv
from .experiment import setup
from .stress import ALL
from .biology import LN2,advance
from .observations import obs
from .shared_errors import wide,weights,get_centers

START_SEED=163000
BATCH=8192
COUNT=64
SIZES=(128,256,512,1024)
N0=SIZES[0]
SETTINGS=('reference','joint','reference_wide','joint_wide')
POOLS={'standard_windows':(0,1),'all_windows':(0,1,2,3)}
BOXES={'fixed':(.8,.8,.15,.15),'baseline':(0.,.8,0.,.15),
       'expanded':(0.,1.,0.,.25),'extreme':(0.,1.2,0.,.35)}
# Include every original speed on a grid with log-width <= 0.13.
GRID=np.concatenate([np.geomspace(a,b,1+int(np.ceil(np.log(b/a)/.13)))[:-1]
                     for a,b in zip(HS,HS[1:])]+[np.array([HS[-1]])])
BUFFER=1.e-6

def cascade(e,h):
    """Second component of a triangular linear system at observation times.

    With a constant pressure u on one subinterval, use the closed form
    x' = a x + (1-a) u, y' = b y + c x + (1-b-c) u.
    """
    dt=e.dt
    lag=e.sc.sensor_lag
    assert lag>0 and e.sc.coupling==1 and not e.sc.hidden_delay
    k=LN2/(h*e.p.timefactor)
    ell=LN2/lag
    def transition(delta):
        b=np.exp(-ell*delta)
        c=ell*delta*b*exprel((ell-k)*delta)
        a=np.exp(-k*delta)
        assert np.all(c>=0) and np.all(b+c<=1.+1.e-14)
        return a,b,c
    steps=[transition(q) for q in dt]
    period=e.plan.cycle
    a0,b0,c0=transition(period)
    x=np.zeros_like(k)
    y=x.copy()
    # The first period of the input repeats backwards into the past.
    for i in range(len(dt)*period):
        a,b,c=steps[i%len(dt)]
        u=e.a[i].astype(float)
        y=u+b*(y-u)+c*(x-u)
        x=u+a*(x-u)
    x=x/(-np.expm1(-k*period))
    y=(y+c0*x)/(1.-b0)
    out=np.empty((len(e.a)//len(dt),len(x)))
    for i,ui in enumerate(e.a):
        j=i%len(dt)
        a,b,c=steps[j]
        u=ui.astype(float)
        y=u+b*(y-u)+c*(x-u)
        x=u+a*(x-u)
        if j==e.loc:out[i//len(dt)]=y
    return out


@dataclass
class Panel:
    weight: np.ndarray
    date: np.ndarray
    signal: np.ndarray
    coverage: np.ndarray
    trend: np.ndarray
    white: np.ndarray
    curvature: np.ndarray

def add(values):
    return values.reshape(-1,N0,3).sum(1)

def design(e,v):
    w=weights(e,v,'narrow')
    counts=add((w>0).any(2))
    def feature(z):
        return add(np.einsum('nv,nfv->nf',z,w))
    # |second derivative wrt log h| <= 5/4 times the personal pressure range.
    amplitude=np.ptp(e.a.astype(float),axis=0)
    curvature=add(abs(w).sum(2)*v.sensitivity*(1.25*amplitude[:,None]))
    return Panel(w,v.date,v.sensitivity,counts,feature(v.base),feature(v.white),curvature)

def packet(p,signal):
    s=obs(signal,p.date)*p.signal
    return add(np.einsum('nv,nfv->nf',s,p.weight))

def block(seed,batch=BATCH,nodes=GRID):
    assert batch%N0==0
    data=[None]*len(SETTINGS)
    for j,key in enumerate(SETTINGS[:2]):
        sc=ALL.get(key,(Scenario(),))[0]
        e,v=setup('D4',sc,batch,seed)
        pp=[design(e,s) for s in (v[-1],wide(e,v[-1]))]
        C=advance(e.c.astype(float),LN2/sc.sensor_lag,e.dt,e.plan.cycle)[0][e.loc::len(e.dt)]
        parts=[[p.coverage,p.trend,p.white,p.curvature,packet(p,C)] for p in pp]
        for h in nodes:
            y=cascade(e,h)
            for k,p in enumerate(pp):parts[k].append(packet(p,y))
        for k,r in enumerate(parts):data[j+2*k]=np.stack(r,axis=1)
    return np.stack(data)


def generate():
    data=[]
    for j in range(COUNT):
        data.append(block(START_SEED+j))
        if (j+1)%4==0:print('Continuous response check',j+1,'of',COUNT,flush=True)
    total=np.concatenate(data,axis=1)
    write_arrays(OUT/'band_packets.npz',label=np.asarray(LABEL),totals=total,
                 first=np.asarray(START_SEED),settings=np.array(SETTINGS),nodes=GRID,
                 min_group=np.asarray(N0))
    return total


def group_values(blocks,n):
    """Combine neighboring 128-person sums using each feature's own count."""
    assert n%N0==0
    size=n//N0
    x=blocks.reshape(-1,size,*blocks.shape[1:]).sum(1)
    count=x[:,0]
    return (count>0).all(-1),x[:,1:]/np.maximum(count[:,None,:],1)


def affine_gap(pos,neg):
    """Squared distance to neg minus squared distance to pos."""
    return 2*(pos-neg),(neg**2-pos**2).sum(-1)


def margins(blocks,n,box,centers,nodes=GRID):
    # For A, a distinct A prototype may witness each rival on each interval.
    # B and C have no dependence on the response half-time.
    ok,t=group_values(blocks,n)
    g=len(ok)
    drift,noise,bound,direct=t[:,:4].transpose(1,0,2)
    delayed=t[:,4:]
    assert len(nodes)==delayed.shape[1]
    aa=centers[:,0]
    bb,cc=centers[0,1:]
    assert np.all(centers[:,1:]==centers[0,1:])
    rivals=np.stack([bb,cc])
    w,o=affine_gap(aa[None,:,:],rivals[:,None,:])
    # Each feature derivative bound includes the actual weights, gain and
    # group denominator. A separate linear score bound is needed per rival.
    flat=w.reshape(-1,3)
    bend=bound@np.abs(flat.T)
    spans=np.diff(np.log(nodes))**2/8
    pad=spans[None,:,None]*bend[:,None,:]
    lo=np.full((g,len(nodes)-1,10),np.inf)
    sample=np.full((g,2),np.inf)
    fixed=np.full((g,3),np.inf)
    s0,s1,r0,r1=box
    assert 0<=s0<=s1 and 0<=r0<=r1<1
    for sigma in sorted({s0,s1}):
        base=drift+sigma*noise
        for r in sorted({r0,r1}):
            q=1.-r
            val=base[:,None,:]+q*delayed
            z=val@flat.T+o.ravel()
            sample=np.minimum(sample,z.reshape(g,len(nodes),2,5).max(-1).min(1))
            lo=np.minimum(lo,np.minimum(z[:,1:],z[:,:-1])-q*pad)
            for k,(good,bad,x) in enumerate(((bb,cc,base),(cc,bb,base+q*direct))):
                slope,offset=affine_gap(good,np.concatenate([aa,bad[None,:]]))
                gap=x@slope.T+offset
                fixed[:,k]=np.minimum(fixed[:,k],gap.min(-1))
                if k==1:fixed[:,2]=np.minimum(fixed[:,2],gap[:,:5].min(-1))
    # A vs B, A vs C, B vs all, C vs all, C vs all A.
    proved=np.column_stack([lo.reshape(g,len(nodes)-1,2,5).max(-1).min(1),fixed])
    checked=np.column_stack([sample,fixed])
    assert np.all(proved<=checked+1.e-12)
    proved[~ok]=-np.inf
    checked[~ok]=-np.inf
    return proved,checked,ok


def interval_results(totals):
    rows=[]
    centers=get_centers()
    family=len(SIZES)*len(BOXES)*(len(SETTINGS)+len(POOLS))*2
    for n in SIZES:
        for name,box in BOXES.items():
            results=[margins(v,n,box,centers) for v in totals]
            def collect(key,idx):
                m,z,e=[np.stack([results[k][j] for k in idx]) for j in range(3)]
                for contest,cols in [('ABC',[0,1,2,3]),('AC',[1,4])]:
                    take=lambda matrix:matrix[:,:,cols].min(axis=(0,2))>BUFFER
                    passes=take(m)
                    nodes=take(z)
                    assert np.all(passes<=nodes)
                    g=len(passes)
                    k=int(passes.sum())
                    low=betaincinv(k,g-k+1,.05/family) if k else 0.
                    rows.append(dict(scenario=key,N=n,box=name,contest=contest,
                        sigma_min=box[0],sigma_max=box[1],residual_min=box[2],residual_max=box[3],
                        groups=g,eligible=int(e.all(0).sum()),passes=k,proportion=k/g,
                        node_passes=int(nodes.sum()),unresolved=int(nodes.sum()-k),
                        simultaneous_lower=low,comparisons=family))
            for i,key in enumerate(SETTINGS):collect(key,[i])
            for key,idx in POOLS.items():collect(key,idx)
    assert len(rows)==family
    write_csv('band_confirmation',rows)
    for r in rows:
        if r['contest']=='ABC' and r['scenario'] in POOLS:
            print(r['scenario'],r['N'],r['box'],r['passes'],'/',r['groups'],
                  'lower',round(r['simultaneous_lower'],5),flush=True)
    return rows

def run():
    interval_results(generate())

if __name__=='__main__':run()
