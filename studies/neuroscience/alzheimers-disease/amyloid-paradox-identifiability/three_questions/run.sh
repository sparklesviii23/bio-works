#!/bin/sh
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(dirname "$HERE")

if [ -x "$ROOT/trajectories/.venv/bin/python" ]; then
  RUN_PY="$ROOT/trajectories/.venv/bin/python"
  RUN_PYTEST="$ROOT/trajectories/.venv/bin/pytest"
else
  RUN_PY="uv run --with numpy --with scipy --with matplotlib --with openpyxl --with pytest python"
  RUN_PYTEST="uv run --with numpy --with scipy --with matplotlib --with openpyxl --with pytest pytest"
fi

echo "=== 1. Pre-existing baseline regression tests (read-only) ==="
$RUN_PYTEST -q "$ROOT/trajectories/test_lab.py"

echo "=== 2. Part A: Mechanism identifiability, timing & model recovery ==="
$RUN_PY "$HERE/part_a_mechanisms.py"

echo "=== 3. Part B: Dimensionless clearance kinetics & vascular trade-offs ==="
$RUN_PY "$HERE/part_b_clearance.py"

echo "=== 4. Part C: Matched A+T+ resilience, competing risks & causal benchmark ==="
$RUN_PY "$HERE/part_c_resilience.py"

echo "=== 5. Figures (PNG + PDF) ==="
$RUN_PY "$HERE/make_figures.py"

echo "=== 6. Three Questions automated verification suite ==="
$RUN_PYTEST -q "$HERE/test_three_questions.py"

echo "=== COMPLETE: All Three Questions steps passed ==="
