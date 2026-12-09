#!/bin/sh
# Check one file without writing anything (one thread, memory limit, shared lock).
cd "$(dirname "$0")"
L() { if command -v lockf > /dev/null; then lockf -k "${HEAVY_LOCK:-/tmp/bio-works-heavy.lock}" "$@"; else "$@"; fi; }
L env LEAN_NUM_THREADS=1 lake env lean -M 5000 "$@"
