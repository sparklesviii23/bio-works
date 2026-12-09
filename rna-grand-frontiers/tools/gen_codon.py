#!/usr/bin/env python3
"""Certificates for Frontiers/ConstrainedDesign.lean.   Author: Pomirleanu Vlad-Andrei"""
from certs import *
A_SITE = ("protease", "CUGGAAGUACUCUUCCAGGGCCCU", "(((((((....)))))))......")
TAG = ("tag", "UACCCGUAUGAUGUACCUGAUUAUGCA", ".....(((((((.......))))))).")
FREE = ("free", "AAAAAAAGGCCGAAAAGGCCAAAA", ".......((((.....))))....")
def main():
    o = header("Data for synonymous design: optimality tables and partition function tables.", ["FullTurner.McCaskillCheck"], "gen_codon.py")
    for name, w, t in (A_SITE, TAG, FREE):
        m = Model(w); e = m.energy(t); o.append(lean_zuker(name + "_z", m)); s, W0 = lean_mc(name + "_mc", m); o.append(s)
        print(name, w, t, "E", e, "P", prob(m, t, W0), "GC", sum(c in "GC" for c in w), "of", len(w))
    write("CertsCodon", o)
if __name__ == "__main__": main()
