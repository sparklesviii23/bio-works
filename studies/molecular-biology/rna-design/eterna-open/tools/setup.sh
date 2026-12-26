#!/bin/sh
# One-time setup after a clone (macOS, Apple silicon or Intel; needs the Xcode command-line tools, python3, curl and, for the proofs, elan).     Author: Pomirleanu Vlad-Andrei
#   1. ../.venv with the ViennaRNA 2.8.0 Python library
#   2. third-party files that are not redistributed here, at fixed commits, each with its SHA-256 (EXTERNAL.tsv)
#   3. ViennaRNA 2.6.4 from the official release tarball: the stock build, and one whose only change is MAXLOOP 30 -> 400
# Steps that are already done are skipped.  About 10 minutes, 250 MB.
set -eu
cd "$(dirname "$0")/.."
if [ ! -x .venv/bin/python ]; then python3 -m venv .venv; fi
.venv/bin/python -c 'import RNA, sys; sys.exit(RNA.__version__ != "2.8.0")' 2>/dev/null || .venv/bin/python -m pip install --quiet "ViennaRNA==2.8.0"
.venv/bin/python -c 'import RNA; print("ViennaRNA library", RNA.__version__)'
tail -n +2 tools/EXTERNAL.tsv | while IFS="$(printf '\t')" read -r path sha url; do
  if [ -f "$path" ] && [ "$(shasum -a 256 "$path" | cut -c1-64)" = "$sha" ]; then echo "present  $path"; continue; fi
  mkdir -p "$(dirname "$path")"; curl -fsSL --retry 3 -o "$path.part" "$url"
  [ "$(shasum -a 256 "$path.part" | cut -c1-64)" = "$sha" ] || { echo "wrong checksum: $url"; rm -f "$path.part"; exit 1; }
  mv "$path.part" "$path"; echo "fetched  $path"
done
for k in "stock vienna-2.6.4" "uncapped vienna-2.6.4-maxloop400"; do set -- $k
  if [ -x "third_party/$2/bin/RNAfold" ]; then echo "present  third_party/$2"; else echo "building third_party/$2"; third_party/src/build_vienna.sh "$1"; rm -rf "third_party/src/build-$1"; fi
done
echo "setup complete"
