# Pre-Analysis Protocol: Programmable Site-Specific Protease Specificity, Catalysis & Zero-Shot Design Bounds

**Date:** 2026-12-31  
**Author:** Pomirleanu Vlad-Andrei  
**Target Problem:** FutureHouse / Edison Scientific Millennium Problem #08 (*Programmable proteases*, `https://millenniumproblems.bio`)  

> **Verification Statement & Scope:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

---

## 1. Objective & Pre-Registered Questions

1. **12-Problem Tractability Audit (`module0`):** Score all 12 problems listed on `millenniumproblems.bio` across four objective dimensions (`closed_form_math`, `atomic_3d_structures`, `high_throughput_sequence_function_gt_10k`, `zero_shot_engineered_benchmark`; 0–3 each).
2. **Closed-Form Biophysical & Information-Theoretic Bounds (`module1`):** Symbolically verify six theorems (`SymPy` residual `= 0`) governing proteome-wide survival specificity, oxyanion/Bürgi–Dunitz binding–catalysis decoupling, N-terminal product-inhibition Sabatier volcano limits, folded-target $\beta$-strand extension gating, pairwise pocket epistasis regret, and the binomial `>= 17/20` (`>80%`) zero-shot challenge gate under `500`-draw `±35%` Monte Carlo uncertainty.
3. **Atomic 3D Geometry & Zero-Fit Prospective Design Audit (`module3`):** Audit `14` high-resolution RCSB PDB protease–substrate/product/inhibitor crystal complexes against UniProt canonical wild-type sequences (`C->A`/`H->A` active-site traps explicitly separated from catalytically active enzymes). Test zero-parameter 3D catalytic-coupling distance ($d_{\min,\text{cat}}$) against `PGCN` confidence on `19` prospectively tested zero-shot TEV designs (`Table-S8`).
4. **Strict Out-of-Genotype Epistasis Holdouts (`module4`):**
   - **Holdout 4A (`HCV NS3/4A`):** Calibrate exclusively on `HCV_WT`, `HCV_A171T`, and `HCV_D183A`; evaluate **zero-refit** on the unseen triple mutant `HCV_R170K_A171T_D183A`. Compare `M0_WT_PWM`, `M1_Additive_MutPWM`, `M2_SubPotts_3DContact`, and a `200`-permutation `Null_Permuted3D` rival model.
   - **Holdout 4B (`TEV`):** Run strict Leave-One-Genotype-Out (LOGO) across all `10` TEV genotypes, isolating the extreme `9 non-L2F -> 20-mutation PACE L2F` domain shift.
5. **Empirical Human Proteome Scan & 20-Target Blueprint (`module5`):** Scan the full canonical reviewed human proteome (`UniProt UP000005640`, `~20,430` proteins) for motif and Boltzmann off-target hazard against an i.i.d. composition-matched rival null, apply $\beta$-strand/loop accessibility filtering across essential intracellular proteins, and simulate `1,000` trials of the `20`-target blinded endogenous-protein challenge comparing three zero-shot architectural strategies (`A`, `B`, `C`) under `±35%` parameter jitter.

---

## 2. Anti-Circularity, Deduplication & Audit Gates

- Identical `(Sequence, Protease)` duplicates in `Table-S1A` and `Table-S1B` are audited explicitly: conflicting-label pairs are flagged and excluded; concordant duplicates are collapsed to unique rows before holdout splitting so no sequence leaks across splits or inflates effective sample size.
- Zero triple-mutant `HCV_R170K_A171T_D183A` labels enter `M0`, `M1`, or `M2` fitting in Holdout 4A.
- Zero `Table-S8` yeast-assay labels enter $d_{\min,\text{cat}}$ computation in Module 3.
- Every numerical claim in `README.md`, `DESIGN_DECISIONS.md`, `interactive/explorer.html`, and the LaTeX manuscript is generated programmatically from saved finite `results/*.json` tables and verified by `audit/independent_verify.py` (exit code `1` on any banned overclaiming word, forbidden label, first/second-person pronoun, non-finite JSON token, missing figure/PDF, external URL in offline HTML, broken Markdown link, or folder size `>= 30 MB`).
