#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .work/mpl .work/cache results figures
export PYTHONDONTWRITEBYTECODE=1 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
export MPLCONFIGDIR="$PWD/.work/mpl" XDG_CACHE_HOME="$PWD/.work/cache" TMPDIR="$PWD/.work"
export MPLBACKEND=Agg
if [ -z "${PYTHON:-}" ]; then
    PYTHON=python3
    if [ -x .venv/bin/python ]; then PYTHON=.venv/bin/python
    elif [ -x ../.venv/bin/python ]; then PYTHON=../.venv/bin/python
    fi
fi
"$PYTHON" analysis.py
"$PYTHON" figures.py
"$PYTHON" -m pytest -p no:cacheprovider -q test_study.py
