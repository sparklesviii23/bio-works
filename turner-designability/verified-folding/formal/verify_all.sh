#!/bin/bash
# One-command verification of the cubic folding programs and of the occupancy bounds.
#   1. build, strictly one module at a time with LEAN_NUM_THREADS=1
#   2. leanchecker: kernel replay of every module, one after the other
#   3. axiom audit of the headline theorems (audit/Headline.lean)
#   4. source scan for forbidden tokens
#   5. parameter audit (rna_turner2004.par = Lean tables)
#   6. the compiled verified programs against enumeration, the C++ engine and RNAfold reference output
#
# Mathlib is read from ../../formal/.lake/packages; run `lake exe cache get` in ../../formal first.
# The Lake of Lean 4.34.0-rc1 has no job-limit option; modules are built in dependency order, so that every `lake build MODULE` has one job.
set -euo pipefail
cd "$(dirname "$0")"
export LEAN_NUM_THREADS=1
log=verify_all.log
: > "$log"
say() { echo "$*" | tee -a "$log"; }

order=$(python3 -B order.py)
n=$(echo "$order" | wc -l | tr -d ' ')
own=$(echo "$order" | grep -c '^Tier1\.')
say "== toolchain: $(cat lean-toolchain)"
say "== 1. clean build: $n modules, one at a time ($own of this package, $((n - own)) of ../../formal)"
rm -rf .lake/build
for m in $order; do
  if lake build "$m" > .build_out 2>&1; then
    grep -E '(✔|ℹ|⚠) .*Built '"$m"'( |$)' .build_out | sed 's/^/   /' | tee -a "$log" || true
    if grep -q -E '^warning: ' .build_out; then say "   warnings in $m"; grep -E '^warning: ' .build_out | tee -a "$log"; fi
  else cat .build_out | tee -a "$log"; say "build FAILED at $m"; exit 1; fi
done

say "== 2. leanchecker, one module at a time"
for m in $order; do
  lake env leanchecker "$m" >> "$log" 2>&1 || { say "leanchecker FAILED: $m"; exit 1; }
  say "   replayed $m"
done

say "== 3. axiom audit"
lake env lean -M 10000 audit/Headline.lean > audit/axioms.txt 2>&1 || { cat audit/axioms.txt; say "audit FAILED"; exit 1; }
python3 -B - <<'PY' | tee -a "$log"
import re
want = re.findall(r"^#print axioms (\S+)", open("audit/Headline.lean").read(), re.M)
text = re.sub(r"\n\s+", " ", open("audit/axioms.txt").read())
ok, seen = {"propext", "Classical.choice", "Quot.sound"}, {}
for line in text.splitlines():
    m = re.match(r"'(\S+)' depends on axioms: \[(.*)\]", line)
    k = re.match(r"'(\S+)' does not depend on any axioms", line)
    if m: seen[m.group(1)] = set(x.strip() for x in m.group(2).split(","))
    elif k: seen[k.group(1)] = set()
bad = [t for t in want if t not in seen or not seen[t] <= ok]
print(f"   {len(want)} headline declarations, used axioms: {sorted(set().union(*seen.values()))}")
if bad: print("AXIOM AUDIT FAILED:", bad)
PY
if grep -q "AXIOM AUDIT FAILED" "$log"; then exit 1; fi

say "== 4. source scan"
files="$(python3 -B order.py --files) $(find "$PWD/audit" "$PWD/exe" -name '*.lean')"
if grep -n -E '\b(sorry|admit|native_decide|axiom|implemented_by|extern|bv_decide|ofReduceBool|reduceBool|unsafe|opaque)\b' $files | tee -a "$log" | grep -q .; then
  say "forbidden tokens found"; exit 1
fi
say "   $(echo $files | wc -w | tr -d ' ') files: no sorry, axiom, admit, native_decide, unsafe, implemented_by, extern, bv_decide, ofReduceBool or opaque"

say "== 5. parameter audit"
python3 -B ../../tools/check_full_params.py > .param_out 2>&1 || { cat .param_out | tee -a "$log"; rm -f .param_out; say "parameter audit FAILED"; exit 1; }
sed 's/^/   /' .param_out | tee -a "$log"; rm -f .param_out

say "== 6. compiled programs against enumeration and reference output"
lake build tier1dp > .build_out 2>&1 || { cat .build_out; say "build of the executable FAILED"; exit 1; }
rm -f .build_out
${CXX:-c++} -std=c++17 -O2 -o ../cpp/enum_dump ../cpp/enum_dump.cpp
python3 -B ../cpp/compare_lean.py 20 > .cmp_out 2>&1 || { cat .cmp_out | tee -a "$log"; say "comparison FAILED"; exit 1; }
sed 's/^/   /' .cmp_out | tee -a "$log"; rm -f .cmp_out
say "== all checks passed"
