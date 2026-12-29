#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export HOME="$PWD/.home" TMPDIR="$PWD/.tmp" XDG_CACHE_HOME="$PWD/.cache" MPLCONFIGDIR="$PWD/.cache/mpl"
export PYTHONDONTWRITEBYTECODE=1 PYTHONNOUSERSITE=1 PYTHONPYCACHEPREFIX="$PWD/.cache/pycache" PIP_CACHE_DIR="$PWD/.cache/pip" UV_CACHE_DIR="$PWD/.cache/uv"
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1
mkdir -p "$HOME" "$TMPDIR" "$MPLCONFIGDIR" results figures molecular/results adult/results clinical/results
if [[ -n "${PYTHON:-}" ]];then
    py="$PYTHON"
elif [[ -x .venv/bin/python ]];then
    py="$PWD/.venv/bin/python"
elif [[ -x ../trajectories/.venv/bin/python ]];then
    py="$PWD/../trajectories/.venv/bin/python"
else
    py=python3
fi
"$py" -B main.py
"$py" -B -m pytest -q -p no:cacheprovider molecular adult clinical test_lab.py
if [[ "${CHECK_BROWSER:-0}" == 1 ]];then "$py" -B browser_check.py;fi
