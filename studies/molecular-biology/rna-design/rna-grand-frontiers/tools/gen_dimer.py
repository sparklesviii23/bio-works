#!/usr/bin/env python3
"""Certificates for Frontiers/AntiDimer.lean.   Author: Pomirleanu Vlad-Andrei"""
from certs import *
INF = 15000; INIT = 410
def can(a, b): return a + b in PT
class Dimer:
    """Energies on the chain w|w, written from the definitions in Dimer.lean."""
    def __init__(self, w): self.w, self.n, self.ww, self.m2 = w, len(w), w + w, Model(w + w); self.m = Model(w)
    def endv(self, t, x, y):
        e = self.m.au(t)
        if x and y: return e + self.m.mm("mismatchExt", t, x, y)
        if x: return e + TABLES["dangle5"][t][IX[x]]
        if y: return e + TABLES["dangle3"][t][IX[y]]
        return e
    def out(self, i, j): n, W = self.n, self.ww; return self.endv(PT[W[i] + W[j]], None if i in (0, n) else W[i - 1], None if j + 1 in (n, 2 * n) else W[j + 1])
    def inn(self, i, j): n, W = self.n, self.ww; return self.endv(PT[W[j] + W[i]], None if j == n else W[j - 1], None if i + 1 == n else W[i + 1])
    def g(self, k): return self.ww[k] if k < 2 * self.n else "A"
    def close(self, i, j): return SC["mlClosing"] + self.m.stem(PT[self.ww[j] + self.ww[i]], self.g(max(j - 1, 0)), self.g(i + 1))
    def branch(self, i, j): return self.m.stem(PT[self.ww[i] + self.ww[j]], self.g(max(i - 1, 0)), self.g(j + 1))
    def energy(self, s):
        n, p, st = self.n, {}, []
        for i, c in enumerate(s):
            if c == "(": st.append(i)
            elif c == ")": k = st.pop(); p[k] = i
        sp = lambda i, j: i < n <= j
        def kids(a, b):
            r, k = [], a
            while k < b:
                if k in p: r.append((k, p[k])); k = p[k] + 1
                else: k += 1
            return r
        e = sum(self.out(i, j) for i, j in kids(0, 2 * n)) + (INIT if any(sp(i, j) for i, j in p.items()) else 0)
        for i, j in p.items():
            c = kids(i + 1, j)
            if sp(i, j) and not any(sp(*x) for x in c): e += self.inn(i, j) + sum(self.out(*x) for x in c)
            elif not c: e += self.m2.hairpin(i, j)
            elif len(c) == 1: e += self.m2.interior(i, j, *c[0])
            else: e += self.close(i, j) + sum(self.branch(*x) for x in c)
        return e
def tables(w):
    d = Dimer(w); n = len(w); V, R, W = zuker_tables(d.m); P = [[j for j in range(i + 4, n) if d.m.pair(i, j)] for i in range(n)]; X = {}; D = {}; Q = [{}, {}]
    for e in range(n + 1):
        X[e, e] = 0
        for i in range(e - 1, -1, -1): X[i, e] = min([X[i + 1, e]] + [d.m.ext(i, k) + V[i, k] + X[k + 1, e] for k in P[i] if k < e])
    for e in range(n):
        for m in (0, 1): Q[m][n, e] = INF
    for i in range(n - 1, -1, -1):
        for j in range(n):
            if not can(w[i], w[j]): continue
            b = min(d.inn(i, n + j) + W[i + 1] + X[0, j], d.close(i, n + j) + Q[1][i + 1, j])
            for k in range(i + 1, n):
                for l in range(j):
                    if (k, l) in D: b = min(b, (d.m2.interior(i, n + j, k, n + l) if k - i + j - l <= 32 else 170) + D[k, l])  # constant bound for loops beyond 30 sites, see DimerCheck.lean
            D[i, j] = b
        for e in range(n):
            for m in (0, 1):
                b = min(INF, Q[m][i + 1, e])
                for k in P[i]: b = min(b, d.branch(i, k) + V[i, k] + Q[max(m - 1, 0)][k + 1, e])
                for l in range(e):
                    if (i, l) in D: b = min(b, d.branch(i, n + l) + D[i, l] + R[m][l + 1, e])
                Q[m][i, e] = min(b, INF)
    B = [INF] * (n + 1)
    for i in range(n - 1, -1, -1): B[i] = min([B[i + 1]] + [d.m.ext(i, k) + V[i, k] + B[k + 1] for k in P[i]] + [d.out(i, n + l) + D[i, l] + W[l + 1] for l in range(n) if (i, l) in D])
    return d, X, D, Q, B
def square(tab, n):
    out = []
    for i in range(n + 1):
        r = 0
        for j in range(n + 1):
            if (i, j) in tab: r |= (tab[i, j] + 32768) << (16 * j)
        out.append(r)
    while len(out) > 1 and out[-1] == 0: out.pop()
    return "[" + ",\n   ".join(f"0x{r:x}" for r in out) + "]"
# name, word, target, probability numerator (of 10000)
T20, T25, T26, T28 = ".((((((......)))))).", ".((((.((((......)))))))).", ".((((.((((......)))).)))).", ".((((..((((......))))..))))."
MONO = [("hairpin20", "AGUGGCACAGUACUGCCACA", T20, 9910), ("bulge25", "CGGAGUGGCACAGUACUGCCCUCCU", T25, 9915), ("internal26", "AGUGCGGGGACAGUACUCCCGGCACA", T26, 9908), ("internal28", "CGCCCCGGGCACAGUACUGCCAAGGGCA", T28, 9901)]
TRAP = ("trap20", "AGCUGGCGGGCCGGCCGGCA", T20, 9910)
def main():
    o = header("Data for homodimers: optimality tables of the single strand, tables of the dimer, partition function tables.", ["Frontiers.DimerCheck"], "gen_dimer.py")
    for name, w, t, p in MONO + JUNCTION:
        d, X, D_, Q, B = tables(w); n = len(w); e = d.m.energy(t); print(f"{name}: E {e} dimer {INIT + B[0]} gap {INIT + B[0] - 2 * e}")
        o.append(lean_zuker(name + "_z", d.m)); s, W0 = lean_mc(name + "_mc", d.m); o.append(s); print("   P", prob(d.m, t, W0))
        o.append(f"def {name}_d : DCert := dpacked {name}_z\n  {square(X, n)}\n  {square(D_, n)}\n  {square(Q[0], n)}\n  {square(Q[1], n)}\n  0x{sum((x + 32768) << (16 * i) for i, x in enumerate(B)):x}\n")
    name, w, t, p = TRAP; m = Model(w); s, W0 = lean_mc(name + "_mc", m); o.append(s); o.append(lean_zuker(name + "_z", m)); print(name, "P", prob(m, t, W0), "E", m.energy(t))
    write("CertsDimer", o)
JUNCTION = [("junction43d", "AGGGCCAGGCGCUCCGGCGCCAGGGGCUCCGGCCCCAGGCCCA", ".(((((.(((((....))))).(((((....))))).))))).", 9906)]
if __name__ == "__main__": main()
