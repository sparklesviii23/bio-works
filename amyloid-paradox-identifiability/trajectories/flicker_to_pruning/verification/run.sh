#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .work/mpl .work/cache .work/tmp figures results
export TMPDIR="$PWD/.work/tmp" MPLCONFIGDIR="$PWD/.work/mpl" XDG_CACHE_HOME="$PWD/.work/cache"
export PYTHONDONTWRITEBYTECODE=1 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MPLBACKEND=Agg
if [ -z "${PYTHON:-}" ]; then
    PYTHON=python3
    for candidate in .venv/bin/python ../.venv/bin/python ../../.venv/bin/python; do
        if [ -x "$candidate" ]; then PYTHON=$candidate; break; fi
    done
fi
"$PYTHON" spines.py
"$PYTHON" activity/activity.py
"$PYTHON" contact/analyze_contact.py
"$PYTHON" microglia/reanalyze.py
"$PYTHON" plot.py
"$PYTHON" -m pytest -q -p no:cacheprovider test_spines.py activity/test_activity.py contact/test_contact.py microglia/test_microglia.py
