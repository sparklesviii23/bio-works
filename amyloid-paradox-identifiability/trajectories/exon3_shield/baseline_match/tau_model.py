"""[IN-SILICO SIMULATION] Finite ligand binding and first-hour activity dynamics."""
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.interpolate import PchipInterpolator
from scipy.optimize import least_squares

ROOT = Path(__file__).resolve().parent
DATA, OUT = ROOT/'data', ROOT/'results'
SIM, BOUND = '[IN-SILICO SIMULATION]', '[INFERRED BOUND]'
D = pd.read_csv(DATA/'cultures.csv').set_index('form')
FORMS = list(D.index)
C, A, EC, EA, P = [D[c].fillna(0.).to_numpy() for c in
                   ('mean_control','mean_amyloid','sem_control','sem_amyloid','fold')]
AXON = D.axon_ratio.fillna(D.axon_ratio.iloc[4]).to_numpy()
KD = pd.read_csv(DATA/'affinity.csv').Kd_uM[0]
EX3 = np.array([s.startswith('2N') for s in FORMS])
TAU = np.array([s!='KO_GFP' for s in FORMS],dtype=float)
H = ['H1_access','H2_coupling','H3_residence']
NULL = ['H4_noise','H4_baseline','H4_unbounded']
EXTRA = ['shared','no_gate','sorting_only','gate_sorting','power','oneN4R','oneN4R_only','common_tau']
LN2 = np.log(2.)

def save(name, table, tag=SIM):
    out = pd.DataFrame(table).copy()
    out['evidence'] = tag
    OUT.mkdir(exist_ok=True)
    out.to_csv(OUT/(name+'.csv'), index=False,float_format='%.10g')
    return out

def bound(tau, fyn=.1, kd=KD):
    """1:1 equilibrium complex, concentrations in micromolar."""
    s = tau + fyn + kd
    return 2*tau*fyn/(s+np.sqrt(s*s-4*tau*fyn))

def local_for(s, tau=.1, fyn=.1, kd=KD):
    b = bound(tau,fyn,kd)*s
    return b*(1+kd/(fyn-b))/tau

def pulse(t, half=5.):
    return min(t,1.) * np.exp(-LN2*max(t-1.,0.)/half)

def trajectory(rate, half=5., recovery=120., dt=.05, end=60., trace=False):
    """Midpoint with exact constant-rate evolution per step. Vectorized over rates."""
    y = np.zeros_like(rate,dtype=float)
    points = [y.copy()] if trace else None
    for j in range(round(end/dt)):
        u = rate*pulse((j+.5)*dt,half)
        r = u+LN2/recovery
        y += (u/r-y)*(-np.expm1(-r*dt))
        if trace:
            points.append(y.copy())
    return np.array(points) if trace else y

def response(half=5.,recovery=120.,end=60.):
    grid=np.r_[0,np.geomspace(1e-8,20,1900)]
    return PchipInterpolator(np.log1p(grid),trajectory(grid,half,recovery,end=end),extrapolate=False)

CURVE = response()
def endpoint(rate, curve=CURVE):
    return curve(np.log1p(rate))

def factors(h, s, tau=.1, fyn=.1, kd=KD):
    """Return local access per tau, coupling per complex, tau and complex ratios."""
    if h not in H:
        raise ValueError(h)
    a = s if h==H[0] else 1.
    d = s if h==H[1] else 1.
    l = local_for(s,tau,fyn,kd) if h==H[2] else 1.
    b = bound(tau*l,fyn,kd)/bound(tau,fyn,kd)
    return a,d,l,b

def pred(h,k,s,p=P,curve=CURVE):
    # k includes the reference binding fraction and absolute signal calibration.
    if h in NULL:
        return np.zeros_like(p)
    w = p/P[4]
    if h in ('no_gate','common_tau'):
        w = TAU
    if h in ('gate_sorting','sorting_only'):
        w = w * AXON[4]/AXON
    if h in H:
        a,d,_,b = factors(h,s)
        w = np.where(EX3,w*a*d*b,w)
    if h in ('gate_sorting','no_gate'):
        w = np.where(EX3,w*s,w)
    if h=='power':
        w = (p/max(p[:6]))**s
    if h=='oneN4R':
        w = w * np.where(np.arange(8)==4,1.,s)
    if h=='oneN4R_only':
        w = np.eye(8)[4]
    return endpoint(k*w,curve)

def mapping(h,g,k,s,p=P,curve=CURVE):
    # Forecast exposed proportion A = m * true_control + q
    x = pred(h,k,s,p,curve)
    if h in NULL[1:]:
        return np.full_like(x,1.-k), np.full_like(x,58*k-g), x
    return 1.-x, -g*(1.-x), x

def fit(h, a=A, c=C, p=P, idx=None, fixed=None, curve=CURVE, rho=0., scale=1.):
    if h not in H+NULL+EXTRA:
        raise ValueError(h)
    if idx is None:
        idx = np.arange(8)
    x0, lo, hi = [-1.],[-30.],[30.]
    if h!='H4_noise':
        x0.append(.3 if h in NULL else .03)
        lo.append(-4. if h==NULL[2] else 0.)
        hi.append(5. if h==NULL[2] else 1.)
    if fixed is None and h in H+['no_gate','gate_sorting','power','oneN4R']:
        x0.append(5. if h=='power' else .2)
        lo.append(1. if h=='power' else 0.)
        hi.append(32. if h=='power' else 1.)
    def unpack(v):
        return v[0],(v[1] if len(v)>1 else 0.),(v[2] if len(v)>2 else (1. if fixed is None else fixed))
    def residual(v,full=False):
        g,k,s = unpack(v)
        m,q,x = mapping(h,g,k,s,p,curve)
        var = (m*EC)**2+EA**2-2*m*rho*EA*EC
        e = m*c+q-a
        z = e/np.sqrt(var*scale)
        if full:
            ct = c-(m*EC**2-rho*EC*EA)*e/var
            return z,ct,c-(m*c+q),x
        return z[idx]
    res = least_squares(residual, x0, bounds=(lo,hi),ftol=1e-10,xtol=1e-10,gtol=1e-10)
    if not res.success:
        raise RuntimeError(res.message)
    g,k,s = unpack(res.x)
    z,ct,y,x = residual(res.x,True)
    return dict(model=h,n=len(idx),params=len(x0),g=g,k=k,s=s,rss=z[idx]@z[idx],
                loss=y,response=x,z=z,latent_C=ct)
