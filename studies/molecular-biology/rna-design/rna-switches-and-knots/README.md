# RNA switches and crossing pairs

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#reproduce-the-certificates)　✦　[Credit and reuse](#credit-and-reuse)

Pomirleanu Vlad-Andrei

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25073561.svg)](https://doi.org/10.5281/zenodo.25073561)

[Manuscript (PDF)](paper/main.pdf) · [LaTeX source](paper/main.tex) · [Companion frontier package](../rna-grand-frontiers)

**Can one sequence favour two different folds?** The paper gives three sequences for which the two target folds have equal energy. In each example, each fold accounts for at least 46.12% of the probability at equilibrium. The remaining probability belongs to all other folds combined.

Two further examples change their preferred fold when a specified region must remain unpaired. The second part of the paper considers *pseudoknots*. Write the sequence in a line and join each paired set of letters with an arc. In a pseudoknot, some of the arcs cross.

## Inside this folder

The [paper](paper/) covers this study and [five related questions](../rna-grand-frontiers/). The [formal proofs](formal/) check statements about the model. The [tools](tools/) produce numerical examples from the [data](data/). The [library](library/) contains the shared Turner files and their checksums.

## Reproduce the certificates

Use a fresh checkout or extract the full archive so the two project directories are adjacent. The scripts use POSIX shell commands, Python 3, Git, and `shasum`. Install [Elan](https://github.com/leanprover/elan) and make sure `lake` and `leanchecker` are available in the shell. The two `formal/lean-toolchain` files select `leanprover/lean4:v4.34.0-rc1`, and the Lake manifests pin the Mathlib dependencies.

From `rna-design/`, the parent of both projects, run these commands in order. The first three check this study. The last two check the companion.

```sh
sh rna-switches-and-knots/setup.sh
(cd rna-switches-and-knots/formal && LEAN_NUM_THREADS=1 lake exe cache get)
LEAN_NUM_THREADS=1 sh rna-switches-and-knots/formal/verify_all.sh
(cd rna-grand-frontiers/formal && LEAN_NUM_THREADS=1 lake exe cache get)
LEAN_NUM_THREADS=1 sh rna-grand-frontiers/formal/verify_all.sh
```

The setup checks 40 shared files. Each verifier should end with `== all checks passed`. The setup command installs the bundled Turner library as `turner-designability/` if it is absent. If the directory already exists, setup checks its files against the bundled checksums. The verifier builds and replays one module at a time, audits the headline declarations, checks the proof sources, and compares model parameters with the reference file. Each run writes `formal/verify_all.log` in its project. The run in a fresh checkout starts with an empty project build directory.

To repeat the numerical scans and regenerate certificate data, use a separate checkout with a C++17 compiler. From this project run `sh tools/reproduce.sh`. The companion has its own instructions. Run the numerical scripts outside any ongoing Lean build. The checked-in certificate data suffice for the Lean checks above.

To compile the manuscript with Tectonic, start in `rna-switches-and-knots/` and run `(cd paper && tectonic main.tex)`.

<details>
<summary><b>Results, model definitions and proof audit</b></summary>

The proof package covers two-state and masked switches, pair-count classifications with crossings, and design in an exterior H-type pseudoknot energy model. The companion package adds neutral networks, folding funnels, temperature intervals, homodimers, and synonymous-code design.

## Results and audit

- [Switch and pseudoknot results](SWITCHES_AND_KNOTS_RESULTS.md) gives theorem names, sequences, target structures, and finite enumeration results.
- [Integer H-type model](PK_MODEL.md) specifies the allowed structures, energy terms, parameter sources, and model limits.
- [Verification log](formal/verify_all.log) and [headline declaration list](formal/audit/Headline.lean) record 47 builds and kernel replays and 61 theorem audits.
- The [companion log](../rna-grand-frontiers/formal/verify_all.log) records 45 builds and kernel replays and 88 theorem audits. The combined count is 92 replays, representing 76 distinct module names, and 149 headline declarations.

Both logs report only the standard axioms `propext`, `Classical.choice`, and `Quot.sound` for the headline declarations. Both report that all checked source files passed their proof-token scan. Appendix A of the manuscript maps every headline declaration to a result.

</details>

## Credit and reuse

Cite the release as Pomirleanu Vlad-Andrei, *Certified Multi-State, Pseudoknotted, and Biophysical RNA Design Under Nearest-Neighbour Thermodynamics*, version 1.0.0, Zenodo, 2026, [doi:10.5281/zenodo.25073561](https://doi.org/10.5281/zenodo.25073561). See also [CITATION.cff](CITATION.cff). The [Zenodo metadata](.zenodo.json) describes the software and manuscript. The two projects together form the archive, including the bundled shared library. Code is under MIT, and original manuscript and figures are under CC BY 4.0. See [LICENSE](LICENSE) and the [ViennaRNA copyright notice](library/VIENNARNA-COPYING) for the scope of each licence.

If you use a result from this study, please credit Pomirleanu Vlad-Andrei and link to the relevant proof, calculation or figure. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [Repository terms](../../../../LICENSE)

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new

[↑ Bio Works · Study index](../../../../README.md#study-index)
