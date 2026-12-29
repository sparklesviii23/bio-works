#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ "${1:-}" = "--sources" ]; then
    python human.py
fi
python contrast.py
python persistence.py
python forecast.py
python build.py
python -m unittest -v test_synaptic
