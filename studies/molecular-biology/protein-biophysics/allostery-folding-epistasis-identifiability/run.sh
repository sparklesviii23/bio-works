#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
LEAN_BIN="${LEAN_BIN:-/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean}"
PY_MAIN="${PY_MAIN:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_TEST="${PY_TEST:-/Users/vii/Projects/bio/heart-regeneration/.venv/bin/python}"
TECTONIC_BIN="${TECTONIC_BIN:-/opt/homebrew/bin/tectonic}"

echo "=== [1/8] Pure Lean 4.36.0 Formal Verification (Theorems 1-11) ==="
"$LEAN_BIN" "$ROOT/formal/AllosteryEpistasisIdentifiability.lean"

echo "=== [2/8] Module 1: Exact Symbolic & Numerical Theorems (SymPy, 12 Theorems) ==="
"$PY_MAIN" "$ROOT/src/module1_symbolic_theorems.py"

echo "=== [3/8] Module 3: 16-Structure Paired R/T RCSB PDB & UniProt Audit ==="
"$PY_MAIN" "$ROOT/src/module3_pdb_audit.py"

echo "=== [4/8] Module 2: 564,534-Observation Multi-Domain DMS Deconvolution & 200x Nulls ==="
"$PY_MAIN" "$ROOT/src/module2_dms_allostery_deconvolution.py"

echo "=== [5/8] Module 5: Zero-Fit 3D Contact-Graph Laplacian Strain Conductance Audit ==="
"$PY_MAIN" "$ROOT/src/module5_contact_network_strain_allostery.py"

echo "=== [6/8] Module 4 & Offline Explorer: Generating F1-F6 Figures & explorer.html ==="
"$PY_MAIN" "$ROOT/src/module4_generate_figures.py"
"$PY_MAIN" "$ROOT/src/build_explorer.py"

echo "=== [7/8] Compiling LaTeX Manuscript PDF via Tectonic ==="
(cd "$ROOT/paper" && "$TECTONIC_BIN" allostery_folding_epistasis_identifiability.tex)

echo "=== [8/8] Running Pytest Suite & Independent Pre-Push Audit Gate ==="
"$PY_TEST" -m pytest -q "$ROOT/tests/test_study.py"
"$PY_MAIN" "$ROOT/audit/independent_verify.py"
