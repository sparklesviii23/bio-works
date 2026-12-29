#!/bin/sh
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ -x "$REPO_ROOT/trajectories/.venv/bin/python" ]; then
  PY="$REPO_ROOT/trajectories/.venv/bin/python"
  PYTEST="$REPO_ROOT/trajectories/.venv/bin/pytest"
else
  PY="uv run --with numpy --with scipy --with matplotlib --with openpyxl python"
  PYTEST="uv run --with numpy --with scipy --with matplotlib --with openpyxl --with pytest pytest"
fi

echo "=== Phase 2 Mechanism Discovery: Full End-to-End Reproduction ==="
cd "$REPO_ROOT"

$PY mechanism_discovery/audit_and_ingest.py
$PY mechanism_discovery/dlbs_experiment.py
$PY mechanism_discovery/part_a_discovery.py
$PY mechanism_discovery/part_b_discovery.py
$PY mechanism_discovery/part_c_discovery.py
$PY mechanism_discovery/part_d_synthesis.py
$PY mechanism_discovery/make_figures.py
$PY mechanism_discovery/build_lab.py

echo "=== Running Phase 2 Regression Tests ==="
$PYTEST -q mechanism_discovery/test_mechanism_discovery.py

echo "=== Verifying Prior Test Suites Remain Intact ==="
$PYTEST -q trajectories/test_lab.py trajectories/dual/test_dual.py three_questions/test_three_questions.py sex_difference_study/test_sex_difference.py

echo "=== Phase 2 Reproduction Complete (Exit 0) ==="
