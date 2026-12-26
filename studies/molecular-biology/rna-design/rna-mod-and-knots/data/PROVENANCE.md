# Provenance of external data

Author: Pomirleanu Vlad-Andrei

## Energy parameters

See `PARAMETERS.md` (ViennaRNA 2.8.0 parameter files in `data/vienna/`, checksums in `data/vienna/SHA256SUMS`).

## Eterna100 targets and refuting motifs (theorem M3)

Read from the sibling project `../eterna-open` (not copied, not modified):

* targets: `../eterna-open/data/eterna100_puzzles.tsv` (Eterna100 V1 and V2, Anderson-Lee et al., J. Mol. Biol. 428 (2016)
  748–757, doi:10.1016/j.jmb.2015.11.013; V2: Koodli et al., bioRxiv (2021), doi:10.1101/2021.08.26.457839);
* refuting motifs and rivals: `../eterna-open/results/eterna100/{V1,V2}/certs/*.tree` and
  `../eterna-open/results/eterna100/extra/p87_V2/certs/105.tree`.

## Pseudoknot benchmark (OpenKnot57, PseudoBase++-339)

The original PseudoBase servers (`wwwbio.leidenuniv.nl/~Batenburg/PKB.html`, `pseudobaseplusplus.utep.edu`,
`rnavlab.utep.edu`) did not answer from this machine on 2026-12-09 (empty replies and TLS failures).  Both target sets were
taken from the public evaluation data of the KnitNet repository, which states their origin and records their SHA-256:

* repository: <https://github.com/antonia-panescu/KnitNet> (MIT license, `raw/KnitNet_LICENSE`),
  commit `16acf41f0a8b9b01912c3aaa5409af1a00392a96` (`raw/COMMIT`), files `data/evaluation/openknot57.csv`,
  `data/evaluation/pseudobase339.csv`, `data/evaluation/manifest.json`, downloaded 2026-12-09;
* the SHA-256 of both CSV files equal the values of the repository's `manifest.json` (`raw/SHA256SUMS`);
* OpenKnot57: 57 pseudoknotted targets of the Eterna OpenKnot rounds (Townley et al., 2026, cited by the KnitNet
  preprint), 48–240 nt;
* PseudoBase++-339: 339 distinct targets of PseudoBase++ after removal of duplicates (Taufer et al., Nucleic Acids Res. 37
  (2009) D127–D135, doi:10.1093/nar/gkn806; PseudoBase: van Batenburg et al., Nucleic Acids Res. 28 (2000) 201–204),
  21–418 nt;
* the description of both sets: A. Panescu et al., *KnitNet: Learning to Search at Inference Time for Exact RNA Inverse
  Design*, arXiv:2611.33812.

Each CSV row holds a name, a native sequence and a dot-bracket structure with the bracket types `()`, `[]`, `{}`.  The files
are used unchanged; `tools/knot_benchmark.py` reads them and writes `data/benchmark/knot_benchmark.tsv`.
