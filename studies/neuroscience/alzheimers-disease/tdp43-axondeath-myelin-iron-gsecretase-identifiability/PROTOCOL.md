# Dated Pre-Analysis Protocol — Out-of-Assay Processivity, Cryptic-Exon Axonal Hysteresis, and Myelin–Iron–Cholesterol Turnover

**Protocol Date:** 2026-12-30  
**Status:** Frozen prior to scoring `eLife 102274` Figure 3 ELISA outcomes (`Fig 3` numeric readings remain excluded from model selection and fitting).  
**Nature of Work:** Theoretical work, machine-verified, and retrospective reanalysis of public datasets. *Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.*  
**Scope Note:** This protocol covers computational modeling and public-data reanalysis only, not medical advice or clinical dosing guidance.

---

## Module 1 — Out-of-Assay Biochemical Identifiability of Gamma-Secretase (`eLife 102274`)

This retrospective reanalysis tests whether FAD-linked `PSEN1` shifts in the `Aβ42 / Aβ40` ratio are captured by initial epsilon-cleavage pathway splitting alone (`Model A`), or require variant-specific changes in downstream carboxypeptidase continuation probabilities (`Model B`), scored strictly out-of-assay on antibody ELISA measurements (`Fig 3`).

### Canonical Two-Pathway Reaction Topology
```text
49-line:  C99 --(epsilon_49)--> Aβ49 + AICD50-99 --(p_49_46)--> Aβ46 + ITL --(p_46_43)--> Aβ43 + VIV --(p_43_40)--> Aβ40 + IAT
48-line:  C99 --(epsilon_48)--> Aβ48 + AICD49-99 --(p_48_45)--> Aβ45 + VIT --(p_45_42)--> Aβ42 + TVI --(p_42_38)--> Aβ38 + VVIA
```

### Competing Hypotheses and Model Specifications
All three models share identical initial substrate entry counts, identical mass-conservation equations, and identical reference-aligned observation mapping (`WT-H` for heavy-isotope C100-Flag mutants; `WT-L` evaluated separately as the light-isotope internal control):

1. **`Model 0` (Reference Ratio Control):** Predicts the matched `WT-H` `Aβ42 / Aβ40` ratio for every variant, and scales absolute `Aβ40` and `Aβ42` only by total initial cleavage flux `AICD50-99 + AICD49-99` (`Fig 1`).
2. **`Model A` (Epsilon-Split Only):** Allows each variant's initial pathway split `f_48 = AICD49-99 / (AICD50-99 + AICD49-99)` from `Fig 1` to vary, while holding all six downstream trimming probabilities `(p_49_46, p_46_43, p_43_40, p_48_45, p_45_42, p_42_38)` fixed at the matched `WT-H` values estimated from `Fig 1` and `Fig 2`.
3. **`Model B` (Epsilon-Split + Processivity):** Uses the same `Fig 1` initial fluxes and additionally updates each downstream trimming probability from `Fig 2` tri/tetrapeptide coproducts (`ITL`, `VIV`, `IAT`, `VIT`, `TVI`, `VVIA`).

### Mathematical Identities and Identifiability Limits
At every trimming step `k` with upstream pool `U_k`, continuing flux `C_k`, and released/retained residual `R_k`:
- Mass balance requires `U_k = C_k + R_k`, with `R_k >= 0` and `C_k >= 0` (negative empirical differences arising from assay noise across separate MALDI-TOF and LC-MS/MS runs are preserved unmodified in the audit table and evaluated under both raw unclamped and constrained nonnegative flux estimators).
- Under a two-event Markov competition between catalysis (`k_cut`) and release (`k_release`), continuation probability is `p_k = k_cut / (k_cut + k_release)`. Scaling both rates by any positive constant `alpha > 0` leaves `p_k` invariant; therefore, endpoint peptide fluxes cannot separate slower catalysis from faster release or stalled enzyme-substrate complexes without independent kinetic/FLIM time courses.

