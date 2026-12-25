"""Full M-state ring model (no limit taken) against the 2013 envelope and the slow-limit value 2 n J |h_F-h_1|.
All matrix work is subtraction-free (nonnegative Taylor series, repeated squaring, GTH elimination)."""
import numpy as np, sys
from ring_limit import val, best
def ring(n, q, r, g, T):
    kap = np.sqrt(2*r/T); M = n+q; P = np.zeros((M, M)); D = np.zeros((M, M)); a = 2*g/T
    for i in range(n):
        P[i, min(i+1, n-1)] = 1
        if i: D[i, i-1] = kap if i == n-1 else 1
    D[n-1, n-1] = 1-kap; D[0, n] = kap; D[0, 0] = 1-kap
    for s in range(n, M):
        nxt = s+1 if s < M-1 else n-1
        P[s, nxt] = a; P[s, s] = 1-a; D[s, s] = 1
    return P, D
def gth(K):
    A = K.copy(); m = len(A)
    for k in range(m-1, 0, -1):
        A[:k, k] /= A[k, :k].sum(); A[:k, :k] += np.outer(A[:k, k], A[k, :k])
    p = np.zeros(m); p[0] = 1
    for k in range(1, m): p[k] = p[:k]@A[:k, k]
    return p/p.sum()
def semigroup(K, j):                      # exp(2^j (K-I))
    E = term = np.eye(len(K))
    for i in range(1, 30): term = term@K/i; E = E+term
    E = E/E.sum(1)[:, None]
    for _ in range(j): E = E@E; E /= E.sum(1)[:, None]
    return E
ok = True
for a in sys.argv[1:]:
    M, q = map(int, a.split(',')); n = M-q; j = 34; T = 2.**j; c, r, g = best(q); P, D = ring(n, q, r, g, T)
    assert P.min() >= 0 and D.min() >= 0 and abs(P.sum(1)-1).max() < 1e-12 and abs(D.sum(1)-1).max() < 1e-12
    K = (P+D)/2; p = gth(K); d = .5*p@(P-D); E = semigroup(K, j)
    u = val(np.log(r), np.log(g), q, True)[1]; w = np.r_[np.full(n, np.sign(u[0])), np.sign(u[1:])]
    S = abs(d@(E@w)); R = T*S*np.e/(M-1); lim = n*c*np.e/(M-1); ok &= abs(R/lim-1) < .02
    print('M=%d q=%d t=2^%d: t*S=%.5f, ratio to 2013 envelope=%.4f, slow-limit prediction=%.4f, n*sqrt(q)/(pi e)=%.3f, information bound/S=%.3g' % (M, q, j, T*S, R, lim, n*q**.5/np.pi/np.e, np.sqrt(2*np.log(M)/T)/S), flush=True)
print('PASS' if ok else 'FAIL')
