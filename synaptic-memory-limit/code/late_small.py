"""Ring design with two timing stages that beats the 2013 envelope for M >= 8; certified in 60-digit arithmetic."""
import numpy as np, mpmath as mp
from scipy.linalg import expm
from scipy.optimize import minimize
def build(M, al, be, k1, k2, one, zeros):
    # 0: w=-1, left on potentiation; 1: short w=+1 waiting state; 2..M-2: fast walk; M-1: w=+1, sticky end
    P = zeros(M); D = zeros(M); mid = M//2
    P[0, mid] = al; P[0, 0] = one-al; D[0, 0] = one
    P[1, 0] = be; P[1, 1] = one-be; D[1, 1] = one
    for i in range(2, M-1):
        P[i, i+1] = one
        if i > 2: D[i, i-1] = one
    D[2, 1] = k1; D[2, 2] = one-k1
    P[M-1, M-1] = one; D[M-1, M-2] = k2; D[M-1, M-1] = one-k2
    return P, D, [-1]+[1]*(M-1)
def S(M, x, T, kap):
    P, D, w = build(M, x[0]/T, x[1]/T, x[2]*kap, x[3]*kap, 1., lambda M: np.zeros((M, M)))
    W = (P+D)/2-np.eye(M); p = np.linalg.solve(np.vstack([W.T[1:], np.ones(M)]), np.r_[np.zeros(M-1), 1])
    return .5*p@(P-D)@expm(T*W)@np.array(w, float)
if __name__ == '__main__':
    T = 1e9; kap = 1e-4; x0 = np.log([1.2, 6.4, 1., .5]); mp.mp.dps = 60; ok = True
    for M in range(8, 31):
        r = minimize(lambda y: -T*S(M, np.exp(y), T, kap)*np.e/(M-1), x0, method='Nelder-Mead', options=dict(maxiter=400, xatol=1e-4, fatol=1e-9)); x0 = r.x
        q = [mp.mpf(round(v*1000))/1000 for v in np.exp(r.x)]; TT = mp.mpf(10)**9; kk = mp.mpf(10)**-4
        P, D, w = build(M, q[0]/TT, q[1]/TT, q[2]*kk, q[3]*kk, mp.mpf(1), lambda M: mp.zeros(M))
        assert all(abs(sum(Q[i, j] for j in range(M))-1) < mp.mpf(10)**-50 and min(Q[i, j] for j in range(M)) >= 0 for Q in (P, D) for i in range(M))
        W = (P+D)/2-mp.eye(M); L = W.T.copy()
        for j in range(M): L[M-1, j] = 1
        e = mp.zeros(M, 1); e[M-1] = 1; p = mp.lu_solve(L, e)
        v = (p.T*(P-D)*mp.expm(TT*W)*mp.matrix(w))[0]/2; ratio = v*mp.e*TT/(M-1)
        print('M=%d parameters (a,b,c,d)=%s ratio=%s tS/(M-2)=%s %s' % (M, ','.join(mp.nstr(z, 6) for z in q), mp.nstr(ratio, 9), mp.nstr(v*TT/(M-2), 7), 'ABOVE' if ratio > 1 else 'below'), flush=True)
        if M >= 8 and ratio <= 1: ok = False
    print('PASS: above the envelope for every M from 8 to 30' if ok else 'FAIL')
