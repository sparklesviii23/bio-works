# Combinatorial RNA Designability

[Bio Works](../../../../README.md#study-index)　✦　[Try the examples](#try-two-small-examples)　✦　[Credit and reuse](#credit-and-reuse)

**Pomirleanu Vlad-Andrei** · December 2026

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25073620.svg)](https://doi.org/10.5281/zenodo.25073620)

[Paper](paper/main.pdf) · [Interactive companion](https://sparklesviii23.github.io/bio-works/rna-designability/) · [Proof guide](formal/README.md)

**Can a drawing be turned into an RNA sequence?** Draw an arc for each pair of positions that should join. Fill the positions with A, C, G and U so that the drawing scores higher than every other allowed fold. Even a tie means the design fails.

For one set of rules, two small patterns tell the whole story when every pair sits beside another pair. Allow a pair to stand alone and the picture changes. The paper constructs an endless family of obstructions. No finite list of forbidden patterns covers them all. It also examines loop length, extra G–U pairs and limits on how often each letter can occur.

## Try two small examples

Each matching pair of brackets marks two positions that should pair. Each dot stays unpaired in the requested fold. From `rna-designability/`, use Python 3 to check a sequence for a nine-position hairpin.

```sh
python3 companion-app/cli/rna_cert.py "(((...)))" --model wc1 --word GGGAAACCC
```

The result should be `CERTIFIED UNIQUE OPTIMUM`. Three G letters pair with three C letters. The A letters stay in the loop. Now allow isolated pairs and ask the program to find its own sequence for three separate loops.

```sh
python3 companion-app/cli/rna_cert.py "(..)(..)(..)" --model iso
```

The expected answer is `NO DESIGN` with exit status 1. The checker exhausts the possibilities under the isolated-pair rules. The [browser version](companion-app/README.md) shows how a competing fold can defeat a proposed sequence.

## Inside this folder

| Material | Location |
|---|---|
| Paper (PDF) | [`paper/main.pdf`](paper/main.pdf) |
| Paper (LaTeX source) | [`paper/main.tex`](paper/main.tex), [`paper/references.bib`](paper/references.bib) |
| Lean 4 proofs | [`formal/`](formal/) |
| Certificate files and replay | [`witnesses/`](witnesses/) |
| Interactive companion | **<https://sparklesviii23.github.io/bio-works/rna-designability/>** · source in [`companion-app/`](companion-app/) |
| Command-line certifier | [`companion-app/cli/rna_cert.py`](companion-app/cli/rna_cert.py) |

## Verification

A full proof check needs [Elan](https://github.com/leanprover/elan), which selects the Lean version recorded in [formal](formal/). From `rna-designability/`, build the proofs first. The parentheses keep the working directory unchanged.

```sh
(cd formal && lake exe cache get && sh verify_all.sh)
```

A successful run ends with `== all checks passed`. The script builds four libraries (`IsolatedPairs`, `HairpinMinimum`, `WobbleModels`, `BalancedDesign`), replays every module with `leanchecker`, checks that each headline theorem uses only `propext`, `Classical.choice` and `Quot.sound`, and scans the sources for `sorry`, `native_decide` and added axioms.

The results on the large wobble targets (more than 1,300 sites) combine kernel-checked soundness theorems with compiled runs of verified checkers, among them the LRAT checker of the Lean standard library.
Install `xz`, `tar` and a C++17 compiler before running the certificate checks.

```bash
sh witnesses/replay.sh all
```

The [witness guide](witnesses/README.md) explains what each certificate checks and how to replay one case.

<details>
<summary><b>The four models and their results</b></summary>

## The question

In the strict Watson–Crick maximum-pair model, a target without isolated base pairs is designable if and only if it avoids two local motifs, m5 and m3•.
The paper asks whether designability stays local in four neighbouring models, and where it stops.

## Main results

1. **Isolated base pairs.** Designability has an exact characterization by an exchange colouring (`ExchangeColor.designable_iff`).
   No finite list of forbidden patterns characterizes it: there is an infinite antichain of minimal obstructions inside the motif-free class (`EligibleAntichain.obstruction_spec`, `ChainObstructions.no_finite_catalogue`).
   Deleting a pair from a stem of length three can destroy designability (`PumpBoundary.boundary`).
2. **Minimum hairpin length θ ≥ 1.** The motifs m5 and m3• become designable.
   For every θ ≥ 1 no finite set of forbidden motifs exists, for marked and for ordinary targets, and minimal obstructions have unbounded nesting depth (`Forest.plain_no_finite_forbidden_cover`, `Windows.Native.no_plain_forbidden_cover`, `Windows.Native.unbounded_cores`).
3. **G–U wobble pairs**, unit model and weighted model (WC = 2, GU = 1).
   Every target in the class G1 with at most nine branching faces is designable with C at every unpaired site (`SixPair.Planted.nine_allC`).
   A 1,684-site target in G1 with ten branching faces is not designable in either model.
   The uniform Y-shaped family is designable exactly when its arms have length at most 15.
   In the class with at most nine branching faces, stack insertion preserves designability.
   Inserting one stacked pair into a designable 1,418-site target outside this class gives an undesignable target.
   A 26-site target needs different letters at its unpaired sites.
4. **40–60% GC and runs of at most three.** Exact criterion for stacks; explicit designs for hairpins and sibling hairpins; a 13-site motif-free target that has designs but no balanced design; a 49-site target on which the local face relaxation fails; an exact optimizer that is fixed-parameter tractable in the number of pairs.

</details>

## Citation

Pomirleanu Vlad-Andrei, *Combinatorial RNA Designability Beyond the Strict Watson-Crick Model: Isolated Pairs, Minimum Hairpin Length, Wobble Pairs and Balanced Composition*, version 1.0.0, Zenodo, 2026, [doi:10.5281/zenodo.25073620](https://doi.org/10.5281/zenodo.25073620); the wobble-pair witness archives are in this repository only. See also [`CITATION.cff`](CITATION.cff).

## Credit and reuse

Code (Lean, scripts, companion): MIT. Manuscript and figures: CC BY 4.0. See [`LICENSE`](LICENSE).

If you use a result from this study, please credit Pomirleanu Vlad-Andrei and link to the relevant proof, calculation or figure. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [Repository terms](../../../../LICENSE)

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new

[↑ Bio Works · Study index](../../../../README.md#study-index)
