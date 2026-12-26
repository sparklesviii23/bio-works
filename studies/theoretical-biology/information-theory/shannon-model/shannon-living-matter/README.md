# The Shannon Capacity of Living Matter

Pomirleanu Vlad-Andrei · December 2026

[Plain-language overview](../README.md) · [Manuscript](paper/main.pdf) · [Theorem index](THEOREM_INDEX.md)

**How can a limit be checked without listing every DNA sequence?** One calculation counts enough allowed sequences to establish a lower bound. Another counts a larger set that includes every allowed sequence. This gives an upper bound. The two calculations approach the answer from opposite sides.

A certificate is a saved record of the numbers needed to check an argument. The scripts in rounds 9 and 6 check the current bounds using integer arithmetic. The updated interval is **1.76277386 < C(0) < 1.94764223 bits per nucleotide**. The manuscript predates these refinements, so its interval is wider.

## Inside this folder

This publication includes the unified manuscript, its bibliography, the theorem index, phase reports and fourteen rounds of capacity results with independent finite checks. The six original Lean developments, large data sets and historical build environments are separate. The proof checks below run directly from this folder.

* Manuscript: [`paper/main.pdf`](paper/main.pdf) (source `paper/main.tex`, bibliography `paper/refs.bib`)
* Every headline Lean declaration of the six phases: [`THEOREM_INDEX.md`](THEOREM_INDEX.md)
* Citation metadata: [`CITATION.cff`](CITATION.cff), [`.zenodo.json`](.zenodo.json); licences: [`LICENSE`](LICENSE)

## Verify the interval

To replay the current interval from `shannon-living-matter/`, use Python 3.9+ and a C++17 compiler named `c++`
with unsigned 128-bit support. Run the scripts sequentially. They require no third-party packages or network access.

```sh
python3 -B capacity_tightening_r9/verify_all_certificates_r9.py
python3 -B capacity_tightening_r6/verify_all_certificates_r6.py
```

Round 9 verifies the lower and finite-length bounds. Round 6 verifies the upper bound. The manuscript covers the earlier results.
The [baseline lock](capacity_tightening/BASELINE_LOCK.md) records the pre-refinement manuscript
at commit `78ed70b`. Its historical manuscript hash refers to that revision.

## Building the manuscript

```bash
cd paper && tectonic main.tex
```

The proof appendices and the TikZ/pgfplots figures are included in `main.tex`; no external image is needed.

<details>
<summary><b>Single-stem DNA bounds and later rounds</b></summary>

## Single-stem DNA update

**[EXACT BOUND]** At threshold zero, **1.76277386 < C(0) < 1.94764223 bits/nt**.
For every length `n ≥ 6,655`, at least `3.39349964^n / 2` words meet all the constraints.
The interval has width 0.18486837 bits/nt. The exact value remains open.
These certificates are separate from the six Lean developments.

| Round | Lower | Upper | Proof and scope |
|---|---:|---:|---|
| 1 | 1.68606390 | 1.95079313 | [First-moment correction and fixed-graph ceiling](capacity_tightening/CERTIFIED_BOUNDS_SUMMARY.md) |
| 2 | 1.75475925 | 1.94997636 | [Ten-letter windows and empirical study](capacity_tightening_r2/CERTIFIED_BOUNDS_R2.md) |
| 3 | 1.76109800 | 1.94884041 | [Eleven-letter windows and overlap equations](capacity_tightening_r3/CERTIFIED_BOUNDS_R3.md) |
| 4 | 1.76134910 | 1.94774395 | [All exclusions through span 19 and a long-arm estimate](capacity_tightening_r4/CERTIFIED_BOUNDS_R4.md) |
| 5 | 1.76264646 | 1.94774395 | [Two-sided counting and a guarantee at every large length](capacity_tightening_r5/CERTIFIED_BOUNDS_R5.md) |
| 6 | 1.76264646 | 1.94764223 | [Selective span 20](capacity_tightening_r6/CERTIFIED_BOUNDS_R6.md) |
| 7 | 1.76269748 | 1.94764223 | [Endpoint weights](capacity_tightening_r7/CERTIFIED_BOUNDS_R7.md) |
| 8 | 1.76275254 | 1.94764223 | [Limiting pressure and the GC criterion](capacity_tightening_r8/CERTIFIED_BOUNDS_R8.md) |
| 9 | 1.76277386 | 1.94764223 | [GC frequency and the finite-span obstruction](capacity_tightening_r9/CERTIFIED_BOUNDS_R9.md) |

