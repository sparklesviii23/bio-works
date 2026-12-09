"""cut_motif.py TARGETFILE FROM ARM...: motif of a target: loop closed by the pair at site FROM, with the branches starting at sites ARM... kept whole,
all other branches as leaf pairs.   Author: Pomirleanu Vlad-Andrei"""
import sys
T = open(sys.argv[1]).read().strip(); st, p = [], [-1] * len(T)
for i, c in enumerate(T):
    if c == "(": st.append(i)
    elif c == ")": j = st.pop(); p[i], p[j] = j, i
def out(i, j, keep, full):
    r, k = "", i
    while k <= j:
        if p[k] > k:
            if full or k in keep: r += "(" + out(k + 1, p[k] - 1, keep, full or k in keep) + ")"
            else: r += "[]"
            k = p[k] + 1
        else: r += "."; k += 1
    return r
f = int(sys.argv[2]); keep = set(map(int, sys.argv[3:]))
if f < 0: print("R" + out(0, len(T) - 1, keep, False))
else: print("(" + out(f + 1, p[f] - 1, keep, False) + ")")
