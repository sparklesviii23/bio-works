# Cryo-EM Enzyme–Substrate–Modulator Pharmacogenomics, Multi-Scaffold Resistance, and Heterozygote Allelic Rescue

> **Scope & Verification Note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. **Theoretical work, machine-verified.** Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Key Findings

1. **`[OBSERVED DATA]` Exact Kabsch superposition of `6IYC` `APP-C83` onto `7D8X` `GZR` (`E2012` GSM):**
   Superposing shared `PSEN1` `CA` atoms yields **`RMSD = 1.063 Å`** (`307` atoms; `7D8X` has zero WT mismatches vs UniProt `P49768`; `6IYC` carries `Q112C`). Transformed `APP-C83` (`Chain E`, `APP770` numbering) directly overlaps the luminal `GZR` pocket wedge (`I702 = 0.32 Å`, `M706 = 0.40 Å`, `L705 = 0.77 Å`, `I703 = 1.98 Å`, `V707 = 2.16 Å`), demonstrating physically why substrate-entry `APP` mutations can perturb GSM binding directly.
2. **`[OBSERVED DATA]` Honest negative test on distal `Aβ43` mutants (`ChEMBL1156480` + `PMC6945062` `RO7019009`):**
   - On `ChEMBL1156480` (`n = 9` mutants, `46` rows), neither pure 3D distance (`M1`: `r = 0.097`, `rho = 0.159`) nor coupled `M2` (`r = -0.282`, `rho = -0.167`) strongly separates acidic-GSM activity (delta `|rho|` `M2 − M1` = `0.008`, `p = 0.912`).
   - On `PMC6945062` (`10` `RO7019009` mutants: `7` responsive, `3` refractory/partial `L166P`, `V261F`, `R278I`), `M1` (`AUC = 0.286`) and `M2` (`AUC = 0.381`) fail because `V261F` (`27.1 Å`) and `R278I` (`33.6 Å`) sit far from `GZR` — indicating global endoproteolysis/`Aβ43` stalling rather than local pocket distance governs their partial `Aβ42` refractoriness. `AlphaMissense` (`M0`) shows `AUC = 1.000` only on a biased **`n = 3` non-missing subset** (7/10 missing) and is flagged as underpowered.
3. **`[CONDITIONAL MATH]` Subunit-Competition Theorem explains transfected `PSEN2 N141I` vs physiological heterozygosity:**
   Exogenous `pIRES-NEO2 PSEN2 N141I` displacing **`θ = 85.1%`** of limiting `NCSTN/APH1/PEN2` cofactors reproduces the observed `H4 APPSwe + N141I` `IC50` (`4,326 nM` vs `KO = 6,031 nM`). In contrast, a **physiological knock-in `PSEN2 N141I/+` patient** retains intact `WT PSEN1` complexes and achieves **`69.0%` modeled net extracellular `Aβ42` lowering** at `200 nM` free brain exposure (versus `2.6%` in `KO` cells).
4. **`[EXPLORATORY SIMULATION]` 3-gene `500`-draw `±35%` MC decision map anchored to Phase 1 human CSF `RG6289` (`PMC11713813`, `+500% Aβ37/40`, `n = 12`):**
   Across `239` unique human variants (`PSEN1 = 146`, `PSEN2 = 74`, `APP TMD = 19`):
   - **`Homozygote_Sensitive`:** `222` variants
   - **`Heterozygote_Rescuable`:** `10` variants (`7` `PSEN1`, `3` `PSEN2`)
   - **`At_Risk_Resistant`:** `7` variants (`6` `PSEN1`, `1` `APP`: **`L705V`** at `0.77 Å` to `GZR`!)

## 2. Priority At-Risk Resistant Variants (`< 50%` Het Lowering Median)

| Gene | Variant | Tier | Dist `GZR` (`Å`) | Hom Drop | Het Drop |
| --- | --- | --- | ---: | ---: | ---: |
| `PSEN1` | `F177S` | Tier1_Direct | 3.5 | 2.3% | 39.0% |
| `PSEN1` | `L113P` | Tier1_Direct | 6.3 | 6.9% | 41.3% |
| `PSEN1` | `F105V` | Tier1_Direct | 3.7 | 12.0% | 43.9% |
| `PSEN1` | `F105I` | Tier1_Direct | 3.7 | 12.0% | 43.9% |
| `PSEN1` | `L235P` | Tier1_Direct | 5.2 | 14.0% | 44.8% |
| `PSEN1` | `F105C` | Tier1_Direct | 3.7 | 14.4% | 45.1% |
| `APP` | `L705V` | Tier1_Direct | 0.8 | 17.2% | 46.5% |

## 3. Repository Map
- [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) · [paper/SUMMARY.md](paper/SUMMARY.md)
- Compiled manuscript: [paper/cryoem_gsm_pharmacogenomics_heterozygote_rescue.pdf](paper/cryoem_gsm_pharmacogenomics_heterozygote_rescue.pdf)
- Offline HTML explorer: [interactive/gsm_pharmacogenomics_rescue_explorer.html](interactive/gsm_pharmacogenomics_rescue_explorer.html)
- Figures: [F1](figures/F1_unified_cryoem_es_gsm_interface.pdf) · [F2](figures/F2_blind_multiscaffold_mutant_holdout.pdf) · [F3](figures/F3_heterozygote_allelic_rescue_theorem.pdf) · [F4](figures/F4_human_phase1_csf_and_3gene_decision_map.pdf)
