#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
packages="${LEAN_PACKAGES:-.lake/packages}"
for dir in "$packages"/*/.lake/build/lib/lean; do
  if [[ -d "$dir" ]]; then export LEAN_PATH="$dir${LEAN_PATH:+:$LEAN_PATH}"; fi
done
exec lean "+${LEAN_TOOLCHAIN:-leanprover/lean4:v4.34.0-rc1}" Proofs.lean
