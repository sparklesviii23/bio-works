"""Count how often the ideal sign criterion survives individual exposure and noise."""
from .experiment import *
from .observations import obs
from contrast.check import contrast_weights
from .biology import LN2

def run():
    e,v=setup('D4',Scenario(),HELD,709)
    b=v[1];s=e.schedule
    def when(t):
        j=np.where(s.planned==t)[0][0]
        return np.where(s.skipped[j],10**6,s.delivered[j])
    first=when(90)
    w=contrast_weights(b.days,b.date,b.seen,(first[:,None],when(146)[:,None]))[:,1]
    use=(w>0).any(1)
    early=-np.minimum(w,0)
    post=np.maximum(w,0)
    gidx=np.arange(e.p.n)
    start=(np.minimum(first,96)-START)*len(e.dt)
    Xmax=np.maximum.reduce([e.a[start+j,gidx] for j in range(6*len(e.dt))])
    endday=np.max(np.where(post>0,b.date,0),axis=1)
    delta=endday+.5-first
    assert np.all((delta[use]>0)&(delta[use]<=5.5))
    def dot(z,a=w):return np.sum(z*a,axis=-1)
    u=obs(e.c[e.loc::len(e.dt)],b.date)
    gain=(1-RESIDUAL)*b.sensitivity
    out=[];windows=[]
    for h in HS:
        state=response(e,h)
        X=state.x[start-1,gidx]
        E=dot(obs(state.x[e.loc::len(e.dt)],b.date),early)
        with np.errstate(divide='ignore',invalid='ignore'):
            limit=np.where((X<E)&(E<Xmax),np.log((Xmax-X)/(Xmax-E))/state.k,0.)
        cert=use&(delta<limit)&(dot(u)>0)
        x=obs(state.x[e.loc::len(e.dt)],b.date)
        sign=(dot(x)<0)&(dot(u)>0)
        assert np.all(sign[cert])
        aa,_,cc=state.read_sensor()
        fa=obs(aa,b.date);fc=obs(cc,b.date)
        measured=(dot(fa)<0)&(dot(fc)>0)
        za=b.base+SENSOR*b.white+fa*gain
        zc=b.base+SENSOR*b.white+fc*gain
        noisy=(dot(za)<0)&(dot(zc)>0)
        def frac(y):return float(y[use].mean())
        out.append(dict(h_days=h,n=e.p.n,eligible=int(use.sum()),sufficient_bound_both_signs=frac(cert),
               exact_latent_both_signs=frac(sign),filtered_both_signs=frac(measured),
               noisy_both_signs=frac(noisy),noisy_A_negative=frac(dot(za)<0),noisy_C_positive=frac(dot(zc)>0),
               group_A=frac(dot(za)),group_B=frac(dot(b.base+SENSOR*b.white)),group_C=frac(dot(zc)),
               median_bound_days=np.median(limit[use]),lower_decile_bound_days=np.quantile(limit[use],.1)))
        for j in range(14):
            rows=np.where(use)[0]
            dates=first[rows]+j-START
            A=(aa[dates,rows]-dot(fa,early)[rows])*gain[rows,0]
            C=(cc[dates,rows]-dot(fc,early)[rows])*gain[rows,0]
            windows.append(dict(label=LABEL,h_days=h,post_time=j+.5,eligible=len(rows),A=float(A.mean()),B=0.,
                                C=float(C.mean()),person_sign_pair=float(((A<0)&(C>0)).mean())))
    write_csv('paired_signs',out)
    write_csv('timing_window',windows)
if __name__=='__main__':run()
