"""Classification of all 100 puzzles in both versions: unique MFE, ViennaRNA 2 (Turner 2004, -d2, 37 C).   Author: Pomirleanu Vlad-Andrei
   classify.py design SECONDS     designs for puzzles without a unique-MFE word so far (writes designs/classification.tsv)
   classify.py table              results/classification.tsv and counts; every word is checked with the standalone RNAfold and RNAsubopt 2.6.4,
                                  every impossible puzzle has a certificate in results/eterna100 (checked by check_certificates.py)"""
import csv, os, re, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); B = f"{R}/third_party/vienna-2.6.4/bin"; rows = list(csv.DictReader(open(f"{R}/data/eterna100_puzzles.tsv"), delimiter="\t")); W = f"{R}/designs/classification.tsv"
def unique(w, t):
    if len(w) != len(t) or set(w) - set("ACGU"): return None
    f = subprocess.run([f"{B}/RNAfold", "-T", "37.0", "-d2", "--noPS"], input=w + "\n", capture_output=True, text=True, check=True).stdout.split("\n")[1]
    if f.split()[0] != t: return None
    x = [l.split() for l in subprocess.run([f"{B}/RNAsubopt", "-T", "37.0", "-d2", "-e", "0.6", "-s"], input=w + "\n", capture_output=True, text=True, check=True).stdout.split("\n")[1:] if l]
    e = [round(float(a[1]) * 100) for a in x]; return None if len(e) > 1 and e[1] == e[0] or x[0][0] != t else (e[1] - e[0] if len(e) > 1 else 61)
own = {}
if os.path.exists(W):
    for r in csv.DictReader(open(W), delimiter="\t"): own[r["structure"]] = r["word"]
for f, k, v in (("p68.txt", "68", "V1"), ("p90_V2.txt", "90", "V2"), ("p99_V2.txt", "99", "V2"), ("p100_V2.txt", "100", "V2")): own.setdefault(next(r for r in rows if r["Puzzle #"] == k)[f"Secondary Structure {v}"], open(f"{R}/designs/{f}").read().split()[0])
ref = {v: {r["id"]: r["motifs"].split(",")[0] for r in csv.DictReader(open(f"{R}/results/eterna100/{v}/structures.tsv"), delimiter="\t") if int(r["stage"]) > 0} for v in ("V1", "V2")}
for d in sorted(os.listdir(f"{R}/results/eterna100/extra")) if os.path.isdir(f"{R}/results/eterna100/extra") else []:   # larger motifs for single puzzles
    m = re.fullmatch(r"p(\d+)_(V\d)", d)
    if m:
        for r in csv.DictReader(open(f"{R}/results/eterna100/extra/{d}/structures.tsv"), delimiter="\t"):
            if int(r["stage"]) > 0: ref[m.group(2)].setdefault(m.group(1), r["motifs"].split(",")[0] + "x")
def status(r, v):
    k, t = r["Puzzle #"], r[f"Secondary Structure {v}"]; s = []
    for c in ("V1", "V2"):
        if r[f"Secondary Structure {c}"] == t:
            for p in ("Vienna2", "Vienna1"): s.append((f"dataset sample {c}/{p}", (r[f"Sample Solution ({c}/{p})"] or "").strip()))
    if t in own: s.append(("our design", own[t]))
    for src, w in s:
        g = unique(w, t)
        if g: return "designable", src, g, w
    return ("impossible", f"motif {ref[v][k].rstrip(chr(120))} in results/eterna100/" + (f"extra/p{k}_{v}" if ref[v][k].endswith("x") else v), "", "") if k in ref[v] else ("open", "", "", "")
if sys.argv[1] == "design":
    secs = sys.argv[2]; new = {}
    for v in ("V1", "V2"):
        for r in rows:
            t = r[f"Secondary Structure {v}"]
            if t in new or status(r, v)[0] != "open" or (r["Puzzle #"], v) == ("100", "V1"): continue
            smp = next((x for p in ("Vienna2", "Vienna1") for x in [(r[f"Sample Solution ({v}/{p})"] or "").strip()] if len(x) == len(t) and not set(x) - set("ACGU")), None); got = None
            for seed in (1, 2, 3):
                runs = [["./design", t, secs, str(seed), "-start", smp, "-T", "15", "-cool", ".999", "-rt", "25", "-stop", "10"]] if smp else []; runs += [["../methods/outside_in_beam/outside_in_beam", "anneal", t, "-t", secs, "-r", str(seed)], ["../methods/outside_in_beam/outside_in_beam", "seed", t, "-t", secs, "-r", str(seed)]]
                for c in runs:
                    x = subprocess.run(["lockf", "-k", "/tmp/bio-works-heavy.lock", *c], capture_output=True, text=True, cwd=f"{R}/tools").stdout
                    for w in re.findall(r"\b[ACGU]{%d}\b" % len(t), x)[::-1][:2]:
                        if unique(w, t): got = w; break
                    if got: break
                if got: break
            print(r["Puzzle #"], v, len(t), "designed" if got else "NOT FOUND", c[0].split("/")[-1], flush=True)
            if got: new[t] = got; own[t] = got
            with open(W, "w") as f: f.write("structure\tword\n"); [f.write(f"{a}\t{b}\n") for a, b in own.items()]
else:
    with open(f"{R}/results/classification.tsv", "w") as f:
        f.write("puzzle\tname\tversion\tlength\tstatus\tgap_dcal\tevidence\tword\n")
        for v in ("V1", "V2"):
            c = {}; src = {}
            for r in rows: s, e, g, w = status(r, v); c.setdefault(s, []).append(int(r["Puzzle #"])); src[e.split()[0] if s == "designable" else s] = src.get(e.split()[0] if s == "designable" else s, 0) + 1; f.write("\t".join(map(str, (r["Puzzle #"], r["Puzzle Name"], v, len(r[f"Secondary Structure {v}"]), s, g, e, w))) + "\n")
            print(v, {k: len(x) for k, x in c.items()}, "| impossible:", c.get("impossible", []), "| open:", c.get("open", []), "| sources:", src)
