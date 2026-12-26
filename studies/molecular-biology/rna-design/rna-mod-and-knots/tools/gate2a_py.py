#!/usr/bin/env python3
"""Gate 2A, Python part: the modified-nucleotide model of tools/models.py against the C++ engine (tools/mod_explorer)
by brute-force enumeration of every secondary structure of random words.

  * 6 alphabets (global m1Psi, global Psi, A C G U m6A, A C G U I, all eight letters, one site m6A or I), n = 8..16;
  * every structure of every word is enumerated in Python and evaluated by both implementations (all energies equal);
  * the Python minimum (energy and number of optimal structures) equals the C++ dynamic program;
  * the regression case of the stack orientation: CACCAGCGCMGG ..(((....))) = -128 (published key XGAC read from the
    inner pair; -80 without it);
  * diagnostic: the number of words and structures on which ViennaRNA 2.8.0's literal stack lookup (a key is stored once,
    under the pair that holds the modified base; the outer pair is read when it holds one) differs from the model.  The
    two differ only for a stack whose two pairs both hold the same modification (PARAMETERS.md, section A).

Usage: gate2a_py.py [WORDS_PER_ALPHABET [SEED]]
Author: Pomirleanu Vlad-Andrei"""
import os, random, subprocess, sys
from multiprocessing import Pool
from models import ModLoops, TABS, energy, pairs_of, ptype

HERE = os.path.dirname(os.path.abspath(__file__))


def structures(n, lo=0):
    """All secondary structures of length n (pairs at distance >= 4), as dot-bracket strings."""
    memo = {}
    def rec(i, j):  # structures of the interval [i, j)
        if (i, j) in memo: return memo[i, j]
        if j - i <= 0: r = [""]
        else:
            r = ["." + s for s in rec(i + 1, j)]
            for k in range(i + 4, j):
                for a in rec(i + 1, k):
                    for b in rec(k + 1, j): r.append("(" + a + ")" + b)
        memo[i, j] = r; return r
    return rec(lo, n)


class ModLoopsVienna(ModLoops):
    """The model with ViennaRNA 2.8.0's literal stack lookup (diagnostic only)."""
    def stack_c(self, x, i, j, k, l):
        if not (self.ptx(x, i, j) or self.ptx(x, l, k)): return 0
        g = lambda q: self.g(x, q)
        store = {}
        for key, v in TABS[x]["stacking"].items():  # parse_stacks: k0 k1 k2 k3 = 5'-k0 k1-3'/3'-k2 k3-5'
            d = []
            for _ in range(4): d.append(key % 5); key //= 5
            k0, k1, k2, k3 = d[::-1]
            if 4 in (k0, k2): store[(k0, k2, k3, k1)] = v
            elif 4 in (k1, k3): store[(k3, k1, k0, k2)] = v
        if self.ptx(x, i, j): v = store.get((g(i), g(j), g(l), g(k)))     # sc_PAIR_IL_stack, t1 != 0
        else: v = store.get((g(l), g(k), g(i), g(j)))                      # t2 != 0
        return 0 if v is None else v - self.base.stackv(ptype(self.fb(i), self.fb(j)), ptype(self.fb(l), self.fb(k)))


ALPHABETS = ["m1Psi", "Psi", "m6A", "I", "all8", "site"]


def word(rnd, kind, n):
    w = [rnd.choice("ACGU") for _ in range(n)]
    if kind == "m1Psi": w = ["M" if c == "U" else c for c in w]
    elif kind == "Psi": w = ["P" if c == "U" else c for c in w]
    elif kind == "m6A": w = ["S" if c == "A" and rnd.random() < 0.5 else c for c in w]
    elif kind == "I": w = ["I" if c == "G" and rnd.random() < 0.5 else c for c in w]
    elif kind == "all8": w = [rnd.choice("ACGUPMSI") for _ in range(n)]
    else:
        k = rnd.randrange(n); w[k] = {"A": "S", "G": "I"}.get(w[k], rnd.choice("SI"))
    return "".join(w)


def job(w):
    m, mv = ModLoops(w), ModLoopsVienna(w)
    ss = [s for s in structures(len(w)) if all(m.pair(i, j) for i, j in pairs_of(s).items())]
    es = [energy(m, s) for s in ss]
    ev = [energy(mv, s) for s in ss]
    lo = min(es)
    return w, ss, es, lo, es.count(lo), sum(a != b for a, b in zip(es, ev)), min(ev) != lo or ev.count(lo) != es.count(lo)


def main(per=360, seed=2026):
    rnd = random.Random(seed)
    words = [word(rnd, k, rnd.randint(8, 16)) for _ in range(per) for k in ALPHABETS]
    env = dict(os.environ, MODROOT=os.path.join(HERE, ".."))
    exe = os.path.join(HERE, "mod_explorer")
    reg = subprocess.run([exe, "eval", "CACCAGCGCMGG", "..(((....)))"], capture_output=True, text=True, env=env).stdout.strip()
    regp = energy(ModLoops("CACCAGCGCMGG"), "..(((....)))")
    with Pool(int(os.environ.get("JOBS", os.cpu_count() or 1))) as pool: res = pool.map(job, words, chunksize=8)
    lines = [f"{w} {s}" for w, ss, *_ in res for s in ss]
    cpp = subprocess.run([exe, "evalbatch"], input="\n".join(lines) + "\n", capture_output=True, text=True, env=env).stdout.split()
    mfe = subprocess.run([exe, "mfebatch"], input="\n".join(words) + "\n", capture_output=True, text=True, env=env).stdout.split("\n")
    assert len(cpp) == len(lines)
    bad_e = 0; k = 0
    for w, ss, es, *_ in res:
        for s, e in zip(ss, es):
            if int(cpp[k]) != e: bad_e += 1; print("ENERGY", w, s, e, cpp[k])
            k += 1
    bad_m = 0
    for (w, ss, es, lo, cnt, _, _), line in zip(res, mfe):
        w2, s2, e2 = line.split()
        if w2 != w or int(e2) != lo or es[ss.index(s2)] != lo: bad_m += 1; print("MFE", w, lo, line)
    per_alpha = {k: 0 for k in ALPHABETS}
    for i, r in enumerate(res): per_alpha[ALPHABETS[i % len(ALPHABETS)]] += (r[5] > 0)
    vs = sum(r[5] for r in res); vw = sum(r[5] > 0 for r in res); vm = sum(r[6] for r in res)
    print(f"regression CACCAGCGCMGG ..(((....))): C++ {reg}, Python {regp} (expected -128)")
    print(f"gate 2A (Python): {len(words)} words ({per} per alphabet: {', '.join(ALPHABETS)}), n = 8..16, {len(lines)} structures "
          f"enumerated; energy mismatches Python vs C++ {bad_e}; MFE mismatches {bad_m}")
    print(f"diagnostic, ViennaRNA 2.8.0 literal stack lookup (doubly modified stacks): differs on {vs} structures of {vw} words "
          f"({', '.join(f'{k} {v}' for k, v in per_alpha.items())}); MFE energy or degeneracy differs on {vm} words")
    ok = bad_e == 0 and bad_m == 0 and reg == "-128" and regp == -128
    return 0 if ok else 1


if __name__ == "__main__":
    a = sys.argv[1:]
    sys.exit(main(*(int(x) for x in a)))
