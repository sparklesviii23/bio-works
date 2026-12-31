#!/usr/bin/env bash
set -euo pipefail

STUDY_DIR="$(cd "$(dirname "$0")" && pwd)"
PY_SYM="${PY_SYM:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_DATA="${PY_DATA:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

cd "$STUDY_DIR"
mkdir -p .cache_data/geo .cache_data/pdb .cache_data/tif

echo "=== [1/9] Symbolic Theorems (14 SymPy Theorems) ==="
"$PY_SYM" src/module1_symbolic_theorems.py

echo "=== [2/9] 7-Cohort Full-RNA-seq Human ICI Atlas + Survival ==="
"$PY_DATA" src/module2_geo7_human_ici_cohorts.py

echo "=== [3/9] 12-PDB TME Enzyme & Checkpoint Audit ==="
"$PY_DATA" src/module3_pdb12_tme_biochemistry_audit.py

echo "=== [4/9] Warburg, ECHO-301 & Adenosine Kinetics ==="
"$PY_DATA" src/module4_tme_enzyme_kinetics_and_echo301.py

echo "=== [5/9] 2,000-Draw Armored CAR-T & Toxicity-Cap Ensemble ==="
"$PY_DATA" src/module5_combination_reprogramming_ensemble.py

echo "=== [6/9] Single-Cell CD8+, LC-MS TIF & GeoMx Spatial Validation ==="
"$PY_DATA" src/module6_sc_tif_spatial_validation.py

echo "=== [7/9] 6 Figures, Docs, and LaTeX Source ==="
"$PY_DATA" src/build_reports.py

echo "=== [8/9] Compile PDF & Build Offline Explorer ==="
"$TECTONIC" --outdir paper paper/solid_tumor_immunometabolism_cold_wall_bounds.tex
"$PY_DATA" src/build_explorer.py

echo "=== [9/9] Pytest & Independent Audit Gate ==="
"$PY_DATA" -m pytest -q tests/test_study.py
"$PY_DATA" audit/independent_verify.py

echo "=== ALL PIPELINE CHECKS PASSED ==="
