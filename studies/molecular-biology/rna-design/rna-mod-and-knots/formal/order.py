#!/usr/bin/env python3
"""Modules of this project and of the libraries it reads (../turner-designability, ../rna-switches-and-knots), in
dependency order.  Arguments: modules to build (default: all of Modified, ComplexKnots, NonCanonical).
Author: Pomirleanu Vlad-Andrei"""
import glob, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
OWN = ("Modified", "ComplexKnots", "NonCanonical")
LIBS = {"Turner": "../../turner-designability/formal", "FullTurner": "../../turner-designability/formal",
        "Pseudoknots": "../../rna-switches-and-knots/formal"}
def path(m):
    top = m.split(".")[0]
    root = HERE if top in OWN else os.path.join(HERE, LIBS[top])
    return os.path.join(root, m.replace(".", "/") + ".lean")
goals = sys.argv[1:] or sorted(f[:-5].replace("/", ".") for d in OWN for f in glob.glob(d + "/*.lean", root_dir=HERE))
done = []
def visit(m):
    if m in done: return
    for d in re.findall(r"^import ((?:Turner|FullTurner|Pseudoknots|Modified|ComplexKnots|NonCanonical)\.\w+)", open(path(m), encoding="utf-8").read(), re.M): visit(d)
    done.append(m)
for m in goals: visit(m)
print("\n".join(done))
