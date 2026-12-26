#!/bin/sh
# All designs against the standalone ViennaRNA programs and against eterna-validator.  Output: ../results/cli/.   Author: Pomirleanu Vlad-Andrei
#   RNAfold -T 37.0 -d2 --noPS;  RNAfold -p -T 37.0 -d2 --noPS;  RNAsubopt -T 37.0 -d2 -e 1.0 -s
set -eu
cd "$(dirname "$0")"; V=../third_party/vienna-2.6.4/bin; mkdir -p ../results/cli
run() { lockf -k /tmp/bio-works-heavy.lock "$@"; }
run python3 -I validate_cli.py
echo "== eterna-validator (commit $(cut -c1-12 ../third_party/eterna-validator/COMMIT))"
python3 -I - <<'P'
import csv
R = {r["Puzzle #"]: r for r in csv.DictReader(open("../data/eterna100_puzzles.tsv"), delimiter="\t")}; L = lambda f: open("../designs/" + f).read().split()
P = {k + v: R[k]["Secondary Structure " + v] for k, v in (("68", "V1"), ("90", "V2"), ("99", "V2"), ("100", "V2"), ("100", "V1"), ("97", "V2"))}
with open("../results/cli/validator_puzzles.csv", "w") as f:
    f.write("puzzle_id,folder,structure,constraints,locks,begin_sequence\n")
    for k, t in P.items(): f.write(f"{k},Vienna2,{t},,{'o' * len(t)},{'A' * len(t)}\n")
D = [("68V1", w, "design") for w in L("p68.txt")] + [("68V1", R["68"][f"Sample Solution ({v}/Vienna2)"], f"dataset sample {v}") for v in ("V1", "V2")]
for k in ("90", "99"): D += [(k + "V2", w, "design") for w in L(f"p{k}_V2.txt")] + [(k + "V2", R[k]["Sample Solution (V2/Vienna2)"].strip(), "dataset sample")]
D += [("100V2", w, "design") for w in L("p100_V2.txt")] + [("97V2", L("p97_V2_dataset_sample.txt")[0], "dataset sample"), ("100V1", L("p100_V1_tied.txt")[0], "tied word")]
with open("../results/cli/validator_designs.tsv", "w") as f:
    f.write("puzzle_id\tsequence\tkind\n"); [f.write("\t".join(d) + "\n") for d in D]
P
export RNAFOLD_V2="$(cd $V && pwd)/RNAfold" RNASUBOPT="$(cd $V && pwd)/RNAsubopt" RNAEVAL="$(cd $V && pwd)/RNAeval"
for m in "--target-only" "--target-only --unique-mfe"; do
  o=../results/cli/validator_$(echo "$m" | tr -dc 'a-z').tsv
  echo "check_design.py $m"; run python3 -I ../third_party/eterna-validator/check_design.py ../results/cli/validator_puzzles.csv ../results/cli/validator_designs.tsv $m --out "$o" 2>&1
  python3 -I -c "
import csv,sys
for r in csv.DictReader(open(sys.argv[1]), delimiter='\t'): print('  ', r['puzzle_id'], r['kind'], 'PASS' if r['solved'] == '1' else 'FAIL', r['reasons'])" "$o"
done
