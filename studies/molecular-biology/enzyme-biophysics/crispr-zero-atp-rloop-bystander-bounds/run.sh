#!/usr/bin/env bash
set -euo pipefail

STUDY_DIR="$(cd "$(dirname "$0")" && pwd)"
LEAN_BIN="${LEAN_BIN:-/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean}"
PY_MAIN="${PY_MAIN:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_TEST="${PY_TEST:-/Users/vii/Projects/bio/heart-regeneration/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

cd "$STUDY_DIR"
mkdir -p results figures paper interactive .cache_data/pdb .cache_data/uniprot .cache_data/crispr_rloop .cache_data/base_editor .cache_data/chromatin

echo "=== [1/9] Pure Lean 4.36.0 Formal Verification (Theorems 1-10) ==="
"$LEAN_BIN" formal/CrisprZeroAtpBounds.lean

echo "=== [2/9] SymPy Symbolic & 6,000-Draw Monte Carlo Verification (12 Theorems) ==="
"$PY_MAIN" src/module1_symbolic_theorems.py

echo "=== [3/9] 29,964-Variant NucleaSeq CRISPR R-Loop Kinetics & Epistasis ==="
"$PY_MAIN" src/module2_crispr_rloop_kinetics.py

echo "=== [4/9] 16-Structure RCSB PDB 3D Coordinate & UniProt Hygiene Audit ==="
"$PY_MAIN" src/module3_pdb_audit.py

echo "=== [5/9] 30,776-Outcome BE-Hive Base-Editor Bystander Purity Analysis ==="
"$PY_MAIN" src/module4_base_editor_bystanders.py

echo "=== [6/9] Cellular BER/UNG Repair Partitioning & Chromatin ATP Remodeler Rescue ==="
"$PY_MAIN" src/module5_repair_and_chromatin_rescue.py

echo "=== [7/9] Generate 6 Multi-Format Publication Figures & Offline Explorer ==="
"$PY_MAIN" src/generate_figures.py
"$PY_MAIN" src/build_explorer.py

echo "=== [8/9] Compile LaTeX Manuscript PDF via Tectonic ==="
(cd paper && "$TECTONIC" crispr_zero_atp_rloop_bystander_bounds.tex)

echo "=== [9/9] Execute Pytest Suite & Independent Epistemic/Technical Audit Gate ==="
"$PY_TEST" -m pytest -q tests/test_study.py
"$PY_MAIN" audit/independent_verify.py

echo "=== ALL PIPELINE STAGES PASSED CLEANLY (EXIT 0) ==="
