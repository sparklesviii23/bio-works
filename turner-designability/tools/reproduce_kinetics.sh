#!/bin/sh
# Regenerate the data for transcription and parameter robustness: self test, prefix tables, barriers, radii, the conflict between equilibrium and
# prefix safety for the junction, the exhaustive scans, and the Lean certificates.
# Do not run this at the same time as a Lean build.          Author: Pomirleanu Vlad-Andrei
set -eu
cd "$(dirname "$0")"
[ -x full_turner ] || c++ -O3 -std=c++17 -pthread -o full_turner full_turner.cpp
c++ -O3 -march=native -ffast-math -std=c++17 -pthread -o kinetics_robust kinetics_robust.cpp
K=./kinetics_robust; D=../data/kinetics; mkdir -p $D
Y=".(((((.(((((....))))).(((((....))))).)))))."; H=".((((((....))))))."; B=".((((.((((....))))))))."; L1=".((((.((((....)))).))))."; L2=".((((..((((....))))..))))."
$K selftest 1 > $D/selftest_log.txt
{ $K prefix AGCCGCGGUGGCGGCACCCGGCA "$B"; $K barrier AGCCGCGGUGGCGGCA ".(((((....)))))." "........((....))"; $K barrier AGCCGCGGUGGCGGCACCCGGCA ".(((((....)))))........" "$B"
  $K prefix AGCGCCAGGGCCCUCGGGCCCAGCGGCGCAGGCCGCAGGCGCA "$Y"; $K barrier AGCGCCAGGGCCCUCGGGCCCAGCGGCGCA ".(((((.(((((....)))))...)))))." ".......(((((....)))))........."
  $K prefix AGGGCCAGGCGCCUCGGCGCCAGGGGCCUCGGCCCCAGGCCCA "$Y"; } > $D/traps_log.txt
{ for p in "AGCGGCCGAAAGGCCGCA $H" "AGCUGAGUCCUAAUGGACCAGCA $B" "AGCCGGGAUCAAUAGAUCGCGGCA $L1" "AGAUCUUGGCCUUAUGGCCUUGAUCA $L2" "ACACCCAGCCACGAAAGUGGCAGCACCGAAAGGUGCAGGGUGG $Y"; do
    set -- $p; $K prefix "$1" "$2"; $K robust "$1" "$2"; done; } > $D/designs_log.txt
{ $K robust CGUCGACUGCUGCGGUAGCGGCU "$B"; $K robust AGGUGGAGUUGCAUGUGCAACAGGCGCGUCGGCGCCGCCACCC "$Y"; } > $D/fragile_log.txt
for p in .98 .985 .9875 .99; do echo "P >= $p"; for s in 1 2; do $K frontier "$Y" 60 $s .9 0 $p; done; done > $D/frontier_log.txt
for n in 5 6 7 8 9 10 11 12 13 14; do $K scan $n $D/scan_$n.txt; done > $D/scan_log.txt
c++ -O3 -std=c++17 -pthread -o forced_word forced_word.cpp
python3 gen_kinetics_certs.py > $D/certificates_log.txt
