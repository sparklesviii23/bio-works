#!/bin/sh
# Runs joint_motif_refuter in slices of about two minutes; the shared lock is released between the slices.   run_sliced.sh OPTIONS...      Author: Pomirleanu Vlad-Andrei
cd "$(dirname "$0")"
while :; do
  lockf -k /tmp/bio-works-heavy.lock ./joint_motif_refuter "$@" -slice 110; r=$?
  [ $r -eq 75 ] || exit $r
  sleep 4
done
