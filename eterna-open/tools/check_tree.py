"""Independent check of a decision-tree certificate (motif_refute) with ViennaRNA's loop energies.   Author: Pomirleanu Vlad-Andrei
   check_tree.py TARGETFILE CERT
1. The motif occurs in the target; the rivals are expanded to full-length structures; all interior loops have at most 30 unpaired sites.
2. The tree covers all words.  At every leaf the new pairs of the rival are decided and legal, and the exact maximum of
   E(rival) - E(target) over all words reaching the leaf (variable elimination, not the bounds of the C++ tool) is <= 0.
3. On random words of the full target the term sums equal ViennaRNA's energy differences of the full-length structures."""
import itertools, random, sys
from functools import lru_cache
import RNA

PAIRS = ["AU", "UA", "CG", "GC", "GU", "UG"]; ENC = dict(A=1, C=2, G=3, U=4); TYPE = dict(CG=1, GC=2, GU=3, UG=4, AU=5, UA=6)
par = RNA.param()
def stem(f, t, a, b): return f(TYPE[t], ENC[a] if a else -1, ENC[b] if b else -1, par)
@lru_cache(None)
def ext(t, a, b): return stem(RNA.E_ExtLoop, t, a, b)
@lru_cache(None)
def mls(t, a, b): return stem(RNA.E_MLstem, t, a, b)
@lru_cache(None)
def hairpin(s): return RNA.fold_compound(s, RNA.md(), RNA.OPTION_EVAL_ONLY).eval_hp_loop(1, len(s))
@lru_cache(None)
def interior(l, r, pi, pj, pk, pl, a, b):   # sizes l, r; letters of both pairs and the mismatches
    left = [a[0]] + ["A"] * (l - 2) + [a[1]] if l > 1 else [a[0]] * l
    right = [b[0]] + ["A"] * (r - 2) + [b[1]] if r > 1 else [b[0]] * r
    s = pi + "".join(left) + pk + "AAAA" + pl + "".join(right) + pj; i, k = 1, l + 2
    return RNA.fold_compound(s, RNA.md(), RNA.OPTION_EVAL_ONLY).eval_int_loop(i, len(s), k, k + 5)

T = open(sys.argv[1]).read().strip(); N = len(T); L = open(sys.argv[2]).read().split("\n"); mot = L[0].split()[1]; nt = int(L[1].split()[1]); tree = L[2:2 + nt]; rivals = [l for l in L[3 + nt:] if l]
assert int(L[2 + nt].split()[1]) == len(rivals)
root = mot[0] == "R"; mot = mot.lstrip("R"); n = len(mot)
def table(s):
    st, p = [], [-1] * len(s)
    for i, c in enumerate(s):
        if c in "([": st.append(i)
        elif c in ")]": j = st.pop(); p[i], p[j] = j, i
    assert not st; return p
tp = table(T); mp = table(mot); leaf = {i for i, c in enumerate(mot) if c in "[]"}
def embed(pos):
    sites = []
    for c in mot:
        if pos >= N: return None
        if c == "[":
            if tp[pos] <= pos: return None
            sites.append(pos); pos = tp[pos]
        elif c == "]": sites.append(pos); pos += 1
        else:
            if T[pos] != c: return None
            sites.append(pos); pos += 1
    return sites if not root or pos == N else None
cand = [s for s in ([embed(0)] if root else [embed(i) for i in range(N)]) if s]; assert cand, "motif does not occur"; S = cand[0]
def terms(p, leaves):
    m, r = len(p), []
    if root or leaves is None:
        i = 0
        while i < m:
            if p[i] > i: r.append(("e", i, p[i])); i = p[i] + 1
            else: i += 1
    for i in range(m):
        if p[i] > i and not (leaves and i in leaves):
            j, k, br, u = p[i], i + 1, [], 0
            while k < j:
                if p[k] > k: br.append(k); k = p[k] + 1
                else: u += 1; k += 1
            if not br: assert u >= 3; r.append(("h", i, j))
            elif len(br) == 1: assert u <= 30, "interior loop above 30"; r.append(("i", i, j, br[0], p[br[0]]))
            else: r.append(("c", i, j)); r += [("b", k, p[k]) for k in br]
    return r
def reads(t, m):
    k, i, j = t[:3]; s = {i, j}; add = lambda *x: s.update(y for y in x if 0 <= y < m)
    if k in "eb": add(i - 1, j + 1)
    elif k == "c": add(i + 1, j - 1)
    elif k == "h": add(*range(i, j + 1)) if j - i - 1 in (3, 4, 6) else add(i + 1, j - 1)
    else: add(t[3], t[4]); a, b = t[3] - i - 1, j - t[4] - 1; (add(i + 1, j - 1, t[3] - 1, t[4] + 1) if a and b else None)
    return s
def value(t, w, m):
    k, i, j = t[:3]; g = lambda x: w[x] if 0 <= x < m else None
    if k == "e": return ext(w[i] + w[j], g(i - 1), g(j + 1))
    if k == "b": return mls(w[i] + w[j], g(i - 1), g(j + 1))
    if k == "c": return par.MLclosing + mls(w[j] + w[i], g(j - 1), g(i + 1))
    if k == "h": return hairpin("".join(w[x] if x in reads(t, m) else "A" for x in range(i, j + 1)))
    a, b = t[3] - i - 1, j - t[4] - 1; both = a and b
    return interior(a, b, w[i], w[j], w[t[3]], w[t[4]], (w[i + 1], w[t[3] - 1]) if both else ("A", "A"), (w[t[4] + 1], w[j - 1]) if both else ("A", "A"))
