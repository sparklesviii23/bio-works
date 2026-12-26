#!/usr/bin/env python3
"""Independent check of the output of joint_motif_refuter (no shared code; energies from the ViennaRNA library).   Author: Pomirleanu Vlad-Andrei

   check_certificates.py OUTDIR TARGETS [-j N]          TARGETS: the input file (lines "ID STRUCTURE")

For every certificate:  the tree covers all words of the motif; at every leaf the new pairs of the rival are decided and legal, and the exact maximum of
E(rival) - E(motif) over all words that reach the leaf (variable elimination) is <= 0; hairpins of rivals have at least 3 sites, interior loops at most 30.
For every refuted target:  each listed motif occurs in the target; the first one is expanded to full-length rivals (interior loops <= 30 again, hairpins >= 3), and
on random words the energy differences of the full-length structures (ViennaRNA) equal the sums of the local terms of the certificate.
Negative controls:  forged one-leaf certificates for designable motifs and truncated certificates must all be rejected.
Writes OUTDIR/check.tsv (motif, leaves, rivals, largest exact value) and prints a summary; exit code 0 only if everything is as it should be."""
import collections, csv, itertools, os, random, sys
from functools import lru_cache
from multiprocessing import Pool
import RNA
PAIRS = ["AU", "UA", "CG", "GC", "GU", "UG"]; ENC = dict(A=1, C=2, G=3, U=4); TYPE = dict(CG=1, GC=2, GU=3, UG=4, AU=5, UA=6); par = RNA.param()
assert par.MLbase == 0
@lru_cache(None)
def ext(t, a, b): return RNA.E_ExtLoop(TYPE[t], ENC[a] if a else -1, ENC[b] if b else -1, par)
@lru_cache(None)
def mls(t, a, b): return RNA.E_MLstem(TYPE[t], ENC[a] if a else -1, ENC[b] if b else -1, par)
@lru_cache(200000)
def hairpin(s): return RNA.fold_compound(s, RNA.md(), RNA.OPTION_EVAL_ONLY).eval_hp_loop(1, len(s))
@lru_cache(None)
def interior(l, r, pi, pj, pk, pl, a, b):
    left = [a[0]] + ["A"] * (l - 2) + [a[1]] if l > 1 else [a[0]] * l; right = [b[0]] + ["A"] * (r - 2) + [b[1]] if r > 1 else [b[0]] * r
    s = pi + "".join(left) + pk + "AAAA" + pl + "".join(right) + pj; return RNA.fold_compound(s, RNA.md(), RNA.OPTION_EVAL_ONLY).eval_int_loop(1, len(s), l + 2, l + 7)
class Bad(Exception): pass
def need(c, msg):
    if not c: raise Bad(msg)
def table(s):
    st, p = [], [-1] * len(s)
    for i, c in enumerate(s):
        if c in "([": st.append(i)
        elif c in ")]": need(st, "unbalanced"); j = st.pop(); p[i], p[j] = j, i
    need(not st, "unbalanced"); return p
def terms(p, root, leaves=()):
    r, i, m = [], 0, len(p)
    while root and i < m:
        if p[i] > i: r.append(("e", i, p[i])); i = p[i] + 1
        else: i += 1
    for i in range(m):
        if p[i] > i and i not in leaves:
            j, k, br, u = p[i], i + 1, [], 0
            while k < j:
                if p[k] > k: br.append(k); k = p[k] + 1
                else: u += 1; k += 1
            if not br: need(u >= 3, "short hairpin"); r.append(("h", i, j))
            elif len(br) == 1: need(u <= 30, "interior loop above 30"); r.append(("i", i, j, br[0], p[br[0]]))
            else: r.append(("c", i, j)); r += [("b", k, p[k]) for k in br]
    return r
def reads(t, m):
    k, i, j = t[:3]; s = {i, j}; add = lambda *x: s.update(y for y in x if 0 <= y < m)
    if k in "eb": add(i - 1, j + 1)
    elif k == "c": add(i + 1, j - 1)
    elif k == "h": add(*range(i, j + 1)) if j - i - 1 in (3, 4, 6) else add(i + 1, j - 1)
    else:
        add(t[3], t[4])
        if t[3] - i > 1 and j - t[4] > 1: add(i + 1, j - 1, t[3] - 1, t[4] + 1)
    return s
def value(t, w, m):
    k, i, j = t[:3]; g = lambda x: w[x] if 0 <= x < m else None
    if k == "e": return ext(w[i] + w[j], g(i - 1), g(j + 1))
    if k == "b": return mls(w[i] + w[j], g(i - 1), g(j + 1))
    if k == "c": return par.MLclosing + mls(w[j] + w[i], g(j - 1), g(i + 1))
    if k == "h":
        if j - i - 1 in (3, 4, 6): return hairpin("".join(w[x] for x in range(i, j + 1)))
        return hairpin(w[i] + w[i + 1] + "A" * (j - i - 3) + w[j - 1] + w[j])
    a, b = t[3] - i - 1, j - t[4] - 1; both = a and b
    return interior(a, b, w[i], w[j], w[t[3]], w[t[4]], (w[i + 1], w[t[3] - 1]) if both else ("A", "A"), (w[t[4] + 1], w[j - 1]) if both else ("A", "A"))
