# Pre-Specified Mathematical, Structural & Biophysical DMS Audit Protocol

**Author:** Pomirleanu Vlad-Andrei

**Machine-verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope note:** theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## 1. Epistemic Partitioning

Every result in this repository carries one of two explicit epistemic tags:
- **`[CONDITIONAL MATH]`**: Deductive algebraic identities, order inequalities, and Jacobian rank properties verified over exact rational numbers (`Rat`) in pure Lean 4.36.0 ([AllosteryEpistasisIdentifiability.lean](formal/AllosteryEpistasisIdentifiability.lean)) and exact symbolic manipulation in SymPy ([module1_symbolic_theorems.json](results/module1_symbolic_theorems.json) via [module1_symbolic_theorems.py](src/module1_symbolic_theorems.py)).
- **`[OBSERVED DATA]`**: Reanalysis of public experimental deep mutational scanning (DMS), double-deep protein-fragment complementation (`ddPCA`), cell-free proteolysis, and crystallographic coordinate archives fetched from official public endpoints and verified via SHA-256 checksums in `.cache_data/`. Zero synthetic or fabricated variant datasets are permitted.

## 2. Public Data Inclusion & Provenance Criteria

1. **Paired Abundance + Binding Double-Mutant Landscapes (`NCBI GEO GSE184042` + `Faure et al. Nature 2022 Table S7`):**
   - Complete processed variant fitness and error (`sigma`) tables for `GRB2-SH3` (`63,367` Abundance, `33,442` Binding) and `PSD95-PDZ3` (`6,977` Abundance, `8,252` Binding), paired with `3,691` single-mutant biophysical free-energy estimates across `PSD95-PDZ3`, `GRB2-SH3`, and `GB1`.
2. **Multi-Effector Conformational Allostery Atlas (`Weng et al. Nature 2024 Table S5`):**
   - `29,928` single-mutant $\Delta\Delta G$ profiles across `folding` plus seven distinct `KRAS` binding assays (`RAF1`, `PIK3CG`, `RALGDS`, `SOS1`, `DARPin K27`, `DARPin K55`, `full length RAF1`).
3. **Combinatorial Multi-Background Thermometer Landscape (`Wu et al. eLife 2016`):**
   - `149,361` experimental IgG-Fc binding measurements across four interacting `GB1` positions (`V39`, `D40`, `G41`, `V54`), strictly partitioned into calibration ($N_{\mathrm{ham}} \le 2$, `n = 2,168`, `1.45%`) and zero-refit out-of-background holdout ($N_{\mathrm{ham}} \ge 3$, `n = 147,193`).
4. **Cell-Free Proteolytic Folding Additivity Archive (`Tsuboyama et al. Nature 2023 Fig 4`):**
   - `269,516` purified cDNA-display proteolysis double-mutant $\Delta G_{\mathrm{fold}}$ measurements across `725` residue-pair grids (`Zenodo 7992926`).
5. **Sixteen-Structure Paired $R \leftrightarrow T$ RCSB PDB & UniProt Coordinate Audit:**
   - Eight paired active/bound ($R$) versus inactive/apo ($T$) experimental mmCIF structures (`6GOD`/`4OBE`, `1BE9`/`1BFE`, `2VWF`/`1GRI`, `1FCC`/`1PGA`, `1HHO`/`1A3N`, `1EFA`/`1LBG`, `1AKE`/`4AKE`, `1PTY`/`1T49`) aligned to canonical UniProt FASTAs (`P01116`, `P31016`, `P62993`, `P06654`, `P68871`, `P03023`, `P69441`, `P18031`).

## 3. Holdout & Adversarial Null Controls

- **Strict Mutational-Order Holdout:** Single-mutant-only Boltzmann link calibration ($N_{\mathrm{ham}} \le 1$) for `38,717` double-mutant cycles in `GRB2-SH3` and `PSD95-PDZ3`; $N_{\mathrm{ham}} \le 2$ calibration for `147,193` triple and quadruple holdout variants in `GB1`.
- **`200x` Permuted-3D-Distance & Maslov-Sneppen Degree-Preserving Rewiring Nulls (`seed = 20260401`):** Residue 3D $\mathrm{C}\alpha$ coordinates are randomly permuted `200` times to test whether deconvolved `<8` Å contact enrichment (`GRB2-SH3`, `PSD95-PDZ3`) and 3D interface-proximity decay (`KRAS`) exceed spatial chance, and weighted heavy-atom contact graphs ($4.5$ Å cutoff) in [module5_contact_network_strain_allostery.py](src/module5_contact_network_strain_allostery.py) are randomized `200` times via both node permutations and Maslov-Sneppen degree-sequence-preserving edge swaps to separate multi-hop series-parallel bottleneck topology (Lean Theorem 11) from local packing degree (Lean Theorem 10).
