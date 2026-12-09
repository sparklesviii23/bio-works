#!/bin/sh
# Stress test of the reduction in every model.  Logs go to tools/logs/.
# Needs a SAT solver; the Lean toolchain ships one (cadical).
set -eu
cd "$(dirname "$0")"
: "${CADICAL:=$(ls "$HOME"/.elan/toolchains/*4.34.0-rc1/bin/cadical | head -1)}"
export CADICAL
[ -f windows.txt ] || python3 gen_finite.py > /dev/null
for p in stress gadget_search; do clang++ -O3 -march=native -std=c++17 -Wno-missing-braces -o $p $p.cpp; done
mkdir -p logs
for job in "wc0 120 9000 11" "unit 110 9000 12" "weighted 110 9000 13" "balanced 110 10500 14"; do
  set -- $job; ./stress "$@" > "logs/stress_$1.log" &
done
wait
./gadget_search 12 > logs/gadget_search.log
for job in "theta1 104 21000 21" "theta2 12 20500 22" "theta3 6 31000 23"; do
  set -- $job; ./stress "$@" > "logs/stress_$1.log" &
done
wait
tail -qn1 logs/stress_*.log
