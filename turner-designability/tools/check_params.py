#!/usr/bin/env python3
"""Compare the Lean and the C++ parameter tables with the transcribed NNDB values.
Author: Pomirleanu Vlad-Andrei"""
import json, math, os, re, sys
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
nn = json.load(open(f"{R}/data/nndb_turner2004.json"))
lean = open(f"{R}/formal/Turner/Energy.lean").read(); cpp = open(f"{R}/tools/turner2004.hpp").read()
P = ["AU", "UA", "CG", "GC", "GU", "UG"]; d = lambda x: round(100 * x); bad = []
def want(cond, msg):
    if not cond: bad.append(msg)
# NNDB stacks, both orientations
nndb = {}
for k, v in nn["stack_2_decimals"].items():
    if k == "comment": continue
    t, b = k.split("/"); o, i = t[0] + b[0], t[1] + b[1]
    nndb[o, i] = d(v); nndb[i[::-1], o[::-1]] = d(v)
want(len(nndb) == 36, f"{len(nndb)} stacks")
L = {(a + b, c + e): int(v) for a, b, c, e, v in re.findall(r"\.(\w), \.(\w), \.(\w), \.(\w) => (-?\d+)", lean)}
rows = re.search(r"STACK\[6\]\[6\] = \{(.*?)\};", cpp, re.S).group(1)
C = {}
for o, row in zip(P, re.findall(r"\{([^{}]*)\}", rows)):
    for i, v in zip(P, row.split(",")): C[o, i] = int(v)
want(L == nndb, "Lean stacks differ from NNDB"); want(C == nndb, "C++ stacks differ from NNDB")
for o in P:
    for i in P: want(abs(nndb[o, i] - d(nn["stack_text_table_1_decimal"][o][i])) <= 5, f"rounded table {o}{i}")
def llist(n): return [int(x) for x in re.search(rf"def {n}Table : List Int :=\s*\[(.*?)\]", lean, re.S).group(1).split(",")]
def clist(n): return [0 if x.strip() == "INF" else int(x) for x in re.search(rf"int {n}\[31\] = \{{(.*?)\}}", cpp, re.S).group(1).split(",")]
for n in ["hairpin", "bulge", "internal"]:
    t = [0 if x is None else d(x) for x in nn["loop_text_table"][n]]
    if n == "bulge": t[1] = d(nn["bulge_1"])
    if n == "internal": t[2] = t[3] = d(nn["internal_2_3_fallback"]["value"])
    want(llist(n) == t, f"Lean {n}"); want(clist(n.upper()) == t, f"C++ {n}")
for pat, v in [(r"TERM_AU = (\d+)", nn["terminal_AU_GU"]), (r"INT_AU = (\d+)", nn["internal_AU_GU_closure"]), (r"INT_ASYM = (\d+)", nn["internal_asymmetry"]),
               (r"ML_A = (\d+)", nn["multibranch"]["a"]), (r"ML_B = (-?\d+)", nn["multibranch"]["c_per_helix"])]:
    want(int(re.search(pat, cpp).group(1)) == d(v), pat)
for s in ["if weak x y then 45 else 0", "if weak x y then 70 else 0", "60 * Int.ofNat", "mlClose x y := 925 + (-63) + terminal x y", "mlBranch x y := (-63) + terminal x y", "mlUnp := 0"]:
    want(s in lean, f"Lean: {s}")
# logarithmic extension: exact integers against 1.75 RT ln(l/30)
RT = 1.987e-3 * 310.15; worst = 0
for l in range(31, 1001):
    e = (l ** 75 // 30 ** 75).bit_length() - 1
    worst = max(worst, abs(e - 100 * 1.75 * RT * math.log(l / 30)))
print(f"logarithmic extension, l = 31..1000: largest deviation from 1.75 RT ln(l/30) is {worst:.2f} dcal/mol")
if bad: print("PARAMETER MISMATCH:", *bad, sep="\n  "); sys.exit(1)
print("parameters: 36 stacks, 3 x 30 loop initiations and all scalars agree in NNDB transcription, Lean and C++")
