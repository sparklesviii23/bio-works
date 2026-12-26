# RNA folding with the Turner energy model

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#verification)　✦　[Credit and reuse](#credit-and-reuse)

**Pomirleanu Vlad-Andrei** · December 2026 · version 1.0.0

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24992947.svg)](https://doi.org/10.5281/zenodo.24992947)

[Paper](paper/main.pdf) · [Energy rules](FULL_MODEL.md) · [Folding during transcription](KINETICS_AND_ROBUST_RESULTS.md)

**Does a sequence reach its most likely fold as it is being made?** The first part of an RNA chain can pair before the last letters exist. A pair that forms early can be hard to undo. The paper gives examples where the complete target has at least 99% probability at equilibrium, yet the growing chain can get stuck in a different fold under the model.

The calculation uses the Turner 2004 tables. They assign an energy cost to loops and neighbouring pairs. The study checks all 12,849 table entries against the reference file and verifies the algorithms that find the best fold and add up the contributions of its competitors. It also asks how much the answer can change when the table entries move slightly.

## Inside this folder

| Material | Location |
|---|---|
| Paper (PDF) | [`paper/main.pdf`](paper/main.pdf) |
| Paper (LaTeX source) | [`paper/main.tex`](paper/main.tex), [`paper/references.bib`](paper/references.bib), [`paper/figures/`](paper/figures/) |
| Lean 4: models, designs, ceilings, transcription, parameter errors | [`formal/`](formal/) |
| Lean 4: verified Zuker and McCaskill, NP membership, decay | [`verified-folding/formal/`](verified-folding/formal/) |
| Model definitions | [`MODEL.md`](MODEL.md) (core model), [`FULL_MODEL.md`](FULL_MODEL.md) (full model) |
| Detailed results with all declarations | [`RESULTS.md`](RESULTS.md), [`FULL_TURNER_RESULTS.md`](FULL_TURNER_RESULTS.md), [`KINETICS_AND_ROBUST_RESULTS.md`](KINETICS_AND_ROBUST_RESULTS.md), [`verified-folding/RESULTS.md`](verified-folding/RESULTS.md) |
| C++ programs and generators | [`tools/`](tools/), [`verified-folding/cpp/`](verified-folding/cpp/) |
| Data and logs | [`data/`](data/), [`verified-folding/data/`](verified-folding/data/) |

## Verification

Start in `turner-designability/`. The first command builds the energy model. The second uses that build to check the folding algorithms. Run them in order.

Requirements: [elan](https://github.com/leanprover/elan) (the toolchain is fixed in `formal/lean-toolchain`), Python 3, a C++17 compiler.

```sh
(cd formal && lake exe cache get && bash verify_all.sh)
bash verified-folding/formal/verify_all.sh
```

Both scripts should finish with `== all checks passed`. The recorded runs cover 61 modules in the first project and 39 in the second.

Each script builds the modules one at a time with `LEAN_NUM_THREADS=1` (the Lake of Lean 4.34.0-rc1 has no job limit), replays every module with `leanchecker`, audits the axioms of the headline theorems, scans the sources for `sorry`, `native_decide`, added axioms and similar tokens, and compares the Lean parameter tables with `data/vienna/rna_turner2004.par`.
The logs of the last runs are [`formal/verify_all.log`](formal/verify_all.log) and [`verified-folding/formal/verify_all.log`](verified-folding/formal/verify_all.log).
The modules of `verified-folding/formal/Tier1` are also part of [`../rna-canonical-occupancy-folding`](../rna-canonical-occupancy-folding/); here they are compiled against `formal/` directly.

## Reproduction of the data

Start in a fresh copy of `turner-designability/`. The first four commands regenerate calculations and logs. They need a C++17 compiler and Python 3. The last line uses Tectonic to build the paper. Finish the Lean checks before starting these searches.

```bash
sh tools/reproduce.sh               # core model: exhaustive tables, certificates
sh tools/reproduce_full.sh          # full model: tables, certificates, scans (about one hour)
sh tools/reproduce_kinetics.sh      # transcription and parameter errors (about 12 minutes on 12 cores)
sh verified-folding/cpp/reproduce.sh
cd paper && python3 make_figures.py && tectonic main.tex
```

<details>
<summary><b>Exact limits, examples and proof status</b></summary>

The subject is the nearest-neighbour model of RNA secondary structure: the model of ViennaRNA 2 with the Turner 2004 parameters, dangles `-d2`, at 37 °C.
All 12,849 entries of the official parameter file `rna_turner2004.par` are in Lean, and all energies are exact integers in dcal/mol (100 dcal/mol = 1 kcal/mol).

## Main results

"Lean" means proved in Lean 4.34.0-rc1 and checked by the kernel, with the axioms `propext`, `Classical.choice` and `Quot.sound` only.
"Computed" means an exact or double-precision computation in C++, not formalized.

1. **Verified folding (Lean).** Zuker's MFE algorithm and McCaskill's partition function are exact for interior loops of every size, with at most `240 (n+1)³` steps and `1130 (n+1)³` with traceback (`zuker_mfe_exact`, `zuker_fold_exact`, `mccaskill_Z_exact`, `zukerFold_steps`). Unique-MFE designability is in NP, with a verifier of at most `600 (n+1)³` steps (`turner_in_NP`). The compiled programs agree with enumeration for n = 8..16 and with the `RNAfold` reference outputs of the ViennaRNA test suite (computed, 0 mismatches).
2. **Gaps and probabilities (Lean).** A target with a stacked outermost pair has gap at most 4.10 kcal/mol and `P < 0.9988` for every word; the ceiling is attained (`gap_le_stacked`, `prob_le_stacked`, `gap_ceilings_attained`). Seven motifs, among them a 43-nt three-way junction, have certified designs with `P ≥ 99 %`. A unique MFE with gap 2.50 kcal/mol can have `P < 1/2` (`crowd43_separation`). `GCGGCAACGCUGC` has the largest core gap 3.42 kcal/mol for `(((((...)))))`, but fails with `-d2` (`word_separation13`). Frustrated targets exist with 13 sites (`frustrated13_spec`).
3. **Exponential decay (Lean).** For every word and every structure with `p` pairs, `P(T | w) ≤ exp(-p / 4,800,000)` (`universal_exp`). There is no largest length with a high probability (`no_maximal_length`), but a stem with `P ≥ 0.9` has at most 12,486 pairs (`stem_ninety`); a computed design has 8,600 pairs and `P = 0.901`.
4. **Folding during transcription (Lean).** Words with `P ≥ 99 %` at full length can be trapped: the 23-nt bulged stem is caught in a wrong hairpin with `P ≥ 99.70 %` after 16 letters, behind a barrier of 11.2 to 12.9 kcal/mol (`bulge_separation`). The designable 14-nt target `(.(.(...).).).` is at least 57 % misfolded after 12 letters in every design (`forced_trap`). Demanding the prefix target itself at every length is impossible below 5 % (`nucleation_lag`).
5. **Parameter errors (Lean).** One table within 0.08 kcal/mol per loop of Turner 2004 destroys a junction design with `P ≥ 95 %` (`junction_robust_separation`). No target with a stacked outermost pair keeps a unique optimum for independent errors of 1.37 kcal/mol per loop (`radius_le_stacked`). The hairpin family `G^p A^8 C^p A` has the exact radius 0.73 kcal/mol for all `p ≥ 3` (`hp_radius`). Five designs are certified at equilibrium, during transcription and under parameter errors at the same time (`junction_triple` and four more).

The limits of these statements are listed in section 7 of the paper.

</details>

## Citation

Pomirleanu Vlad-Andrei, *Certified Nearest-Neighbour RNA Thermodynamics in Lean 4: Verified Cubic Folding, Equilibrium Limits, Co-Transcriptional Traps, and Parameter Robustness*, version 1.0.0, Zenodo, 2026, [doi:10.5281/zenodo.24992947](https://doi.org/10.5281/zenodo.24992947). See also [`CITATION.cff`](CITATION.cff).

## Credit and reuse

Code, Lean sources and data: MIT. Manuscript and figures: CC BY 4.0. The ViennaRNA parameter file keeps its own license. See [`LICENSE`](LICENSE).

If you use a result from this study, please credit Pomirleanu Vlad-Andrei and link to the relevant proof, calculation or figure. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [Repository terms](../../../../LICENSE)

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new

[↑ Bio Works · Study index](../../../../README.md#study-index)
