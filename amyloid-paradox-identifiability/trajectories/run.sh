#!/bin/sh
set -eu
cd "$(dirname "$0")"
python evidence.py
python experiment.py
python timing.py
python build.py
python -m unittest -v test_lab
