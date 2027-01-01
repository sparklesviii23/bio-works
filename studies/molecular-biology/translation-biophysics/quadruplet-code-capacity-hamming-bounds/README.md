# Mixed-Radix (Triplet + Quadruplet) Genetic Code Capacity, Essential-Proteome Frameshift Survival, and Exact Hamming-Graph $H(3,4)$ Error-Minimization Bounds

**Author:** Pomirleanu Vlad-Andrei  
**Target Problem:** FutureHouse / Edison Scientific Millennium Problem #05 (*The Quadruplet Cell*)  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.  
**Scope Note:** Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## Overview and Repository Architecture

Expanding cellular translation from a 64-codon triplet genetic code ($4^3 = 64$) to a mixed triplet–quadruplet or pure 256-codon quadruplet code ($4^4 = 256$) couples prefix-free coding theory, competitive ribosome kinetics, essential-proteome reading-frame survival, anticodon-loop structural accommodation, and Hamming-graph mutational robustness.

This repository unifies:
1. **Pure Lean 4.36 Formalization (`[CONDITIONAL MATH]`):** Eight coding-theoretic, kinetic, frameshift-drift, synonymous slippery-recoding, two-checkpoint EF-G pawl translocation, and deterministic $H(3,4)$ edge-isoperimetric theorems verified in [formal/QuadrupletHammingCodeBounds.lean](formal/QuadrupletHammingCodeBounds.lean) ([formal/lean-toolchain](formal/lean-toolchain) = `leanprover/lean4:v4.36.0`) with zero external library imports, zero `sorry`, zero `admit`, zero `native_decide`, and zero custom axioms.
2. **Exact Symbolic & Spectral Verification (`[CONDITIONAL MATH]`):** Twelve closed-form symbolic and exact-matrix theorems in [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) verified across **6,000 randomized numerical draws** (`all_symbolic_residuals_zero = true` in [results/module1_symbolic_theorems.json](results/module1_symbolic_theorems.json)).
3. **Complete *E. coli* K-12 MG1655 Genome & Essential-Proteome Prefix Collision Atlas (`[OBSERVED DATA]`):** Exact in-frame 3-base prefix and 256 quadruplet 4-base window census across all **4,300** valid protein-coding open reading frames (**1,334,336** codon tokens from `NCBI U00096.3`) cross-referenced with the official SHIGEN PEC essentiality catalog (**290** essential protein-coding genes, **104,294** codons) via [src/module2_ecoli_proteome_collisions.py](src/module2_ecoli_proteome_collisions.py) ([results/module2_ecoli_proteome_collisions.json](results/module2_ecoli_proteome_collisions.json)).
4. **16-Structure RCSB PDB 70S Ribosome Quadruplet-Decoding Audit (`[OBSERVED DATA]`):** Direct 3D mmCIF coordinate audit of **10** quadruplet / `+1`-frameshift-suppressor complexes (`2UXB`, `2UXD`, `4L47`, `4LFZ`, `4L71`, `4LEL`, `1VVJ`, `6NDK`, `7K53`, `8UX8`) and **6** canonical triplet and non-frameshifting controls (`7K00`, `8B0X`, `5IBB`, `4V5D`, `7K51`, `7K52`) via [src/module3_pdb_audit.py](src/module3_pdb_audit.py) ([results/module3_pdb_audit.json](results/module3_pdb_audit.json)).
5. **High-Throughput tRNA DMS, Quadruplet tRNA Libraries & All 27 NCBI Natural Genetic Codes (`[OBSERVED DATA]`):** Analysis of **29,467** empirical sequence-fitness and codon observations (`GSE99418` 4,176 tRNA DMS genotypes; `PMC9094753` 2,624 loop-side variants, 236 qtRNA efficiencies, and $10\times 10$ miniature all-quadruplet crosstalk matrix; all 27 active `gc.prt` natural genetic code tables + 10,000-code random and block-preserving benchmarks) via [src/module4_trna_dms_and_natural_codes.py](src/module4_trna_dms_and_natural_codes.py) ([results/module4_trna_dms_and_natural_codes.json](results/module4_trna_dms_and_natural_codes.json)).
6. **Synonymous Slippery-Motif Proteome Recoding & Two-Checkpoint `32–38` / EF-G Pawl Audit (`[OBSERVED DATA]`):** Exact Viterbi minimum-edit synonymous recoding eliminating `3,437 -> 0` essential (`48,668 -> 0` genome-wide) slippery homopolymer runs across *E. coli* K-12 `MG1655` with `100%` amino-acid preservation, paired with `32–38` Watson–Crick over-closure epistasis (`2,624` loop variants) and `16S C1397–A1503` / EF-G Domain IV pawl coordinates via [src/module5_translocation_pawl_and_slippery_recoding.py](src/module5_translocation_pawl_and_slippery_recoding.py) ([results/module5_translocation_pawl_and_slippery_recoding.json](results/module5_translocation_pawl_and_slippery_recoding.json)).
7. **Compiled Manuscript, Figures & Offline Explorer:** Six multi-panel figures (`F1`–`F6` in `.pdf`, `.svg`, `.png` under `figures/`), compiled manuscript [paper/quadruplet_code_capacity_hamming_bounds.pdf](paper/quadruplet_code_capacity_hamming_bounds.pdf) ([paper/quadruplet_code_capacity_hamming_bounds.tex](paper/quadruplet_code_capacity_hamming_bounds.tex)), offline explorer [interactive/explorer.html](interactive/explorer.html), automated tests [tests/test_study.py](tests/test_study.py), and independent audit gate [audit/independent_verify.py](audit/independent_verify.py).

