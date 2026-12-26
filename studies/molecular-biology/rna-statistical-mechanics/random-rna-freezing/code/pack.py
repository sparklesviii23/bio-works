"""Condenses raw groundstate.c output to per-sample averages over the dyadic blocks of 125 sites or more. Usage: pack.py raw_dir out.npz"""
import numpy as np, glob, re, sys, os
out = {}
for f in sorted(glob.glob(sys.argv[1]+'/big*/m*.*.*')):
    m, N = re.search(r'm(\d)\.(\d+)\.', os.path.basename(f)).groups(); X = np.loadtxt(f, ndmin=2); X = X[X[:, 1] >= 125]; r = X[:, 0].astype(int); n = r.max()+1; Ls = np.unique(X[:, 1]).astype(int)
    A = np.zeros((n, len(Ls), 2))                                      # mean height; arcs with length in the two bins [2^q,2^(q+2)), 2^q = 0.128 L
    for i, L in enumerate(Ls):
        s = X[:, 1] == L; c = np.bincount(r[s], minlength=n); q = int(round(np.log2(L*.128)))
        A[:, i, 0] = np.bincount(r[s], X[s, 3], n)/c; A[:, i, 1] = np.bincount(r[s], X[s, 9+q]+X[s, 10+q], n)/c
    k = f'{m}_{N}'; out.setdefault(k, [Ls, []])[1].append(A)
np.savez_compressed(sys.argv[2], **{k: np.vstack(v[1]).astype(np.float32) for k, v in out.items()}, **{k+'_L': v[0] for k, v in out.items()})
