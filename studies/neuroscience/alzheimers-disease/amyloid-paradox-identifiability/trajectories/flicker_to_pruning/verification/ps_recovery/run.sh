#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .work/mpl .work/cache .work/tmp figures results
export TMPDIR="$PWD/.work/tmp" MPLCONFIGDIR="$PWD/.work/mpl" XDG_CACHE_HOME="$PWD/.work/cache"
export PYTHONDONTWRITEBYTECODE=1 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MPLBACKEND=Agg
if [ -z "${PYTHON:-}" ]; then
    PYTHON=python3
    for candidate in .venv/bin/python ../.venv/bin/python ../../.venv/bin/python ../../../.venv/bin/python; do
        if [ -x "$candidate" ]; then PYTHON=$candidate; break; fi
    done
fi
"$PYTHON" development/ps_development.py
"$PYTHON" injury/injury.py
"$PYTHON" imaging/ps_images.py
"$PYTHON" analyze_ps.py
"$PYTHON" figures_ps.py
"$PYTHON" -m pytest -q -p no:cacheprovider test_ps.py development/test_development.py injury/test_injury.py imaging/test_ps_images.py
