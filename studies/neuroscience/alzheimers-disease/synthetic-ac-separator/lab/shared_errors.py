"""What if phase-specific measurement errors are shared by many people?

The reference rule weights only completed within-person differences. Here we
keep the rule and vary the dependence of additive errors between people.
"""
import numpy as np
from dataclasses import replace
from .experiment import setup
from .config import Scenario,HS,ROOT,CLASSES,read_csv,write_csv,rng,SENSOR,RESIDUAL
from .biology import response
from .observations import obs,ar
from .metrics import accuracy
from contrast.check import contrast_weights,FEATURES,scores

BATCH=16384
SIZES=(128,256,512,1024)
WIDTHS=(0.,.02,.04,.06,.08,.10,.12,.16,.20,.30,.40,.80)

def get_centers():
    return np.array([[[float(q[c+'_'+k]) for c in FEATURES] for k in CLASSES]
                    for q in read_csv('check',ROOT/'contrast')])

def wide(e,v):
    # Independent triangular errors on each nominal date. Neighboring visits
    # can cross and two samples can fall on the same day. Sort inside ar().
    p=e.p
    gen=rng(p.seed,5)
    days=v.days
    t=days+np.rint(gen.triangular(-8,0,8,(p.n,len(days)))).astype(int)
    seen=(t<e.schedule.exit[:,None])&(gen.random(t.shape)>=e.sc.miss)
    seen[:,0]=True
    base=p.marker_offset[:,None]+p.drift[:,None]*(t+.5)*.0005
    noise=ar(t,p.seed,7,3.8,.40)*p.variability[:,None]
    return replace(v,date=t,seen=seen,base=base,white=noise)

def pair(left,right):
    a=left.sum(1,keepdims=True)
    b=right.sum(1,keepdims=True)
    return ((left/np.maximum(a,1))-(right/np.maximum(b,1)))*((a>0)&(b>0))

def measured(v,first):
    # Two differences. Any visit that actually lands in a window can
    # contribute. There is no final pulse comparison in this sensitivity run.
    def win(a,b):return v.seen&(v.date>=a)&(v.date<=b)
    depth=pair(win(-36,8),win(75,89))
    rebound=pair(win(first,first+5),win(9,33))
    return np.stack((depth,rebound),axis=1)

def weights(e,v,mode):
    j=e.schedule
    def when(t):
        idx=np.flatnonzero(j.planned==t)[0]
        return np.where(j.skipped[idx],10**6,j.delivered[idx])[:,None]
    if mode=='time':return measured(v,when(90))
    return contrast_weights(v.days,v.date,v.seen,(when(90),when(146)))

def block(e,v,mode,all_states):
    w=weights(e,v,mode)
    valid=(w>0).any(2)
    assert np.max(abs(w.sum(-1)))<1.e-12
    assert np.all(w[~np.broadcast_to(v.seen[:,None,:],w.shape)]==0)
    y=v.base+SENSOR*v.white
    readings=[]
    for states in all_states:
        signal=np.stack([obs(x,v.date) if x is not None else np.zeros_like(y) for x in states])
        values=y+(1-RESIDUAL)*v.sensitivity*signal
        readings.append(np.einsum('cnv,nfv->cnf',values,w))
    return w,valid,np.stack(readings)

def packets(e,v,mode,all_states):
    w,valid,values=block(e,v,mode,all_states)
    for n in SIZES:
        nfeat=valid.shape[1]
        g=e.p.n//n
        denom=valid.reshape(g,n,nfeat).sum(1)
        means=values.reshape(len(HS),3,g,n,nfeat).sum(3)/np.maximum(denom,1)
        # Split each group evenly into 1 or 16 independently drifting runs.
        choices=(1,16) if mode=='narrow' else (1,)
        for sites in choices:
            coeff=w.reshape(g,sites,n//sites,nfeat,-1).sum(2)
            noise=rng(e.p.seed,2200+n+sites).normal(size=(g,sites,len(v.days)))
            z=np.einsum('gkfv,gkv->gf',coeff,noise)/np.maximum(denom,1)
            assert np.max(np.abs(coeff.sum(-1)))<1e-10
            yield (mode,n,sites),means,denom,z

def run(blocks=32):
    store={}
    ctr=get_centers()
    for i in range(blocks):
        e,v=setup('D4',Scenario(),BATCH,124000+i)
        raw=v[-1]
        broad=wide(e,raw)
        # Sample only the daily marker outputs, releasing intermediate arrays.
        all_states=[tuple(x.copy() if x is not None else None for x in response(e,h).read_sensor()) for h in HS]
        for key,panel in [('narrow',raw),('independent',broad),('time',broad)]:
            for k,values,count,add in packets(e,panel,key,all_states):
                store.setdefault(k,[]).append((values,count,add))
        if (i+1)%8==0:print('Common error blocks',i+1,flush=True)
    out=[]
    for (mode,n,sites),items in store.items():
        vals=np.concatenate([q[0] for q in items],axis=2)
        cnt=np.concatenate([q[1] for q in items])
        err=np.concatenate([q[2] for q in items])
        d=cnt.shape[1]
        valid=np.min(cnt,axis=1)>0
        for i,h in enumerate(HS):
            for sd in (WIDTHS if mode=='narrow' else (0.,.08)):
                z=vals[i]+sd*err
                raw=-scores(z[:,valid],ctr[:,:,:d])
                stats=accuracy(raw)
                out.append(dict(mode=mode,N=n,groups=len(cnt),h_days=h,batches=sites,
                    shared_SD=sd,eligible_fraction=valid.mean(),mean_depth_n=cnt[:,0].mean(),
                    mean_rebound_n=cnt[:,1].mean(),mean_final_n=cnt[:,2].mean() if d==3 else '',
                    correct_all=valid.mean()*stats['three_accuracy'],**stats))
    write_csv('shared_errors',out)

if __name__=='__main__':run()