class Cert:
    def __init__(s, text):
        L = text.split("\n"); need(L[0].startswith("MOTIF ") and L[1].startswith("TREE "), "format"); m = L[0].split()[1]; nt = int(L[1].split()[1]); s.tree = L[2:2 + nt]; need(L[2 + nt].startswith("RIVALS "), "format"); s.rivals = [x for x in L[3 + nt:] if x]; need(len(s.rivals) == int(L[2 + nt].split()[1]), "format")
        s.root = m[0] == "R"; s.mot = m.lstrip("R"); s.n = len(s.mot); s.mp = table(s.mot); s.lf = [i for i, c in enumerate(s.mot) if c == "["]; lv = {i for i, c in enumerate(s.mot) if c in "[]"}; need(all(s.mot[i + 1] == "]" for i in s.lf), "leaf pairs"); need(s.root or s.mp[0] == s.n - 1, "outer pair")
        T = terms(s.mp, s.root, lv); s.rep = [i if s.mp[i] < 0 else min(i, s.mp[i]) for i in range(s.n)]; s.dom = {v: (list("ACGU") if s.mp[v] < 0 else PAIRS) for v in set(s.rep)}; s.R = []
        for r in s.rivals:
            p = table(r); need(len(r) == s.n and p != s.mp and all((r[i] in "[]") == (i in lv) for i in range(s.n)) and all(p[i] == i + 1 for i in s.lf) and (s.root or p[0] == s.n - 1), "rival does not share the boundary"); b = list(T); g = []
            for t in terms(p, s.root, lv): (b.remove(t) if t in b else g.append(t))
            s.R.append(([(1, t) for t in g] + [(-1, t) for t in b], [(i, j) for i, j in enumerate(p) if j > i and s.mp[i] != j]))
    def letters(s, a):
        w = {}
        for v, c in a.items():
            w[v] = c[0]
            if len(c) == 2: w[s.mp[v]] = c[1]
        return w
    def exact(s, k, dec):
        fac = []
        for sg, t in s.R[k][0]:
            vs = sorted({s.rep[x] for x in reads(t, s.n)}); op = [v for v in vs if v not in dec]; tab = {}
            for ch in itertools.product(*(s.dom[v] for v in op)): a = {v: dec[v] for v in vs if v in dec}; a.update(zip(op, ch)); tab[ch] = sg * value(t, s.letters(a), s.n)
            fac.append((op, tab))
        const = 0
        while True:
            const += sum(t[()] for o, t in fac if not o); fac = [x for x in fac if x[0]]
            if not fac: return const
            def cost(v):
                c = 1
                for x in {x for o, _ in fac if v in o for x in o}: c *= len(s.dom[x])
                return c
            v = min(sorted({v for o, _ in fac for v in o}), key=cost); need(cost(v) < 5e6, "elimination too large"); use = [x for x in fac if v in x[0]]; fac = [x for x in fac if v not in x[0]]; u = sorted({x for o, _ in use for x in o} - {v}); tab = {}
            for ch in itertools.product(*(s.dom[x] for x in u)):
                a = dict(zip(u, ch)); best = -10**9
                for c in s.dom[v]: a[v] = c; best = max(best, sum(t[tuple(a[x] for x in o)] for o, t in use))
                tab[ch] = best
            fac.append((u, tab))
    def check(s):
        """largest exact value over all leaves; raises Bad"""
        st = [{}]; at = 0; worst = -10**9; leaves = 0
        while st:
            dec = st.pop(); need(at < len(s.tree), "tree incomplete"); kind, x = s.tree[at].split(); x = int(x); at += 1
            if kind == "V":
                need(x in s.dom and x not in dec, "bad split")
                for c in reversed(s.dom[x]): st.append({**dec, x: c})
                continue
            need(kind == "L" and x < len(s.R), "bad leaf"); w = s.letters(dec); need(all(i in w and j in w and w[i] + w[j] in PAIRS for i, j in s.R[x][1]), "new pair open or illegal"); m = s.exact(x, dec); need(m <= 0, "leaf not closed"); worst = max(worst, m); leaves += 1
        need(at == len(s.tree), "tree too long"); return worst, leaves
    def embeddings(s, T, tp):
        N = len(T)
        for start in ([0] if s.root else [i for i in range(N) if tp[i] > i]):
            pos, S = start, []
            for c in s.mot:
                if pos >= N: break
                if c == "[":
                    if tp[pos] <= pos: break
                    S.append(pos); pos = tp[pos]
                elif c == "]" or T[pos] == c: S.append(pos); pos += 1
                else: break
            if len(S) == s.n and (not s.root or pos == N): yield S
def job_cert(a):
    f, text = a
    try: c = Cert(text); w, l = c.check(); return f, "ok", w, l, len(c.rivals)
    except Bad as e: return f, str(e), 0, 0, 0
