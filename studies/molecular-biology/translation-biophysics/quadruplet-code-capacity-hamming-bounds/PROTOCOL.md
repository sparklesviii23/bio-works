# Pre-Specified Analytical Protocol

**Author:** Pomirleanu Vlad-Andrei  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.  
**Scope Note:** Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## 1. Study Objective and Epistemic Partition

This protocol specifies the mathematical derivations, live public data ingestion pipelines, structural quality controls, and permutation benchmarks addressing FutureHouse Millennium Problem #05 (*The Quadruplet Cell*). Every output module is tagged strictly by epistemic status:

- `[CONDITIONAL MATH]`: Machine-checked theorems in pure Lean 4.36 ([formal/QuadrupletHammingCodeBounds.lean](formal/QuadrupletHammingCodeBounds.lean)) and exact symbolic identities in `SymPy` ([src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py)).
- `[OBSERVED DATA]`: Direct empirical calculations over unmodified public sequence, fitness, genetic-code, and structural coordinate files cached in `.cache_data/` with recorded SHA-256 checksums.

---

## 2. Formal and Symbolic Verification Gates

1. **Pure Lean 4.36 Compilation Gate:**
   - Toolchain pinned to `leanprover/lean4:v4.36.0` in [formal/lean-toolchain](formal/lean-toolchain).
   - Zero `Mathlib` dependencies, zero `sorry`, zero `admit`, zero `native_decide`, and zero custom `axiom` declarations.
   - Structural proofs required over explicit `Fin 4` nucleotide types (`Triplet`, `Quadruplet`) and exact `Rat` arithmetic for Theorems 1–8 (including heterogeneous slippery-motif synonymous recoding rescue and two-checkpoint `32–38` neck + EF-G pawl translocation gating).
2. **SymPy Symbolic & Exact Matrix Gate:**
   - Twelve closed-form symbolic and Kronecker-sum matrix identities checked analytically (`all_symbolic_residuals_zero == true`) and cross-checked across `500` random numerical draws per theorem (`6,000` draws total).

---

## 3. Public Dataset Inclusion Criteria and SHA-256 Provenance

All empirical datasets are retrieved directly from primary public repositories and verified via SHA-256 digests:

1. **Complete *E. coli* K-12 MG1655 Coding Genome & Essentiality (`Module 2`):**
   - Coding sequences: `NCBI GenBank U00096.3` (`efetch` `fasta_cds_na`). Exclusion criterion: annotated `[pseudo=true]` records or sequences not divisible by 3.
   - Essential gene annotations: Official National Institute of Genetics SHIGEN PEC catalog (`PECData.dat`, Class `1` essential genes mapped by Blattner `b`-number and primary gene symbol).
2. **16-Structure 70S Ribosome Coordinate Panel (`Module 3`):**
   - Ten experimental quadruplet / `+1`-frameshift-suppressor structures (`2UXB`, `2UXD`, `4L47`, `4LFZ`, `4L71`, `4LEL`, `1VVJ`, `6NDK`, `7K53`, `8UX8`) paired against six canonical triplet and non-frameshifting translocation benchmarks (`7K00`, `8B0X`, `5IBB`, `4V5D`, `7K51`, `7K52`) downloaded directly as `.cif.gz` from `files.rcsb.org`.
   - Mandatory automated hygiene screen scanning non-ion `HETATM` records for aminoglycoside decoding-center traps (`PAR`), translocation antibiotics (`VIO`, `SPC`, `FUS`, `KIR`), non-hydrolyzable GTP analogs (`GCP`, `GNP`, `GSP`), and peptidyl-transferase analogs (`PPU`).
3. **High-Throughput tRNA DMS, Quadruplet tRNA Libraries & Natural Genetic Codes (`Module 4`):**
   - `NCBI GEO GSE99418` (Domingo, Diss & Lehner *Nature* 2018): all `4,176` filtered tRNA genotypes (`25,056` biological replicate output readouts).
   - `PMC9094753` / `eLife 76941` (DeBenedictis, Söll & Esvelt *eLife* 2022): Figure 4 source data 1 (`41 × 64 = 2,624` anticodon-loop-side `32/37/38` enrichment measurements), Figure 6 source data 1 (`236` compiled readthrough efficiency assays), and Figure 6 source data 2 (`10 × 10` miniature all-quadruplet crosstalk matrix).
   - `NCBI gc.prt`: all `27` active NCBI natural genetic code tables.
4. **Synonymous Slippery-Motif Recoding & Two-Checkpoint Translocation Audit (`Module 5`):**
   - Exact Viterbi dynamic-programming minimum-edit synonymous recoding over all `4,300` `U00096.3` ORFs (`290` PEC essential ORFs) eliminating `CCC-[C/U/A]`, `GGG-[G/A]`, `AAA-[A/G]`, and `UUU-[U/C]` windows under strict `100%` amino-acid sequence identity, coupled to three-way factorial `32×37×38` epistasis decomposition on `PMC9094753` and `16S C1397–A1503` / EF-G Domain IV coordinate measurements across all `16` cached RCSB PDB structures.

---

## 4. Statistical Benchmarks and Rival-Hypothesis Testing

- **Non-parametric structural and efficiency comparisons:** Two-sided Mann–Whitney $U$ tests report exact $p$-values and sample sizes (`n`) without normality assumptions.
- **Degeneracy-matched random permutation benchmark ($N = 10,000$, seed `20261231`):** Evaluates the Standard Genetic Code against `10,000` uniform permutations of the 64 codon labels preserving exact class sizes (`2×1, 9×2, 1×3, 5×4, 3×6` sense + `1×3` stop).
- **Block-preserving rival-hypothesis negative test ($N = 10,000$):** Shuffles the 20 amino-acid Woese Polar Requirement values across the fixed 20 sense codon blocks of the Standard Genetic Code (holding sense-synonymous directed edges identically at `134 / 576`), testing whether low Polar-Requirement mutational load arises solely from third-base block clustering or also from inter-block amino-acid placement across first- and second-base neighbors.
