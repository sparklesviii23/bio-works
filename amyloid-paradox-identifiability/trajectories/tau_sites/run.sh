#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ -z "${PYTHON:-}" ]; then
    if [ -x ../.venv/bin/python ]; then PYTHON=../.venv/bin/python; else PYTHON=python3; fi
fi
"$PYTHON" candidates.py
"$PYTHON" figure.py
"$PYTHON" -m unittest -q test_candidates
