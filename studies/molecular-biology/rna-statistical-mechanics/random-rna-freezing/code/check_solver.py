"""Compares groundstate.c with a naive O(n^3) dynamic programme and, for tiny n, with full enumeration, on identical weights.
Energies only; the Gaussian mode differs from these only in its lookup table and is not tested here."""
import numpy as np, subprocess, math, os, sys
M = (1<<64)-1; here = os.path.dirname(os.path.abspath(__file__)); exe = sys.argv[1]
def H(x):
    for _ in range(2): x ^= x>>32; x = x*0xd6e8feb86659fd93&M
    return x^x>>32
def weights(n, seed, mode):
    key = H((seed*1000003+n*104729+mode)&M)*0x9E3779B97F4A7C15&M; w = np.zeros((n, n), dtype=np.int64)
    seq = [H(key^(i*0x51ed27+77))>>62 for i in range(n)]
    for i in range(n):
        for j in range(i+1, n):
            h = H((key+((i<<32)|j)*0x9E3779B97F4A7C15)&M)
            if mode == 2: w[i, j] = 524288+(h>>55) if seq[i]+seq[j] == 3 else -100000000
            else: p = ((h>>42)+.5)/(1<<22); w[i, j] = -100000000 if mode == 6 and seq[i]+seq[j] != 3 else round((-math.log(1-p) if mode == 1 else p)*8192)
    return w
def naive(w):
    n = len(w); E = np.zeros((n+2, n+2), dtype=np.int64)                 # E[i][j+1] = best on i..j
    for l in range(2, n+1):
        for i in range(n-l+1):
            j = i+l-1; b = E[i, j]
            for k in range(i, j): b = max(b, E[i, k]+w[k, j]+E[k+1, j])
            E[i, j+1] = b
    return E[0, n]
def enum(w, s):                                                           # every noncrossing matching of the sites in s
    if len(s) < 2: return 0
    b = enum(w, s[1:])
    for t in range(1, len(s)): b = max(b, w[s[0], s[t]]+enum(w, s[1:t])+enum(w, s[t+1:]))
    return b
bad = tot = 0
for mode in (1, 5, 2, 6):
    for n, S in ((9, 25), (40, 25), (90, 6)):
        for seed in range(S):
            out = subprocess.run([exe, str(n), '1', str(mode), str(seed), str(n)], capture_output=True, text=True).stdout.split()
            w = weights(n, seed, mode); v = naive(w); tot += 1; bad += abs(v/8192-float(out[2])) > 1e-5 or (n == 9 and enum(w, tuple(range(9))) != v)
print(f'{tot} instances, {bad} disagreements:', 'PASS' if bad == 0 else 'FAIL')
