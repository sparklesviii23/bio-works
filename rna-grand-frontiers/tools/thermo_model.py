"""Enthalpies of the official ViennaRNA file rna_turner2004.par and the loop enthalpies in Python (independent of the C++ engine).
Conventions as in frontier.hpp.   Author: Pomirleanu Vlad-Andrei"""
from certs import *
from gen_full_tables import PAR
import re
def read_special():
    cur, r = None, []
    for line in open(PAR, encoding="utf-8"):
        if line.startswith("##"): continue
        if line.startswith("#"): cur = line[1:].split()[0]; continue
        a = line.split()
        if cur in ("Hexaloops", "Tetraloops", "Triloops") and len(a) == 3: r.append((cur, a[0], int(a[1]), int(a[2])))
    return r
def enthalpy_tables():
    from gen_full_tables import read_par
    s = read_par(); T = {}; v = s["stack_enthalpies"]; T["stack"] = [[v[7 * a + b] for b in range(6)] for a in range(6)]
    def mm(k): v = s[k + "_enthalpies"]; assert len(v) == 175; return [[v[25 * a + 5 * (x + 1) + y + 1] for x in range(4) for y in range(4)] for a in range(6)]
    T["mismatchH"], T["mismatchI"], T["mismatch1nI"], T["mismatch23I"], T["mismatchM"], T["mismatchExt"] = map(mm, ("mismatch_hairpin", "mismatch_internal", "mismatch_internal_1n", "mismatch_internal_23", "mismatch_multi", "mismatch_exterior"))
    for k in ("dangle5", "dangle3"): T[k] = [[s[k + "_enthalpies"][5 * a + x + 1] for x in range(4)] for a in range(6)]
    v = s["int11_enthalpies"]; assert len(v) == 49 * 25; T["int11"] = [[[v[(7 * a + b) * 25 + 5 * (x + 1) + y + 1] for x in range(4) for y in range(4)] for b in range(6)] for a in range(6)]
    v = s["int21_enthalpies"]; assert len(v) == 49 * 125; T["int21"] = [[[v[(7 * a + b) * 125 + 25 * (x + 1) + 5 * (y + 1) + z + 1] for x in range(4) for y in range(4) for z in range(4)] for b in range(6)] for a in range(6)]
    v = s["int22_enthalpies"]; assert len(v) == 36 * 256; T["int22"] = [[v[(6 * a + b) * 256:(6 * a + b + 1) * 256] for b in range(6)] for a in range(6)]
    for k in ("hairpin", "bulge", "internal"): T[k] = [0 if x is None else x for x in s[k + "_enthalpies"]]; assert len(T[k]) == 31
    ml, nn, mi = s["ML_params"], s["NINIO"], s["Misc"]; T["scalars"] = {"mlUnpaired": ml[1], "mlClosing": ml[3], "mlIntern": ml[5], "ninio": nn[1], "ninioCap": nn[2], "terminalAU": mi[3]}
    order = {"Triloops": 0, "Tetraloops": 1, "Hexaloops": 2}; T["special"] = [(k, h) for _, k, _, h in sorted(read_special(), key=lambda x: order[x[0]])]; T["duplex"] = (mi[0], mi[1])
    return T
TH = enthalpy_tables(); SH = dict(TH["special"]); CH = TH["scalars"]
class ModelH(Model):
    """Loop enthalpies."""
    def au(self, t): return CH["terminalAU"] if t >= 2 else 0
    def mm(self, tab, t, x, y): return TH[tab][t][4 * IX[x] + IX[y]]
    def init(self, t, l): return t[min(l, 30)]
    def hairpin(self, i, j):
        w = self.w; l = j - i - 1; t = PT[w[i] + w[j]]
        if w[i:j + 1] in SH: return SH[w[i:j + 1]]
        return self.init(TH["hairpin"], l) + (self.au(t) if l == 3 else self.mm("mismatchH", t, w[i + 1], w[j - 1]))
    def interior(self, i, j, k, l):
        w = self.w; a, b = k - i - 1, j - l - 1; t, u = PT[w[i] + w[j]], PT[w[l] + w[k]]
        if a == b == 0: return TH["stack"][t][u]
        if a == 0 or b == 0: s = a + b; return self.init(TH["bulge"], s) + (TH["stack"][t][u] if s == 1 else self.au(t) + self.au(u))
        x, y, x2, y2 = w[i + 1], w[j - 1], w[l + 1], w[k - 1]
        if (a, b) == (1, 1): return TH["int11"][t][u][4 * IX[x] + IX[y]]
        if (a, b) == (1, 2): return TH["int21"][t][u][16 * IX[x] + 4 * IX[x2] + IX[y]]
        if (a, b) == (2, 1): return TH["int21"][u][t][16 * IX[x2] + 4 * IX[x] + IX[y2]]
        if (a, b) == (2, 2): return TH["int22"][t][u][64 * IX[x] + 16 * IX[y2] + 4 * IX[x2] + IX[y]]
        tab = "mismatch1nI" if min(a, b) == 1 else "mismatch23I" if {a, b} == {2, 3} else "mismatchI"; d = abs(a - b)
        return self.init(TH["internal"], a + b) + (CH["ninioCap"] if d >= 5 else d * CH["ninio"]) + self.mm(tab, t, x, y) + self.mm(tab, u, x2, y2)
    def stem(self, t, x, y): return CH["mlIntern"] + self.au(t) + self.mm("mismatchM", t, x, y)
    def ml_close(self, i, j): w = self.w; return CH["mlClosing"] + self.stem(PT[w[j] + w[i]], w[j - 1], w[i + 1])
    def ext(self, i, j):
        w = self.w; t = PT[w[i] + w[j]]; e = self.au(t)
        if i > 0 and j + 1 < self.n: return e + self.mm("mismatchExt", t, w[i - 1], w[j + 1])
        if i > 0: return e + TH["dangle5"][t][IX[w[i - 1]]]
        if j + 1 < self.n: return e + TH["dangle3"][t][IX[w[j + 1]]]
        return e
