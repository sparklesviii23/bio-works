#!/usr/bin/env python3
"""Worked example of the long-range swap (Figure 2 of the paper).

Builds a 56-site line target with two bridges that see each other, checks by an
exact interval dynamic program how many optimal folds each labelling has, and
writes the arc diagram to fig_swap_arcs.tex.

Usage: python3 swap_example.py
"""
import os

COMP = {"A": "U", "U": "A", "C": "G", "G": "C"}


def line(entries, x):
    """Target string and word of a line in direction x."""
    if not entries:
        return "", ""
    e, rest = entries[0], line(entries[1:], x)
    if e == "dot":
        t, w = "..." + rest[0], "AAA" + rest[1]
    else:
        o, s, up, down = e
        y = COMP[x] if s else x
        a, b = line(up, y), line(down, COMP[y])
        t = "(" + a[0] + b[0] + ")" + rest[0]
        w = "AU"[o] + a[1] + b[1] + "UA"[o] + rest[1]
    return "(" + t + ")", x + w + COMP[x]


def target(o1, o2):
    """Bridges at levels 2 and 4; both see each other at distance 2."""
    lower = (o1, 0, ["dot", "dot"], ["dot"])
    upper = (o2, 0, ["dot"], ["dot", "dot"])
    t, w = line(["dot", lower, "dot", upper, "dot"], "C")
    return "..." + t, "AAA" + w


def pairs(t):
    st, out = [], []
    for i, c in enumerate(t):
        if c == "(":
            st.append(i)
        elif c == ")":
            out.append((st.pop(), i))
    return sorted(out)


def optimum(w, theta=0):
    """Maximum number of Watson-Crick pairs and the number of optimal structures."""
    n = len(w)
    f = [[(0, 1)] * (n + 1) for _ in range(n + 2)]
    for i in range(n - 1, -1, -1):
        for j in range(i + 1, n + 1):
            best, cnt = f[i + 1][j]
            for k in range(i + 1 + theta, j):
                if COMP[w[i]] == w[k]:
                    a, b = f[i + 1][k], f[k + 1][j]
                    s, c = a[0] + b[0] + 1, a[1] * b[1]
                    if s > best:
                        best, cnt = s, c
                    elif s == best:
                        cnt += c
            f[i][j] = (best, cnt)
    return f, f[0][n]


def all_optimal(w, f):
    """All optimal structures, as sorted lists of pairs."""
    def go(i, j):
        if i >= j:
            yield []
            return
        if f[i + 1][j][0] == f[i][j][0]:
            yield from go(i + 1, j)
        for k in range(i + 1, j):
            if COMP[w[i]] == w[k] and f[i + 1][k][0] + f[k + 1][j][0] + 1 == f[i][j][0]:
                for a in go(i + 1, k):
                    for b in go(k + 1, j):
                        yield [(i, k)] + a + b
    return [sorted(s) for s in go(0, len(w))]


def render(n, ps):
    s = ["."] * n
    for i, j in ps:
        s[i], s[j] = "(", ")"
    return "".join(s)


if __name__ == "__main__":
    for o1 in (0, 1):
        for o2 in (0, 1):
            t, w = target(o1, o2)
            f, (best, cnt) = optimum(w)
            print(f"orientations {o1}{o2}: {len(t)} sites, {len(pairs(t))} target pairs, optimum {best}, optimal structures {cnt}")
            print("  ", w)
            print("  ", t)
            if o1 == o2:
                for s in all_optimal(w, f):
                    if s != pairs(t):
                        print("  ", render(len(w), s), "rival; new pairs", len(set(s) - set(pairs(t))))


# ---------------------------------------------------------------- arc diagram
def arcs(ps, sign, style, out):
    for i, j in ps:
        h = sign * (0.30 + 0.135 * (j - i) ** 0.86)
        out.append(f"\\draw[{style(i, j)}] ({i}*\\sx,{sign * 0.17:.2f}) .. controls ({i}*\\sx,{h:.2f}) and ({j}*\\sx,{h:.2f}) .. ({j}*\\sx,{sign * 0.17:.2f});")


def tikz():
    t, w = target(0, 0)
    T = pairs(t)
    f, _ = optimum(w)
    rivals = [s for s in all_optimal(w, f) if s != T]
    # the rival that uses the middle letter of both clusters
    R = next(s for s in rivals if render(len(w), s) == "...(...(.(...(.(.(((...)((...(.(...))...).).)))(...)))))")
    both = set(T) & set(R)

    def style(i, j):
        if (i, j) in both:
            return "shared"
        return "bridge" if {w[i], w[j]} == {"A", "U"} else "stack"

    out = ["% written by swap_example.py", "\\begin{tikzpicture}[x=1cm,y=1cm,line cap=round]", "\\def\\sx{0.287}"]
    arcs(sorted(both), 1, style, out)
    arcs(sorted(set(T) - both), 1, style, out)
    arcs(sorted(both), -1, style, out)
    arcs(sorted(set(R) - both), -1, style, out)
    ends = {p for a in T for p in a if style(*a) == "bridge"} | {p for a in R for p in a if style(*a) == "bridge"}
    for p, c in enumerate(w):
        col = "bridgecol" if p in ends else "black!75"
        out.append(f"\\node[font=\\scriptsize\\ttfamily,text={col},inner sep=0pt] at ({p}*\\sx,0) {{{c}}};")
    out.append("\\node[anchor=west,font=\\small] at (-0.15,2.75) {target};")
    out.append("\\node[anchor=west,font=\\small] at (-0.15,-2.75) {rival};")
    out.append("\\end{tikzpicture}")
    here = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(here, "fig_swap_arcs.tex"), "w") as g:
        g.write("\n".join(out) + "\n")
    print("wrote fig_swap_arcs.tex:", len(T), "pairs,", len(both), "shared,", len(set(R) - both), "exchanged")


if __name__ == "__main__":
    tikz()
