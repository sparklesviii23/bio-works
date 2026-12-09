"""Ablation of the design method on #68 (V1) and #100 (V2).   ablation.py SEEDS SECONDS [restart | seed2]        Author: Pomirleanu Vlad-Andrei
Methods: simulated annealing on all letters; annealing with arm libraries; contracted-core outside-in beam search (#68) or forced-arm seeding (#100 V2).
Each run: 10 threads, one seed, the same time limit, stop at the first word with margin >= 10 dcal/mol.  A run counts as a success only if ViennaRNA confirms
the word as unique MFE.  Output: results/ablation.tsv and a summary.  The lock is taken for each run; waiting time is not counted.
The argument restart adds the rows of the beam search with restarts to the existing table (the first table was made with the version without restarts, option -restart 0).
The argument seed2 adds the rows of the corrected forced-arm seeding.  The first version tested the critical motif on one thread only and then fixed an easy arm."""
import os, re, statistics, subprocess, sys
import RNA
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); seeds, secs = int(sys.argv[1]), sys.argv[2]; P = f"{R}/methods/outside_in_beam/outside_in_beam"; rows = []
JOBS = [("68", "V1", [("annealing", ["anneal"]), ("library annealing", ["anneal", "-lib", "1"]), ("outside-in beam", ["beam", "-restart", "0"])]), ("100", "V2", [("annealing", ["anneal"]), ("library annealing", ["anneal", "-lib", "1"]), ("forced-arm seeding", ["seed"])])]
add = len(sys.argv) > 3
if add: JOBS = {"restart": [("68", "V1", [("outside-in beam with restarts", ["beam", "-restart", "1"])])], "seed2": [("100", "V2", [("forced-arm seeding (corrected)", ["seed"])])]}[sys.argv[3]]
def confirmed(w, t):
    if len(w) != len(t): return False
    fc = RNA.fold_compound(w); s, e = fc.mfe(); return s == t and [x.structure for x in fc.subopt(0)] == [t]
out = open(f"{R}/results/ablation.tsv", "a" if add else "w"); add or out.write("puzzle\tversion\tmethod\tseed\tbest_margin\tseconds\tevaluations\tconfirmed\tword\n")
for k, v, ms in JOBS:
    t = open(f"{R}/data/p{k}_{v}.ss").read().strip()
    for name, a in ms:
        for s in range(1, seeds + 1):
            x = subprocess.run(["lockf", "-k", "/tmp/bio-works-heavy.lock", P, a[0], t, "-t", secs, "-r", str(s), "-g", "10", *a[1:]], capture_output=True, text=True).stdout; m = re.search(r"RESULT \S+ seed \d+ margin (-?\d+) seconds (\d+) best_at \d+ evaluations (\d+)\n(\S*)", x); w = m.group(4); c = confirmed(w, t); rows.append((k, v, name, s, int(m.group(1)), int(m.group(2)), int(m.group(3)), c, w)); out.write("\t".join(map(str, rows[-1])) + "\n"); out.flush()
            print(*rows[-1][:8], flush=True)
print(f"\n{'puzzle':8s} {'method':20s} success  best margin (median over seeds)  seconds (median, successes)")
for k, v, ms in JOBS:
    for name, _ in ms:
        q = [r for r in rows if r[0] == k and r[2] == name]; ok = [r for r in q if r[7]]; print(f"{k + '-' + v:8s} {name:20s} {len(ok)}/{len(q)}     {max(r[4] for r in q):5d} ({statistics.median(r[4] for r in q):.0f})                      {statistics.median(r[5] for r in ok) if ok else '-'}")
