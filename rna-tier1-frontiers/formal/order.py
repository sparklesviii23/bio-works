#!/usr/bin/env python3
"""Modules of this project and of the libraries it uses, in dependency order.
Arguments: modules to build (default: all of Tier1).   Author: Pomirleanu Vlad-Andrei"""
import glob, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = {"Tier1": HERE, "Turner": os.path.join(HERE, "../../turner-designability/formal"),
        "FullTurner": os.path.join(HERE, "../../turner-designability/formal"),
        "Complexity": os.path.join(HERE, "../../rna-complexity/formal")}
def path(m): return os.path.join(ROOT[m.split(".")[0]], m.replace(".", "/") + ".lean")
if sys.argv[1:] == ["--files"]: goals, files = [], True
else: goals, files = sys.argv[1:], False
goals = goals or sorted(f[:-5].replace("/", ".") for f in glob.glob("Tier1/**/*.lean", root_dir=HERE, recursive=True))
done = []
def visit(m):
    if m in done: return
    for d in re.findall(r"^import ((?:Turner|FullTurner|Complexity|Tier1)\.[\w.]+)", open(path(m), encoding="utf-8").read(), re.M): visit(d)
    done.append(m)
for m in goals: visit(m)
print("\n".join(os.path.normpath(path(m)) if files else m for m in done))
