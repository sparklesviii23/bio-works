#!/usr/bin/env python3
"""Checks the designs of gadget_search with the verified program tier1dp: the target is the only structure of minimum free energy, and the two end pairs have the
stated types.   check_gadget_words.py [STEP]   checks every STEP-th word (default 1).   Author: Pomirleanu Vlad-Andrei"""
import os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
EXE, step, bad = os.path.join(HERE, "../formal/.lake/build/bin/tier1dp"), int(sys.argv[1]) if len(sys.argv) > 1 else 1, 0
for name in ("wire", "chain"):
    T, items = {}, []
    for x in open(os.path.join(HERE, f"../data/gadget_{name}_words.txt")):
        x = x.split()
        if x[0] == ">": t = (x[1], int(x[2]), int(x[3])); T[t] = set()
        else: T[t].add(x[0]); items.append((t, x[0], x[1]))
    full = sum(len(v) == 36 for v in T.values())
    pick = items[::step]
    n = os.cpu_count() // 2; jobs = [subprocess.Popen([EXE, "mfe"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) for _ in range(n)]
    import threading
    out = [None] * n
    def go(i): out[i] = jobs[i].communicate("".join(w + "\n" for _, _, w in pick[i::n]))[0].splitlines()
    th = [threading.Thread(target=go, args=(i,)) for i in range(n)]; [a.start() for a in th]; [a.join() for a in th]
    for i in range(n):
        assert len(out[i]) == len(pick[i::n])
        for (t, ty, w), l in zip(pick[i::n], out[i]):
            s, _, _, st, opt = l.split(); p, q = [], {}
            for k, c in enumerate(t[0]):
                if c == "(": p.append(k)
                elif c == ")": q[p.pop()] = k
            bad += s != w or st != t[0] or not opt.endswith("x1") or ty != w[t[1]] + w[q[t[1]]] + w[t[2]] + w[q[t[2]]]
    print(f"{name}: {len(T)} targets, {full} with designs for all 36 pairs of types, {len(items)} designs; {len(pick)} checked with the verified program, {bad} wrong")
sys.exit(bad > 0)
