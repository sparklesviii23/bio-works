"""#100 V1: neutral walk among full-length words for which the target is a (tied) MFE structure.  Records the sets of co-optimal structures and
whether the structure printed by RNAfold (ViennaRNA library) is the target.   p100_tie_walk.py START SECONDS SEED        Author: Pomirleanu Vlad-Andrei"""
import collections, random, sys, time
from multiprocessing import Pool
import RNA
T = open("../data/p100_V1.ss").read().strip(); n = len(T); st, tp = [], [-1] * n
for i, c in enumerate(T):
    if c == "(": st.append(i)
    elif c == ")": j = st.pop(); tp[i], tp[j] = j, i
PAIRS = ["AU", "UA", "CG", "GC", "GU", "UG"]
def job(a):
    start, secs, seed = a; g = random.Random(seed); w = start; t0 = time.time(); seen = collections.Counter(); hits = []; best = None; tested = 0
    while time.time() - t0 < secs:
        x = list(w)
        for _ in range(g.choice((1, 1, 2, 3))):
            i = g.randrange(n)
            if tp[i] < 0: x[i] = g.choice("AAACGU")
            else: x[min(i, tp[i])], x[max(i, tp[i])] = g.choice(PAIRS)
        x = "".join(x)
        if x == w: continue
        fc = RNA.fold_compound(x); s, e = fc.mfe(); tested += 1
        if round(fc.eval_structure(T) * 100) != round(e * 100): continue
        opt = sorted(o.structure for o in fc.subopt(0)); w = x; seen[len(opt)] += 1
        if s == T: hits.append((len(opt), x))
        if best is None or len(opt) < best[0]: best = (len(opt), x, opt)
    return tested, seen, hits[:50], len(hits), best
if __name__ == "__main__":
    start = open(sys.argv[1]).read().split()[0]
    with Pool(10) as p: R = p.map(job, [(start, float(sys.argv[2]), int(sys.argv[3]) * 100 + k) for k in range(10)])
    seen = sum((r[1] for r in R), collections.Counter()); print("words folded", sum(r[0] for r in R), "tied words", sum(seen.values()), "by number of optima", dict(sorted(seen.items())[:8]))
    print("RNAfold prints the target for", sum(r[3] for r in R), "words"); H = sorted(h for r in R for h in r[2])
    if H: print(H[0][0], "optima:", H[0][1]); open("../results/p100_V1_printed.txt", "w").write("\n".join(f"{a} {b}" for a, b in H) + "\n")
    b = min((r[4] for r in R if r[4]), key=lambda x: x[0]); print("fewest optima:", b[0], b[1])
    for o in b[2]: print("  ", "target" if o == T else o[290:372])
