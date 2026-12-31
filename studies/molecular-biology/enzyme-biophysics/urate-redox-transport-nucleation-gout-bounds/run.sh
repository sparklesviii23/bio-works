#!/usr/bin/env bash
set -euo pipefail

STUDY_DIR="$(cd "$(dirname "$0")" && pwd)"
PY_SYM="${PY_SYM:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_DATA="${PY_DATA:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"
TECTONIC="${TECTONIC:-/opt/homebrew/bin/tectonic}"

cd "$STUDY_DIR"
mkdir -p .cache_data/pmc .cache_data/nhanes .cache_data/pdb .cache_data/uniprot

echo "=== [1/8] Symbolic Theorems (SymPy) ==="
"$PY_SYM" src/module1_symbolic_theorems.py

echo "=== [2/8] PMC5451470 ADH1B x ALDH2 Genetics & ODE ==="
"$PY_DATA" src/module2_adh1b_aldh2_genetics_kinetics.py

echo "=== [3/8] CDC NHANES 2015-2018 Cohort Audit ==="
"$PY_DATA" src/module3_nhanes_paradox_and_alcohol_cohort.py

echo "=== [4/8] 12-PDB URAT1 Cryo-EM & Redox/Purine Audit ==="
"$PY_DATA" src/module4_pdb12_urat1_redox_structural_audit.py

echo "=== [5/8] MSU Nucleation Phase Diagram & Flare ==="
"$PY_DATA" src/module5_msu_nucleation_flare_phase_diagram.py

echo "=== [6/8] Figures, Docs, and LaTeX Source ==="
"$PY_DATA" src/build_reports.py

echo "=== [7/8] Compile PDF & Build Offline Explorer ==="
"$TECTONIC" --outdir paper paper/urate_redox_transport_nucleation_gout_bounds.tex
"$PY_DATA" src/build_explorer.py

echo "=== [8/8] Pytest & Independent Audit Gate ==="
"$PY_DATA" -m pytest -q tests/test_study.py
"$PY_DATA" audit/independent_verify.py

echo "=== ALL PIPELINE CHECKS PASSED ==="
