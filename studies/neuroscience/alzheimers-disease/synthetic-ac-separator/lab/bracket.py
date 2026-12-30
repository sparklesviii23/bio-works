"""Three ordered windows. Remove an arbitrary affine sensor trend exactly.

The proof concerns scalar input order, a fixed monotone curve per person,
and conditionally independent symmetric sensor errors across people.
"""
from __future__ import annotations
from dataclasses import dataclass
from itertools import product
import numpy as np
from scipy.special import ndtr,betaincinv
from .config import Scenario,HS,START,SENSOR,write_csv,read_csv,Plan,rng,LABEL,ROOT
from .biology import people,exposure,response,marker,LN2
from .observations import ar
from .ordered import ALPHA,cuts
from .stress import ALL
from .metrics import auc_pos

CYCLES=8
LAST=90+14*CYCLES
ERR=.10
RATE=.25
BASE=13000 # fixed pilot stream tag
PILOT_SEED=133181
BLOCK=8192
PILOT_N=6144
CANDIDATES=tuple((s,d,r,h) for s,d,r,h in product(range(7,22),(2,3,4,5,6,8),(1,12),range(5)) if h or r==1)
CONDITIONS=('reference','joint','two_speed','four_hill')

@dataclass
class Study:
    e:object
    anchors:np.ndarray
    delivered:np.ndarray
    available:np.ndarray
    shift:np.ndarray
    report_err:np.ndarray
    signal:np.ndarray
    hour_signal:np.ndarray

def prep(sc,n,seed,sub=1):
    p=people(n,seed,sc)
    plan=Plan('bracket','cross',(90,)+(14,)*CYCLES+(44,),LAST+42)
    e=exposure(p,plan,sc,sub=sub)
    sched=e.schedule
    idx=np.searchsorted(sched.planned,[0,90,LAST])
    assert np.all(sched.planned[idx]==[0,90,LAST])
    anchors=sched.delivered[idx].T
    delivered=~sched.skipped[idx].T
    g=rng(seed,BASE)
    seen=g.random((n,6))>=sc.miss
    shift=np.rint(g.triangular(-1.,0.,1.,(n,2))).astype(int)
    err=g.uniform(-ERR,ERR,size=(n,3))
    arr=[]
    hr=[]
    def add(z):
        arr.append(z[e.loc::len(e.dt)].copy())
        hr.append(z[(anchors[:,1]-START)*len(e.dt)+sub-1,np.arange(n)].copy())
    for h in HS:
        state=response(e,h)
        z=marker(e.a,sc.sensor_lag,e.dt,e.plan.cycle,state.x,state.x0,state.k)
        add(z)
        del z,state
    add(marker(e.c,sc.sensor_lag,e.dt,e.plan.cycle))
    return Study(e,anchors,delivered,seen,shift,err,np.stack(arr),np.stack(hr))

def observe(st,d):
    start,span,first_hour,end=d
    e=st.e
    E,R,F=st.anchors.T
    i=np.arange(e.p.n)[:,None]
    left=E+start+st.shift[:,0]
    right=F+start+st.shift[:,1]
    a=np.stack([left,left+span,R,R+end,right,right+span],1)
    t=a+.5
    t[:,2]=R+first_hour/24
    # Reports at or before each outside start, and at or after the
    # middle end, during monotone falls. They bound the full window.
    idx=(a[:,[0,3,4]]-START)*len(e.dt)+e.loc+np.array([0,1,0])
    levels=e.conc[idx,i].astype(float)
    reports=levels*(1+st.report_err)
    usable=st.delivered.all(1)&st.available.all(1)&(a[:,-1]<e.schedule.exit)
    ok=usable&(reports[:,1]*(1-ERR)>=reports[:,[0,2]].max(1)*(1+ERR))
    assert np.all(levels[ok,1]>=levels[ok][:,[0,2]].max(1))
    y=st.signal[:,a-START,i].astype(float)
    if first_hour==1:y[:,:,2]=st.hour_signal
    return t,ok,y*(1-e.sc.residual)*e.p.sensor_gain[:,None],reports,usable

def coefficients(t,delays):
    """Weights for D multiplied by (q_F-q_E)/(b_F-b_E).
    The positive scaling makes the result affine in each of the
    three carryover coefficients. Uses only recorded time and calibration.
    """
    g=t[:,1::2]-t[:,::2]
    tau=np.broadcast_to(np.asarray(delays),g.shape)
    inv=np.zeros_like(g)
    pos=tau>0
    inv[pos]=1/np.expm1(g[pos]*LN2/tau[pos])
    q=t[:,1::2]+g*inv
    assert np.min(np.diff(q,axis=1))>0 and np.min(g)>0
    e,r,f=q.T
    v=np.stack([r-f,f-e,e-r],1)/(t[:,5]-t[:,1])[:,None]
    return np.stack([-inv*v,(1+inv)*v],axis=2).reshape(len(t),6)

