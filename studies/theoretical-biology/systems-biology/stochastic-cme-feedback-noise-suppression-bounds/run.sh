#!/usr/bin/env bash
set -euo pipefail

STUDY_DIR="$(cd "$(dirname "$0")" && pwd)"
PY_SYM="${PY_SYM:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_TEST="${PY_TEST:-/Users/vii/Projects/bio/heart-regeneration/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

cd "$STUDY_DIR"
mkdir -p .cache_data/fish .cache_data/pmc

echo "=== [1/8] Symbolic Theorems (SymPy + mpmath.iv) ==="
"$PY_SYM" src/module1_symbolic_theorems.py

echo "=== [2/8] Foster-Lyapunov LP Dual Certificates & Wonham Benchmark ==="
"$PY_SYM" src/module2_finite_cme_lp_and_wonham_bounds.py

echo "=== [3/8] Stoichiometric Sequestration & Monte Carlo Ensemble ==="
"$PY_SYM" src/module3_antithetic_and_stoichiometric_cme.py

echo "=== [4/8] Empirical Single-Cell smFISH & Europe PMC Audit ==="
"$PY_SYM" src/module4_empirical_single_cell_audit.py

echo "=== [5/8] Figures, Docs, and LaTeX Source ==="
"$PY_SYM" src/build_reports.py

echo "=== [6/8] Compile PDF ==="
"$TECTONIC" --outdir paper paper/stochastic_cme_feedback_noise_suppression_bounds.tex

echo "=== [7/8] Build Offline Interactive Explorer ==="
"$PY_SYM" src/build_explorer.py

echo "=== [8/8] Pytest & Independent Audit Gate ==="
"$PY_TEST" -m pytest -q tests/test_study.py
"$PY_SYM" audit/independent_verify.py

echo "=== ALL PIPELINE CHECKS PASSED ==="
