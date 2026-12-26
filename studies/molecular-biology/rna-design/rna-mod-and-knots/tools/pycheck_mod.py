#!/usr/bin/env python3
"""Second implementation check: energies of tools/models.py against tools/mod_explorer (C++) on random words and structures.
Author: Pomirleanu Vlad-Andrei"""
import random, subprocess, sys, os
from models import ModLoops, energy
HERE = os.path.dirname(os.path.abspath(__file__))
def main(count=400, seed=5):
    rnd = random.Random(seed); words = []
    for it in range(count):
        n = rnd.randint(10, 45)
        alpha = ["ACGU", "ACGM", "ACGUPMSI", "ACGP"][it % 4]
        w = "".join(rnd.choice(alpha) for _ in range(n))
        if it % 4 == 3: w = "".join(c if rnd.random() > 0.2 else {"A": "S", "G": "I"}.get(c, c) for c in w)
        words.append(w)
    env = dict(os.environ, MODROOT=os.path.join(HERE, ".."))
    out = subprocess.run([os.path.join(HERE, "mod_explorer"), "mfebatch"], input="\n".join(words), capture_output=True, text=True, env=env).stdout.split("\n")
    bad = 0; tested = 0
    for line in out:
        if not line: continue
        w, s, e = line.split(); tested += 1
        if energy(ModLoops(w), s) != int(e): bad += 1; print("DIFF", w, s, e, energy(ModLoops(w), s))
    print(f"python vs C++: {tested} MFE structures of random modified words, {bad} differences")
    return bad
if __name__ == "__main__": sys.exit(1 if main() else 0)