---

## Key Quantitative Findings by Epistemic Tier

### 1. Pure Lean 4.36 & Symbolic Theorems (`[CONDITIONAL MATH]`)

| Theorem | Formal / Symbolic Statement | Verified Bound / Identity |
|---|---|---|
| **Lean Theorem 1** | `kraft_mcmillan_mixed_codon_bound` & `kraft_mcmillan_tight_witness` | $4 N_3 + N_4 \le 256$ across explicit `Fin 4` fibers; exact equality at $N_4 = 4b$ |
| **Lean Theorem 2** | `codon_blanking_capacity_bound` (`WT`, `C321.ΔA`, `Syn61`) | $N_3 = 64 - b \implies N_4 \le 4b$ (`0` at $b=0$; `4` at $b=1$; `12` at $b=3$) |
| **Lean Theorem 3** | `unblanked_yield_survival_wall` & `survival_strict_decreasing_in_M` | $p_4 \ge p_{\mathrm{req}} \implies S_M \le (1 - p_{\mathrm{req}})^M$, strictly decaying in $M$ |
| **Lean Theorem 4** | `orthogonal_ribosome_ideal_decoupling` & `orthogonal_ribosome_leak_dominance` | $k_{4,\mathrm{host}} = 0 \implies S_M = 1$; leaky channel obeys $1 - M\epsilon p_4 \le (1 - \epsilon p_4)^M$ |
| **Lean Theorem 5** | `frameshift_retention_reciprocal_bound` & `max_viable_orf_length_bound` | $(1 - q)^L \le 1 / (1 + Lq) \implies L_{\max} \le (1 - Y_{\min}) / (Y_{\min} q)$ |
| **Lean Theorem 6** | `internalEdges3_isoperimetric_bound` & `universal_sgc_sense_synonymous_ceiling` | $F_3(1..6) = (0,2,6,12,14,18)$; universal ceiling $\le 138/576$ sense ($\le 144/576$ all-21); SGC $= 134/576$ (**97.10%**) |
| **Lean Theorem 7** | `heterogeneous_slippery_motif_recoding_rescue` | $(1-q_{\mathrm{hi}})^{L_{\mathrm{slip}}}(1-q_{\mathrm{lo}})^{L_{\mathrm{safe}}} < (1-q_{\mathrm{lo}})^{L_{\mathrm{slip}}+L_{\mathrm{safe}}} \ge 1 - L q_{\mathrm{lo}}$ for $L_{\mathrm{slip}} \ge 1$ |
| **Lean Theorem 8** | `efg_pawl_twostage_translocation_slippage_bound` & `efg_pawl_sub_5e4_certification` | $q_{\mathrm{recycle}} = \frac{\delta_{\mathrm{loop}}\delta_{\mathrm{pawl}}}{1-\delta_{\mathrm{loop}}(1-\delta_{\mathrm{pawl}})} \le \frac{1}{2451} \approx 4.08\times 10^{-4} < 5\times 10^{-4}$ at $\delta_{\mathrm{loop}}, \delta_{\mathrm{pawl}} \le 2\times 10^{-2}$ |
| **SymPy Theorems 6–12** | $H(3,4)$ / $H(4,4)$ Laplacian spectra, Hoffman floor, $4$-box degree & pawl laws | $L_{H(3,4)}$ spectrum $\{0^1, 4^9, 8^{27}, 12^{27}\}$; Rayleigh floor $4.0$ vs random $64/7 \approx 9.1429$; $4$-box quadruplets retain $9$ external edges/codon |

![Kraft capacity, yield-survival wall, and frameshift drift bounds](figures/F1_kraft_capacity_and_yield_survival_bounds.png)

---

