# Analysis Protocol

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## Pipeline Stages
1. **Symbolic Bounds (`[CONDITIONAL MATH]`):** Ten closed-form theorems checked in `SymPy` (`residual == 0`, `500` random draws each).
2. **Human GEO Cohorts (`[OBSERVED DATA]`):** Live retrieval of `GSE78220`, `GSE91061`, `GSE126044`, and `GSE176307`. All six biochemical gene modules and the composite `MERI` index are frozen prior to reading response labels; zero refitting occurs on any cohort.
3. **Structural Audit (`[OBSERVED DATA]`):** Direct mmCIF parsing of 12 RCSB PDB complexes (`PD-1`, `LDHA`, `MCT1`, `IDO1`, `CD73`, `A2AR`, `TIM-3`) with automated UniProt and engineered-mutation flagging.
4. **Non-Circular Kinetics (`[OBSERVED DATA] + [CONDITIONAL MATH]`):** Published enzyme constants (`MCT1`, `IDO1`, `TDO2`, `A2AR`) paired with cohort `TDO2/(IDO1+TDO2)` fractions and `IDO1–IFNG` Spearman correlations.
5. **Exploratory Ensemble (`[EXPLORATORY SIMULATION]`):** `2,000`-draw Monte Carlo coupled ODE (`±30%` jitter) across four archetypes and six regimens.
