#!/usr/bin/env python3
"""Modules of this package and of the libraries in ../../formal that it uses, in dependency order.
Arguments: modules to build (default: all of Tier1); --files prints paths.   Author: Pomirleanu Vlad-Andrei"""
import glob, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); BASE = os.path.join(HERE, "../../formal")
ROOT = {"Tier1": HERE, "Turner": BASE, "FullTurner": BASE}
def path(m): return os.path.join(ROOT[m.split(".")[0]], m.replace(".", "/") + ".lean")
files = sys.argv[1:] == ["--files"]
goals = [] if files else sys.argv[1:]
goals = goals or sorted(f[:-5].replace("/", ".") for f in glob.glob("Tier1/*.lean", root_dir=HERE))
done = []
def visit(m):
    if m in done: return
    for d in re.findall(r"^import ((?:Turner|FullTurner|Tier1)\.[\w.]+)", open(path(m), encoding="utf-8").read(), re.M): visit(d)
    done.append(m)
for m in goals: visit(m)
print("\n".join(os.path.normpath(path(m)) if files else m for m in done))
