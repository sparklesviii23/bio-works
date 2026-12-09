#!/bin/sh
# Builds paper/arxiv-source.tar.gz: the files that arXiv needs to compile the paper.
# arXiv runs pdfLaTeX and does not run BibTeX, so the bibliography is shipped as main.bbl.
# Usage: sh paper/make_arxiv.sh   (requires main.bbl: compile once with
#        tectonic -X compile --keep-intermediates main.tex)
set -eu
cd "$(dirname "$0")"
[ -f main.bbl ] || { echo "main.bbl missing: compile the paper first"; exit 1; }
tmp=$(mktemp -d)
mkdir -p "$tmp/figures"
cp main.tex main.bbl references.bib "$tmp/"
cp figures/colors.tex figures/fig_map.tex figures/fig_levels.tex figures/fig_swap_arcs.tex figures/fig_clause.tex "$tmp/figures/"
tar -czf arxiv-source.tar.gz -C "$tmp" .
rm -rf "$tmp"
tar -tzf arxiv-source.tar.gz
echo "wrote paper/arxiv-source.tar.gz"