def theoretical(st,d):
    t,ok,y,_,_=observe(st,d)
    w=coefficients(t,st.e.sc.sensor_lag)
    delta=np.einsum('hnk,nk->hn',y,w)
    assert np.min(delta[-1,ok])>=-1.e-6
    sd=(w**2).sum(1)
    for i in range(5):
        for j in range(i+1,6):sd+=.8*w[:,i]*w[:,j]*np.exp(-abs(t[:,j]-t[:,i])/3.8)
    sd=np.sqrt(sd)*SENSOR*st.e.p.variability
    z=delta[:,ok]/sd[ok]
    z[:-1]*=-1
    p=ndtr(z).mean(1)
    j=np.sqrt(ok.mean())*(2*min(p)-1)
    return j,p,ok.mean()

def search():
    rows=[dict(start=s,span=g,return_hour=r,return_end=h,n=PILOT_N,criterion=1.) for s,g,r,h in CANDIDATES]
    for key in CONDITIONS:
        sc=ALL.get(key,(Scenario(),))[0]
        st=prep(sc,PILOT_N,PILOT_SEED)
        for row,d in zip(rows,CANDIDATES):
            j,p,fr=theoretical(st,d)
            row['criterion']=min(row['criterion'],j)
            row[key+'_objective']=j
            row[key+'_fraction']=fr
            row.update({key+'_A_'+str(h):v for h,v in zip(HS,p[:-1])})
            row[key+'_C']=p[-1]
        del st
    rows.sort(key=lambda t:-t['criterion'])
    write_csv('bracket_search',rows)
    best=tuple(rows[0][q] for q in ('start','span','return_hour','return_end'))
    print('Three-window design',len(rows),best,rows[0]['criterion'],flush=True)
    return best


LOCKED=(13,3,1,1)
NARROW=(.65,.85)
WIDE=(.50,1.)
SIZES=(256,512,1024,2048,4096,8192)
CONFIRM={'sign':2048,'shared10':4096}
LIM=np.log(1./ALPHA)

def measured(st,d=LOCKED):
    t,ok,signal,reports,usable=observe(st,d)
    p=st.e.p
    s=st.e.sc
    rate=p.drift*.0005+s.marker_drift/180.
    error=SENSOR*p.variability[:,None]*ar(t,p.seed,13002,3.8,.40)
    offset=p.marker_offset[:,None]+rate[:,None]*t
    b=error+offset
    y=np.concatenate([signal+b,b[None]])
    return t,ok,y,reports,usable

def corners(t,y,band):
    """Eight values enclosing every admissible shared delay combination."""
    return np.stack([np.einsum('hnk,nk->hn',y,coefficients(t,cs))
                     for cs in product(band,repeat=3)])

def evidence(z,ok,n):
    """Worst log evidence over corners after pooling people. Shape 2 x classes x groups."""
    val=RATE*z
    lo=LN2-np.logaddexp(0.,val)
    hi=lo+val
    def worst(x):
        return (x*ok).reshape(*x.shape[:2],-1,n).sum(-1).min(0)
    return np.stack([worst(lo),worst(hi)])

def decide(t,ok,y,sizes=SIZES,extra=False):
    data={}
    d=np.einsum('hnk,nk->hn',y,coefficients(t,.75))
    m={n:ok.reshape(-1,n).sum(1) for n in sizes}
    for size in sizes:
        c=cuts(size)[m[size]]
        kn=((d<0)&ok).reshape(len(d),-1,size).sum(-1)
        kp=((d>0)&ok).reshape(len(d),-1,size).sum(-1)
        data['sign',size]=((kp>=c).astype(np.int8)-(kn>=c),kn-kp,m[size])
    for key,band in [('shared10',NARROW),('shared25',WIDE)]:
        z=corners(t,y,band)
        for size in sizes:
            l,r=evidence(z,ok,size)
            assert not np.any((l>=LIM)&(r>=LIM))
            data[key,size]=((r>=LIM).astype(np.int8)-(l>=LIM),l-r,m[size])
            if extra and key=='shared10':
                # Per-person unknown time constants require a separate envelope.
                worst=np.stack([z.min(0),z.max(0)])
                l,r=evidence(worst,ok,size)
                data['individual10',size]=((r>=LIM).astype(np.int8)-(l>=LIM),l-r,m[size])
        del z
    return data

