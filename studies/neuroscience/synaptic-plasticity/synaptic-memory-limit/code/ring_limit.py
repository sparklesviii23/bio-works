"""Slow limit of the ring design: one sensitive group F (n=M-q states) and q timing stages.
t*S -> 2 n J (h_F-h_1); the best readout gives c_q = max 2 J ||(e_F-e_1) exp(G)||_1 at t=1."""
import numpy as np, sys
from scipy.optimize import minimize
def val(lr, lg, q, full=False):
    r, g = np.exp(lr), np.exp(lg); m = q+1; rate = np.r_[r, np.full(q, g)]
    # circulant-free: solve by uniformisation-free scaling and squaring on the difference vector
    from scipy.linalg import expm
    G = -np.diag(rate); G[np.arange(m), (np.arange(m)+1) % m] += rate
    d = np.zeros(m); d[0] = 1; d[1] = -1; u = d@expm(G); J = 1/(1/r+q/g)
    return (2*J*abs(u).sum(), u) if full else 2*J*abs(u).sum()
def best(q):
    b = (0,)
    for k in sorted({1, 2, max(1, q//8), max(1, q//4), max(1, q//2), q, 2*q}):
        for mu in (.3/k**1.5, 1/k**1.5, 1/k):
            s = minimize(lambda x: -val(x[0], x[1], q), (-np.log(mu), np.log(q*k)), method='Nelder-Mead', options=dict(maxiter=120, fatol=1e-10, xatol=1e-6))
            if -s.fun > b[0]: b = (-s.fun, *np.exp(s.x))
    return b
if __name__ == '__main__':
    for q in map(int, sys.argv[1:]):
        c, r, g = best(q); print('q=%d c_q=%.6f c_q/sqrt(q)=%.4f r=%.4g gamma=%.4g laps=%.3f' % (q, c, c/q**.5, r, g, 1/(1/r+q/g)), flush=True)
