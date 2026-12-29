#!/bin/sh
set -eu
cd "$(dirname "$0")"
ROOT=$(pwd -P)
mkdir -p tmp .cache/mpl
export TMPDIR="$ROOT/tmp" MPLCONFIGDIR="$ROOT/.cache/mpl" XDG_CACHE_HOME="$ROOT/.cache" PYTHONDONTWRITEBYTECODE=1 PYTEST_DISABLE_PLUGIN_AUTOLOAD=1
if [ -z "${PYTHON:-}" ]; then
 if [ -x ../../trajectories/.venv/bin/python ]; then PYTHON=../../trajectories/.venv/bin/python
 else PYTHON=python3
 fi
fi
if [ "${VERIFY:-0}" = "1" ]; then "$PYTHON" verify_figure.py; fi
"$PYTHON" replay.py
"$PYTHON" -m pytest -q -p no:cacheprovider --rootdir="$ROOT" --confcutdir="$ROOT" test_replay.py
