"""Independent check of a motif certificate with ViennaRNA's own energies, on the full-length target.   Author: Pomirleanu Vlad-Andrei
   check_cert.py TARGETFILE CERT        (no code shared with the C++ tools)
1. The motif is located in the target; every rival motif is expanded to a full-length rival structure with interior loops <= 30.
2. For EVERY assignment of letters to the sites of the motif (other sites: one fixed filling), ViennaRNA evaluates target and rivals:
   some compatible rival must have energy <= target.
3. Locality (energy differences do not depend on the letters outside the motif) is tested on random fillings."""
import itertools, random, sys
from multiprocessing import Pool
import RNA

PAIRS = ["AU", "UA", "CG", "GC", "GU", "UG"]
T = open(sys.argv[1]).read().strip(); n = len(T)
L = open(sys.argv[2]).read().split("\n"); mot = L[0].split()[1]; W = int(L[1].split()[1]); rivals = [l for l in L[3:] if l]
root = mot[0] == "R"; mot = mot.lstrip("R")
def table(s):
    st, p = [], [-1] * len(s)
    for i, c in enumerate(s):
        if c in "([": st.append(i)
        elif c in ")]": j = st.pop(); p[i], p[j] = j, i
    return p
tp = table(T)
def embed(pos):
    sites = []
    for c in mot:
        if pos >= n: return None
        if c == "[":
            if tp[pos] <= pos: return None
            sites.append(pos); pos = tp[pos]
        elif c == "]": sites.append(pos); pos += 1
        else:
            if T[pos] != c: return None
            sites.append(pos); pos += 1
    return sites if not root or pos == n else None
cand = [s for s in ([embed(0)] if root else [embed(i) for i in range(n)]) if s]
assert cand, "motif does not occur in the target"
S = cand[0]; inside = set(S); mp = table(mot)
def expand(r):
    p = table(r); q = list(tp)
    for s in S: q[s] = -1
    for i, s in enumerate(S):
        if p[i] >= 0: q[s] = S[p[i]]
    return "".join("." if x < 0 else "(" if x > i else ")" for i, x in enumerate(q))
RF = [expand(r) for r in rivals]; RP = [[(i, j) for i, j in enumerate(table(r)) if j > i] for r in rivals]
def biggest(s):
    p, b = table(s), 0
    for i in range(n):
        if p[i] > i:
            k, br, u = i + 1, 0, 0
            while k < p[i]:
                if p[k] > k: br += 1; k = p[k] + 1
                else: u += 1; k += 1
            assert br or u >= 3
            if br == 1: b = max(b, u)
    return b
assert all(r != T for r in RF) and all(biggest(r) <= 30 for r in RF)
def filling(rng):
    w = [None] * n
    for i in range(n):
        if tp[i] < 0: w[i] = rng.choice("ACGU")
        elif tp[i] > i: w[i], w[tp[i]] = rng.choice(PAIRS)
    return w
base = filling(random.Random(1)); var = [i for i in range(len(mot)) if mp[i] < 0 or mp[i] > i]
opts = [list("ACGU") if mp[i] < 0 else PAIRS for i in var]
def put(w, ch):
    for i, c in zip(var, ch):
        w[S[i]] = c[0]
        if len(c) == 2: w[S[mp[i]]] = c[1]
def diffs(w):
    s = "".join(w); fc = RNA.fold_compound(s, RNA.md(), RNA.OPTION_EVAL_ONLY); e = round(fc.eval_structure(T) * 100); out = []
    for f, ps in zip(RF, RP):
        out.append(round(fc.eval_structure(f) * 100) - e if all(s[S[i]] + s[S[j]] in PAIRS for i, j in ps) else None)
    return out
def job(head):
    w = list(base); cnt = 0; worst = -10**9
    for tail in itertools.product(*opts[2:]):
        put(w, head + tail); d = [x for x in diffs(w) if x is not None]
        if not d or min(d) > 0: return ("FAIL", "".join(w), d)
        worst = max(worst, min(d)); cnt += 1
    return (cnt, worst)
if __name__ == "__main__":
    with Pool(10) as p: res = p.map(job, list(itertools.product(*opts[:2])), chunksize=1)
    bad = [r for r in res if r[0] == "FAIL"]
    if bad: print("FAIL", bad[0]); sys.exit(1)
    total = sum(r[0] for r in res); rng = random.Random(2); loc = 0
    for _ in range(3000):
        ch = [rng.choice(o) for o in opts]; a, b = list(base), filling(rng); put(a, ch); put(b, ch); loc += diffs(a) != diffs(b)
    print(f"{sys.argv[1]}: RNA {RNA.__version__}, length {n}, motif {mot} at sites {S}, {len(rivals)} rival(s)")
    print(f"words of the motif checked: {total} (certificate says {W}); largest value of min E(rival)-E(target): {max(r[1] for r in res)} dcal/mol; locality failures in 3000 random fillings: {loc}")
    print("VERIFIED" if total == W and loc == 0 else "FAIL")
