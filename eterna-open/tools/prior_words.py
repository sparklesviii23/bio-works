"""Did an earlier public word already have the target as unique MFE?      Author: Pomirleanu Vlad-Andrei
Sources (setup.sh, EXTERNAL.tsv): the sample solutions of three releases of the table of github.com/eternagame/eterna100-benchmarking (February 2025, September 2026, November 2026)
and all sequences of its benchmark results (results.tsv: DesiRNA, EternaBrain, LEARNA, NEMO, RNAinverse and SentRNA).
Targets: every target for which the current table has no sample with a unique MFE.  Engine: ViennaRNA library, defaults.   Output: ../results/prior_words.tsv"""
import csv, os, sys, RNA
csv.field_size_limit(10**9); R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); tsv = lambda f: list(csv.DictReader(open(f"{R}/{f}", newline=""), delimiter="\t")); X = f"data/external"
cls = [r for r in tsv("results/classification.tsv") if r["status"] == "impossible" and r["version"] == "V2" or r["evidence"] == "our design"]; table = tsv("data/eterna100_puzzles.tsv"); T = {(int(r["puzzle"]), r["version"]): table[int(r["puzzle"]) - 1][f"Secondary Structure {r['version']}"].strip() for r in cls}; W = {}
def add(src, s, t):
    s = (s or "").strip().upper().replace("T", "U")
    if s and not set(s) - set("ACGU"): W.setdefault((t, s), src)
for name, f in (("sample, 2025-02", f"{X}/eterna100_puzzles_2025-02.tsv"), ("sample, 2026-09", f"{X}/eterna100_puzzles_2026-09.tsv"), ("sample, 2026-11", "data/eterna100_puzzles.tsv")):
    for r in tsv(f):
        for k in r:
            if k.startswith("Sample Solution"):
                for t in {v for (n, _), v in T.items() if n == int(r["Puzzle #"])}: add(name, r[k], t)
for r in tsv(f"{X}/eterna100_results.tsv"): add(f"results.tsv, {r['Algorithm']}", r["Sequence"], r["Target Structure"].strip())
def optima(s, t):
    if len(s) != len(t): return 0
    c = RNA.fold_compound(s)
    try: e = c.eval_structure(t)
    except Exception: return 0
    return 0 if e > c.mfe()[1] + 1e-4 else len(c.subopt(0, 1))
out = []
for k, t in sorted(T.items(), key=lambda x: (x[0][1], x[0][0])):
    q = [(optima(s, t), src, s) for (u, s), src in W.items() if u == t]; hit = [x for x in q if x[0]]; uni = sorted({x[1] for x in hit if x[0] == 1})
    out.append((k[0], k[1], len(t), len(q), len(hit), min((x[0] for x in hit), default=""), sum(x[0] == 1 for x in hit), "; ".join(uni)))
with open(f"{R}/results/prior_words.tsv", "w") as f: f.write("puzzle\tversion\tlength\tdistinct_words\ttarget_is_an_optimum\tfewest_optima\twords_with_unique_mfe\tsources_of_unique_words\n"); [f.write("\t".join(map(str, r)) + "\n") for r in out]
for r in out: print(f"#{r[0]}-{r[1]}: {r[3]} earlier words, target optimal for {r[4]}, unique for {r[6]}" + (f"  ({r[7]})" if r[7] else ""))
print("no earlier word with a unique MFE:", ", ".join(f"#{r[0]}-{r[1]}" for r in out if not r[6]))
