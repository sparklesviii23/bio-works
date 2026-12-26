"""Engine against ViennaRNA (Python module RNA 2.8.0) on random words: MFE energy, structure, uniqueness (gap).
Author: Pomirleanu Vlad-Andrei.   Usage: ../.venv/bin/python check_rnafold.py COUNT LENGTH SEED"""
import random, subprocess, sys
import RNA

count, n, seed = map(int, sys.argv[1:4])
random.seed(seed)
words = ["".join(random.choice("ACGU") for _ in range(n)) for _ in range(count)]
inp = "".join(f"r{k} {w}\n" for k, w in enumerate(words))
out = subprocess.run(["./fold_batch"], input=inp, capture_output=True, text=True, check=True).stdout.splitlines()
print("RNA", RNA.__version__, "words", count, "length", n, "seed", seed)
bad = 0
for k, (w, line) in enumerate(zip(words, out)):
    _, mfe, gap, _, _, ss = line.split("\t")
    fc = RNA.fold_compound(w)
    rs, re = fc.mfe()
    sub = fc.subopt(300)                           # all structures within 3 kcal/mol
    es = sorted(round(s.energy * 100) for s in sub)
    rgap = es[1] - es[0] if len(es) > 1 else 10**6
    ok = round(re * 100) == int(mfe) and (int(gap) == rgap or int(gap) >= 300 and rgap >= 300) and (ss == rs or int(gap) == 0)
    bad += not ok
    print(f"{k:2d} engine {mfe:>6} gap {gap:>4} | RNAfold {round(re*100):6d} gap {rgap:4d} | structure {'same' if ss == rs else 'DIFFERENT'} | {'ok' if ok else 'MISMATCH'}")
print("mismatches:", bad)
