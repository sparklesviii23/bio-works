#!/bin/sh
set -eu
cd "$(dirname "$0")"
python experiment.py
python figure.py
python -m unittest -v test_physics test_clearance
