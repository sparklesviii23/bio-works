#!/usr/bin/env python3
"""Certificates for the theorems about prefixes, escape barriers and uncertain loop energies (formal/FullTurner).
Nothing here is trusted: the Lean kernel checks all data.          Author: Pomirleanu Vlad-Andrei"""
import math, os, subprocess, sys
from full_model import *
from full_model import _edge
from gen_full_certs import parse, items, lean_item, arcs, cancel
from gen_lean import wrap
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, "../formal/FullTurner")
RT = 61.63207755
Y = ".(((((.(((((....))))).(((((....))))).)))))."
HP, BU, L11, L22 = ".((((((....)))))).", ".((((.((((....)))))))).", ".((((.((((....)))).)))).", ".((((..((((....))))..))))."
def run(*a): return subprocess.run([os.path.join(HERE, "kinetics_robust"), *a], capture_output=True, text=True).stdout
def floor_at(x, d): return math.floor(x * d) / d

# ---------- models ----------
class Plain(Model):
    u = SC["mlUnpaired"]
    def branch(self, i, j): return _edge(self, i, j)
class Worst(Plain):
    """Loops of the target cost +delta, all others -delta; unpaired sites in multiloops change by u."""
    def __init__(self, w, target, delta, u):
        super().__init__(w); self.marks = set(t for t in items(parse(target)) if t != ("mlUnp",)); self.d = delta; self.u = SC["mlUnpaired"] + u
    def s(self, *t): return self.d if t in self.marks else -self.d
    def hairpin(self, i, j): return super().hairpin(i, j) + self.s("hairpin", i, j)
    def interior(self, i, j, k, l): return super().interior(i, j, k, l) + self.s("interior", i, j, k, l)
    def ml_close(self, i, j): return super().ml_close(i, j) + self.s("mlClose", i, j)
    def branch(self, i, j): return _edge(self, i, j) + self.s("mlBranch", i, j)
    def ext(self, i, j): return super().ext(i, j) + self.s("ext", i, j)
    def energy(self, s):
        e = 0
        for t in items(parse(s)):
            if t == ("mlUnp",): e += self.u
            else: e += {"hairpin": self.hairpin, "interior": self.interior, "mlClose": self.ml_close, "mlBranch": self.branch, "ext": self.ext}[t[0]](*t[1:])
        return e
def mark_tables(target):
    A = B = 0
    for t in items(parse(target)):
        if t[0] == "hairpin": A |= (4096 * t[2]) << (24 * t[1])
        elif t[0] == "mlClose": A |= (4096 * t[2] + 1) << (24 * t[1])
        elif t[0] == "interior": A |= (4096 * t[2] + 64 * t[3] + t[4]) << (24 * t[1])
        elif t[0] == "ext": B |= (4096 * t[2] + 1) << (24 * t[1])
        elif t[0] == "mlBranch": B |= (4096 * t[2] + 2) << (24 * t[1])
    return A, B

