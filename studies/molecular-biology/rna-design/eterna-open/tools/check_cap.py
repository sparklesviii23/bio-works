"""Words on which the 30-site cap matters: the engine with cap 30 must agree with RNAfold, the engine without cap must not.
Author: Pomirleanu Vlad-Andrei"""
import random, subprocess
import RNA
random.seed(5)
words = []
for a, b in [(14, 14), (15, 15), (15, 16), (16, 16), (20, 20), (10, 22), (31, 0), (30, 0), (29, 1), (30, 1)]:
    g = "".join(random.choice("GC") for _ in range(9)); h = "GCGGCCGC"
    rc = lambda s: s[::-1].translate(str.maketrans("ACGU", "UGCA"))
    words.append((f"loop{a}x{b}", g + "A" * a + h + "GAAA" + rc(h) + "A" * b + rc(g)))
inp = "".join(f"{n} {w}\n" for n, w in words)
run = lambda *o: [l.split("\t") for l in subprocess.run(["./fold_batch", *o], input=inp, capture_output=True, text=True, check=True).stdout.splitlines()]
c, u = run(), run("-cap", "0"); bad = 0
for (n, w), x, y in zip(words, c, u):
    s, e = RNA.fold_compound(w).mfe(); e = round(e * 100); bad += e != int(x[1])
    print(f"{n:10s} RNAfold {e:6d}  cap30 {x[1]:>6}  nocap {y[1]:>6}  {'ok' if e == int(x[1]) else 'MISMATCH'}{'  cap matters' if x[1] != y[1] else ''}")
print("mismatches:", bad)
