"""Comparison with FastMotif (arXiv 2402.17206), structure by structure, as far as public files allow.      Author: Pomirleanu Vlad-Andrei
Public files (setup.sh): the motif libraries of github.com/shanry/RNA-Undesign at commit e53130be6135.  They are not the complete list behind Table 3 of the paper:
the structures that contain a library motif are fewer than the published ones.  Every connected motif with 2 to 5 loops of every ArchiveII structure is looked up.
Output: ../results/archiveII/fastmotif_comparison.txt and .tsv"""
import collections, csv, functools, os, re
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); A = f"{R}/results/archiveII"; tsv = lambda f: list(csv.DictReader(open(f), delimiter="\t")); FAM = "tRNA 5s srp RNaseP tmRNA grp1 grp2 telomerase 16s 23s".split()
PUB = dict(zip(FAM, (1, 23, 261, 99, 46, 46, 0, 4, 22, 5)))      # Table 3, column "undes."
def partners(s):
    st, p = [], [-1] * len(s)
    for i, c in enumerate(s):
        if c in "([": st.append(i)
        elif c in ")]": j = st.pop(); p[i], p[j] = j, i
    return p
def canon(m):
    """the same motif can be read from every boundary pair; smallest of these strings"""
    if m[0] == "R": return m
    n, p, out = len(m), partners(m), [m]
    for k in range(n - 1):
        if m[k] == "[":
            o = [(k + 1 + t) % n for t in range(n)]; at = {x: t for t, x in enumerate(o)}; s = ""
            for t, x in enumerate(o):
                q = p[x]; leaf = q >= 0 and {x, q} == {0, n - 1} or m[x] in "[]" and x not in (k, k + 1); s += "." if q < 0 else ("[" if at[q] > t else "]") if leaf else ("(" if at[q] > t else ")")
            out.append(s)
    return min(out)
def motifs(s, most):
    """all connected motifs with 2 to `most` loops, as text"""
    p, n = partners(s), len(s)
    def kids(a, b):
        k = []
        while a < b:
            if p[a] > a: k.append((a, p[a])); a = p[a]
            a += 1
        return k
    ch = {-1: kids(0, n), **{i: kids(i + 1, p[i]) for i in range(n) if p[i] > i}}
    @functools.lru_cache(None)
    def below(v, k):
        res, c = [], ch[v]; a, b = (0, n) if v == -1 else (v + 1, p[v])
        def rec(x, left, txt, pos):
            if x == len(c):
                if not left: res.append(txt + "." * (b - pos))
                return
            i, j = c[x]; t = txt + "." * (i - pos); rec(x + 1, left, t + "[]", j + 1)
            for q in range(1, left + 1):
                for w in below(i, q): rec(x + 1, left - q, t + "(" + w + ")", j + 1)
        rec(0, k - 1, "", a); return res
    for v in ch:
        for k in range(2, most + 1):
            for w in below(v, k): yield "R" + w if v == -1 else "(" + w + ")"
lib = set()
for f in ("lib_undesignable.mprob", "lib_undesignable.ex.txt.mprob"):
    for l in open(f"{R}/data/external/{f}"):
        m = l.split(",")[0].replace("(*)", "[]"); lib.add(canon("R" + m[1:-1] if m[0] == "5" else m))
loops = lambda m: m.count("(") + (m[0] == "R"); size = {len(m) for m in lib}; out = []; P = out.append
P(f"public motif library: {len(lib)} motifs up to rotation, loops " + ", ".join(f"{k}: {v}" for k, v in sorted(collections.Counter(map(loops, lib)).items())))
ours = {canon(m["motif"]): int(m["loops"]) for f in FAM for m in tsv(f"{A}/{f}/motifs.tsv") if m["status"] == "refuted"}; st = {}
for m, k in ours.items(): st.setdefault(k, [0, 0]); st[k][m in lib] += 1
P(f"minimal motifs refuted here: {len(ours)} up to rotation; in the library: {sum(m in lib for m in ours)}; by loops (not in the library, in the library): " + ", ".join(f"{k}: {tuple(v)}" for k, v in sorted(st.items())))
N = tsv(f"{A}/new_motifs.tsv"); P(f"motifs of stage 2 (4 or 5 loops): {len(N)}, of these in the library: {sum(canon(r['motif']) in lib for r in N)}")
stage = {t["id"]: int(t["stage"]) for f in FAM for t in tsv(f"{A}/{f}/structures.tsv")}; tab = {f: collections.Counter() for f in FAM}; only = []
for x in tsv(f"{R}/data/archiveII/structures.tsv"):
    f = next(g for g in FAM if re.fullmatch(g + r"\d+", x["id"])); here = stage.get(x["id"], 0) > 0; hit = next((m for m in motifs(x["structure"], 5) if len(m) in size and canon(m) in lib), None) if "(" in x["structure"] else None
    tab[f].update(structures=1, here=here, library=hit is not None, both=here and hit is not None, library_outside_model=hit is not None and x["class"] != "ok", library_only=hit is not None and not here and x["class"] == "ok")
    if hit and not here and x["class"] == "ok": only.append((x["id"], hit))
H = ("structures", "here", "library", "both", "library_outside_model", "library_only"); tot = sum(tab.values(), collections.Counter())
with open(f"{A}/fastmotif_comparison.tsv", "w") as g:
    g.write("family\tpublished_Table3\t" + "\t".join(H) + "\n")
    for f, c, q in [(f, tab[f], PUB[f]) for f in FAM] + [("total", tot, sum(PUB.values()))]: g.write(f"{f}\t{q}\t" + "\t".join(str(int(c[h])) for h in H) + "\n")
P(f"structures: published {sum(PUB.values())}; refuted here {tot['here']}; with a library motif {tot['library']}: {tot['both']} also refuted here, {tot['library_outside_model']} outside the model, {tot['library_only']} inside the model and not refuted here")
for i, m in only:
    q = [z for f in FAM if i.startswith(f) for z in tsv(f"{A}/{f}/motifs.tsv") if canon(z["motif"]) == canon(m)]; P(f"   {i}: library motif with {loops(m)} loops and {len(m) - (m[0] == 'R')} sites; here {q[0]['status'] + ' at the time limit' if q else 'not tested (more than 150 sites)'}")
T = [r for r in tsv(f"{R}/data/eterna100_puzzles.tsv")]; U = {t for l in open(f"{R}/data/archiveII/eterna_umfe_unsolved.csv") for t in re.findall(r"[.()]{12,}", l)}; V1 = {r["Secondary Structure V1"].strip(): int(r["Puzzle #"]) for r in T}
P(f"input file of the FastMotif authors for Eterna100: {len(U)} structures, of these V1 structures: {len(U & set(V1))}; puzzles " + ", ".join(map(str, sorted(V1[t] for t in U & set(V1)))))
open(f"{A}/fastmotif_comparison.txt", "w").write("\n".join(out) + "\n"); print("\n".join(out))
