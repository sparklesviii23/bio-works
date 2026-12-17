"""Dimensionless periodic dynamics. No patient schedule or drug response."""
from common import np,pd,save
from scipy.linalg import solve_continuous_lyapunov
from scipy.special import lambertw
from scipy.optimize import brentq
from bleed_exposure import generator
import mpmath as mp

def spectrum():
    # Dimensionless time. The slowest decay rate is one.
    a=-generator[0,0]
    z=-generator[2,2]
    vals=np.linalg.eigvals(-generator[1:,1:])
    assert np.max(abs(vals.imag))<1e-14
    b,c=np.sort(vals.real)
    assert 0<b<z<c and a>0
    A=generator/b
    ratios=np.array([a,b,c,z])/b
    u=np.array([1.,0.,0.])
    v=np.array([0.,1.,0.])
    W=solve_continuous_lyapunov(A.T,-np.outer(v,v))
    assert np.linalg.eigvalsh(W).min()>0 and abs(A.T@W+W@A+np.outer(v,v)).max()<1e-10
    poles,R=np.linalg.eig(A)
    assert np.max(abs(poles.imag))<1e-14 and np.max(abs(R.imag))<1e-14
    poles,R=poles.real,R.real
    assert np.max(poles)<0
    S=np.linalg.inv(R)
    def prop(t):
        return (R*np.exp(t*poles))@S
    def energy(T,w,phases):
        # A periodic state immediately before the first impulse.
        order=np.argsort(phases)
        phases=phases[order];w=w[order]
        phases=phases-phases[0]
        initial=np.linalg.solve(np.eye(3)-prop(T),sum(prop((1-s)*T)@u*q for s,q in zip(phases,w)))
        now=initial.copy();m=0.;m2=0.
        for f,q in zip(np.diff(np.r_[phases,1.]),w):
            now+=q*u
            end=prop(T*f)@now
            m+=v@np.linalg.solve(A,end-now)
            m2+=now@W@now-end@W@end
            now=end
        assert np.max(abs(initial-now))<1e-10 and abs(m+v@np.linalg.solve(A,u))<1e-10
        return T*m2/(m*m)-1
    return ratios,energy

def discrete():
    pars,energy=spectrum()
    a,b,c,z=pars
    constant=(a*b*c/z)**2
    nmax=2048
    rng=np.random.default_rng(11604)
    results=[]
    for T in [.5,1.,2.,4.,8.]:
        omegas=2*np.pi/T*np.arange(1,nmax+1)
        w2=omegas**2
        mag=constant*(w2+z*z)/((w2+a*a)*(w2+b*b)*(w2+c*c))
        bound=2*constant*(T/(2*np.pi))**4/(3*nmax**3)
        for k in range(2,10):
            equal=np.full(k,1/k)
            phases=np.arange(k)/k
            best=energy(T,equal,phases)
            direct=2*mag[k-1::k].sum()
            error=best-direct
            assert -1e-10<=error<=bound+1e-10
            stress=[];check=[];gaps=[]
            for rep in range(64):
                amp=equal if rep%3==0 else rng.dirichlet(np.ones(k)*2)
                ph=phases if rep%3==1 else rng.uniform(size=k)
                alt=energy(T,amp,ph)
                stress.append(alt-best)
                if rep<9:
                    f=sum(x*np.exp(1j*omegas*T*y) for x,y in zip(amp,ph))
                    guess=2*np.sum(mag*abs(f)**2)
                    diff=alt-guess
                    assert -1e-10<=diff<=bound+1e-10
                    check.append(diff)
                assert alt+1e-10>=best
            results.append(dict(period_units=T,pulses=k,variance_over_mean_squared=best,
                         spectral=direct,omitted_limit=bound,residual=error,
                         n_random=len(stress),minimum_gap=min(stress),median_gap=np.median(stress),
                         n_crosschecks=len(check)+1,max_difference=max(check+[error]),
                         absorption=a,slow=b,fast=c,zero=z))
    save(results,"periodic_spectral")
    d=pd.DataFrame(results)
    print(d[['n_random','n_crosschecks']].sum().to_dict(),d[['max_difference','omitted_limit']].max().to_dict())

