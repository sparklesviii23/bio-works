#!/usr/bin/env python3
"""Benchmark of the complex-pseudoknot class (formal/ComplexKnots) on two public target sets: OpenKnot57 and
PseudoBase++-339 (data/benchmark/raw, provenance in data/PROVENANCE.md).

For every target:
  * class: whether the structure belongs to the class of ComplexKnots.Structures (noncrossing structures with H-type and
    kissing-hairpin pseudoknots, also nested inside helices and around inner hairpins).  Membership is tested with
    knot_explorer eval on a word that makes every pair of the target legal (G-C pairs, A elsewhere): the evaluator returns
    its infinity exactly when the structure cannot be read as an element of the class;
  * kind: noncrossing, H (every stem crosses at most one other stem) or K (a stem crosses two others);
  * native: for targets of the class with at most NMAX sites and a native sequence whose pairs are all Watson-Crick or
    G-U, the native sequence is folded in the class (Full Turner 2004 -d2 with the pseudoknot energies of Dirks and
    Pierce): is the target the unique minimum, and what is its Boltzmann probability.
Output: data/benchmark/knot_benchmark.tsv and a summary on stdout.
Author: Pomirleanu Vlad-Andrei"""
import csv, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(HERE, "..", "data", "benchmark", "raw")
EXE = os.path.join(HERE, "knot_explorer")
NMAX = int(os.environ.get("NMAX", "60"))
OPEN, CLOSE = "([{<", ")]}>"
LEGAL = {("A", "U"), ("U", "A"), ("G", "C"), ("C", "G"), ("G", "U"), ("U", "G")}

def pairs(s):
    st = {c: [] for c in OPEN}; out = []
    for i, c in enumerate(s):
        if c in OPEN: st[c].append(i)
        elif c in CLOSE: out.append((st[OPEN[CLOSE.index(c)]].pop(), i))
    return sorted(out)

def stems(ps):
    """Maximal runs of stacked pairs."""
    res = []; seen = set()
    for (i, j) in ps:
        if (i, j) in seen: continue
        run = [(i, j)]
        while (run[-1][0] + 1, run[-1][1] - 1) in set(ps): run.append((run[-1][0] + 1, run[-1][1] - 1))
        seen.update(run); res.append(run)
    return res

def kind(s):
    st = stems(pairs(s))
    cross = lambda a, b: a[0][0] < b[0][0] < a[0][1] < b[0][1] or b[0][0] < a[0][0] < b[0][1] < a[0][1]
    deg = [sum(cross(a, b) for b in st if b is not a) for a in st]
    if max(deg, default=0) == 0: return "noncrossing"
    return "H" if max(deg) == 1 else "K"

def run(*args):
    r = subprocess.run([EXE, *args], capture_output=True, text=True, check=True,
                       env=dict(os.environ, MODROOT=os.path.join(HERE, "..")))
    return r.stdout

def in_class(s):
    w = ["A"] * len(s)
    for i, j in pairs(s): w[i], w[j] = "G", "C"
    return int(run("eval", "".join(w), s).strip()) < 10 ** 9

def benchmark_row(item):
    label, r = item
    w, s = r["sequence"].upper().replace("T", "U"), r["structure"]
    k = kind(s); c = in_class(s)
    canon = all((w[i], w[j]) in LEGAL for i, j in pairs(s)) and set(w) <= set("ACGU")
    mfe = P = gap = "-"
    if c and canon and len(s) <= NMAX:
        cmd = "fold-fast" if os.environ.get("KNOT_BENCH_FAST") == "1" else "fold"
        out = run(cmd, w, s).split()
        m, cnt, sec = int(out[2]), int(out[4]), int(out[6]); e = int(out[out.index("E") + 1]); P = f"{float(out[-1]):.4f}"
        mfe = "yes" if e == m and cnt == 1 else "no"; gap = str(sec - e if mfe == "yes" else m - e)
    return (label, r["name"], str(len(s)), k, "yes" if c else "no", "yes" if canon else "no", mfe, P, gap)


def main():
    rows = [("set", "name", "length", "kind", "in_class", "native_canonical", "native_mfe_is_target", "native_P", "native_gap")]
    jobs = []
    for fname, label in (("openknot57.csv", "OpenKnot57"), ("pseudobase339.csv", "PseudoBase++-339")):
        with open(os.path.join(RAW, fname), newline="") as stream:
            jobs.extend((label, row) for row in csv.DictReader(stream))
    with ThreadPoolExecutor(max_workers=int(os.environ.get("JOBS", "1"))) as pool:
        for row in pool.map(benchmark_row, jobs):
            rows.append(row)
            print("\t".join(row), flush=True)
    open(os.path.join(HERE, "..", "data", "benchmark", "knot_benchmark.tsv"), "w").write("\n".join("\t".join(x) for x in rows) + "\n")
    for label in ("OpenKnot57", "PseudoBase++-339"):
        R = [x for x in rows[1:] if x[0] == label]
        pk = [x for x in R if x[3] != "noncrossing"]
        cl = [x for x in pk if x[4] == "yes"]
        ev = [x for x in R if x[6] != "-"]
        print(f"{label}: {len(R)} targets, {len(pk)} pseudoknotted ({sum(x[3] == 'H' for x in pk)} H, {sum(x[3] == 'K' for x in pk)} K by stem crossings); "
              f"in the class: {sum(x[4] == 'yes' for x in R)} ({len(cl)} pseudoknotted: {sum(x[3] == 'H' for x in cl)} H, {sum(x[3] == 'K' for x in cl)} K); "
              f"native folds (n <= {NMAX}): {len(ev)}, target = unique MFE {sum(x[6] == 'yes' for x in ev)}")

if __name__ == "__main__":
    main()
