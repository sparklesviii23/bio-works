#!/bin/sh
# Build modules in dependency order, strictly one at a time, with one thread.
#   ./build.sh                  everything
#   ./build.sh Tier1.Grammar    this module and its imports
# The shared lock of the projects in this folder is taken once for the whole run.
set -eu
cd "$(dirname "$0")"
if [ "${BIO_LOCKED:-}" != 1 ]; then exec lockf -k /tmp/bio-works-heavy.lock env BIO_LOCKED=1 ./build.sh "$@"; fi
export LEAN_NUM_THREADS=1
out=$(mktemp)
trap 'rm -f "$out"' EXIT
for m in $(python3 -B order.py "$@"); do
  lake build "$m" > "$out" 2>&1 || { cat "$out"; echo "FAILED: $m"; exit 1; }
  grep -E '(✔|ℹ|⚠) .*Built '"$m"'( |$)' "$out" || true
  grep -A6 -E '^(warning|info)' "$out" | grep -v '^info: .*URL' || true
done
