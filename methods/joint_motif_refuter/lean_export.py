#!/usr/bin/env python3
"""Lean 4 module from a certificate of joint_motif_refuter (or tools/motif_refute).   Author: Pomirleanu Vlad-Andrei

   lean_export.py CERTIFICATE TARGET NAME TITLE [strict]        prints the module  Motif/NAME.lean
TARGET: dot-bracket string of a target that contains the motif, or a file with it.  strict: prove "not an MFE structure, not even tied" (every leaf must be < 0).
The module states two theorems: for every target that contains the motif, and for TARGET.  It needs formal/Motif/MotifSoundness.lean.

The tree and the rivals are taken over unchanged.  New is the division of the energy terms at each leaf into groups: terms that share open letters are merged,
cheapest merge first, until the sum of the joint maxima is below the threshold.  Deterministic.  Energies: ViennaRNA's loop functions (only to choose the groups;
Lean checks everything)."""
import itertools, os, re, sys
from functools import lru_cache
import RNA
PAIRS = ["AU", "UA", "CG", "GC", "GU", "UG"]; ENC = dict(A=1, C=2, G=3, U=4); TYPE = dict(CG=1, GC=2, GU=3, UG=4, AU=5, UA=6); par = RNA.param()
@lru_cache(None)
def ext(t, a, b): return RNA.E_ExtLoop(TYPE[t], ENC[a] if a else -1, ENC[b] if b else -1, par)
@lru_cache(None)
def mls(t, a, b): return RNA.E_MLstem(TYPE[t], ENC[a] if a else -1, ENC[b] if b else -1, par)
@lru_cache(None)
def hairpin(s): return RNA.fold_compound(s, RNA.md(), RNA.OPTION_EVAL_ONLY).eval_hp_loop(1, len(s))
@lru_cache(None)
def interior(l, r, pi, pj, pk, pl, a, b):
    left = [a[0]] + ["A"] * (l - 2) + [a[1]] if l > 1 else [a[0]] * l; right = [b[0]] + ["A"] * (r - 2) + [b[1]] if r > 1 else [b[0]] * r
    s = pi + "".join(left) + pk + "AAAA" + pl + "".join(right) + pj
    return RNA.fold_compound(s, RNA.md(), RNA.OPTION_EVAL_ONLY).eval_int_loop(1, len(s), l + 2, l + 7)
def table(s):
    st, p = [], [-1] * len(s)
    for i, c in enumerate(s):
        if c in "([": st.append(i)
        elif c in ")]": j = st.pop(); p[i], p[j] = j, i
    return p
