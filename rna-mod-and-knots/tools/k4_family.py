#!/usr/bin/env python3
"""K4 (computational part): a kissing-hairpin family of all sizes, generalizing the word of theorem K1 (p = 3).

    w(p) = G^(p-1) C A G C^(p-1) A G C^(p-1) C^(p-1) G A G^(p-1) C A C G^(p-1)        (length 6 p + 4)
    T(p) = (^p . [^p . )^p (^p . ]^p . )^p                                             (stems of p pairs)

For each p the exact minimum over the whole pseudoknot class (noncrossing structures, H-types, kissing hairpins, nested,
with gap contents; tools/knot_engine.hpp, gate 3A) is computed by tools/knot_explorer: multiplicity of the minimum, best
other energy, E(T(p)) and P(T(p)).  Not a proof for all p: see MODIFIED_KNOTS_NONCANON_RESULTS.md, K4.
Usage: k4_family.py PMIN PMAX
Author: Pomirleanu Vlad-Andrei"""
import os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
def family(p):
    G, C = "G" * (p - 1), "C" * (p - 1)
    w = G + "C" + "A" + "G" + C + "A" + "G" + C + C + "G" + "A" + G + "C" + "A" + "C" + G
    t = "(" * p + "." + "[" * p + "." + ")" * p + "(" * p + "." + "]" * p + "." + ")" * p
    return w, t
def main(pmin, pmax):
    env = dict(os.environ, MODROOT=os.path.join(HERE, ".."))
    for p in range(pmin, pmax + 1):
        w, t = family(p)
        explorer = env.get("KNOT_EXPLORER", os.path.join(HERE, "knot_explorer"))
        command = "fold-fast" if env.get("K4_FAST") == "1" else "fold"
        o = subprocess.run([explorer, command, w, t], capture_output=True, text=True, env=env, check=True).stdout.split()
        mfe, cnt, sec, e, P = int(o[2]), int(o[4]), int(o[6]), int(o[12]), float(o[14])
        ok = cnt == 1 and e == mfe
        print(f"p {p:2d} n {len(w):3d} mfe {mfe} count {cnt} E(T) {e} = 2090 - 990 p: {e == 2090 - 990 * p} "
              f"unique {ok} gap {sec - e if ok else mfe - e} P {P:.6f}", flush=True)
if __name__ == "__main__": main(int(sys.argv[1]), int(sys.argv[2]))
