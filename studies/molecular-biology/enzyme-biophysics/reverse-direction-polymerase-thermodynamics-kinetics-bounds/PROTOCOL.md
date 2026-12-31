# Analysis Protocol

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Theoretical modeling and public-data reanalysis; not medical advice or wet-lab protocol execution.  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Module Sequence and Separation of Evidence Tiers
1. **Symbolic derivations (`[CONDITIONAL MATH]`):** Ten closed-form kinetic, thermodynamic, steric, structural, and sample-complexity theorems verified in `SymPy` with zero symbolic residual and `500` randomized numerical draws per theorem (`5,000` total) in `src/module1_symbolic_theorems.py`.
2. **Kinetic table extraction (`[OBSERVED DATA]`):** Live retrieval and parsing of four EuropePMC JATS XML articles (`PMC11404450`, `PMC3985462`, `PMC3061083`, `PMC3701042`) combined with four-class `5'→3'` reference benchmarks in `src/module2_thg1_tlp_vs_5to3_kinetics.py`. No refitting of target benchmarks is performed.
3. **Structural coordinate audit (`[OBSERVED DATA]`):** Direct parsing of 16 RCSB PDB mmCIF/PDB files (8 `3'→5'` Thg1/TLP; 8 `5'→3'` across DNAP, RNAP, RT, RdRP) measuring inter-metal distance `d(MeA–MeB)`, coordinating acid residues, engineered mutation annotations, non-catalytic `Ca²⁺` traps, and NTP `C2'`-to-side-chain steric distance in `src/module3_pdb16_twometal_audit.py`.
4. **DMS radial-shell test (`[OBSERVED DATA]`):** Unfitted zero-parameter stratification of `PB1DMS` (`15,918` rows; `11,557` mapped 3D missense variants) against `7NHX` chain `B` (`98.35%` WT identity), with `PB2-DMS` (`15,180` rows) retained as an independent control dataset. Site-level Spearman correlation is residualized on burial and evaluated against a `200×` coordinate-permutation null.
5. **Blueprint simulation (`[EXPLORATORY SIMULATION]`):** `2,000`-draw Monte Carlo evaluation of Architectures A, B, and C across all four FutureHouse targets, reporting medians and 5th–95th percentile intervals rather than unvalidated point predictions.

## 2. Anti-Circularity and Artifact Controls
- Symbolic theorems are frozen prior to inspecting DMS or PDB test statistics.
- Zero fitting of PDB inter-metal distances or DMS radial thresholds occurs on the target datasets; radial bins (`<8`, `8–15`, `15–25`, `>25 Å`) are fixed a priori.
- Experimental validation requires Theorem 10 negative controls: `3'-dideoxy` or inverted-`dT` blocked templates to exclude snap-back extension, CIP-treated `5'-OH` primer controls, direct `5'-α-32P`/LC-MS/MS polarity confirmation, and non-hydrolyzable ATP analog separation.

## 3. Automated Pre-Push Audit Gate
`audit/independent_verify.py` enforces zero non-finite JSON values, zero banned overclaiming words, zero forbidden labels, zero first/second-person pronouns, zero external URLs in `interactive/explorer.html`, intact relative markdown links, presence of all five figures and the compiled PDF, and compact repository size (`< 30 MB`).
