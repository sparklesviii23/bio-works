#!/bin/sh
# One-command verification.
#   1. build, strictly one module at a time
#   2. leanchecker: kernel replay of every module, one after the other
#   3. axiom audit of the headline theorems (audit/Headline.lean)
#   4. source scan for forbidden tokens
#   5. parameter audit (rna_turner2004.par = Lean tables, free energies and enthalpies)
#
# The Lake of Lean 4.34.0-rc1 has no job-limit option, so the job limit of 1 is enforced here: modules are built in
# dependency order, each `lake build MODULE` finds its imports ready, and LEAN_NUM_THREADS=1 keeps the single `lean`
# process on one thread.  Where `lockf` exists (macOS, BSD), all heavy steps take the lock /tmp/bio-works-heavy.lock, so that
# two verification scripts never compute at the same time.
set -eu
cd "$(dirname "$0")"
export LEAN_NUM_THREADS=1
L() { if command -v lockf > /dev/null; then lockf -k "${HEAVY_LOCK:-/tmp/bio-works-heavy.lock}" "$@"; else "$@"; fi; }
log=verify_all.log
: > "$log"
say() { echo "$*" | tee -a "$log"; }

order=$(python3 -B order.py)
n=$(echo "$order" | wc -l | tr -d ' ')
own=$(echo "$order" | grep -c '^Frontiers\.')

say "== toolchain: $(cat lean-toolchain)"
say "== 1. build: $n modules, one at a time ($own of this project, $((n - own)) reused from ../turner-designability)"
for m in $order; do
  if L lake build "$m" > .build_out 2>&1; then
    grep -E '(✔|ℹ|⚠) .*(Built|Replayed) '"$m"'( |$)' .build_out | sed 's/^/   /' | tee -a "$log" || true
    if grep -q -E '^warning' .build_out; then say "   warnings in $m"; grep -E '^warning' .build_out | tee -a "$log"; fi
  else
    cat .build_out | tee -a "$log"; say "build FAILED at $m"; exit 1
  fi
done
L lake build > .build_out 2>&1 || { cat .build_out; say "final lake build FAILED"; exit 1; }
tail -n 1 .build_out | tee -a "$log"
rm -f .build_out

say "== 2. leanchecker, one module at a time"
for m in $order; do
  L lake env leanchecker "$m" >> "$log" 2>&1 || { say "leanchecker FAILED: $m"; exit 1; }
  say "   replayed $m"
done

say "== 3. axiom audit"
L lake env lean audit/Headline.lean > audit/axioms.txt 2>&1 || { cat audit/axioms.txt; say "audit FAILED"; exit 1; }
python3 - <<'PY' | tee -a "$log"
import re
want = re.findall(r"^#print axioms (\S+)", open("audit/Headline.lean").read(), re.M)
text = re.sub(r"\n\s+", " ", open("audit/axioms.txt").read())
ok, seen = {"propext", "Classical.choice", "Quot.sound"}, {}
for line in text.splitlines():
    m = re.match(r"'(?:Frontiers\.)?(\S+)' depends on axioms: \[(.*)\]", line)
    k = re.match(r"'(?:Frontiers\.)?(\S+)' does not depend on any axioms", line)
    if m: seen[m.group(1)] = set(x.strip() for x in m.group(2).split(","))
    elif k: seen[k.group(1)] = set()
bad = [t for t in want if t not in seen or not seen[t] <= ok]
print(f"   {len(want)} headline theorems, used axioms: {sorted(set().union(*seen.values()))}")
if bad: print("AXIOM AUDIT FAILED:", bad)
PY
if grep -q "AXIOM AUDIT FAILED" "$log"; then exit 1; fi

say "== 4. source scan"
files=$(for m in $order; do f=$(echo "$m" | tr . /).lean; case $m in (Frontiers.*) echo "$f";; (*) echo "../../turner-designability/formal/$f";; esac; done)
if grep -n -E '\b(sorry|admit|native_decide|axiom|implemented_by|extern|bv_decide|ofReduceBool|unsafe|opaque)\b' $files | tee -a "$log" | grep -q .; then
  say "forbidden tokens found"; exit 1
fi
say "   $n files: no sorry, admit, native_decide, axiom, implemented_by, extern, bv_decide, ofReduceBool, unsafe or opaque"

say "== 5. parameter audit"
python3 -B ../../turner-designability/tools/check_full_params.py > .param_out 2>&1 || { cat .param_out | tee -a "$log"; rm -f .param_out; say "audit of the free energies FAILED"; exit 1; }
sed 's/^/   /' .param_out | tee -a "$log"
python3 -B ../tools/check_enthalpies.py > .param_out 2>&1 || { cat .param_out | tee -a "$log"; rm -f .param_out; say "audit of the enthalpies FAILED"; exit 1; }
sed 's/^/   /' .param_out | tee -a "$log"; rm -f .param_out
say "== all checks passed"
