#!/bin/sh
# ArchiveII benchmark: one run of joint_motif_refuter and one independent check for each family.   archive_run.sh [SECONDS PER MOTIF]      Author: Pomirleanu Vlad-Andrei
# The search releases the shared lock about every two minutes (run_sliced.sh).
# Stage 1: all motifs with at most 3 loops.  Stage 2: 4 and 5 loops and junction motifs, for structures that stage 1 leaves undecided.
set -eu
cd "$(dirname "$0")"; T=${1:-8}; O=$(cd ../results && pwd)/archiveII; mkdir -p $O
python3 -B archive_prep.py > ../results/archive_prep.txt
for f in tRNA 5s srp RNaseP tmRNA grp1 grp2 telomerase 16s 23s; do
  awk -F'\t' -v f="$f" 'NR>1 && $5=="ok" && $1 ~ "^"f"[0-9]+$" {print $1" "$6}' ../data/archiveII/structures.tsv > "$O/$f.targets"
  rm -rf "${O:?}/$f"
  ../methods/joint_motif_refuter/run_sliced.sh -i "$O/$f.targets" -o "$O/$f" -t "$T" -K 5 > "$O/$f.log" 2>&1
  echo "$f: $(tail -1 "$O/$f.log")"
  lockf -k /tmp/bio-works-heavy.lock ../.venv/bin/python -B ../methods/joint_motif_refuter/check_certificates.py "$O/$f" "$O/$f.targets" > "$O/$f.check" 2>&1 || echo "CHECK FAILED: $f"
  tail -1 "$O/$f.check"
done
