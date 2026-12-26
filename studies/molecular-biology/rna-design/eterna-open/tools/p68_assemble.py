"""Puzzle 68: words from ../results/p68_assignments.txt with several central domains.   Author: Pomirleanu Vlad-Andrei"""
import sys
cores = [open(f"../data/p68_sample_{v}.seq").read().strip()[84:212] for v in ("V1", "V2")] + [l.strip() for l in open("../data/p68_cores.txt")]
for l in list(open("../results/p68_assignments.txt"))[:int(sys.argv[1])]:
    h = l.split()[1:]
    for c in cores: print("A".join(h[:6]) + "A" + c + "A" + "A".join(h[6:]))
