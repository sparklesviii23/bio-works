#!/bin/sh
# Check one file without writing anything (one thread, memory limit, shared lock).
cd "$(dirname "$0")" && exec lockf -k /tmp/bio-works-heavy.lock env LEAN_NUM_THREADS=1 lake env lean -M 20000 "$@"
