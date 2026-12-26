"""Serial chain with 2N states: lower bound 1/(2N) at t <= N^2/2, and monotone decay."""
import numpy as np
from scipy.linalg import expm
for t in [1, 2, 5, 10, 50, 200, 1000]:
    N = int(np.ceil(np.sqrt(2*t))); M = 2*N
    P = np.eye(M, k=1); P[-1, -1] = 1; D = P[::-1, ::-1]; W = .5*(P+D)-np.eye(M); w = np.r_[-np.ones(N), np.ones(N)]
    d = .5*np.full(M, 1/M)@(P-D); S = d@expm(t*W)@w
    c = [d@expm(s*W)@w for s in np.linspace(0, 2*t, 60)]
    print(f't={t} M={M} S={S:.5f} bound 1/(2N)={1/(2*N):.5f} S*sqrt(t)={S*np.sqrt(t):.3f} nonincreasing={bool(np.all(np.diff(c) < 1e-12))}')
    lam = 1-np.cos(np.pi/(2*N)); low = np.exp(-lam*t)*np.cos(np.pi/(4*N))/N
    print(f'      eigenfunction bound={low:.5f}'); assert S >= low >= 1/(2*N)