class Cert:
    """a motif, its tree and its rivals; methods to bound E(rival) - E(motif) at a leaf"""
    def __init__(self, text):
        L = text.split("\n"); m = L[0].split()[1]; nt = int(L[1].split()[1]); self.tree = L[2:2 + nt]; self.rivals = [l for l in L[3 + nt:] if l]
        self.root = m[0] == "R"; self.mot = m.lstrip("R"); self.n = len(self.mot); self.mp = table(self.mot); self.leaf = {i for i, c in enumerate(self.mot) if c in "[]"}
        self.rep = [i if self.mp[i] < 0 else min(i, self.mp[i]) for i in range(self.n)]; self.dom = {v: (list("ACGU") if self.mp[v] < 0 else PAIRS) for v in set(self.rep)}; T = self.terms(self.mp); self.R = []
        for r in self.rivals:
            p = table(r); b = list(T); g = []
            for t in self.terms(p): (b.remove(t) if t in b else g.append(t))
            self.R.append((p, g, b, [(i, j) for i, j in enumerate(p) if j > i and self.mp[i] != j]))
        self.cache = {}
    def terms(self, p):
        n, r, i = self.n, [], 0
        while self.root and i < n:
            if p[i] > i: r.append(("ext", i, p[i])); i = p[i] + 1
            else: i += 1
        for i in range(n):
            if p[i] > i and i not in self.leaf:
                j, k, br, u = p[i], i + 1, [], 0
                while k < j:
                    if p[k] > k: br.append(k); k = p[k] + 1
                    else: u += 1; k += 1
                if not br: r.append(("hairpin", i, j))
                elif len(br) == 1: r.append(("interior", i, j, br[0], p[br[0]]))
                else: r.append(("mlClose", i, j)); r += [("mlBranch", k, p[k]) for k in br] + [("mlUnp",)] * u
        return r
    def reads(self, t):
        if t[0] == "mlUnp": return set()
        k, i, j = t[:3]; s = {i, j}; add = lambda *x: s.update(y for y in x if 0 <= y < self.n)
        if k in ("ext", "mlBranch"): add(i - 1, j + 1)
        elif k == "mlClose": add(i + 1, j - 1)
        elif k == "hairpin": add(*range(i, j + 1)) if j - i - 1 in (3, 4, 6) else add(i + 1, j - 1)
        else:
            add(t[3], t[4])
            if t[3] - i > 1 and j - t[4] > 1: add(i + 1, j - 1, t[3] - 1, t[4] + 1)
        return s
    def value(self, t, w):
        if t[0] == "mlUnp": return par.MLbase
        k, i, j = t[:3]; g = lambda x: w[x] if 0 <= x < self.n else None
        if k == "ext": return ext(w[i] + w[j], g(i - 1), g(j + 1))
        if k == "mlBranch": return mls(w[i] + w[j], g(i - 1), g(j + 1))
        if k == "mlClose": return par.MLclosing + mls(w[j] + w[i], g(j - 1), g(i + 1))
        if k == "hairpin": rd = self.reads(t); return hairpin("".join(w[x] if x in rd else "A" for x in range(i, j + 1)))
        a, b = t[3] - i - 1, j - t[4] - 1; both = a and b
        return interior(a, b, w[i], w[j], w[t[3]], w[t[4]], (w[i + 1], w[t[3] - 1]) if both else ("A", "A"), (w[t[4] + 1], w[j - 1]) if both else ("A", "A"))
    def varsOf(self, ts): return sorted({self.rep[x] for _, t in ts for x in self.reads(t)})
    def letters(self, asg):
        w = {}
        for v, c in asg.items():
            w[v] = c[0]
            if len(c) == 2: w[self.mp[v]] = c[1]
        return w
    def gmax(self, ts, dec):
        vs = self.varsOf(ts); key = (ts, tuple(dec.get(v) for v in vs))
        if key not in self.cache:
            op = [v for v in vs if v not in dec]; a = {v: dec[v] for v in vs if v in dec}; best = -10**9
            for ch in itertools.product(*(self.dom[v] for v in op)):
                a.update(zip(op, ch)); w = self.letters(a); best = max(best, sum(s * self.value(t, w) for s, t in ts))
            self.cache[key] = best
        return self.cache[key]
    def size(self, vs, dec):
        c = 1
        for v in vs:
            if v not in dec: c *= len(self.dom[v])
        return c
    def partition(self, k, dec, thr):
        """groups (tuples of signed terms) with sum of joint maxima < thr; cheapest merges first"""
        by = {}
        for s, ts in ((1, self.R[k][1]), (-1, self.R[k][2])):
            for t in ts: by.setdefault(tuple(sorted({self.rep[x] for x in self.reads(t)})), []).append((s, t))
        G = [tuple(x) for x in by.values()]
        while True:
            if sum(self.gmax(g, dec) for g in G) < thr: return tuple(G)
            best = None
            for a, b in itertools.combinations(range(len(G)), 2):
                va, vb = self.varsOf(G[a]), self.varsOf(G[b])
                if not any(v in vb and v not in dec for v in va): continue
                c = self.size(set(va) | set(vb), dec)
                if best is None or c < best[0]: best = (c, a, b)
            if best is None: raise SystemExit("leaf not closed")
            _, a, b = best; m = G[a] + G[b]; G = [g for i, g in enumerate(G) if i not in (a, b)] + [m]
    def records(self, thr):
        """walk the tree; every leaf gets a record (rival, groups); returns the tree as nested tuples, the records and the enumeration cost"""
        rec, at, seen, cost = [], 0, set(), 0
        def walk(dec):
            nonlocal at, cost
            kind, x = self.tree[at].split(); x = int(x); at += 1
            if kind == "V": return (x, [walk({**dec, x: c}) for c in self.dom[x]])
            new = None
            cand = [(sum(self.size(self.varsOf(g), dec) for g in G), i) for i, (k, G) in enumerate(rec) if k == x and all(self.size(self.varsOf(g), dec) <= 20000 for g in G) and sum(self.gmax(g, dec) for g in G) < thr]
            own = self.partition(x, dec, thr); oc = sum(self.size(self.varsOf(g), dec) for g in own)
            if cand and min(cand)[0] <= 2 * oc + 40: i = min(cand)[1]
            else: rec.append((x, own)); i = len(rec) - 1
            for g in rec[i][1]:
                vs = self.varsOf(g); key = (g, tuple(dec.get(v) for v in vs))
                if key not in seen: seen.add(key); cost += self.size(vs, dec)
            return i
        t = walk({}); assert at == len(self.tree); return t, rec, cost
