#!/usr/bin/env python3
"""For every special hairpin loop the best chain of pairs between two copies of the loop (domain swap), as gaps (p, q).   Author: Pomirleanu Vlad-Andrei"""
from certs import *
import functools
def best(s):
    L = len(s); m = Model(s + s); can = lambda a, b: (s[a] + s[b]) in PT
    @functools.lru_cache(None)
    def go(k, q):  # from the pair (k, L + q) to the pair (L - 1, L + 0)
        if (k, q) == (L - 1, 0): return (0, ())
        r = (10 ** 6, ())
        for k2 in range(k + 1, L):
            for q2 in range(q):
                if not can(k2, q2) or (k2 == L - 1) != (q2 == 0): continue
                e, g = go(k2, q2); e += m.interior(k, L + q, k2, L + q2)
                if e < r[0]: r = (e, ((k2 - k - 1, q - q2 - 1),) + g)
        return r
    return go(0, L - 1)
def table():
    r = []
    for s, e in SPECIAL.items(): c, g = best(s); r.append((s, e, c, g, 410 + c - 2 * e))
    return r
if __name__ == "__main__":
    for x in table(): print(*x)
