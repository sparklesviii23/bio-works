# Causal-to-Human Translation of APOE3 Christchurch (R136S) Across Isogenic Knock-Ins, the APOE3ch Patient Brain, and 1,440 Sporadic Human Brains

> **Scope & Verification Note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. **Theoretical work, machine-verified.** Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Dual Frozen Causal Signatures (`[OBSERVED DATA]`)

Directional gene weights were calibrated **exclusively** on engineered isogenic knock-in experiments (`GSE338592` human `PSEN1 E280A +/- APOE3ch`, strict `3-vs-3` clone pseudobulk; `GSE297743` humanized `APOE3-R136S` microglia across `n=11` amyloid and `n=22` two-batch tau samples), frozen to `results/module1_frozen_christchurch_axes.json`, and projected **zero-refit** onto `1,440` sporadic human donors (`929` bulk cortex + `511` single-nucleus) plus the Colombian `E280A/APOE3ch` patient brain (`GSE206744`, `5,483` nuclei, `N = 1`).

Two pre-registered signatures separate absolute post-challenge expression from causal `R136S × Challenge` induction attenuation:
- **`W_main` (static post-challenge level):** Meta-analytic signed Hedges' `g` across hiPSC (`3-vs-3`), microglia + amyloid, and microglia + tau.
- **`W_did` (2×2 factorial difference-in-differences):** Batch-controlled OLS interaction `R136S × Tau` (`df = 17`) blended with `R136S × Amyloid` (`df = 7`).

**Baseline-vs-Induction Paradox on `H_B` (`cGAS–STING / Type-1 IFN`):** In `GSE297743`, `R136S` elevates *basal* `H_B` expression (`β_Ch = +0.516` `log2 CPM`) relative to wild-type control while showing modest attenuation of the pooled tau jump (`β_DiD,Tau = -0.429`, `t = -0.85`), **and that attenuation is batch-discordant** (`Batch 1 = -1.05` vs. `Batch 2 = +0.19`). Switching `W_main -> W_did` flips the Colombian `APOE3ch` patient's spared `RORB+` contrast from `-0.845` to `+0.870`.

## 2. Bulk-Cortex Holdout Table (`n = 929`, `[OBSERVED DATA]`)

| Axis | `AsymAD−AD` Raw (Resid.) `g` | `W_main` Rand. `p` | `W_did` `AsymAD−AD` `g` | Cerebellum `g` | `MTG ND−AD` Resid. `g` | `PFC Ctrl−AD` `g` | `PFC HD−AD` Resid. `g` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `H_A (HSPG/Endolys.)` | `+0.049` (`+0.018`) | `0.908` | `-0.336` | `+0.436` | `-0.339` | `-0.548` | `-0.072` |
| `H_B (cGAS-STING/IFN)` | `+0.836` (`+0.666`) | `0.095` | `-0.844` | `+0.589` | `+0.047` | `-0.714` | `-0.013` |
| `H_C (Lipid/OXPHOS/Syn.)` | `+0.711` (`+0.272`) | `0.164` | `-0.004` | `+0.139` | `+0.282` | `+0.040` | `+0.462` |

## 3. Single-Nucleus Cell-Type-Resolved Holdout (`n = 511`, `[OBSERVED DATA]`)

Zero-refit projection onto `ROSMAP` PFC (`n = 427` unique donors, `2.33M` nuclei, `6` disjoint cell strata + synthetic whole-donor `Bulk_All`) and `Allen SEA-AD` multiregion cortex (`n = 84` unique donors, `Assoc_Cortex` vs `V1C_Occipital` control):

| Cohort / Stratum | Contrast | `H_B` (`W_did`) Resid./Raw `g` | `H_B` Perm `p` | `H_C` (`W_main`) Resid./Raw `g` | `H_C` Perm `p` | `48-Subcohort` / `IH CPS-Resid` `g` |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| ROSMAP `RORB_Exc` | `NonAD−AD` (`n=427`) | `-0.055` | `0.730` | `+0.082` | `0.641` | `+0.328` |
| ROSMAP `Mic` | `NonAD−AD` (`n=427`) | `-0.041` | `0.989` | `-0.221` | `0.043` | `-0.073` |
| ROSMAP `Ast` | `NonAD−AD` (`n=427`) | `-0.001` | `0.747` | `+0.243` | `0.027` | `-0.246` |
| ROSMAP `Bulk_All` | `NonAD−AD` (`n=427`) | `+0.036` | `0.825` | `+0.012` | `0.914` | `+0.878` |
| SEA-AD `RORB_L4_L5_IT` | `Braak V` (`n=34`) | `-0.117` | `0.835` | `+0.469` | `0.368` | `+0.411` |
| SEA-AD `Micro-PVM` | `Braak V` (`n=34`) | `-0.271` | `0.550` | `+0.080` | `0.859` | `+0.016` |
| SEA-AD `Astrocyte` | `Braak V` (`n=34`) | `-0.428` | `0.343` | `+0.369` | `0.400` | `+0.047` |

### Neuron–Glia Sign-Opposition Check (`ROSMAP n = 427`, `NonAD − AD`)
- **`H_B` (`W_did`):** `RORB_Exc = -0.055`, `Mic = -0.002`, `Bulk_All = +0.038` (opposite sign: `False`; bulk attenuation vs max cell type: `0.017` `g`).
- **`H_C` (`W_main`):** `RORB_Exc = +0.082`, `Mic = -0.228`, `Bulk_All = +0.019` (opposite sign: `True`; bulk attenuation vs max cell type: `0.248` `g`).

