# Modified RNA letters, pseudoknots and unusual pairs

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#requirements)　✦　[Credit and reuse](#credit-and-reuse)

Pomirleanu Vlad-Andrei

[Manuscript (PDF)](paper/main.pdf) · [LaTeX source](paper/main.tex)

**Can a change in chemistry make an impossible fold possible?** For puzzle 67 in the first Eterna100 set, every sequence made from A, C, G and U allows at least one rival fold with equal or lower energy in the Turner 2004 model. With four additional modified letters, one sequence gives that fold at least 95.37% probability in the extended model.

Some targets still fail for every placement of the modified letters. The paper also examines folds with crossing pairs, loops that bind to each other and pairs outside the usual rules. In a separate test, only 16 of 193 eligible natural sequences gave their recorded structure as the unique lowest-energy fold. That comparison tests the model against known sequences. Designing a new sequence is a separate task.

## Inside this folder

The [paper](paper/) contains the manuscript and figures. The [parameter notes](PARAMETERS.md) explain the energy values. The [results report](MODIFIED_KNOTS_NONCANON_RESULTS.md) connects each claim to the [Lean proofs](formal/) or the [numerical programs](tools/) and their [data](data/).

Start in `rna-mod-and-knots/`. Choose the proof check alone or the complete numerical run. The complete run rebuilds result tables and then checks the proofs as its final step.

## Requirements

- The sibling directories `turner-designability/`, `rna-switches-and-knots/` and `eterna-open/` of this repository,
  next to this directory. The project reads them and does not write to them.
- [Elan](https://github.com/leanprover/elan) with `lake` and `leanchecker`. The file `formal/lean-toolchain` selects
  `leanprover/lean4:v4.34.0-rc1`, and `formal/lake-manifest.json` pins Mathlib.
- For the numerical part: a C++20 compiler (`c++`) and Python 3 (standard library only).
- POSIX shell tools and `shasum`.

## Verify the proofs

From this directory, run the following commands in order.

```sh
(cd formal && lake exe cache get)
BUILD=sequential JOBS=1 sh formal/verify_all.sh
```

[`formal/verify_all.sh`](formal/verify_all.sh) cleans the project build, builds and replays every module, audits the
axioms of the headline declarations, scans the sources for forbidden tokens, compares the parameters with the reference
files, reproduces the generated certificates and checks that no sibling file changed. `BUILD=sequential JOBS=1` builds one
module at a time. The optional variable `CAP_KB` sets a resident-memory limit per process in kilobytes.

## Reproduce the numerical results

Run this in a fresh copy. The script writes result files and starts a Lean build. The first command retrieves the proof dependencies if they are missing.

```sh
(cd formal && lake exe cache get)
BUILD=sequential JOBS=1 sh tools/reproduce.sh
```

[`tools/reproduce.sh`](tools/reproduce.sh) compiles the C++ tools and repeats gates 2A, 3A and 4A against brute-force
enumeration. It runs the Python evaluator, reproduces the M3 table and the benchmark table byte for byte, and checks the
rescue energies of Eterna100-V1 #67. It then calls `formal/verify_all.sh` and passes the same environment variables.

## Manuscript

```sh
python3 paper/make_figures.py
(cd paper && tectonic main.tex)
```

The second command requires Tectonic. The first command regenerates the arc diagrams in `paper/figures/` from the certified words and structures.

<details>
<summary><b>Model definitions and audit records</b></summary>

This project extends certified RNA inverse folding in Full Turner 2004 in three directions. Subsystem A adds the
modified nucleotides Ψ, m1Ψ, m6A and inosine with the published corrections of ViennaRNA 2.8.0. Subsystem B adds H-type
pseudoknots and kissing hairpins with the Dirks–Pierce constants. Subsystem C compares the Turner 2004 loop tables, which
contain the measured effects of non-canonical pairs, with a control model whose loop terms ignore the letters. Lean 4
checks every headline statement with kernel-verified certificates.

## Results and audit

- [`MODIFIED_KNOTS_NONCANON_RESULTS.md`](MODIFIED_KNOTS_NONCANON_RESULTS.md) gives every theorem name, word, target
  structure, energy, gap and probability bound, the numerical gates, and the limits of the study.
- [`PARAMETERS.md`](PARAMETERS.md) gives the source, checksum and conversion of every parameter, the energy conventions,
  and the three deliberate differences from the ViennaRNA 2.8.0 code.
- [`formal/verify_all.log`](formal/verify_all.log) records the clean verification run: 44 modules built and replayed by
  `leanchecker`, 2,781 theorems in 31 Lean files, peak memory 8.41 GB, 70 minutes.
- [`formal/audit/Headline.lean`](formal/audit/Headline.lean) lists the 29 headline declarations.
  [`formal/audit/axioms.txt`](formal/audit/axioms.txt) shows that they depend only on `propext`, `Classical.choice` and
  `Quot.sound`. Appendix A of the manuscript maps each declaration to a result.
- [`data/reproduce.log`](data/reproduce.log) records the full reproduction run.

Lean proves the theorems M1–M5, K1–K3 and NC1–NC3. The M3 counts table, the kissing family for p = 3..24, the m6A search
and the benchmark coverage are computed results. The manuscript separates the two kinds in its Section 8.

</details>

## Parameter credit

The Turner 2004 and modified-base parameter files come from ViennaRNA 2.8.0, with credit to the ViennaRNA developers and
the Institute for Theoretical Chemistry, University of Vienna. `PARAMETERS.md` lists the primary publications.

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)
