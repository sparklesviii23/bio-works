#!/usr/bin/env bash
set -euo pipefail
PY_SYM=/Users/vii/Projects/bio/ph-audit/.venv/bin/python
PY_TEST=/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python
$PY_SYM -m src.module1_theorems_symbolic_verify
$PY_TEST -m src.module2_empirical_perturbseq_wall
$PY_TEST -m src.module3_optimal_combinatorial_design
$PY_SYM -m src.module4_cross_lineage_and_timeseries_thm5
$PY_TEST -m src.module5_multimodal_priors_off_manifold
$PY_TEST -m src.module6_foundation_model_benchmark_audit
$PY_TEST -m src.build_reports
$PY_TEST -m src.build_explorer
$PY_TEST -m pytest -q
$PY_TEST audit/independent_verify.py
