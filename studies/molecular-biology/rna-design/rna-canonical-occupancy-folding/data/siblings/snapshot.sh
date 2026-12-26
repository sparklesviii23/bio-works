#!/bin/sh
# Checksums of the five sibling projects (read only).  Usage: sh snapshot.sh > manifest.txt
# Every file outside .lake is hashed.  For .lake the number of files and the newest modification time are recorded.
cd "$(dirname "$0")/../../.."
for d in rna-designability turner-designability rna-complexity rna-switches-and-knots rna-grand-frontiers; do
  find "$d" -name .lake -prune -o -name .DS_Store -prune -o -type f -print0 | LC_ALL=C sort -z | xargs -0 shasum -a 256
  find "$d" -type d -name .lake -prune -print | LC_ALL=C sort | while read -r l; do
    if [ -d "$l/build" ]; then
      echo "$l/build $(find "$l/build" -type f | wc -l | tr -d ' ') files, newest $(find "$l/build" -type f -print0 | xargs -0 stat -f %m | sort -n | tail -1)"
    fi
  done
done
