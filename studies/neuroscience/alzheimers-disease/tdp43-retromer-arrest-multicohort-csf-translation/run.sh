#!/usr/bin/env bash
set -euo pipefail
PY=/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python
$PY -m src.module1_causal_tardbp_regulon_and_positive_control
$PY -m src.module2_multicohort_ad_hd_holdout
$PY -m src.module3_csf_proxies_and_trial_ceiling
$PY -m src.build_reports
$PY -m src.build_explorer
$PY -m pytest -q
$PY audit/independent_verify.py
