#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PY="${PY:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

echo "==> Running Modules 1-4"
"$PY" -m src.fetch_and_audit_data
"$PY" -m src.module1_gsecretase_out_of_assay
"$PY" -m src.module2_tdp43_cryptic_axon_bridge
"$PY" -m src.module3_myelin_iron_ferroptosis_triad
"$PY" -m src.module4_synthesis_provenance

echo "==> Building Offline HTML Explorer & Reports"
"$PY" -m src.build_explorer
"$PY" -m src.build_reports

echo "==> Compiling LaTeX PDF"
(cd paper && "$TECTONIC" tdp43_myelin_iron_gsecretase_identifiability.tex)

echo "==> Running Automated Tests & Strict Audit Gate"
"$PY" -m pytest -q tests/
"$PY" -m audit.independent_verify
