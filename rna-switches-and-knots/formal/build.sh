#!/bin/sh
# Build modules in dependency order, strictly one at a time, with one thread.
#   ./build.sh                 everything
#   ./build.sh Switches.Defs   this module and its imports
set -eu
cd "$(dirname "$0")"
export LEAN_NUM_THREADS=1
# Heavy jobs of other projects on the same machine use the same lock, so that at most one of them runs at a time.
slot() { if command -v lockf > /dev/null; then lockf -k "${HEAVY_LOCK:-/tmp/bio-works-heavy.lock}" "$@"; else "$@"; fi; }
for m in $(python3 order.py "$@"); do
  slot lake build "$m" > .build_out 2>&1 || { cat .build_out; rm -f .build_out; echo "FAILED: $m"; exit 1; }
  grep -E '(✔|ℹ|⚠) .*(Built|Replayed) '"$m"'( |$)' .build_out || true
  grep -A6 -E '^(warning|info)' .build_out | grep -v '^info: .*URL' || true
done
rm -f .build_out
