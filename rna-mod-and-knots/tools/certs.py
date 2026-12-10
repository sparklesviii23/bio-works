#!/usr/bin/env python3
"""Integer certificates for the Lean checks `FullTurner.uniqueCheck` (Zuker tables) and `FullTurner.probCheck`
(McCaskill tables, units of 2^-64), for any loop model with the interface of tools/models.py.  Nothing here is trusted:
the Lean kernel checks every inequality.  Adapted from tools/full_model.py of ../turner-designability (same author).
Author: Pomirleanu Vlad-Andrei
"""
import functools, math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "turner-designability", "tools"))
from gen_weights import raw, D  # noqa: E402

RT = 61.63207755
BIG = 15000


@functools.lru_cache(None)
def wub(e): return raw(10 * ((e + 600) // 10) - 600) if -600 <= e < 1480 else raw(e)
@functools.lru_cache(None)
def wlb(e): return raw(10 * ((e + 609) // 10) - 600) - 1 if -600 <= e < 1470 else raw(e, False)


def pairs_list(m):
    n = m.n
    return [[j for j in range(i + 1, n) if m.pair(i, j)] for i in range(n)]


def zuker_tables(m):
    n = m.n; V = {}; R = [{}, {}, {}]; u = m.ml_unp(); P = pairs_list(m)
    for e in range(n + 1): R[0][e, e] = 0; R[1][e, e] = R[2][e, e] = BIG
    for d in range(1, n + 1):
        for i in range(n - d + 1):
            j = i + d; q = j - 1
            if q in P[i]:
                s = m.hairpin(i, q)
                for k in range(i + 1, q):
                    for l in P[k]:
                        if l >= q: break
                        s = min(s, m.interior(i, q, k, l) + V[k, l])
                V[i, q] = min(s, m.ml_close(i, q) + R[2][i + 1, q])
            for a in range(3):
                s = min(BIG, u + R[a][i + 1, j])
                for k in P[i]:
                    if k >= j: break
                    s = min(s, m.ml_branch(i, k) + V[i, k] + R[max(a - 1, 0)][k + 1, j])
                R[a][i, j] = s
    W = [0] * (n + 1)
    for i in range(n - 1, -1, -1): W[i] = min([W[i + 1]] + [m.ext(i, k) + V[i, k] + W[k + 1] for k in P[i]])
    return V, R, W


@functools.lru_cache(None)
def wubf(e):
    """Lean: Modified.wUBf (weights at the resolution of 1 dcal/mol)."""
    if -600 <= e < 1480:
        k = e + 600
        return raw(10 * (k // 10) - 600) * raw(k % 10) // D + 1
    return raw(e)


def mc_tables(m, up=True, fine=False):
    """Tables V, R[0..2], W in units of 2^-64 that satisfy the McCaskill inequalities of McCaskillCheck.lean."""
    n, wt = m.n, ((wubf if fine else wub) if up else wlb)
    div = (lambda a, b: -(-a // b)) if up else (lambda a, b: a // b)
    P = pairs_list(m)
    V = {}; R = [{}, {}, {}]; un = wt(m.ml_unp())
    for e in range(n + 1): R[0][e, e] = D; R[1][e, e] = R[2][e, e] = 0
    for d in range(1, n + 1):
        for i in range(n - d + 1):
            j = i + d; q = j - 1
            if q in P[i]:
                s = wt(m.hairpin(i, q)) * D
                for k in range(i + 1, q):
                    for l in P[k]:
                        if l >= q: break
                        s += wt(m.interior(i, q, k, l)) * V[k, l]
                V[i, q] = div(s + wt(m.ml_close(i, q)) * R[2][i + 1, q], D)
            for a in range(3):
                s = un * R[a][i + 1, j] * D
                for k in P[i]:
                    if k >= j: break
                    s += wt(m.ml_branch(i, k)) * V[i, k] * R[max(a - 1, 0)][k + 1, j]
                R[a][i, j] = div(s, D * D)
    W = [0] * n + [D]; u0 = wt(0)
    for i in range(n - 1, -1, -1):
        s = u0 * W[i + 1] * D + sum(wt(m.ext(i, k)) * V[i, k] * W[k + 1] for k in P[i])
        W[i] = div(s, D * D)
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


def lean_zuker(name, m):
    V, R, W = zuker_tables(m); n = m.n
    for t in (V, *R):
        for v in t.values(): assert -32768 <= v < 32768, v
    w = sum((x + 32768) << (16 * i) for i, x in enumerate(W))
    return f"def {name} : Cert := packed\n  " + "\n  ".join(rows(t, n, 16, False, 32768) for t in (V, *R)) + f"\n  0x{w:x}\n", W[0]


def lean_mc(name, m, up=True, fine=False):
    V, R, W = mc_tables(m, up, fine); n = m.n
    big = max([*V.values(), *W] + [x for t in R for x in t.values()]).bit_length()
    b = -(-big // 8) * 8
    w = sum(x << (b * i) for i, x in enumerate(W))
    return (f"def {name} : NCert := npacked {b}\n  " + "\n  ".join(rows(t, n, b, True) for t in (V, *R)) + f"\n  0x{w:x}\n"), W[0]


def prob_lower(e_target, W0, q=10000):
    """Largest p with P >= p / q provable from the upper table W0 (same test as probGE in McCaskillCheck.lean, with margin)."""
    z = W0 / D  # upper bound of the partition function
    p = math.floor(q * math.exp(-e_target / RT) / z * (1 - 1e-9))
    return p


def wrap(s, width=150):
    """Break a long Lean expression at spaces (for readability only)."""
    out, line = [], ""
    for tok in s.split(" "):
        if len(line) + len(tok) > width: out.append(line); line = "  "
        line += tok + " "
    out.append(line)
    return "\n".join(x.rstrip() for x in out)
