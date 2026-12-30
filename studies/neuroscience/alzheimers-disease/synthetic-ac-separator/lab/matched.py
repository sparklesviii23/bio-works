"""Paired harmonic repeats with different unknown filters in each person.

The effective target and protective rate share a filter within each person.
Pairing the two independent repeats removes same-repeat covariance bias.
"""
from .control import F,PERIOD,H,coefficient_covariance
from .config import HS,SENSOR,CLASSES,write_csv,rng
from .metrics import accuracy
from scipy.special import betaincinv
import numpy as np

LOW=.75
BETA=np.sqrt(HS[0]*HS[-1])/(HS[0]+HS[-1])
LAMBDA=BETA/2
SIZES=(128,256,512,1024,2048)
SCENES=('matched','staggered','slow_common','extra_lag','copy','exposure','no_modulation','weak','serial_bias','phase_randomized','phase_locked_lag')
BANDS=[f'{h:g}' for h in HS]+['endpoints','continuous']
BATCH=32768
REPEATS=24

def read(reference,response):
    """Two independent records per participant, in any common phase."""
    p,q=reference
    y,z=response
    return (np.conj(p)*q).real,(np.conj(p)*z+np.conj(q)*y)*.5

def scores(r,z):
    # Three crisp inequalities. B wins if neither excursion is established.
    s=z.imag-LAMBDA*z.real
    t=np.maximum(z.imag-LAMBDA*LOW*r,BETA*(z.real-LOW*r/2))
    return np.stack([s,abs(s)-t,-s],axis=-1)

def gen_block(seed,scenes=SCENES):
    gen=rng(seed,8101)
    n=BATCH
    def uniform(a,b):return gen.uniform(a,b,n)
    lag=uniform(.25,14.)
    gain=uniform(LOW,1.35)
    r=uniform(.05,.35)
    scale=.4*(1-r)
    phase=np.exp(1j*uniform(0,2*np.pi))
    V=coefficient_covariance(PERIOD,REPEATS,1)
    # Exact linear distribution of fitted coefficients after removing an
    # intercept and an independent linear trend in each record.
    def noise():
        a=gen.multivariate_normal([0,0],V*SENSOR**2,(2,n))
        return a[:,:,0]+1j*a[:,:,1]
    eps=noise()
    eta=.4*eps+np.sqrt(.84)*noise()
    hlist=[*HS,np.where(gen.random(n)<.5,HS[0],HS[-1]),
        np.exp(uniform(np.log(HS[0]),np.log(HS[-1])))]
    flips=gen.choice([-1.,1.],size=(2,n))
    for scene in scenes:
        f=H(lag,PERIOD)
        if scene=='slow_common':f*=H(45,PERIOD)
        u=scale*(1 if scene=='matched' else phase)
        if scene=='no_modulation':u=np.zeros(n)
        signal=u*f
        # A half-period phase shift reverses the steady signal. Align signs
        # after acquisition. Both errors within a repeat get the same sign.
        shift=flips if scene in ('phase_randomized','phase_locked_lag') else 1.
        raw=signal+shift*eps
        g=gain if scene!='weak' else gain*.2
        e=shift*(eta+.35j*eps[::-1] if scene in ('serial_bias','phase_randomized') else eta)
        transport=g*signal
        if scene in ('extra_lag','phase_locked_lag'):transport*=H(3.5,PERIOD)
        null=read(raw,e)
        direct=read(raw,transport+e)
        for name,h in zip(BANDS,hlist):
            delayed=read(raw,transport*H(h,PERIOD)+e)
            a,b,c=delayed,null,direct
            if scene=='copy':c=a
            if scene=='exposure':a=b=c
            r0=a[0]
            vals=np.stack([a[1],b[1],c[1]])
            nsmall=SIZES[0]
            # Preserve moments of reference strength for the optional guard.
            coarse=np.stack((r0,r0**2,*vals),axis=0).reshape(5,-1,nsmall).mean(-1)
            yield (scene,name),coarse

def aggregate(packed,n):
    t=n//SIZES[0]
    x=packed.reshape(5,-1,t).mean(-1)
    r=x[0].real;var=(x[1].real-r*r)*n/(n-1)
    keep=r>3*np.sqrt(np.maximum(0,var/n))
    s=scores(r,x[2:])
    return s,r,keep

def run(blocks=64):
    by={(a,b):[] for a in SCENES for b in BANDS}
    for i in range(blocks):
        for key,z in gen_block(110000+i):by[key].append(z)
        if (i+1)%16==0:print('Matched repeat blocks',i+1,'/',blocks,flush=True)
    records=[]
    for (scene,h),packets in by.items():
        packed=np.concatenate(packets,axis=1)
        for n in SIZES:
            s,r,keep=aggregate(packed,n)
            stats=accuracy(s)
            total=len(keep)
            if scene in ('copy','exposure','no_modulation'):assert abs(stats['ac_accuracy']-.5)<1.e-10
            if scene in ('exposure','no_modulation'):assert abs(stats['three_accuracy']-1/3)<1.e-10
            assert np.all((s==s.max(-1,keepdims=True)).sum(-1)==1)
            good=(s.argmax(-1)==np.arange(3)[:,None])
            counts=good.sum(1)
            # One predeclared family: matched and staggered, N=2048,
            # 7 response distributions and 3 mechanisms.
            j=int(counts.min())
            bound=(betaincinv(j,total-j+1,.05/42) if j else 0.) if n==2048 and scene in ('matched','staggered') else ''
            records.append(dict(scenario=scene,half_time_band=h,N=n,groups=total,
                matched_visits_per_repeat=REPEATS,period=PERIOD,minimum_gain_assumed=LOW,
                mean_reference_power=r.mean(),weak_reference_fraction=1-keep.mean(),
                guard_correct_fraction=(good&keep).mean(),balanced_ac_margin=np.mean(s[0,:,0]-s[2,:,0]),
                simultaneous_worst_lower=bound,**stats))
    write_csv('matched_repeats',records)
    validate_randomization()

def validate_randomization():
    # Held-out N and confidence family fixed after the repeat stress sweep.
    n=2048
    scenes=('serial_bias','phase_randomized','phase_locked_lag')
    scores_by={(scene,h):[] for scene in scenes for h in BANDS}
    for seed in range(118000,118256):
        for key,z in gen_block(seed,scenes):
            s,_,_=aggregate(z,n)
            scores_by[key].append(s)
    rows=[]
    for (scene,h),packets in scores_by.items():
        s=np.concatenate(packets,axis=1)
        out=accuracy(s)
        k=s.shape[1]
        j=round(k*out['worst_recall'])
        bound=(betaincinv(j,k-j+1,.05/21) if j else 0.) if scene=='phase_randomized' else ''
        rows.append(dict(scenario=scene,half_time_band=h,N=n,groups=k,
                         simultaneous_worst_lower=bound,**out))
    write_csv('phase_confirmation',rows)

if __name__=='__main__':run()
