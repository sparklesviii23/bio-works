"""Digital-only replay. Nothing here needs a fast sensor or a personal PK fit."""
from types import SimpleNamespace
import numpy as np
from .digital import (population,templates,calendar,nuisance,covariance,repeated,LOCK,CONFIRM_SEED,
                      NAMES,PRIMARY,K,SIZES,generate,pools,collapse)
from .config import Scenario,ROOT,LABEL,DIGITAL,START,read_json,write_csv,write_arrays
from .biology import people,exposure
from .observations import panel
from .metrics import Bank

CHANNELS=(*NAMES,'B')
ARCHIVE=ROOT/'charts'/'digital_features.npz'
N_RAW=10

def frozen():
    t=read_json('digital_rule')
    return Bank(*[np.array(t[k]) for k in ('coef','offset','group')])

def read_observations(times,values,pulses):
    """Independent dense GLS reconstruction. Unknown fields remain absent."""
    d=repeated(*LOCK)
    times=np.asarray(times,float)
    values=np.asarray(values,float)
    known=np.isfinite(times)&np.isfinite(values)
    ts=times[known]
    if len(ts)<4:return np.zeros(K)
    flags=np.zeros((d.end-START+11,1),dtype=np.float32)
    for t in pulses:
        if np.isfinite(t) and t<=ts.max():flags[int(t)-START,0]+=1
    # The forecast accepts only observed pulse times up to the final score.
    e=SimpleNamespace(p=SimpleNamespace(n=1),plan=d,schedule=SimpleNamespace(pulses=flags))
    days=np.rint(ts-.5).astype(int)
    if not np.allclose(days+.5,ts):raise ValueError('Synthetic clock must be on half days')
    X=templates(population(e),days[None,:])[0]
    W=np.linalg.cholesky(covariance(ts))
    z=np.linalg.solve(W,np.column_stack([nuisance(ts),X,values[known]]))
    U=np.linalg.qr(z[:,:3])[0]
    residual=z[:,3:]-U@(U.T@z[:,3:])
    return residual[:,:-1].T@residual[:,-1]

def classify(features,rule=None):
    if rule is None:rule=frozen()
    if features.ndim!=2 or features.shape[1]!=K:raise ValueError('Expected one group of digital features')
    z=collapse(len(features)*rule.predict(features.mean(0)))
    return dict(decision='ABC'[int(np.argmax(z))],**dict(zip(('A_score','B_score','C_score'),z)))

def replay():
    q=frozen()
    with np.load(ARCHIVE,allow_pickle=False) as t:
        assert str(t['label'])==LABEL
        f=t['projected']
        for n in SIZES:
            for j,name in enumerate(CHANNELS):
                yield dict(label=LABEL,channel=name,N=n,**classify(f[:n,j],q))

def export():
    d=repeated(*LOCK)
    sc=Scenario()
    seed=CONFIRM_SEED
    arr=pools([generate(1000,seed+i,d,raw=True) for i in range(PRIMARY//1000)])
    projected=np.concatenate([arr.mu+arr.direct[:,None,:],arr.direct[:,None,:]],1)
    p=people(1000,seed,sc)
    e=exposure(p,d,sc)
    v=panel(e,calendar(d),'digital')
    x=templates(e,v.date)[:N_RAW]
    b=(v.base+DIGITAL*v.white)[:N_RAW,:,None]
    y=np.concatenate([x+b,b],2)
    t=np.where(v.seen[:N_RAW],v.date[:N_RAW]+.5,np.nan)
    y[~v.seen[:N_RAW]]=np.nan
    last=np.nanmax(t,axis=1)
    pulses=np.where(e.schedule.skipped[:,:N_RAW].T,np.nan,e.schedule.delivered[:,:N_RAW].T)
    pulses[pulses>last[:,None]]=np.nan
    err=0
    for i in range(N_RAW):
        for j in range(len(CHANNELS)):
            single=read_observations(t[i],y[i,:,j],pulses[i])
            err=max(err,np.abs(single-projected[i,j]).max())
    assert err<1.e-8,err
    write_arrays(ARCHIVE,label=np.array(LABEL),channels=np.array(CHANNELS),features=np.array(NAMES),
                 projected=projected,seen_count=arr.visits,raw_times=t,raw_digital=y,raw_events=pulses)
    write_csv('digital_replay',list(replay()))
    print('Independent digital chart replay',N_RAW*len(CHANNELS),'raw series, maximum discrepancy',err,flush=True)

if __name__=='__main__':
    export()
