#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PY="${PY:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

echo "==> Running Bypasses 1-5"
"$PY" -m src.bypass1_aging_tiebreaker
"$PY" -m src.bypass2_apoe2_lipid_physics
"$PY" -m src.bypass3_phase3_deconvolution
"$PY" -m src.bypass4_optical_vs_death
"$PY" -m src.bypass5_premci_flicker

echo "==> Running Synthesis, Offline Explorer, and Reports"
"$PY" -m src.synthesis_bypasses
"$PY" -m src.build_explorer
"$PY" -m src.build_reports

echo "==> Compiling LaTeX PDF"
(cd paper && "$TECTONIC" alzheimer_theoretical_bypasses.tex)

echo "==> Running Test Suite & Independent Audit"
"$PY" -m pytest -q tests/
"$PY" -m audit.independent_verify
