#!/bin/sh
# One-command verification of the Lean development.
#
#   1. build of the four libraries, one module at a time by default
#      (set LAKE_JOBS=0 for a plain parallel `lake build`)
#   2. leanchecker: independent kernel replay of every module, sequentially
#   3. axiom audit of the headline theorems (audit/headline.json)
#   4. source scan for sorry, admit, native_decide and added axioms
#
# Usage: sh verify_all.sh            (all steps, sequential build)
#        LAKE_JOBS=0 sh verify_all.sh (parallel lake build; needs more memory)
#        SKIP_LEANCHECKER=1 sh verify_all.sh
set -eu
cd "$(dirname "$0")"
libs="IsolatedPairs HairpinMinimum WobbleModels BalancedDesign"
log=verify_all.log
: > "$log"
say() { echo "$*" | tee -a "$log"; }

say "== 1. build (LAKE_JOBS=${LAKE_JOBS:-1})"
if [ "${LAKE_JOBS:-1}" = 1 ]; then
  # one module at a time: low peak memory
  sh build_sequential.sh 2>&1 | tail -n 3 | tee -a "$log"
else
  lake build 2>&1 | tail -n 3 | tee -a "$log"
fi
lake build >/dev/null 2>&1 || { say "lake build FAILED"; exit 1; }

say "== 2. leanchecker"
if [ "${SKIP_LEANCHECKER:-0}" = 1 ]; then
  say "skipped"
else
  n=0
  for lib in $libs; do
    for f in "$lib"/*.lean; do
      m="$lib.$(basename "$f" .lean)"
      lake env leanchecker "$m" >> "$log" 2>&1 || { say "leanchecker FAILED: $m"; exit 1; }
      n=$((n+1))
    done
  done
  say "leanchecker accepted $n modules"
fi

say "== 3. axiom audit of the headline theorems (audit/headline.json)"
python3 audit/check_axioms.py >> "$log" || { say "axiom audit FAILED"; exit 1; }
tail -n 1 "$log"

say "== 4. source scan"
hits=$(grep -n -E '\bsorry\b|^\s*admit\s*$|native_decide|bv_decide|ofReduceBool|^\s*axiom |implemented_by|@\[extern' \
  $(for lib in $libs; do echo "$lib"/*.lean; done) || true)
if [ -n "$hits" ]; then say "forbidden tokens:"; say "$hits"; exit 1; fi
say "source scan: no sorry, admit, native_decide, bv_decide, axiom, implemented_by or extern"

say "== all checks passed"
