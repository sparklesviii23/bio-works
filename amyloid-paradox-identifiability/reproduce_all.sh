#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

echo "=== 1. Lean 4 + Mathlib formal verification (AM1-AM12 + Certificate) ==="
(cd formal_verification && lake build AmyloidResearch)
(cd formal_verification && lean ../trajectories/Certificate.lean)

echo "=== 2. Part I: Empirical reanalysis, synthetic AM4/AM5 benchmark, and figures 1-3 ==="
uv run --with numpy --with matplotlib --with pytest python scripts/run_amyloid_analysis.py

echo "=== 3. Part II: In-silico Nonlinear Digital Brain simulator and figures 4-6 ==="
uv run --with numpy --with matplotlib --with pytest python scripts/digital_brain_simulator.py

echo "=== 4. Three Questions (Parts A, B, C), figures, and trajectory checks ==="
sh three_questions/run.sh

echo "=== 5. Base automated regression test suite ==="
uv run --with numpy --with matplotlib --with pytest pytest -q tests/test_amyloid_paradox.py

echo "=== 6. Compile unified LaTeX manuscript (and companion manuscripts) ==="
(cd manuscripts && tectonic alzheimer_unified_study.tex && tectonic amyloid_paradox.tex && tectonic nonlinear_brain_theory.tex)

echo "=== Unified reproduction complete (exit 0) ==="
