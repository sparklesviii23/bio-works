#!/usr/bin/env python3
"""Theorem M4, numerical part: the blunt target  (( b sites (x) ))  against the rival in which both outer pairs are open.
For every alphabet, the smallest value over all letters of  E(T) - E(rival) - bulgeInitiation(b), and the smallest bulge size b
for which the rival is never worse than the target.   Author: Pomirleanu Vlad-Andrei"""
import itertools, sys
from models import ModLoops, energy, T, init, FALLBACK, ptype
def legal(x, y): return ptype(FALLBACK[x], FALLBACK[y]) < 6
def run(alpha, b=3):
    pairs = [(x, y) for x in alpha for y in alpha if legal(x, y)]
    worst, arg = None, None
    for (a, a2), (p, p2), (c, c2), z in itertools.product(pairs, pairs, pairs, alpha):
        # word: a p [b-1 A's] z c AAA c2 p2 a2  (x = a hairpin of three sites, energy identical in both structures)
        w = a + p + "A" * (b - 1) + z + c + "AAA" + c2 + p2 + a2
        t = "((" + "." * b + "(...)" + "))"
        s = ".." + "." * b + "(...)" + ".."
        m = ModLoops(w)
        d = energy(m, t) - energy(m, s) - init(T["bulge"], b)
        if worst is None or d < worst: worst, arg = d, w
    need = next((k for k in range(2, 400) if init(T["bulge"], k) + worst >= 0), None)
    return worst, arg, need
if __name__ == "__main__":
    for name, alpha in [("ACGU", "ACGU"), ("ACGM (global m1Psi)", "ACGM"), ("ACGP (global Psi)", "ACGP"), ("ACGUS", "ACGUS"), ("ACGUI", "ACGUI"),
                        ("ACGUM", "ACGUM"), ("ACGUP", "ACGUP"), ("all 8", "ACGUPMSI")]:
        worst, arg, need = run(alpha)
        print(f"{name:22s} min E(T)-E(rival)-init(b) = {worst:5d} at {arg}; rival never worse for b >= {need}")
