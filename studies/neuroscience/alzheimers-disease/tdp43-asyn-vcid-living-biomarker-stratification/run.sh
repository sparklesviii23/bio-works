#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
python3 scripts/01_build_inputs_and_hygiene.py
python3 scripts/02_run_workstreams_A_to_E.py
python3 scripts/03_run_redteam_audit.py
