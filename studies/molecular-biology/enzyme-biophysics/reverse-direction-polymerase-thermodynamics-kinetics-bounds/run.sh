#!/usr/bin/env bash
set -euo pipefail

STUDY_DIR="$(cd "$(dirname "$0")" && pwd)"
PY_SYM="${PY_SYM:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_DATA="${PY_DATA:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

cd "$STUDY_DIR"
mkdir -p .cache_data/pmc .cache_data/dms .cache_data/pdb

echo "=== [1/8] Symbolic Theorems (SymPy) ==="
"$PY_SYM" src/module1_symbolic_theorems.py

echo "=== [2/8] Thg1/TLP vs 4-Class Kinetics Atlas ==="
"$PY_DATA" src/module2_thg1_tlp_vs_5to3_kinetics.py

echo "=== [3/8] 16-PDB Two-Metal-Ion Active-Site Audit ==="
"$PY_DATA" src/module3_pdb16_twometal_audit.py

echo "=== [4/8] 31k Polymerase DMS Radial Audit ==="
"$PY_DATA" src/module4_polymerase_dms_landscape.py

echo "=== [5/8] Four-Class Engineering Blueprint ==="
"$PY_DATA" src/module5_four_class_design_blueprint.py

echo "=== [6/8] Figures, Docs, and LaTeX Source ==="
"$PY_DATA" src/build_reports.py

echo "=== [7/8] Compile PDF & Build Offline Explorer ==="
"$TECTONIC" --outdir paper paper/reverse_direction_polymerase_bounds.tex
"$PY_DATA" src/build_explorer.py

echo "=== [8/8] Pytest & Independent Audit Gate ==="
"$PY_DATA" -m pytest -q tests/test_study.py
"$PY_DATA" audit/independent_verify.py

echo "=== ALL PIPELINE CHECKS PASSED ==="
