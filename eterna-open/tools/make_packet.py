"""PAPER_DATA_PACKET.md: text from tools/packet_text.md, tables from the result files.      Author: Pomirleanu Vlad-Andrei"""
import collections, csv, os, re, statistics as st
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); rd = lambda f: open(f"{R}/{f}").read(); tsv = lambda f: list(csv.DictReader(open(f"{R}/{f}"), delimiter="\t")); out = []; P = out.append
# 1. classification
C = tsv("results/classification.tsv"); P("## T1. Classification of all puzzles\n"); P("| Version | Designable | of these by a dataset sample | of these by a word of this project | Impossible | Open |\n|---|---|---|---|---|---|")
for v in ("V1", "V2"):
    q = [r for r in C if r["version"] == v]; d = [r for r in q if r["status"] == "designable"]; o = [r for r in d if r["evidence"] == "our design"]; P(f"| {v} | {len(d)} | {len(d) - len(o)} | {len(o)}: {', '.join('#' + r['puzzle'] for r in o)} | {sum(r['status'] == 'impossible' for r in q)}: {', '.join('#' + r['puzzle'] for r in q if r['status'] == 'impossible')} | {sum(r['status'] == 'open' for r in q)}: {', '.join('#' + r['puzzle'] for r in q if r['status'] == 'open') or '-'} |")
