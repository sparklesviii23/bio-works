#!/bin/sh
set -eu
cd "$(dirname "$0")"
python -m unittest -v test_washout
python analyze.py
python figure.py