### 2. *E. coli* K-12 MG1655 Essential-Proteome Prefix Collision Atlas (`[OBSERVED DATA]`)

- **Whole-proteome scale:** `4,300` valid protein-coding ORFs (`1,334,336` in-frame codon tokens; `18` pseudogenes excluded) and `290` SHIGEN PEC essential protein-coding ORFs (`104,294` codons; median essential ORF length `315` codons, maximum `1,487` codons).
- **`Syn61` recoding release:** Eliminating `UCG` (`11,969` genome / `695` essential), `UCA` (`9,291` genome / `418` essential), and `UAG` (`305` genome / `7` essential) clears **`21,565` genome-wide codons** and **`1,120` essential-gene collisions across `228 / 290` (`78.62%`) essential ORFs** down to **`0`**, unlocking `12` collision-free quadruplet channels (`UCGN`, `UCAN`, `UAGN`).
- **Empirical confirmation of the unblanked dual wall (`PMC9094753`):** Across `236` measured unblanked qtRNA constructs in wild-type *E. coli*, **`94.7%` sit below `5%` single-site efficiency** (median **`0.333%`**, maximum **`14.82%`** on `S-CGGC`, corresponding to a `K = 4` target yield ceiling of `0.048%`).

![E. coli essential-proteome collision atlas and observed qtRNA readthrough](figures/F2_ecoli_essential_proteome_collision_atlas.png)

---

### 3. Universal $H(3,4)$ Edge-Isoperimetric & Spectral Optimality Across All 27 Natural Genetic Codes (`[OBSERVED DATA]`)

- **Deterministic global ceiling vs Standard Genetic Code:** No degeneracy-matched genetic code among all $21^{64} \approx 4.2 \times 10^{84}$ label assignments can exceed **`138 / 576`** (`23.96%`) sense-synonymous directed edges (`144 / 576 = 25.00%` including Stop–Stop). The Standard Genetic Code achieves **`134 / 576` (`97.10%` of the global mathematical ceiling; `Z = +17.06` vs 10,000 random permutations `mean = 24.95 ± 6.39`, `max = 52`, `p = 1.0e-4`)**, with the entire `4`-edge gap attributable to split Serine (`UCN` + `AGY`: `14 / 18` internal directed edges).
- **Conservation across all 27 active NCBI natural genetic codes (`gc.prt`):** All **27 / 27 (`100%`)** natural genetic codes achieve **`90.00%` to `97.30%`** (median `94.67%`) of their exact degeneracy-specific graph-isoperimetric ceilings and cluster tightly in Polar-Requirement Rayleigh quotient (**`5.252`–`5.658`** vs $\lambda_2 = 4.0$ floor and random expectation **`9.143`**; SGC **`5.304`**, closing **`74.6%`** of the mathematically closable spectral gap, `Z = -7.87`).
- **Block-preserving rival-hypothesis test (`10,000` 20-AA permutations holding all codon blocks & `134/576` synonymous edges fixed):** Block-shuffled codes average Rayleigh **`7.275 ± 0.663`** and sense mutational load **`9.414`**, whereas the Standard Genetic Code achieves **`5.304`** (`p = 0.0022`) and sense mutational load **`5.194`** (**`44.8%` lower physicochemical load**, `p = 0.0002`), ruling against passive third-base degeneracy as the sole explanation.

![H(3,4) edge-isoperimetric ceiling and 27 natural genetic codes](figures/F3_hamming_H3_4_isoperimetric_and_spectral_optimality.png)

---

### 4. 16-PDB 70S Ribosome Structural Audit & High-Throughput tRNA Epistasis (`[OBSERVED DATA]`)

- **Anticodon-loop phosphate expansion (`16` RCSB structures):** Complete quadruplet / `+1`-frameshift anticodon loops exhibit wider `P32–P38` neck width (**`18.20 ± 0.62 Å`**, `n = 8` vs **`17.54 ± 0.35 Å`**, `n = 6` triplet controls; Mann–Whitney **`p = 0.0426`**) and expanded maximum intra-loop `P–P` span (**`20.26 ± 1.49 Å`**, reaching **`21.31 Å`** in 8-nt `37A`-inserted `SufA6` vs **`18.35 ± 0.41 Å`** in triplet controls; **`p = 0.0328`**).
- **Automated antibiotic/chemical trap audit:** Chemical stabilization traps appear in `12 / 16` structures (`8` with paromomycin `PAR`, including `7K00`; `2` with `GDPCP` `GCP`). Comparing matched `SufA6 + CCC-U` crystals **`4L47` (`+PAR`) vs `4LFZ` (`-PAR`)** confirms loop backbone invariance (`18.646` vs `18.645 Å`, `max P–P = 21.309 Å`) while decoding-center-to-anticodon minimum contact relaxes from **`2.986 Å` to `3.560 Å` (`+0.574 Å`)** without paromomycin.
- **tRNA mutational cliff, loop-side remodeling & 10-channel orthogonality:** In `GSE99418` (`4,176` tRNA genotypes), fitness drops sharply with Hamming distance ($\rho = -0.462$, $p = 3.2\times 10^{-219}$) with **`45.98%` pairwise sign epistasis**. Coordinated `32/37/38` anticodon-loop-side remodeling (`2,624` variants in `PMC9094753`) improves `73.2%` of qtRNA scaffolds over wild-type `C32-A37-A38`, and the $10\times 10$ miniature all-quadruplet matrix achieves **`95.98%` mean cognate decoding specificity**.

