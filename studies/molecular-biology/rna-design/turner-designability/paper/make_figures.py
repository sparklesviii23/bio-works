#!/usr/bin/env python3
"""Writes the data files of the figures (figures/*.dat) from the logs of the project.  Run before compiling main.tex.
Author: Pomirleanu Vlad-Andrei"""
import math, os, re
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, ".."); F = os.path.join(H, "figures")
RT = 61.63207755
def write(name, head, rows):
    with open(os.path.join(F, name), "w") as f:
        f.write(" ".join(head) + "\n"); f.writelines(" ".join(str(x) for x in r) + "\n" for r in rows)
def lines(path): return open(os.path.join(R, path), encoding="utf-8").read().splitlines()

# Figure 1a: cumulative weight of the rivals relative to the target, from the exact density of states of the verified program
for name, l in zip(("crowded", "repaired"), lines("verified-folding/data/dos_junction43.txt")):
    d = sorted((int(a), int(b)) for a, b in (x.split(":") for x in l.split()[1:])); e0, s, rows = d[0][0], 0.0, [(0, 0)]
    assert d[0][1] == 1
    for e, c in d[1:]:
        if e - e0 > 1000: break
        rows.append(((e - e0) / 100, f"{s:.6f}")); s += c * math.exp(-(e - e0) / RT); rows.append(((e - e0) / 100, f"{s:.6f}"))
    rows.append((10, f"{s:.6f}")); write(f"dos_{name}.dat", ("x", "y"), rows)
    z = sum(c * math.exp(-(e - e0) / RT) for e, c in d)
    print(name, "structures", sum(c for _, c in d), "P", 1 / z, "rivals to reach weight 1:", end=" ")
    s = k = 0
    for e, c in d[1:]:
        w = math.exp(-(e - e0) / RT); need = math.ceil((1 - s) / w)
        if need <= c: print(k + need); break
        s += c * w; k += c
    else: print("-")

# Figure 2: occupancy against the number of pairs
grid = [10 ** (k / 20) for k in range(0, 161)]; dl = math.exp(-720 / RT)
write("ceil_all.dat", ("p", "P"), [(f"{p:.5g}", f"{math.exp(-p / 4800000):.6f}") for p in grid if p >= 1000])
write("ceil_stem.dat", ("p", "P"), [(f"{p:.5g}", f"{(1 + dl - dl * dl) ** (-(p - 1)):.6f}") for p in grid if 100 <= p <= 1.2e6])
write("floor_hp.dat", ("p", "P"), [(f"{p:.5g}", f"{0.97 / 1.0006 ** (p - 1):.6f}") for p in grid if 3 <= p <= 1.2e4])
rows = [(m[1], m[2]) for l in lines("verified-folding/data/occupancy/long_helices_log.txt") + lines("verified-folding/data/occupancy/threshold90_log.txt")
        if (m := re.match(r"p = +(\d+).* P = ([\d.]+)", l))]
write("best_stem.dat", ("p", "P"), rows)
write("hp_computed.dat", ("p", "P"), [(m[1], m[2]) for l in lines("verified-folding/data/helix_decay_log.txt") if (m := re.match(r"G\^p A\^8 +p= *(\d+).* P = ([\d.]+)", l))])

# Figure 3: native probability of the prefixes, path out of the trap
def prefix(path, word):
    L = lines(path); i = L.index(word); out = []
    for l in L[i + 3:]:
        m = re.match(r" *(\d+) +-?\d+ +[\d.]+ +([\d.]+) +[.()]+", l)
        if not m: break
        out.append((m[1], m[2]))
    return out
write("native_trap.dat", ("k", "P"), prefix("data/kinetics/traps_log.txt", "AGCCGCGGUGGCGGCACCCGGCA"))
write("native_safe.dat", ("k", "P"), prefix("data/kinetics/designs_log.txt", "AGCUGAGUCCUAAUGGACCAGCA"))
L = lines("data/kinetics/traps_log.txt"); i = next(k for k, l in enumerate(L) if l.startswith("best direct path")); path = []
for l in L[i + 1:]:
    m = re.match(r" +([.()]+) (-?\d+)$", l)
    if not m: break
    path.append((m[1], int(m[2])))
write("trap_path.dat", ("step", "E", "S"), [(k, e / 100, "{" + s + "}") for k, (s, e) in enumerate(path)])
print(path)
