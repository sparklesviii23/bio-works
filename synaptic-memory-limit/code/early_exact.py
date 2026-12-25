"""Threshold t* and the exact unbounded-M limit E(t)=max_f E|X_t|, with the optimal rule and the states it needs."""
import numpy as np, itertools
from math import factorial
from scipy.optimize import brentq, minimize_scalar
def a(t, n): return np.array([np.exp(-t)*t**k/factorial(k) for k in range(n)])
def G(t, f): return 4*f*(1-f)*(1+f*(t+t*t/2)-f*f*(1+t+t*t/2))
hm = lambda t: minimize_scalar(lambda f: -G(t, f), bounds=(.3, .5), method='bounded', options=dict(xatol=1e-13))
ts = brentq(lambda t: -hm(t).fun-1, .55, .69, xtol=1e-14); fs = hm(ts).x; A = a(ts, 12)
print('t*=%.10f f*=%.8f window for the rule b0 or (b1 and b2): (%.6f, %.6f); 1-a0=%.6f' % (ts, fs, A[1]+A[3:].sum(), A[1]+A[2], 1-A[0]))
N = 16; bits = np.array(list(itertools.product([0, 1], repeat=N)), dtype=np.int8); ones = bits.sum(1)
def Phi(t, f):
    X = 2*(bits@a(t, N)-f*a(t, N).sum()); return (f**ones*(1-f)**(N-ones)*abs(X)).sum()
grid = np.linspace(.0, .5, 1001)[1:]; v = np.array([Phi(ts, f) for f in grid])*np.exp(ts)
out = (grid < A[1]+A[3:].sum()); print('max of E|X|/e^-t* outside the window, f below it: %.6f; f in window: %.10f; f in [1-a0,1/2): %.6f' % (v[out].max(), v[(~out)&(grid < A[1]+A[2])].max(), v[(grid >= 1-A[0])&(grid < .499)].max()))
def states(rule, n):                       # minimal machine for a function of the last n bits
    S = {b: rule[b] for b in itertools.product([0, 1], repeat=n)}; cls = dict(S)
    while True:
        new = {b: (cls[b], cls[(0,)+b[:-1]], cls[(1,)+b[:-1]]) for b in S}; ids = {k: i for i, k in enumerate(sorted(set(new.values()), key=str))}
        new = {b: ids[new[b]] for b in S}
        if len(set(new.values())) == len(set(cls.values())): return len(set(cls.values()))
        cls = new
prev = None
for t in np.r_[np.arange(.6, 2.01, .05), 2.25, 2.5, 3]:
    q = [Phi(t, f) for f in grid[::10]]; f0 = grid[::10][int(np.argmax(q))]
    r = minimize_scalar(lambda f: -Phi(t, f), bounds=(max(.02, f0-.01), min(.5, f0+.01)), method='bounded', options=dict(xatol=1e-9)); f = r.x if -r.fun > Phi(t, .5) else .5
    A = a(t, 40)
    for n in range(1, 13):
        ok = True; rule = {}
        for b in itertools.product([0, 1], repeat=n):
            x = np.dot(b, A[:n]); lo, hi = x-f, x+A[n:].sum()-f
            if lo > 0: rule[b] = 1
            elif hi < 0: rule[b] = 0
            else: ok = False; break
        if ok: break
    print('t=%.2f limit=%.6f e^-t=%.6f f=%.4f rule uses last %s bits, states needed=%s' % (t, Phi(t, f), np.exp(-t), f, n if ok else '>12', states(rule, n) if ok else '-'))
