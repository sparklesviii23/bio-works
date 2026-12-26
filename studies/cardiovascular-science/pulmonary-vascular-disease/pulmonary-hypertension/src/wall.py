"""Static inversion for an incompressible, isotropic neo-Hookean cylinder.

Lengths, pressure and moduli are dimensionless. No clinical observations.
"""
from common import np,pd,save
from scipy.integrate import quad
from scipy.optimize import brentq
import sympy as sp


def basis(z,w):
    # Pressure = p0 + mu*(basis[1] + A^2*basis[2]).
    z=np.asarray(z,dtype=float)
    return np.column_stack([np.ones_like(z),.5*(-np.log1p(w/z)+w/(z+w)),-.5*w/(z*(z+w))])


def pressure(z,a,w,m,offset=0):
    # a = squared unloaded inner radius, w = difference of squared radii.
    return offset+.5*m*(np.log1p(w/a)-np.log1p(w/z)+(z-a)*w/(z*(z+w)))


def integrate(z,a,w,m,lam):
    c=z-a/lam
    def stress(r):
        r0sq=a+lam*(r*r-z)
        return m*(r*r/r0sq-r0sq/(r*r*lam**2))/r
    return quad(stress,np.sqrt(z),np.sqrt(z+w/lam),epsabs=1e-12)[0]


def verify():
    z,a,w,m,t,u=sp.symbols('z a w m t u',positive=True)
    p=m/2*(sp.log((a+w)*z/a/(z+w))+(z-a)*(1/z-1/(z+w)))
    der=m*w/2*((2*a+w)*z+a*w)/(z**2*(z+w)**2)
    assert sp.simplify(sp.diff(p,z)-der)==0
    x,y=sp.symbols('x y',positive=True)
    b=m*a
    C=b*w+m*w**2/2
    D=b*w**2/2
    K=w**2*(b+m*w)/((w+x)*(w+y))
    mp=-2*K*(w*(x+y)+3*x*y)/w**4
    bp=2*K*x*y/w**3
    assert sp.simplify(b+w*bp+w*m+w**2*mp/2-K)==0
    Dp=b*w+w**2*bp/2
    assert sp.simplify((K*z+Dp)*(z+w)-2*(C*z+D)-K*(z-x)*(z-y))==0
    assert sp.simplify(der.subs(z,a)-m*w/(a*(a+w)))==0
    assert sp.simplify(p.subs({w:w*t,a:a*t,m:m*t,z:z*t},simultaneous=True)-p*t)==0
    d=a*w/(2*a+w)
    e=a*(w+u)/(2*a+w+u)
    ratio=(e-d)*(z+w)*(z+w+u)/(2*u*(z+d)*(z+e))
    assert sp.simplify(ratio-a**2*(z+w)*(z+w+u)/(((2*a+w)*z+a*w)*((2*a+w+u)*z+a*(w+u))))==0
    out=[]
    for h in (.025,.05,.1,.2,.4):
        for growth in (.02,.05,.15,.25,.5):
            for lam in (.8,1.,1.4,2.):
                a,w,m=1.,h*(h+2),37.
                z=(1+growth)**2/lam
                obs=integrate(z,a,w,m,lam)
                calc=pressure(z,a/lam,w/lam,m/lam)
                scaled=integrate(z,1.7*a,1.7*w,1.7*m,1.7*lam)
                err=max(abs(calc-obs),abs(scaled-obs))
                assert err<1.e-11
                out.append(dict(h=h,growth=growth,stretch=lam,z=z,integral=obs,formula=calc,scaled=scaled,error=err))
    save(out,'wall_forward')


def solve3(z,p,w):
    i,m,ma=np.linalg.solve(basis(z[:3],w),p[:3])
    a=ma/m
    if a<=0 or m<=0: return None
    d=i-.5*m*np.log1p(w/a)
    return a,m,d


