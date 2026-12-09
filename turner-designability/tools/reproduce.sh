#!/bin/sh
# Rebuild the tools and regenerate every number in ../RESULTS.md.
# The complete run took 35 minutes on a 12-core machine; pass "quick" to stop the exhaustive part at n = 14.
set -eu
cd "$(dirname "$0")"
c++ -O3 -std=c++17 -Wall -pthread -o turner_explorer turner_explorer.cpp
c++ -O3 -std=c++17 -Wall -pthread -o turner_prover turner_prover.cpp
python3 check_params.py
./turner_explorer crosscheck 2000 1 | tee ../data/crosscheck_log.txt
mkdir -p ../data/exhaust
last=16; [ "${1:-}" = quick ] && last=14
for n in $(seq 5 $last); do ./turner_explorer exhaust turner "$n" 11 > ../data/exhaust/turner_$n.txt; done
for n in $(seq 5 12); do for m in wc3 gu3; do ./turner_explorer exhaust $m "$n" 11 > ../data/exhaust/${m}_$n.txt; done; done
(cd .. && python3 tools/summarize.py $(seq 5 $last)) | tee ../data/exhaust_summary.txt
for n in $(seq 12 17); do ./turner_prover literal "$n"; done | tee ../data/literal_log.txt
{ for n in $(seq 5 21); do ./turner_prover scan turner "$n" 1; done; for n in 22 23 24; do ./turner_prover scan turner "$n" 2; done; } | tee ../data/scan_log.txt
./turner_prover stackinsert 20 | tee ../data/stackinsert_log.txt
python3 gen_certs.py
python3 gen_crosscheck.py
