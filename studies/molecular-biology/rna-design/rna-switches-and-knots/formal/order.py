#!/usr/bin/env python3
"""Modules of this project and of the libraries it uses, in dependency order.
Arguments: modules to build (default: all of Switches and Pseudoknots)."""
import glob, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
LIB = os.path.join(HERE, "../../turner-designability/formal")
def path(m):
    root = HERE if m.split(".")[0] in ("Switches", "Pseudoknots") else LIB
    return os.path.join(root, m.replace(".", "/") + ".lean")
goals = sys.argv[1:] or sorted(f[:-5].replace("/", ".") for d in ("Switches", "Pseudoknots") for f in glob.glob(d + "/*.lean", root_dir=HERE))
done = []
def visit(m):
    if m in done: return
    for d in re.findall(r"^import ((?:Turner|FullTurner|Switches|Pseudoknots)\.\w+)", open(path(m), encoding="utf-8").read(), re.M): visit(d)
    done.append(m)
for m in goals: visit(m)
print("\n".join(done))
