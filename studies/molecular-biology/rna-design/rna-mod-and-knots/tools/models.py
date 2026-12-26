#!/usr/bin/env python3
"""Loop models in Python, written from PARAMETERS.md to mirror the Lean definitions (Modified/Energy.lean,
NonCanonical/Energy.lean), independently of the C++ engines.  Their energies enter the certificates, which the Lean
kernel checks against the Lean definitions.

  Turner(w)     Full Turner 2004, -d2, on a word over A C G U, with the Lean conventions outside the word
  ModLoops(w)   modified nucleotides P M S I (pseudouridine, N1-methylpseudouridine, N6-methyladenosine, inosine)
  Floppy(w)     canonical-only model: hairpin and internal loops without sequence-dependent terms (section C)

Tables of Turner 2004: read with tools/gen_full_tables.py of ../turner-designability (read-only).
Author: Pomirleanu Vlad-Andrei
"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "turner-designability", "tools"))
from gen_full_tables import read_par, tables  # noqa: E402

T = tables(read_par(os.path.join(HERE, "..", "data", "vienna", "rna_turner2004.par")))
SC = T["scalars"]
SPECIAL = dict(T["special"])
PT = {p: k for k, p in enumerate(["CG", "GC", "GU", "UG", "AU", "UA"])}
IX = {c: k for k, c in enumerate("ACGU")}


def log_ext(l): return ((l ** 1869 // 30 ** 1869).bit_length() - 1) // 25
def init(t, l): return t[l] if l <= 30 else t[30] + log_ext(l)
def nsub(a, b): return a - b if a > b else 0
def ptype(x, y): return PT.get(x + y, 6)


class Turner:
    """Lean: FullTurner.loopsOf true.  `f(i)` is the letter at site i (A outside the word)."""
    def __init__(self, w):
        self.w, self.n = w, len(w)
    def f(self, i): return self.w[i] if 0 <= i < self.n else "A"
    def au(self, t): return SC["terminalAU"] if t >= 2 else 0
    def mm(self, tab, t, x, y): return T[tab][t][4 * IX[x] + IX[y]] if t < 6 else -2048
    def pair(self, i, j): return i + 4 <= j and ptype(self.f(i), self.f(j)) < 6
    def special(self, i, j):
        if j in (i + 4, i + 5, i + 7):
            return SPECIAL.get("".join(self.f(k) for k in range(i, j + 1)))
        return None
    def hairpin(self, i, j):
        s = self.special(i, j)
        if s is not None: return s
        f = self.f; t = ptype(f(i), f(j))
        return init(T["hairpin"], nsub(j, i + 1)) + (self.au(t) if j == i + 4 else self.mm("mismatchH", t, f(i + 1), f(nsub(j, 1))))
    def stackv(self, t, u): return T["stack"][t][u] if t < 6 and u < 6 else 0
    def mixed(self, tab, a, b, t, u, x, y, x2, y2):
        return init(T["internal"], a + b) + min(SC["ninioMax"], abs(a - b) * SC["ninio"]) + self.mm(tab, t, x, y) + self.mm(tab, u, x2, y2)
    def interior_t(self, a, b, t, u, x, y, x2, y2):
        if a == b == 0: return self.stackv(t, u)
        if (a, b) in ((0, 1), (1, 0)): return init(T["bulge"], 1) + self.stackv(t, u)
        if a == 0 or b == 0: return init(T["bulge"], a + b) + self.au(t) + self.au(u)
        if (a, b) == (1, 1): return T["int11"][t][u][4 * IX[x] + IX[y]]
        if (a, b) == (1, 2): return T["int21"][t][u][16 * IX[x] + 4 * IX[x2] + IX[y]]
        if (a, b) == (2, 1): return T["int21"][u][t][16 * IX[x2] + 4 * IX[x] + IX[y2]]
        if a == 1 or b == 1: return self.mixed("mismatch1nI", a, b, t, u, x, y, x2, y2)
        if (a, b) == (2, 2): return T["int22"][t][u][64 * IX[x] + 16 * IX[y2] + 4 * IX[x2] + IX[y]]
        if (a, b) in ((2, 3), (3, 2)): return self.mixed("mismatch23I", a, b, t, u, x, y, x2, y2)
        return self.mixed("mismatchI", a, b, t, u, x, y, x2, y2)
    def interior(self, i, j, k, l):
        f = self.f
        return self.interior_t(nsub(k, i + 1), nsub(j, l + 1), ptype(f(i), f(j)), ptype(f(l), f(k)), f(i + 1), f(nsub(j, 1)), f(l + 1), f(nsub(k, 1)))
    def stem(self, t, x, y): return SC["mlIntern"] + self.au(t) + self.mm("mismatchM", t, x, y)
    def ml_close(self, i, j): f = self.f; return SC["mlClosing"] + self.stem(ptype(f(j), f(i)), f(nsub(j, 1)), f(i + 1))
    def ml_branch(self, i, j): f = self.f; return self.stem(ptype(f(i), f(j)), f(nsub(i, 1)), f(j + 1))
    def ml_unp(self): return SC["mlUnpaired"]
    def ext(self, i, j):
        f = self.f; t = ptype(f(i), f(j)); e = self.au(t)
        if 0 < i:
            if j + 1 < self.n: return e + self.mm("mismatchExt", t, f(i - 1), f(j + 1))
            return e + (T["dangle5"][t][IX[f(i - 1)]] if t < 6 else 0)
        if j + 1 < self.n: return e + (T["dangle3"][t][IX[f(j + 1)]] if t < 6 else 0)
        return e


# ---------------- modified nucleotides ----------------
MODP = json.load(open(os.path.join(HERE, "..", "data", "mod_params.json")))["mods"]
FALLBACK = {"A": "A", "C": "C", "G": "G", "U": "U", "P": "U", "M": "U", "S": "A", "I": "G"}
KX = "ACGUX"
def kix(vals):
    r = 0
    for v in vals: r = 5 * r + v
    return r
TABS = {}
for x, m in MODP.items():
    TABS[x] = {s: {kix([KX.index(c) for c in k]): v for k, v in m[s].items()} for s in ("stacking", "terminal", "mismatch", "dangle5", "dangle3")}
    TABS[x]["partners"] = [IX[c] for c in m["partners"]]
    TABS[x]["avail"] = (bool(m["stacking"]), bool(m["terminal"]), bool(m["mismatch"]))
MODS = ["P", "M", "S", "I"]


class ModLoops:
    """Lean: Modified.modLoops."""
    def __init__(self, w):
        self.w, self.n = w, len(w)
        self.base = Turner("".join(FALLBACK[c] for c in w))
        self.present = [x for x in MODS if x in w]
    def ms(self, i): return self.w[i] if 0 <= i < self.n else "A"
    def g(self, x, i): c = self.ms(i); return 4 if c == x else IX[FALLBACK[c]]
    def fb(self, i): return FALLBACK[self.ms(i)]
    def ptx(self, x, a, b):
        pp = TABS[x]["partners"]; ga, gb = self.g(x, a), self.g(x, b)
        return (ga == 4 and gb in pp) or (gb == 4 and ga in pp)
    def term_c(self, x, a, b):
        if not self.ptx(x, a, b): return 0
        v = TABS[x]["terminal"].get(5 * self.g(x, a) + self.g(x, b))
        return 0 if v is None else v - self.base.au(ptype(self.fb(a), self.fb(b)))
    def mm_c(self, x, a, b):
        t = ptype(self.fb(a), self.fb(b)); g = lambda i: self.g(x, i); X = TABS[x]
        if a > 0 and b + 1 < self.n:
            v = X["mismatch"].get(kix([g(b), g(b + 1), g(a), g(a - 1)]))
            return 0 if v is None else v - self.base.mm("mismatchM", t, self.fb(a - 1), self.fb(b + 1))
        if a > 0:
            v = X["dangle5"].get(kix([g(b), g(a), g(a - 1)]))
            return 0 if v is None else v - (T["dangle5"][t][IX[self.fb(a - 1)]] if t < 6 else 0)
        if b + 1 < self.n:
            v = X["dangle3"].get(kix([g(b), g(a), g(b + 1)]))
            return 0 if v is None else v - (T["dangle3"][t][IX[self.fb(b + 1)]] if t < 6 else 0)
        return 0
    def stack_c(self, x, i, j, k, l):
        if not (self.ptx(x, i, j) or self.ptx(x, l, k)): return 0
        g = lambda q: self.g(x, q)
        st = TABS[x]["stacking"]
        v = st.get(kix([g(i), g(k), g(j), g(l)]))          # orientation of the outer pair
        if v is None: v = st.get(kix([g(l), g(j), g(k), g(i)]))  # the same doublet read from the other strand
        return 0 if v is None else v - self.base.stackv(ptype(self.fb(i), self.fb(j)), ptype(self.fb(l), self.fb(k)))
    def hp_c(self, i, j):
        e = 0
        for x in self.present:
            st, te, mm = TABS[x]["avail"]
            if mm: e += self.mm_c(x, j, i)
            if te: e += self.term_c(x, i, j)
        return e
    def il_c(self, i, j, k, l):
        e = 0; u = nsub(k, i + 1) + nsub(j, l + 1)
        for x in self.present:
            st, te, mm = TABS[x]["avail"]
            if st and u <= 1: e += self.stack_c(x, i, j, k, l)
            if mm and k - i > 1 and j - l > 1: e += self.mm_c(x, j, i) + self.mm_c(x, k, l)
            if te and (i + 2 < k or l + 2 < j): e += self.term_c(x, i, j) + self.term_c(x, l, k)
        return e
    def stem_c(self, k, l):
        e = 0
        for x in self.present:
            st, te, mm = TABS[x]["avail"]
            if mm: e += self.mm_c(x, k, l)
            if te: e += self.term_c(x, k, l)
        return e
    def pair(self, i, j): return self.base.pair(i, j)
    def hairpin(self, i, j): return self.base.hairpin(i, j) + self.hp_c(i, j)
    def interior(self, i, j, k, l): return self.base.interior(i, j, k, l) + self.il_c(i, j, k, l)
    def ml_close(self, i, j): return self.base.ml_close(i, j) + self.hp_c(i, j)
    def ml_branch(self, i, j): return self.base.ml_branch(i, j) + self.stem_c(i, j)
    def ml_unp(self): return self.base.ml_unp()
    def ext(self, i, j): return self.base.ext(i, j) + self.stem_c(i, j)


# ---------------- structures ----------------
def pairs_of(s):
    p, st = {}, []
    for i, c in enumerate(s):
        if c == "(": st.append(i)
        elif c == ")": k = st.pop(); p[k] = i
    return p


def energy(m, s):
    p = pairs_of(s); n = len(s)
    def kids(a, b):
        r, k = [], a
        while k < b:
            if k in p: r.append((k, p[k])); k = p[k] + 1
            else: k += 1
        return r
    e = sum(m.ext(i, j) for i, j in kids(0, n))
    for i, j in p.items():
        assert m.pair(i, j), (s, i, j)
        c = kids(i + 1, j)
        if not c: e += m.hairpin(i, j)
        elif len(c) == 1: e += m.interior(i, j, *c[0])
        else: e += m.ml_close(i, j) + sum(m.ml_branch(*x) for x in c) + m.ml_unp() * (j - i - 1 - sum(y - x + 1 for x, y in c))
    return e
