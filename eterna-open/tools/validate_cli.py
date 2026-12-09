"""Validation of all designs with standalone ViennaRNA programs (2.6.4, built from the official tarball).   Author: Pomirleanu Vlad-Andrei
Called by validate_cli.sh.  Programs: RNAfold, RNAsubopt, RNAeval of third_party/vienna-2.6.4 (stock), and the same release with MAXLOOP = 400
(third_party/vienna-2.6.4-maxloop400, not stock) for the question without the cap of 30.
Writes results/cli/designs.tsv, results/cli/leaves.tsv and results/cli/summary.txt."""
import csv, math, os, random, re, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STOCK, UNCAP = (os.path.join(ROOT, "third_party", d, "bin") for d in ("vienna-2.6.4", "vienna-2.6.4-maxloop400"))
KT = (37.0 + 273.15) * 1.98717 / 1000.0
OUT = os.path.join(ROOT, "results", "cli"); os.makedirs(OUT, exist_ok=True)
EN = re.compile(r"^([.()]+)\s+\(\s*(-?[\d.]+)\)", re.M)

def run(prog, args, text, cwd=None):
    return subprocess.run([prog, *args], input=text, capture_output=True, text=True, check=True, cwd=cwd).stdout
def fold(b, w):
    m = EN.search(run(f"{b}/RNAfold", ["-T", "37.0", "-d2", "--noPS"], w + "\n")); return m.group(1), float(m.group(2))
def ensemble(b, w, t):
    with tempfile.TemporaryDirectory() as d:
        text = run(f"{b}/RNAfold", ["-p", "-T", "37.0", "-d2", "--bppmThreshold=0"], ">x\n" + w + "\n", d)
        noPS = run(f"{b}/RNAfold", ["-p", "-T", "37.0", "-d2", "--noPS"], w + "\n", d)
        dp = open(os.path.join(d, "x_dp.ps")).read()
    g = float(re.search(r"\[\s*(-?[\d.]+)\]", noPS).group(1)); f = float(re.search(r"frequency of mfe structure in ensemble ([\d.eE+-]+)", noPS).group(1))
    P = {}
    for m in re.finditer(r"^(\d+) (\d+) ([\d.eE+-]+) ubox$", dp, re.M): P[int(m.group(1)) - 1, int(m.group(2)) - 1] = float(m.group(3)) ** 2
    n, st, pt = len(w), [], [-1] * len(w)
    for i, c in enumerate(t):
        if c == "(": st.append(i)
        elif c == ")": j = st.pop(); pt[i], pt[j] = j, i
    paired = [0.0] * n
    for (i, j), p in P.items(): paired[i] += p; paired[j] += p
    good = sum(1 - paired[i] if pt[i] < 0 else P.get((min(i, pt[i]), max(i, pt[i])), 0.0) for i in range(n))
    return g, f, 1 - good / n
