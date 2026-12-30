"""Tier 2. A two-exposure test independent of the rates of residual binding.

Keep one contact throughout. Interrupt the first exposure. Later give the
same on-segments without gaps and compare after matched washes. A change
of the binding rate is applied globally and only in a specified challenge.
"""
from __future__ import annotations
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from functools import lru_cache
import ctypes as ct
import math, os
import numpy as np
from .engine import S,P,contact,controls,run,series,links
from .locked import selected
from .native import V,ptr,alternative,compile_code,source
from .ordinal_challenge import electrical,probe,reduce_runs
from .io import write,budget
from .neptune_discovery import BOUNDS

HOURS=56.*24
DAYS=HOURS/24.
TIMES=np.array([0.,.1,.25,.5,1.,2.,4.,8.,12.,24.,36.,48.,72.,120.,168.,240.,336.])
TARGET=9
FAST=24.
OPTICAL=-math.log(1.-.132)*4.
ADJUSTED=-math.log((1.-.132)/(1.-.022))*4.
ERR=.01
N=512
SEED=20141974
PRIMARY=(200.,2880,45.,75.)
# The driver below calls the same scalar kinetics in slow.inc in both arms.
EXTRA=r"""
void repeated(double *s,const double *m,const double *u,const double *v,
 const double *p,const double *z,int n,int a,int b,double h,double l){
    for(int k=0;k<n;k++){
        if(k>0 && b>0)advance_slice(s,m,v,p,z,1,l,b);
        advance_slice(s,m,u,p,z,1,h,a);
    }
}
"""

@lru_cache(maxsize=12)
def physics(rate):
    text=source()
    eq='dt*24.0*(1.0+load/p[P_kd])'
    assert text.count(eq)==1 and rate>0.
    patched=text.replace(eq,'dt*'+repr(float(rate))+'*(1.0+load/p[P_kd])')
    lib=compile_code(patched+'\n'+EXTRA)
    lib.repeated.restype=None
    lib.repeated.argtypes=[V]*6+[ct.c_int]*3+[ct.c_double]*2
    return lib

def train(lib,start,m,p,pattern,dt):
    c,n,on,gap=pattern
    assert n>=1 and int(n)==n and on>0 and gap>=0 and dt>0
    ticks=lambda seconds:math.ceil(seconds/(3600.*dt)-1.e-10) if seconds else 0
    a,b=ticks(on),ticks(gap)
    high,low=controls(c),controls(0.)
    s=start.copy()
    lib.repeated(ptr(s),ptr(m),ptr(high),ptr(low),ptr(p),ptr(links()),int(n),
                 a,b,on/(3600*a),gap/(3600*b) if b else 0.)
    return s

def protocol(pattern):
    c,n,on,gap=pattern
    return dict(level_nM=c,pulses=n,on_s=on,gap_s=gap,total_h=on*n/3600.,
        duration_h=(on*n+gap*(n-1))/3600.,area_nM_h=c*on*n/3600.)

def timeline(lib,p,m,pattern,dt,rest_step,reads=TIMES,delay=HOURS,control='compact',extra=0.):
    """No measurement resets. Both snapshots are taken on one trajectory."""
    assert 0<=reads[0] and reads[-1]<delay
    c,n,h,gap=pattern
    base=run(m,p=p,hours=0.)
    first=train(lib,base,m,p,(c,n,h,0.) if control=='reverse' else pattern,dt)
    rows=series(m,controls(),p,np.r_[reads,delay],first,rest_step)
    second=rows[-1].copy()
    if control=='compact':sub=(c,n,h+extra,0.)
    elif control=='repeat':sub=pattern
    elif control=='reverse':
        # The input argument is the interrupted pattern in reverse runs.
        sub=pattern
    else:raise ValueError(control)
    last=train(lib,second,m,p,sub,dt)
    tail=series(m,controls(),p,reads,last,rest_step)
    return base,rows[:-1],second,tail

def vector(st,base):
    s=st[:,0]
    return np.column_stack([s[:,S['viability']]/base[0,S['viability']],
       s[:,S['occ']],s[:,S['syn']]/base[0,S['syn']],s[:,S['psd']],s[:,S['tauD']],
       s[:,S['glia']],s[:,S['outer']],s[:,S['comp']],s[:,S['progress']],s[:,S['locked']]])

