"""Tables of the ArchiveII benchmark from results/archiveII (archive_run.sh).   Author: Pomirleanu Vlad-Andrei
Writes results/archiveII/summary.tsv, results/archiveII/summary.md and results/archiveII/new_motifs.tsv (refuted motifs of stage 2 with examples)."""
import collections, csv, os, re, statistics as st
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); O = f"{R}/results/archiveII"; S = list(csv.DictReader(open(f"{R}/data/archiveII/structures.tsv"), delimiter="\t")); FAM = [("tRNA", "tRNA"), ("5s", "5S rRNA"), ("srp", "SRP"), ("RNaseP", "RNaseP"), ("tmRNA", "tmRNA"), ("grp1", "Group I intron"), ("grp2", "Group II intron"), ("telomerase", "telomerase"), ("16s", "16S rRNA"), ("23s", "23S rRNA")]
PUB = {"tRNA": (175, 1), "5s": (643, 23), "srp": (661, 261), "RNaseP": (396, 99), "tmRNA": (348, 46), "grp1": (93, 46), "grp2": (11, 0), "telomerase": (37, 4), "16s": (22, 22), "23s": (5, 5)}   # arXiv 2402.17206v4, Table 3
def canon(m):
    """the same motif can be read from every boundary pair; smallest of these strings"""
    if m[0] == "R": return m
    n, stk, p = len(m), [], [0] * len(m)
    for i, c in enumerate(m):
        if c in "([": stk.append(i)
        else:
            if c in ")]": j = stk.pop(); p[i], p[j] = j, i
            else: p[i] = -1
    out = [m]
    for k in range(n - 1):
        if m[k] == "[":
            o = [(k + 1 + t) % n for t in range(n)]; at = {x: t for t, x in enumerate(o)}; s = ""
            for t, x in enumerate(o):
                q = p[x]; leaf = q >= 0 and {x, q} == {0, n - 1} or m[x] in "[]" and x not in (k, k + 1); s += "." if q < 0 else ("[" if at[q] > t else "]") if leaf else ("(" if at[q] > t else ")")
            out.append(s)
    return min(out)
rows, allm, tot, new = [], {}, collections.Counter(), []; uc = set(); L_all, V_all = [], []; und = 0
for f, name in FAM:
    s = [x for x in S if re.fullmatch(f + r"\d+", x["id"])]; cl = collections.Counter(x["class"] for x in s); M = {m["id"]: m for m in csv.DictReader(open(f"{O}/{f}/motifs.tsv"), delimiter="\t")}; T = list(csv.DictReader(open(f"{O}/{f}/structures.tsv"), delimiter="\t")); g = collections.Counter(int(t["stage"]) for t in T); chk = open(f"{O}/{f}.check").read(); log = open(f"{O}/{f}.log").read(); C = {c["motif"]: c for c in csv.DictReader(open(f"{O}/{f}/check.tsv"), delimiter="\t")}
    ref = [m for m in M.values() if m["status"] == "refuted"]; lv = [int(m["leaves"]) for m in ref]; rv = [int(m["rivals"]) for m in ref]; L_all += lv; V_all += rv; can = {canon(m["motif"]) for m in ref}; uc |= can; un = sum(m["status"] == "undecided" for m in M.values()); und += un; t1, t2 = map(int, re.search(r"stage 1 (\d+) s, total (\d+) s", log).groups()); cpu = sum(float(m["seconds"]) for m in M.values())
    seqs = {x["id"]: int(x["sequences"]) for x in s}; ns = sum(seqs[t["id"]] for t in T if int(t["stage"]) > 0)
    rows.append((name, len(s), len(s) - cl["ok"], cl["ok"], g[1], g[2], g[3], g[1] + g[2] + g[3], ns, len(M), len(ref), len(can), un, st.median(lv) if lv else 0, max(lv, default=0), st.median(rv) if rv else 0, max(rv, default=0), t1, t2, round(cpu), "yes" if "ALL VALID" in chk else "NO", PUB[f][1])); tot.update(a=len(s), b=len(s) - cl["ok"], c=cl["ok"], g1=g[1], g2=g[2], g3=g[3], ns=ns, M=len(M), r=len(ref), t1=t1, t2=t2, cpu=round(cpu), pub=PUB[f][1])
    byid = {x["id"]: x for x in s}; ex = collections.defaultdict(list)
    for t in T:
        if int(t["stage"]) > 1:
            for m in t["motifs"].split(","): ex[m].append(t["id"])
    for m, ids in ex.items(): q = M[m]; new.append((name, f, m, int(q["loops"]), int(q["junction"]), q["leaves"], q["rivals"], C[m]["largest_value"], len(ids), sum(seqs[i] for i in ids), byid[ids[0]]["example"], ids[0], q["motif"]))
H = "family structures outside_model tested stage1 stage2_4to5_loops stage2_junction refuted sequences_with_refuted_structure motifs_tested motifs_refuted motifs_refuted_up_to_rotation motifs_undecided median_leaves max_leaves median_rivals max_rivals seconds_stage1 seconds_total cpu_seconds independent_check published_FastMotif".split()
rows.append(("total", tot["a"], tot["b"], tot["c"], tot["g1"], tot["g2"], tot["g3"], tot["g1"] + tot["g2"] + tot["g3"], tot["ns"], tot["M"], tot["r"], len(uc), und, st.median(L_all), max(L_all), st.median(V_all), max(V_all), tot["t1"], tot["t2"], tot["cpu"], "yes" if all(r[20] == "yes" for r in rows) else "NO", tot["pub"]))
with open(f"{O}/summary.tsv", "w") as f: f.write("\t".join(H) + "\n"); [f.write("\t".join(map(str, r)) + "\n") for r in rows]
new.sort(key=lambda r: (r[1], -r[8]))
with open(f"{O}/new_motifs.tsv", "w") as f: f.write("family\tkey\tmotif_id\tloops\tjunction\tleaves\trivals\tlargest_value\tstructures\tsequences\texample\texample_id\tmotif\n"); [f.write("\t".join(map(str, r)) + "\n") for r in new]
md = "| Family | Distinct structures | Outside the model | Tested | Stage 1 (≤ 3 loops) | Stage 2: 4–5 loops | Stage 2: junctions | Refuted | Minimal motifs (up to rotation) | Leaves median / max | Rivals median / max | Time stage 1 / total (s) | Checked | Published (FastMotif) |\n|---|---|---|---|---|---|---|---|---|---|---|---|---|---|\n" + "".join(f"| {r[0]} | {r[1]} | {r[2]} | {r[3]} | {r[4]} | {r[5]} | {r[6]} | **{r[7]}** | {r[10]} ({r[11]}) | {r[13]:g} / {r[14]} | {r[15]:g} / {r[16]} | {r[17]} / {r[18]} | {r[20]} | {r[21]} |\n" for r in rows)
open(f"{O}/summary.md", "w").write(md); print(md); print(len(new), "entries in new_motifs.tsv")
