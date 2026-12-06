#!/bin/sh
# Replay the runtime certificates of the wobble-model theorems.
#
# Usage: sh witnesses/replay.sh [y19-unit|y19-weighted|y16|y15|seam12|all]
#
# Each check decompresses its inputs into a fresh temporary directory and runs
# a Lean checker from formal/WobbleModels against them. The implication from the
# Boolean checks to the theorem is kernel-checked; the Boolean checks themselves
# (chart validity, clause reasons, LRAT) run as compiled Lean code.
#
# Requirements: the Lean project in formal/ must be built (lake build), and
# xz, tar and a C++17 compiler must be available.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
formal="$root/formal"
w="$here/wobble"

LEAN_PATH=$(cd "$formal" && lake env printenv LEAN_PATH)
export LEAN_PATH
LEAN=$(cd "$formal" && lake env which lean)

unpack() { # unpack <source.xz or split prefix> <destination>
  if [ -f "$1" ]; then xz -dc "$1" > "$2"; else cat "$1".part* | xz -dc > "$2"; fi
}

run_lean() { # run_lean <dir> <lean source text>
  printf '%s\n' "$2" > "$1/Check.lean"
  (cd "$1" && "$LEAN" Check.lean)
}

bounds() { # bounds <dir>: compile the untrusted upper-bound table generator
  c++ -O3 -std=c++17 "$root/witnesses/tools/g1_word_bounds.cpp" -o "$1/bounds"
}

y19_unit() {
  d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
  echo "== Y19 (1,684 sites), unit model: SixPair.Chart.Archive.run"
  unpack "$w/y19-unit/full.cnf.xz" "$d/full.cnf"
  unpack "$w/y19-unit/reasons.xz" "$d/reasons"
  unpack "$w/y19-unit/full.lrat.xz" "$d/full.lrat"
  run_lean "$d" 'import WobbleModels.G1ArchiveRun
#print axioms SixPair.Chart.Semantics.concrete_exclusion
#eval SixPair.Chart.Archive.run'
  rm -rf "$d"; trap - EXIT
}

y19_weighted() {
  d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
  echo "== Y19 (1,684 sites), weighted model: SixPair.WeightedCompact.run"
  for f in compact.cnf compact.gates compact.reasons compact.lrat; do
    unpack "$w/y19-weighted/$f.xz" "$d/$f"
  done
  run_lean "$d" 'import WobbleModels.G1WeightedCompactRun
#print axioms SixPair.WeightedCompact.result
#eval SixPair.WeightedCompact.run'
  rm -rf "$d"; trap - EXIT
}

y16() {
  d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
  echo "== Y16 (1,420 sites), both models, and every arm length >= 16"
  for f in compact.cnf compact.gates compact.reasons; do unpack "$w/y16/$f.xz" "$d/$f"; done
  unpack "$w/y19-weighted/compact.cnf.xz" "$d/source.cnf"
  unpack "$w/y19-weighted/compact.lrat.xz" "$d/source.lrat"
  unpack "$w/y16/groups.tar.xz" "$d/groups.tar"
  (cd "$d" && tar -xf groups.tar && rm groups.tar)
  run_lean "$d" 'import WobbleModels.G1UniformUpper
#print axioms SixPair.ShortRun.certificate
#eval SixPair.ShortRun.run
def upper : IO Unit := do
  let _ ← SixPair.UniformY.upperCertificate
  IO.println "accepted: no design in either model for every uniform arm length 16 + k"
#eval upper'
  rm -rf "$d"; trap - EXIT
}

y15() {
  d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
  echo "== Uniform Y, arm lengths 1 through 15: designs in both models"
  cp "$w/y15/"* "$d/"
  bounds "$d"
  for name in single word; do "$d/bounds" "$d/$name.bin" < "$d/$name.in"; done
  run_lean "$d" 'import WobbleModels.G1UniformPositive
def lower : IO Unit := do
  let _ ← SixPair.UniformY.lowerCertificate
  IO.println "accepted: designs in both models for every uniform arm length through 15"
#eval lower'
  rm -rf "$d"; trap - EXIT
}

seam12() {
  d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
  echo "== Seam 12: the 1,418-site source is designed in both models"
  cp "$w/seam12/seam12-source.db" "$w/seam12/seam12-word.txt" "$w/seam12/seam12-bounds.in" "$d/"
  bounds "$d"
  "$d/bounds" "$d/seam12-bounds.bin" < "$d/seam12-bounds.in"
  run_lean "$d" 'import WobbleModels.Seam12Witness
def check : IO Unit := do
  let _ ← SixPair.Seam12Witness.certificate
  IO.println "accepted: unit and weighted unique design of the seam-12 source"
#eval check'
  rm -rf "$d"; trap - EXIT
}

case "${1:-all}" in
  y19-unit) y19_unit ;;
  y19-weighted) y19_weighted ;;
  y16) y16 ;;
  y15) y15 ;;
  seam12) seam12 ;;
  all) y15; seam12; y19_unit; y19_weighted; y16 ;;
  *) echo "unknown check: $1" >&2; exit 2 ;;
esac
