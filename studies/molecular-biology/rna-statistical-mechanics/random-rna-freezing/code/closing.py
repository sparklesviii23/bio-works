"""Fraction of intervals whose two ends pair with each other, from raw groundstate.c output (column 9 counts them per site). Usage: closing.py raw_dir"""
import numpy as np, glob, sys
for m, n in (('0', 'Gaussian'), ('1', 'exponential'), ('5', 'uniform'), ('6', 'sequence, spread'), ('2', 'sequence, equal')):
    o = []
    for N in (4000, 8000, 16000):
        F = glob.glob(f'{sys.argv[1]}/big*/m{m}.{N}.*')
        if F: v = np.concatenate([(lambda X: X[X[:, 1] == N][:, 8])(np.loadtxt(f, ndmin=2)) for f in F])*2/(N-1); o.append('N=%d %.4f' % (N, v.mean()))
    print(n, *o)
