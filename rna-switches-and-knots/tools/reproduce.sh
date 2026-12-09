#!/bin/sh
# Regenerates all tables, certificates, trees and logs of this project.  Not to be run at the same time as a Lean build.
# The searches for words (switch_explorer bistable / masked, pk_explorer design) are heuristic and are not repeated here; the words found are in the generators.
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
for p in switch_explorer pk_explorer pk_family crossing_scan pair_refute; do c++ -O3 -std=c++17 -o $p $p.cpp; done
for p in pair_scan pk_scan pk_refute; do c++ -O3 -std=c++17 -pthread -o $p $p.cpp; done
mkdir -p ../data/pair_scan ../data/pk_scan ../data/crossing
./switch_explorer selftest > ../data/switch_selftest_log.txt
./pk_explorer selftest 16 300 > ../data/pk_crosscheck_log.txt
for n in 8 9 10 11 12 13; do ./pair_scan $n 100000 > ../data/pair_scan/n$n.txt; done
for c in all page2 htype nc; do for n in 4 5 6 7 8 9; do ./crossing_scan $n 0 $c > ../data/crossing/theta0_${c}_n$n.txt; done; done
for c in all page2 htype nc; do for n in 8 9 10; do ./crossing_scan $n 3 $c > ../data/crossing/theta3_${c}_n$n.txt; done; done
./crossing_scan 10 0 page2 > ../data/crossing/theta0_page2_n10.txt
./pk_refute exhaust "((([[[...)))]]]" > ../data/pk_exhaust_log.txt
./pk_refute exhaust "(((...[[[)))...]]]" >> ../data/pk_exhaust_log.txt
for q in 5 6 7; do ./pk_family line $q 1 1 1 0 0 12; done > ../data/pk_family_log.txt
./pk_scan 2 4 2 4 > ../data/pk_scan/stems2to4.txt
./pk_scan 3 3 7 5 > ../data/pk_scan/stems3_loops7.txt
python3 gen_switch_certs.py
python3 gen_pair_trees.py
python3 gen_pk_certs.py
python3 gen_pk_trees.py
python3 gen_pk_crosscheck.py
