#!/usr/bin/env python3
"""Theorem M3 (computational part 1): the refuting motifs of the 22 impossible Eterna100 targets (../eterna-open) under
modified alphabets.  For every rival of a certificate, the exact maximum of E(rival) - E(motif) over all words of the
alphabet (tools/motif_mod).  A maximum <= 0 for some rival keeps the motif, and every target containing it, refuted.
Author: Pomirleanu Vlad-Andrei"""
import os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
EO = os.path.join(HERE, "..", "..", "eterna-open", "results", "eterna100")
IMPOSSIBLE = [(50, "V1", 4886), (52, "V1", 1945), (57, "V1", 2043), (60, "V1", 2097), (61, "V1", 36540), (67, "V1", 591),
              (72, "V1", 632), (78, "V1", 2385), (80, "V1", 673), (81, "V1", 2434), (86, "V1", 715), (87, "V1", 2647),
              (88, "V1", 2655), (90, "V1", 740), (91, "V1", 769), (92, "V1", 36540), (96, "V1", 816), (97, "V1", 9917),
              (99, "V1", 863), (100, "V1", 42424), (72, "V2", 631), (87, "V2", 105)]
ALPHABETS = [("ACGU", "unmodified"), ("ACGM", "global U->m1Psi"), ("ACGUS", "A, C, G, U, m6A"), ("ACGUI", "A, C, G, U, inosine"),
             ("ACGUPMSI", "all eight letters")]
def cert(version, mid):
    d = os.path.join(EO, "extra", "p87_V2") if (version, mid) == ("V2", 105) else os.path.join(EO, version)
    lines = open(os.path.join(d, "certs", f"{mid}.tree")).read().split("\n")
    motif = lines[0].split()[1]
    k = next(i for i, l in enumerate(lines) if l.startswith("RIVALS"))
    leaves = int(lines[1].split()[1])
    rivals = [l for l in lines[k + 1:] if l.strip()]
    return motif, leaves, rivals
def run(motif, rival, alpha):
    env = dict(os.environ, MODROOT=os.path.join(HERE, ".."))
    r = subprocess.run([os.path.join(HERE, "motif_mod"), motif, rival, alpha], capture_output=True, text=True, env=env, timeout=3600)
    if r.returncode != 0: return None
    return float(r.stdout.split("= ")[1].split()[0])
SUBSETS = {"ACGU": [], "ACGM": [], "ACGUS": ["ACGU"], "ACGUI": ["ACGU"], "ACGUPMSI": ["ACGU", "ACGM", "ACGUS", "ACGUI"]}
def main():
    # Only single-rival certificates (leaves = 1) are re-examined: for a tree certificate the maximum over one rival does
    # not decide anything.  Monotonicity prunes the work: a larger alphabet contains every word of a smaller one, so its
    # maximum for a rival is at least the smaller alphabet's; once a smaller alphabet gives a positive maximum, the larger
    # one is positive too and is reported as a lower bound ("> v") without being run.
    out = ["puzzle\tversion\tmotif\tleaves\talphabet\tmax_diff\tstatus"]
    memo = {}
    for pz, ver, mid in IMPOSSIBLE:
        motif, leaves, rivals = cert(ver, mid)
        if leaves > 1:
            out.append(f"{pz}\t{ver}\t{mid}\t{leaves}\t-\t-\ttree certificate: not re-examined")
            print(out[-1], flush=True); continue
        rival = rivals[0]
        for alpha, label in ALPHABETS:
            lb = [memo[(motif, a)] for a in SUBSETS[alpha] if (motif, a) in memo]
            lb = [v for v in lb if v is not None and v > 0]
            if lb:
                memo[(motif, alpha)] = None
                out.append(f"{pz}\t{ver}\t{mid}\t{leaves}\t{alpha}\t>= {int(max(lb))}\trival no longer sufficient (subalphabet)")
            else:
                if (motif, alpha) not in memo: memo[(motif, alpha)] = run(motif, rival, alpha)
                v = memo[(motif, alpha)]
                st = "not computed" if v is None else ("refuted (single rival)" if v <= 0 else "rival no longer sufficient")
                out.append(f"{pz}\t{ver}\t{mid}\t{leaves}\t{alpha}\t{v if v is None else int(v)}\t{st}")
            print(out[-1], flush=True)
    open(os.path.join(HERE, "..", "data", "m3_motifs.tsv"), "w").write("\n".join(out) + "\n")
if __name__ == "__main__": main()
