#!/usr/bin/env bash
set -euo pipefail
lean +leanprover/lean4:v4.36.0 MeninEscapeProofs.lean | tee lean.log
