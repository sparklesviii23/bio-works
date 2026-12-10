#!/bin/sh
# Reproduction of the computational results, then of the Lean part (formal/verify_all.sh).
#   1. compile the C++ tools
#   2. gates 2A, 3A, 4A: dynamic programming = brute-force enumeration (MFE, energies, partition function, probabilities)
#      for random words; summaries must equal data/*_crosscheck_log.txt
#   3. second implementation (Python) of the modified-nucleotide model against the C++ engine: MFE structures of long
#      random words, and every structure of 2160 random words (gate 2A, Python part; data/mod_pygate_log.txt)
#   4. M3: exact maxima of E(rival) - E(motif) for the refuting motifs of the impossible Eterna100 targets
#      (data/m3_motifs.tsv); energies of the rescue designs of #67
#   5. benchmark of the pseudoknot class on OpenKnot57 and PseudoBase++-339 (data/benchmark/knot_benchmark.tsv)
#   6. formal/verify_all.sh
# Optional: HEAVY_LOCK = lock file shared with other projects for the heavy steps (default none); JOBS, CAP_KB: see
# formal/verify_all.sh.
# Author: Pomirleanu Vlad-Andrei
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1 MODROOT=..
slot() { if [ -n "${HEAVY_LOCK:-}" ]; then lockf -k "$HEAVY_LOCK" "$@"; else "$@"; fi; }
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
echo "== 1. compile"
for t in mod_explorer knot_explorer noncanon_explorer motif_mod; do c++ -O3 -march=native -std=c++20 -o $t $t.cpp; done
echo "== 2. gates"
slot ./mod_explorer crosscheck 2400 11 8 16 > "$tmp/m"; cmp "$tmp/m" ../data/mod_crosscheck_log.txt && cat "$tmp/m"
slot ./knot_explorer crosscheck 1500 2026 8 16 > "$tmp/k"; cmp "$tmp/k" ../data/knot_crosscheck_log.txt && cat "$tmp/k"
slot ./noncanon_explorer crosscheck 1000 3 8 15 > "$tmp/n"; cmp "$tmp/n" ../data/noncanon_crosscheck_log.txt && cat "$tmp/n"
slot ./mod_explorer turnercheck 300 1
echo "== 3. Python model"
python3 -B pycheck_mod.py
python3 -B gate2a_py.py 360 2026 > "$tmp/p"; cmp "$tmp/p" ../data/mod_pygate_log.txt && cat "$tmp/p"
echo "== 4. M3"
cp ../data/m3_motifs.tsv "$tmp/m3"; slot python3 -B m3_eterna.py > /dev/null; cmp ../data/m3_motifs.tsv "$tmp/m3" && echo "data/m3_motifs.tsv reproduced"
T67="......(.........((((.....)))).........)......................"
for w in ACCCCCCGAAAAACAAGMCCAAAAAGGAMGAAAAAAAAGMAACAAAAMCAAACCAAAAAAA SAAAACGGAAASAAASGGUCGSAAAGACUGAAAAAAAACSAAASAAAASASCACSAAAAAA \
         AAAAAGIGAAAAAAAAICCCGAAAAIGIUGAAAAAGAAUAGAAGAGAGAGAGAGAGAAGGA ACCAACIACCASAACSIICCSCSMCGICPGCCCCAACAMACCACACCCCCCCCCCCCCCAC; do
  ./mod_explorer second $w "$T67"; done
echo "== 5. pseudoknot benchmark (OpenKnot57, PseudoBase++-339; data/PROVENANCE.md)"
(cd ../data/benchmark/raw && shasum -a 256 -c SHA256SUMS)
cp ../data/benchmark/knot_benchmark.tsv "$tmp/kb"; NMAX=100 slot python3 -B knot_benchmark.py | tail -2
cmp ../data/benchmark/knot_benchmark.tsv "$tmp/kb" && echo "data/benchmark/knot_benchmark.tsv reproduced"
echo "== 6. Lean"
sh ../formal/verify_all.sh