# 2. CLI
D = tsv("results/cli/designs.tsv"); P("\n## T2. Words, checked with RNAfold and RNAsubopt 2.6.4\n"); P("| Word | nt | Status | MFE | Next energy | Gap | Optima | RNAfold prints target | Structures within 1.0 | Ensemble energy | P(MFE structure) | P(target) | NED of target | Without the cap |\n|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
for r in D: P(f"| {r['name']} | {r['length']} | {r['status']} | {float(r['mfe']):.2f} | {float(r['second_energy']):.2f} | {float(r['gap']):.2f} | {r['optima']} | {r['rnafold_prints_target']} | {r['structures_within_1.0']} | {float(r['ensemble_energy']):.2f} | {float(r['P_mfe_structure']):.3g} | {r['P_target']} | {r['NED_target']} | {r['status_without_cap']}{', gap ' + format(float(r['gap_without_cap']), '.2f') if r['gap_without_cap'] else ''} |")
P("\n### Sequences and targets\n\n```")
for r in D: P(f">{r['name']}\n{r['sequence']}\n{r['target']}")
P("```\n\n```\n" + rd("results/cli/summary.txt").strip().split("\n")[-3] + "\n" + "\n".join(rd("results/cli/summary.txt").strip().split("\n")[-2:]) + "\n```")
# 3. Lean
L = rd("formal/verify_all.log"); B = dict(re.findall(r"built (Motif\.\w+) \((.*?)\)", L)); Y = dict(re.findall(r"replayed (Motif\.\w+) \((.*?)\)", L)); G = {a: b for a, b in re.findall(r"^   (\w+) leaves (.*)$", L, re.M)}; P("\n## T3. Lean certificates\n"); P("| Module | Theorem | Leaves, rivals | Build | Replay (leanchecker) |\n|---|---|---|---|---|")
for m in ("Decomposition", "MotifSoundness", "P78V1", "P91V1", "P97V1", "P100V1", "P87V2", "NatTRNA", "Nat5S", "NatSRP"):
    src = rd(f"formal/Motif/{m}.lean"); th = {"Decomposition": "sumv_arcs, evalF_map, cap_plug", "MotifSoundness": "place_energy, exists_rival, never_mfe, never_unique"}.get(m) or ", ".join(re.findall(r"theorem ((?:motif|target)_never_\w+)", src)); P(f"| `Motif.{m}` | `{th.replace(', ', '`, `')}` | {'leaves ' + G[m] if m in G else '-'} | {B.get('Motif.' + m, '?')} | {Y.get('Motif.' + m, '?')} |")
P("\n" + re.search(r"\d+ theorems, only.*", L).group(0) + ". Log: `formal/verify_all.log` (" + L.split("\n")[0].strip("= ") + ").")
# 4. ablation
A = tsv("results/ablation.tsv"); P("\n## T4. Ablation of the design method\n"); P("| Puzzle | Method | Successes | Best margin over all seeds | Median margin | Median time to success (s) |\n|---|---|---|---|---|---|"); g = collections.OrderedDict()
for r in A: g.setdefault((r["puzzle"] + "-" + r["version"], r["method"]), []).append(r)
for (k, m), q in g.items(): ok = [r for r in q if r["confirmed"] == "True"]; P(f"| #{k} | {m} | {len(ok)}/{len(q)} | {max(int(r['best_margin']) for r in q)} | {st.median(int(r['best_margin']) for r in q):g} | {format(st.median(int(r['seconds']) for r in ok), 'g') if ok else '-'} |")
# 5. joint bounds
P("\n## T5. Joint bounds\n"); P("| Letter combinations maximized jointly | Refuted within 20 s | with one leaf | Leaves, sum over the motifs refuted with every limit | largest tree | CPU time for all motifs (s) |\n|---|---|---|---|---|---|")
for m in re.finditer(r"joint limit +(\d+): (\d+) of (\d+) refuted within 20 s \((\d+) with one leaf\); on the (\d+) motifs refuted with every limit: leaves median (\d+), max (\d+), sum (\d+); CPU time for all motifs (\d+) s", rd("results/joint_ablation.txt")): P(f"| {'1 (terms with the same letters only)' if m[1] == '1' else int(m[1])} | {m[2]} of {m[3]} | {m[4]} | {int(m[8]):,} ({m[5]} motifs) | {int(m[7]):,} | {m[9]} |")
# 6. ArchiveII
P("\n## T6. ArchiveII\n"); P(rd("results/archiveII/summary.md")); N = tsv("results/archiveII/new_motifs.tsv"); P("Minimal motifs refuted in stage 2:\n\n| Family | Motif (`[]`: boundary pair, R: with the exterior loop) | Loops | Leaves | Rivals | Largest E(rival) − E(target), dcal/mol | Structures | Sequences | Example |\n|---|---|---|---|---|---|---|---|---|")
for r in N: P(f"| {r['family']} | `{r['motif']}` | {r['loops']}{' (junction)' if r['junction'] == '1' else ''} | {r['leaves']} | {r['rivals']} | {r['largest_value']} | {r['structures']} | {r['sequences']} | {r['example'].replace('.ct', '')} |")
# 7. natural examples
P("\n## T7. Natural RNAs\n"); RAW = [l for l in rd("data/archiveII/archiveii.raw.txt").split("\n") if l]
for k, mod, n, title in (("nat_tRNA", "NatTRNA", "tRNA_tdbR00000399-Aedes_albopictus-7160-Ser-GCU", "Mitochondrial tRNA-Ser(GCU), *Aedes albopictus*"), ("nat_5S", "Nat5S", "5s_Lactococcus-lactis-2", "5S rRNA, *Lactococcus lactis*"), ("nat_SRP", "NatSRP", "srp_Clos.kluy._CP000673", "SRP RNA, *Clostridium kluyveri*")):
    q = next(i for i in range(0, len(RAW), 3) if n in RAW[i]); T = rd(f"data/{k}.ss").strip(); c = rd(f"results/{k}.tree").split("\n"); ck = rd(f"results/{k}_treecheck.txt"); assert re.sub(r"[^.()]", ".", RAW[q + 2]) == T
    P(f"**{title}** (`{n}`, {len(T)} nt). Motif `{c[0].split()[1]}`, at sites {re.search(r'at sites (.*)', ck).group(1)}; {re.search(r'leaves (.*)', ck).group(0)}. Theorems `{'`, `'.join(re.findall(r'theorem ((?:motif|target)_never_.*?) ', rd(f'formal/Motif/{mod}.lean')))}`.\n\n```\n{RAW[q + 1]}\n{T}\n```\n")
sec = dict(re.findall(r"## (T\d)\. [^\n]*\n(.*?)(?=\n## T\d\.|\Z)", "\n".join(out), re.S)); text = rd("tools/packet_text.md")
for k, v in sec.items(): assert f"<<{k}>>" in text, k; text = text.replace(f"<<{k}>>", v.strip())
assert "<<T" not in text; open(f"{R}/PAPER_DATA_PACKET.md", "w").write(text); print("wrote PAPER_DATA_PACKET.md:", len(text.split("\n")), "lines")
