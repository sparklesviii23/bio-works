# Causal-to-Human Translation of APOE3 Christchurch (R136S) Across Isogenic Knock-Ins, the APOE3ch Patient Brain, and 929 Sporadic Human Brains

> **Scope & Verification Note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. **Theoretical work, machine-verified.** Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Zero-Refit Cross-Cohort Translation Table (`[OBSERVED DATA]`)

Directional gene weights were calibrated **exclusively** on isogenic knock-in experiments (`GSE338592` human `PSEN1 E280A +/- APOE3ch`, strict `3-vs-3` clone pseudobulk; `GSE297743` humanized `APOE3-R136S` microglia under amyloid and tau challenge), frozen to `results/module1_frozen_christchurch_axes.json`, and projected **zero-refit** onto `929` sporadic human donors (`GSE118553` `n=110`, `GSE132903` `n=195`, `GSE33000` `n=624`) plus the Colombian `E280A/APOE3ch` patient brain (`GSE206744`, `5,483` nuclei, `N = 1`).

| Axis | `AsymAD−AD` Raw (Resid.) `g` | 1,000× Rand. `p` | Cerebellum `g` | `MTG ND−AD` Resid. `g` | `PFC Ctrl−AD` `g` | `PFC Ctrl−HD` `g` | `PFC HD−AD` Resid. `g` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `H_A (HSPG/Endolys.)` | `+0.049` (`+0.018`) | `0.908` | `+0.436` | `-0.339` | `-0.548` | `-0.055` | `-0.072` (`p=4.68e-01`) |
| `H_B (cGAS-STING/IFN)` | `+0.836` (`+0.666`) | `0.118` | `+0.589` | `+0.047` | `-0.714` | `-0.322` | `-0.013` (`p=8.92e-01`) |
| `H_C (Lipid/OXPHOS/Syn.)` | `+0.711` (`+0.272`) | `0.183` | `+0.139` | `+0.282` | `+0.040` | `-0.862` | `+0.462` (`p=1.07e-05`) |

### Key Findings and Honest Red-Team Catches (`[OBSERVED DATA]`)
1. **Isogenic `cGAS–STING / Type-1 IFN` (`H_B`) reverses across cohorts and fails specificity controls:** In both `GSE338592` (`hiPSC 3-vs-3 g = +1.22`) and `GSE297743` (`amyloid g = +2.04`, `tau g = +0.53`), `H_B` shifts positive in `R136S` knock-ins. In `GSE118553`, naive `Welch t`-testing yields `g = +0.836` (`p = 6.71e-04`), **yet** cerebellum control is similarly shifted (`g = +0.589`), `1,000` random 22-gene sets match that magnitude (`perm p = 0.118`), and the sign flips in `GSE132903` (`raw g = -0.226`, `resid g = +0.047`) and `GSE33000` (`Ctrl−AD g = -0.714`, `HD−AD resid g = -0.013`).
2. **Global transcriptomic covariance inflates naive single-pathway `p`-values:** In `GSE118553`, both `H_B` (`p = 6.71e-04`, `perm p = 0.118`) and `H_C` (`p = 1.17e-03`, `perm p = 0.183`) fail to clear the 95th percentile of `1,000` size-matched random expressed 22-gene sets.
3. **`Lipid / OXPHOS / Synapse` (`H_C`) is the sole consistently positive axis across all three sporadic cohorts — and shifts strongly in Huntington's Disease:** `H_C` stays positive in `GSE118553` (`AsymAD−AD raw g = +0.711`, cerebellum flat `+0.139`), `GSE132903` (`ND−AD resid g = +0.282`), and `GSE33000` (`Ctrl−AD g = +0.040`, `Ctrl−HD g = -0.862`, `HD−AD resid g = +0.462`), showing that `H_C` tracks shared bioenergetic-synaptic vulnerability across both AD and Huntington's Disease rather than an exclusively AD-only pathway.
4. **`HSPG / Endolysosomal` (`H_A`) is null in sporadic `AsymAD` (`g = +0.049`, `perm p = 0.908`) and reverses in `MTG`/`PFC`.**

## 2. Exploratory Target-Mimicry vs Systemic-Risk Trade-Off (`[EXPLORATORY SIMULATION]`)

Incorporating systemic lipid/dyslipidemia and innate-immune caveats (`PMC13892634`) across `500` seeded `±35%` Monte Carlo draws:
- **`H_A` (`HSPG_Endolysosomal`):** median `-0.125` (`[-0.217, -0.037]`)
- **`H_B` (`cGAS_STING_IFN`):** median `-0.065` (`[-0.214, 0.087]`)
- **`H_C` (`Lipid_OXPHOS_Synapse`):** median `0.130` (`[0.041, 0.223]`)

## 3. Repository Map
- [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) · [paper/SUMMARY.md](paper/SUMMARY.md)
- Compiled manuscript: [paper/apoe3_christchurch_causal_human_resilience.pdf](paper/apoe3_christchurch_causal_human_resilience.pdf)
- Offline HTML explorer: [interactive/christchurch_resilience_translation_explorer.html](interactive/christchurch_resilience_translation_explorer.html)
- Figures: [F1](figures/F1_isogenic_christchurch_causal_axes.pdf) · [F2](figures/F2_apoech_patient_and_asymad_holdout.pdf) · [F3](figures/F3_819brain_ad_vs_huntington_specificity.pdf) · [F4](figures/F4_random_null_permutation_and_therapeutic_tradeoff.pdf)
