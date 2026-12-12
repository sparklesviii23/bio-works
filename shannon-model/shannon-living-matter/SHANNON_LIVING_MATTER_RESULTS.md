# Results: the Shannon capacity of living matter

**Pomirleanu Vlad-Andrei** · December 2026

This report records Phase 1. The [unified manuscript](paper/main.pdf) includes the later phases and the [single-stem refinements](README.md#single-stem-dna-update). The current **[EXACT BOUND]** is 1.76264646 < C(0) < 1.94774395 bits/nt.

Models: SantaLucia 2004 DNA nearest neighbours and Full Turner 2004 RNA with dangles `-d2` (`PARAMETERS.md`). Energies in dcal/mol (100 dcal/mol = 1 kcal/mol). Rates in bits per nucleotide.
"Lean" = proved in Lean 4.34.0-rc1 and checked by the kernel (axioms `propext`, `Classical.choice`, `Quot.sound` only). "Computed" = C++ engines, attacked by the independent Python skeptic (`tools/skeptic_checker.py`, no shared code). Claims that failed are in `DISPROVED_LOG.md`, the attacks that were survived in `SURVIVED_AUDIT.md`.

## Verification status

`bash formal/verify_all.sh` passed from a clean build (`formal/.lake/build` deleted before; log `formal/verify_all.log`, exit 0):

* 29 modules built one at a time with `LEAN_NUM_THREADS=1` (24 of this project, 5 reused read-only from `../turner-designability`), at most 10 GB per `lean` process, all heavy steps under the shared lock `/tmp/bio-works-heavy.lock`;
* `leanchecker` replay of all 29 modules, one after the other;
* axiom audit of 38 headline declarations (`formal/audit/Headline.lean`): only `propext`, `Classical.choice`, `Quot.sound`;
* source scan: no `sorry`, `admit`, `native_decide`, `axiom`, `implemented_by`, `extern`, `unsafe`; authorship scan of all 44 project text files: clean.

`sh tools/reproduce.sh` reproduced every computed number, codebook and certificate and passed all skeptic gates (exit 0; log `data/reproduce_log.txt`). `../turner-designability` is unchanged (no file newer than the start of this work).

## Summary

| Problem | Main result | Status |
|---|---|---|
| 1. Hairpin-free DNA capacity, `τ = 0` | `1.5277 ≤ C(0) ≤ 1.9782` (Lean); `1.5619 ≤ C(0) ≤ 1.9625` (computed) | interval, exact value open |
| 1. same, `τ = 4.00` kcal/mol | `C(400) ≥ 1.6184` (Lean) | upper bound = run ≤ 3 baseline |
| 2. Codebooks `M(10, del1, τ)` | 2323 words with cross-dimer floor −1.29 kcal/mol (Lean); 5467 words at −4.00 kcal/mol (computed) | upper bounds computed |
| 3. Dual-coding capacity | exact `C_dual(PWGG) = log₂10/12`; `C_dual(RRRRR) ≥ log₂53/15`; obstruction `C_dual = 0` for all L (Lean) | ∀L positive rate: open |
| 4. Genetic-code Pareto optimality | Earth's code is **not** Pareto-optimal in the block class (Lean) | |
| 5. Overlapping frames | frame +1 obstructed by exactly MI, MK, MM, MN, MT; frame +2 always feasible (Lean) | rates computed |

## Part 1. Thermodynamically constrained DNA channels

Constraints: no run of four, GC count between 40 and 60 % of the word, no `GGG N₁₋₇ GGG N₁₋₇ GGG N₁₋₇ GGG`, every single-stem hairpin at least `−τ` (`Admissible τ w` in Lean). `C(τ) = limsup (1/n) log₂ #{admissible words of length n}`. Baseline (run ≤ 3 alone): `log₂ 3.951373… = 1.982354`.

### 1.1 Capacity

* **Lean `capacity_lower_0`.** For every `N` at least `0.979 · 39714^N` distinct admissible words of length `10N` exist at `τ = 0`. Hence `C(0) ≥ log₂(39714)/10 = 1.527736`.
  Construction: every 5-letter window has at least three letters A or C, no factor from a list `F0` of 13 words, no `GGG`, GC count 4–6 in every block of ten. Reverse complementation exchanges {A, C} with {G, T}, so stems have at most four pairs (`stem_le_four`); a finite check bounds the four-pair stems whose two strands avoid `F0` (`floor_stem`). The count holds for every `N` by a layered Collatz–Wielandt certificate (`cnt_lower`, 25,600 entries).
* **Lean `capacity_lower_400`.** At `τ = 400` no forbidden factors are needed (the floor of stems with at most four pairs is exactly −335, `floor_sharp`): at least `c · 74459^N` words, `C(400) ≥ 1.618416`.
* **Lean `capacity_upper_0`.** Every list of distinct admissible words of length `n + 8` has at most `65536 · 34472882 · 3.9399^n` elements: `C(0) ≤ log₂ 3.9399 = 1.978159 < 1.982354`. The hairpin constraint lowers the capacity strictly. Certificate: the 9-window relaxation, 65,536 states, 20,066 removed edges each with a witness (run of four or stem below 0), checked in 16 parts.
* **Computed** (window relaxations up to 12 letters, window-majority constructions with block length 10; `data/capacity/`):

| τ (dcal/mol) | lower bound | upper bound (m = 12) | drop below baseline |
|---:|---:|---:|---:|
| 0 | 1.527740 (1.561923 with blocks of 20) | 1.962458 | 0.0199 – 0.4204 |
| 100 | 1.567743 | 1.977634 | 0.0047 – 0.4146 |
| 200 | 1.604902 | 1.981323 | 0.0010 – 0.3775 |
| 300 | 1.614557 | 1.982263 | 0.0001 – 0.3678 |
| 400 | 1.618417 | 1.982354 | 0 – 0.3639 |

* **Not of finite type** (`DISPROVED_LOG.md` D1): the stem `GCGCGC` with a 710-site loop has energy −1, so violations exist that no window of fewer than 722 letters sees. The exact capacity is therefore not the spectral radius of a finite matrix, and the interval above is what is proved.
* The per-word GC window does not bind the relaxation: its maximum-entropy GC fraction is about 0.483.

### 1.2 Codebooks

Codebook of length `n`: admissible words (`τ = 0`), no self-dimer and no cross-dimer below `−τ_inter` (single-segment duplexes, symmetry correction for self-complementary homodimers), and single-deletion correcting (no common subsequence of length `n − 1`) or Hamming distance ≥ 3.

* **Lean `codebook_del10`.** 2323 distinct words of length 10; `τ_inter = 129`; single-deletion correcting. Rate 1.1182. The cross-dimer property holds for **every** pair structurally: all codewords are majority words, so a duplex has at most four pairs (`seg_le_four`), and four-pair segments whose strands avoid `F0` cost at least −129 (`dup_floor`; sharp, `dupFloor0_sharp`: `GAAA`/`TTTC`). The deletion property is certified by the sorted list of all 18,049 subsequences of length 9.
* **Computed** (greedy constructions; upper bounds: fractional cover `Σ_y max 1/r(x)` over subsequences for deletions, packing of radius-1 balls inside the admissible set for Hamming distance):

| n | words | τ_inter | distance | admissible words | M ≥ | M ≤ |
|---:|---|---:|---|---:|---:|---:|
| 10 | all | 400 | 1 deletion | 608,908 | 5467 | 30,323 |
| 10 | all | 400 | Hamming 3 | 608,908 | 3931 | 31,474 |
| 10 | majority | 129 | 1 deletion | 57,127 | 2323 (Lean) | 6918 |
| 10 | majority | 129 | Hamming 3 | 57,127 | 1795 | 5640 |
| 12 | majority | 129 | 1 deletion | 478,803 | 15,739 | 55,089 |
| 12 | majority | 129 | Hamming 3 | 478,803 | 12,356 | 41,361 |

  Upper bounds in the "majority" rows hold for codebooks of majority words only. Lexicographic greedy beats the Varshamov–Tenengolts-class-first order (`DISPROVED_LOG.md` D6). NoGQuadruplex is automatic for length 10 (vacuity audit).

## Part 2. Dual coding of protein-coding sequences

`C_dual(p) = log₂ #{T : some word that translates into p has T as its unique optimum} / (3 |p|)` (`DualDesignable` in Lean, gap ≥ 1).

### 2.1 Dual-coding structural capacity

* **Lean `card_le_syn`.** `#T(p) ≤ |Syn(p)|`, so `C_dual(p) ≤ log₂ 6 / 3 = 0.8617` for every peptide.
* **Lean `obstruction`.** If every residue is Lys or Glu, or every residue is Phe, the open chain is the only dual-designable structure, for every length: `C_dual = 0` although up to `2^L` synonymous words exist.
* **Lean `pwgg_exact`.** Pro-Trp-Gly-Gly has exactly 10 dual-designable structures (64 synonymous words: 62 unique-optimum certificates, 2 tie certificates): `C_dual(PWGG) = log₂10/12 = 0.27683`.
* **Lean `r5_lower`.** Arg₅ has at least 53 (computed: exactly 53 of 7776 words): `C_dual(RRRRR) ≥ 0.38186`.
* **Computed.** All 160,000 peptides of length 4: mean `#T` = 2.0993, maximum 19 (PRGG: 0.35399), four peptides with none (MHWP, MQWP, WPMH, WPMQ: every synonymous word has a tie). Length 6: LSRLSR has 157 structures (0.40526).
* **Open.** A positive lower bound on `C_dual` for an explicit family and **every** length was not obtained. Computed peptides of length 5 and 6 reach 0.38–0.41 (RRRRR, SRLSRL, LSRLSR); a proof for all lengths needs a theorem on unique optima of concatenated words under `-d2`, which is not part of this work.

### 2.2 Genetic-code Pareto optimality

Code class: the block class of Freeland and Hurst (synonymous blocks and stop codons of the standard code fixed, the 20 amino acids assigned to the blocks by a bijection; 20! codes). Error tolerance: sum over the 526 ordered sense–sense single-base substitutions of the squared polar-requirement difference.

* **Lean `invariance`.** For a code of the class, the dual-designable structures of `p` are those of `π⁻¹(p)` under the standard code. Every capacity that treats peptides alike is identical for all 20! codes.
* **Lean `earth_dominated`.** Exchanging the Arg and Tyr blocks gives error sum 242250 < 273182 (mean 4.6055 against 5.1936; `ms_standard` reproduces Haig & Hurst's 5.19) with the same capacity. **Earth's code is not Pareto-optimal** in this class.
* **Lean `ms_best`.** The best assignment found by annealing has error sum 183498 (mean 3.4886); optimality over 20! is not claimed. Computed: 116 of 10⁶ random block codes beat the standard code.
* **Computed (natural composition).** Weighting peptides of length 4 by Swiss-Prot 2026_04 amino-acid frequencies breaks the invariance: standard code E|T| = 2.6813, R↔Y exchange 2.4539. Still, codes exist that are better on both axes (e.g. `ACDEFGHIKLMNPQRSTVWY → GPDECANFQIWHSKLVTRYM`: error sum 267886, E|T| = 3.1934): not Pareto-optimal on this plane either.

### 2.3 Overlapping reading frames

* **Lean `forced_plus1`, `overlap_obstruction`.** Exactly five frame-0 dipeptides force a stop codon into frame +1: MI, MK, MM, MN, MT (Met = AUG, the second residue begins with A, frame +1 reads UGA). A peptide containing one of them has no stop-free frame +1 over that position, for every length and every codon choice.
* **Lean `no_forced_plus2`, `frame2_feasible`.** No dipeptide forces a stop in frame +2, and every peptide of every length has a word whose frame +2 is stop-free (codons not ending in U; every stop codon begins with U).
* **Computed** (exact subset automata, `data/dual/overlap_rates.txt`): peptides admitting a stop-free frame +1 grow like 19.7591^L (fraction 0.98796^L); realisable pairs (frame-0 peptide, frame-shifted peptide) grow like 55.3005^L in both frames: 1.9297 bits/nt for the pair, against 1.4406 for one protein. The joint spectral radius of the 400 codon-pair transfer matrices is 2 (attained by Leu/Cys; product norms `2^{k+1}`, `k ≤ 6`), so `|Syn(P, Q)| = O(2^L)` and the structural capacity of an overlapping pair is at most 1/3 bit/nt asymptotically. Example: Arg₅ in frame 0 with Gly₅ in frame +1, run ≤ 3 and NoGQuadruplex: 128 words, 15 uniquely folded structures (0.2442).

## Scope and limits

* DNA: single-stem hairpins and single-segment duplexes with SantaLucia 2004 stacks, loop initiation, terminal A·T and symmetry terms; no terminal mismatches, dangles, special loops or interrupted stems.
* RNA: the model of `../turner-designability/FULL_MODEL.md`; RNAfold was not run in this project (the engine was compared with ViennaRNA reference output there).
* Codebook and capacity searches are heuristic; only the values marked Lean are proved, and optimality is claimed only where a theorem says so.

## Files

| Path | Content |
|---|---|
| `formal/DNA/SantaLucia.lean` | tables, loop rule, hairpin and duplex models, checks with soundness proofs |
| `formal/DNA/Counting.lean` | automata, counts for every length, Collatz–Wielandt lower and upper bounds |
| `formal/DNA/CapacityBounds.lean`, `UpperCore.lean`, `UpperChunk*.lean`, `CapacityUpper.lean` | Part 1.1 |
| `formal/DNA/Codebooks.lean`, `CodebookCheck.lean` | Part 1.2 |
| `formal/DNA/CrossCheck.lean` | kernel recomputation of 200 hairpin and 100 duplex minima of the C++ engine |
| `formal/DualCoding/GeneticCode.lean`, `StructuralCapacity.lean`, `CodeOptimality.lean`, `OverlapFrames.lean` | Part 2 |
| `formal/**/Certs*.lean` | generated certificate data |
| `tools/dna_thermo.hpp`, `dna_capacity.cpp`, `dual_coding.cpp` | engines |
| `tools/skeptic_checker.py` | independent falsifier |
| `tools/gen_*.py`, `overlap_rates.py`, `pareto_weighted.py` | generators and exact automata |
| `formal/verify_all.sh`, `tools/reproduce.sh` | verification and reproduction |
