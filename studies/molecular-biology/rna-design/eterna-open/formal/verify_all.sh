#!/bin/sh
# One-command verification of the Lean part.  Output: verify_all.log (with times and peak memory) and audit/axioms.txt.
#   1. lake clean, then build, one module at a time, one thread     2. leanchecker: kernel replay of every module, one after the other
#   3. axioms of the headline theorems                              4. scan for forbidden tokens
#   5. certificates are reproduced byte for byte from ../results/*.tree; the trees are reproduced by the C++ prover
#   6. files of the energy model = recorded checksums (VENDORED.sha256); parameter tables = rna_turner2004.par
# Every heavy step holds /tmp/bio-works-heavy.lock.  The Lake of Lean 4.34.0-rc1 has no job limit, hence one `lake build MODULE` at a time.
# Author: Pomirleanu Vlad-Andrei
set -eu
cd "$(dirname "$0")"
export LEAN_NUM_THREADS=1 PYTHONDONTWRITEBYTECODE=1
log=verify_all.log; : > "$log"; tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
say() { echo "$*" | tee -a "$log"; }
heavy() { lockf -k /tmp/bio-works-heavy.lock /usr/bin/time -l "$@" > "$tmp/out" 2>&1; }
usage() { awk '/ real /{t=$1} /maximum resident/{m=$1} END{printf "%.1f s, peak %.2f GB", t, m/1e9}' "$tmp/out"; }
mods="Turner.Energy Turner.ZukerSound Turner.Refute FullTurner.Params FullTurner.Model FullTurner.ZukerSound FullTurner.Refute Motif.Decomposition Motif.MotifSoundness Motif.P78V1 Motif.P91V1 Motif.P97V1 Motif.P100V1 Motif.P87V2 Motif.NatTRNA Motif.Nat5S Motif.NatSRP"

say "== $(date '+%Y-%m-%d %H:%M')  toolchain: $(cat lean-toolchain); $(lean --version)"
n=$(ls Turner/*.lean FullTurner/*.lean Motif/*.lean | wc -l | tr -d ' '); [ "$n" = "$(echo $mods | wc -w | tr -d ' ')" ] || { say "module list incomplete"; exit 1; }
say "== 1. lake clean; build: $n modules, one at a time, LEAN_NUM_THREADS=1"
lake clean
for m in $mods; do
  if heavy lake build "$m"; then say "   built $m ($(usage))"; if grep -q '^warning' "$tmp/out"; then grep '^warning' "$tmp/out" | tee -a "$log"; fi
  else tee -a "$log" < "$tmp/out"; say "build FAILED at $m"; exit 1; fi
done
heavy lake build || { say "final build FAILED"; exit 1; }
grep 'Build completed' "$tmp/out" | tee -a "$log"
say "== 2. leanchecker, one module at a time"
for m in $mods; do heavy lake env leanchecker "$m" || { tee -a "$log" < "$tmp/out"; say "leanchecker FAILED: $m"; exit 1; }; say "   replayed $m ($(usage))"; done
say "== 3. axiom audit"
lockf -k /tmp/bio-works-heavy.lock lake env lean audit/Headline.lean > audit/axioms.txt 2>&1 || { cat audit/axioms.txt; say "audit FAILED"; exit 1; }
python3 -I - <<'P' | tee -a "$log"
import re
want = re.findall(r"^#print axioms (\S+)", open("audit/Headline.lean").read(), re.M); text = re.sub(r"\n\s+", " ", open("audit/axioms.txt").read()); ok = {"propext", "Classical.choice", "Quot.sound"}; seen = {}
for l in text.splitlines():
    m = re.match(r"'Motif\.(\S+)' depends on axioms: \[(.*)\]", l); k = re.match(r"'Motif\.(\S+)' does not depend on any axioms", l)
    if m: seen[m.group(1)] = {x.strip() for x in m.group(2).split(",")}
    elif k: seen[k.group(1)] = set()
bad = [t for t in want if t not in seen or not seen[t] <= ok]
for t in want: print(f"   {t}: {sorted(seen.get(t, {'MISSING'}))}")
print("AXIOM AUDIT FAILED" if bad else f"   {len(want)} theorems, only propext, Classical.choice, Quot.sound")
P
if grep -q 'AXIOM AUDIT FAILED' "$log" || ! grep -q ' theorems, only propext, Classical.choice, Quot.sound$' "$log"; then say "axiom audit FAILED"; exit 1; fi
say "== 4. source scan"
if grep -n -E '\b(sorry|admit|axiom|native_decide|unsafe|implemented_by|extern|bv_decide|ofReduceBool|opaque|sorryAx)\b' Turner/*.lean FullTurner/*.lean Motif/*.lean audit/*.lean | tee -a "$log" | grep -q .; then say "forbidden tokens found"; exit 1; fi
say "   none of sorry, admit, axiom, native_decide, unsafe, implemented_by, extern, bv_decide, ofReduceBool, opaque"
say "== 5. certificates from the saved trees"
mkdir "$tmp/c"; lockf -k /tmp/bio-works-heavy.lock ../.venv/bin/python -B ../tools/gen_lean_certs.py "$tmp/c" | sed 's/^/   /' | tee -a "$log"
for m in P78V1 P91V1 P97V1 P100V1 P87V2 NatTRNA Nat5S NatSRP; do cmp "$tmp/c/$m.lean" "Motif/$m.lean" || { say "certificate $m NOT reproduced"; exit 1; }; done; say "   8 Lean certificate files reproduced byte for byte"
(cd ../tools && c++ -O3 -march=native -std=c++17 -w -I../methods/include -o motif_refute motif_refute.cpp)
for k in 78_V1:1 91_V1:1 97_V1:1 100_V1:1 87_V2:8; do t=${k%:*}; seed=${k#*:}
  mot=$(sed -n 's/^MOTIF //p' "../results/p$t.tree"); (cd ../tools && lockf -k /tmp/bio-works-heavy.lock ./motif_refute "$mot" "$tmp/c/$t.tree" "$seed" > /dev/null 2>&1) && cmp "$tmp/c/$t.tree" "../results/p$t.tree" || { say "tree $t NOT reproduced"; exit 1; }
done; say "   5 trees reproduced byte for byte by motif_refute"
n=0; for k in nat_tRNA:tRNA nat_5S:5s nat_SRP:srp; do t="../results/${k%:*}.tree"; f=$(grep -l -F -x -e "$(head -1 "$t")" ../results/archiveII/"${k#*:}"/certs/*.tree | head -1) || true
  if [ -n "$f" ] && cmp -s "$f" "$t"; then n=$((n + 1)); else say "tree ${k%:*} not found in the benchmark or different (${f:-no file})"; exit 1; fi; done
say "   $n trees of natural RNAs equal the certificates of the ArchiveII benchmark"
say "== 6. energy model and parameters"
shasum -a 256 -c VENDORED.sha256 > "$tmp/v" 2>&1 || { tee -a "$log" < "$tmp/v"; say "files of the energy model CHANGED"; exit 1; }; say "   $(grep -c ': OK$' "$tmp/v") files of the energy model equal their recorded checksums"
(cd ../tools && python3 -B check_full_params.py) | sed 's/^/   /' | tee -a "$log"; grep -q 'full model: .* agree with rna_turner2004.par' "$log" || { say "parameter check FAILED"; exit 1; }
say "== all checks passed"
