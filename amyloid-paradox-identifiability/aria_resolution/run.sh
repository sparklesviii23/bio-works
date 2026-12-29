#!/bin/sh
set -eu
cd "$(dirname "$0")"
ROOT=$(pwd -P)
mkdir -p tmp .cache/mpl .cache/py results figures
export TMPDIR="$ROOT/tmp" MPLCONFIGDIR="$ROOT/.cache/mpl" XDG_CACHE_HOME="$ROOT/.cache"
export PYTHONDONTWRITEBYTECODE=1 PYTHONPYCACHEPREFIX="$ROOT/.cache/py" PYTEST_DISABLE_PLUGIN_AUTOLOAD=1
export MPLBACKEND=Agg OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1
if [ -z "${PYTHON:-}" ]; then
    if [ -x .venv/bin/python ]; then PYTHON="$ROOT/.venv/bin/python"
    elif [ -x ../trajectories/.venv/bin/python ]; then PYTHON="$ROOT/../trajectories/.venv/bin/python"
    else PYTHON=python3
    fi
fi
if [ "${VERIFY:-0}" = "1" ]; then
    "$PYTHON" ingest.py
    "$PYTHON" spontaneous/verify.py
    "$PYTHON" replay/verify_figure.py
fi
for stage in dynamics routes transport joint contrast transient figures atlas/analyze spontaneous/analysis replay/replay build; do
    printf '%s\n' "Running $stage.py"
    "$PYTHON" "$stage.py"
done
"$PYTHON" -m pytest --rootdir="$ROOT" --confcutdir="$ROOT" -q -p no:cacheprovider test_resolution.py atlas/test_atlas.py spontaneous/test_spontaneous.py replay/test_replay.py
if [ "${BROWSER_CHECK:-0}" = "1" ]; then HOME="$TMPDIR" "$PYTHON" smoke.py; fi
