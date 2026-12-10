#!/bin/sh
# One-command verification of the Lean part.  Output: verify_all.log (times and peak memory of every step) and
# audit/axioms.txt.
#   1. lake clean, then build every module (lake schedules independent modules in parallel)
#   2. leanchecker: kernel replay of every module, JOBS modules at a time
#   3. axioms of the headline theorems (audit/Headline.lean): only propext, Classical.choice, Quot.sound
#   4. scan of the sources for forbidden tokens
#   5. parameters: ViennaRNA files = recorded checksums; Turner 2004 file = the file of ../turner-designability;
#      Modified/Params.lean = data/mod_params.json (216 entries); NonCanonical hpNN, ilNN = rna_turner2004.par
#   6. every generated certificate file is reproduced byte for byte by its generator
#   7. the sibling projects read by this one were not written during the run
# Execution mode (environment): BUILD = parallel (default: one lake build of everything) or sequential (one module at a
# time); JOBS = number of parallel leanchecker processes (default: number of cores);
# CAP_KB = optional resident-memory cap per process (formal/rsscap.sh; default none); HEAVY_LOCK = optional lock file shared
# with other projects (default none).  Each Lean process keeps Lean's own limit -M 10000 (lakefile.toml).
# Author: Pomirleanu Vlad-Andrei
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
JOBS=${JOBS:-$(sysctl -n hw.ncpu 2>/dev/null || nproc)}
log=verify_all.log; : > "$log"; tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
start=$(date +%s); touch "$tmp/start"
say() { echo "$*" | tee -a "$log"; }
lockrun() { if [ -n "${HEAVY_LOCK:-}" ]; then lockf -k "$HEAVY_LOCK" "$@"; else "$@"; fi; }
export LC_ALL=C
# Timing and peak memory with GNU time (-v, kB) where available, else BSD time (-l, bytes).
if [ -n "${GNU_TIME:-}" ] || /usr/bin/time -v true > /dev/null 2>&1; then TIMER="${GNU_TIME:-/usr/bin/time} -v"; else TIMER="/usr/bin/time -l"; fi
heavy() { lockrun $TIMER sh -c 'cd "$1" && shift && if [ -n "${CAP_KB:-}" ]; then ./rsscap.sh "$@"; else "$@"; fi' sh "$PWD" "$@" > "$tmp/out" 2>&1; }
usage() { awk '/Elapsed \(wall clock\)/{n=split($NF,a,":"); for(i=1;i<=n;i++) t=60*t+a[i]} / real /{t=$1}
  /Maximum resident set size \(kbytes\)/{m=$NF*1024} /maximum resident set size/{m=$1} END{printf "%.1f s, peak %.2f GB", t, m/1e9}' "$tmp/out"; }
peak() { awk '/Maximum resident set size \(kbytes\)/{m=$NF*1024} /maximum resident set size/{m=$1} END{printf "%.0f\n", m}' "$tmp/out"; }
maxpeak=0; note() { p=$(peak); [ "$p" -gt "$maxpeak" ] && maxpeak=$p; return 0; }
mods=$(python3 -B order.py)
own=$(echo "$mods" | grep -E '^(Modified|ComplexKnots|NonCanonical)\.' | wc -l | tr -d ' ')

say "== $(date '+%Y-%m-%d %H:%M')  toolchain: $(cat lean-toolchain); $(lean --version)"
say "== 1. lake clean; build $(echo "$mods" | wc -l | tr -d ' ') modules ($own of this project, the rest read from ../turner-designability and ../rna-switches-and-knots), in parallel"
# A bare Lake clean also deletes dependency build caches on this toolchain.
lake clean rna_mod_and_knots
if [ "${BUILD:-parallel}" = sequential ]; then
  # one module at a time, in dependency order (bounded memory: one Lean process at a time)
  for m in $mods; do
    if heavy lake build "$m"; then note; say "   built $m ($(usage))"; grep '^warning' "$tmp/out" | grep -v 'simp argument is unused' | tee -a "$log" || true
    else tee -a "$log" < "$tmp/out"; say "build FAILED at $m"; exit 1; fi
  done
  heavy lake build Modified ComplexKnots NonCanonical || { tee -a "$log" < "$tmp/out"; say "final build FAILED"; exit 1; }
elif heavy lake build Modified ComplexKnots NonCanonical; then note; say "   built all modules ($(usage))"
else tee -a "$log" < "$tmp/out"; say "build FAILED"; exit 1; fi
grep -E '^(warning|error)' "$tmp/out" | tee -a "$log" || true
grep -E 'Built (Modified|ComplexKnots|NonCanonical)\.' "$tmp/out" | sed 's/^/   /' | tee -a "$log" || true
grep 'Build completed' "$tmp/out" | tee -a "$log"

say "== 2. leanchecker, $JOBS modules at a time"
mkdir "$tmp/lc"
echo "$mods" | TIMER="$TIMER" xargs -P "$JOBS" -I{} sh -c '
  if $TIMER lake env leanchecker "$1" > "$2/$1.out" 2>&1; then echo ok > "$2/$1.st"; else echo FAILED > "$2/$1.st"; fi' sh {} "$tmp/lc"
for m in $mods; do
  cp "$tmp/lc/$m.out" "$tmp/out"
  [ "$(cat "$tmp/lc/$m.st")" = ok ] || { tee -a "$log" < "$tmp/out"; say "leanchecker FAILED: $m"; exit 1; }
  note; say "   replayed $m ($(usage))"
done

say "== 3. axiom audit"
heavy lake env lean audit/Headline.lean || { tee -a "$log" < "$tmp/out"; say "audit FAILED"; exit 1; }
sed '/^[[:space:]]*Command being timed:/,$d' "$tmp/out" | grep -v -E '^ +[0-9]+ +[a-z ]+$|^ +[0-9.]+ real ' > audit/axioms.txt || true
python3 -B - <<'P' | tee -a "$log"
import re
want = re.findall(r"^#print axioms (\S+)", open("audit/Headline.lean").read(), re.M)
text = re.sub(r"\n\s+", " ", open("audit/axioms.txt").read()); ok = {"propext", "Classical.choice", "Quot.sound"}; seen = {}
for l in text.splitlines():
    m = re.match(r"'(\S+)' depends on axioms: \[(.*)\]", l); k = re.match(r"'(\S+)' does not depend on any axioms", l)
    if m: seen[m.group(1)] = {x.strip() for x in m.group(2).split(",")}
    elif k: seen[k.group(1)] = set()
bad = [t for t in want if t not in seen or not seen[t] <= ok]
for t in want: print(f"   {t}: {sorted(seen.get(t, {'MISSING'}))}")
print("AXIOM AUDIT FAILED" if bad else f"   {len(want)} theorems, only propext, Classical.choice, Quot.sound")
P
grep -q ' theorems, only propext, Classical.choice, Quot.sound$' "$log" || { say "axiom audit FAILED"; exit 1; }

say "== 4. source scan"
src="Modified/*.lean ComplexKnots/*.lean NonCanonical/*.lean audit/*.lean"
if grep -n -E '\b(sorry|admit|axiom|native_decide|unsafe|implemented_by|extern|bv_decide|ofReduceBool|opaque|sorryAx)\b' $src | grep -v '^audit/Headline.lean:.*#print axioms' | tee -a "$log" | grep -q .; then
  say "forbidden tokens found"; exit 1; fi
say "   no sorry, admit, axiom, native_decide, unsafe, implemented_by, extern, bv_decide, ofReduceBool, opaque"
if grep -rn -I -E '\b(Claude|Anthropic|ChatGPT|OpenAI|GPT|LLM|Copilot|Gemini)\b|\bAI\b|artificial intelligence|language model|Co-Authored-By' \
    --exclude-dir=.lake --exclude=verify_all.sh --exclude=verify_all.log --exclude=reproduce.log .. | tee -a "$log" | grep -q .; then say "AI mention found"; exit 1; fi
for f in $src; do grep -q 'Author: Pomirleanu Vlad-Andrei' "$f" || { say "no author line: $f"; exit 1; }; done
say "   no AI mentions in the project; every Lean file names its author, Pomirleanu Vlad-Andrei"
nthm=$(cat $src | grep -c -E '^(private )?theorem ' || true)
say "   $(echo $src | xargs ls | wc -l | tr -d ' ') Lean files of this project, $nthm theorems"

say "== 5. parameters"
(cd ../data/vienna && shasum -a 256 -c SHA256SUMS) > "$tmp/v" 2>&1 || { tee -a "$log" < "$tmp/v"; say "ViennaRNA files CHANGED"; exit 1; }
say "   $(grep -c ': OK$' "$tmp/v") ViennaRNA parameter files equal their recorded checksums"
cmp ../data/vienna/rna_turner2004.par ../../turner-designability/data/vienna/rna_turner2004.par || { say "rna_turner2004.par differs from ../turner-designability"; exit 1; }
say "   rna_turner2004.par is byte-identical to the file of ../turner-designability"
python3 -B ../tools/gen_mod_lean.py --check | sed 's/^/   /' | tee -a "$log" || { say "Modified/Params.lean check FAILED"; exit 1; }
python3 -B ../tools/check_nc_params.py | sed 's/^/   /' | tee -a "$log" || { say "NonCanonical parameter check FAILED"; exit 1; }

say "== 6. certificates reproduced by their generators"
gen="Modified/Params.lean Modified/CertsDesigns.lean Modified/CertsM3.lean Modified/CertsM4.lean NonCanonical/CertsNC.lean ComplexKnots/CertKiss22.lean ComplexKnots/CertNested41.lean ComplexKnots/CertGaphp39.lean"
mkdir "$tmp/keep"; for f in $gen; do mkdir -p "$tmp/keep/$(dirname $f)"; cp "$f" "$tmp/keep/$f"; done
restore() { for f in $gen; do cp "$tmp/keep/$f" "$f"; done; }
( cd ../tools && python3 -B gen_mod_lean.py && python3 -B gen_mod_certs.py && python3 -B gen_mod_certs.py m3 && python3 -B gen_m4.py \
  && python3 -B gen_nc_certs.py && python3 -B gen_knot_certs.py ) > "$tmp/g" 2>&1 \
  || { restore; tee -a "$log" < "$tmp/g"; say "a generator FAILED"; exit 1; }
for f in $gen; do cmp -s "$f" "$tmp/keep/$f" || { restore; say "$f NOT reproduced"; exit 1; }; done
say "   $(echo $gen | wc -w | tr -d ' ') generated files reproduced byte for byte"

say "== 7. sibling projects"
changed=$(find ../../turner-designability ../../rna-switches-and-knots ../../eterna-open -newer "$tmp/start" -type f 2>/dev/null | head -5)
[ -z "$changed" ] || { say "files of a sibling project changed during the run: $changed"; exit 1; }
say "   no file of ../turner-designability, ../rna-switches-and-knots, ../eterna-open was written during the run"

say "== summary: $(echo "$mods" | wc -l | tr -d ' ') modules built and replayed, $nthm theorems in this project, peak memory of one process $(echo "$maxpeak" | awk '{printf "%.2f GB", $1/1e9}'), $(( ($(date +%s) - start) / 60 )) min"
say "== all checks passed"
