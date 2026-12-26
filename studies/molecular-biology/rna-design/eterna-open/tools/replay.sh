#!/bin/sh
# Re-check the claims of ../RESULTS.md and ../PAPER_DATA_PACKET.md.      Author: Pomirleanu Vlad-Andrei
#   replay.sh          everything except the Lean build: about 10 minutes of computing (plus waiting for the shared lock)
#   replay.sh lean     the same, and formal/verify_all.sh (clean build and kernel replay of all modules, about 20 minutes more)
# The searches themselves (designs, ArchiveII scan, ablation) are not repeated: archive_run.sh, ablation.py, classify.py design.
# Run setup.sh once before (ViennaRNA 2.8.0 library, ViennaRNA 2.6.4 programs, third-party files).  Heavy runs hold /tmp/bio-works-heavy.lock, one at a time.
set -eu; set -o pipefail
MODE=${1:-}
cd "$(dirname "$0")"; export PYTHONDONTWRITEBYTECODE=1
PY="../.venv/bin/python -B"
run() { lockf -k /tmp/bio-works-heavy.lock "$@"; }
for p in fold_batch fast_test motif_test partition_test; do c++ -O3 -march=native -std=c++17 -pthread -w -I../methods/include -o $p $p.cpp; done
make -s -C ../methods
echo "== engine against ViennaRNA";  run $PY check_rnafold.py 20 100 1 | tail -1; run $PY check_cap.py | tail -1
echo "== fast folders against the reference engine and against enumeration"; run ./fast_test; run ./motif_test
echo "== energy-shifted partition function against ViennaRNA on long words"; run $PY check_partition.py
echo "== triage of the sample solutions (2.8.0 library)"; run $PY triage.py
echo "== designs, 2.8.0 library"
for a in "68_V1 p68" "90_V2 p90_V2" "99_V2 p99_V2" "100_V2 p100_V2" "97_V2 p97_V2_dataset_sample"; do set -- $a; run $PY verify_design.py ../data/p$1.ss ../designs/$2.txt | grep -E 'CONFIRMED|NOT' | sort | uniq -c; done
echo "== designs and sampled tree leaves, standalone RNAfold and RNAsubopt 2.6.4, eterna-validator"; ./validate_cli.sh
echo "== classification of all 200 targets, RNAfold and RNAsubopt 2.6.4"; run python3 -B classify.py table; python3 -B export_tables.py
echo "== earlier public words for the targets that have no sample with a unique MFE"; run $PY prior_words.py
echo "== certificates of Eterna100"
for v in V1 V2; do echo "$v"; run $PY ../methods/joint_motif_refuter/check_certificates.py ../results/eterna100/$v ../data/eterna100_$v.txt; done
echo "87 V2"; run $PY ../methods/joint_motif_refuter/check_certificates.py ../results/eterna100/extra/p87_V2 ../results/eterna100/extra/p87_V2.targets
for k in 78 91; do run $PY check_cert.py ../data/p${k}_V1.ss ../results/p${k}_V1.cert | tail -2; done
for k in p78_V1 p91_V1 p97_V1 p100_V1 p87_V2 nat_tRNA nat_5S nat_SRP; do run $PY check_tree.py ../data/$k.ss ../results/$k.tree | tail -4; done
echo "== certificates of ArchiveII"; python3 -B archive_prep.py | tail -1
for f in tRNA 5s srp RNaseP tmRNA grp1 grp2 telomerase 16s 23s; do r=$(run $PY ../methods/joint_motif_refuter/check_certificates.py ../results/archiveII/$f ../results/archiveII/$f.targets | tr '\n' ' '); echo "$f: $r"; case "$r" in *"ALL VALID"*) ;; *) echo "CERTIFICATES NOT VALID: $f"; exit 1;; esac; done
python3 -B archive_summary.py > /dev/null; tail -1 ../results/archiveII/summary.md
echo "== comparison with FastMotif (Table 3 and public motif libraries)"; run $PY compare_fastmotif.py
echo "== negative controls: wrong trees must be rejected"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; sed '1,/^L 1$/s/^L 1$/L 0/' ../results/p97_V1.tree > "$t/a"; sed 's/^L 1$/L 0/' ../results/p100_V1.tree > "$t/b"
for a in "p97_V1 $t/a" "p100_V1 $t/b" "p97_V2 ../results/p97_V1.tree" "p100_V2 ../results/p100_V1.tree"; do set -- $a; if run $PY check_tree.py ../data/$1.ss $2 > /dev/null 2>&1; then echo "ACCEPTED A WRONG TREE"; exit 1; else echo "rejected"; fi; done
if [ "$MODE" = lean ]; then echo "== Lean"; ../formal/verify_all.sh; else echo "== Lean (log of the last complete run)"; tail -1 ../formal/verify_all.log; fi
echo "== replay finished"
