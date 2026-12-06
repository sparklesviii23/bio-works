"""Emit standalone TikZ arc diagrams for dot-bracket structures."""
import sys

PRE = r"""\documentclass[tikz,border=4pt]{standalone}
\usepackage[T1]{fontenc}
\usepackage{lmodern}
\usetikzlibrary{calc}
\begin{document}
"""

def pairs(db):
    st, out = [], []
    for i, c in enumerate(db):
        if c == '(':
            st.append(i)
        elif c == ')':
            out.append((st.pop(), i))
    assert not st
    return out

def diagram(db, word=None, dx=0.42, y0=0.0, label=None, hl=(), hlcolor='red!70!black', dotsize=1.3):
    s = []
    n = len(db)
    s.append(r"\draw[gray!60, line width=0.6pt] (0,%.2f) -- (%.2f,%.2f);" % (y0, (n - 1) * dx, y0))
    for (i, j) in pairs(db):
        col = hlcolor if (i, j) in hl else 'black'
        r = (j - i) * dx / 2
        s.append(r"\draw[%s, line width=0.8pt] (%.3f,%.2f) arc[start angle=180,end angle=0,radius=%.3f];" % (col, i * dx, y0, r))
    for i in range(n):
        fill = 'white' if db[i] == '.' else 'black'
        s.append(r"\filldraw[draw=black, fill=%s] (%.3f,%.2f) circle (%.1fpt);" % (fill, i * dx, y0, dotsize))
        if word:
            s.append(r"\node[font=\ttfamily\scriptsize, below] at (%.3f,%.2f) {%s};" % (i * dx, y0 - 0.05, word[i]))
    if label:
        s.append(r"\node[anchor=east, font=\small] at (-0.3,%.2f) {%s};" % (y0 + 0.15, label))
    return "\n".join(s)

def doc(body):
    return PRE + "\\begin{tikzpicture}\n" + body + "\n\\end{tikzpicture}\n\\end{document}\n"
