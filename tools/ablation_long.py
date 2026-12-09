"""#100 V2 with a budget of 360 s for each run, in two calls of at most 180 s so that the shared lock is released in between.   ablation_long.py        Author: Pomirleanu Vlad-Andrei
Baselines: two independent runs of 180 s (seeds s and s + 5), the better one counts.  Forced-arm seeding: motif phase (at most 180 s), then annealing with the
fixed arm (at most 180 s).  Seeds 1 to 5; the development of the corrected seeding used seeds 101 and 102.  Adds rows to results/ablation.tsv."""
import os, re, statistics, subprocess
import RNA
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); P = f"{R}/methods/outside_in_beam/outside_in_beam"; t = open(f"{R}/data/p100_V2.ss").read().strip(); rows = []
def call(*a): return subprocess.run(["lockf", "-k", "/tmp/bio-works-heavy.lock", P, a[0], t, "-t", "180", "-g", "10", *map(str, a[1:])], capture_output=True, text=True).stdout
def result(x): m = re.search(r"RESULT \S+ seed \d+ margin (-?\d+) seconds (\d+) best_at \d+ evaluations (\d+)\n(\S*)", x); return int(m.group(1)), int(m.group(2)), int(m.group(3)), m.group(4)
def confirmed(w):
    if len(w) != len(t): return False
    fc = RNA.fold_compound(w); s, e = fc.mfe(); return s == t and [x.structure for x in fc.subopt(0)] == [t]
out = open(f"{R}/results/ablation.tsv", "a")
for name, lib in (("annealing, 360 s", []), ("library annealing, 360 s", ["-lib", 1]), ("forced-arm seeding, 360 s", None)):
    for s in range(1, 6):
        if lib is not None:
            q = []
            for r in (s, s + 5):
                q.append(result(call("anneal", "-r", r, *lib)))
                if q[-1][0] > 0: break
            m, w = max((x[0], x[3]) for x in q); sec, ev = sum(x[1] for x in q), sum(x[2] for x in q)
        else:
            x = call("seed", "-r", s, "-only", 1); a = result(x); f = re.search(r"^FIX (\S+)", x, re.M)
            if f: b = result(call("anneal", "-r", s, "-fix", f.group(1))); m, w, sec, ev = b[0], b[3], a[1] + b[1], a[2] + b[2]
            else: m, sec, ev, w = a
        rows.append(("100", "V2", name, s, m, sec, ev, confirmed(w), w)); out.write("\t".join(map(str, rows[-1])) + "\n"); out.flush(); print(*rows[-1][:8], flush=True)
for name in dict.fromkeys(r[2] for r in rows):
    q = [r for r in rows if r[2] == name]; ok = [r for r in q if r[7]]; print(f"{name:28s} {len(ok)}/{len(q)}  best {max(r[4] for r in q)} (median {statistics.median(r[4] for r in q):g})  seconds {statistics.median(r[5] for r in ok) if ok else '-'}")
