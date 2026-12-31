# Design Decisions and Audit Record

- **Causal-only freezing:** Axis weights were derived solely from `GSE338592` (`3-vs-3` CRISPR clone pseudobulk) and `GSE297743` (`APOE3-R136S` microglia under amyloid and tau). No holdout brain data entered weight construction.
- **Anti-pseudoreplication:** `GSE118553` multi-region association cortex values were averaged to 1 score per unique human donor (`n=110`), and `GSE206744` is explicitly labeled `N = 1` within-donor regional comparison.
- **Disease-specificity & red-team nulls:** Every axis was benchmarked against `1,000` random 22-gene permutations, residualized against pan-neuronal markers (`RBFOX3`, `ENO2`, `SNAP25`) + age + sex, and tested against `157` Huntington's Disease brains in `GSE33000`.
- **Verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: not medical advice or clinical dosing guidance.
