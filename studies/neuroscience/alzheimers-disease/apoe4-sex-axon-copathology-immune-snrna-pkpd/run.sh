#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PY="${PY:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

echo "==> Running Problems 1-8"
"$PY" -m src.problem1_fl_apoe_domain
"$PY" -m src.problem2_sex_biology
"$PY" -m src.problem3_axon_transport_death
"$PY" -m src.problem4_copathology_crossseeding
"$PY" -m src.problem5_brain_body_axis
"$PY" -m src.problem6_epigenetic_dna_clock
"$PY" -m src.problem7_singlecell_validation
"$PY" -m src.problem8_multitarget_pkpd

echo "==> Running Synthesis, Offline Explorer, and Reports"
"$PY" -m src.synthesis
"$PY" -m src.build_explorer
"$PY" -m src.build_reports

echo "==> Compiling LaTeX PDF"
(cd paper && "$TECTONIC" alzheimer_systemic_cellular_biophysics.tex)

echo "==> Running Automated Tests & Independent Audit"
"$PY" -m pytest -q tests/
"$PY" -m audit.independent_verify
