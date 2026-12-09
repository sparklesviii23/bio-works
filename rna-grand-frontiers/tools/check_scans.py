#!/usr/bin/env python3
"""The neutral network scans of this project against the exhaustive design scans of ../turner-designability (a different program): the same targets with the same numbers of words.
Author: Pomirleanu Vlad-Andrei"""
import os, re
HERE = os.path.dirname(os.path.abspath(__file__)); bad = 0
def read(p): return {l.split()[0]: int(re.search(r"words=(\d+)", l).group(1)) for l in open(p) if l.strip()}
for n in range(8, 14):
    a, b = (os.path.join(HERE, p) for p in (f"../data/neutral/scan_{n}.txt", f"../../turner-designability/data/full_scan/full_{n}.txt"))
    if not (os.path.exists(a) and os.path.exists(b)): continue
    x, y = read(a), read(b); bad += x != y; print(f"n = {n}: {len(x)} designable targets, {sum(x.values())} words with a unique optimum, {'equal' if x == y else 'DIFFERENT'}")
raise SystemExit(bad != 0)
