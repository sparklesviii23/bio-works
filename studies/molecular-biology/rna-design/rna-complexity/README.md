# A Complexity Dichotomy for Combinatorial RNA Designability

**Unified NP-Completeness and Canonical Collapse in Lean 4**

**Pomirleanu Vlad-Andrei** · December 2026 · version 1.0.0

Archived version: [doi:10.5281/zenodo.24992916](https://doi.org/10.5281/zenodo.24992916)

A word over A, C, G, U *designs* a secondary structure when that structure is the unique maximum-score fold of the word.
This folder proves that deciding whether a target has a design is NP-complete in four maximum-pair models, when the target is the only input.
It contains the manuscript, the Lean 4 proofs, and independent C++ tests.

| | |
|---|---|
| Paper (PDF) | [`paper/main.pdf`](paper/main.pdf) |
| Paper (LaTeX source) | [`paper/main.tex`](paper/main.tex), [`paper/references.bib`](paper/references.bib), [`paper/figures/`](paper/figures/) |
| Lean 4 proofs | [`formal/`](formal/), run `sh formal/verify_all.sh` |
| C++ tests and logs | [`tools/`](tools/), run `sh tools/run_stress.sh` |
| Technical record | [`COMPLEXITY_RESULTS.md`](COMPLEXITY_RESULTS.md) |

## Results

| Model | Pairs and weights | Span | Composition | Result | Lean declaration |
|---|---|---|---|---|---|
| 1. Isolated pairs | AU, CG: 1 | `j - i > 0` | none | NP-complete | `isolated_NPComplete` |
| 2. Minimum span | AU, CG: 1 | `j - i > θ` | none | NP-complete for every fixed `θ ≥ 1` | `hairpin_NPComplete θ` |
| 3a. Unit wobble | AU, CG, GU: 1 | `j - i > 0` | none | NP-complete | `unit_NPComplete` |
| 3b. Weighted wobble | AU, CG: 2; GU: 1 | `j - i > 0` | none | NP-complete | `weighted_NPComplete` |
| 4. Balanced | AU, CG: 1 | `j - i > 0` | 40–60% GC, runs ≤ 3 | NP-complete | `balanced_NPComplete` |

All five declarations are in [`formal/Complexity/Main.lean`](formal/Complexity/Main.lean), namespace `RNAComplexity`.
Each one contains a verifier with at most `100 (n+1)³` steps, and a many-one reduction from 3-SAT with both directions of the equivalence, a quadratic size bound and a cubic step bound.
The NP-completeness of 3-SAT (Cook 1971, Levin 1973, Karp 1972) is cited and is not formalized.
Step counts refer to a random-access cost model (section 4.3 of the paper).

**How the reduction works.** The targets consist of stacks of isolated pairs.
A design gives each *bridge*, an isolated A–U pair, one of two orientations.
Two bridges that *see* each other need different orientations, because otherwise a rival fold exchanges their U letters and re-pairs the whole stretch of stem between them (`no_swap`).
The target decides which bridges see each other, and this gives not-all-equal 3-SAT.

**Prior announcement.** J. Foote announced the case of model 1 earlier and independently, with a different proof: *RNA inverse folding without prescribed bases is NP-complete in the Watson–Crick maximum-pair model*, preprint, Zenodo, 30 November 2026, [doi:10.5281/zenodo.24676172](https://doi.org/10.5281/zenodo.24676172).
The present work covers all four models with one construction and checks the reduction end to end in Lean 4.

**The other side.** The paper also summarizes results of the sibling folder [`../rna-canonical-occupancy-folding/`](../rna-canonical-occupancy-folding/) and cites them without change.
If the target and all rivals must be canonical (every pair stacked), every target with at most four helices per loop is designable (`canonical_collapse`, `canonical_zero`), and with `θ ≥ 1` the same holds for five helices with one excluded shape (`canonical_five`).
The stacked versions of the targets of models 1–3 are designable for every formula (`stacked_zero`, `stacked_theta`).
Loops with more than 504 inner helices are never designable (`canonical_degree`).
In the full Turner 2004 model the targets of models 1–3 are undesignable for every formula (`gadget_collapse`, `reduce_collapse`).
Canonical loops with 6 to 504 helices and NP-hardness in the Turner model remain open.

## Verification

Requirements: [`elan`](https://github.com/leanprover/elan) (Lean `v4.34.0-rc1`), about 12 GB of free memory, and the Lake packages pinned in [`formal/lake-manifest.json`](formal/lake-manifest.json): Mathlib and the RNA library of A. S. Jogalekar.

```bash
cd formal
lake exe cache get
```

```bash
sh verify_all.sh
```

The script deletes the build directory, builds one module at a time with `LEAN_NUM_THREADS=1`, replays every module with `leanchecker`, prints the axioms of the 55 headline declarations, and scans the sources for `sorry`, `admit`, `native_decide`, `bv_decide`, `axiom`, `implemented_by`, `extern` and `unsafe`.
The last run, on 8 December 2026, passed all four stages ([`formal/verify_all.log`](formal/verify_all.log)):

```
sequential build complete: 23 modules
leanchecker accepted 23 modules
axiom audit: 55 headline declarations, standard axioms only
source scan: no sorry, admit, native_decide, bv_decide, axiom, implemented_by, extern or unsafe
== all checks passed
```

The run takes about 11 minutes with one thread. The module `Complexity.FiniteWobble` needs about 11 GB of memory.
Do not run a parallel `lake build`: it compiles many modules at the same time and can exhaust the memory of a small machine.

## C++ tests

```bash
sh tools/run_stress.sh
```

The script needs `clang++` and the SAT solver `cadical` (shipped with the Lean toolchain). Do not run it at the same time as the Lean build.

| Test | Result |
|---|---|
| Stress test, 571 random formulas in 7 settings (`stress.cpp`) | 301 satisfiable, 270 unsatisfiable, **0 disagreements**, 13,632,594 validated rivals |
| Lean against C++ targets (`emit.cpp`, `formal/audit/Emit.lean`) | 25 of 25 strings identical, up to 91,338 sites |
| Clause gadget truth table (`gadget_search.cpp`) | exactly the 6 not-all-equal rows, in 4 settings |
| All labellings of small targets (`labellings.cpp`) | design exactly when no two bridges of equal orientation see each other |

Logs are in [`tools/logs/`](tools/logs/). The answers of the SAT solver for unsatisfiable instances are not certified; the tests support the formal proof and do not replace it.

## Files

| Path | Content |
|---|---|
| `formal/Complexity/*.lean` | 23 modules, 9,057 lines |
| `formal/audit/` | headline declarations, axiom audit, target printer |
| `formal/verify_all.sh`, `formal/build_sequential.sh` | one-command verification, sequential build |
| `tools/rna.hpp`, `tools/reduction.hpp` | models, exact interval program, formula to target |
| `tools/certify.hpp`, `tools/stress.cpp` | validated rivals, stress test |
| `tools/window.cpp`, `tools/patterns.cpp`, `tools/window_rivals.py`, `tools/gen_finite.py` | exhaustive designs of small windows, rival lists for `formal/Complexity/Finite.lean` |
| `paper/figures/swap_example.py` | worked example of the swap; writes `fig_swap_arcs.tex` |
| `paper/make_arxiv.sh`, `paper/ARXIV.md` | source bundle and metadata for arXiv |

## Citation

See [`CITATION.cff`](CITATION.cff). Archived version on Zenodo: [doi:10.5281/zenodo.24992916](https://doi.org/10.5281/zenodo.24992916).

## Credit and reuse

Code, Lean proofs and scripts: MIT. Manuscript and figures: CC BY 4.0. See [`LICENSE`](LICENSE).

If you use a result from this study, please credit Pomirleanu Vlad-Andrei and link to the relevant proof, calculation or figure. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [Repository terms](../../../../LICENSE)

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