def job_target(a):
    ID, T, certs, seed = a; rng = random.Random(seed); tp = table(T); N = len(T); n_eq = 0
    try:
        for q, (f, text) in enumerate(certs):
            c = Cert(text); S = next(c.embeddings(T, tp), None); need(S is not None, f"motif {f} does not occur")
            if q: continue
            F = []
            for r in c.rivals:
                p = table(r); x = list(tp)
                for s in S: x[s] = -1
                for i, s in enumerate(S):
                    if p[i] >= 0: x[s] = S[p[i]]
                need(x != tp, "rival equals target"); terms(x, True); F.append("".join("." if y < 0 else "(" if y > i else ")" for i, y in enumerate(x)))
            for _ in range(3):
                w = [None] * N
                for i in range(N):
                    if tp[i] < 0: w[i] = rng.choice("ACGU")
                    elif tp[i] > i: w[i], w[tp[i]] = rng.choice(PAIRS)
                fc = RNA.fold_compound("".join(w), RNA.md(), RNA.OPTION_EVAL_ONLY); e = round(fc.eval_structure(T) * 100); mw = [w[s] for s in S]
                for (tt, fresh), f2 in zip(c.R, F):
                    if any(mw[i] + mw[j] not in PAIRS for i, j in fresh): continue
                    need(round(fc.eval_structure(f2) * 100) - e == sum(sg * value(t, mw, c.n) for sg, t in tt), "full-length energies differ from local terms"); n_eq += 1
        return ID, "ok", n_eq
    except Bad as e: return ID, str(e), n_eq
def main():
    out, targets = sys.argv[1:3]; nj = int(sys.argv[sys.argv.index("-j") + 1]) if "-j" in sys.argv else 10; T = dict(l.split() for l in open(targets) if l.strip()); M = list(csv.DictReader(open(f"{out}/motifs.tsv"), delimiter="\t")); S = list(csv.DictReader(open(f"{out}/structures.tsv"), delimiter="\t"))
    ref = [m["id"] for m in M if m["status"] == "refuted"]; text = {i: open(f"{out}/certs/{i}.tree").read() for i in ref}; by = {m["id"]: m for m in M}; rng = random.Random(5); fail = 0
    with Pool(nj) as p:
        res = p.map(job_cert, list(text.items()), chunksize=4); bad = [r for r in res if r[1] != "ok"]; fail += len(bad)
        with open(f"{out}/check.tsv", "w") as f: f.write("motif\tresult\tlargest_value\tleaves\trivals\n"); [f.write("\t".join(map(str, r)) + "\n") for r in res]
        need(all(int(by[r[0]]["leaves"]) == r[3] and int(by[r[0]]["rivals"]) == r[4] for r in res if r[1] == "ok"), "counts differ")
        print(f"certificates: {len(res)} checked, {len(res) - len(bad)} valid, {sum(r[2] < 0 for r in res if r[1] == 'ok')} of them strict (never an MFE structure, not even tied)")
        for b in bad[:5]: print("  INVALID", b[:2])
        jobs = [(s["id"], T[s["id"]], [(m, text[m]) for m in s["motifs"].split(",")], k) for k, s in enumerate(S) if int(s["stage"]) > 0]; need(all(s["motifs"] for s in S if int(s["stage"]) > 0), "refuted target without motif"); rt = p.map(job_target, jobs, chunksize=2); bt = [r for r in rt if r[1] != "ok"]; fail += len(bt)
        print(f"refuted targets: {len(rt)} checked, {len(rt) - len(bt)} valid; {sum(r[2] for r in rt)} energy differences of full-length structures equal the local terms")
        for b in bt[:5]: print("  INVALID", b)
        # forged certificates: a designable motif has none, so each must be rejected
        forged = []
        for m in M:
            if m["status"] == "designable" and int(m["loops"]) >= 2:
                q = m["motif"].lstrip("R"); r = "".join(c if c in "[]" or (m["motif"][0] != "R" and i in (0, len(q) - 1)) else "." for i, c in enumerate(q))
                if r != q and (m["motif"][0] == "R" or "[" in r or len(r) >= 5): forged.append(("forged", f"MOTIF {m['motif']}\nTREE 1\nL 0\nRIVALS 1\n{r}\n"))
        forged = rng.sample(forged, min(500, len(forged))); cut = [("cut", "\n".join(t.split("\n")[:1] + [f"TREE {int(t.split(chr(10))[1].split()[1]) - 1}"] + t.split("\n")[2:1 + int(t.split(chr(10))[1].split()[1])] + t.split("\n")[2 + int(t.split(chr(10))[1].split()[1]):])) for t in text.values() if int(t.split("\n")[1].split()[1]) > 1]
        rf, rc = p.map(job_cert, forged, chunksize=8), p.map(job_cert, cut, chunksize=8); fail += sum(r[1] == "ok" for r in rf + rc)
        print(f"negative controls: {sum(r[1] != 'ok' for r in rf)} of {len(rf)} forged certificates for designable motifs rejected ({dict(collections.Counter(r[1] for r in rf))}); {sum(r[1] != 'ok' for r in rc)} of {len(rc)} truncated certificates rejected")
    print("ALL VALID" if not fail else f"{fail} PROBLEMS"); sys.exit(fail != 0)
if __name__ == "__main__": main()
