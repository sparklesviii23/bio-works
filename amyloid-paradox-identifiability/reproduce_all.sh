#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

echo "=== 1. Lean 4 + Mathlib formal verification ==="
(cd formal_verification && lake build AmyloidResearch)

echo "=== 2. Empirical reanalysis, synthetic benchmark, and figures ==="
uv run --with numpy --with matplotlib --with pytest python scripts/run_amyloid_analysis.py

echo "=== 3. Automated regression test suite ==="
uv run --with numpy --with matplotlib --with pytest pytest -q tests/test_amyloid_paradox.py

echo "=== 4. Compile standalone LaTeX manuscript ==="
(cd manuscripts && tectonic amyloid_paradox.tex)

echo "=== Reproduction complete (exit 0) ==="
