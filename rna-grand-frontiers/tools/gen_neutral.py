#!/usr/bin/env python3
"""Certificates for Frontiers/NeutralNetworks.lean.   Author: Pomirleanu Vlad-Andrei"""
from certs import *
T11, T16, T23 = "(((....).))", "((((((....))))))", ".((((.((((....))))))))."
def cert_list(name, words, doc, size):
    """Several words are checked together, but not too many: the memory of the kernel grows with the length of one check."""
    parts = [words[i:i + size] for i in range(0, len(words), size)]; o = []
    for k, p in enumerate(parts): o += [f"def {name}_{k} : List (List Base × Cert) := [\n  " + ",\n  ".join(f"({rna(w)}, {zuker_body(Model(w))})" for w in p) + "]\n"]
    return o + [f"/-- {doc} -/", f"def {name} : List (List Base × Cert) := " + " ++ ".join(f"{name}_{k}" for k in range(len(parts))) + "\n"]
def list_check(name, words, size, T, gap):
    n = -(-len(words) // size)
    return [f"theorem {name}_ok{k} : allUnique ({ss(T)}) {gap} {name}_{k} = true := by decide +kernel" for k in range(n)] + [
        f"\ntheorem {name}_ok : allUnique ({ss(T)}) {gap} {name} = true := by\n  unfold {name}\n  simp only [allUnique_append, {', '.join(f'{name}_ok{k}' for k in range(n))}, Bool.and_self]\n"]
def classification(part=100):
    L = open(os.path.join(DATA, "neutral/tree_11.txt")).read().split("\n"); k = int(L[0].split()[1]); words = L[1:1 + k]; r = next(i for i, l in enumerate(L) if l.startswith("RIVALS"))
    nodes, rivals = L[2 + k:r], [x for x in L[r + 1:] if x]; pos = 0
    def go():  # (text, leaves, node, children)
        nonlocal pos
        a = nodes[pos].split(); pos += 1
        if a[0] == "CR": x = go(); return (f"(.refuted {x[0]})", x[1], a, [])
        if a[0] == "CW": return (f"(.word {a[1]})", 1, a, [])
        if a[0] == "L": return (f"(.leaf {a[1]})", 1, a, [])
        c = a[0][-1]; kids = [go() for _ in range(6 if c == "P" else 4)]
        return (f"(.{'pair' if c == 'P' else 'base'} {' '.join(a[1:])} {' '.join(x[0] for x in kids)})", sum(x[1] for x in kids), a, kids)
    root = go(); assert pos == len(nodes); T = parse(T11); out = []
    for s in rivals:
        S = parse(s); g, l = cancel(items(S), items(T)); ta = arcs(0, T); new = [p for p in arcs(0, S) if p not in ta]
        out.append("{ S := ss! \"%s\"\n    new := [%s]\n    gain := [%s]\n    loss := [%s] }" % (s, ", ".join(f"({a}, {b})" for a, b in new), ", ".join(map(lean_item, g)), ", ".join(map(lean_item, l))))
    res = [f"/-- Structures that beat or tie `{T11}` on all other words. -/", "def rivals11 : List Rival := [\n  " + ",\n  ".join(out) + "]\n",
           "/-- The words at the leaves. -/", "def leaves11 : List (List Base) := [\n  " + ",\n  ".join(map(rna, words)) + "]\n", "theorem rivals11_ok : rivals11.all (rivalOK 11 (ss! \"%s\")) = true := by decide +kernel\n" % T11]
    count = 0
    def emit(node, code):
        nonlocal count
        text, leaves, a, kids = node; me = f"tree11_{count}"; count += 1; st = f"theorem {me}_ok : checkC ({ss(T11)}) rivals11 leaves11 ({code}) {me} = true :="
        if leaves <= part or not kids: res.append(f"def {me} : CTree :=\n  {wrap(text)}\n\n{st} by decide +kernel\n"); return me
        if a[0] == "CP":
            i, j = a[1:]; sub = [emit(x, f"put (put ({code}) {i} .{p[0]}) {j} .{p[1]}") for x, p in zip(kids, ("AU", "UA", "CG", "GC", "GU", "UG"))]
            res.append(f"def {me} : CTree := .pair {i} {j} {' '.join(sub)}\n\n{st}\n  checkC_pair (by decide +kernel) {' '.join(x + '_ok' for x in sub)}\n")
        else:
            i = a[1]; sub = [emit(x, f"put ({code}) {i} .{c}") for x, c in zip(kids, "ACGU")]
            res.append(f"def {me} : CTree := .base {i} {' '.join(sub)}\n\n{st}\n  checkC_base (by decide +kernel) {' '.join(x + '_ok' for x in sub)}\n")
        return me
    top = emit(root, "0"); print("tree: leaves", root[1], "parts", count)
    res.append(f"/-- Every design of `{T11}` is one of the {k} words. -/\ntheorem complete11 (w : List Base) (h : UniqueMFE w ({ss(T11)}) 1) : w ∈ leaves11 := classify rivals11_ok {top}_ok w h\n")
    return words, res
def labels(words, adj):
    lab = {};
    for w in words:
        c = {lab[v] for v in lab if adj(v, w)}
        if not c: lab[w] = max(lab.values(), default=-1) + 1
        else:
            m = min(c)
            for v in lab: lab[v] = m if lab[v] in c else lab[v]
            lab[w] = m
    ren = {}; return {w: ren.setdefault(l, len(ren)) for w, l in lab.items()}
def ham(u, v): return sum(a != b for a, b in zip(u, v))
def main():
    words, tree = classification(); ar = arcs(0, parse(T11))
    l1 = labels(words, lambda u, v: ham(u, v) == 1)
    ex = lambda u, v: ham(u, v) == 1 or any(all(u[s] == v[s] for s in range(11) if s not in p) for p in ar)
    l2 = labels(words, ex)
    print("components", max(l1.values()) + 1, "with pair exchanges", max(l2.values()) + 1)
    def order(lab):  # every word after the first one of its label is linked to an earlier one
        res = []
        adj = (lambda u, v: ham(u, v) == 1) if lab is l1 else ex
        for c in range(max(lab.values()) + 1):
            todo = [w for w in words if lab[w] == c]; done = [todo.pop(0)]
            while todo: w = next(x for x in todo if any(adj(x, y) for y in done)); todo.remove(w); done.append(w)
            res += [(w, c) for w in done]
        return res
    lst = lambda lab: "[" + ",\n  ".join(f"({rna(w)}, {c})" for w, c in order(lab)) + "]\n"
    dw = [w for w, _ in order(l1)]; ow = [x.split()[0] for x in open(os.path.join(DATA, "neutral/orient_16.txt")) if x.strip()]; assert len(ow) == 64
    W = open(os.path.join(DATA, "neutral/walk_bulge23.txt")).read().split("WALK")[-1].split("\n")[1:25]; ww = [x.split()[0] for x in W]; print("walk: smallest gap", min(int(x.split()[1]) for x in W), "distance", ham(ww[0], ww[-1]))
    o = header(f"Data for neutral networks: the 12 designs of `{T11}`, 64 designs of `{T16}` with all orientations of the six pairs,\nand a neutral walk of 24 words for `{T23}`.", ["Frontiers.Neutral"], "gen_neutral.py")
    o += ["/-- All designs with their component under point mutations. -/", "def labels11 : List (List Base × Nat) := " + lst(l1), "/-- All designs with their component if pair exchanges are allowed, too. -/", "def labels11x : List (List Base × Nat) := " + lst(l2)]
    o += cert_list("designs11", dw, f"Optimality certificates for the designs of `{T11}`.", 6) + list_check("designs11", dw, 6, T11, 1)
    o += cert_list("designs16", ow, f"Designs of `{T16}`, one for each orientation of the six pairs.", 8) + list_check("designs16", ow, 8, T16, 180)
    o += cert_list("walk23", ww, f"The words of the neutral walk for `{T23}`.", 4) + list_check("walk23", ww, 4, T23, 160)
    write("CertsNeutral", o)
    write("TreesNeutral", header(f"A decision tree over the letters which shows that exactly 12 words design `{T11}`.", ["Frontiers.Neutral"], "gen_neutral.py") + tree)
if __name__ == "__main__": main()
