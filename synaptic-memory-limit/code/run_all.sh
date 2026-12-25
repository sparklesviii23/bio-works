#!/bin/sh
# Replays the numerical checks. Needs numpy, scipy, mpmath, matplotlib. Usage: PYTHON=python3 sh run_all.sh
# The M=12 optimisation (about 80 s per group of times on one core) is run separately: python3 optimise.py 12 80 0.5 20
cd "$(dirname "$0")" || exit 1; PY=${PYTHON:-python3}; export OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1; rc=0; pids=""; mkdir -p ../logs
for s in check_bounds construction chain unbounded_limit; do ( $PY $s.py > ../logs/$s.txt 2>&1 || { echo "FAILED $s"; exit 1; } ) & pids="$pids $!"; done
for i in 1 2 3 4 5; do ( $PY early_grid.py $i > ../logs/early_grid_$i.txt 2>&1 && grep -q PASS ../logs/early_grid_$i.txt || { echo "FAILED early_grid $i"; exit 1; } ) & pids="$pids $!"; done
for p in $pids; do wait $p || rc=1; done; pids=""
( $PY early_exact.py > ../logs/early_exact.txt 2>&1 || { echo "FAILED early_exact"; exit 1; } ) & pids="$pids $!"
( $PY late_small.py > ../logs/late_small.txt 2>&1 && grep -q PASS ../logs/late_small.txt || { echo "FAILED late_small"; exit 1; } ) & pids="$pids $!"
( $PY late_sensible.py > ../logs/late_sensible.txt 2>&1 && grep -q PASS ../logs/late_sensible.txt || { echo "FAILED late_sensible"; exit 1; } ) & pids="$pids $!"
( $PY ring_exact.py 26,5 40,9 80,20 > ../logs/ring_exact_1.txt 2>&1 && grep -q PASS ../logs/ring_exact_1.txt || { echo "FAILED ring_exact 1"; exit 1; } ) & pids="$pids $!"
( $PY ring_exact.py 160,48 200,64 > ../logs/ring_exact_2.txt 2>&1 && grep -q PASS ../logs/ring_exact_2.txt || { echo "FAILED ring_exact 2"; exit 1; } ) & pids="$pids $!"
( $PY ring_limit.py 1 2 3 4 5 6 8 12 16 24 32 48 64 > ../logs/ring_limit.txt 2>&1 || { echo "FAILED ring_limit"; exit 1; } ) & pids="$pids $!"
for p in $pids; do wait $p || rc=1; done
$PY figure.py || rc=1
[ $rc = 0 ] && echo "all scripts finished"; exit $rc
