"""Exponent estimates from data/samples.npz: local slopes for two observables, and joint fits log y = a_m + zeta ln L + B_m L^-omega.
"python analyse.py two" repeats the main fits with two correction terms."""
import numpy as np, os
from scipy.stats import chi2
D = np.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../data/samples.npz')); names = {'0': 'Gaussian', '1': 'exponential', '5': 'uniform', '6': 'sequence, spread', '2': 'sequence, equal'}
def batches(m, o):
    for N in ('4000', '8000', '16000'):
        if f'{m}_{N}' in D:
            A = D[f'{m}_{N}'][:, :, o].astype(float); mu = A.mean(0); yield D[f'{m}_{N}_L'].astype(float), np.log(mu), np.cov(A.T)/len(A)/np.outer(mu, mu), len(A)
cache = {(m, o): list(batches(m, o)) for m in names for o in (0, 1)}
def slopes(m, o):
    acc = {}
    for L, y, C, n in cache[m, o]:
        for i in range(len(L)-1):
            v = (C[i, i]+C[i+1, i+1]-2*C[i, i+1])/np.log(2)**2; k = int(L[i]); a = acc.setdefault(k, [0, 0]); a[0] += (y[i+1]-y[i])/np.log(L[i+1]/L[i])/v; a[1] += 1/v
    return {k: (a[0]/a[1], a[1]**-.5) for k, a in sorted(acc.items())}
def lin(ms, Lmin, om, z, obs):                                         # om: tuple of correction exponents shared by all models
    A, Y = [], []; P = [(m, o) for m in ms for o in obs]; q = 1+len(om)
    for k, (m, o) in enumerate(P):
        for L, y, C, n in cache[m, o]:
            s = L >= Lmin; W = np.linalg.cholesky(np.linalg.inv(C[np.ix_(s, s)])).T; X = np.zeros((s.sum(), 1+q*len(P)))
            X[:, 0] = np.log(L[s]); X[:, 1+q*k] = 1
            for i, w in enumerate(om): X[:, 2+q*k+i] = (L[s]/Lmin)**-w
            Y.append(W@(y[s]-(z or 0)*np.log(L[s]))); A.append(W@(X if z is None else X[:, 1:]))
    A, Y = np.vstack(A), np.concatenate(Y); b, _, rk, _ = np.linalg.lstsq(A, Y, rcond=1e-10); return ((Y-A@b)**2).sum(), len(Y)-A.shape[1]-len(om), b[0]
ONE = [(w,) for w in np.arange(.1, 2.01, .025)]; TWO = [(a, b) for a in np.arange(.1, 1.95, .1) for b in np.arange(a+.1, 2.05, .1)]
def scan(ms, Lmin, z=None, obs=(0,), om=ONE): return min((lin(ms, Lmin, o, z, obs)+(o,) for o in om), key=lambda r: r[0])
def report(label, ms, Lmin, obs=(0,), om=ONE):
    c, d, z0, o = scan(ms, Lmin, None, obs, om); zs = np.r_[np.arange(.45, .7501, .003 if om is ONE else .015), z0]; p = np.array([scan(ms, Lmin, z, obs, om)[0] for z in zs]); k = zs[p <= c+3.84]; c2, d2, _, o2 = scan(ms, Lmin, 2/3, obs, om)
    f = lambda t: ','.join('%.2f' % v for v in t)
    print(f'{label}, L>={Lmin}: zeta={z0:.3f} 95%[{k.min():.3f},{k.max():.3f}] omega={f(o)} chi2={c:.1f}/{d} p={chi2.sf(c, d):.1e} | zeta=2/3: omega={f(o2)} chi2={c2:.1f}/{d2} rise={c2-c:.1f}', flush=True)
if __name__ == '__main__':
    import sys
    if sys.argv[1:] == ['two']:
        for o, t in ((0, 'height'), (1, 'pairs')): report('G,E,U '+t+' two corrections', '015', 125, (o,), TWO)
        sys.exit()
    for o, t in ((0, 'mean height'), (1, 'pairs at fixed relative length')):
        print(t)
        for m in names: print(' ', names[m], ' '.join(f'{k}:{a:.4f}({e:.4f})' for k, (a, e) in slopes(m, o).items()))
    for ms, t in (('015', 'G,E,U'), ('0156', 'G,E,U,S-spread'), ('01562', 'all five')):
        for o, u in ((0, 'height'), (1, 'pairs')):
            for Lmin in (125, 250): report(f'{t} {u}', ms, Lmin, (o,))
    for m in names:
        for o, u in ((0, 'height'), (1, 'pairs')): report(f'{names[m]} alone {u}', m, 125, (o,))
