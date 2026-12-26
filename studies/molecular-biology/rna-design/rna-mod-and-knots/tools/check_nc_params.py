#!/usr/bin/env python3
"""Audit of the two sequence-blind tables of formal/NonCanonical/Energy.lean against rna_turner2004.par:
hpNN = the (unknown, unknown) entry of mismatch_hairpin and ilNN = the (unknown, unknown) entry of mismatch_internal, for
the pair types CG, GC, GU, UG, AU, UA in this order.  Exit status 0 when both agree.
Author: Pomirleanu Vlad-Andrei"""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
par = open(os.path.join(HERE, "..", "data", "vienna", "rna_turner2004.par")).read().split("\n")
def block(name):
    k = [l.rstrip() for l in par].index("# " + name); rows = []
    for l in par[k + 1:]:
        if l.startswith("#") or not l.strip(): break
        rows.append([int(x) for x in l.split("/*")[0].split()])
    return [rows[5 * t][0] for t in range(6)]  # row E of each pair type, column E
lean = open(os.path.join(HERE, "..", "formal", "NonCanonical", "Energy.lean")).read()
def lean_list(name): return [int(x) for x in re.search(rf"def {name} : List Int := \[([^\]]*)\]", lean).group(1).split(",")]
ok = True
for lname, pname in (("hpNN", "mismatch_hairpin"), ("ilNN", "mismatch_internal")):
    a, b = lean_list(lname), block(pname)
    print(f"{lname} = {a}; {pname} (N, N) = {b}: {'agree' if a == b else 'DIFFER'}"); ok &= a == b
sys.exit(0 if ok else 1)
