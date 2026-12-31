# Protocol & Verification Design

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Theoretical modeling and public-data reanalysis. Not medical advice or clinical dosing guidance.  
**Verification status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## Epistemic Tiers
- `[CONDITIONAL MATH]`: Symbolic algebra (`SymPy 1.14.0`), outward-rounded interval arithmetic (`mpmath.iv`), exact rational weak-duality linear programming (`fractions.Fraction`), exact sparse CME linear systems, and exact continuous-time Gillespie trajectories coupled to matrix-exponential Wonham posterior filters.
- `[OBSERVED DATA]`: Direct programmatic reanalysis of publicly archived single-cell *E. coli* mRNA FISH datasets (`95,207` cells) and Europe PMC full-text XML / metadata records.
- `[EXPLORATORY SIMULATION]`: Seeded `2,000`-draw `±35%` log-normal parameter jitter ensemble (`seed = 20261231`) reporting medians and 5th–95th percentile intervals.

## Anti-Circularity & Statistical Controls
1. **No circular calibration:** The negative-binomial plus extrinsic-volume mixture null (`F = 1 + b_0 + c_ext * N_1`) is fit exclusively on constitutive promoter replicates (`n = 61`) and evaluated zero-refit on LacI-regulated replicates (`n = 55`).
2. **Biological-replicate pseudobulk:** All hypothesis tests aggregate to `(experiment, date)` or `(operator, atc_ngmL, date)` replicates (`n >= 30` cells/replicate) to avoid single-cell pseudoreplication.
3. **Partial-identification bounds:** Area-adjusted Fano factors are paired with explicit intervals `[F_int_lo, F_int_hi]` accounting for unmeasured `[1, 2]` replicating chromosome copy-number variance (worst-case factor `1/8 * <m>` at replication fraction `p = 1/3`).
4. **Rational LP weak-duality guard:** HiGHS dual multipliers are quantized to bounded-denominator rationals (`Fraction.limit_denominator(10^6)`) and penalized by any negative reduced cost multiplied by exact upper variable bounds (`1` for $p_s$, $U_{\max}$ for $\phi_s$) plus a conservative machine-epsilon rounding guard.
5. **Reproducible pipeline:** Run `bash run.sh` to execute Modules 1–4, rebuild all figures, compile the PDF manuscript, regenerate the offline HTML explorer, and execute `pytest` plus `audit/independent_verify.py`.

## Europe PMC Article URLs
- `PMC2996232` (10.1038/nature09333): https://europepmc.org/article/PMC/PMC2996232 (mode: `fullTextXML`, sha256: `f306422ecd86...`)
- `PMC9214505` (10.1073/pnas.2122132119): https://europepmc.org/article/PMC/PMC9214505 (mode: `fullTextXML`, sha256: `1096ab8c6e96...`)
- `PMC1681513` (10.1038/msb4100081): https://europepmc.org/article/PMC/PMC1681513 (mode: `fullTextXML`, sha256: `b3131bf002d8...`)