[Issue #1](https://github.com/sparklesviii23/bio-works/issues/1) tracks whether whole-word GC filtering changes the infinite-span capacity. The current bounds include results obtained after the manuscript.

## Rounds 10–14

**[EXACT THEOREM]** At threshold zero, every ergodic entropy maximizer gives equal conditional probability to all legal ways of refilling a fixed interval given its entire exterior. For a typical exterior the logarithm of the number of refills per site converges in mean to the full unfiltered entropy. A separate construction proves exact pressure and GC duality when both ends carry a prescribed 17-letter word.

**[CONJECTURE]** An ergodic maximizer has GC mean in the closed 40–60% band. This and effective convergence for the unrestricted threshold-zero model remain open. The certified capacity interval above is unchanged.

[Round 14 article, 60 pages](capacity_tightening_r14/article_r14.pdf) · [Results and bounds](capacity_tightening_r14/CERTIFIED_BOUNDS_R14.md) · [Proof map](capacity_tightening_r14/PROVED.md) · [Open problems](capacity_tightening_r14/OPEN_PROBLEMS.md) · [Verification](capacity_tightening_r14/VERIFICATION.md)

| Round | Main result | Source |
|---|---|---|
| 10 | GC preservation and effective approximation for integer thresholds of 400 and above | [Report](capacity_tightening_r10/CERTIFIED_BOUNDS_R10.md) |
| 11 | The sufficient threshold falls to 297 | [Report](capacity_tightening_r11/CERTIFIED_BOUNDS_R11.md) |
| 12 | Threshold-zero mean bounds and a legal 37-letter word with no next letter | [Report](capacity_tightening_r12/CERTIFIED_BOUNDS_R12.md) |
| 13 | Recurrent pressure, sparse erasures and a failure of monotonicity | [Article](capacity_tightening_r13/article_r13.pdf) |
| 14 | Conditional entropy, prescribed ends, periodic approximation and limits of the general method | [Proofs](capacity_tightening_r14/LATEX_THEOREMS_DROPIN_R14.tex) |

Run the Round 14 finite checks offline with Python 3.9 or later from this directory.

~~~sh
python3 -I -B capacity_tightening_r14/verify_all_certificates_r14.py
~~~

The analytic proofs require mathematical review. The [replay record](capacity_tightening_r14/REPLAY.txt) covers the exact finite checks. The manuscript, the locked Lean model and the earlier rounds retain their original scope.

</details>

<details>
<summary><b>Models, research phases and verification status</b></summary>

## Models

* DNA, single-stem model: SantaLucia 2004 nearest-neighbour stacks and loop table, terminal A·T penalty, run ≤ 3,
  GC 40–60 %, no G-quadruplex motif, no single-stem hairpin below −τ (`PARAMETERS.md`).
* DNA, nested multi-stem model: full loop decomposition with every constant from the ViennaRNA 2.8.0 DNA file
  `dna_mathews2004.par`. The multiloop and loop-asymmetry constants come from this file, because the SantaLucia–Hicks
  values could not be obtained in machine-readable form (`../shannon-living-matter-v2/PARAMETERS_V2.md` §2).
* RNA: Full Turner 2004 with dangles `-d2` (ViennaRNA 2.8.0 `rna_turner2004.par`), enthalpy tables for finite
  temperature, modified-base parameters for m1Ψ and m6A, H-type and kissing pseudoknots with Dirks–Pierce constants.

Energies are exact integers in dcal/mol; rates are in bits per nucleotide.

## Original phase layout

The table describes the full research workspace. This package includes the unified paper, the nine refinements and selected historical reports.

| Phase | Folder | Results | Main contributions |
|---|---|---|---|
| 1 | `shannon-living-matter/` (this folder) | `SHANNON_LIVING_MATTER_RESULTS.md` | first DNA capacity interval, strict drop below run ≤ 3, 2,323-word codebook, `C_dual(PWGG)` exact, obstruction, Pareto failure of the standard code, frame +1 forced stops |
| 2 | `../shannon-living-matter-v2/` | `SHANNON_V2_RESULTS.md` | dual-coding rate 1/7 for all L ≥ 28 (→ 1/6), DNA interval [1.571723, 1.974162], n = 12 codebooks, noisy converses, viral overlap audit, m1Ψ two-way separation |
| 3 | `../shannon-living-matter-v3/` | `SHANNON_V3_RESULTS.md` | `C(0) ≤ 1.962475`, full multi-stem model and `C_full(0) ≤ 1.967390`, asymptotic codebooks (rate ≥ 0.130322), frame +2 stop-avoidance law |
| 4 | `../shannon-living-matter-v4/` | `SHANNON_V4_RESULTS.md` | `C(0) ≥ 1.598588`, stack-free barrier 1.167987, Boltzmann channel theory, thermal gain, CAI collapse, pools, concentration safety, block-class forced stops, three-axis domination of the standard code, bacterial and eukaryotic overlaps |
| 5 | `../shannon-living-matter-v5/` | `SHANNON_V5_RESULTS.md` | `C(0) ≥ 1.599761` (Lean), ≥ 1.647493 (exact integers), `C_full(0) ≥ 1.368763`, codebooks of rate ≥ 0.552074, Fano bound, pseudoknots 2 → 5, triple coding, class ceilings |
| 6 | `../shannon-living-matter-v6/` | `SURVIVED_AUDIT_V6.md`, `DISPROVED_LOG_V6.md`, `data/w*/REPORT.txt` | exact danger radii 8 / 37 / 160 / 710, `C(0) ≥ 1.645214` (Lean), > 1.678831 (exact integers), barriers for upper-bound methods |

Every phase folder also contains `PARAMETERS*.md`, `DISPROVED_LOG*.md` (refuted claims and caught defects),
`SURVIVED_AUDIT*.md` (attacks that were survived) and, from Phase 2 on, `data/PROVENANCE*.md`.

## Master scorecard

Status: **Lean** = checked by the Lean 4 kernel, axioms ⊆ {`propext`, `Classical.choice`, `Quot.sound`};
**exact integer** = computer proof in exact arithmetic, re-derived independently, not formalised;
**computed** = engine output attacked by the falsifier.

| Problem | Best result | Status |
|---|---|---|
| Hairpin-free DNA capacity `C(0)` | `1.645214 ≤ C(0) ≤ 1.962475` | Lean |
| | `1.76277386 < C(0) < 1.94764223` | exact integer |
| | `C(0) ≤ 1.978159 < 1.982354` (run ≤ 3 alone); not of finite type (710-site loop) | Lean; exact integer |
| Full multi-stem DNA capacity `C_full(0)` | `1.368763 ≤ C_full(0) ≤ 1.967390`; stack-free languages ≤ 1.167987 | Lean |
| Codebooks | n = 10: 2,323 words (1 deletion); n = 12: 988 words (2 deletions), 750 words (Hamming 5) | Lean |
| | every n ≥ 30: rate ≥ 0.552074, Hamming distance `5⌊n/30⌋` | Lean |
| | every n ≥ 16 and every concentration: monomer-safe codebooks of rate ≥ 0.130322 | Lean |
| | unordered pool of M strands: exact overhead `log₂ M!` | Lean |
| Dual coding | `#T(PWGG) = 10`, `#T(RRRRR) ≥ 53`; `C_dual = 0` on {Lys, Glu}^L and Phe^L | Lean |
| | `C_dual ≥ 1/7` for L ≥ 28, family rate → 1/6 (`Gly^m·Lys·Pro^m`) | Lean |
| | ceilings: 0.8617 (all), 2/3 (no Leu, Ser, Arg), human composition in (0.56015, 0.56016) | Lean |
| | 0.5107 at L = 11 (`Ser^m·Lys·Arg^m`) | computed |
| Biological layers | CAI collapse of YMMWW at 0.955496; CAI ≥ 0.85 family ≥ 1/20; WWPWPMP 2 → 5 with pseudoknots; 111 triple-coding structures (0.2954); m1Ψ separation CMMM / HMWW; co-transcriptional separation WMECHFW | Lean |
| Boltzmann channel, 37 °C | Fano bound; GPEAGM `C₃₇ ≥ 3.4541` bits; strict loss (YMMWW); thermal gain `C₀ = 0 < C₃₇` (MWCK) | Lean |
| | LSRG sweep 20–60 °C: 0.2617 → 0.0643 bits/nt | computed |
| Genetic code | forced stops 5 / 0 in every block-class code, minimum 0 / 0 over all codes; GRHQVLNYCPMWAKSTIFED beats the standard code on error, survivability and E\|T\| | Lean (E\|T\| on the computed Phase 2 census) |
| Overlapping genes | frame +1: 0 of 89,219 viral and 0 of 7,725 bacterial positions; viral frame +2 OR 2.058, explained by stop avoidance ×1.0546–1.0843 (Lean), Met enrichment 1.59× and a doubly-coding Markov model ×1.70–2.96 | empirical |

## Verification status

| Phase | `formal/verify_all.log` |
|---|---|
| 1 | passed (29 modules, 38 headline declarations, 10,962 s) |
| 2 | passed (83 modules, 16 headline declarations, 3,306 s) |
| 3 | passed (199 modules, 16 headline declarations, 12,198 s) |
| 4 | passed (83 modules built, 83 of 83 replayed, 38 headline declarations, 25 generated files identical, 1,518 s; run of 2026-12-12 02:16) |
| 5 | passed (102 modules built, 102 of 102 replayed, 38 headline declarations, 37 generated files identical, 1,898 s; run of 2026-12-12 02:42) |
| 6 | passed (46 modules built, 46 of 46 replayed, 19 headline declarations, 34 generated files identical, 862 s; run of 2026-12-12 03:14) |

All six phases pass every step, with headline axioms limited to `propext`, `Classical.choice` and `Quot.sound`.
Phases 4, 5 and 6 were re-verified on 2026-12-12 in that order, so that the sibling check of each run covers the
final state of the folders it reads. The Phase 4 aggregate temperature sweep (`data/m5/capacities.tsv`,
`summary.txt`) was not regenerated; the manuscript reports the LSRG example at 20–60 °C and the 480-channel gate
statistics recorded in `SHANNON_V4_RESULTS.md`.

</details>

<details>
<summary><b>Historical builds requiring the separate six-phase workspace</b></summary>

## Historical six-phase builds

The following commands require the original six-phase workspace. To verify the current interval from this publication, use the [two standalone checks](#verify-the-interval) above.

Start each command from the parent of the six phase folders. Each `tools/reproduce.sh` regenerates the computed numbers, tables,
certificates and generated Lean files and runs the falsifier gates (log: `data/reproduce_log.txt`). Each
`formal/verify_all.sh` runs the six verification steps: clean build, `leanchecker` replay, axiom audit, source and
authorship scans, byte-for-byte regeneration of generated Lean files, and a check that sibling folders did not change.

```bash
cd shannon-living-matter && bash tools/reproduce.sh && bash formal/verify_all.sh
```

```bash
cd shannon-living-matter-v2 && bash tools/reproduce.sh && bash formal/verify_all.sh
```

```bash
cd shannon-living-matter-v3 && bash tools/reproduce.sh && bash formal/verify_all.sh
```

```bash
cd shannon-living-matter-v4 && bash tools/reproduce.sh && bash formal/verify_all.sh
```

```bash
cd shannon-living-matter-v5 && bash tools/reproduce.sh && bash formal/verify_all.sh
```

```bash
cd shannon-living-matter-v6 && bash tools/reproduce.sh && bash formal/verify_all.sh
```

Notes:

* Toolchain: Lean 4 `v4.34.0-rc1` (`formal/lean-toolchain`), Mathlib as pinned in `formal/lake-manifest.json`; C++17;
  Python 3.
* Memory: the scripts keep Lean below about 15 GB in total (`tools/hw.sh` from Phase 4 on; at most three Lean
  processes at `-M 4500` or two at `-M 6000`). Phase 3 also accepts `PAR` / `PARCHECK` for larger machines.
* Phase 4: `SEARCH=1` repeats the M1 annealing search; `FETCH=1` downloads missing GenBank files.
* Phase 6: `tools/reproduce.sh` calls `reproduce_w1.sh` to `reproduce_w3.sh`; the 12-window tracker run needs
  `W3_HEAVY=1`.
* Long searches skipped by default are listed in the headers of the `tools/reproduce*.sh` scripts.

</details>

## Credit and reuse

Code (Lean sources, C++ engines, Python tools, scripts): MIT. Manuscript, figures and derived data: CC BY 4.0.
See [`LICENSE`](LICENSE) for the third-party parameter files and data.

If you use a result from this study, please credit Pomirleanu Vlad-Andrei and link to the relevant proof, calculation or figure. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [Repository terms](../../../../../LICENSE)

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new

[↑ Bio Works · Study index](../../../../../README.md#study-index)
