#!/usr/bin/env python3
"""Decode the tables in formal/FullTurner/Params.lean and compare them with data/vienna/rna_turner2004.par.
Author: Pomirleanu Vlad-Andrei"""
import hashlib, math, os, re, sys
from gen_full_tables import PAR, OUT, read_par, tables
V = os.path.dirname(PAR); bad = []; count = 0
for l in open(os.path.join(V, "SHA256SUMS")):
    h, f = l.split()
    if hashlib.sha256(open(os.path.join(V, f), "rb").read()).hexdigest() != h: bad.append("checksum " + f)
T = tables(read_par()); lean = open(OUT, encoding="utf-8").read()
def body(n): return re.search(rf"^def {n} : [^\n]*:=(.*?)(?=^(?:def|/--|end)|\Z)", lean, re.S | re.M).group(1)
def flat(x): return [y for a in x for y in (flat(a) if isinstance(a, list) else [a])]
for n in ("stack", "hairpin", "bulge", "internal", "dangle5", "dangle3"):
    v = [int(x) for x in re.findall(r"-?\d+", body(n))]; w = flat(T[n]); count += len(w)
    if v != w: bad.append(n)
for n, k in (("mismatchH", 16), ("mismatchI", 16), ("mismatch1nI", 16), ("mismatch23I", 16), ("mismatchM", 16), ("mismatchExt", 16), ("int11", 16), ("int21", 64), ("int22", 256)):
    v = [(int(h, 16) >> (12 * i)) % 4096 - 2048 for h in re.findall(r"0x[0-9a-f]+", body(n)) for i in range(k)]; w = flat(T[n]); count += len(w)
    if v != w: bad.append(n)
for n, e in T["scalars"].items():
    if int(body(n)) != e: bad.append(n)
sp = [(re.sub(r"[ .,]", "", a), int(e)) for a, e in re.findall(r"\(\[([^\]]*)\], (-?\d+)\)", body("special"))]
if sp != T["special"]: bad.append("special loops")
for l in range(31, 1001):
    if ((l ** 1869 // 30 ** 1869).bit_length() - 1) // 25 != int(107.856 * math.log(l / 30.)): bad.append(f"logarithm {l}")
if bad: print("FULL PARAMETER MISMATCH:", *bad); sys.exit(1)
print(f"full model: {count} table entries, {len(sp)} special loops and all scalars agree with rna_turner2004.par; logarithm checked for l = 31..1000")
