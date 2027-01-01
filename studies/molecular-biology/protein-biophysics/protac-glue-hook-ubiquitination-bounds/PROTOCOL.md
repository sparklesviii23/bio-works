# Analysis Protocol & Reproducibility Specification

**Author:** Pomirleanu Vlad-Andrei

Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## 1. Formal Verification Protocol (Lean 4.36.0 Core & SymPy)

1. **Pure Core Requirement:** Formal derivations in [formal/ProtacHookUbiquitinationBounds.lean](formal/ProtacHookUbiquitinationBounds.lean) compile under `leanprover/lean4:v4.36.0` without external libraries (`zero` Mathlib imports), `zero` unfinished placeholders, `zero` native kernel bypasses, and `zero` user-declared axioms. Every exported theorem prints its axiom footprint via `#print axioms`, restricted strictly to standard Lean core axioms (`propext`, `Classical.choice`, `Quot.sound`).
2. **Rational Density & Inductive Powers:** Exact equilibrium identities, square-completion bounds, conservation inequalities, covalent mass balances, processive `N`-step commitment ratios (`ratPow`), and general-`N` Sabatier optima (via inductive strict Bernoulli inequality over `Rat`) are formalized over exact rational arithmetic (`Rat`) and natural chain lengths (`Nat`).
3. **Independent Symbolic Cross-Check:** [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) re-derives `12` closed-form symbolic identities, implicit derivatives, steady-state resynthesis equations, absorbing-Markov renewal cycle times, two-compartment efflux peak shifts, chameleonic permeability derivatives, and asymptotic limits in SymPy, accompanied by `500` randomized parameter draws per theorem (`6,000` evaluations total).

---

## 2. Public Data Acquisition, Caching & Provenance (`[OBSERVED DATA]`)

All empirical tables and macromolecular coordinate files are retrieved programmatically from public repositories and cached under `.cache_data/` with recorded byte sizes and SHA-256 checksums in [results/module2_tpd_datasets_and_validation.json](results/module2_tpd_datasets_and_validation.json) and [results/module3_pdb_audit.json](results/module3_pdb_audit.json):

1. **`PROTAC-DB` Full Quantitative Bioactivity & Biophysical Atlas (`15,502` rows, `89` columns):**
   - Source: `cadd.zju.edu.cn/protacdb` (`protac.csv`, `10,990,165` bytes, SHA-256 `55def71491f650c071ac05c1826a38bc05f63f1d68bb6eab7b272fe022c5149e`).
   - Numeric parsing rules: Slash-separated replicate assay values (e.g., `ITC/FP` pairs) are aggregated by geometric mean for positive affinity/potency constants (`DC50`, `Kd`, `IC50`, `t1/2`, `Papp`) and arithmetic mean for bounded percentages (`Dmax`). Inequality-censored values (`<` or `>`) are excluded from primary parametric and rank correlation estimates to avoid threshold distortion.
2. **`PROTAC-DB 4.0` Cleaved Substructure Benchmark (`3,592` rows):**
   - Source: Warhead/linker/E3-anchor cleaved table (`04_decomposed_ok.csv`, `3,704,616` bytes, SHA-256 `cf5b09bf08d16219e2fbfcda8ec29fb8091f01ac7f1fb6b4903057b2cda36a5c`).
   - Evaluation: `5`-fold `GroupKFold` strictly grouped by canonical target UniProt accession (`194` disjoint protein scaffolds across `2,441` complete numerical records) benchmarked against `1,000` target-permuted null draws.
3. **Whole-Proteome `CRBN` Binding-Site Competition MS (`PRIDE PXD084368`, `9,568` protein groups):**
   - Source: DIA-NN whole-proteome matrix (`report.pg_matrix_PhBus_ASH2L.tsv`, SHA-256 `3d8ce266c351653af64ed678bd863c722a1c7419110601708aab79119f68afd1`) and `SDRF` sample metadata (`15` MS runs: `n = 5` untreated, `n = 5` `dTAG-13`, `n = 5` `dTAG-13 + lenalidomide`).
   - Filtering: Protein groups quantified in `>= 3` biological replicates per arm (`8,401` groups) are tested via two-sided Welch `t`-test with Benjamini–Hochberg FDR correction.
4. **Dana-Farber Fischer Lab `CRBN` Molecular-Glue DIA-NN Proteomics (`PRIDE PXD072306`, `35,637` rows):**
   - Source: Processed DIA-NN precursor tables `ip-esf_492` (`14,080` rows, SHA-256 `12e20d6c56c30e185e7c9fcfb0eddcb0668503853a0d6686d6fdaa4e98fa668d`) and `ip-esf_251` (`21,557` rows, SHA-256 `b0107a0558b744635986651b2135dc9a719ac6b670a6740d8cf0c0cff40086f9`).
5. **16 RCSB PDB Ternary & Molecular-Glue Structures + 13 Canonical UniProt FASTAs:**
   - Accessions: `5T35`, `6BOY`, `6BN7`, `6SIS`, `7ZNT`, `7KHH`, `6HAX`, `6HAY`, `6HR2`, `6ZHC`, `6W7O`, `5FQD`, `6H0F`, `6UML`, `5HXB`, `8G46`.
   - Structural metrics: Polymer chains are mapped directly to canonical UniProt accessions via RCSB polymer-entity metadata; the biological Target–E3 pair in Model 1 (primary altloc) is selected by minimum heavy-atom inter-chain distance. Heavy-atom neo-interface contacts (`<= 4.5 A`), tight contacts (`<= 3.6 A`), `Calpha` proximity (`<= 8.0 A`), solvent-exposed target `LYS NZ` count (`<= 22` heavy neighbors within `7.0 A` located `20-65 A` from the E3 centroid), and canonical UniProt coverage fraction are computed via `cKDTree`.

---

## 3. Quality & Epistemic Audit Gate

[audit/independent_verify.py](audit/independent_verify.py) enforces:
- Exit-zero compilation of [formal/ProtacHookUbiquitinationBounds.lean](formal/ProtacHookUbiquitinationBounds.lean) with zero warnings, zero `sorryAx`, and zero forbidden proof tokens.
- Presence of required epistemic and scope disclaimers, sole author attribution, finite numerical JSON outputs (`>= 5` module files), valid relative markdown links, `100%` offline HTML5 explorer, all `18` figure files (`F1`–`F6` in `.pdf`, `.svg`, `.png`), compiled PDF (`> 50 KB`), and committed repository footprint `< 30 MB`.
