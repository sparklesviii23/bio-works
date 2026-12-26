#!/bin/sh
# Prepares a fresh copy for verification.
#   1. The Lean library and the energy engine that both projects import are in library/turner-designability.  The build files look for
#      them in ../turner-designability, so they are copied there if that folder does not exist.
#   2. All library files are compared with library/SHA256SUMS.
#   3. With the argument `cache`, the compiled Mathlib is downloaded for this project and for ../rna-grand-frontiers (if present).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
lib="$here/../turner-designability"
if [ -d "$lib" ]; then echo "library: using the existing folder ../turner-designability"
else cp -R "$here/library/turner-designability" "$lib"; echo "library: installed in ../turner-designability"; fi
(cd "$lib" && shasum -a 256 -c "$here/library/SHA256SUMS" > /dev/null) || { echo "library: files differ from library/SHA256SUMS"; exit 1; }
echo "library: $(wc -l < "$here/library/SHA256SUMS" | tr -d ' ') files agree with library/SHA256SUMS"
if [ "${1:-}" = cache ]; then
  for p in "$here" "$here/../rna-grand-frontiers"; do
    if [ -d "$p/formal" ]; then (cd "$p/formal" && lake exe cache get); fi
  done
fi
