"""Independent analytic checks of the simulator, timing and signal definitions."""
from lab.config import *
from lab.biology import *
from lab.observations import *
from lab.experiment import setup
from lab.control import H,closest,F,PERIOD
from lab.figures import ramp
from scipy.linalg import expm
from scipy.integrate import quad
import pytest

def test_two_compartment_simulator_against_matrix_exponential():
    s=Scenario(skip=0,delay=0)
    p=people(8,11,s);e=exposure(p,plan('gap90'),s)
    # Verify both baseline accumulation and one-hour rectangular input using
    # a direct compartment mass model, independent of the two-mode formula.
    for i in range(p.n):
        A=np.array([[-(p.cl[i]+p.q)/p.v1[i],p.q/p.v2[i]],[p.q/p.v1[i],-p.q/p.v2[i]]])
        u=np.array([10*p.kg,0.])
        end=np.linalg.solve(A,(expm(A)-np.eye(2))@u)
        prior=np.linalg.solve(np.eye(2)-expm(A*14*24),expm(A*(14*24-1))@end)
        for j,t in enumerate((.5,6.5,18.)):
            if t<=1:ref=expm(A*t)@prior+np.linalg.solve(A,(expm(A*t)-np.eye(2))@u)
            else:ref=expm(A*(t-1))@(expm(A)@prior+end)
            assert e.conc[j,i]==pytest.approx(ref[0]/p.v1[i],rel=3e-7)
        assert np.allclose(e.conc[:42,i],e.conc[42:84,i],rtol=3e-6)

@pytest.mark.parametrize('day',[14,28])
def test_periodic_state_and_cumulative_closure(day):
    s=Scenario(skip=0,delay=0,dropout=0)
    e=exposure(people(80,333,s),plan('monthly' if day==28 else 'continuation'),s)
    w=response(e,7.)
    n=day*len(e.dt)
    assert np.max(abs(w.x[n-1]-w.x0))<1e-6
    assert np.max(abs(w.x[:n]-w.x[n:2*n]))<1e-6
    assert np.max(abs(w.integralA[day]-w.integralA[0]))<1e-5
    assert np.max(abs(w.integralC[day]-w.integralC[0]))<1e-5

@pytest.mark.parametrize('h',[3.,3.5,14.,90.,365.])
def test_positive_area_and_simple_closing_identity(h):
    t,u,x=ramp(h,.15)
    rate=(u-x)*LN2/h
    loop=-np.trapezoid(x,u)
    end=.5*((x[-1]-u[0])**2-(x[0]-u[0])**2)
    assert loop>0 and abs(loop-end-h/LN2*np.trapezoid(rate**2,t))<3.e-5
    assert abs(np.trapezoid(u**3,u))<1.e-12
    assert abs(np.trapezoid(np.ones_like(u),u))<1.e-12

def test_five_reading_separator_under_affine_rate_drift():
    for h in HS:
        d=2.7466*h;k=LN2/h;r=.15;z=np.exp(-k*d)
        ts=np.array([-d,0,d,2*d,3*d])
        drift=2.3*ts+.003*ts**2
        for model in CLASSES:
            y=np.array([t if t<=0 or model=='B' else r*t+(1-r)*(-np.expm1(-k*t))/k if model=='A' else r*t for t in ts])
            Q,P=np.diff(np.diff(y+drift)/d,n=2)
            assert (P>1.e-8)==(model=='A')
            if model=='C':assert abs(Q-(1-r))<1.e-12
            if model=='B':assert max(abs(P),abs(Q))<1.e-12
            if model=='A':assert abs(P-(1-r)*(1-z)**3/(k*d))<1.e-12

def test_sensor_cascade_equal_constants_and_different_constants():
    u=np.zeros((100,2));u[25:]=1
    k=np.array([.3,.7]);dt=np.array([.2])
    x,x0=advance(u,k,dt,10)
    y=marker(u,LN2/.3,dt,10,x,x0,k)
    t=np.arange(1,76)*dt[0]
    assert np.allclose(y[25:,0],1-np.exp(-.3*t)*(1+.3*t))
    expected=1-(.7*np.exp(-.3*t)-.3*np.exp(-.7*t))/.4
    assert np.allclose(y[25:,1],expected)

def test_harmonic_common_filter_and_worst_distance():
    t=np.geomspace(3.5,90,1201)
    h=H(t,PERIOD)
    assert np.allclose(abs(h-.5),.5)
    assert np.all(closest(h,PERIOD).argmax(-1)==0)
    assert abs(abs(h[0]-1)-abs(h[-1]))<1.e-12
    assert np.allclose(H(14,F*14),.5+.5j)
    for lag in (.01,1.,14.,250.):
        f=H(lag,PERIOD)
        assert np.max(abs(h*f/f-h))<1.e-14
    error=abs(1-H(14,F*14))/(1+abs(H(14,F*14)))
    assert np.isclose(error,np.sqrt(2)-1)

def test_aliased_sensor_and_missingness_and_early_timing():
    for sc in [Scenario(hidden_delay=True),Scenario(coupling=0.),Scenario(informative=True,dropout=.13)]:
        e,v=setup('D4',sc,900,1653)
        w=response(e,14)
        a,b,c=w.read_sensor()
        if sc.hidden_delay or sc.coupling==0:assert np.array_equal(a,c)
        if sc.coupling==0:assert np.array_equal(a,b)
        if sc.informative:
            x=e.schedule.early
            assert np.all(e.schedule.skipped[e.schedule.planned==0][:,x])
            assert e.p.response[x].mean()>e.p.response[~x].mean()
        sample=assemble(w,v)
        z=sample.noisy(.8,.15)
        assert np.all(z[:,:,-11:][:,~v[-1].seen[:,1:]]==0.)
        flat=sample.noisy(.8,1.)
        assert np.array_equal(flat[0],flat[1]) and np.array_equal(flat[0],flat[2])

def test_clinical_rounding_and_noise_redraw():
    assert np.array_equal(round_score(np.array([-6.,0.,.24,.25,17.8,20.])),[0,0,0,.5,18,18])
    s=Scenario()
    e,v=setup('D1',s,250,42)
    obs=assemble(response(e,14.),v)
    assert not np.array_equal(obs.noisy(CDR,.15),obs.noisy(2*CDR,.15))
    assert np.max(abs(v[0].days-v[0].date))==8
    for m in (-.35,.8,2.1,17.4):
        ref=mean_score(np.array([m]),.72)[0]
        u=np.random.default_rng(42).normal(m,.72,100000)
        assert abs(round_score(u).mean()-ref)<.01
