#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
PY_SYM="${PY_SYM:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_TEST="${PY_TEST:-/Users/vii/Projects/bio/heart-regeneration/.venv/bin/python}"

cd "$ROOT"
"$PY_SYM" -m src.module0_millennium12_scout
"$PY_SYM" -m src.module1_symbolic_theorems
"$PY_SYM" -m src.module2_fetch_and_audit_data
"$PY_SYM" -m src.module3_pdb_geometry_and_zeroshot_audit
"$PY_SYM" -m src.module4_specificity_epistasis_holdouts
"$PY_SYM" -m src.module5_human_proteome_and_design_blueprint
"$PY_SYM" -m src.build_explorer
"$PY_SYM" -m src.build_reports
"$PY_TEST" -m pytest -q "$ROOT/tests/test_programmable_protease.py"
"$PY_SYM" "$ROOT/audit/independent_verify.py"
