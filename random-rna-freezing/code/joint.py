"""Fits height and pair count together (same zeta, same correction exponents, separate amplitudes) with their full covariance."""
import numpy as np, itertools, sys
from analyse import D, names
from scipy.stats import chi2
def blocks(m, Lmin):
    for N in ('4000', '8000', '16000'):
        if f'{m}_{N}' in D:
            L = D[f'{m}_{N}_L'].astype(float); s = L >= Lmin; A = D[f'{m}_{N}'][:, s, :].astype(float); A = np.concatenate([A[:, :, 0], A[:, :, 1]], 1); mu = A.mean(0)
            yield L[s], np.log(mu), np.linalg.cholesky(np.linalg.inv(np.cov(A.T)/len(A)/np.outer(mu, mu))).T
def fit(ms, Lmin, om, z=None):
    q = 1+len(om); R, Y = [], []
    for k, m in enumerate(ms):
        for L, y, W in B[m, Lmin]:
            n = len(L); X = np.zeros((2*n, 1+2*q*len(ms))); X[:, 0] = np.log(np.r_[L, L])
            for o in (0, 1):
                c = 1+q*(2*k+o); X[o*n:(o+1)*n, c] = 1
                for i, w in enumerate(om): X[o*n:(o+1)*n, c+1+i] = (L/Lmin)**-w
            Y.append(W@(y-(z or 0)*X[:, 0])); R.append(W@(X if z is None else X[:, 1:]))
    R, Y = np.vstack(R), np.concatenate(Y); b = np.linalg.lstsq(R, Y, rcond=1e-10)[0]; return ((Y-R@b)**2).sum(), len(Y)-R.shape[1]-len(om), b[0], om
B = {(m, l): list(blocks(m, l)) for m in names for l in (125, 250)}
ONE = [(w,) for w in np.arange(.1, 2.01, .025)]; g = np.arange(.1, 2.05, .1); TWO = list(itertools.combinations(g, 2))
def report(t, ms, Lmin, om, u):
    best = lambda z: min((fit(ms, Lmin, o, z) for o in om), key=lambda r: r[0])
    r = best(None); zs = np.r_[np.arange(.45, .7501, .01), r[2]]; p = np.array([best(z)[0] for z in zs]); k = zs[p <= r[0]+3.84]; e = best(2/3)
    print(f'{t}, {u}, L>={Lmin}: zeta={r[2]:.3f} 95%[{k.min():.3f},{k.max():.3f}] omega={",".join("%.2f" % w for w in r[3])} chi2={r[0]:.1f}/{r[1]} p={chi2.sf(r[0], r[1]):.1e} | zeta=2/3: chi2={e[0]:.1f} rise={e[0]-r[0]:.1f}', flush=True)
if __name__ == '__main__':
    for ms, t in (('015', 'G,E,U'), ('0156', 'G,E,U,S-spread')):
        report(t, ms, 125, ONE, 'one correction'); report(t, ms, 250, ONE, 'one correction'); report(t, ms, 125, TWO, 'two corrections')
