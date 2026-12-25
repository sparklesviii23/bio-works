"""Random and structured models tested against every upper bound (r = 1)."""
import numpy as np
from scipy.linalg import expm
from scipy.special import ive

rng = np.random.default_rng(1)

def curve(P, D, f, w, ts):
    M = len(w); K = f*P + (1-f)*D
    A = np.vstack([(K-np.eye(M)).T, np.ones(M)])
    p = np.linalg.lstsq(A, np.r_[np.zeros(M), 1], rcond=None)[0]
    d = 2*f*(1-f)*p@(P-D)
    S = np.array([d@expm(t*(K-np.eye(M)))@w for t in ts])
    c = []; v = w.copy()
    for _ in range(4000):
        c.append(d@v); v = K@v
    return S, np.array(c), p

def random_model(M):
    kind = rng.integers(3)
    if kind == 0:                                  # deterministic machine
        P = np.eye(M)[rng.integers(M, size=M)]; D = np.eye(M)[rng.integers(M, size=M)]
    elif kind == 1:                                # sparse Dirichlet
        P = rng.dirichlet(np.full(M, .15), M); D = rng.dirichlet(np.full(M, .15), M)
    else:                                          # noisy chain
        P = np.eye(M, k=1); P[-1, -1] = 1; D = np.eye(M, k=-1); D[0, 0] = 1
        a = rng.random((M, 1))**2; e = rng.random((M, 1))**2
        P = a*P + (1-a)*np.eye(M); D = e*D + (1-e)*np.eye(M)
    return P, D, rng.uniform(.05, .95), rng.choice([-1., 1.], M)

ts = np.array([.1, .3, .5232, 1, 2, 4, 8, 16, 32, 64])
worst = dict(l2=0, info=0, exact=0, bessel=0)
n = 0
for _ in range(3000):
    M = int(rng.integers(2, 9)); P, D, f, w = random_model(M)
    S, c, p = curve(P, D, f, w, ts); S = abs(S); n += 1
    s2 = 4*f*(1-f)
    worst['l2'] = max(worst['l2'], (S/np.sqrt(s2*ive(0, 2*ts))).max())
    worst['info'] = max(worst['info'], (S/np.sqrt(2*s2*np.log(M)/ts)).max())
    worst['exact'] = max(worst['exact'], (S[:3]/np.exp(-ts[:3])).max())
    worst['bessel'] = max(worst['bessel'], (c**2).sum()/s2)
print('models', n, 'largest ratio (value / bound), must be <= 1:', {k: round(float(v), 6) for k, v in worst.items()})
assert max(worst.values()) <= 1+1e-9
