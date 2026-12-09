#!/bin/bash
# One-command verification.
#   0. the five sibling projects are unchanged (checksums against data/siblings/baseline.txt)
#   1. clean build (`lake clean` for this package), strictly one module at a time with LEAN_NUM_THREADS=1
#   2. leanchecker: kernel replay of every module, one after the other
#   3. axiom audit of the headline theorems (audit/Headline.lean)
#   4. source scan for forbidden tokens
#   5. parameter audit (rna_turner2004.par = Lean tables)
#   6. the compiled verified programs against enumeration, the C++ engine and RNAfold reference output
#   7. the sibling projects again
#
# `lake clean` without a package name would delete the compiled Mathlib as well, so the name of this package is given.
# The Lake of Lean 4.34.0-rc1 has no job-limit option; modules are built in dependency order, so that every `lake build MODULE` has one job.
# All heavy steps take the lock /tmp/bio-works-heavy.lock that the projects on this machine share, for a few modules at a time.  Memory limit of a `lean` process: 20 GB
# (Complexity.FiniteWobble of ../rna-complexity needs about 11 GB, all other modules less than 9 GB).
set -euo pipefail
cd "$(dirname "$0")"
export LEAN_NUM_THREADS=1
L() { lockf -k /tmp/bio-works-heavy.lock "$@"; }
log=verify_all.log
: > "$log"
say() { echo "$*" | tee -a "$log"; }

siblings() {
  sh ../data/siblings/snapshot.sh > .sib_out
  if cmp -s .sib_out ../data/siblings/baseline.txt; then say "   $(wc -l < .sib_out | tr -d ' ') checksums of the five sibling projects are unchanged"; rm -f .sib_out
  else diff ../data/siblings/baseline.txt .sib_out | head -20 | tee -a "$log"; say "SIBLING PROJECTS CHANGED"; exit 1; fi
}

say "== toolchain: $(cat lean-toolchain)"
say "== 0. sibling projects"
siblings

order=$(python3 -B order.py)
n=$(echo "$order" | wc -l | tr -d ' ')
own=$(echo "$order" | grep -c '^Tier1\.')
say "== 1. clean build: $n modules, one at a time ($own of this project, $((n - own)) read from sibling projects)"
L lake clean rna_tier1_frontiers
[ ! -e .lake/build ] || { say "lake clean left a build folder"; exit 1; }
# a batch of modules under one lock; still one module after the other
build_batch() {
  for m in "$@"; do
    if lake build "$m" > .build_out 2>&1; then
      grep -E '(✔|ℹ|⚠) .*Built '"$m"'( |$)' .build_out | sed 's/^/   /' || true
      case $m in Tier1.*) if grep -q -E '^warning: Tier1/' .build_out; then echo "   warnings in $m"; grep -E '^warning: Tier1/' .build_out; fi;; esac
    else cat .build_out; echo "build FAILED at $m"; exit 1; fi
  done
}
check_batch() {
  for m in "$@"; do
    if lake env leanchecker "$m" > .check_out 2>&1; then cat .check_out; echo "   replayed $m"; else cat .check_out; echo "leanchecker FAILED: $m"; exit 1; fi
  done
}
export -f build_batch check_batch
batches() { f=$1; k=$2; shift 2; while [ $# -gt 0 ]; do L bash -c "$f"' "$@"' _ "${@:1:$k}" 2>&1 | tee -a "$log"; shift $(( $# < k ? $# : k )); done; }
batches build_batch 10 $order
rm -f .build_out

say "== 2. leanchecker, one module at a time"
batches check_batch 8 RNA.Alphabet RNA.Structure $order
rm -f .check_out

say "== 3. axiom audit"
L lake env lean -M 20000 audit/Headline.lean > audit/axioms.txt 2>&1 || { cat audit/axioms.txt; say "audit FAILED"; exit 1; }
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
files="$(python3 -B order.py --files) $(find "$PWD/Tier1" "$PWD/audit" "$PWD/exe" -name '*.lean')"
files=$(echo "$files" | tr ' ' '\n' | sort -u)
if grep -n -E '\b(sorry|admit|native_decide|axiom|implemented_by|extern|bv_decide|ofReduceBool|reduceBool|unsafe|opaque)\b' $files | tee -a "$log" | grep -q .; then
  say "forbidden tokens found"; exit 1
fi
say "   $(echo "$files" | wc -l | tr -d ' ') files: no sorry, axiom, admit, native_decide, unsafe, implemented_by, extern, bv_decide, ofReduceBool or opaque"

say "== 5. parameter audit"
python3 -B ../../turner-designability/tools/check_full_params.py > .param_out 2>&1 || { cat .param_out | tee -a "$log"; rm -f .param_out; say "parameter audit FAILED"; exit 1; }
sed 's/^/   /' .param_out | tee -a "$log"; rm -f .param_out

say "== 6. compiled programs against enumeration and reference output"
L lake build tier1dp > .build_out 2>&1 || { cat .build_out; say "build of the executable FAILED"; exit 1; }
rm -f .build_out
clang++ -std=c++17 -O2 -o ../cpp/enum_dump ../cpp/enum_dump.cpp
python3 -B ../cpp/compare_lean.py 20 > .cmp_out 2>&1 || { cat .cmp_out | tee -a "$log"; say "comparison FAILED"; exit 1; }
sed 's/^/   /' .cmp_out | tee -a "$log"; rm -f .cmp_out

say "== 7. sibling projects"
siblings
say "== all checks passed"