def experiment(pattern=PRIMARY,rate=FAST,dt=.0005,rest_step=.0125,
               check=False,control='compact',extra=0.,delay=HOURS,reads=TIMES,target=TARGET):
    lib=physics(rate)
    p=selected()
    m=contact()[None,:]
    with alternative(lib):
        ref,a,second,b=timeline(lib,p,m,pattern,dt,rest_step,reads=reads,delay=delay,control=control,extra=extra)
        v,w=vector(a,ref),vector(b,ref)
        both=(v[:,9]*w[:,9])>0
        out=dict(protocol=protocol(pattern),rate_h=rate,max_step_h=dt,rest_step_h=rest_step,
            between_h=delay,extra_on_s=extra,control=control,available=bool(both[target]),
            surviving_end=bool(both[-1]),end_progress=[v[0,8],w[0,8]],read_h=reads[target])
        if not out['surviving_end']:return out
        delta=w[:,0]-v[:,0]
        u,y=v[target,0],w[target,0]
        out.update(first=v,second=w,change=delta,points=100.*delta[target],
            radius=delta[target]/2.,best_h=reads[np.argmax(delta)],maximum=max(delta),
            second_start=vector(second[None],ref)[0],
            capacity_ratio=(y-ERR)/(u+ERR),first_gain=u,second_gain=y,
            min_second_gain_if_no_repair=0.,max_second_gain_if_no_repair=u+2*ERR)
        if check:
            out['electrical']=electrical([ref,a[target],b[target]],m,p)
            # Exchange the complete normalized receptor distribution only.
            # Keep all other coordinates and the readout denominator fixed.
            free=['syn','extra','endo']
            z=b[target].copy()
            for k in free:z[0,S[k]]=a[target,0,S[k]]
            assert abs(sum(z[0,S[k]] for k in free)-1.)<1.e-10
            adj=y*v[target,2]/w[target,2]
            current=probe(z,m,p,method='Radau')
            v0,v1,_=out['electrical']['Radau_carry']['values']
            out['exchange']=dict(gain=adj,points=100.*(adj-u),
                receptor_ratio=w[target,2]/v[target,2],
                left_direct=a[target,0,S['direct']],right_direct=b[target,0,S['direct']],
                electrical=100.*(current-v1)/v0,
                initial_pools=[a[target,0,S[k]] for k in free],
                later_pools=[b[target,0,S[k]] for k in free])
        return out

SEARCH_N=[2,3,4,6,8,12,16,24,32,48,64]
SEARCH_HIGH=[15,30,60,120,240,480,900,1800]
SEARCH_LOW=[60,120,300,600,1200,1800,3600]
SEARCH_T=np.array([.05,.1,.25,.5,1.,2.,4.,8.,12.])
SEARCH_DELAY=24.
SEARCH_STEP=.005

def search_job(pat):
    p=selected()
    m=contact()[None,:]
    both=[]
    for rate in [FAST,OPTICAL]:
        lib=physics(rate)
        with alternative(lib):
            base,a,second,b=timeline(lib,p,m,pat,SEARCH_STEP,.0125,SEARCH_T,SEARCH_DELAY)
        both.append((b[:,0,S['viability']]-a[:,0,S['viability']])/base[0,S['viability']])
    both=np.asarray(both)
    score=both.min(axis=0)
    k=int(score.argmax())
    return dict(pattern=pat,read_h=SEARCH_T[k],fast=both[0,k],slower=both[1,k],
        best=score[k],above=int(np.sum(score>2*ERR)))

def search(workers):
    jobs=[(200.,n,h,g) for n in SEARCH_N for h in SEARCH_HIGH for g in SEARCH_LOW]
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        out=list(pool.map(search_job,jobs,chunksize=4))
    leader=lambda data:max(data,key=lambda d:d['best'])
    return dict(n=SEARCH_N,high_s=SEARCH_HIGH,low_s=SEARCH_LOW,read_h=SEARCH_T,level_nM=200.,
         step_h=SEARCH_STEP,release_step_h=.0125,between_h=SEARCH_DELAY,
         tested=len(SEARCH_T)*len(jobs),both_above=sum(x['above'] for x in out),
         top=leader(out),by_size=[leader([v for v in out if v['pattern'][1]==n]) for n in SEARCH_N])

PARTIAL=np.array([0.,.025,.05,.1,.25,.5,1.,2.,4.,8.,12.])
PURE=(200.,64,30.,120.)
SMALL=(200.,8,120.,300.)
T=2
RATES={'reference':FAST,'optical':OPTICAL,'adjusted':ADJUSTED,'slow':.005}

def short(pat=PURE,rate=FAST,control='compact',dt=.000125,step=.00025,check=True):
    return experiment(pat,rate,dt,step,check,control,delay=SEARCH_DELAY,reads=PARTIAL,target=T)

def draws():
    rng=np.random.default_rng(SEED)
    values=np.tile(selected(),(N,1))
    for k,(lo,hi,_) in BOUNDS.items():
        j=P[k]
        values[:,j]=rng.uniform(max(.75*values[0,j],lo),min(1.25*values[0,j],hi),N)
    shapes=rng.uniform(.75,1.25,(N,7))*contact()
    for i in range(N):yield values[i],shapes[i:i+1].copy(),i<96

