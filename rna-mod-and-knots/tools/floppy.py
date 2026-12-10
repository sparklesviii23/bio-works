#!/usr/bin/env python3
"""The canonical-only model of section C (sequence-blind hairpin and internal loops), mirroring NonCanonical/Energy.lean.
Author: Pomirleanu Vlad-Andrei"""
from models import Turner, init, nsub, ptype, T
HP_NN = [-80, -50, 20, 0, -10, 0]   # rna_turner2004.par, mismatch_hairpin [N][N]
IL_NN = [0, 0, 70, 70, 70, 70]      # rna_turner2004.par, mismatch_internal [N][N]
class Floppy(Turner):
    def hairpin(self, i, j):
        f = self.f; t = ptype(f(i), f(j)); e = init(T["hairpin"], nsub(j, i + 1))
        if j == i + 4: return e + self.au(t)
        return e + (HP_NN[t] if t < 6 else 0)
    def interior(self, i, j, k, l):
        a, b = nsub(k, i + 1), nsub(j, l + 1)
        if a == 0 or b == 0: return Turner.interior(self, i, j, k, l)
        f = self.f; t, u = ptype(f(i), f(j)), ptype(f(l), f(k))
        from models import SC
        return init(T["internal"], a + b) + min(SC["ninioMax"], abs(a - b) * SC["ninio"]) + (IL_NN[t] if t < 6 else 0) + (IL_NN[u] if u < 6 else 0)
