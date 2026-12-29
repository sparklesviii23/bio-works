#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ "${1:-}" = "--sources" ]; then
    python verify_sources.py
fi
python recovery_paths.py
python memory.py
python discriminate.py
python build.py
python -m unittest -v test_recovery
