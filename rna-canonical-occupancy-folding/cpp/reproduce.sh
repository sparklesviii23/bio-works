#!/bin/sh
# Compiles the C++ programs and writes all logs in ../data again.  Nothing in ../formal is written.
#   sh reproduce.sh          about 7 minutes, one core
#   sh reproduce.sh long     also the helices with 8000 and 8600 pairs (12 minutes, 2.5 GB) and the gadget searches with 8 threads
set -eu
cd "$(dirname "$0")"
PAR=../../turner-designability/data/vienna/rna_turner2004.par
GOLD=../../turner-designability/data/vienna/rnafold.small.d2.mfe.gold
for f in cubic_test enum_dump constants open_cost type_bounds helix_decay canonical_census canonical_rule canonical_degree rule_search label_rule_test spread_test; do clang++ -std=c++17 -O2 -o $f $f.cpp; done
for f in slow_decay long_helix loop_bound; do clang++ -std=c++17 -O3 -march=native -ffast-math -o $f $f.cpp; done
clang++ -std=c++17 -O2 -I. -o inflate_test inflate_test.cpp
clang++ -std=c++17 -O3 -march=native -o gadget_search gadget_search.cpp
{ ./cubic_test $PAR brute 1 200; ./cubic_test $PAR ref 2 40 100; ./cubic_test $PAR gold $GOLD; } > ../data/cubic_crosscheck_log.txt
./constants $PAR > ../data/constants_log.txt
./open_cost $PAR > ../data/open_cost_log.txt
./type_bounds $PAR > ../data/type_bounds_log.txt
./helix_decay $PAR > ../data/helix_decay_log.txt
{ echo "strand of G- and C-runs of 20 to 26 letters, word A s GAAA s' A"; ./slow_decay $PAR eval ../data/occupancy/strand_runs20_26.txt 100 300 600 1200 2000; } > ../data/occupancy/long_helices_log.txt
./loop_bound $PAR ../data/occupancy/strand_runs20_26_long.txt > ../data/occupancy/loop_bound_log.txt
{ ./canonical_census selftest; ./canonical_census census 0 19 4; ./canonical_census census 1 23 4; ./canonical_census census 2 24 4; ./canonical_census census 3 27 4; } > ../data/canonical_census_log.txt
{ for th in 0 1 2 3; do for g in 0 1 3; do ./canonical_rule $th 4000 7 2 $g 4; done; done; } > ../data/canonical_rule_log.txt
{ for rule in 0 1 2; do for th in 1 3; do ./canonical_degree $rule $th $th 16 4000 5; done; done; } > ../data/canonical_degree_log.txt
./inflate_test > ../data/inflate_log.txt
{ echo "minimum span at least 1"; ./rule_search 0 4; echo "minimum span 0"; ./rule_search 1 3; for th in 0 1 2 3; do ./label_rule_test $th 20000 $((th + 7)) 200; done; for th in 1 2 3; do ./spread_test $th 2000 20000 $th; done; } > ../data/label_rule_log.txt
if [ -x ../formal/.lake/build/bin/tier1dp ]; then python3 -B compare_lean.py 60 > ../data/lean_crosscheck_log.txt; python3 -B check_gadget_words.py > ../data/gadget_check_log.txt; fi
if [ "${1:-}" = long ]; then
  for p in 8000 8600; do ./long_helix $PAR ../data/occupancy/strand_runs20_26_long.txt $p; done > ../data/occupancy/threshold90_log.txt
  for n in 10 11 12 13 14 15; do ./gadget_search $PAR small $n 8; done > ../data/gadget_small_log.txt
  ./gadget_search $PAR wire 8 3 > ../data/gadget_wire_log.txt
  ./gadget_search $PAR chain 8 3 > ../data/gadget_chain_log.txt
fi
echo done
