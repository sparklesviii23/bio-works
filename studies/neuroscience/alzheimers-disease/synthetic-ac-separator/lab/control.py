"""Filter-calibration experiment on a deliberately controlled sinusoidal input.

This companion experiment concerns the effective input, with no arbitrary
mapping from serum or a treatment calendar. It does not enter the D4 scores.
"""
from .config import *
from .metrics import accuracy

F=2*np.pi/np.log(2)
PERIOD=F*np.sqrt(HS[0]*HS[-1])
TRIALS=4000
AMP=.4*(1-RESIDUAL)

def H(h,period):
    """Lag is a positive sine coefficient for an input cosine."""
    return 1/(1-1j*F*h/period)

def closest(z,period,tuned=None):
    if tuned is not None:d=abs(z-H(tuned,period))
    else:
        a,b=np.angle(H(np.array([HS[0],HS[-1]]),period)-.5)
        t=np.angle(z-.5)
        dist=np.abs(np.abs(z-.5)-.5)
        endpoints=np.minimum(abs(z-H(HS[0],period)),abs(z-H(HS[-1],period)))
        d=np.where((t>=a)&(t<=b),dist,endpoints)
    return -np.stack([d,abs(z),abs(z-1)],-1)

def coefficient_covariance(period,visits,cycles):
    t=np.arange(visits)*period*cycles/visits
    a=t*2*np.pi/period
    X=np.stack([np.ones_like(t),t/t[-1],np.cos(a),np.sin(a)],axis=1)
    K=np.linalg.pinv(X)[-2:]
    R=.6*np.eye(visits)+.4*np.exp(-abs(t[None,:]-t[:,None])/3.8)
    return K@R@K.T

def simulate(h,period,mode,seed,visits=48,cycles=2,sigma=SENSOR,N=NREF,tuned=False):
    """Simulate joint fitted cosine/sine coefficients, avoiding synthetic time grids
    in the score loop. Independent channels and Gaussian longitudinal errors.
    """
    generator=rng(7310,seed)
    V=coefficient_covariance(period,visits,cycles)
    def noise():
        t=generator.multivariate_normal([0,0],V*sigma*sigma/N,(3,TRIALS))
        return t[:,:,0]+1j*t[:,:,1]
    a=H(h,period)
    base=H(3,period)
    true=np.array([a,0,1.])[:,None]
    signal_filter=np.full((3,1),base)
    control_filter=np.full((3,1),base)
    if mode=='long_common':
        control_filter[:]=H(45,period)
        signal_filter[:]=H(45,period)
    if mode in ('alias','calibrated_alias'):
        # C with an extra h-day lag has exactly A's measured response.
        signal_filter[2]*=a
    if mode in ('unequal','calibrated_unequal'):
        signal_filter[:]=H(14,period)
    if mode=='input_only':true[:]=1.
    observed=(AMP*signal_filter*true+noise())/(AMP*control_filter+noise())
    if mode.startswith('calibrated'):
        measured_ratio=(AMP*signal_filter+noise())/(AMP*control_filter+noise())
        observed/=measured_ratio
    score=closest(observed,period,h if tuned else None)
    return dict(response_half_days=h,period_days=period,known_speed=int(tuned),scenario=mode,N=N,
           visits=visits,cycles=cycles,extra_calibration_visits=visits if mode.startswith('calibrated') else 0,
           trials_per_class=TRIALS,sd=sigma,reference_amplitude=abs(AMP*control_filter[0,0]),**accuracy(score))

def run():
    out=[];curve=[]
    for i,h in enumerate(HS):
        for p in np.geomspace(5.,1800.,96):
            a=H(h,p)
            x=a.real;y=a.imag
            delta=abs(1-a)/(1+abs(a))
            curve.append(dict(label=LABEL,h_days=h,period_days=p,real=x,imaginary=y,
                       relative_amplitude=abs(a),phase_degrees=np.degrees(np.angle(a)),
                       area_per_squared_amplitude=np.pi*y,nearest_error_radius=min(abs(a),abs(a-1))/2,
                       mismatch_limit=delta))
        for mode in ('shared','long_common','alias','calibrated_alias','unequal','calibrated_unequal','input_only'):
            for tuned in (False,True):
                p=F*h if tuned else PERIOD
                for n in (64,NREF,1024):
                    for v in [24,48]:
                        out.append(simulate(h,p,mode,80000+i*5000+n*2+v,visits=v,N=n,tuned=tuned))
    write_csv('control_experiment',out)
    write_csv('frequency',curve)
    print('Harmonic comparisons',len(out),'shared period',round(PERIOD,5),flush=True)

if __name__=='__main__':run()
