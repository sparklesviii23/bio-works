#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ -z "${PYTHON:-}" ]; then
    sibling="../amyloid-paradox-identifiability/trajectories/.venv/bin/python"
    alt="/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python"
    if [ -x "$sibling" ]; then
        PY="$sibling"
    elif [ -x "$alt" ]; then
        PY="$alt"
    else
        PY="python3"
    fi
else
    PY="$PYTHON"
fi
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1

echo "=== Running 7 Mysteries Engine ==="
"$PY" -m src.mystery1_trigger
"$PY" -m src.mystery2_apoe4
"$PY" -m src.mystery3_vulnerability
"$PY" -m src.mystery4_tau_spread
"$PY" -m src.mystery5_resilience
"$PY" -m src.mystery6_copathology
"$PY" -m src.mystery7_wildcards
"$PY" -m src.unified_synthesis
"$PY" -m src.figures
"$PY" -m src.build_explorer
"$PY" -m src.build_reports
"$PY" -m pytest -q tests/test_all_mysteries.py
"$PY" -m audit.independent_verify
du -sh .