def summarize(key,groups,confirm):
    result=[]
    comparisons=len(CONFIRM)*len(HS)*3*len(CONDITIONS)
    for (mode,n),values in groups.items():
        pred,margin,m=tuple(np.concatenate(x,axis=-1) for x in zip(*values))
        for i,h in enumerate(HS):
            a,c,b=pred[[i,-2,-1]]
            l,r=margin[[i,-2]]
            correct=np.array([(a==-1).mean(),(b==0).mean(),(c==1).mean()])
            k=round(correct.min()*len(m))
            bound=betaincinv(k,len(m)-k+1,.05/comparisons) if k and confirm and CONFIRM.get(mode)==n else ''
            forced=(np.mean(l>0)+np.mean(r<0)+.5*(np.mean(l==0)+np.mean(r==0)))/2
            result.append(dict(scenario=key,method=mode,h_days=h,N=n,groups=len(m),mean_eligible=m.mean(),
                     A_negative=correct[0],B_middle=correct[1],C_positive=correct[2],
                     B_called_A=np.mean(b==-1),C_called_A=np.mean(c==-1),A_called_C=np.mean(a==1),
                     ac_forced=forced,ac_auc=auc_pos(l,r),three_pattern_accuracy=correct.mean(),
                     worst_pattern_recall=correct.min(),simultaneous_min_lower=bound))
    return result

def collect(sc,key,seeds,confirm=True,extra=False):
    groups={}
    for i,seed in enumerate(seeds):
        st=prep(sc,BLOCK,seed)
        t,ok,y,_,_=measured(st)
        del st
        for k,r in decide(t,ok,y,extra=extra).items():
            groups.setdefault(k,[]).append(r)
        if (i+1)%128==0:print(key,i+1,'of',len(seeds),flush=True)
    return summarize(key,groups,confirm)

def forward():
    rows=[]
    for key in CONDITIONS:
        sc=ALL.get(key,(Scenario(),))[0]
        stats=collect(sc,key,range(134000,134512))
        rows.extend(stats)
        for mode,n in CONFIRM.items():
            r=[x for x in stats if x['method']==mode and x['N']==n]
            print(key,mode,n,*[round(min(q[s] for q in r),5) for s in
                    ('three_pattern_accuracy','worst_pattern_recall','simultaneous_min_lower')],flush=True)
    write_csv('bracket_confirmation',rows)


def challenge():
    """Disjoint stress cohorts. Same people across counterfactuals and attacks."""
    from dataclasses import replace
    cases={
        'reference':(Scenario(),('reference','up','down','curved','batch1','batch16','wide','late','double')),
        'joint':(ALL['joint'][0],('joint','joint_up','joint_late','joint_wide','joint_batch16')),
        'slow_limit':(Scenario(sensor_lag=.85),('slow_limit',)),
        'fast_limit':(Scenario(sensor_lag=.65),('fast_limit',)),
        'sensor3':(Scenario(sensor_lag=3.),('outside',)),
        'half_activity':(Scenario(residual=.5),('half_activity',)),
        'all_residual':(Scenario(residual=1.),('all_residual',)),
    }
    out=[]
    for group,(sc,entries) in cases.items():
        pools={name:{} for name in entries}
        for seed in range(135000,135032):
            st=prep(sc,BLOCK,seed)
            reference=measured(st)
            for name in entries:
                t,ok,y,_,_=reference
                if name.endswith('up'):y=y+.30*t/180
                elif name=='down':y=y-.30*t/180
                elif name=='curved':y=y+.30*(t/180.)**2
                elif name.endswith('batch1') or name.endswith('batch16'):
                    groups=16 if name.endswith('batch16') else 1
                    # Each size is a fresh analysis. The same record can
                    # carry a different batch offset in a different layout.
                    g=rng(seed,13004)
                    for n in (1024,2048,4096):
                        bias=.20*g.normal(size=(BLOCK//n*groups,6))
                        shifted=y+bias.repeat(n//groups,axis=0)
                        a=decide(t,ok,shifted,(n,),extra=True)
                        for k,r in a.items():pools[name].setdefault(k,[]).append(r)
                    continue
                elif name.endswith('wide'):
                    shift=np.rint(rng(seed,13006).triangular(-8.,0.,8.,st.shift.shape)).astype(int)
                    t,ok,y,_,_=measured(replace(st,shift=shift))
                elif name.endswith('late'):
                    t,ok,y,_,_=measured(st,(13,3,12,2))
                elif name=='double':
                    y=y+SENSOR*st.e.p.variability[:,None]*ar(t,seed,13002,3.8,.40)
                a=decide(t,ok,y,(1024,2048,4096),extra=True)
                for k,r in a.items():pools[name].setdefault(k,[]).append(r)
            del st
        for name,pool in pools.items():out.extend(summarize(name,pool,False))
        print('Three-window stress',group,flush=True)
    write_csv('bracket_stress',out)

def run():
    assert search()==LOCKED
    forward()
    challenge()

if __name__=='__main__':run()
