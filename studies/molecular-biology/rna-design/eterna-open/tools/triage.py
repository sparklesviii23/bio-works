"""Triage of all sample solutions of data/eterna100_puzzles.tsv: engine (cap 30) and ViennaRNA 2.8.0, Turner 2004, -d2, 37 C.
Author: Pomirleanu Vlad-Andrei"""
import csv, subprocess
import RNA
rows = list(csv.DictReader(open("../data/eterna100_puzzles.tsv"), delimiter="\t"))
jobs, info = [], []
for r in rows:
    for v in ("V1", "V2"):
        t = r[f"Secondary Structure {v}"]
        for p in ("Vienna1", "Vienna2"):
            s = (r[f"Sample Solution ({v}/{p})"] or "").strip()
            key = (int(r["Puzzle #"]), r["Puzzle Name"], v, p, len(t))
            if set(s) <= set("ACGU") and len(s) == len(t): jobs.append(f"x {s} {t}"); info.append((key, s, t))
            else: info.append((key, None, s))
out = iter(subprocess.run(["./fold_batch"], input="\n".join(jobs) + "\n", capture_output=True, text=True, check=True).stdout.splitlines())
bad = 0; best = {}
with open("../results/triage.tsv", "w") as f:
    f.write("puzzle\tname\tversion\tcolumn\tlength\tengine_mfe\tengine_gap\ttarget_energy\tengine_status\trnafold_mfe\trnafold_status\n")
    for key, s, t in info:
        if s is None: f.write("\t".join(map(str, key)) + f"\t-\t-\t-\t{t}\t-\t{t}\n"); continue
        _, mfe, gap, et, st, ss = next(out).split("\t")
        fc = RNA.fold_compound(s); rs, re = fc.mfe(); re = round(re * 100)
        if st == "incompatible": rst = "incompatible"
        else:
            ev = round(fc.eval_structure(t) * 100)
            opt = [x.structure for x in fc.subopt(0)] if ev == re else []
            rst = "no" if ev != re else "unique" if opt == [t] else "tie"
            if ev != int(et): bad += 1; print("energy mismatch", key, ev, et)
        if re != int(mfe) or rst != st: bad += 1; print("MISMATCH", key, mfe, re, st, rst)
        f.write("\t".join(map(str, key)) + f"\t{mfe}\t{gap}\t{et}\t{st}\t{re}\t{rst}\n")
        best.setdefault((key[0], key[1], key[2], key[4]), {})[key[3]] = rst
print("engine/RNAfold mismatches:", bad)
for v in ("V1", "V2"):
    solved = [k for k in best if k[2] == v and "unique" in best[k].values()]
    tie = [k[0] for k in best if k[2] == v and "unique" not in best[k].values() and "tie" in best[k].values()]
    rest = sorted(set(range(1, 101)) - {k[0] for k in solved} - set(tie))
    print(v, "unique MFE by some sample:", len(solved), " only tie:", tie, " neither:", rest)
