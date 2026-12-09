#!/bin/sh
# Searches behind the designs for #90-V2 (400 nt) and #99-V2 (370 nt).   p90_p99.sh [90|99|both] [SEEDS, default "1 2 3"]     Author: Pomirleanu Vlad-Andrei
# About 45 minutes for both with three seeds, plus waiting for the lock.  Log: ../results/p90_p99/; lists of words are temporary (about 150 MB).  Time limits make the runs depend on the machine.
#   #90: every unit (.(..[].)..) of the right arm has 16 strict words.  All strict words of two, three and four units with their stems are listed (complete lists,
#        each from two overlapping shorter ones).  They are the blocks for annealing the right arm; words of both arms are the blocks for the complete target.
#   #99: the dataset sample ties only with the structure without the pair 93-121.  All strict words around this pair are listed; annealing starts from the sample
#        with a strict word in this block.
set -eu
cd "$(dirname "$0")"; what=${1:-both}; seeds=${2:-"1 2 3"}; o=../results/p90_p99; mkdir -p $o; w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
run() { lockf -k /tmp/bio-works-heavy.lock "$@"; }
for p in strict_words lib_anneal; do c++ -O3 -march=native -std=c++17 -pthread -w -I../methods/include -o $p $p.cpp; done
if [ "$what" != 99 ]; then t=$(cat ../data/p90_V2.ss); N=100000000
  { echo "== strict words of one, two, three and four units (complete lists)"
    run ./strict_words enum "$t" 1 $N "$w/u2" 204-206 209 210 211 212 214
    run ./strict_words join "$t" 1 $N "$w/u3" 204-214 "$w/u2" 212-222 "$w/u2"        # the second motif is the first one, shifted by a unit
    run ./strict_words join "$t" 1 $N "$w/u4" 204-222 "$w/u3" 212-230 "$w/u3"
  } | tee $o/p90_chain.log
  for s in $seeds; do { echo "== seed $s: right arm, left arm, complete target"
    run ./lib_anneal "$t" 200-345 180 "$s" -lib 204-230:"$w/u4" -all 10 -out "$w/R"
    run ./lib_anneal "$t" 53-135 120 "$s" -all 10 -out "$w/L"
    run ./lib_anneal "$t" all 360 "$s" -lib 53-135:"$w/L" -lib 200-345:"$w/R" -stop 10 || true; } | tee $o/p90_seed$s.log; done
fi
if [ "$what" != 90 ]; then t=$(cat ../data/p99_V2.ss); a=$(awk -F'\t' '$1==99{print $12}' ../data/eterna100_puzzles.tsv | tr -d '\r')
  { echo "== optima of the dataset sample (RNAsubopt 2.6.4) and target"; echo "$a" | ../third_party/vienna-2.6.4/bin/RNAsubopt -T 37.0 -d2 -e 0 -s | tail -n +2; echo "$t"
    echo "== strict words around the pair 93-121 (complete lists)"; run ./strict_words enum "$t" 1 100000000 "$w/tie" 92-93 91 95 90 96; } | tee $o/p99_tie.log
  for s in $seeds; do { echo "== seed $s"; run ./lib_anneal "$t" all 170 "$s" -start "$a" -lib 90-96:"$w/tie" -T 40 -cool .9995 -stop 10; } | tee $o/p99_seed$s.log; done
fi