# ---------- tables ----------
def pairs_of(m): return [[j for j in range(i + 4, m.n) if m.pair(i, j)] for i in range(m.n)]
def mc(m):
    """Upper McCaskill tables (units of 2^-64), as checked by McCaskillCheck.lean."""
    n = m.n; P = pairs_of(m); V = {}; R = [{}, {}, {}]; un = wub(m.u); div = lambda a, b: -(-a // b)
    br = {(i, j): wub(m.branch(i, j)) for i in range(n) for j in P[i]}
    for e in range(n + 1): R[0][e, e] = D; R[1][e, e] = R[2][e, e] = 0
    for d in range(1, n + 1):
        for i in range(n - d + 1):
            j = i + d; q = j - 1
            if q in P[i]:
                s = wub(m.hairpin(i, q)) * D + sum(wub(m.interior(i, q, k, l)) * V[k, l] for k in range(i + 1, q - 4) for l in P[k] if l < q)
                V[i, q] = div(s + wub(m.ml_close(i, q)) * R[2][i + 1, q], D)
            for a in range(3):
                s = un * R[a][i + 1, j] * D + sum(br[i, k] * V[i, k] * R[max(a - 1, 0)][k + 1, j] for k in P[i] if k < j)
                R[a][i, j] = div(s, D * D)
    W = ladder_row(V, P, n, m.ext)
    return V, R, W
def ladder_row(V, P, k, ext):
    W = [0] * k + [D]; u0 = wub(0)
    for i in range(k - 1, -1, -1):
        s = u0 * W[i + 1] * D + sum(wub(ext(i, j)) * V[i, j] * W[j + 1] for j in P[i] if j < k)
        W[i] = -(-s // (D * D))
    return W
def zuker(m, mark=None, Q=0):
    """Zuker tables for structures with exactly q marked pairs, q = 0..Q."""
    n = m.n; P = pairs_of(m); V = [{} for _ in range(Q + 1)]; R = [[{}, {}, {}] for _ in range(Q + 1)]; o = lambda i, j: int(bool(mark) and (i, j) in mark)
    for q in range(Q + 1):
        for e in range(n + 1):
            for a in range(3): R[q][a][e, e] = 0 if q == a == 0 else INF
    cap = lambda x: min(x, INF)
    for d in range(1, n + 1):
        for i in range(n - d + 1):
            j = i + d; b = j - 1
            if b in P[i]:
                for q in range(Q + 1):
                    r = q - o(i, b); v = INF
                    if r >= 0:
                        if r == 0: v = m.hairpin(i, b)
                        for k in range(i + 1, b - 4):
                            for l in P[k]:
                                if l >= b: break
                                v = min(v, m.interior(i, b, k, l) + V[r][k, l])
                        v = min(v, m.ml_close(i, b) + R[r][2][i + 1, b])
                    V[q][i, b] = cap(v)
            for q in range(Q + 1):
                for a in range(3):
                    s = cap(m.u + R[q][a][i + 1, j])
                    for k in P[i]:
                        if k >= j: break
                        for q1 in range(q + 1): s = min(s, m.branch(i, k) + V[q1][i, k] + R[q - q1][max(a - 1, 0)][k + 1, j])
                    R[q][a][i, j] = s
    W = [[INF] * (n + 1) for _ in range(Q + 1)]; W[0][n] = 0
    for i in range(n - 1, -1, -1):
        for q in range(Q + 1): W[q][i] = min([W[q][i + 1]] + [m.ext(i, k) + V[q1][i, k] + W[q - q1][k + 1] for k in P[i] for q1 in range(q + 1)])
    return V, R, W

def optimum(m):
    """A structure with the lowest energy."""
    V, R, W = zuker(m); V, R, W = V[0], R[0], W[0]; P = pairs_of(m); s = ["."] * m.n
    def pair(i, j):
        s[i], s[j] = "(", ")"
        if V[i, j] == m.hairpin(i, j): return
        for k in range(i + 1, j - 4):
            for l in P[k]:
                if l < j and V[i, j] == m.interior(i, j, k, l) + V[k, l]: return pair(k, l)
        i, a = i + 1, 2
        while i < j:
            if R[a][i, j] == m.u + R[a][i + 1, j]: i += 1; continue
            k = next(k for k in P[i] if k < j and R[a][i, j] == m.branch(i, k) + V[i, k] + R[max(a - 1, 0)][k + 1, j]); pair(i, k); i = k + 1; a = max(a - 1, 0)
    i = 0
    while i < m.n:
        if W[i] == W[i + 1]: i += 1; continue
        k = next(k for k in P[i] if W[i] == m.ext(i, k) + V[i, k] + W[k + 1]); pair(i, k); i = k + 1
    s = "".join(s); assert m.energy(s) == W[0], (s, m.energy(s), W[0]); return s, W[0]

# ---------- Lean text ----------
def npack(name, V, R, W, n, doc):
    big = max([*V.values(), *W] + [x for t in R for x in t.values()]).bit_length(); b = -(-big // 8) * 8
    return b, f"/-- {doc} -/\ndef {name} : NCert := npacked {b}\n  " + "\n  ".join(rows(t, n, b, True) for t in (V, *R)) + f"\n  0x{sum(x << (b * i) for i, x in enumerate(W)):x}\n"
def zpack(V, R, W, n): return "packed\n  " + "\n  ".join(rows(t, n, 16, False, 32768) for t in (V, *R)) + f"\n  0x{sum((x + 32768) << (16 * i) for i, x in enumerate(W)):x}"
def zdef(name, m, doc):
    V, R, W = zuker(m); return f"/-- {doc} -/\ndef {name} : Cert := {zpack(V[0], R[0], W[0], m.n)}\n", W[0][0]
def header(doc, imports): return ["/-", doc, "Generated by tools/gen_kinetics_certs.py.  Nothing here is trusted: the kernel checks all data.", "Author: Pomirleanu Vlad-Andrei", "-/", *[f"import {i}" for i in imports],
                                  "namespace FullTurner.Certs", "open Turner (SS)", "set_option maxRecDepth 100000", ""]
def write(name, lines): open(os.path.join(OUT, name + ".lean"), "w", encoding="utf-8").write("\n".join(lines) + "\n"); print("wrote", name)
def code(s):
    a = 1
    for c in s: a = 3 * a + ".()".index(c)
    return a

# ---------- native structures of a prefix ----------
def cut(t, k):
    st, r = [], list(t[:k])
    for i, c in enumerate(r):
        if c == "(": st.append(i)
        elif c == ")": st.pop()
    for i in st: r[i] = "."
    return "".join(r)
def natives(w, t, k, need):
    """Few structures with pairs of the target only, whose weights exceed `need` (units of 2^-64)."""
    m = Plain(w[:k]); base = cut(t, k); st, prs = [], []
    for i, c in enumerate(base):
        if c == "(": st.append(i)
        elif c == ")": prs.append((st.pop(), i))
    # dynamic program is not needed: greedy enumeration by removing pairs at helix ends
    seen, todo = {}, [base, "." * k]
    while todo:
        s = todo.pop()
        if s in seen: continue
        seen[s] = m.energy(s)
        if len(seen) > 4000: break
        cur = [p for p in prs if s[p[0]] == "("]
        if len(cur) > 0 and seen[s] < min(seen.values()) + 900:
            for a, b in cur:
                if len(cur) > 8 and (a + 1, b - 1) in cur and (a - 1, b + 1) in cur: continue
                todo.append(s[:a] + "." + s[a + 1:b] + "." + s[b + 1:])
    best = sorted(seen.items(), key=lambda x: x[1]); tot, out = 0, []
    for s, e in best:
        tot += wlb(e); out.append(s)
        if tot >= need: return sorted(out, key=code)
    raise SystemExit(f"native structures insufficient at k = {k}: {tot / need}")
def ladder(name, w, t, V, p, q, doc):
    n = len(w); m = Plain(w); P = pairs_of(m); out, cnt, rws = [], 0, []
    for k in range(n + 1): rws.append(ladder_row(V, P, k, Plain(w[:k]).ext))
    b = -(-max(x for r in rws for x in r).bit_length() // 8) * 8; worst = 9
    for k in range(n + 1):
        W = rws[k]; Rs = natives(w, t, k, -(-p * W[0] // q)) if k else [""]; cnt += len(Rs)
        out.append(f"(0x{sum(x << (b * i) for i, x in enumerate(W)):x},\n    [" + ", ".join(f'ss! "{s}"' for s in Rs) + "])")
    print(f"  {name}: {cnt} native structures")
    return f"/-- {doc} -/\ndef {name} : List (Nat × List SS) := [\n  " + ",\n  ".join(out) + "]\n", b

# ---------- data ----------
# name, word, target, (native probability for all prefixes), radius for the unique optimum, (radius, probability) for the worst-case ensemble
SAFE = [
  ("safeHairpin18", "AGCGGCCGAAAGGCCGCA", HP, (966, 1000), 126, 70),
  ("safeBulge23", "AGCUGAGUCCUAAUGGACCAGCA", BU, (954, 1000), 112, 60),
  ("safeLoop24", "AGCCGGGAUCAAUAGAUCGCGGCA", L11, (964, 1000), 108, 50),
  ("safeLoop26", "AGAUCUUGGCCUUAUGGCCUUGAUCA", L22, (951, 1000), 104, 50),
  ("safeJunction", "ACACCCAGCCACGAAAGUGGCAGCACCGAAAGGUGCAGGGUGG", Y, (911, 1000), 50, 20),
]
# name, word, target, prefix length, trap
TRAPS = [
  ("bulgeTrap", "AGCCGCGGUGGCGGCACCCGGCA", BU, 16, ".(((((....)))))."),
  ("junctionTrap", "AGCGCCAGGGCCCUCGGGCCCAGCGGCGCAGGCCGCAGGCGCA", Y, 30, ".(((((.(((((....)))))...)))))."),
]
# name, word, target, radius at which another structure takes over, rival
FRAGILE = [
  ("bulgeFragile", "CGUCGACUGCUGCGGUAGCGGCU", BU, 14, "........(((((....)))))."),
  ("junctionFragile", "AGGUGGAGUUGCAUGUGCAACAGGCGCGUCGGCGCCGCCACCC", Y, 8, ".(((((.((((.((((((.....)))))))))).)))))...."),
]
def second(w, t, e):  # energy of the best structure different from the target, from the C++ engine
    o = subprocess.run([os.path.join(HERE, "full_turner"), "subopt", w, "500"], capture_output=True, text=True).stdout.split("\n")
    L = [l.split()[:2] for l in o if l and l[0] in ".("]; assert L[0][0] == t and int(L[0][1]) == e, (w, L[:2]); return L[1][0], int(L[1][1]) - e
def prob(m, t, W0): return math.exp(-m.energy(t) / RT) * D / W0
def q4(x): return math.floor(x * 10000 - 1e-6)
def trap_pairs(s):
    st, r = [], []
    for i, c in enumerate(s):
        if c == "(": st.append(i)
        elif c == ")": r.append((st.pop(), i))
    return r
def graded(name, w, trap, goal, doc):
    mark = set(trap_pairs(trap)) - set(trap_pairs(goal)); m = Plain(w); V, R, W = zuker(m, mark, 1); B = W[1][0]
    txt = f"/-- {doc} -/\ndef {name} : GCert := gpacked\n  ({zpack(V[0], R[0], W[0], m.n)})\n  ({zpack(V[1], R[1], W[1], m.n)})\n"
    print(f"  {name}: E(trap) {m.energy(trap)}, every path reaches {B}, barrier >= {B - m.energy(trap)}; marked {sorted(mark)}")
    return txt

FORCED, STEPS = "(.(.(...).).).", [(4, 8), (0, 12), (2, 10), 1, 3, 9, 11]  # target, order in which the letters are forced
def forced_trees():
    """For each step one refutation tree for every choice of letters that differs from GC (pairs) or G (single sites)."""
    T = parse(FORCED); pat = "." * len(FORCED); code = "0"; rivals, defs, thms, total = [], [], [], 0
    put = lambda q, i, c: q[:i] + c + q[i + 1:]
    def tree(q):
        best = None
        for seed in ("1", "2", "3"):
            L = subprocess.run([os.path.join(HERE, "forced_word"), FORCED, q, seed], capture_output=True, text=True).stdout.split("\n"); assert L[0].startswith("TREE"), (q, L[0])
            if best is None or int(L[0].split()[1]) < int(best[0].split()[1]): best = L
        k = next(i for i, l in enumerate(best) if l.startswith("RIVALS")); nodes, rv = best[1:k], [x for x in best[k + 1:] if x]
        for r in rv:
            if r not in rivals: rivals.append(r)
        pos = 0
        def go():
            nonlocal pos
            a = nodes[pos].split(); pos += 1
            if a[0] == "L": return f"(.leaf {rivals.index(rv[int(a[1])])})"
            return f"(.{'pair' if a[0] == 'P' else 'base'} {' '.join(a[1:])} {' '.join(go() for _ in range(6 if a[0] == 'P' else 4))})"
        return go(), int(best[0].split()[1])
    for n, v in enumerate(STEPS):
        opts = [x for x in ("AU", "UA", "CG", "GU", "UG")] if isinstance(v, tuple) else list("ACU")
        for o in opts:
            if isinstance(v, tuple): q = put(put(pat, v[0], o[0]), v[1], o[1]); c = f"put (put ({code}) {v[0]} .{o[0]}) {v[1]} .{o[1]}"
            else: q = put(pat, v, o); c = f"put ({code}) {v} .{o}"
            text, leaves = tree(q); total += leaves; name = f"forced_{n}_{o}"
            defs.append(f"def {name} : Tree :=\n  {wrap(text)}\n"); thms.append(f"theorem {name}_ok : checkTree true forcedT 1 forced_rivals ({c}) {name} = true := by decide +kernel\n")
        if isinstance(v, tuple): pat = put(put(pat, v[0], "G"), v[1], "C"); code = f"put (put ({code}) {v[0]} .G) {v[1]} .C"
        else: pat = put(pat, v, "G"); code = f"put ({code}) {v} .G"
    R = []
    for s in rivals:
        S = parse(s); g, l = cancel(items(S), items(T)); ta = arcs(0, T); new = [x for x in arcs(0, S) if x not in ta]
        R.append("{ S := ss! \"%s\"\n    new := [%s]\n    gain := [%s]\n    loss := [%s] }" % (s, ", ".join(f"({a}, {b})" for a, b in new), ", ".join(map(lean_item, g)), ", ".join(map(lean_item, l))))
    print(f"  forced word {pat}: {total} leaves, {len(rivals)} rivals")
    o = ["/-", "Decision trees which show that only words of the form `GGGGG...CGCGC.` can have the target `(.(.(...).).).` as their unique optimum.",
         "Generated by tools/gen_kinetics_certs.py.  Nothing here is trusted: the kernel checks all data.", "Author: Pomirleanu Vlad-Andrei", "-/", "import FullTurner.Refute",
         "namespace FullTurner.Trees", "open Turner (SS Tree)", "set_option maxRecDepth 100000", "",
         f"def forcedT : SS := ss! \"{FORCED}\"\n", "def forced_rivals : List Rival := [\n  " + ",\n  ".join(R) + "]\n",
         "theorem forced_rivals_ok : forced_rivals.all (rivalOK forcedT.size forcedT) = true := by decide +kernel\n", *defs, *thms, "end FullTurner.Trees"]
    write("TreesForced", o)

def main():
    info = []; forced_trees()
    for part, names in (("CertsSafe", ("safeHairpin18", "safeBulge23", "safeLoop24", "safeLoop26")), ("CertsSafeJunction", ("safeJunction",))):
        o = header("McCaskill tables with the exterior loops of all prefixes, and native structures of every prefix.", ["FullTurner.PrefixCert"])
        for name, w, t, (p, q), r, d in SAFE:
            if name not in names: continue
            m = Plain(w); V, R, W = mc(m); b, txt = npack(name + "_mc", V, R, W, m.n, f"McCaskill tables for `{w}` (upper bounds, unit 2^-64).")
            lad, lb = ladder(name + "_ladder", w, t, V, p, q, f"Exterior loops and native structures for all prefixes of `{w}`.")
            o += [txt, lad]; S, g = second(w, t, m.energy(t)); V2, R2, W2 = zuker(m)
            o += [f"/-- Zuker tables for `{w}`. -/\ndef {name}_dp : Cert := {zpack(V2[0], R2[0], W2[0], m.n)}\n"]
            info.append((name, f"E {m.energy(t)} gap {g} second {S} P >= {q4(prob(m, t, W[0]))}/10000 ladder bits {lb}"))
        write(part, o + ["end FullTurner.Certs"])
    for part, names in (("CertsRobust", ("safeHairpin18", "safeBulge23", "safeLoop24", "safeLoop26")), ("CertsRobustJunction", ("safeJunction",))):
        o = header("Worst-case tables: the loops of the target cost +delta, all others -delta.", ["FullTurner.RobustZukerSound", "FullTurner.RobustMcCaskillSound"])
        for name, w, t, _, r, d in SAFE:
            if name not in names: continue
            A, B = mark_tables(t); ends = [(-1, "")] + ([(1, "'")] if ("mlUnp",) in items(parse(t)) else [])
            o += [f"/-- Loops of the target `{t}`. -/\ndef {name}_A : Nat := 0x{A:x}\ndef {name}_B : Nat := 0x{B:x}\n"]
            for s, suf in ends:
                txt, w0 = zdef(f"{name}_rz{suf}", Worst(w, t, r, s * r), f"Zuker tables for `{w}`, delta = {r}, unpaired sites in multiloops {s * r:+d}."); o += [txt]
                mw = Worst(w, t, d, s * d); V, R, W = mc(mw); o += [npack(f"{name}_rm{suf}", V, R, W, mw.n, f"McCaskill tables for `{w}`, delta = {d}, unpaired sites in multiloops {s * d:+d}.")[1]]
                wr = Worst(w, t, r + 1, s * (r + 1)); S, e = optimum(wr); info.append((name + suf, f"radius {r} + 1, unpaired {s * (r + 1):+d}: target {wr.energy(t)}, optimum {e} {S if S != t else '-'}"))
                info.append((name + suf, f"radius {r}: E {Worst(w, t, r, s * r).energy(t)} optimum {w0}; delta {d}: P >= {q4(prob(mw, t, W[0]))}/10000"))
        write(part, o + ["end FullTurner.Certs"])
    o = header("Tables for the words that are caught in a wrong structure during transcription.", ["FullTurner.Barrier", "FullTurner.McCaskillCheck"])
    for name, w, t, k, trap in TRAPS:
        m = Plain(w); V, R, W = mc(m); o += [npack(name + "_mc", V, R, W, m.n, f"McCaskill tables for `{w}`.")[1]]; P1 = q4(prob(m, t, W[0]))
        u = w[:k]; mu = Plain(u); V, R, W = mc(mu); o += [npack(name + "_mck", V, R, W, k, f"McCaskill tables for the prefix `{u}`.")[1]]
        info.append((name, f"P(T) >= {P1}/10000, P(trap | {k}) >= {q4(prob(mu, trap, W[0]))}/10000"))
        o += [graded(name + "_cut", u, trap, cut(t, k), "Zuker tables for structures of the prefix with no and with exactly one pair of the trap.")]
        if len(w) < 30: o += [graded(name + "_cutn", w, trap + "." * (len(w) - k), t, "The same for the whole word.")]
    write("CertsTraps", o + ["end FullTurner.Certs"])
    o = header("Tables for the words that are destroyed by small changes of the loop energies.", ["FullTurner.McCaskillCheck", "FullTurner.Refute"])
    for name, w, t, d, rival in FRAGILE:
        m = Plain(w); V, R, W = mc(m); V2, R2, W2 = zuker(m); o += [npack(name + "_mc", V, R, W, m.n, f"McCaskill tables for `{w}`.")[1], f"/-- Zuker tables for `{w}`. -/\ndef {name}_dp : Cert := {zpack(V2[0], R2[0], W2[0], m.n)}\n"]
        S, g = second(w, t, m.energy(t)); kinds = {}
        def kind(x):
            n = m.n; nb = lambda i: w[i] if 0 <= i < n else "-"
            if x[0] == "hairpin": return "H" + w[x[1]:x[2] + 1]
            if x[0] == "interior": a, b = w[x[1]:x[3] + 1], w[x[4]:x[2] + 1]; return "I" + "|".join(sorted((a, b)))
            if x[0] == "ext": return "E" + nb(x[1] - 1) + w[x[1]] + w[x[2]] + nb(x[2] + 1)
            if x[0] == "mlClose": return "C" + w[x[1]] + w[x[2]] + w[x[1] + 1] + w[x[2] - 1]
            if x[0] == "mlBranch": return "B" + w[x[1] - 1] + w[x[1]] + w[x[2]] + w[x[2] + 1]
            return "U"
        for x in items(parse(t)): kinds.setdefault(kind(x), [0, x])[0] += 1
        for x in items(parse(rival)): kinds.setdefault(kind(x), [0, x])[0] -= 1
        plus = [v[1] for v in kinds.values() if v[0] > 0]; tot = sum(abs(v[0]) for v in kinds.values())
        o += [f"/-- Loops of the target that are not compensated by equal loops of the rival. -/\ndef {name}_plus : List Turner.Item :=\n  [" + ", ".join(lean_item(x) for x in plus) + "]\n"]
        info.append((name, f"E {m.energy(t)} gap {g} second {S} P >= {q4(prob(m, t, W[0]))}/10000; rival {m.energy(rival)}, {tot} terms, flips at {(m.energy(rival) - m.energy(t)) / tot:.2f}"))
    write("CertsFragile", o + ["end FullTurner.Certs"])
    def pairs(*q):
        r = ["."] * 12
        for a, b in q: r[a], r[b] = "(", ")"
        return "".join(r)
    wrong = [pairs((a, b)) for a in range(5) for b in (8, 10) if (a, b) not in ((4, 8), (2, 10))] + [pairs((a, 10), (b, 8)) for a in range(5) for b in range(a + 1, 5) if (a, b) != (2, 4)]
    V2, R2, W2 = zuker(Plain("GGGGGAUUCGCGCA")); o = header("Tables for a target that can be designed only by words with a trap.", ["FullTurner.ZukerSound"])
    o += [f"/-- Zuker tables for `GGGGGAUUCGCGCA`. -/\ndef forced14_dp : Cert := {zpack(V2[0], R2[0], W2[0], 14)}\n",
          "/-- Structures of `GGGGGxyzCGCG` with a wrong pair, possible for all letters `x`, `y`, `z`. -/\ndef forced14_wrong : List SS := [\n  " + ", ".join(f'ss! "{x}"' for x in sorted(wrong, key=code)) + "]\n"]
    write("CertsForced", o + ["end FullTurner.Certs"])
    for n, s in info: print(f"{n:18s} {s}")
if __name__ == "__main__": main()