TM = terms(mp, leaf); rep = [i if mp[i] < 0 else min(i, mp[i]) for i in range(n)]; dom = {v: (list("ACGU") if mp[v] < 0 else PAIRS) for v in set(rep)}
RT = []
for r in rivals:
    p = table(r); assert [i for i, c in enumerate(r) if c in "[]"] == sorted(leaf) and p != mp and (root or p[0] == n - 1); a, b = terms(p, leaf), list(TM); pos = []
    for t in a: (b.remove(t) if t in b else pos.append(t))
    RT.append((p, [(1, t) for t in pos] + [(-1, t) for t in b], [(i, j) for i, j in enumerate(p) if j > i and mp[i] != j]))
def letters(asg):
    w = {}
    for v, c in asg.items():
        w[v] = c[0]
        if len(c) == 2: w[mp[v]] = c[1]
    return w
def exactMax(k, dec):
    fac = []                                         # (variables, table)
    for sg, t in RT[k][1]:
        vs = sorted({rep[x] for x in reads(t, n)}); op = [v for v in vs if v not in dec]; tab = {}
        for ch in itertools.product(*(dom[v] for v in op)):
            a = {v: dec[v] for v in vs if v in dec}; a.update(zip(op, ch)); tab[ch] = sg * value(t, letters(a), n)
        fac.append((op, tab))
    const = 0
    while True:
        const += sum(t[()] for o, t in fac if not o); fac = [x for x in fac if x[0]]
        if not fac: return const
        vs = {v for o, _ in fac for v in o}
        def cost(v):
            u = {x for o, _ in fac if v in o for x in o}; c = 1
            for x in u: c *= len(dom[x])
            return c
        v = min(sorted(vs), key=cost); use = [x for x in fac if v in x[0]]; fac = [x for x in fac if v not in x[0]]; u = sorted({x for o, _ in use for x in o} - {v}); tab = {}
        for ch in itertools.product(*(dom[x] for x in u)):
            a = dict(zip(u, ch)); best = None
            for c in dom[v]:
                a[v] = c; s = sum(t[tuple(a[x] for x in o)] for o, t in use); best = s if best is None or s > best else best
            tab[ch] = best
        fac.append((u, tab))
worst, leaves, at = None, 0, 0
def walk(dec):
    global worst, leaves, at
    kind, x = tree[at].split(); x = int(x); at += 1
    if kind == "V":
        assert x in dom and x not in dec
        for c in (PAIRS if mp[x] >= 0 else "ACGU"): walk({**dec, x: c})
        return
    w = letters(dec)
    for i, j in RT[x][2]: assert i in w and j in w and w[i] + w[j] in PAIRS, "new pair open or illegal"
    m = exactMax(x, dec); assert m <= 0, (dec, m); worst = m if worst is None else max(worst, m); leaves += 1
sys.setrecursionlimit(10000); walk({}); assert at == nt
def expand(r):
    p = table(r); q = list(tp)
    for s in S: q[s] = -1
    for i, s in enumerate(S):
        if p[i] >= 0: q[s] = S[p[i]]
    return "".join("." if x < 0 else "(" if x > i else ")" for i, x in enumerate(q))
RF = [expand(r) for r in rivals]
for r in RF: assert r != T; rr, root0 = terms(table(r), None), root
rng = random.Random(4); tests = agree = 0
for _ in range(4000):
    w = [None] * N
    for i in range(N):
        if tp[i] < 0: w[i] = rng.choice("ACGU")
        elif tp[i] > i: w[i], w[tp[i]] = rng.choice(PAIRS)
    s = "".join(w); fc = RNA.fold_compound(s, RNA.md(), RNA.OPTION_EVAL_ONLY); e = round(fc.eval_structure(T) * 100); mw = [w[x] for x in S]; low = None
    for (p, tt, fresh), f in zip(RT, RF):
        if any(mw[i] + mw[j] not in PAIRS for i, j in fresh): continue
        d = round(fc.eval_structure(f) * 100) - e; tests += 1; agree += d == sum(sg * value(t, mw, n) for sg, t in tt); low = d if low is None else min(low, d)
    assert low is None or len(rivals) > 50 or low <= 0
print(f"{sys.argv[1]}: ViennaRNA {RNA.__version__}; length {N}; motif {'R' if root else ''}{mot} at sites {S[0]}..{S[-1]}")
print(f"tree nodes {nt}, leaves {leaves}, rivals {len(rivals)}; largest exact value of E(rival) - E(target) over all leaves and words: {worst} dcal/mol")
print(f"term sums equal to ViennaRNA's full-length differences: {agree} of {tests}")
print("VERIFIED" + (": some rival is strictly better for every word (target is never an MFE structure)" if worst < 0 else ": target is never the unique MFE structure") if agree == tests and tests else "FAIL")
