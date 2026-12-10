#!/usr/bin/env python3
"""Compare the verified Lean programs (formal/.lake/build/bin/tier1dp) with enumeration and with RNAfold reference output."""
import math, os, re, subprocess, sys
from fractions import Fraction as F
H = os.path.dirname(os.path.abspath(__file__)); EXE = H + "/../formal/.lake/build/bin/tier1dp"
V = H + "/../../turner-designability/data/vienna/"; PAR = V + "rna_turner2004.par"
RT = 61.63207755
def lean(mode, words): return subprocess.run([EXE, mode], input="\n".join(words) + "\n", text=True, capture_output=True, check=True).stdout.splitlines()
bad = 0
def check(name, n, b, extra=""):
    global bad; bad += b; print(f"{name}: {n} words, {b} mismatches{extra}")
# 1. all structures, n = 8..16
per = sys.argv[1] if len(sys.argv) > 1 else "60"
ref = subprocess.run([H + "/enum_dump", PAR, "brute", "11", per], text=True, capture_output=True, check=True).stdout.splitlines()
words = [l.split()[0] for l in ref]
dos = lean("dos", words); mfe = lean("mfe", words); z = lean("z", words)
check("density of states, n = 8..16, enumeration", len(words), sum(a != b for a, b in zip(ref, dos)), f", {sum(int(x.split(':')[1]) for l in ref for x in l.split()[1:])} structures")
b = 0
for r, l in zip(ref, mfe):
    e, c = r.split()[1].split(":"); f = l.split()
    b += not (f[1] == f[2] == e and f[4] == f"{e}x{min(2, int(c))}")
check("minimum free energy and multiplicity, n = 8..16", len(words), b)
b = 0; width = 0
for r, l in zip(ref, z):
    f = [int(x) for x in l.split()[1:]]
    lo, hi = F(f[0]) * F(2) ** f[1], F(f[2]) * F(2) ** f[3]; width = max(width, float(hi / lo - 1))
    s = math.fsum(int(x.split(":")[1]) * math.exp(-int(x.split(":")[0]) / RT) for x in r.split()[1:])
    b += not (float(lo) * (1 - 1e-13) <= s <= float(hi) * (1 + 1e-13))
check("partition function bounds, n = 8..16", len(words), b, f", largest relative width {width:.1e}")
# 2. RNAfold reference output
gold = [l for l in open(V + "rnafold.small.d2.mfe.gold").read().splitlines() if l and l[0] != ">"]
words = [l for l in gold if l[0].isalpha()]; lines = [l for l in gold if l[0] in ".("]
out = lean("mfe", words); b = same = 0
for g, l in zip(lines, out):
    s, e = re.match(r"(\S+) \(\s*(-?[\d.]+)\)", g).groups(); f = l.split()
    b += int(f[2]) != round(100 * float(e)); same += f[3] == s
check("RNAfold reference energies (loop bound 30)", len(words), b, f"; identical structure for {same} words")
open(H + "/words.tmp", "w").write("\n".join(words)); r2 = subprocess.run([H + "/enum_dump", PAR, "ref", H + "/words.tmp"], text=True, capture_output=True, check=True).stdout.splitlines(); os.remove(H + "/words.tmp")
b = 0; width = 0
for r, l, m in zip(r2, lean("z", words), out):
    f = [int(x) for x in l.split()[1:]]; g = r.split()
    for k in (0, 1):
        lo, hi = F(f[4 * k]) * F(2) ** f[4 * k + 1], F(f[4 * k + 2]) * F(2) ** f[4 * k + 3]; width = max(width, float(hi / lo - 1)); q = float(g[1 + 2 * k])
        b += not (float(lo) * (1 - 1e-11) <= q <= float(hi) * (1 + 1e-11))
        b += int(m.split()[1 + k]) != int(g[2 + 2 * k])
check("partition function and MFE, 100 nt, against the C++ engine (no bound and bound 30)", len(words), b, f", largest relative width {width:.1e}")
st = lean("steps", ["ACGU" * k for k in (5, 10, 20, 40)])
print("steps of the cubic program with traceback:", "; ".join(f"n = {a}: {s} = {int(s) / (int(a) + 1) ** 3:.0f} (n+1)^3" for a, s in (x.split() for x in st)))
print("ALL CHECKS PASSED" if not bad else "FAILED"); sys.exit(bad != 0)