![16-PDB 70S ribosome quadruplet decoding structural audit](figures/F4_pdb16_70S_ribosome_quadruplet_structural_audit.png)

![tRNA DMS sign epistasis, loop remodeling, and 10-channel crosstalk](figures/F5_trna_epistasis_loop_remodeling_and_quadruplet_crosstalk.png)

---

### 5. Long-Gene `+1` Slippery-Motif Synonymous Recoding & Two-Checkpoint EF-G Pawl Resolution (`[OBSERVED DATA]`)

- **Exact 100%-amino-acid-preserving synonymous slippery-motif elimination (`Module 5`):** Across *E. coli* K-12 `MG1655`, **`290 / 290` (`100.0%`)** essential ORFs harbor in-frame `+1`-slippery windows (`CCC-[C/U/A]`, `GGG-[G/A]`, `AAA-[A/G]`, `UUU-[U/C]`), totaling **`3,437` essential windows** (`48,668` across all `4,300` ORFs; led by `rpoC` `46`, `topA` `41`, `dnaE` `40`, `ftsK` `38`, `mukB` `36`). Exact Viterbi dynamic programming eliminates **100% (`3,437 -> 0` essential; `48,668 -> 0` genome-wide)** of slippery windows via **`3,437` single-nucleotide synonymous edits (`3.295%` of essential codons)** with `100%` verified protein identity.
- **Synergistic `2×2` essential-proteome survival rescue (`290 / 290 = 100.0%` essential ORFs `>= 50%` yield):** Combining Theorem 7 synonymous motif elimination with Theorem 8 two-checkpoint gating ($\delta_{\mathrm{loop}} = \delta_{\mathrm{pawl}} = 2\times 10^{-2} \implies q_{\mathrm{recycle}} = 1/2451 \approx 4.08\times 10^{-4} < 5\times 10^{-4}$) raises `>= 50%` full-length essential-ORF coverage from **`49.31%` (`143 / 290`, baseline)** to **`100.0%` (`290 / 290` essential genes)**, lifting median essential-ORF yield to **`87.94%`** and worst-case `1,487`-codon `mukB` retention from **`3.81%` to `54.51%`**.
- **Empirical `32–38` Watson–Crick over-closure & `16S C1397–A1503` translocation pawl geometry:** Across `37` active `64`-variant loop libraries (`PMC9094753`), **`62.77%` of loop fitness variance is epistatic** (`45.65%` `32×38` sign epistasis at fixed `A37`), and non-Watson–Crick `32–38` mismatches (`CU`, `AC`, `CC`, `AA`, `CA`; mean `-1.015`) strongly outperform canonical Watson–Crick `32–38` base pairs (`CG`, `GC`, `AU`, `UA`; mean `-1.388`, Mann–Whitney $p = 7.20\times 10^{-5}$) while preserving `N32–N38` `C1'–C1'` width (`11.28 ± 0.95 Å` vs `10.94 ± 0.34 Å`, `p = 0.746`). Across all `16 / 16` 70S structures, `16S C1397–A1503` pawl separation shifts from `27.58 Å` (`7K00` unrotated) to `28.25 Å` (`7K51`, EF-G Domain IV within `14.18 Å`) and `29.63 Å` (`7K52` post-translocated), bracketing `+1`-frameshifting `7K53` (`29.49 Å`).

![Synonymous slippery-motif recoding, two-checkpoint EF-G pawl gating, and 32-38 neck epistasis](figures/F6_slippery_recoding_and_efg_pawl_gating.png)

---

## End-to-End Reproduction

Run the complete pipeline (Lean 4.36 formal check, SymPy verification, live/cached NCBI + PEC + GEO + eLife + RCSB data modules, 5 multi-format figures, offline HTML explorer, Tectonic PDF build, pytest suite, and epistemic audit gate):

```bash
bash run.sh
```