class Mix(Model):
    """a dH + b dG37"""
    def __init__(self, w, a, b): super().__init__(w); self.a, self.b, self.g, self.h = a, b, Model(w), ModelH(w)
    def hairpin(self, *x): return self.a * self.h.hairpin(*x) + self.b * self.g.hairpin(*x)
    def interior(self, *x): return self.a * self.h.interior(*x) + self.b * self.g.interior(*x)
    def ml_close(self, *x): return self.a * self.h.ml_close(*x) + self.b * self.g.ml_close(*x)
    def ml_branch(self, *x): return self.a * self.h.ml_branch(*x) + self.b * self.g.ml_branch(*x)
    def ml_branch_edge(self, *x): return self.a * self.h.ml_branch_edge(*x) + self.b * self.g.ml_branch_edge(*x)
    def ext(self, *x): return self.a * self.h.ext(*x) + self.b * self.g.ext(*x)

def pack16(v):
    n = 0
    for k, e in enumerate(v): assert -32768 <= e < 32768; n |= (e + 32768) << (16 * k)
    return f"0x{n:0{4 * len(v)}x}"
def write_tables():
    o = ["""/-
Enthalpies of the Turner 2004 nearest-neighbour model, generated by tools/thermo_model.py from the official ViennaRNA
parameter file rna_turner2004.par (release 2.8.0, ../turner-designability/data/vienna).  Do not edit by hand.
Unit: dcal/mol = 0.01 kcal/mol.

Pair types (in this order): CG GC GU UG AU UA.  Letters (in this order): A C G U.
Packed rows: 16 bits (four hexadecimal digits) per entry, stored as value + 32768, entry 0 rightmost.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.Energy
namespace Frontiers.Enthalpy
open Turner (Base)
"""]
    ints = lambda v: "[" + ", ".join(map(str, v)) + "]"
    o.append("/-- `stack[t][u]`: outer pair type `t`, inner pair read from inside the loop (3' letter first). -/\ndef stack : List (List Int) :=\n  [" + ",\n   ".join(ints(r) for r in TH["stack"]) + "]\n")
    for k, d in (("hairpin", "Hairpin"), ("bulge", "Bulge"), ("internal", "Internal loop")):
        o.append(f"/-- {d} initiation, 0..30 unpaired sites (0 where the file has INF). -/\ndef {k} : List Int :=\n  [" + ",\n   ".join(", ".join(map(str, TH[k][i:i + 10])) for i in range(0, 31, 10)) + "]\n")
    for k, e in CH.items(): o.append(f"def {k} : Int := {e}")
    o.append("\n/-- Special hairpin loops with their closing pair; the value is the total enthalpy of the loop. -/\ndef special : List (List Base × Int) :=\n  [" + ",\n   ".join("([" + ", ".join("." + c for c in k) + f"], {e})" for k, e in TH["special"]) + "]\n")
    for k, d in (("dangle5", "5' dangling end on a pair"), ("dangle3", "3' dangling end on a pair")): o.append(f"/-- {d}: `[type][letter]`. -/\ndef {k} : List (List Int) :=\n  [" + ",\n   ".join(ints(r) for r in TH[k]) + "]\n")
    for k, d in (("mismatchH", "Terminal mismatch in a hairpin loop"), ("mismatchI", "Terminal mismatch in a general internal loop"), ("mismatch1nI", "Terminal mismatch in a 1 x n internal loop"),
                 ("mismatch23I", "Terminal mismatch in a 2 x 3 internal loop"), ("mismatchM", "Mismatch at a multiloop branch"), ("mismatchExt", "Mismatch at a pair of the exterior loop")):
        o.append(f"/-- {d}: row = pair type, entry `4 x + y`. -/\ndef {k} : List Nat :=\n  [" + ",\n   ".join(pack16(r) for r in TH[k]) + "]\n")
    for k, d in (("int11", "1 x 1 internal loops: entry `4 x + y`"), ("int21", "1 x 2 internal loops: entry `16 x + 4 y + z`"), ("int22", "2 x 2 internal loops: entry `64 x + 16 y + 4 z + u`")):
        o.append(f"/-- {d} of the row for two pair types. -/\ndef {k} : List (List Nat) :=\n  [" + ",\n   ".join("[" + ",\n    ".join(pack16(r) for r in a) + "]" for a in TH[k]) + "]\n")
    o.append("end Frontiers.Enthalpy"); open(os.path.join(OUT, "EnthalpyParams.lean"), "w", encoding="utf-8").write("\n".join(o) + "\n"); print("wrote EnthalpyParams")
if __name__ == "__main__": write_tables()