LIMIT = 4000
def par_(s): return s.replace("[", "(").replace("]", ")")
def item(t): return " ".join(["." + t[0], *map(str, t[1:])])
def record(c, k, G):
    v = lambda ts: ", ".join(f"({x}, {x if c.mp[x] < 0 else c.mp[x]})" for x in c.varsOf(ts)); side = lambda ts, s: ", ".join(item(t) for q, t in ts if q == s)
    gs = ",\n      ".join(f"{{ vars := [{v(g)}], gain := [{side(g, 1)}], loss := [{side(g, -1)}] }}" for g in G)
    return f"  {{ S := ss! \"{par_(c.rivals[k])}\"\n    new := [{', '.join(f'({i}, {j})' for i, j in c.R[k][3])}]\n    groups := [\n      {gs}] }}"
def tree(c, t, ind="  "):
    if isinstance(t, int): return f"(.leaf {t})"
    x, ch = t; head = f"(.base {x}" if c.mp[x] < 0 else f"(.pair {x} {c.mp[x]}"
    if all(isinstance(q, int) for q in ch): return head + "".join(" " + tree(c, q) for q in ch) + ")"
    return head + "".join("\n" + ind + tree(c, q, ind + " ") for q in ch) + ")"
def keys(c, rec, t, dec):
    """groups with decided letters that occur below a node, with the number of letter combinations"""
    if isinstance(t, int): return {(g, tuple(dec.get(v) for v in c.varsOf(g))): c.size(c.varsOf(g), dec) for g in rec[t][1]}
    r = {}
    for q, ch in zip(c.dom[t[0]], t[1]): r.update(keys(c, rec, ch, {**dec, t[0]: q}))
    return r
def parts(c, rec, t, thr, limit):
    """definitions and theorems for the tree, divided into subtrees with at most `limit` letter combinations each"""
    out, cnt = [], itertools.count(1)
    def go(t, dec, word, top):
        name = "tree" if top else f"t{next(cnt)}"; thm = "tree_ok" if top else name + "_ok"; st = f"check motif {thr} rivals {word} {name} = true"
        if isinstance(t, int) or sum(keys(c, rec, t, dec).values()) <= limit:
            out.append(f"def {name} : Tree :=\n  {tree(c, t)}\n\ntheorem {thm} : {st} := by decide +kernel\n"); return name
        x, ch = t; names = []
        for q, sub in zip(c.dom[x], ch):
            w = f"(put {word} {x} .{q})" if len(q) == 1 else f"(put (put {word} {x} .{q[0]}) {c.mp[x]} .{q[1]})"
            names.append(go(sub, {**dec, x: q}, w, False))
        head = f".base {x}" if c.mp[x] < 0 else f".pair {x} {c.mp[x]}"; lem = "check_base" if c.mp[x] < 0 else "check_pair"
        out.append(f"def {name} : Tree := {head} {' '.join(names)}\n\ntheorem {thm} : {st} :=\n  {lem} (by decide +kernel) {' '.join(n + '_ok' for n in names)}\n"); return name
    go(t, {}, "0", True); return "\n".join(out)
def embed(c, T):
    tp = table(T)
    def go(pos):
        s = []
        for ch in c.mot:
            if pos >= len(T): return None
            if ch == "[":
                if tp[pos] <= pos: return None
                s.append(pos); pos = tp[pos]
            elif ch == "]": s.append(pos); pos += 1
            elif T[pos] != ch: return None
            else: s.append(pos); pos += 1
        return s if not c.root or pos == len(T) else None
    return next(s for s in map(go, [0] if c.root else range(len(T))) if s), tp
