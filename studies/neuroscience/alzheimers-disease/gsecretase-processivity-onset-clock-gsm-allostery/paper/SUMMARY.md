# Summary: Gamma-Secretase Processivity Clock and Cryo-EM GSM Stratification

**Scope & Verification:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. Theoretical work, machine-verified: checks verify logical consistency of bounds from stated assumptions, not biological validity.

| Module / Holdout | Key Metric | Value | Tier |
| --- | --- | --- | --- |
| Discovery `Liu 2023` (`n=131`) | `T0` (`Aβ42/40`) / `T2b` / `T2a` / `T1` (`R²`) | `0.429` / `0.371` / `0.340` / `0.001` | `[OBSERVED DATA]` |
| `H1` `Petit 2022 MEF` (`n=28`) | Zero-refit `MAE` (`T0` vs `T2a` vs `T2b`) | `6.14` / `7.86` / `7.20` yr | `[OBSERVED DATA]` |
| Cross-lab reproducibility (`n=19`) | `r(Liu, Petit)` `Aβ42/40` vs `Aβ37/42` | `0.873` vs `0.568` | `[OBSERVED DATA]` |
| `H2` `PSEN2` (`n=67`) | Zero-refit `P2 (w=0.15)` `T2a` vs `T0` `MAE` | `8.29` vs `9.45` yr | `[CONDITIONAL MATH]` |
| `H2` Homologous pairs (`n=21`) | Mean `PSEN2 − PSEN1` `ΔAAO` | `+16.7` yr (`p = 7.92e-07`) | `[OBSERVED DATA]` |
| `H3` `AlphaMissense` saturation | Fraction `> 0.90` / `|rho|` vs `AAO` | `61.4%` / `0.320` | `[OBSERVED DATA]` |
| `H4` Living CSF `AD vs CN` (`n=54`) | `T2a` (`Aβ37/42`) vs `T0` (`Aβ42/40`) `AUC` | `0.962` vs `0.863` (`Δ=+0.099`, `p=0.005`) | `[OBSERVED DATA]` |
| `H4` Living CSF `MCI vs CN` (`n=63`) | `T2a` vs `T0` `AUC` | `0.782` vs `0.803` | `[OBSERVED DATA]` |
| `RG6289` vs `GSI` (`PMC13254515`) | `GSI 30 mg/kg` `Aβ37/42` / `T2a ΔAAO` | `0.42×` / `-7.2` yr | `[CONDITIONAL MATH]` |
| `RG6289 10 mg/kg` (`τ=0`, 500 MC) | `E280A` vs `N141I` median `[p05, p95]` | `+16.5` `[10.7, 23.5]` vs `+0.19` yr | `[EXPLORATORY SIMULATION]` |
| `7D8X` variant stratification (`n=220`) | Tier 1 / Tier 2 / Tier 3 / Unresolved | `26` / `98` / `76` / `20` | `[OBSERVED DATA]` |
