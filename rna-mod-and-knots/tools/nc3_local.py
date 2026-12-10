#!/usr/bin/env python3
"""Theorem NC3, numerical part: a kink-turn loop (5 x 2 internal loop whose inner side is a tandem sheared G.A, A.G) behind a C-stem
of two pairs that closes the word.  For both models, the smallest value over all free letters of E(T) - E(rival), the rival
being the inner helix alone (both outer pairs open).   Author: Pomirleanu Vlad-Andrei"""
import itertools
from models import Turner, energy, ptype
from floppy import Floppy
PAIRS = ["AU", "UA", "CG", "GC", "GU", "UG"]
def run(model, bulge=3, short=2):
    # word: a p [x L L] G A c (...) c2 G A p2 a2   ; loop 5' side: x L L G A (bulge = 3 sites x L L), 3' side: G A
    worst, arg = None, None
    t = "((" + "." * (bulge + 2) + "(...)" + ".." + "))"
    s = ".." + "." * (bulge + 2) + "(...)" + ".." + ".."
    for (a, a2), (p, p2), (c, c2), x in itertools.product(PAIRS, PAIRS, PAIRS, "ACGU"):
        w = a + p + x + "A" * (bulge - 1) + "GA" + c + "AAA" + c2 + "GA" + p2 + a2
        m = model(w)
        d = energy(m, t) - energy(m, s)
        if worst is None or d < worst: worst, arg = d, w
    return worst, arg
if __name__ == "__main__":
    for name, mdl in (("typed (Turner 2004)", Turner), ("floppy (canonical-only)", Floppy)):
        worst, arg = run(mdl)
        print(f"{name:24s} min E(T) - E(rival) = {worst} at {arg}  ({'rival never worse' if worst >= 0 else 'not refuted'})")
