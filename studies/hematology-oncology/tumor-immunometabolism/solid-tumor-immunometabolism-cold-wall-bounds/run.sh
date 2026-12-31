#!/usr/bin/env bash
set -euo pipefail

STUDY_DIR="$(cd "$(dirname "$0")" && pwd)"
PY_SYM="${PY_SYM:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_DATA="${PY_DATA:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

cd "$STUDY_DIR"
mkdir -p .cache_data/geo .cache_data/pdb

echo "=== [1/8] Symbolic Theorems (SymPy) ==="
"$PY_SYM" src/module1_symbolic_theorems.py

echo "=== [2/8] 4-Cohort Human GEO Anti-PD-1/ICI Audit ==="
"$PY_DATA" src/module2_geo4_human_ici_cohorts.py

echo "=== [3/8] 12-PDB TME Enzyme & Checkpoint Audit ==="
"$PY_DATA" src/module3_pdb12_tme_biochemistry_audit.py

echo "=== [4/8] Warburg, ECHO-301 & Adenosine Kinetics ==="
"$PY_DATA" src/module4_tme_enzyme_kinetics_and_echo301.py

echo "=== [5/8] 2,000-Draw Cold-to-Hot Combination Ensemble ==="
"$PY_DATA" src/module5_combination_reprogramming_ensemble.py

echo "=== [6/8] Figures, Docs, and LaTeX Source ==="
"$PY_DATA" src/build_reports.py

echo "=== [7/8] Compile PDF & Build Offline Explorer ==="
"$TECTONIC" --outdir paper paper/solid_tumor_immunometabolism_cold_wall_bounds.tex
"$PY_DATA" src/build_explorer.py

echo "=== [8/8] Pytest & Independent Audit Gate ==="
"$PY_DATA" -m pytest -q tests/test_study.py
"$PY_DATA" audit/independent_verify.py

echo "=== ALL PIPELINE CHECKS PASSED ==="