def subopt(b, w, t, e="1.0"):
    """energies within e of the MFE (stream, sorted output): MFE, second energy value, number of optima, is t an optimum, number within e"""
    p = subprocess.Popen([f"{b}/RNAsubopt", "-T", "37.0", "-d2", "-e", e, "-s"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    p.stdin.write(w + "\n"); p.stdin.close(); p.stdout.readline(); cnt = ties = 0; mfe = second = None; hit = False; other = None
    for l in p.stdout:
        s, x = l.split(); x = round(float(x) * 100); cnt += 1
        if mfe is None: mfe = x
        if x == mfe: ties += 1; hit |= s == t
        if s != t and other is None: other = x
        if x > mfe and second is None: second = x
    assert p.wait() == 0
    return mfe, second, ties, hit, cnt, other
def evaluate(b, w, t): return round(float(EN.search(run(f"{b}/RNAeval", ["-T", "37.0", "-d2"], f"{w}\n{t}\n")).group(2)) * 100)

rows = {r["Puzzle #"]: r for r in csv.DictReader(open(f"{ROOT}/data/eterna100_puzzles.tsv"), delimiter="\t")}
lines = lambda f: open(f"{ROOT}/designs/{f}").read().split()
ss = lambda k, v: rows[k][f"Secondary Structure {v}"]; smp = lambda k, v: rows[k][f"Sample Solution ({v}/Vienna2)"]
J = [(f"68 design {i+1}", "68", "V1", w, "unique", "unique") for i, w in enumerate(lines("p68.txt"))]
J += [("68 dataset sample V1", "68", "V1", smp("68", "V1"), "tie", None), ("68 dataset sample V2", "68", "V2", smp("68", "V2"), "tie", None)]
J += [("100-V2 design 1", "100", "V2", lines("p100_V2.txt")[0], "unique", "unique"), ("100-V2 design 2", "100", "V2", lines("p100_V2.txt")[1], "unique", "no")]
for k in ("90", "99"): J += [(f"{k}-V2 design {i+1}", k, "V2", w, "unique", None) for i, w in enumerate(lines(f"p{k}_V2.txt"))] + [(f"{k}-V2 dataset sample", k, "V2", smp(k, "V2").strip(), "tie", None)]
J += [("100-V1 tied word", "100", "V1", lines("p100_V1_tied.txt")[0], "tie", None)]
J += [("97-V2 dataset sample", "97", "V2", smp("97", "V2"), "unique", None), ("91-V2 dataset sample", "91", "V2", smp("91", "V2"), "unique", None)]
log = open(f"{OUT}/summary.txt", "w"); bad = 0
def say(s): print(s); log.write(s + "\n"); log.flush()
for b, n in ((STOCK, "stock"), (UNCAP, "MAXLOOP 400")): say(f"{n}: " + run(f"{b}/RNAfold", ["--version"], "").strip() + ", " + run(f"{b}/RNAsubopt", ["--version"], "").strip() + f"  ({os.path.relpath(b, ROOT)})")
def status(b, w, t, e="1.0"):
    mfe, second, ties, hit, cnt, other = subopt(b, w, t, e); fs, fe = fold(b, w)
    assert round(fe * 100) == mfe, "RNAfold and RNAsubopt disagree"
    return ("unique" if hit and ties == 1 else "tie" if hit else "no"), mfe, second, ties, cnt, fs == t
with open(f"{OUT}/designs.tsv", "w") as f:
    f.write("name\tlength\tstatus\tmfe\tsecond_energy\tgap\toptima\trnafold_prints_target\tstructures_within_1.0\tensemble_energy\tP_mfe_structure\tP_target\tNED_target\tstatus_without_cap\tgap_without_cap\tsequence\ttarget\n")
    for name, k, v, w, want, wantU in J:
        t = ss(k, v); st, mfe, sec, ties, cnt, pr = status(STOCK, w, t); g, freq, ned = ensemble(STOCK, w, t); et = evaluate(STOCK, w, t)
        pt = math.exp((g - et / 100) / KT); gap = 0 if ties > 1 else sec - mfe; su, mu, su2, tu, _, _ = status(UNCAP, w, t, "0.5"); gu = 0 if tu > 1 else (su2 - mu if su2 is not None else None)
        ok = st == want and (wantU is None or su == wantU); bad += not ok
        f.write("\t".join(map(str, (name, len(w), st, mfe / 100, sec / 100, gap / 100, ties, pr, cnt, g, freq, f"{pt:.4g}", f"{ned:.4f}", su, "" if su == "no" or gu is None else gu / 100, w, t))) + "\n")
        say(f"{name:22s} n={len(w)} {st:6s} MFE {mfe/100:8.2f} next {sec/100:8.2f} gap {gap/100:.2f} optima {ties:3d} RNAfold prints target: {str(pr):5s} within 1.0: {cnt:8d} G_ens {g:8.2f} P(MFE) {freq:.3g} P(target) {pt:.3g} NED {ned:.4f} | no cap: {su}{'' if su == 'no' else f' gap {gu/100:.2f}' if gu is not None else ' gap > 0.50'} | {'as expected' if ok else 'UNEXPECTED'}")

# ---- end-to-end test of the refutation trees: full-length words that reach sampled leaves ----
PAIRS = ["AU", "UA", "CG", "GC", "GU", "UG"]; rng = random.Random(11); res = []
def table(s):
    st, p = [], [-1] * len(s)
    for i, c in enumerate(s):
        if c in "([": st.append(i)
        elif c in ")]": j = st.pop(); p[i], p[j] = j, i
    return p
def leaves(k, base, want):
    T = ss(k, "V1"); tp = table(T); L = open(f"{ROOT}/results/p{k}_V1.tree").read().split("\n"); mot = L[0].split()[1]; nt = int(L[1].split()[1]); tree = L[2:2 + nt]; riv = [x for x in L[3 + nt:] if x]
    root = mot[0] == "R"; mot = mot.lstrip("R"); mp = table(mot)
    def embed(pos):
        s = []
        for c in mot:
            if pos >= len(T): return None
            if c == "[":
                if tp[pos] <= pos: return None
                s.append(pos); pos = tp[pos]
            elif c == "]": s.append(pos); pos += 1
            elif T[pos] != c: return None
            else: s.append(pos); pos += 1
        return s
    S = next(x for x in map(embed, [0] if root else range(len(T))) if x); at = 0; all_ = []
    def walk(dec):
        nonlocal at
        kind, x = tree[at].split(); x = int(x); at += 1
        if kind == "L": all_.append((dec, x)); return
        for c in (PAIRS if mp[x] >= 0 else "ACGU"): walk({**dec, x: c})
    walk({}); pick = all_ if len(all_) <= want else rng.sample(all_, want)
    for q, (dec, r) in enumerate(pick):
        w = list(base) if base and q % 2 == 0 else [None] * len(T)
        if w[0] is None:
            for i in range(len(T)):
                if tp[i] < 0: w[i] = rng.choice("AAACGU")
                elif tp[i] > i: w[i], w[tp[i]] = rng.choice(PAIRS[2:4] * 3 + PAIRS)
        for x, c in dec.items():
            w[S[x]] = c[0]
            if len(c) == 2: w[S[mp[x]]] = c[1]
        pt, rp = list(tp), table(riv[r])
        for s in S: pt[s] = -1
        for i, s in enumerate(S):
            if rp[i] >= 0: pt[s] = S[rp[i]]
        R = "".join("." if x < 0 else "(" if x > i else ")" for i, x in enumerate(pt)); w = "".join(w)
        et, er = evaluate(STOCK, w, T), evaluate(STOCK, w, R); s, e = fold(STOCK, w); e = round(e * 100)
        ok = er <= et and e <= er and (k != "97" or er < et); res.append((k, q, r, et, er, e, s == T, ok))
tied = lines("p100_V1_tied.txt")[0]; leaves("97", None, 6); leaves("100", tied, 20)
with open(f"{OUT}/leaves.tsv", "w") as f:
    f.write("puzzle\tsample\trival\tE_target\tE_rival\tRNAfold_MFE\tRNAfold_prints_target\tok\n")
    for r in res: f.write("\t".join(map(str, r)) + "\n"); bad += not r[-1]
for k in ("97", "100"):
    x = [r for r in res if r[0] == k]; say(f"refutation tree of {k}-V1: {len(x)} leaves sampled; E(rival) <= E(target) and MFE <= E(rival) by RNAeval/RNAfold in {sum(r[-1] for r in x)}; smallest E(target) - E(rival): {min(r[3]-r[4] for r in x)/100:.2f} kcal/mol")
say("ALL AS EXPECTED" if not bad else f"{bad} UNEXPECTED RESULTS"); sys.exit(bad != 0)
