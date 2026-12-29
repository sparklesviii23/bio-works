#!/bin/sh
set -eu
cd "$(dirname "$0")"
python analyze.py
python build_compare.py
python -m unittest -v test_mechanisms
