#!/usr/bin/env python3
"""Audit: the designs of phase 1 evaluated in the Full Turner 2004 model.   Author: Pomirleanu Vlad-Andrei"""
import os, re, subprocess
H = os.path.dirname(os.path.abspath(__file__)); A8 = "A" * 8
def out(*a): return subprocess.run([os.path.join(H, a[0]), *a[1:]], capture_output=True, text=True).stdout
def full(w, t, d):
    s = out("full_turner", d, "fold", w, t)
    m = re.search(r"MFE (-?\d+)  gap (\d+)(.*)", s); e = re.search(r"E (-?\d+)  P ([\d.]+)  ED ([\d.]+)", s)
    return int(e[1]), (int(m[2]) if "not the target" not in m[3] else 0), float(e[2]), float(e[3]), s.splitlines()[1].split()[0]
L = [("hairpin 16", "GGUAGCUAAUGCUACC", "((((((....))))))"), ("bulge 21", "GGGCGCAGCAAAGGCUGGCCC", "((((.((((....))))))))"),
     ("internal loop 24", "GCUGAACAGCAAUAGCUGGCCAGC", "((((..((((....))))..))))"),
     ("Y-junction 41", "GGUGCCGGUGCACAAGCGCCACCCGCGAAAGCGGGAGCACC", "(((((.(((((....))))).(((((....))))).)))))"),
     ("five hairpins 55 (m5)", "GGGGAAACCCCGGGGAAACCCCCCGCAAAGCGGGCGCAAAGCGCGGGCAAAGCCC", "((((...))))" * 5)]
L += [(f"three hairpins, gaps {m},{k}", f"GCGCAAAGCGC{'A'*m}GCGGAAACCGC{'A'*k}GCCCAAAGGGC", f"((((...)))){'.'*m}((((...)))){'.'*k}((((...))))") for m, k in ((8, 8), (8, 20), (20, 20))]
L += [(f"G^{p} AAA C^{p}", "G" * p + "AAA" + "C" * p, "(" * p + "..." + ")" * p) for p in (3, 4, 5, 8, 12, 20)]
L += [(f"G^{p} A^{m} C^{p}", "G" * p + "A" * m + "C" * p, "(" * p + "." * m + ")" * p) for p, m in ((6, 4), (6, 5), (6, 6), (6, 7), (6, 8), (6, 9))]
print(f"{'design':30s} {'core E':>7s} {'gap':>5s} | {'full E':>7s} {'gap':>5s} {'P':>8s} {'ED':>7s} | {'-d0 E':>7s} {'gap':>5s} {'P':>8s}")
for name, w, t in L:
    c = out("turner_explorer", "fold", "turner", w).split()
    E = out("turner_explorer", "eval", "turner", w, t).strip(); g = re.search(r"gap=(\d+)", " ".join(c))[1] if c[-1] == t else "-"
    f, z = full(w, t, "-d2"), full(w, t, "-d0")
    print(f"{name:30s} {E:>7s} {g:>5s} | {f[0]:7d} {f[1]:5d} {f[2]:8.5f} {f[3]:7.3f} | {z[0]:7d} {z[1]:5d} {z[2]:8.5f}" + ("" if f[1] else f"   BROKEN, optimum {f[4]}"))
