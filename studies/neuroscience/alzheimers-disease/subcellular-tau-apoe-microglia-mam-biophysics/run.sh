#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PY="${PY:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

echo "==> Running Problems 1-8"
"$PY" -m src.p1_tau_strain_selection
"$PY" -m src.p2_tau_llps_cliff
"$PY" -m src.p3_endosomal_apoe4_ph
"$PY" -m src.p4_microglial_chokepoint
"$PY" -m src.p5_mam_collision
"$PY" -m src.p6_gsecretase_markov
"$PY" -m src.p7_tripartite_astrocyte
"$PY" -m src.p8_tau_endosomal_escape

echo "==> Running Synthesis, Offline Explorer, and Reports"
"$PY" -m src.synthesis_nanoscale
"$PY" -m src.build_explorer
"$PY" -m src.build_reports

echo "==> Compiling Publication-Quality Manuscript PDF"
(cd paper && "$TECTONIC" alzheimer_nanoscale_biophysics.tex)

echo "==> Running Tests & Independent Audit"
"$PY" -m pytest -q tests/
"$PY" -m audit.independent_verify
