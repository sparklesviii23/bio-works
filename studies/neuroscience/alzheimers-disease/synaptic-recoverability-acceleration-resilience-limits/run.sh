#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PY="${PY:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

echo "==> Running Modules 1-4"
"$PY" -m src.fetch_and_audit_inputs
"$PY" -m src.module1_flagship_acceleration_discovery
"$PY" -m src.module2_irreversibility_and_synaptic_restoration
"$PY" -m src.module3_resilience_failure_and_subtypes
"$PY" -m src.module4_memory_access_vs_erasure_and_synthesis

echo "==> Building Offline HTML Explorer & Reports"
"$PY" -m src.build_explorer
"$PY" -m src.build_reports

echo "==> Compiling LaTeX PDF"
(cd paper && "$TECTONIC" synaptic_recoverability_acceleration_limits.tex)

echo "==> Running Automated Tests & Strict Audit Gate"
"$PY" -m pytest -q tests/
"$PY" -m audit.independent_verify
