#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PY="${PY:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

echo "==> Running Frontiers 1-5"
"$PY" -m src.frontier1_aging_clock
"$PY" -m src.frontier2_apoe_atomic
"$PY" -m src.frontier3_subtypes
"$PY" -m src.frontier4_ground_zero
"$PY" -m src.frontier5_percolation

echo "==> Running Synthesis, Offline Explorer, and Reports"
"$PY" -m src.synthesis_five_frontiers
"$PY" -m src.build_explorer
"$PY" -m src.build_reports

echo "==> Compiling LaTeX PDF"
(cd paper && "$TECTONIC" alzheimer_five_frontiers.tex)

echo "==> Running Test Suite & Independent Audit"
"$PY" -m pytest -q tests/
"$PY" -m audit.independent_verify
