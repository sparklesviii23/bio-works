#!/bin/sh
set -eu
cd "$(dirname "$0")"
python residual.py
python dynamics.py
python challenges.py
python coupling.py
python joint.py
python build.py
python -m unittest -v test_residual
