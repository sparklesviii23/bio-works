#!/usr/bin/env python3
"""Certificates for Frontiers/ThermalStability.lean.   Author: Pomirleanu Vlad-Andrei"""
from thermo_model import *
from full_model import wub
from gen_weights import raw
import functools
N = 6203; TEMP = {"20": (340, 5863), "42": (-100, 6303)}
STEP = {"20": (1279634455716284123440813498026, 1), "42": (1270918017170854734529917394383, -1)}  # must be the numbers of ThermalMcCaskill.lean
DESIGNS = [("hairpin18", "CGGCGGCCUCGGCCGCCA", ".((((((....))))))."), ("bulge23", "CGCGGACCGCCUCGGCGGCCGCA", ".((((.((((....))))))))."),
           ("internal26", "CGGCGGACCGCCUCGGCGGGACGCCA", ".((((..((((....))))..))))."), ("junction43", "CGGGCCAGGCGCCUCGGCGCCAGGGGCCUCGGCCCCAGGCCCA", ".(((((.(((((....))))).(((((....))))).))))).")]
FLIP = "GUUUGUGGCUACUCUGGGGUUUAGAUCG"; PH = ["(.((..((((.......))))..)).).", "(((((.(.((......)).).)))))..", "............((((.....))))..."]
def up_h(st, k):
    num, sg = st; k *= sg
    if k >= 0: m = k // 10; return (D << (100 * m)) // num ** m + 1
    m = (-k + 9) // 10; return D * (num + 1) ** m // (1 << (100 * m)) + 1
def down_h(st, k):
    num, sg = st; k *= sg
    if k >= 0: m = (k + 9) // 10; return (D << (100 * m)) // (num + 1) ** m
    m = (-k) // 10; return D * num ** m // (1 << (100 * m))
def mc2(w, key):
    """Tables that satisfy the inequalities of ThermalMcCaskill.lean."""
    g, h, st = Model(w), ModelH(w), STEP[key]; n = len(w); up = lambda a, b: -(-a // b)
    @functools.lru_cache(None)
    def wt(x, y): return wub(x) * up_h(st, y) // D + 1
    P = [[j for j in range(i + 4, n) if g.pair(i, j)] for i in range(n)]; V = {}; R = [{}, {}, {}]; un = wt(0, 0)
    br = {(i, j): wt(g.ml_branch_edge(i, j), h.ml_branch_edge(i, j)) for i in range(n) for j in P[i]}
    for e in range(n + 1): R[0][e, e] = D; R[1][e, e] = R[2][e, e] = 0
    for d in range(1, n + 1):
        for i in range(n - d + 1):
            j = i + d; q = j - 1
            if q in P[i]:
                s = wt(g.hairpin(i, q), h.hairpin(i, q)) * D
                for k in range(i + 1, q - 4):
                    for l in P[k]:
                        if l >= q: break
                        s += wt(g.interior(i, q, k, l), h.interior(i, q, k, l)) * V[k, l]
                V[i, q] = up(s + wt(g.ml_close(i, q), h.ml_close(i, q)) * R[2][i + 1, q], D)
            for a in range(3):
                s = un * R[a][i + 1, j] * D
                for k in P[i]:
                    if k >= j: break
                    s += br[i, k] * V[i, k] * R[max(a - 1, 0)][k + 1, j]
                R[a][i, j] = up(s, D * D)
    W = [0] * n + [D]
    for i in range(n - 1, -1, -1): W[i] = up(un * W[i + 1] * D + sum(wt(g.ext(i, k), h.ext(i, k)) * V[i, k] * W[k + 1] for k in P[i]), D * D)
    return V, R, W
def lean_mc2(name, w, key):
    V, R, W = mc2(w, key); n = len(w); big = max([*V.values(), *W] + [x for t in R for x in t.values()]).bit_length(); b = -(-big // 8) * 8
    return f"def {name} : NCert := npacked {b}\n  " + "\n  ".join(rows(t, n, b, True) for t in (V, *R)) + f"\n  0x{sum(x << (b * i) for i, x in enumerate(W)):x}\n", W[0]
def raw_lb(e): return raw(e, False)
BIG = 1 << 30
def zuker_wide(m):
    """As in full_model.py, with a larger value for 'impossible'."""
    n = m.n; V = {}; R = [{}, {}, {}]; P = [[j for j in range(i + 4, n) if m.pair(i, j)] for i in range(n)]
    for e in range(n + 1): R[0][e, e] = 0; R[1][e, e] = R[2][e, e] = BIG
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
                s = min(BIG, R[a][i + 1, j])
                for k in P[i]:
                    if k >= j: break
                    s = min(s, m.ml_branch_edge(i, k) + V[i, k] + R[max(a - 1, 0)][k + 1, j])
                R[a][i, j] = s
    W = [0] * (n + 1)
    for i in range(n - 1, -1, -1): W[i] = min([W[i + 1]] + [m.ext(i, k) + V[i, k] + W[k + 1] for k in P[i]])
    return V, R, W
def lean_wide(name, m):
    V, R, W = zuker_wide(m); n = m.n; o = 1 << 31
    return f"def {name} : Cert := packedWide\n  " + "\n  ".join(rows(t, n, 32, False, o) for t in (V, *R)) + f"\n  0x{sum((x + o) << (32 * i) for i, x in enumerate(W)):x}\n", W[0]
def gap(w, t, T):  # from the C++ engine, in units of 1 / 6203
    import re; L = run("thermal", "word", w, t).split("\n")[0]; return round(float(re.search(T + r" K: gap ([-\d.]+)", L).group(1)), 2)
def main():
    o = header("Data for temperatures different from 37 °C: optimality tables for mixed integer models and partition function tables.", ["Frontiers.ThermalMcCaskill"], "gen_thermal.py")
    for name, w, t in DESIGNS:
        for key, T in (("20", "293.15"), ("42", "315.15")):
            m = Mix(w, *TEMP[key]); z, W0 = lean_wide(f"{name}_z{key}", m); assert W0 == m.energy(t); o.append(z); s, W = lean_mc2(f"{name}_m{key}", w, key); o.append(s)
            low = raw_lb(Model(w).energy(t)) * down_h(STEP[key], ModelH(w).energy(t)); print(f"{name} {key}: dG37 {Model(w).energy(t)} dH {ModelH(w).energy(t)} gap {gap(w, t, T)} = {gap(w, t, T) * N:.0f}/6203  P >= {low / (W * D):.6f}")
    for nm, (a, b) in (("flip_20", TEMP["20"]), ("flip_first", (5, 214)), ("flip_second", (-1, 135)), ("flip_42", TEMP["42"])):
        m = Mix(FLIP, a, b); z, W0 = lean_wide(nm, m); print(nm, a, b, W0, [m.energy(x) for x in PH]); o.append(z)
    o.append(lean_zuker("flip_37", Model(FLIP))); write("CertsThermal", o)
if __name__ == "__main__": main()
