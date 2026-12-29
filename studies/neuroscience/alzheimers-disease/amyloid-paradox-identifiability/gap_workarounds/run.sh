#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export HOME="$PWD/.home" TMPDIR="$PWD/.tmp" XDG_CACHE_HOME="$PWD/.cache" MPLCONFIGDIR="$PWD/.cache/mpl"
export PYTHONDONTWRITEBYTECODE=1 PYTHONNOUSERSITE=1 PYTHONPYCACHEPREFIX="$PWD/.cache/pycache" PIP_CACHE_DIR="$PWD/.cache/pip" UV_CACHE_DIR="$PWD/.cache/uv"
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1
export PLAYWRIGHT_BROWSERS_PATH="${PLAYWRIGHT_BROWSERS_PATH:-$PWD/.cache/pw}"
mkdir -p "$HOME" "$TMPDIR" "$MPLCONFIGDIR" results figures genetics/results bridge/results pauses/results vascular/results energy/results circuits/results dynamics/results
if [[ -n "${PYTHON:-}" ]];then
    py="$PYTHON"
elif [[ -x .venv/bin/python ]];then
    py="$PWD/.venv/bin/python"
elif [[ -x ../trajectories/.venv/bin/python ]];then
    py="$PWD/../trajectories/.venv/bin/python"
else
    py=python3
fi
export PYTHONPATH="$PWD"
"$py" -B verify_inputs.py
for module in genetics/run pauses/run bridge/run vascular/run bioenergy dynamics prior_fit circuit figures build_lab; do
    echo "Rebuilding $module"
    "$py" -B "$module.py"
done
"$py" -B -m pytest -q -p no:cacheprovider genetics bridge pauses vascular test_workarounds.py
if [[ "${CHECK_BROWSER:-0}" == 1 ]];then
    "$py" -B browser_check.py
fi
