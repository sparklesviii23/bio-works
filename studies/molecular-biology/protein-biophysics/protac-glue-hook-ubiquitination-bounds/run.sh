#!/usr/bin/env bash
set -euo pipefail

STUDY_DIR="$(cd "$(dirname "$0")" && pwd)"
LEAN_BIN="${LEAN_BIN:-/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean}"
PY_MAIN="${PY_MAIN:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_TEST="${PY_TEST:-/Users/vii/Projects/bio/heart-regeneration/.venv/bin/python}"
TECTONIC_BIN="${TECTONIC_BIN:-/opt/homebrew/bin/tectonic}"

cd "$STUDY_DIR"
mkdir -p .cache_data/pdb .cache_data/uniprot results figures paper interactive

echo "=== [1/9] Pure Lean 4.36.0 Formal Theorem Verification (Theorems 1-10) ==="
"$LEAN_BIN" formal/ProtacHookUbiquitinationBounds.lean

echo "=== [2/9] SymPy Symbolic & 6,000-Draw Numerical Theorem Verification ==="
"$PY_MAIN" src/module1_symbolic_theorems.py

echo "=== [3/9] Public TPD & Degradome Reanalysis (63,267 Observed Rows) ==="
"$PY_MAIN" src/module2_tpd_datasets_and_validation.py

echo "=== [4/9] 16-PDB Ternary PROTAC & Molecular-Glue Structural Audit ==="
"$PY_MAIN" src/module3_pdb_audit.py

echo "=== [5/9] Covalent Asymmetry, Ub4 Proofreading & Sabatier ODE Regimes ==="
"$PY_MAIN" src/module4_kinetic_and_covalent_regimes.py

echo "=== [6/9] Efflux (ABCB1/P-gp), Chameleonic Folding & bRo5 Clipping Rescue ==="
"$PY_MAIN" src/module5_efflux_permeability_cellular_rescue.py

echo "=== [7/9] Render Multi-Panel Publication Figures F1..F6 & Offline Explorer ==="
"$PY_MAIN" src/build_figures.py
"$PY_MAIN" src/build_explorer.py

echo "=== [8/9] Compile LaTeX Manuscript via Tectonic ==="
(cd paper && "$TECTONIC_BIN" protac_glue_hook_ubiquitination_bounds.tex)

echo "=== [9/9] Pytest End-to-End Suite & Independent Epistemic Audit Gate ==="
"$PY_TEST" -m pytest -q tests/test_study.py
"$PY_TEST" audit/independent_verify.py

echo "=== ALL PIPELINE & AUDIT CHECKS PASSED ==="
