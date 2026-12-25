"""The register-counter-clock machine of the lower bound, built as explicit matrices."""
import numpy as np, itertools
from scipy.sparse import coo_matrix, identity
from scipy.sparse.linalg import expm_multiply

def machine(m, b):
    q = 4*m; u = int(np.ceil(np.sqrt(10*b))); h = u+1; pr = q/b
    regs = list(itertools.product([-1, 1], repeat=m)); ri = {s: i for i, s in enumerate(regs)}
    nY = 2*h+1; R = len(regs); M = q*nY*R; idx = lambda a, y, s: (a*nY+(y+h))*R+s
    mats = []
    for xi in (1, -1):
        I, J, V = [], [], []
        for a in range(q):
            for y in range(-h, h+1):
                y2 = y+xi if abs(y) < h else y
                for s, reg in enumerate(regs):
                    i = idx(a, y, s); I += [i, i]; V += [1-pr, pr]
                    J.append(idx(a, y2, s))
                    J.append(idx(a+1, y2, s) if a+1 < q else idx(0, 0, ri[((1 if y2 >= 0 else -1),)+reg[:-1]]))
        mats.append(coo_matrix((V, (I, J)), shape=(M, M)).tocsr())
    w = np.array([reg[-1] for a in range(q) for y in range(nY) for reg in regs], float)
    return mats[0], mats[1], w, M

for m, b in [(1, 8), (1, 30), (2, 8), (2, 30), (3, 12), (4, 16)]:
    P, D, w, M = machine(m, b); K = .5*(P+D); p = np.full(M, 1/M)
    for _ in range(200000):
        p2 = K.T@p
        if abs(p2-p).sum() < 1e-13: break
        p = p2
    d = .5*((P-D).T@p); t = m*b
    S = d@expm_multiply(t*(K-identity(M)), w)
    print(f'm={m} b={b} M={M} t={t} S(t)={S:.5f} proved lower bound={np.sqrt(m/t)/51:.5f} upper bound={np.sqrt(2*np.log(M)/t):.4f} S*sqrt(t/m)={S*np.sqrt(t/m):.3f}')
    assert S >= np.sqrt(m/t)/51
