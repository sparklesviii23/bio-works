#!/bin/sh
# Compiles the C++ programs of this folder and writes their logs in ../data again.  Nothing in ../formal is written.
#   sh reproduce.sh          a few minutes, one core
#   sh reproduce.sh long     also the stems with 8000 and 8600 pairs (about 12 minutes, 2.5 GB)
# Author: Pomirleanu Vlad-Andrei
set -eu
cd "$(dirname "$0")"
PAR=../../data/vienna/rna_turner2004.par
GOLD=../../data/vienna/rnafold.small.d2.mfe.gold
CXX=${CXX:-c++}
for f in cubic_test enum_dump constants open_cost type_bounds helix_decay; do $CXX -std=c++17 -O2 -o $f $f.cpp; done
for f in slow_decay long_helix loop_bound; do $CXX -std=c++17 -O3 -march=native -ffast-math -o $f $f.cpp; done
{ ./cubic_test $PAR brute 1 200; ./cubic_test $PAR ref 2 40 100; ./cubic_test $PAR gold $GOLD; } > ../data/cubic_crosscheck_log.txt
./constants $PAR > ../data/constants_log.txt
./open_cost $PAR > ../data/open_cost_log.txt
./type_bounds $PAR > ../data/type_bounds_log.txt
./helix_decay $PAR > ../data/helix_decay_log.txt
{ echo "strand of G- and C-runs of 20 to 26 letters, word A s GAAA s' A"; ./slow_decay $PAR eval ../data/occupancy/strand_runs20_26.txt 100 300 600 1200 2000; } > ../data/occupancy/long_helices_log.txt
./loop_bound $PAR ../data/occupancy/strand_runs20_26_long.txt > ../data/occupancy/loop_bound_log.txt
if [ -x ../formal/.lake/build/bin/tier1dp ]; then
  python3 -B compare_lean.py 60 > ../data/lean_crosscheck_log.txt
  printf 'GGCUUGGGAGGCAUAUGUUUCGCCCGCGGGAGCGGGGCGAGCG\nAGGGCCAGGCGCCUCGGCGCCAGGGGCCUCGGCCCCAGGCCCA\n' | ../formal/.lake/build/bin/tier1dp dos > ../data/dos_junction43.txt
fi
if [ "${1:-}" = long ]; then
  for p in 8000 8600; do ./long_helix $PAR ../data/occupancy/strand_runs20_26_long.txt $p; done > ../data/occupancy/threshold90_log.txt
fi
echo done
