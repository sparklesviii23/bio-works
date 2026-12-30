#!/usr/bin/env bash
# [SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(pwd -P)
mkdir -p .tmp .cache .mpl results charts figures proof/.tmp
export TMPDIR="$ROOT/.tmp" TMP="$ROOT/.tmp" TEMP="$ROOT/.tmp"
export XDG_CACHE_HOME="$ROOT/.cache" MPLCONFIGDIR="$ROOT/.mpl" CLANG_MODULE_CACHE_PATH="$ROOT/.tmp/clang"
export PYTHONDONTWRITEBYTECODE=1 PYTHONNOUSERSITE=1 PYTHONHASHSEED=0 PYTEST_DISABLE_PLUGIN_AUTOLOAD=1
export MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1
PY=${RESCUE_PYTHON:-}
if [ -z "$PY" ]; then
    for p in .venv/bin/python ../../bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python; do
        if [ -x "$p" ]; then PY=$p; break; fi
    done
fi
PY=${PY:-python3}
stage(){
    printf '\n[ %s ]\n' "$*"
    "$PY" -B -u "$@"
}
stage -c 'import numpy,scipy,pytest,atlas,shutil;from playwright.sync_api import sync_playwright;assert shutil.which("pdftoppm");print("Dependencies ready")'
stage proof/check.py | tee results/lean.txt
stage model.py
stage cohorts.py
stage design.py
stage early.py
stage robust.py
stage audit.py
stage web/build.py
stage web/check.py
stage atlas.py
stage -m pytest -q -p no:cacheprovider --basetemp="$ROOT/.tmp/pytest" tests | tee results/tests.txt
stage inventory.py
printf '\nVerified. Open README.md, explore.html and figures/atlas.pdf.\n'
