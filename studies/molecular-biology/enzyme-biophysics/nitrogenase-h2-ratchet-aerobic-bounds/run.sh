#!/usr/bin/env bash
set -euo pipefail

STUDY_DIR="$(cd "$(dirname "$0")" && pwd)"
LEAN_BIN="${LEAN_BIN:-/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean}"
PY_MAIN="${PY_MAIN:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_TEST="${PY_TEST:-/Users/vii/Projects/bio/heart-regeneration/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

cd "$STUDY_DIR"
mkdir -p .cache_data/epmc .cache_data/uniprot .cache_data/pdb data results figures paper interactive

echo "=== [1/9] Pure Lean 4.36.0 Machine Verification (Theorems 1-10) ==="
"$LEAN_BIN" formal/NitrogenaseRatchetBounds.lean

echo "=== [2/9] SymPy Symbolic & 6,000-Draw CTMC/PDE/Biogenesis Verification (Module 1) ==="
"$PY_MAIN" src/module1_symbolic_theorems.py

echo "=== [3/9] Live EuropePMC JATS XML & Core-API Mo/V/Fe Stoichiometry (Module 2) ==="
"$PY_MAIN" src/module2_isozyme_kinetics_stoichiometry.py

echo "=== [4/9] 16-Structure RCSB PDB Cofactor, Trap & FeSII Audit (Module 3) ==="
"$PY_MAIN" src/module3_pdb_audit.py

echo "=== [5/9] 15,105-Protein UniProt Diazotroph & Aerobic-Protection Atlas (Module 4) ==="
"$PY_MAIN" src/module4_uniprot_diazotroph_atlas.py

echo "=== [6/9] 5,840-Protein Radical-SAM NifB Biogenesis, 3D SASA & Mitochondrial Rescue (Module 5) ==="
"$PY_MAIN" src/module5_nifb_maturation_mitochondrial_rescue.py

echo "=== [7/9] Multi-Panel Figures (F1..F6) & 100% Offline HTML Explorer ==="
"$PY_MAIN" src/build_figures.py
"$PY_MAIN" src/build_explorer.py

echo "=== [8/9] Tectonic LaTeX Manuscript PDF Compilation ==="
"$TECTONIC" --outdir paper paper/nitrogenase_h2_ratchet_aerobic_bounds.tex

echo "=== [9/9] Pytest Verification Suite & Independent Epistemic/Packaging Audit ==="
"$PY_TEST" -m pytest -q tests/test_study.py
"$PY_MAIN" audit/independent_verify.py

echo "=== ALL PIPELINE GATES PASSED ==="
