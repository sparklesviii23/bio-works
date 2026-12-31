#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
PY="${PY:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
"$PY" -m src.fetch_and_audit_inputs
"$PY" -m src.module1_cryoem_mwc_kernel
"$PY" -m src.module2_blind_multiscaffold_validation
"$PY" -m src.module3_heterozygote_rescue_and_human_csf
"$PY" -m src.build_explorer
"$PY" -m src.build_reports
"$PY" -m pytest -q
"$PY" audit/independent_verify.py
