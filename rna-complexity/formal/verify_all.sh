#!/bin/sh
# One-command verification of the Lean development, with one lean process at a time.
#
#   1. clean build of the library, module by module, in dependency order
#   2. leanchecker: independent kernel replay of every module, sequentially
#   3. axiom audit of the headline declarations (audit/headline.json)
#   4. source scan for sorry, admit, native_decide, axiom, implemented_by, extern
#
# Usage: sh verify_all.sh            (clean build)
#        KEEP_BUILD=1 sh verify_all.sh   (reuse existing build products)
set -eu
cd "$(dirname "$0")"
export LEAN_NUM_THREADS=1
log=verify_all.log
: > "$log"
say() { echo "$*" | tee -a "$log"; }

say "== 1. clean sequential build (LEAN_NUM_THREADS=1)"
[ "${KEEP_BUILD:-0}" = 1 ] || rm -rf .lake/build
sh build_sequential.sh > build.tmp 2>&1 || { cat build.tmp >> "$log"; tail -n 20 build.tmp; rm -f build.tmp; say "build FAILED"; exit 1; }
cat build.tmp >> "$log"; tail -n 1 build.tmp; rm -f build.tmp

say "== 2. leanchecker"
n=0
for f in Complexity/*.lean; do
  m="Complexity.$(basename "$f" .lean)"
  lake env leanchecker "$m" >> "$log" 2>&1 || { say "leanchecker FAILED: $m"; exit 1; }
  n=$((n+1))
done
say "leanchecker accepted $n modules"

say "== 3. axiom audit of the headline declarations"
python3 audit/check_axioms.py >> "$log" || { say "axiom audit FAILED"; exit 1; }
tail -n 1 "$log"

say "== 4. source scan"
hits=$(grep -n -E '\bsorry\b|\badmit\b|native_decide|bv_decide|ofReduceBool|^[[:space:]]*(private |protected )?axiom |implemented_by|@\[extern|\bextern\b|\bunsafe\b' Complexity/*.lean || true)
if [ -n "$hits" ]; then say "forbidden tokens:"; say "$hits"; exit 1; fi
say "source scan: no sorry, admit, native_decide, bv_decide, axiom, implemented_by, extern or unsafe"

say "== all checks passed"