### Strata Clearing `1,000×` Random 22-Gene Permutation (`p < 0.05`)
- `ROSMAP_427` `Inh` (`NonAD_vs_AD`, `W_did`, `H_A_HSPG_Endolysosomal`): `g = +0.383`, `perm p = 0.009`
- `ROSMAP_427` `Mic` (`NonAD_vs_AD`, `W_main`, `H_C_Lipid_OXPHOS_Synapse`): `g = -0.228`, `perm p = 0.043`
- `ROSMAP_427` `Ast` (`NonAD_vs_AD`, `W_main`, `H_C_Lipid_OXPHOS_Synapse`): `g = +0.266`, `perm p = 0.027`
- `ROSMAP_427` `Ast` (`NonAD_vs_AD`, `W_did`, `H_A_HSPG_Endolysosomal`): `g = +0.299`, `perm p = 0.014`
- `SEAAD_84` `RORB_L4_L5_IT` (`Braak_V_Resilience`, `W_did`, `H_A_HSPG_Endolysosomal`): `g = +0.909`, `perm p = 0.044`
- `SEAAD_84` `L4-IT` (`Braak_V_Resilience`, `W_did`, `H_A_HSPG_Endolysosomal`): `g = +1.010`, `perm p = 0.014`

### Multiple-Testing Context, `V1C` Control, and Concordant Single Genes (`[OBSERVED DATA]`)
- **Multiple-testing caveat:** `6 / 114` stratum × axis × weight permutation tests (`42` `ROSMAP` + `72` `SEA-AD`) cleared `p < 0.05` versus `5.7` expected under a global null. Accordingly, the `H_A` (`W_did`) positive pattern in `ROSMAP` (`Inh g = +0.383`, `perm p = 0.009`; `Ast g = +0.299`, `perm p = 0.014`) and `SEA-AD` (`Braak V RORB_L4_L5_IT g = +0.909`, `V1C_Occipital` same-sign control `+0.717`; `L4-IT` `CPS`-residualized `g = +0.596`, `p = 0.023`) represents a **candidate replication lead**, not a multiple-testing-surviving confirmation.
- **Same-sign top-15 panel genes across independent snRNA-seq cohorts (`ROSMAP NonAD−AD` & `SEA-AD ADNC=High`):**
  - `RORB+` excitatory neurons: `ABCA1` (`ROSMAP -0.24`, `SEA-AD -0.85`), `EXT1` (`ROSMAP +0.21`, `SEA-AD +0.74`), `ISG15` (`ROSMAP +0.24`, `SEA-AD +0.82`), `LPL` (`ROSMAP +0.25`, `SEA-AD +0.61`), `NPTX2` (`ROSMAP +0.38`, `SEA-AD +0.97`), `RAB5A` (`ROSMAP +0.21`, `SEA-AD +0.63`)
  - Microglia (`Mic` / `Micro-PVM`): `HS6ST3` (`ROSMAP +0.15`, `SEA-AD +0.81`), `PLIN2` (`ROSMAP -0.23`, `SEA-AD -0.89`)

### Honest Summary of Findings (`[OBSERVED DATA]`)
1. **Cell-type separation resolves bulk cancellation on `H_C`, while `H_B` stays null in isolated neurons and microglia:** In `ROSMAP` (`n=427`), opposite `H_C` (`W_main`) shifts in `Ast` (`+0.266`) and `Mic` (`-0.228`) cancel inside synthetic `Bulk_All` (`+0.019`), whereas `H_B` (`cGAS–STING/IFN`) remains null in both `RORB+` neurons and microglia across all `511` single-nucleus brains.
2. **`GSE297743` batch discordance limits causal `cGAS–STING` attenuation claims:** The negative `R136S × Tau` interaction in Batch 1 (`-1.05`) reverses sign in Batch 2 (`+0.19`), yielding a noisy pooled interaction (`t = -0.85`).
3. **Huntington's Disease specificity control in `GSE33000`:** `H_C` (`Lipid/OXPHOS/Synapse`) shifts even more strongly in `157` Huntington's Disease PFC brains (`Ctrl−HD g = -0.862`) than in `310` AD brains (`Ctrl−AD g = +0.040`), indicating shared bioenergetic-synaptic loss rather than an AD-only mechanism.

## 4. Exploratory Target-Mimicry vs Systemic-Risk Trade-Off (`[EXPLORATORY SIMULATION]`)

Incorporating systemic lipid/dyslipidemia and innate-immune caveats (`PMC13892634`) across `500` seeded `±35%` Monte Carlo draws:
- **`H_A` (`HSPG_Endolysosomal`):** median `-0.125` (`[-0.217, -0.037]`)
- **`H_B` (`cGAS_STING_IFN`):** median `-0.065` (`[-0.214, 0.087]`)
- **`H_C` (`Lipid_OXPHOS_Synapse`):** median `0.130` (`[0.041, 0.223]`)

## 5. Repository Map
- [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) · [paper/SUMMARY.md](paper/SUMMARY.md)
- Compiled manuscript: [paper/apoe3_christchurch_causal_human_resilience.pdf](paper/apoe3_christchurch_causal_human_resilience.pdf)
- Offline HTML explorer: [interactive/christchurch_resilience_translation_explorer.html](interactive/christchurch_resilience_translation_explorer.html)
- Figures: [F1](figures/F1_isogenic_christchurch_causal_axes.pdf) · [F2](figures/F2_apoech_patient_and_asymad_holdout.pdf) · [F3](figures/F3_819brain_ad_vs_huntington_specificity.pdf) · [F4](figures/F4_random_null_permutation_and_therapeutic_tradeoff.pdf) · [F5](figures/F5_single_nucleus_511brain_celltype_resolution.pdf)
