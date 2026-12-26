#!/usr/bin/env python3
"""Certificates for Frontiers/FunnelLandscapes.lean.   Author: Pomirleanu Vlad-Andrei"""
from certs import *
T = ".((((.((((....))))))))."; GLASSY = "AGCCGCGGUGGCGGCACCCGGCA"; TRAP = ".(((((....)))))........"; FUNNEL = "ACUAGAUGCCGAAAGGCACUAGA"; WORST = ".((..........((...))))."; B = 190
def lst(name, xs, doc, ty="List SS"): return [f"/-- {doc} -/", f"def {name} : {ty} := [\n  " + ",\n  ".join(xs) + "]\n"]
def section(L, key):
    i = next(i for i, l in enumerate(L) if l.startswith(key)); n = int(L[i].split()[1]); return [x.split()[0] for x in L[i + 1:i + 1 + n]]
def main():
    L = run("landscape", "basin", GLASSY, T, TRAP).split("\n"); basin, path = section(L, "BASIN"), section(L, "PATH"); m = Model(GLASSY); E = [m.energy(x) for x in path]; print("trap", E[0], "saddle", max(E), "basin", len(basin)); assert path[0] == TRAP and path[-1] == T
    L2 = run("landscape", "basin", FUNNEL, T, WORST).split("\n"); b2, p2 = section(L2, "BASIN"), section(L2, "PATH"); m2 = Model(FUNNEL); print("worst start", m2.energy(WORST), "saddle", max(m2.energy(x) for x in p2), "basin", len(b2))
    ex = [x.split() for x in run("landscape", "exits", FUNNEL, T, B).split("\n") if x]
    o = header(f"Data for the landscapes of two words with the target `{T}`: the basin of a trap with an optimal path, the exits of all local minima of a funnel,\nand partition function tables.", ["Frontiers.Landscape", "FullTurner.McCaskillCheck"], "gen_landscape.py")
    o += lst("trapBasin", map(ss, basin), f"All structures that are reached from the trap below its saddle (word `{GLASSY}`).") + lst("trapPath", map(ss, path[1:]), "The rest of an optimal path from the trap to the target.")
    o += lst("worstBasin", map(ss, b2), f"The basin of the structure with the largest barrier (word `{FUNNEL}`).") + lst("worstPath", map(ss, p2[1:]), "The rest of an optimal path from this structure to the target.")
    o += lst("exits", [f"({ss(p[0])}, [{', '.join(map(ss, p[1:]))}])" for p in ex], f"All structures without a lower neighbour, with a path to a lower structure that climbs at most {B}.", "List (SS × List SS)")
    for name, w in (("glassy_mc", GLASSY), ("funnel_mc", FUNNEL)):
        mm = Model(w); s, W0 = lean_mc(name, mm); print(name, "P", prob(mm, T, W0)); o.append(s)
    write("CertsLandscape", o)
if __name__ == "__main__": main()
