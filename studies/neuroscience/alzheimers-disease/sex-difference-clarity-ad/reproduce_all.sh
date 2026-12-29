#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

echo "=== 1. Run mathematical proof checks, N=12,000 screening-gate simulation, and figure ==="
uv run --with numpy --with scipy --with matplotlib --with pytest python scripts/sex_difference_analysis.py

echo "=== 2. Run automated regression tests ==="
uv run --with numpy --with scipy --with matplotlib --with pytest pytest -q tests/test_sex_difference.py

echo "=== 3. Compile standalone LaTeX manuscript ==="
(cd manuscript && tectonic sex_difference_clarity_ad.tex)

echo "=== Reproduction complete (exit 0) ==="
