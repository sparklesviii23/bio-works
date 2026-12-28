#!/usr/bin/env bash
set -euo pipefail
trap 'rc=$?; echo "pipeline exit $rc at $(date -u)"' EXIT
step(){ printf '$'; printf ' %s' "$@"; echo; "$@" || { rc=$?; echo "exit $rc"; exit "$rc"; }; echo 'exit 0'; }
echo "mode $1 at $(date -u)"
step python --version
step uv --version
step Rscript --version
step c++ --version
step tectonic --version
(cd archive/v1 && step shasum -a 256 -c SHA256SUMS)
for lock in research_logs/lock.sha256 validation/*lock.sha256; do step shasum -a 256 -c "$lock"; done
if [[ "$1" == public ]]; then
 echo "Research-only Zenodo workbook aggregates checked from snapshot. No workbook records opened."
 step shasum -a 256 -c environment/research_aggregates.sha256
 step python scripts/brugada_panel_analysis.py --plot-only
 step python scripts/brugada_mixing_analysis.py --plot-only
 step python scripts/independent.py
else
 opt=""
 if [[ "$1" == research-fetch ]]; then opt=--fetch; fi
 step python scripts/zenodo_analysis.py $opt
 step python scripts/zenodo_serial.py $opt
 step python scripts/zenodo_serial_check.py
 step python scripts/brugada_panel_analysis.py
 step python scripts/brugada_mixing_analysis.py
 step python scripts/independent.py --research
fi
step python scripts/zenodo_huca.py --fetch
step python independent_reviews/huca.py
step python statistical_analysis/run.py
step python scripts/music_recheck.py
step python scripts/zenodo_music_audit.py
(cd literature/brs && step python reproduce.py && step Rscript --vanilla independent.R)
step python simulations/recovery.py
step python simulations/challenge.py
step python simulations/adequacy.py
step python independent_reviews/check_simulation.py
step python scripts/verify_lean.py
step python scripts/publish_local.py
step python scripts/matrix.py
step python scripts/evidence.py
step python -m pytest -q tests
for f in manuscripts/paper_*.tex presentation/ten_minutes.tex; do
 base="$(basename "$f")"
 (cd "$(dirname "$f")" && step tectonic "$base") >"execution_logs/$base.log" 2>&1 || { cat "execution_logs/$base.log"; exit 1; }
 cat "execution_logs/$base.log"
 if grep -Ei 'warning|overfull|undefined|error:' "execution_logs/$base.log"; then exit 1; fi
 step pdfinfo "${f%.tex}.pdf"
done
