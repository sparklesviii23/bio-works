#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
PY="${PY:-/Users/vii/Projects/bio/heart-regeneration/.venv/bin/python}"
"$PY" -m src.fetch_and_audit_inputs
"$PY" -m src.fetch_snrna_holdouts
"$PY" -m src.module1_causal_isogenic_discovery
"$PY" -m src.module2_apoech_patient_and_sporadic_resilience
"$PY" -m src.module3_multicohort_ad_vs_huntington_specificity
"$PY" -m src.module4_single_nucleus_511brain_holdout
"$PY" -m src.build_explorer
"$PY" -m src.build_reports
"$PY" -m pytest -q
"$PY" audit/independent_verify.py
