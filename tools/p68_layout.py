"""Puzzle 68: assemble 11 hairpins by stem class.  Equal (or complementary) stems far apart can pair around the hairpins between them,
because every multiloop branch counts -90; hence equal classes are placed next to each other.   Author: Pomirleanu Vlad-Andrei"""
import random, subprocess, sys, collections
import RNA
random.seed(int(sys.argv[1])); tries = int(sys.argv[2])
rc = lambda s: s[::-1].translate(str.maketrans("ACGU", "UGCA"))
T = open("../data/p68_V1.ss").read().strip()
core = "CCCCGCGUCGUGGGGGUGGGGGCCUAGCCCACCGCCCCGGCCCCACGCUAGCGGGAAACGCACGGAAUCCGUGCGAUCCCGCUGGCCCCGAGCGCCCAAAGGGCGCCGGGGGGGCAAACACGAUGCGGGC"[1:-1]
lib = collections.defaultdict(dict)
for l in open("../results/p68_hairpins.txt"):
    g, w = l.split(); g = int(g); h = w[1:-1]
    if g < 60 or w[0] != "A" or w[-1] != "A": continue
    if rc(h[:3]) != h[10:] : continue                       # three Watson-Crick pairs outside
    e = round(RNA.eval_structure_simple(w, ".((((....).))).") * 100)
    lib[min(h[:3], rc(h[:3]))][h] = (e, g)
for c in sorted(lib, key=lambda c: min(lib[c].values())):
    b = sorted(lib[c].items(), key=lambda x: (x[1][0], -x[1][1]))[:3]; print(c, len(lib[c]), b)
classes = sorted(lib, key=lambda c: min(lib[c].values()))[:int(sys.argv[3]) if len(sys.argv) > 3 else 8]
pool = {c: sorted(lib[c].items(), key=lambda x: (x[1][0], -x[1][1]))[:40] for c in classes}
words = []
for _ in range(tries):
    order = random.sample(classes, 4); cuts = sorted(random.sample(range(1, 11), 3)); seq = []
    for i in range(11): seq.append(random.choice(pool[order[sum(i >= c for c in cuts)]])[0])
    words.append("A".join(seq[:6]) + "A" + core + "A" + "A".join(seq[6:]))
assert all(len(w) == len(T) for w in words)
res = []
for w in words:
    fc = RNA.fold_compound(w); s, e = fc.mfe(); res.append((round((e - fc.eval_structure(T)) * 100), w))
res.sort(reverse=True)
print([r[0] for r in res[:20]]); print(res[0][1]); open("../results/p68_layout_best.txt", "w").write("\n".join(f"{a} {w}" for a, w in res[:50]) + "\n")
