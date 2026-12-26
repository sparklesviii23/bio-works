"""Energy-shifted partition function (fast.hpp) against the ViennaRNA library on all words with at least 300 nt of results/classification.tsv and on the
dataset samples of #90 and #99.   Author: Pomirleanu Vlad-Andrei
Two details of ViennaRNA's partition function differ from its own MFE energies: it smooths dangling ends (switched off here with pf_smooth = 0), and it does not
round the logarithmic term of hairpin loops with more than 30 sites (loops/hairpin.h, exp_E_Hairpin).  The second one changes the energy of such a loop by less
than 0.01 kcal/mol; words whose MFE structure has such a loop may differ by that much, all others by 0.002."""
import csv, re, subprocess
import RNA
W = [r["word"] for r in csv.DictReader(open("../results/classification.tsv"), delimiter="\t") if len(r["word"]) >= 300]
W += [x for r in csv.DictReader(open("../data/eterna100_puzzles.tsv"), delimiter="\t") if r["Puzzle #"] in ("90", "99") for k in r if k.startswith("Sample") for x in [(r[k] or "").strip()] if x and not set(x) - set("ACGU")]
W = sorted(set(W)); o = [l.split() for l in subprocess.run(["./partition_test"], input="\n".join(W) + "\n", capture_output=True, text=True, check=True).stdout.splitlines()]; assert len(o) == len(W); bad = long = 0; worst = [0.0, 0.0]; low = 0.0
for w, (e, g) in zip(W, o):
    md = RNA.md(); md.pf_smooth = 0; fc = RNA.fold_compound(w, md); s, mfe = fc.mfe(); fc.exp_params_rescale(mfe); d = abs(fc.pf()[1] - float(g)); big = any(len(x) > 30 for x in re.findall(r"\((\.+)\)", s))
    long += big; worst[big] = max(worst[big], d); low = min(low, mfe); bad += d > (1e-2 if big else 2e-3) or round(mfe * 100) != int(e)
print(f"{len(W)} words of {min(map(len, W))} to {max(map(len, W))} nt, MFE down to {low:.1f} kcal/mol: {bad} mismatches; largest difference of the ensemble energy {worst[0]:.1e} kcal/mol, with a hairpin loop of more than 30 sites ({long} words) {worst[1]:.1e}"); raise SystemExit(bad != 0)
