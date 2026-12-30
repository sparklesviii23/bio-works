# Full-Length APOE4, Sex Risk, Axonal Death, Co-Pathology Cross-Seeding, Adaptive Immunity, Chromatin Clocks, Single-Nucleus Validation & Multi-Target PK/PD

Theoretical work, machine-verified. Eight open mechanistic questions evaluated across real human structures (`2L7B`, AlphaFold v6 `P02649`, cryo-EM `7Q4B`/`5O3L`/`7PY2`/`8A9L`/`6XYO`), neuroimaging (DLBS, `N=464`), bulk brain expression (`GSE5281`+`GSE48350`, `N=414`), single-nucleus RNA-seq (`GSE138852`, `13,214` nuclei in 6 pooled libraries), and live ChEMBL molecules (`n=22`).

## Contents
- `paper/alzheimer_systemic_cellular_biophysics.pdf` — Two-column compiled manuscript with Figures P1–P9
- `paper/SUMMARY.md` — Concise cross-problem summary
- `DESIGN_DECISIONS.md` — Methodological and modeling choices with rejected alternatives
- `interactive/systemic_biophysics_lab.html` — Offline interactive explorer (zero CDNs)
- `results/*.json` & `figures/P1–P9.{svg,pdf}` — Reproducible numerical outputs and vector figures

## Key Quantitative Outputs
1. **Full-length `APOE4` (`Arg61–Glu255`):** `5` engineered `2L7B` mutations detected; full-length `E4−E3 = +0.59 k_BT` vs. N-term `+0.85 k_BT`; `R61T` rescue `14%`.
2. **Sex biology:** Longevity alone (`H2A`) predicts **`60.5%`** female share (residual biological `RR = 1.31×`).
3. **Axonal failure:** `L_crit(τ=1.0) = 5.8 mm` (`SARM1`/`NAD+` hits long projection axons before short interneurons).
4. **Co-pathology:** Shared proteostasis (`H4B`: RMSE `3.58%`, AIC `-40.60`) outperforms pure epitaxy (`H4A`: `9.62%`).
5. **Brain–body axis:** `CD8+` T-cell depletion cuts modeled atrophy **`62.6%`**; insulin loss lifts `GSK-3β` phosphorylation **`1.79×`**; `−14 mmHg` SBP cuts age-80 BBB leak **`46.5%`**.
6. **DNA/epigenetic clock:** Observed Gompertz doubling **`5.35 yr`**, curvature `c = -0.00046`; `H6A` requires **`k ≈ 11.8`** hits.
7. **Single-nucleus (`GSE138852`):** **`15/63`** strong single-cell hits survive 3-vs-3 pool pseudobulk testing (`p < 0.05`).
8. **PK/PD & `TfR1`:** **`15/22`** ChEMBL molecules hit `CNS MPO ≥ 4.0`; `TfR1` optimum **`K_d ≈ 40 nM`** (`15.8×` IgG).

## Reproduction
```bash
chmod +x run.sh
./run.sh
```

*Scope note: Computational modeling and public-data reanalysis only; not medical advice or clinical dosing guidance.*
