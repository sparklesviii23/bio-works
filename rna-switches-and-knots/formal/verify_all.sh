#!/bin/sh
# One-command verification.
#   0. the library sources of ../../turner-designability are the ones this project was written for (library.sha256)
#   1. build, strictly one module at a time, one thread
#   2. leanchecker: kernel replay of every module, one after the other
#   3. axiom audit of the headline theorems (audit/Headline.lean)
#   4. source scan for forbidden tokens
#   5. parameter audit: rna_turner2004.par = Lean tables
#
# Clean build:  rm -rf .lake/build && ./verify_all.sh
# The Lake of Lean 4.34.0-rc1 has no job-limit option, so the limit of one job is enforced here: modules are built in dependency order, each
# `lake build MODULE` finds its imports ready, and LEAN_NUM_THREADS=1 keeps the single `lean` process on one thread.
set -eu
cd "$(dirname "$0")"
export LEAN_NUM_THREADS=1 PYTHONDONTWRITEBYTECODE=1
log=verify_all.log
: > "$log"
say() { echo "$*" | tee -a "$log"; }
slot() { if command -v lockf > /dev/null; then lockf -k "${HEAVY_LOCK:-/tmp/bio-works-heavy.lock}" "$@"; else "$@"; fi; }
order=$(python3 order.py)
n=$(echo "$order" | wc -l | tr -d ' ')

say "== toolchain: $(cat lean-toolchain)"
say "== 0. library sources"
shasum -a 256 -c library.sha256 > .sum_out 2>&1 || { grep -v ': OK' .sum_out | tee -a "$log"; rm -f .sum_out; say "library sources CHANGED"; exit 1; }
say "   $(wc -l < library.sha256 | tr -d ' ') files of turner-designability unchanged"; rm -f .sum_out

say "== 1. build: $n modules, one at a time"
for m in $order; do
  if slot lake build "$m" > .build_out 2>&1; then
    grep -E '(✔|ℹ|⚠) .*(Built|Replayed) '"$m"'( |$)' .build_out | sed 's/^/   /' | tee -a "$log" || true
    if grep -q -E '^warning' .build_out; then say "   warnings in $m"; grep -E '^warning' .build_out | tee -a "$log"; fi
  else
    cat .build_out | tee -a "$log"; rm -f .build_out; say "build FAILED at $m"; exit 1
  fi
done
slot lake build > .build_out 2>&1 || { cat .build_out; rm -f .build_out; say "final lake build FAILED"; exit 1; }
tail -n 1 .build_out | tee -a "$log"
rm -f .build_out

say "== 2. leanchecker, one module at a time"
for m in $order; do
  slot lake env leanchecker "$m" >> "$log" 2>&1 || { say "leanchecker FAILED: $m"; exit 1; }
  say "   replayed $m"
done

say "== 3. axiom audit"
slot lake env lean audit/Headline.lean > audit/axioms.txt 2>&1 || { cat audit/axioms.txt; say "audit FAILED"; exit 1; }
python3 - <<'PY' | tee -a "$log"
import re
want = re.findall(r"^#print axioms (\S+)", open("audit/Headline.lean", encoding="utf-8").read(), re.M)
text = re.sub(r"\n\s+", " ", open("audit/axioms.txt", encoding="utf-8").read())
ok, seen = {"propext", "Classical.choice", "Quot.sound"}, {}
for line in text.splitlines():
    m = re.match(r"'(\S+)' depends on axioms: \[(.*)\]", line)
    k = re.match(r"'(\S+)' does not depend on any axioms", line)
    if m: seen[m.group(1)] = set(x.strip() for x in m.group(2).split(","))
    elif k: seen[k.group(1)] = set()
bad = [t for t in want if t not in seen or not seen[t] <= ok]
print(f"   {len(want)} headline theorems, used axioms: {sorted(set().union(*seen.values()))}")
if bad: print("AXIOM AUDIT FAILED:", bad)
PY
if grep -q "AXIOM AUDIT FAILED" "$log"; then exit 1; fi

say "== 4. source scan"
files="Switches/*.lean Pseudoknots/*.lean $(echo "$order" | grep -E '^(Turner|FullTurner)\.' | sed 's|\.|/|; s|^|../../turner-designability/formal/|; s|$|.lean|' | tr '\n' ' ')"
if grep -n -E '\b(sorry|admit|native_decide|axiom|implemented_by|extern|bv_decide|ofReduceBool|unsafe|opaque)\b' $files | tee -a "$log" | grep -q .; then
  say "forbidden tokens found"; exit 1
fi
say "   $(echo $files | wc -w | tr -d ' ') files: no sorry, admit, native_decide, axiom, implemented_by, extern, bv_decide, ofReduceBool, unsafe or opaque"

say "== 5. parameter audit"
python3 ../../turner-designability/tools/check_full_params.py > .param_out 2>&1 || { cat .param_out | tee -a "$log"; rm -f .param_out; say "parameter audit FAILED"; exit 1; }
sed 's/^/   /' .param_out | tee -a "$log"; rm -f .param_out
say "== all checks passed"
