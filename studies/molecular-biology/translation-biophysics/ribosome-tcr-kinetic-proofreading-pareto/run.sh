#!/usr/bin/env bash
set -euo pipefail

STUDY_DIR="$(cd "$(dirname "$0")" && pwd)"
PY_SYM="${PY_SYM:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_DATA="${PY_DATA:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

cd "$STUDY_DIR"
mkdir -p .cache_data/elife .cache_data/dms .cache_data/pmc .cache_data/pdb

echo "=== [1/8] Symbolic Theorems (SymPy) ==="
"$PY_SYM" src/module1_symbolic_theorems.py

echo "=== [2/8] Ribosome Kinetics Pareto Atlas ==="
"$PY_DATA" src/module2_ribosome_kinetics_pareto.py

echo "=== [3/8] TCR Multi-Receptor Proofreading Audit ==="
"$PY_DATA" src/module3_tcr_proofreading_audit.py

echo "=== [4/8] Yeast tRNA DMS Epistasis Audit ==="
"$PY_DATA" src/module4_dms_landscape_epistasis.py

echo "=== [5/9] Structural Decoding & Unified Synthesis ==="
"$PY_DATA" src/module5_structural_decoding_audit.py

echo "=== [6/9] Deep Mechanistic Extensions (3-Readout TCR, Turner tRNA, 80S Bounds, CAR-T) ==="
"$PY_DATA" src/module6_deep_mechanistic_v2.py

echo "=== [7/9] Figures, Docs, and LaTeX Source ==="
"$PY_DATA" src/build_reports.py

echo "=== [8/9] Compile PDF & Build Offline Explorer ==="
"$TECTONIC" --outdir paper paper/ribosome_tcr_kinetic_proofreading_pareto.tex
"$PY_DATA" src/build_explorer.py

echo "=== [9/9] Pytest & Independent Audit Gate ==="
"$PY_DATA" -m pytest -q tests/test_study.py
"$PY_DATA" audit/independent_verify.py

echo "=== ALL PIPELINE CHECKS PASSED ==="
