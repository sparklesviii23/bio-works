#!/bin/sh
# Run a command and kill it as soon as one of its processes uses more than CAP_KB of resident
# memory (default 9.5 GB).  Optional: verify_all.sh and build.sh use it only when CAP_KB is set.  Lean's own -M limit is checked only at some allocations and can be overshot.
# Author: Pomirleanu Vlad-Andrei
CAP_KB=${CAP_KB:-9500000}
"$@" &
pid=$!
while kill -0 "$pid" 2>/dev/null; do
  # descendants of the command only (other projects' processes are never touched)
  kids=$pid; all=""
  while [ -n "$kids" ]; do all="$all $kids"; next=""; for k in $kids; do next="$next $(pgrep -P "$k" 2>/dev/null)"; done; kids=$(echo $next); done
  for p in $all; do
    r=$(ps -o rss= -p "$p" 2>/dev/null | tr -d ' ')
    if [ -n "$r" ] && [ "$r" -gt "$CAP_KB" ]; then
      echo "rsscap: process $p uses $r KB > $CAP_KB KB, killed" >&2; for q in $all; do kill -9 "$q" 2>/dev/null; done
    fi
  done
  sleep 2
done
wait "$pid"
