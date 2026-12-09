#!/bin/sh
# Compiles all programs, runs the self-tests and the scans, and writes all generated Lean files.
# Multi-core jobs take the lock that also guards the Lean builds.
#   sh tools/reproduce.sh             self-tests, scans, certificates (a few minutes)
#   sh tools/reproduce.sh search      also repeats the searches for the witnesses (about 15 minutes, 10 threads)
set -eu
cd "$(dirname "$0")"
L() { if command -v lockf > /dev/null; then lockf -k "${HEAVY_LOCK:-/tmp/bio-works-heavy.lock}" "$@"; else "$@"; fi; }
for p in neutral_scan neutral_tree neutral_walk landscape thermal dimer codon crosscheck; do c++ -O3 -std=c++17 -pthread -I../../turner-designability/tools -o $p $p.cpp; done
mkdir -p ../data/neutral ../data/landscape ../data/thermal ../data/dimer ../data/codon
{
  echo "landscape:"; ./landscape selftest 1
  echo "dimer:"; ./dimer selftest 1
  echo "thermal:"; ./thermal selftest 1
} | tee ../data/selftest_log.txt
for n in 8 9 10 11 12 13; do L ./neutral_scan scan $n ../data/neutral/scan_$n.txt; done | tee ../data/neutral/scan_log.txt
python3 -B check_scans.py | tee -a ../data/selftest_log.txt
./neutral_scan list '(((....).))' > ../data/neutral/network_11.txt
./neutral_tree '(((....).))' 1 > ../data/neutral/tree_11.txt
./neutral_tree orient '((((((....))))))' > ../data/neutral/orient_16.txt
B='.((((.((((....)))))))).'; Y='.(((((.(((((....))))).(((((....))))).))))).'
# The searches are random and limited by time.  Their results go to data/search and are not used by the generators.
if [ "${1:-}" = search ]; then
  S=../data/search; mkdir -p $S
  L ./neutral_walk "$B" 25 1 10 > $S/walk_bulge23.txt
  L ./neutral_walk "$Y" 60 1 10 > $S/walk_junction43.txt
  L ./landscape funnel "$B" 60 1 0.95 4000 > $S/funnel.txt
  L ./landscape glassy "$B" 60 1 0.99 > $S/glassy.txt
  for n in 24 28; do L ./thermal flip $n 60 2 > $S/flip_$n.txt; done
  L ./thermal stable '.((((((....)))))).' 10 1 > $S/stable_hairpin18.txt
  L ./thermal stable "$B" 14 1 > $S/stable_bulge23.txt
  L ./thermal stable '.((((..((((....))))..)))).' 18 1 > $S/stable_internal26.txt
  L ./thermal stable "$Y" 45 1 > $S/stable_junction43.txt
  L ./dimer trap '.((((((......)))))).' 8 1 0.99 > $S/dimer_trap.txt
  L ./dimer mono '.((((((......)))))).' 8 1 0.99 ......ACAGUACU...... > $S/mono_hairpin20.txt
  L ./dimer mono '.((((.((((......)))))))).' 12 1 0.99 .........ACAGUACU........ > $S/mono_bulge25.txt
  L ./dimer mono '.((((.((((......)))).)))).' 10 1 0.99 .........ACAGUACU......... > $S/mono_internal26.txt
  L ./dimer mono '.((((..((((......))))..)))).' 10 1 0.99 ..........ACAGUACU.......... > $S/mono_internal28.txt
  L ./dimer mono "$Y" 60 5 0.99 ...........CUCCGG.........CUCCGG........... > $S/mono_junction43.txt
fi
./dimer loops > ../data/dimer/loops.txt
{
  ./landscape word AGCCGCGGUGGCGGCACCCGGCA "$B"; ./landscape word ACUAGAUGCCGAAAGGCACUAGA "$B"
} > ../data/landscape/words.txt
{
  ./thermal word CGGCGGCCUCGGCCGCCA '.((((((....)))))).'; ./thermal word CGCGGACCGCCUCGGCGGCCGCA "$B"; ./thermal word CGGCGGACCGCCUCGGCGGGACGCCA '.((((..((((....))))..)))).'
  ./thermal word CGGGCCAGGCGCCUCGGCGCCAGGGGCCUCGGCCCCAGGCCCA "$Y"; ./thermal phases GUUUGUGGCUACUCUGGGGUUUAGAUCG
} > ../data/thermal/words.txt
{
  H='.((((((......)))))).'; ./dimer word AGCUGGCGGGCCGGCCGGCA "$H"; ./dimer word AGUGGCACAGUACUGCCACA "$H"; ./dimer word CGGAGUGGCACAGUACUGCCCUCCU '.((((.((((......)))))))).'
  ./dimer word AGUGCGGGGACAGUACUCCCGGCACA '.((((.((((......)))).)))).'; ./dimer word CGCCCCGGGCACAGUACUGCCAAGGGCA '.((((..((((......))))..)))).'; ./dimer word AGGGCCAGGCGCUCCGGCGCCAGGGGCUCCGGCCCCAGGCCCA "$Y"
} > ../data/dimer/words.txt
L ./codon peptide LEVLFQGP 0.6 > ../data/codon/LEVLFQGP.txt; L ./codon peptide YPYDVPDYA 0.6 > ../data/codon/YPYDVPDYA.txt; L ./codon blocked LEVLFQGP > ../data/codon/blocked_LEVLFQGP.txt
./codon pair LEVLFQGP '.......((((.....))))....' > ../data/codon/blocked_pair.txt; ./codon rivals LEVLFQGP '.......((((.....))))....' >> ../data/codon/blocked_pair.txt
python3 -B thermo_model.py; python3 -B gen_neutral.py; python3 -B gen_landscape.py; python3 -B gen_thermal.py; python3 -B gen_dimer.py; python3 -B gen_codon.py; python3 -B gen_crosscheck.py; python3 -B check_enthalpies.py
