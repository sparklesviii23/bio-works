from arcs import *

# Figure 1: helix-deletion boundary (PumpBoundary.boundary)
long_db, short_db = "(..)(((.)))(..)(.)", "(..)((.))(..)(.)"
b = diagram(long_db, "ACCUGAACUUCCUUGUGA", y0=0.0, label="designable",
            hl={(6, 8)}) + "\n" + diagram(short_db, None, y0=-2.2, label="undesignable")
open("fig-boundary.tex", "w").write(doc(b))

# Figure 2: T(r) for r = 2
L, H = "(.)", "(..)"
F = lambda X: "(((.)" + X + ").)"
G = lambda X: "(.((.)" + X + "))"
def T(r):
    x = H
    for _ in range(r):
        x = F(x)
    return L + G(x) + L
t2 = T(2)
assert len(t2) == 18 + 8 * 2, len(t2)
open("fig-repeat.tex", "w").write(doc(diagram(t2, dx=0.34)))

# Figure 3: smallest motif-free obstruction with an isolated pair
open("fig-three.tex", "w").write(doc(diagram("(..)(..)(..)", dx=0.5)))

# Figure 4: the 26-site mixed-gap target and its designer
open("fig-commongap.tex", "w").write(doc(diagram("((.)(.))((.)(.))(((.)(.)))", "ACAGGACUUUCACAGACUUCACAGAG", dx=0.36)))

# Figure 5: the 49-site balanced relaxation target
arcs49 = [(0,6),(1,5),(7,20),(8,19),(12,18),(13,17),(21,34),(22,33),(26,32),(27,31),(35,48),(36,47),(40,46),(41,45)]
db = ['.'] * 49
for i, j in arcs49:
    db[i], db[j] = '(', ')'
open("fig-gap49.tex", "w").write(doc(diagram(''.join(db), dx=0.26)))
print(t2, ''.join(db))
