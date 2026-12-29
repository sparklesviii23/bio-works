#!/bin/sh
set -eu
cd "$(dirname "$0")"
python restoration_study.py
python local_check.py
python item_check.py
python build.py
python -m unittest -v test_restoration
