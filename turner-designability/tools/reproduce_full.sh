#!/bin/sh
# Regenerate all data of the Full Turner 2004 part: tables, certificates, scans, logs.  The scan for n = 17 takes about an hour.
# Do not run this at the same time as a Lean build.          Author: Pomirleanu Vlad-Andrei
set -eu
cd "$(dirname "$0")"
for p in full_turner full_search full_refute; do c++ -O3 -std=c++17 -pthread -o $p $p.cpp; done
for p in full_scan full_parts; do c++ -O3 -march=native -std=c++17 -pthread -o $p $p.cpp; done
for p in turner_explorer turner_prover; do [ -x $p ] || c++ -O3 -std=c++17 -pthread -o $p $p.cpp; done
D=../data
{ for d in -d0 -d2; do ./full_turner $d crosscheck 8 16 400 1; done
  ./full_turner -d0 gold $D/vienna/rnafold.small.d0.mfe.gold
  ./full_turner -d2 gold $D/vienna/rnafold.small.d2.mfe.gold
  ./full_turner -d2 gold $D/vienna/rnafold.small.pf.gold; } > $D/full_crosscheck_log.txt
python3 full_audit.py > $D/full_audit_log.txt
python3 gen_full_tables.py; python3 gen_weights.py; python3 gen_full_crosscheck.py; python3 gen_full_certs.py
mkdir -p $D/full_scan
for n in 6 7 8 9 10 11 12 13 14 15 16 17; do ./full_scan full $n $D/full_scan/full_$n.txt; done > $D/full_scan/log.txt
for n in 6 7 8 9 10 11 12 13; do ./full_parts $n $D/full_scan/full_$n.txt exact; done > $D/full_scan/frustrated_log.txt