def stress_one(job):
    p,m,check=job
    res=dict(check=check)
    for k in ['reference','optical']:
        lib=physics(RATES[k])
        with alternative(lib):
            z,a,s,b=timeline(lib,p,m,PURE,.0005,.001,PARTIAL[[T]],SEARCH_DELAY)
            ok=not any(y[0,S['lost']] for y in (z,a[0],b[0]))
            res[k+'_both']=ok
            if not ok:continue
            u,v=[q[0,0,S['viability']]/z[0,S['viability']] for q in (a,b)]
            res[k+'_delta']=v-u
            res[k+'_detect']=bool(v-u>2*ERR)
            adj=v*a[0,0,S['syn']]/b[0,0,S['syn']]-u
            res[k+'_exchanged']=adj
            res[k+'_exchanged_detect']=bool(adj>2*ERR)
            res[k+'_order']=bool(a[0,0,S['occ']]<=b[0,0,S['occ']]+1.e-12)
            if check:
                ref,x,y=[probe(t,m,p,tol=3.e-8) for t in (z,a[0],b[0])]
                assert np.min(ref)>0.
                for feature,r in zip(['_charge','_epsp'],(y-x)/ref):
                    res[k+feature]=r
                    res[k+feature+'_detect']=bool(r>2*ERR)
    if res['reference_both'] and res['optical_both']:
        res['joint']=res['reference_detect'] and res['optical_detect']
    return res

def hidden(pattern,rate,delay,wash,kd=40.):
    """Independent affine recurrence for an initially empty nuisance pool."""
    c,n,h,gap=pattern
    target=c/(kd+c)
    on=math.exp(-rate*(1+c/kd)*h/3600.)
    off=math.exp(-rate*gap/3600.)
    q=0.
    for j in range(n):
        q=target*(1.-on)+on*q*(off if j else 1.)
    # Identical on-time, with no gaps in the later segment.
    tail=q*math.exp(-rate*delay)
    end=target+(tail-target)*on**n
    return np.array([q,end])*math.exp(-rate*wash)

def nuisance_predictions(pat,delay,wash):
    rates=np.r_[.005,OPTICAL,FAST]
    return [dict(off_h=r,occupancy=hidden(pat,r,delay,wash)) for r in rates]

def main():
    workers=max(1,int(os.environ.get('SLICE_JOBS','5')))
    grid=search(workers)
    print('Short exposure search',grid['top'],flush=True)
    # Validate fixed settings even on platforms that rank neighbors differently.
    tables={}
    for name,k in RATES.items():
        out=dict(main=short(rate=k),small=short(SMALL,k),
            repeat=short(rate=k,control='repeat'),reverse=short(rate=k,control='reverse'),
            prolonged=experiment(rate=k,check=True))
        finer=short(rate=k,dt=.0000625,step=.000125,check=False)
        out['finer_points']=finer['points']
        out['refine_max']=max(np.max(abs(finer[a]-out['main'][a])) for a in ('first','second'))
        out['sparse_refined']=short((200.,4,120.,600.),k,check=False)['points']
        out['read_window']=[dict(minutes=h*60,points=100.*delta)
                    for h,delta in zip(PARTIAL,out['main']['change'])]
        print(name,[(a,out[a].get('points')) for a in ('main','small','repeat','reverse','prolonged')],flush=True)
        tables[name]=out
    jobs=list(draws())
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        r=[]
        for i,v in enumerate(pool.map(stress_one,jobs,chunksize=2)):
            r.append(v)
            if (i+1)%128==0:print('Interrupted exposures',i+1,'of',N,flush=True)
    stress=reduce_runs(r)
    print([(a,k['count'],k['tested']) for a,k in stress.items() if 'count' in k],flush=True)
    write('pulse_order',dict(tier=2,protocol=dict(horizon_days=DAYS,readouts_h=PARTIAL,
        early_index=T,late_index=TARGET,prolonged_h=TIMES,read_min=60*PARTIAL[T],
        delay_h=SEARCH_DELAY,draws=N,seed=SEED,threshold=ERR,noise_points=ERR*100,
        screen_pulse_h=.0005,screen_post_h=.001,refined_pulse_h=.0000625,refined_rest_h=.000125,
        columns=['gain','occupancy','relative_syn','psd','tauD','glia','outer','comp','progress','retained'],
        electrical_labels=['reference','first','second'],order=['early_AMPA_fC','peak_dendritic_EPSP_mV'],
        nuisance_kd_nM=40.,on_min=PURE[1]*PURE[2]/60.,first_min=protocol(PURE)['duration_h']*60.,
        after_first_min=SEARCH_DELAY*60.,gap_min=PURE[3]/60.,
        total_h=protocol(PURE)['duration_h']+SEARCH_DELAY+protocol(PURE)['total_h']+PARTIAL[T]),
        grid=grid,variants=tables,stress=stress,
        nuisance=nuisance_predictions(PURE,SEARCH_DELAY,PARTIAL[T])))
    budget()

if __name__=='__main__':main()