def context(T, tp, i, j, pos):
    """Ctx term for the marked pair at site pos inside T[i:j]"""
    if i == pos: return f"(.hole (ss! \"{T[tp[i] + 1:j]}\"))"
    if tp[i] < 0: return f"(.dot {context(T, tp, i + 1, j, pos)})"
    if pos < tp[i]: return f"(.inL {context(T, tp, i + 1, tp[i], pos)} (ss! \"{T[tp[i] + 1:j]}\"))"
    return f"(.inR (ss! \"{T[i + 1:tp[i]]}\") {context(T, tp, tp[i] + 1, j, pos)})"
def module(name, title, T, text, strict, src):
    c = Cert(text); t, rec, cost = c.records(0 if strict else 1); S, tp = embed(c, T); lf = [i for i, ch in enumerate(c.mot) if ch == "["]; leaves = sum(l[0] == "L" for l in c.tree); thr = 0 if strict else 1
    fills = ", ".join(f"({i}, ss! \"{T[S[i] + 1:tp[S[i]]]}\")" for i in lf); ctx = "(.hole .nil)" if c.root else context(T, tp, 0, len(T), S[0])
    concl = ("never_mfe", "is not a minimum-free-energy structure of any word, not even a tied one", "IsMFE") if strict else ("never_unique", "is not the unique minimum-free-energy structure of any word", "IsUniqueMFE")
    out = f"""/-
{title}
Generated by tools/gen_lean_certs.py from {src}.  Nothing here is trusted: the kernel checks all data.
Motif `{'R ' if c.root else ''}{c.mot}` (`[]` = leaf pair{', R = contains the exterior loop' if c.root else ''}); {leaves} leaves, {len(c.rivals)} rival{'s' if len(c.rivals) > 1 else ''}, {len(rec)} record{'s' if len(rec) > 1 else ''} (rival with a division of its terms into groups).
Author: Pomirleanu Vlad-Andrei
-/
import Motif.MotifSoundness
namespace Motif.{name}
open Turner (SS Tree)
open FullTurner (put)
set_option maxRecDepth 100000
set_option Elab.async false

/-- The target. -/
def target : SS := ss! "{T}"

/-- The motif; a pair with neighbouring sites is a leaf pair. -/
def motif : SS := ss! "{par_(c.mot)}"

/-- Contents of the leaf pairs in the target. -/
def fills : List (Nat × SS) := [{fills}]

/-- Position of the motif in the target. -/
def context : Ctx := {ctx}

def rivals : List Rival := [
{(',' + chr(10)).join(record(c, k, G) for k, G in rec)}]

{parts(c, rec, t, thr, LIMIT)}
theorem motif_ok : motifOK {str(c.root).lower()} motif = true := by decide +kernel
theorem rivals_ok : rivals.all (rivalOK {str(c.root).lower()} motif) = true := by decide +kernel
theorem place_eq : place {str(c.root).lower()} context (fun i => (fills.lookup i).getD .nil) motif = target := by decide +kernel

/-- **Every target that contains the motif** {concl[1]}. -/
theorem motif_{concl[0]} (C : Ctx) (fl : Nat → SS) (w : List Turner.Base) : ¬ {concl[2]} w (place {str(c.root).lower()} C fl motif) :=
  {concl[0]} motif_ok rivals_ok tree_ok C fl w

/-- **{title.split(':')[0]}** {concl[1]}. -/
theorem target_{concl[0]} (w : List Turner.Base) : ¬ {concl[2]} w target := by
  rw [← place_eq]; exact motif_{concl[0]} _ _ w

/-- In particular there is no design, also in the model without the limit of 30. -/
theorem target_undesignable : ¬ FullTurner.Designable target :=
  not_designable_of (by decide +kernel) fun w h => target_{concl[0]} w {'h.isMFE' if strict else 'h'}

end Motif.{name}
"""
    return out, (leaves, len(c.rivals), len(rec), cost)
if __name__ == "__main__":
    cert, target, name, title = sys.argv[1:5]; T = open(target).read().strip() if os.path.exists(target) else target; text, info = module(name, title, T, open(cert).read(), "strict" in sys.argv[5:], os.path.basename(cert)); sys.stdout.write(text)
    print("leaves %d, rivals %d, records %d, letter combinations to evaluate %d" % info, file=sys.stderr)