def invert():
    out=[]
    for h in (.05,.10,.20):
        w=h*(2+h)
        for span in (.02,.05,.1,.2,.4):
            z=np.linspace(1.05,1.05+span,4)**2
            y=pressure(z,1.,w,37.,1.)
            for factor in (.5,.75,.9,.99,.995,.999,1,1.001,1.005,1.01,1.1,1.25,1.5,2):
                v=w*factor
                q=solve3(z,y,v)
                if q is None:continue
                a,m,d=q
                y2=pressure(z,a,v,m,d)
                err=np.max(abs(y2[:3]-y[:3]))
                assert err<1e-10
                out.append(dict(h=h,span=span,w_ratio=factor,fitted_a=a,fitted_mu=m,fitted_h=np.sqrt(a+v)-np.sqrt(a),fitted_offset=d,positive_distension=a<z.min(),first3=err,diff4=y2[-1]-y[-1],diff4_by_span=(y2[-1]-y[-1])/np.ptp(y)))
    save(out,'wall_three')
    checks=[]
    for h in (.05,.10,.20):
        w=h*(2+h)
        for span in (.05,.1,.2,.4):
            z=np.linspace(1.05,1.05+span,4)**2
            y=pressure(z,1.,w,37.,1.)
            def residual(v):
                t,m,d=solve3(z,y,v)
                return pressure(z[-1],t,v,m,d)-y[-1]
            v=brentq(residual,.995*w,1.005*w,xtol=1e-12)
            a,m,d=solve3(z,y,v)
            err=np.max(abs(np.array([a-1,v/w-1,m/37-1,d-1])))
            assert err<1e-4
            def residual0(v):
                return solve3(z,y,v)[2]-1
            g=brentq(residual0,.995*w,1.005*w,xtol=1e-12)
            a3,m3,d3=solve3(z,y,g)
            err3=np.max(abs(np.array([a3-1,g/w-1,m3/37-1,d3-1])))
            assert err3<1e-6
            checks.append(dict(h=h,span=span,squared_inner=a,w=v,mu=m,offset=d,error=err,a3=a3,w3=g,m3=m3,error3=err3))
    save(checks,'wall_four')


def g(r,h):
    # P/m for unloaded inner radius one. Avoid cancellation at h = 0.
    z=r**2
    if h==0:return (1-1/z**2)/2  # limit per unit w
    if h==np.inf:return .5*(np.log(z)+1-1/z)
    w=h*(2+h)
    return .5*(np.log1p((z-1)*w/(z+w))+(z-1)*w/(z*(z+w)))


def bound(r1,r2,p1,p2,err,dr):
    # Each pressure has independent absolute uncertainty err. The radii have
    # independent absolute uncertainty dr. The reference radius is assumed exact.
    assert 1<r1-dr<=r1+dr<r2-dr and 0<p1-err and p1+err<p2-err
    def inverse(u,v,ratio):
        # g(v,h)/g(u,h) is strictly increasing with thickness h at v>u>1
        if ratio<=g(v,0)/g(u,0):return 0.
        if ratio>=g(v,np.inf)/g(u,np.inf):return np.inf
        def f(q):
            h=q/(1-q) if q<1 else np.inf
            return g(v,h)/g(u,h)-ratio
        q=brentq(f,0,1,xtol=1e-14)
        return q/(1-q)
    low=inverse(r1-dr,r2+dr,(p2-err)/(p1+err))
    high=inverse(r1+dr,r2-dr,(p2+err)/(p1-err))
    return low, high


def precision():
    out=[]
    for h in (.05,.1,.2):
        for r2 in (1.1,1.15,1.25,1.45):
            r1=1.05
            p1,p2=37*g(r1,h),37*g(r2,h)
            for dr in [0,.0001,.001,.005]:
                for err in [0,.0001,.001,.005,.01,.025]:
                    low,high=bound(r1,r2,p1,p2,err*p2,dr)
                    assert low-1e-10<=h<=high+1e-10
                    out.append(dict(h=h,r1=r1,r2=r2,radius_error=dr,pressure_fraction=err,lower=low,upper=high,arbitrary_thin=low==0,arbitrary_thick=np.isinf(high)))
    save(out,'wall_precision')


if __name__=='__main__':
    verify()
    invert()
    precision()
