#!/bin/sh
# Build modules in dependency order, strictly one at a time, with one thread.
#   ./build.sh                          everything
#   ./build.sh Frontiers.Landscape      this module and its imports
set -eu
cd "$(dirname "$0")"
export LEAN_NUM_THREADS=1
out=$(mktemp)
trap 'rm -f "$out"' EXIT
L() { if command -v lockf > /dev/null; then lockf -k "${HEAVY_LOCK:-/tmp/bio-works-heavy.lock}" "$@"; else "$@"; fi; }
for m in $(python3 -B order.py "$@"); do
  L lake build "$m" > "$out" 2>&1 || { cat "$out"; echo "FAILED: $m"; exit 1; }
  grep -E '(✔|ℹ|⚠) .*(Built|Replayed) '"$m"'( |$)' "$out" || true
  grep -A6 -E '^(warning|info)' "$out" | grep -v '^info: .*URL' || true
done
