"""Readable exports of the result files.      Author: Pomirleanu Vlad-Andrei
   designs/V1_unique_mfe.fasta, designs/V2_unique_mfe.fasta   one word with a unique MFE for each designable target (80 + 98), with the target structure
   results/eterna100_summary.tsv                              counts by version
   results/ablation_summary.tsv                               ablation of the design methods; every row says what was run"""
import collections, csv, os, statistics as st
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); tsv = lambda f: list(csv.DictReader(open(f"{R}/{f}", newline=""), delimiter="\t")); C = tsv("results/classification.tsv"); T = tsv("data/eterna100_puzzles.tsv"); n = {}
for v in ("V1", "V2"):
    q = [r for r in C if r["version"] == v and r["status"] == "designable"]; n[v] = len(q)
    with open(f"{R}/designs/{v}_unique_mfe.fasta", "w") as f:
        for r in q:
            g = int(r["gap_dcal"]); t = T[int(r["puzzle"]) - 1][f"Secondary Structure {v}"].strip(); assert len(t) == len(r["word"]) == int(r["length"]); src = "this study" if r["evidence"] == "our design" else r["evidence"]
            f.write(f">{r['puzzle']}-{v} {r['name']} | {r['length']} nt | gap {'> 0.60' if g > 60 else format(g / 100, '.2f')} kcal/mol | {src}\n{r['word']}\n{t}\n")
with open(f"{R}/results/eterna100_summary.tsv", "w") as f:
    f.write("version\tdesignable\tof_these_dataset_sample\tof_these_this_study\timpossible\topen\timpossible_puzzles\n"); tot = [0] * 5
    for v in ("V1", "V2"):
        q = [r for r in C if r["version"] == v]; d = [r for r in q if r["status"] == "designable"]; o = sum(r["evidence"] == "our design" for r in d); i = [r["puzzle"] for r in q if r["status"] == "impossible"]; x = [len(d), len(d) - o, o, len(i), sum(r["status"] == "open" for r in q)]; tot = [a + b for a, b in zip(tot, x)]; f.write("\t".join(map(str, [v, *x, ",".join(i)])) + "\n")
    f.write("\t".join(map(str, ["total", *tot, ""])) + "\n")
NOTE = {"annealing": "baseline, 180 s", "library annealing": "baseline, 180 s", "outside-in beam": "contracted-core beam search, 180 s", "outside-in beam with restarts": "as before, with restarts, 180 s",
        "forced-arm seeding": "FAILED FIRST VERSION, 180 s: a defect made it fix an easy arm instead of the critical one", "forced-arm seeding (corrected)": "CORRECTED VERSION, 180 s (budget fixed in advance)",
        "annealing, 360 s": "baseline, two independent runs of 180 s, the better one counts", "library annealing, 360 s": "baseline, two independent runs of 180 s, the better one counts", "forced-arm seeding, 360 s": "CORRECTED VERSION, 360 s; this budget was chosen after the result at 180 s was known"}
g = collections.OrderedDict()
for r in tsv("results/ablation.tsv"): g.setdefault((f"#{r['puzzle']}-{r['version']}", r["method"]), []).append(r)
with open(f"{R}/results/ablation_summary.tsv", "w") as f:
    f.write("target\tmethod\tseeds\tsuccesses\tbest_margin_dcal\tmedian_margin_dcal\tmedian_seconds_to_success\twhat_was_run\n")
    for (k, m), q in sorted(g.items(), key=lambda x: int(x[0][0][1:].split("-")[0])):
        ok = [r for r in q if r["confirmed"] == "True"]; f.write("\t".join(map(str, (k, m, len(q), len(ok), max(int(r["best_margin"]) for r in q), format(st.median(int(r["best_margin"]) for r in q), "g"), format(st.median(int(r["seconds"]) for r in ok), "g") if ok else "", NOTE[m]))) + "\n")
print(f"designs exported: {n['V1']} for V1, {n['V2']} for V2; counts and ablation table written")
