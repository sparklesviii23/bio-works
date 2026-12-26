#!/bin/sh
# Build modules in dependency order (lake builds independent imports in parallel).
#   ./build.sh                 everything
#   ./build.sh Modified.Energy this module and its imports
set -eu
cd "$(dirname "$0")"
# Optional: HEAVY_LOCK = lock file shared with other projects; CAP_KB = resident-memory cap per process (rsscap.sh).
slot() { if [ -n "${HEAVY_LOCK:-}" ] && command -v lockf > /dev/null; then lockf -k "$HEAVY_LOCK" "$@"; else "$@"; fi; }
cap() { if [ -n "${CAP_KB:-}" ]; then ./rsscap.sh "$@"; else "$@"; fi; }
for m in $(python3 order.py "$@"); do
  slot cap lake build "$m" > .build_out 2>&1 || { cat .build_out; rm -f .build_out; echo "FAILED: $m"; exit 1; }
  grep -E '(✔|ℹ|⚠) .*(Built|Replayed) '"$m"'( |$)' .build_out || true
  grep -A12 -E '^(warning|info|error)' .build_out | grep -v '^info: .*URL' || true
done
rm -f .build_out
