#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PY="${PY:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

echo "==> Running Modules 1-4"
"$PY" -m src.module1_apoe2_dynamics
"$PY" -m src.module2_sleep_glymphatic
"$PY" -m src.module3_antimicrobial_trap
"$PY" -m src.module4_human_multiomics

echo "==> Running Synthesis, Offline Explorer, and Reports"
"$PY" -m src.synthesis_deep
"$PY" -m src.build_explorer
"$PY" -m src.build_reports

echo "==> Compiling LaTeX PDFs"
(cd paper && "$TECTONIC" alzheimer_deep_mechanisms.tex && "$TECTONIC" unified_theoretical_manuscript.tex)

echo "==> Running Test Suite & Independent Audit"
"$PY" -m pytest -q tests/
"$PY" -m audit.independent_verify
