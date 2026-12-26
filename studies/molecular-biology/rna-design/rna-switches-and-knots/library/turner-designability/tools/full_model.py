#!/usr/bin/env python3
"""Full Turner 2004 loop energies in Python, written from FULL_MODEL.md independently of the C++ engine, and the integer
certificates for the Lean theorems.   Author: Pomirleanu Vlad-Andrei"""
import functools, math
from gen_full_tables import read_par, tables
from gen_weights import raw, D
T = tables(read_par())
PT = {p: k for k, p in enumerate(["CG", "GC", "GU", "UG", "AU", "UA"])}
IX = {c: k for k, c in enumerate("ACGU")}
SPECIAL = dict(T["special"]); SC = T["scalars"]

def log_ext(l): return ((l ** 1869 // 30 ** 1869).bit_length() - 1) // 25
def init(t, l): return t[l] if l <= 30 else t[30] + log_ext(l)

class Model:
    def __init__(self, w, d2=True):
        self.w, self.n, self.d2 = w, len(w), d2
    def pair(self, i, j): return j - i >= 4 and self.w[i] + self.w[j] in PT
    def au(self, t): return SC["terminalAU"] if t >= 2 else 0
    def mm(self, tab, t, x, y): return T[tab][t][4 * IX[x] + IX[y]]
    def hairpin(self, i, j):
        w = self.w; l = j - i - 1; t = PT[w[i] + w[j]]
        if w[i:j + 1] in SPECIAL: return SPECIAL[w[i:j + 1]]
        return init(T["hairpin"], l) + (self.au(t) if l == 3 else self.mm("mismatchH", t, w[i + 1], w[j - 1]))
    def interior(self, i, j, k, l):
        w = self.w; a, b = k - i - 1, j - l - 1; t, u = PT[w[i] + w[j]], PT[w[l] + w[k]]
        if a == b == 0: return T["stack"][t][u]
        if a == 0 or b == 0:
            s = a + b
            return init(T["bulge"], s) + (T["stack"][t][u] if s == 1 else self.au(t) + self.au(u))
        x, y, x2, y2 = w[i + 1], w[j - 1], w[l + 1], w[k - 1]
        if (a, b) == (1, 1): return T["int11"][t][u][4 * IX[x] + IX[y]]
        if (a, b) == (1, 2): return T["int21"][t][u][16 * IX[x] + 4 * IX[x2] + IX[y]]
        if (a, b) == (2, 1): return T["int21"][u][t][16 * IX[x2] + 4 * IX[x] + IX[y2]]
        if (a, b) == (2, 2): return T["int22"][t][u][64 * IX[x] + 16 * IX[y2] + 4 * IX[x2] + IX[y]]
        tab = "mismatch1nI" if min(a, b) == 1 else "mismatch23I" if {a, b} == {2, 3} else "mismatchI"
        return init(T["internal"], a + b) + min(SC["ninioMax"], abs(a - b) * SC["ninio"]) + self.mm(tab, t, x, y) + self.mm(tab, u, x2, y2)
    def stem(self, t, x, y): return SC["mlIntern"] + self.au(t) + (self.mm("mismatchM", t, x, y) if self.d2 else 0)
    def ml_close(self, i, j):
        w = self.w; return SC["mlClosing"] + self.stem(PT[w[j] + w[i]], w[j - 1], w[i + 1])
    def ml_branch(self, i, j):
        w = self.w; return self.stem(PT[w[i] + w[j]], w[i - 1], w[j + 1])
    def ext(self, i, j):
        w = self.w; t = PT[w[i] + w[j]]; e = self.au(t)
        if not self.d2: return e
        if i > 0 and j + 1 < self.n: return e + self.mm("mismatchExt", t, w[i - 1], w[j + 1])
        if i > 0: return e + T["dangle5"][t][IX[w[i - 1]]]
        if j + 1 < self.n: return e + T["dangle3"][t][IX[w[j + 1]]]
        return e
    def energy(self, s):
        p, st = {}, []
        for i, c in enumerate(s):
            if c == "(": st.append(i)
            elif c == ")": k = st.pop(); p[k] = i
        def kids(a, b):
            r, k = [], a
            while k < b:
                if k in p: r.append((k, p[k])); k = p[k] + 1
                else: k += 1
            return r
        e = sum(self.ext(i, j) for i, j in kids(0, self.n))
        for i, j in p.items():
            c = kids(i + 1, j)
            if not c: e += self.hairpin(i, j)
            elif len(c) == 1: e += self.interior(i, j, *c[0])
            else: e += self.ml_close(i, j) + sum(self.ml_branch(*x) for x in c) + SC["mlUnpaired"] * (j - i - 1 - sum(y - x + 1 for x, y in c))
        return e

# ---------- integer certificates ----------
@functools.lru_cache(None)
def wub(e): return raw(10 * ((e + 600) // 10) - 600) if -600 <= e < 1480 else raw(e)
@functools.lru_cache(None)
def wlb(e): return raw(10 * ((e + 609) // 10) - 600) - 1 if -600 <= e < 1470 else raw(e, False)

def mc_tables(m, up=True):
    """Tables V, R[0..2], W in units of 2^-64 that satisfy the McCaskill inequalities of McCaskillCheck.lean."""
    n, wt = m.n, (wub if up else wlb)
    div = (lambda a, b: -(-a // b)) if up else (lambda a, b: a // b)
    P = [[j for j in range(i + 4, n) if m.pair(i, j)] for i in range(n)]
    V = {}; R = [{}, {}, {}]; un = wt(SC["mlUnpaired"])
    br = {(i, j): wt(m.ml_branch(i, j)) for i in range(1, n) for j in P[i] if j + 1 < n}
    for e in range(n + 1): R[0][e, e] = D; R[1][e, e] = R[2][e, e] = 0
    for d in range(1, n + 1):
        for i in range(n - d + 1):
            j = i + d
            # pair (i, j-1) is handled at width d: needs inside tables of smaller width
            q = j - 1
            if q in P[i]:
                s = wt(m.hairpin(i, q)) * D
                for k in range(i + 1, q - 4):
                    for l in P[k]:
                        if l >= q: break
                        s += wt(m.interior(i, q, k, l)) * V[k, l]
                V[i, q] = div(s + wt(m.ml_close(i, q)) * R[2][i + 1, q], D)
            for a in range(3):
                s = un * R[a][i + 1, j] * D
                if i > 0 and j < n + 1:
                    for k in P[i]:
                        if k >= j: break
                        s += (br[i, k] if k + 1 < n else wt(m.ml_branch_edge(i, k))) * V[i, k] * R[max(a - 1, 0)][k + 1, j]
                elif i == 0:
                    for k in P[i]:
                        if k >= j: break
                        s += wt(m.ml_branch_edge(i, k)) * V[i, k] * R[max(a - 1, 0)][k + 1, j]
                R[a][i, j] = div(s, D * D)
    W = [0] * n + [D]; u0 = wt(0)
    for i in range(n - 1, -1, -1):
        s = u0 * W[i + 1] * D + sum(wt(m.ext(i, k)) * V[i, k] * W[k + 1] for k in P[i])
        W[i] = div(s, D * D)
    return V, R, W

def _edge(self, i, j):
    """Branch energy at the ends of the word, as evaluated by the Lean definition (`site` is A outside the word, and
    `i - 1 = 0` for `i = 0`).  Such branches occur in no structure; the inequalities are still checked for them."""
    w = self.w; g = lambda k: w[k] if k < self.n else "A"
    return self.stem(PT[w[i] + w[j]], g(max(i - 1, 0)), g(j + 1))
Model.ml_branch_edge = _edge

INF = 15000
def zuker_tables(m):
    n = m.n; V = {}; R = [{}, {}, {}]; u = SC["mlUnpaired"]
    P = [[j for j in range(i + 4, n) if m.pair(i, j)] for i in range(n)]
    for e in range(n + 1): R[0][e, e] = 0; R[1][e, e] = R[2][e, e] = INF
    for d in range(1, n + 1):
        for i in range(n - d + 1):
            j = i + d; q = j - 1
            if q in P[i]:
                s = m.hairpin(i, q)
                for k in range(i + 1, q - 4):
                    for l in P[k]:
                        if l >= q: break
                        s = min(s, m.interior(i, q, k, l) + V[k, l])
                V[i, q] = min(s, m.ml_close(i, q) + R[2][i + 1, q])
            for a in range(3):
                s = min(INF, u + R[a][i + 1, j])
                for k in P[i]:
                    if k >= j: break
                    s = min(s, _edge(m, i, k) + V[i, k] + R[max(a - 1, 0)][k + 1, j])
                R[a][i, j] = s
    W = [0] * (n + 1)
    for i in range(n - 1, -1, -1): W[i] = min([W[i + 1]] + [m.ext(i, k) + V[i, k] + W[k + 1] for k in P[i]])
    return V, R, W

def rows(tab, n, bits, rel, off=0):
    out = []
    for i in range(n + 1):
        r = 0
        for j in range(i, n + 1):
            if (i, j) in tab: r |= (tab[i, j] + off) << (bits * (j - i if rel else j))
        out.append(r)
    while len(out) > 1 and out[-1] == 0: out.pop()
    return "[" + ",\n   ".join(f"0x{r:x}" for r in out) + "]"

def lean_mc(name, m, up=True):
    V, R, W = mc_tables(m, up); n = m.n
    big = max([*V.values(), *W] + [x for t in R for x in t.values()]).bit_length()
    b = -(-big // 8) * 8
    w = sum(x << (b * i) for i, x in enumerate(W))
    return (f"def {name} : NCert := npacked {b}\n  " + "\n  ".join(rows(t, n, b, True) for t in (V, *R)) + f"\n  0x{w:x}\n"), W[0]

def lean_zuker(name, m):
    V, R, W = zuker_tables(m); n = m.n
    w = sum((x + 32768) << (16 * i) for i, x in enumerate(W))
    return f"def {name} : Cert := packed\n  " + "\n  ".join(rows(t, n, 16, False, 32768) for t in (V, *R)) + f"\n  0x{w:x}\n"
