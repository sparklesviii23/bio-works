#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

echo "=== 1. Lean 4 + Mathlib formal verification (AM1-AM12) ==="
(cd formal_verification && lake build AmyloidResearch)

echo "=== 2. Empirical reanalysis, synthetic AM4/AM5 benchmark, and figures 1-3 ==="
uv run --with numpy --with matplotlib --with pytest python scripts/run_amyloid_analysis.py

echo "=== 3. In-silico Nonlinear Digital Brain simulator and figures 4-6 ==="
uv run --with numpy --with matplotlib --with pytest python scripts/digital_brain_simulator.py

echo "=== 4. Automated regression test suite ==="
uv run --with numpy --with matplotlib --with pytest pytest -q tests/test_amyloid_paradox.py

echo "=== 5. Compile standalone LaTeX manuscripts ==="
(cd manuscripts && tectonic amyloid_paradox.tex && tectonic nonlinear_brain_theory.tex)

echo "=== Reproduction complete (exit 0) ==="
