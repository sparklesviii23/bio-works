#!/bin/sh
set -eu
cd "$(dirname "$0")"
node analyze.js
node micro/contrasts.js > micro/results.json
node build.js
node --test test_theory.js micro/test_micro.js
if [ "${1:-}" = "--full" ]; then
  PYTHON="${PYTHON:-python3}"
  "$PYTHON" verify_bounds.py
  "$PYTHON" paper_figures.py
  tectonic second_wave.tex
  "$PYTHON" smoke.py
fi
