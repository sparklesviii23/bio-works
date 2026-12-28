#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mode=${1:-public}
case "$mode" in public|research|research-fetch) ;; *) echo 'Usage: ./reproduce_all.sh [public|research|research-fetch]' >&2; exit 2;; esac
mkdir -p execution_logs
log="execution_logs/${mode}-$(date -u +%Y%m%dT%H%M%SZ).log"
export PYTHONHASHSEED=0 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
unset PYTHONOPTIMIZE
uv run --no-project --python 3.13 --with-requirements environment/requirements.txt bash scripts/pipeline.sh "$mode" 2>&1 | tee "$log"