### Primary Metric, Alignment, Censoring, and Sensitivity Rules
- **Non-circular alignment:** Scale alignment between mass spectrometry (`Fig 1` + `Fig 2`, nM) and ELISA (`Fig 3`, assay concentration units) uses matched `WT-H` measurements only; mutant `Fig 3` outcomes never enter parameter estimation or scale calibration.
- **Primary score:** Mean absolute error (MAE) in `log(Aβ42 / Aβ40)` across positive, quantifiable variants (`S169L`, `S170F`, `G378E`, `F386S`), weighting each variant equally (replicate ELISA wells are aggregated to a single variant summary before scoring so wells are never counted as independent variants).
- **Secondary outputs:** Absolute `Aβ40` and `Aβ42` fold-errors per variant (preventing a canceling ratio error from masking broken mass balance), 1,000-draw replicate bootstrap 95% intervals, and leave-one-variant-out (`LOVO`) sensitivity.
- **Below-detection rule:** Variants where `Fig 1` reports `ND` (`A431E`, `A434T`) or `Fig 3` reports `<0.000` are excluded from the primary log-ratio MAE and reported separately as qualitative censored boundary checks (lower/upper detectable bounds).
- **Discrepancy diagnostic:** Because `Aβ43` cross-reactivity can inflate both `Aβ40` and `Aβ42` ELISA signals, the residual `ELISA_observed - MS_predicted` is tested explicitly against stalled `Aβ43 = [VIV] - [IAT]` across variants (`F386S` diagnostic).
- **Decision rule:** If `Model B` lowers primary log-ratio MAE relative to both `Model 0` and `Model A` across bootstrap uncertainty and every `LOVO` drop, results are tagged as supporting downstream processivity in this assay; if gain depends on one variant or intervals cross zero, the comparison is reported as inconclusive.

---

## Module 2 — `TDP-43` Cryptic-Splicing and Axonal Transport Hysteresis Bridge

- **Competing models:** `H2_0` (tau-only `NMNAT2` transport block), `H2_A` (reversible linear co-pathology scaling), and `H2_B` (cooperative nucleocytoplasmic `TDP-43` depletion coupled to Hill cryptic-exon splicing of `STMN2` and `UNC13A`, driving irreversible-hysteresis shrinkage of `L_crit` even after amyloid and tau clearance).
- **Uncertainty protocol:** 500-draw seeded Monte Carlo ensemble (`±35%` log-normal/uniform parameter jitter), reporting medians and 5th–95th percentile intervals.
- **Real-data audit & rival null:** Audit `GSE138852` (single-nucleus + 3-vs-3 donor-pool pseudobulk), `GSE5281` (donor-level regional pairing and AD vs Control), and `GSE48350` (donor-level AD vs Control). Rival null `R2_pan_synaptic_loss` residualizes `STMN2` and `UNC13A` against pan-synaptic `SNAP25 + SYP + SYT1` to test whether 3'-biased bulk microarrays can distinguish specific cryptic-exon loss from generic synapse loss.
- **Partial identification:** Report `[lower, upper]` Phase 3 CDR-SB slowing bounds under unobserved cryptic-exon prevalence `35–55%`.

---

## Module 3 — Oligodendrocyte Myelin–Iron–Cholesterol Turnover Triad

- **Competing models:** `H3_0` (amyloid-first baseline), `H3_A` (myelin-cholesterol LDAM choke only), and `H3_B` (mass-conserved 3-product myelin breakdown coupling free cholesterol + labile `Fe2+` + bare-axon capacitance ATP load).
- **Uncertainty protocol:** 500-draw seeded Monte Carlo ensemble (`±35%` jitter), reporting medians and 5th–95th percentile intervals.
- **Real-data audit & rival nulls:**
  - `DLBS` (`ds004856`) strictly `Aβ−` (`GlobalSUVR < 1.11`) cross-sectional and 3-wave longitudinal white-matter/WMH coupling, plus full reproduction of the `LetNumSeqTot5` Wave 3 holdout benchmark (`M0` carry-forward vs cascade/MRI models).
  - `ENIGMA HCP 68×68` cortical tau-excess correlation pitted against a rival anatomical-lobe null and leave-one-lobe-out cross-validation.
  - `GSE138852` ferritin (`FTH1`/`FTL`) cell-type distribution and myelin/ferroptosis shifts (single-cell + 3-vs-3 pool pseudobulk), plus `GSE48350` control aging (ages 20–99) tested against 1,000 matched random gene-set permutations.
