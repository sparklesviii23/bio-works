#!/bin/sh
# Replays all numerical checks (about one minute). Needs numpy, scipy, sympy. Usage: PYTHON=python3 sh run_all.sh
cd "$(dirname "$0")" || exit 1; PY=${PYTHON:-python3}; export OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1; rc=0
mkdir -p ../logs
for s in bridge_delay_scan cell_free_bridge; do $PY $s.py > ../logs/$s.txt 2>&1 || { echo "FAILED $s"; rc=1; }; done
pids=""; for s in network critical_bridge_volume mixed_feedback_hopf delay_inequality clotting_wave; do ( $PY $s.py > ../logs/$s.txt 2>&1 || { echo "FAILED $s"; exit 1; } ) & pids="$pids $!"; done
for p in $pids; do wait $p || rc=1; done
[ $rc = 0 ] && echo "all scripts finished"; exit $rc
