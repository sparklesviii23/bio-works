#!/usr/bin/env bash
# One local replay. All output, build products, user-data and caches stay here.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(pwd -P)
mkdir -p "$ROOT/.tmp" "$ROOT/results" "$ROOT/figures" "$ROOT/charts"
export TMPDIR="$ROOT/.tmp" MPLCONFIGDIR="$ROOT/.tmp/mpl" XDG_CACHE_HOME="$ROOT/.tmp/cache"
export PYTHONDONTWRITEBYTECODE=1 PYTHONPYCACHEPREFIX="$ROOT/.tmp/pycache" PYTHONNOUSERSITE=1
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
export CLANG_MODULE_CACHE_PATH="$ROOT/.tmp/clang" PYTHONHASHSEED=0
export PYTEST_DISABLE_PLUGIN_AUTOLOAD=1
if [ -n "${SEPARATOR_PYTHON:-}" ]; then
    PY=$SEPARATOR_PYTHON
elif [ -x "$ROOT/.venv/bin/python" ]; then
    PY="$ROOT/.venv/bin/python"
elif [ -x "$ROOT/../../bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python" ]; then
    PY="$ROOT/../../bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python"
else
    PY=python3
fi
stage(){
    printf '\n[ %s ]\n' "$*"
    "$PY" -B -u "$@"
}
stage -c 'from lab.figures import PdfReader, Canvas; from playwright.sync_api import sync_playwright; import numpy,scipy,pytest,shutil; assert shutil.which("pdftoppm"); print("Scientific tools ready")'
stage -m lab.record lean proof/check.py
stage -m lab.record evidence evidence/calibration.py
# These independent experiments use disjoint output paths. The optional
# serial setting is useful on small machines and produces the same files.
bracket_study(){
    stage -m lab.bracket
    stage -c 'from lab.bracket_read import export; export()'
}
daily_study(){
    stage -m lab.digital
    stage -m lab.digital_read
    stage -m lab.calendar_error
    stage -m lab.memory_pair
    stage -m lab.calendar_balance
    stage -m lab.combined_clock
}
WORKERS=${SEPARATOR_JOBS:-3}
if [ "$WORKERS" = "3" ]; then
    bracket_study & BRACKET_PID=$!
    daily_study & DAILY_PID=$!
elif [ "$WORKERS" != "1" ]; then
    printf 'SEPARATOR_JOBS must be 1 or 3.\n' >&2
    exit 2
fi
stage anchors/build.py
stage -m lab.design
stage -m lab.optimality
stage -m lab.certify
stage -m lab.experiment
stage -m lab.stress
stage -m lab.recalibration
stage -m lab.audit
stage -m lab.ranktest
stage -m contrast.check
stage -m lab.compact
stage -m lab.compact_precision
stage -m lab.rebound
stage -m lab.confirm
stage -m lab.frozen_limits
stage -m lab.charts
stage -m lab.read_group
stage -m lab.signs
stage -m lab.control
stage -m lab.matched
stage -m lab.shared_errors
stage -m lab.ordered
stage -m lab.order_read
stage -m lab.diagnostics
stage -m lab.ablation
if [ "$WORKERS" = "3" ]; then
    wait "$BRACKET_PID"
    wait "$DAILY_PID"
else
    bracket_study
    daily_study
fi
stage -m lab.clock_confirm
stage -m lab.band
stage -m lab.explorer
stage -m lab.figures
# The viewer contains its own surface data.
stage -m lab.verify_viewer
stage -m lab.record tests -m pytest -s -q -p no:cacheprovider --basetemp="$ROOT/.tmp/pytest" tests anchors/test_anchors.py contrast/test_check.py
stage -m lab.inventory
printf '\nVerified. Open explore.html or figures/atlas.pdf in this directory.\n'
