# RNA folding, paired stacks and the probability of a fold

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#before-running-a-check)　✦　[Credit and reuse](#credit-and-reuse)

**Pomirleanu Vlad-Andrei** · December 2026 · version 1.0.0

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25073598.svg)](https://doi.org/10.5281/zenodo.25073598)

[Paper, sections 6–7](../rna-complexity/paper/main.pdf) · [Full results](CANONICAL_OCCUPANCY_FOLDING_RESULTS.md) · [Research notes](research.md)

**How often does the best fold actually occur?** A sequence can have one lowest-energy fold and many alternatives that cost only a little more. Together those alternatives can be more common than the winner. The probability of a particular fold at equilibrium is its *occupancy*.

The study proves a limit on occupancy that falls as the number of pairs grows. In a separate scoring model it requires each pair to have a neighbouring pair in a stack. Under that rule the stacked versions of the hard examples from the [complexity study](../rna-complexity/) all have designs.

The final part checks two algorithms. One finds a lowest-energy fold. The other adds up the contributions of all folds so their probabilities can be calculated. The [specification](VERIFIED_DP_SPEC.md) states exactly what the programs must compute.

## Inside this folder

| Material | Location |
|---|---|
| Results, with all numbers and declarations | [`CANONICAL_OCCUPANCY_FOLDING_RESULTS.md`](CANONICAL_OCCUPANCY_FOLDING_RESULTS.md) |
| Specification of the verified dynamic programs | [`VERIFIED_DP_SPEC.md`](VERIFIED_DP_SPEC.md) |
| Research record, with failed attempts | [`research.md`](research.md) |
| Lean 4 proofs | [`formal/`](formal/) |
| C++ programs and logs | [`cpp/`](cpp/), [`data/`](data/) |

## Before running a check

Start in `rna-canonical-occupancy-folding/` within a full checkout. The verifier compares five neighbouring projects with a saved list of file checksums. The following comparison should print nothing.

```sh
sh data/siblings/snapshot.sh | diff -u data/siblings/baseline.txt -
```

Inspect any differences before running the verifier. A local build in another study can change the snapshot. A clean checkout is the simplest way to compare against the published baseline.

## Verification

The development reads Lean sources from two sibling folders of this repository and compiles them into its own build directory; nothing is written there:

* `../rna-complexity/formal` (library `Complexity`): models and the reduction;
* `../turner-designability/formal` (libraries `Turner` and `FullTurner`): the Turner 2004 energy model and its parameter tables.

It also needs [`elan`](https://github.com/leanprover/elan) and the Lake packages pinned in [`formal/lake-manifest.json`](formal/lake-manifest.json) (Mathlib and the RNA library of A. S. Jogalekar).

```bash
(cd formal && lake exe cache get && bash verify_all.sh)
```

A successful run ends with `== all checks passed`. The script builds 74 modules one at a time with `LEAN_NUM_THREADS=1` (32 of this folder, 42 read from the sibling folders), replays them with `leanchecker`, prints the axioms of the 97 headline declarations in [`formal/audit/Headline.lean`](formal/audit/Headline.lean), scans 76 source files for forbidden tokens, compares the Lean parameter tables with `rna_turner2004.par` (12,849 entries), and runs the compiled verified programs against enumeration and RNAfold reference output.
The last run, on 8 December 2026, passed all checks ([`formal/verify_all.log`](formal/verify_all.log)): only the axioms `propext`, `Classical.choice` and `Quot.sound` occur.

Every `lean` process is limited to 20 GB. The module `Complexity.FiniteWobble` needs about 11 GB; all other modules need less than 9 GB. Do not run a parallel `lake build`.

<details>
<summary><b>Recording a baseline for intentional local changes</b></summary>

The first and the last step of the script compare checksums of the sibling folders with [`data/siblings/baseline.txt`](data/siblings/baseline.txt), refreshed after the repository reorganization, to show that the development changed none of them. The [original baseline from 8 December 2026](data/siblings/baseline-2026-12-08.txt) is retained for reference. After a later change to a sibling folder this check fails. Only after reviewing the differences, record a local baseline from the study folder. This replaces the comparison file.

```bash
sh data/siblings/snapshot.sh > data/siblings/baseline.txt
```

</details>

## C++ programs

Start in `rna-canonical-occupancy-folding/` with `clang++` and Python 3 available. Run the numerical checks separately from the Lean build. The script rebuilds the programs and writes their logs.

```bash
sh cpp/reproduce.sh
```

The script compiles the programs and writes the logs in `data/` again (about 7 minutes on one core). With the argument `long` it also runs the long helices and the gadget searches with 8 threads. It reads the Turner 2004 parameter file from `../turner-designability/data/vienna/`.

<details>
<summary><b>Precise bounds, algorithms and theorem names</b></summary>

"Lean" marks a statement proved in Lean 4 (`v4.34.0-rc1`). "Computed" marks a result of C++ programs only.
Energies are in dcal/mol (100 dcal/mol = 1 kcal/mol). The thermodynamic model is the full Turner 2004 model with dangles `-d2` at 37 °C.

## Results

| Problem | Outcome | Main declarations |
|---|---|---|
| **Canonical designability.** Target and rivals canonical (every pair stacked), score = number or weight of pairs; Watson–Crick, unit wobble and weighted wobble pairs | Every canonical target is designable if every loop has at most four helices (`θ = 0` and `θ ≥ 1`), or at most five helices for `θ ≥ 1` with one loop shape excluded (Lean). The stacked versions of all hard targets of `rna-complexity` are designable, for every formula and every stack height `k ≥ 2` (Lean). A loop with more than 504 inner helices is never designable (Lean). Loops with 6 to 504 helices are open. | `canonical_collapse`, `canonical_zero`, `canonical_five`, `stacked_zero`, `stacked_theta`, `canonical_degree` |
| **Full Turner 2004 designability** | Membership in NP with a verifier of at most `600 (n+1)³` steps (Lean). The targets of the `rna-complexity` reduction are undesignable for every formula (Lean). No stacked gadget was found in exhaustive and heuristic searches (Computed). **NP-hardness is not proved.** | `turner_in_NP`, `gadget_collapse`, `reduce_collapse`, `designable_openings` |
| **Occupancy ceiling** | For every word and every structure with `p` pairs, the Boltzmann probability satisfies `P³⁸ ≤ (1 + δ)^(-p)` with `δ = e^(-720/RT)`, so `P → 0` as `p → ∞` (Lean). A probability of at least 0.9 allows at most 12,486 pairs in a stem (Lean); the best computed design has 8,600 pairs. | `universal_ceiling`, `occupancy_vanishes`, `stem_ninety` |
| **Verified folding algorithms** | Zuker minimum free energy with traceback and McCaskill partition function, exact for interior loops of every size, at most `240 (n+1)³` steps (`1130 (n+1)³` with traceback) (Lean). | `zuker_mfe_exact`, `zuker_fold_exact`, `mccaskill_Z_exact`, `total_steps` |

The declarations are in the namespace `Tier1` (canonical results in `Tier1.Canonical`); `CANONICAL_OCCUPANCY_FOLDING_RESULTS.md` lists all of them, with the conditions of each theorem.

</details>

## Credit and reuse

Pomirleanu Vlad-Andrei, *Canonical Designability, Occupancy Ceilings and Verified RNA Folding in Lean 4*, version 1.0.0, Zenodo, 2026, [doi:10.5281/zenodo.25073598](https://doi.org/10.5281/zenodo.25073598). See also [`CITATION.cff`](CITATION.cff).
Code, proofs and data: MIT. Text of the Markdown documents: CC BY 4.0. See [`LICENSE`](LICENSE).

If you use a result from this study, please credit Pomirleanu Vlad-Andrei and link to the relevant proof, calculation or figure. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [Repository terms](../../../../LICENSE)

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new

[↑ Bio Works · Study index](../../../../README.md#study-index)
