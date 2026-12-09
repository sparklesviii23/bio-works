#!/usr/bin/env python3
"""Emit Lean certificates: DP tables for unique optima, decision trees for impossibility.

usage: gen_lean.py unique NAME MODEL WORD TARGET GAP
       gen_lean.py refute NAME MODEL TARGET [GAP] [mode]
Author: Pomirleanu Vlad-Andrei
"""
import subprocess, sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
def run(prog, *a): return subprocess.run([os.path.join(HERE, prog), *a], capture_output=True, text=True).stdout
MODEL = {"turner": "turner2004"}
def lean_model(m):
    return MODEL.get(m) or (f"(wcModel {m[2:]})" if m.startswith("wc") else f"(wobbleModel {m[2:]})")
def unique_cert(name, model, word):
    c, V, R0, R1, R2, W = run("turner_explorer", "cert", model, word).split()
    return f"private def {name}_cert : Cert := packed {c}\n  {V}\n  {R0}\n  {R1}\n  {R2}\n  {W}\n"
def tree_cert(text):
    """Parse the output of `turner_prover refute` into (target, rivals, lean tree, leaves)."""
    L = text.split("\n")
    target = L[0].split()[1]; k = int(L[1].split()[1]); rivals = L[2:2+k]
    assert L[2+k].startswith("TREE")
    nodes = L[3+k:]; pos = 0; leaves = 0
    sys.setrecursionlimit(10000)
    four = text.split("\n")[2+k].endswith("types=4")
    def go():
        nonlocal pos, leaves
        a = nodes[pos].split(); pos += 1
        if a[0] == "L": leaves += 1; return f"(.leaf {a[1]})" if a[1] != "0" else "z"
        kids = [go() for _ in range((4 if four else 6) if a[0] == "P" else 4)]
        if a[0] == "P":
            kids += ["z"] * (6 - len(kids))
            return f"(.pair {a[1]} {a[2]} {' '.join(kids)})"
        return f"(.base {a[1]} {' '.join(kids)})"
    t = go()
    return target, rivals, t, leaves
def wrap(s, w=110):
    out, cur = [], ""
    for tok in s.split(" "):
        if len(cur) + len(tok) + 1 > w: out.append(cur); cur = tok
        else: cur = (cur + " " + tok) if cur else tok
    return "\n  ".join(out + [cur])
def refute_cert(name, text):
    target, rivals, t, leaves = tree_cert(text)
    r = ",\n  ".join(f'ss! "{x}"' for x in rivals)
    return target, f"private def {name}_rivals : List SS := [\n  {r}]\n\nprivate def {name}_tree : Tree :=\n  let z : Tree := .leaf 0\n  {wrap(t)}\n", leaves
if __name__ == "__main__":
    cmd, name, model = sys.argv[1:4]
    if cmd == "unique": print(unique_cert(name, model, sys.argv[4]))
    else: print(refute_cert(name, run("turner_prover", "refute", model, *sys.argv[4:]))[1])
