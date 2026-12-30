# Summary — Out-of-Assay Processivity, Cryptic-Exon Hysteresis, and Myelin-Iron-Cholesterol Triad

Theoretical work, machine-verified, and public-data reanalysis. *Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.* Not medical advice or clinical dosing guidance.

## Key Outcomes by Epistemic Tier

### `[OBSERVED DATA]`
- `eLife 102274` workbook audit detected zero circular `Fig 3` formula references in `Fig 1`/`Fig 2`, negative literal `E14 = -53.09 nM`, header conflict `G117 = 'Aβ42->Aβ48'`, `12` negative cells, and `25` exact zeros.
- `Model B` lowers absolute `Abeta40` log-MAE (`0.350` vs `Model A 0.486`, `Model 0 0.697`) while exposing a `1.56-4.18x` ELISA `Abeta42` excess (`F386S` peak: `4.18x`, `Abeta43 = 140.9 nM`), causing `Model B` log-ratio MAE (`0.478`) to fall short of `Model 0` (`0.321`).
- `GSE138852` (`3 AD` vs `3 Ctrl` pools): `STMN2` drops after pan-synaptic residualization (`resid_pb_d = -4.11`, `p = 0.0156`); oligodendrocytes hold peak `FTH1` (`3.157`), lose `PLP1`/`MOBP` (`pb_p = 0.0364` / `0.0262`), and microglia elevate `ACSL1` (`pb_p = 0.0056`).
- Bulk donor-level `GPX4` drops in both `GSE5281` (`d = -2.08`, `p = 3.33e-05`) and `GSE48350` (`d = -0.67`, `p = 9.72e-05`).
- `DLBS` strictly `Abeta-` (`n = 236`): age tracks lower `CortWMVol/TIV` (`rho = -0.345`) and higher `log10(WMH/TIV)` (`rho = +0.612`); longitudinal `Delta WM` vs `Delta log10(WMH)` (`n = 108`) is `rho = +0.246` (`p = 0.0101`).

### `[CONDITIONAL MATH]`
- Under two-event competition `p_k = k_cut / (k_cut + k_release)`, rate-scale invariance holds identically to `0.0e+00`, confirming endpoint fluxes cannot separate slower cutting from faster release.
- Unstratified CLARITY AD (`27.1%`) with 35-55% latent TDP-43 prevalence bounds cryptic-negative slowing at `[33.6%, 41.7%]` (35%), `[37.0%, 49.3%]` (45%), and `[41.9%, 60.2%]` (55%).

### `[EXPLORATORY SIMULATION]`
- `M2` (`500` draws, `+/-35%` jitter): `95.2%` remain locked below 70% baseline `L_crit` post-clearance (median `16.6 mm` vs `STMN2`-rescued `57.5 mm`).
- `M3` (`500` draws, `+/-35%` jitter): triad intervention exceeds every single-arm intervention in `100.0%` of draws (year-30 myelin `0.65` vs untreated `0.40`).

## Open Limits & Decisive Tests
- 3'-biased arrays and snRNA-seq cannot directly read cryptic exon junctions; `GSE138852` is capped at 3-vs-3 donor pools (`df <= 4`).
- Needed measurements: (1) orthogonal IP-MS across `PSEN1` mutants with `Abeta43`-free ELISA standards; (2) junction-resolved RNA-seq and CSF `HDGFL2`/`UNC13A` cryptic peptides; (3) paired MWF myelin, QSM iron, and lipidomics in `Abeta-` adults ages 40-75.
