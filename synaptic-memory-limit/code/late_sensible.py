"""Ring with two timing stages in which potentiation never lowers and depression never raises the weight.
F has w=+1, s1 has w=+1, s2 has w=-1; s1 -> s2 is now driven by depression. Certified in 60-digit arithmetic."""
import numpy as np, mpmath as mp
from scipy.linalg import expm
from scipy.optimize import minimize
def limit(x, n):                          # slow limit of t S(t): F contributes (2n-1) J D, s1->s2 now has the opposite sign
    r = np.exp(x); G = -np.diag(r); G[[0, 1, 2], [1, 2, 0]] += r; h = expm(G)@np.array([1., 1., -1.]); J = 1/(1/r).sum()
    return J*((2*n-1)*(h[0]-h[1])-(h[2]-h[1])+(h[0]-h[2]))
mp.mp.dps = 60; first = None; ok = True
for M in range(7, 31):
    n = M-2; s = min((minimize(lambda x: -limit(x, n), x0, method='Nelder-Mead', options=dict(maxiter=2000, xatol=1e-8, fatol=1e-12)) for x0 in (np.log([.6, 3.2, .6]), np.log([.5, 8., .5]))), key=lambda s: s.fun)
    r = [mp.mpf(round(v*1000))/1000 for v in np.exp(s.x)]; kap = mp.mpf(10)**-5; T = 2*r[0]/kap**2; a, b = 2*r[1]/T, 2*r[2]/T
    P = mp.zeros(M); D = mp.zeros(M)
    for i in range(n):
        P[i, min(i+1, n-1)] = 1
        if 0 < i < n-1: D[i, i-1] = 1
    D[n-1, n-2] = kap; D[n-1, n-1] = 1-kap; D[0, n] = kap; D[0, 0] = 1-kap
    P[n, n] = 1; D[n, n+1] = a; D[n, n] = 1-a; P[n+1, n-1] = b; P[n+1, n+1] = 1-b; D[n+1, n+1] = 1
    w = [1]*(n+1)+[-1]
    assert all(abs(sum(Q[i, j] for j in range(M))-1) < mp.mpf(10)**-50 and min(Q[i, j] for j in range(M)) >= 0 for Q in (P, D) for i in range(M))
    assert all((P[i, j] == 0 or w[j] >= w[i]) and (D[i, j] == 0 or w[j] <= w[i]) for i in range(M) for j in range(M))
    W = (P+D)/2-mp.eye(M); L = W.T.copy()
    for j in range(M): L[M-1, j] = 1
    e = mp.zeros(M, 1); e[M-1] = 1; p = mp.lu_solve(L, e)
    ratio = (p.T*(P-D)*mp.expm(T*W)*mp.matrix(w))[0]/2*mp.e*T/(M-1)
    if ratio > 1 and first is None: first = M
    ok &= first is None or ratio > 1
    print('M=%d rates=%s ratio=%s slow limit=%.6f' % (M, ','.join(mp.nstr(z, 5) for z in r), mp.nstr(ratio, 8), -s.fun*np.e/(M-1)), flush=True)
print(('PASS' if ok and first else 'FAIL')+': above the envelope from M=%s to 30 with weight-monotone plasticity' % first)