def level_crossing(x,dt,s):
    if s=="linear":return x*np.exp(-dt)
    # g(x)=x/(1+x). Invert x+log x as a function of time.
    return float(lambertw(x*np.exp(x-dt)).real)
def equal_levels(T,total,m,s):
    u=total/m
    a=u/np.expm1(T/m-(u if s=="saturating" else 0))
    return a,a+u
def trajectory(ht,dt,s):
    def oneperiod(t):
        peaks=[];troughs=[]
        for x,h in zip(ht,dt):
            peaks.append(t+x)
            t=level_crossing(t+x,h,s)
            troughs.append(t)
        return np.array(peaks),np.array(troughs)
    x=brentq(lambda x:oneperiod(x)[1][-1]-x,0,50,xtol=1e-14)
    pk,tr=oneperiod(x)
    assert abs(np.sum(pk-tr)-ht.sum())<1e-10
    return pk,tr
def nonlinear():
    # Integrate functions of the instantaneous clearance, exactly by primitives.
    rng=np.random.default_rng(9940)
    out=[]
    for law in ["linear","saturating"]:
        def energy(x):
            return x*x*.5 if law=="linear" else x-np.log1p(x)
        def benefit(x):
            return np.log1p(x) if law=="linear" else .5*x+.25*np.log1p(2*x)
        def length(x):
            return np.log(x)+(x if law=="saturating" else 0.)
        for T in [.5,1.,2.,4.,8.]:
            for m in [2,3,4,8]:
                total=.5*T
                a,b=equal_levels(T,total,m,law)
                assert abs(m*(length(b)-length(a))-T)<1e-10
                quad=m*(energy(b)-energy(a))/T
                concave=m*(benefit(b)-benefit(a))/T
                gaps=[]
                for k in range(64):
                    w=rng.dirichlet(np.ones(m)*1.5)
                    dt=rng.dirichlet(np.ones(m)*1.5)
                    p,q=trajectory(w*total,T*dt,law)
                    assert abs(sum(length(p)-length(q))-T)<1e-9
                    gaps.append([p.max()-b,a-q.min(),sum(energy(p)-energy(q))/T-quad,
                                 concave-sum(benefit(p)-benefit(q))/T])
                gap=np.array(gaps)
                assert gap.min()>-1e-10
                out.append(dict(clearance=law,T=T,m=m,mean_flux=total/T,minimum=a,maximum=b,quadratic=quad,
                         concave=concave,comparisons=len(gap),peak_gap=gap[:,0].min(),trough_gap=gap[:,1].min(),
                         min_quadratic_gap=gap[:,2].min(),min_concave_gap=gap[:,3].min()))
    save(out,"periodic_scalar")
    print(len(out),min(v["min_quadratic_gap"] for v in out))

def positive_basis():
    # Independent finite verification of the Newton basis identities. The text
    # supplies a proof for every number of nodes.
    rows=[]
    mp.mp.dps=90
    for m in range(2,49):
        nodes=sorted(mp.cos(2*mp.pi*i/m) for i in range(1,m))
        A=[[1.]]
        for k in range(1,m):
            cc=[1.]
            for j in range(1,k+1):
                cc.append(cc[-1]*mp.sin((k-j+1)*mp.pi/m)/mp.sin(j*mp.pi/m))
            A.append(cc)
        actual=np.array([1.])
        err=[]
        for j in range(1,m-1):
            actual=np.convolve(actual,[.5,-nodes[j-1],.5])
            i=j if (j-(m-1))%2==0 else j-1
            q=np.convolve(A[i],A[2*j-i])*2.**(-j)
            diff=max(abs(actual-q))/max(1,max(q))
            err.append(float(diff))
            assert all(q>0)
        rows.append(dict(m=m,nodes=len(nodes),checks=len(err),max_scaled_error=max([0]+err)))
    assert max(x["max_scaled_error"] for x in rows)<1e-60
    save(rows,"periodic_basis")

if __name__=="__main__":
    discrete()
    nonlinear()
    positive_basis()
