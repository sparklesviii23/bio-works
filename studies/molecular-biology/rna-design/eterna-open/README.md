# A Complete Unique-MFE Classification of Eterna100

[Bio Works](../../../../README.md#study-index)　✦　[Paper (PDF)](paper/main.pdf)　✦　[LaTeX source](paper/main.tex)　✦　[Result tables](results/README.md)

**Pomirleanu Vlad-Andrei** · December 2026 · version 1.0.0

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24992959.svg)](https://doi.org/10.5281/zenodo.24992959)

---

## Research question

RNA inverse folding asks for a nucleotide sequence that folds into a specified secondary structure. Inverse folding programs are commonly evaluated on the **Eterna100** benchmarks—100 target structures of 12 to 400 nucleotides designed by Eterna players for ViennaRNA 1 (**Eterna100-V1**), together with a revised set (**Eterna100-V2**) in which 19 targets that appeared unsolvable under ViennaRNA 2 were modified by small insertions and deletions.

When a search algorithm fails on a benchmark target, two explanations are confounded: the search procedure may be insufficient, or the thermodynamic model may admit no solution at all. Prior work (notably FastMotif) proved 18 targets of Eterna100-V1 impossible under the default ViennaRNA 2 model, while 79 targets had known solutions; three V1 targets (#68, #97, and #100) remained undecided, and the designability of the 19 revised targets in Eterna100-V2 had not been systematically established.

This study asks four concrete questions under a single, fixed folding model:

1. **Which of the 200 targets across Eterna100-V1 and Eterna100-V2 admit a unique minimum free energy (uMFE) sequence, and which do not?**
2. **Did the Eterna100-V2 revisions actually remove thermodynamic impossibility under the uMFE criterion?**
3. **How many natural RNA secondary structures in ArchiveII are excluded by local motifs—including motifs larger than three loops—under the same model?**
4. **Can motif-based impossibility proofs be made independently checkable, and formally verified in a proof assistant without trusting the program that found them?**

---

## Model and criterion

All results apply specifically to the default energy model of **ViennaRNA 2**: Turner 2004 nearest-neighbor parameters, `-d2` dangling ends, 37 °C, Watson–Crick and G–U base pairs only, hairpin loops of at least 3 unpaired nucleotides, and bulges or internal loops of at most 30 unpaired nucleotides.

The designability criterion is **unique minimum free energy (uMFE)**: for a sequence $x$ and target structure $y$, the energy gap to the best competing valid structure,

$$
\mathrm{gap}(x, y) = \min_{S \neq y} E(x, S) - E(x, y),
$$

must be strictly positive. A tie ($\mathrm{gap} = 0$) does not count. Because ViennaRNA stores energies as integer multiples of 0.01 kcal/mol, comparison with zero is exact.

The distinction from the standard printed-structure benchmark rule matters in practice. When several structures share the minimum energy, `RNAfold` outputs only one of them, so tied sequences can pass the printed-structure rule. For example, the public dataset sample for #90-V2 is printed by `RNAfold` as the target structure, yet `RNAsubopt` shows it is tied with 255 other structures of identical free energy (256 equal optima). Requiring a unique MFE is the weakest condition under which the energy model predicts the target structure and no alternative.

Every result in this study is labeled with one of two evidence levels:
- **Lean:** formally proved about the Turner 2004 energy function and checked by the Lean 4 kernel (`leanchecker`), using standard axioms only.
- **Computed:** produced by search or refutation software and verified by a separately written checker and/or ViennaRNA tools.

---

## Summary of findings

### 1. Complete classification of Eterna100-V1 and Eterna100-V2

All 200 targets are classified, with no targets left open ([`results/classification.tsv`](results/classification.tsv)):

| Benchmark | Designable (total) | Dataset sample | Sequence from this study | Impossible (Lean) | Impossible (Computed) | Open |
|---|---:|---:|---:|---:|---:|---:|
| **Eterna100-V1** | **80** | 75 | 5 | 4 | 16 | 0 |
| **Eterna100-V2** | **98** | 88 | 10 | 1 | 1 | 0 |
| **Combined** | **178** | **163** | **15** | **5** | **17** | **0** |

- On **Eterna100-V1**, 80 targets are designable and 20 are impossible. Eighteen of the 20 impossible targets agree with Table 4 of FastMotif; **#97-V1** and **#100-V1** are newly proved impossible. The 19 targets replaced by Eterna players when creating V2 correspond exactly to V1's impossible targets except #72.
- On **Eterna100-V2**, 98 targets are designable and 2 are impossible: **#72-V2** (unchanged from V1, so its impossibility follows from V1) and **#87-V2** (newly proved impossible despite its V2 revision).
- These totals fix the maximum achievable uMFE scores under ViennaRNA 2 defaults at **80/100 for V1** and **98/100 for V2**. Published solvers already approach the V1 ceiling (up to 78/80), whereas a larger gap remains on V2 (up to 87/98 reported under uMFE). These ceilings do not apply to other parameter sets such as Turner 1999 (ViennaRNA 1.8.5), under which all 100 V1 targets can be solved.

### 2. Newly settled targets

Across the 15 targets lacking a unique-MFE sequence in the current public dataset samples, an evaluation of 22 to 34 distinct earlier sequences from three dataset releases and six published solver benchmarks found existing unique-MFE sequences for six structures (#16, #31, #63, #82 in V1/V2; #50-V2 and #78-V2). For the remaining seven targets below, no prior uMFE resolution was found in the public sources examined (non-public Eterna player sequences for #100-V2 and non-public KnitNet sequences for #90-V2 could not be inspected):

| Target | Name | Length | Classification | Key details | Evidence |
|---|---|---:|---|---|---|
| **#87-V2** | Cat's Toy 2 | 100 nt | **Impossible** (never unique) | Revision removed V1's 3-loop obstruction and allows a 2-way tie, but a 7-loop motif (321 leaves, 29 rivals) forces $\mathrm{gap} \le 0$. | Lean |
| **#97-V1** | Hoglafractal | 400 nt | **Impossible** (not even tied) | Excluded by a 4-loop exterior motif (6 leaves, 2 rivals); every sequence has $\mathrm{gap} \le -0.30$ kcal/mol. (#97-V2 is designable, gap 0.50 kcal/mol.) | Lean |
| **#100-V1** | Teslagon | 382 nt | **Impossible** (never unique) | Excluded by the 7-helix central junction plus one arm (7 loops, 298 leaves, 38 rivals). Bound is sharp: a computed sequence attains a 2-way tie ($\mathrm{gap} = 0$), though `RNAfold` prints the rival. | Lean (tie: Computed) |
| **#68** (V1 = V2) | Taraxacum officinale | 282 nt | **Designable** | Three sequences found via outside-in beam search; gap 0.20 kcal/mol, $P(\text{target}) \approx 5.5\times 10^{-4}$ to $1.0\times 10^{-3}$. | Computed |
| **#90-V2** | Gladius | 400 nt | **Designable** | Four sequences found by exact enumeration of strict motif sequences plus annealing; gap 0.10 kcal/mol, $P(\text{target}) \approx 5.0\times 10^{-9}$ to $4.1\times 10^{-8}$. | Computed |
| **#99-V2** | Shooting Star | 370 nt | **Designable** | Three sequences found by repairing the single tied pair (93–121) of the dataset sample using strict motif lists; gap 0.10 kcal/mol, $P(\text{target}) \approx 4.9\times 10^{-9}$ to $1.6\times 10^{-8}$. | Computed |
| **#100-V2** | Teslagon | 381 nt | **Designable** | Differs from V1 by one fewer unpaired nucleotide; two sequences found via forced-arm seeding; gap 0.10 kcal/mol, $P(\text{target}) \approx 5.1\times 10^{-6}$ and $1.4\times 10^{-5}$. | Computed |

Two structural observations stood out during the search and refutation work:
- **Revisions can allow ties without allowing uniqueness:** In #87-V2, no motif of at most 5 loops ruled out the revised target, and a tied solution is printed by `RNAfold`; only a 7-loop motif showed that no sequence can make the target strictly optimal.
- **Apparent local bottlenecks can be misleading:** In #90-V2, one unit of the four-isolated-pair chain in the right arm has only 16 strict sequences out of 884,736, suggesting an obstruction. Exact bottom-up enumeration showed the opposite: 2, 3, and 4 chained units admit 1,635, 88,676, and 2,362,547 strict sequences respectively, which then served as move blocks to solve the full 400-nt target.

All twelve newly reported sequences for #68, #90-V2, #99-V2, and #100-V2 were confirmed by `RNAfold`/`RNAsubopt` 2.6.4, the ViennaRNA 2.8.0 library, an independently implemented exact folding engine, and `eterna-validator --unique-mfe`.

### 3. Natural RNAs in ArchiveII

To test how motif-based impossibility behaves beyond synthetic puzzles, the refuter was applied to the ArchiveII dataset (3,857 entries across ten RNA families). Removing pseudoknotted pairs yields **2,391** distinct structures. Of these, **208** lie outside the folding model (135 contain hairpins shorter than 3 nt, 71 contain bulges or internal loops longer than 30 nt, and 2 have no pairs at all), leaving **2,183** distinct structures inside the model:

- **507 of 2,183 structures (23.2%) are proved impossible under uMFE.**
- Motifs with at most 3 loops exclude **494** structures; motifs with 4 or 5 loops exclude an additional **13** structures (2.6% of all refuted structures). Larger junction motifs added none.
- Exclusion rates vary widely by RNA family—high in 16S rRNA (19/19 inside-model structures), 23S rRNA (1/1), Group I introns (43/86), and SRP RNAs (262/545), and rare in tRNAs (2/168) and 5S rRNAs (25/643).
- **1,676 structures were not refuted.** Because no design search was run on ArchiveII, "not refuted" does not imply designable; in 148 structures some motifs exceeded the size limit, and 320 motifs reached the time limit.
- **Comparison with FastMotif:** FastMotif's Table 3 also sums to 507 structures, but the equal total is a coincidence of different sets. FastMotif included structures outside the 30-nt loop model (accounting for 13 structures beyond this study's ≤3-loop count), whereas this study's 4–5 loop stage refuted 13 different inside-model structures using 11 motifs absent from FastMotif's published libraries.

Three of the 13 multi-loop natural cases were certified in Lean 4: mitochondrial tRNA-Ser(GCU) of *Aedes albopictus* (67 nt; not even tied, $\mathrm{gap} \le -0.20$ kcal/mol), 5S rRNA of *Lactococcus lactis* (116 nt; 80 leaves, 12 rivals), and SRP RNA of *Clostridium kluyveri* (234 nt; 40 leaves, 5 rivals). These results point to discrepancies between pseudoknot-free Turner 2004 MFE scoring and annotated secondary structures—they do not reflect instability of the biological RNAs, which fold with tertiary interactions, proteins, and ions outside the model.

### 4. Impossibility certificates and formal verification in Lean 4

Each impossibility result is backed by a local **motif certificate**: a decision tree that branches on nucleotide choices within a connected subset of loops and assigns at each leaf a rival structure sharing the motif's border pairs. Under `-d2`, external context cancels in the energy difference between the motif and its rival, so any valid certificate rules out every target structure containing that motif, regardless of surrounding sequence or length.

- **Joint bounds:** Bounding loop terms jointly over shared open nucleotides—rather than maximizing each loop term independently—reduced total decision-tree size from 39,654 leaves to 3,636 leaves across 328 motifs proved by both variants.
- **Formal soundness and kernel-checked proofs:** A standalone Lean 4 development (17 modules, no external libraries, 25 audited headline theorems) formalizes the Turner 2004 energy function and proves a general soundness theorem (`Motif.exists_rival`, `Motif.never_mfe`, `Motif.never_unique`): any certificate accepted by the checker excludes all targets containing that motif, with or without the 30-nt loop cap. Using this theorem, the Lean kernel verifies the impossibility of five Eterna100 targets (#78-V1, #91-V1, #97-V1, #100-V1, #87-V2) and three ArchiveII natural RNAs, with no `sorry`, no `native_decide`, and only the three standard axioms (`propext`, `Classical.choice`, `Quot.sound`).
- **Independent checking:** Every computed certificate was also verified by a separate Python variable-elimination checker using ViennaRNA loop energies, tested against forged and truncated negative controls.

---

## Scope and limitations

The conclusions above are bounded by the following constraints, documented in detail in the paper and [`PAPER_DATA_PACKET.md`](PAPER_DATA_PACKET.md):

1. **Single energy model:** All results hold only for ViennaRNA 2 defaults (Turner 2004, `-d2`, 37 °C). Other parameter sets, dangling-end models, or temperatures are not covered.
2. **Evidence split:** Sixteen impossible targets of V1, #72-V2, and all 178 positive designs are *Computed* results (independently checked), not formally verified in Lean. Furthermore, equivalence between the Lean energy function and ViennaRNA's C implementation is tested (all 12,849 parameter entries, ViennaRNA reference sequences, and full-length certificate energy differences match) rather than formally proved.
3. **Narrow energy gaps and low probabilities:** The new sequences for #68, #90-V2, #99-V2, and #100-V2 have gaps of 0.10–0.20 kcal/mol—well within thermodynamic parameter uncertainty—and equilibrium target probabilities ranging from about $10^{-3}$ down to $10^{-8}$. They establish designability within the mathematical model and are not intended as experimental RNA constructs. Larger gaps were not searched for.
4. **Dependence on dataset samples and loop caps:** The three sequences for #99-V2 were initialized from the tied dataset sample (sharing 297–333 of 370 nucleotides with it); building the difficult arm from motif lists alone did not succeed. For #100-V2, sequence 1 remains unique without the 30-nt loop limit, whereas sequence 2 depends on that cap. (All impossibility certificates hold with and without the 30-nt cap.)
5. **Open printed-structure status of #100-V1:** Target #100-V1 is proved to have no unique MFE, and a tied MFE sequence exists, but `RNAfold` did not print the target across 12,418 tied sequences examined; whether a tied sequence exists for which `RNAfold` prints #100-V1 remains open.
6. **Limited search ablations:** Ablations comparing structured search against annealing cover two targets (#68 and #100-V2), five seeds, and one machine, and predate the overflow-safe partition-function scaling. On #100-V2, the 360 s budget (3/5 vs. 0/5 solved; one-sided Fisher's exact $p = 0.083$) was chosen after observing the 180 s run (1/5) and is indicative rather than conclusive.
7. **Undecided ArchiveII structures:** The 1,676 unrefuted natural structures in ArchiveII remain undecided rather than proved designable.

---

## Repository structure and verification

| Directory / File | Description |
|---|---|
| [`paper/`](paper/) | Manuscript ([`main.pdf`](paper/main.pdf), [`main.tex`](paper/main.tex)), figures, and generated tables |
| [`designs/`](designs/) | Unique-MFE sequence sets (`V1_unique_mfe.fasta`, `V2_unique_mfe.fasta`) and newly found sequences |
| [`results/`](results/) | Complete [`classification.tsv`](results/classification.tsv), motif certificates, logs, ArchiveII and ablation tables ([guide](results/README.md)) |
| [`formal/`](formal/) | Lean 4 energy model, soundness theorem, 8 verified certificates, and [`verify_all.sh`](formal/verify_all.sh) |
| [`methods/`](methods/) | `outside_in_beam` (design) and `joint_motif_refuter` (certificate search and independent checking; [guide](methods/README.md)) |
| [`tools/`](tools/) | Setup, replay, verification, search, and figure/table generation scripts |
| [`data/`](data/) | Benchmark targets, Turner 2004 parameters, and deduplicated ArchiveII structures |
| [`docs/RECORD.md`](docs/RECORD.md) | Chronological research record, including failed approaches and corrections |

To verify all sequences, certificates, and Lean proofs from `eterna-open/` (tested on macOS / Apple M4 Pro with Xcode CLI tools, `python3`, `curl`, and [`elan`](https://github.com/leanprover/elan)):

```bash
tools/setup.sh        # fetches pinned third-party files and builds ViennaRNA 2.6.4
tools/replay.sh lean  # verifies sequences, certificates, and Lean proofs (~30 min; omit `lean` for ~10 min)
```

---

## Citation and license

Citation metadata is provided in [`CITATION.cff`](CITATION.cff). Archived release (v1.0.0): [doi:10.5281/zenodo.24992959](https://doi.org/10.5281/zenodo.24992959); concept DOI (latest version): [doi:10.5281/zenodo.24992958](https://doi.org/10.5281/zenodo.24992958).

Code, proofs, and data are licensed under the MIT License; the manuscript and figures are licensed under CC BY 4.0. See [`LICENSE`](LICENSE) for third-party notices.

© 2026 **Pomirleanu Vlad-Andrei** · [Repository terms](../../../../LICENSE) · [↑ Bio Works · Study index](../../../../README.md#study-index)
