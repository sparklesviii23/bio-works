#!/bin/sh
set -eu
cd "$(dirname "$0")"
python analysis_dual.py
python screen.py
python diagnostics.py
python build.py
python -m unittest -v test_dual
