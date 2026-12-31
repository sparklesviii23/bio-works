# Pre-Registered Protocol: Cryo-EM Enzyme–Substrate–Modulator Pharmacogenomics and Heterozygote Rescue

- **Study folder:** `cryoem-gsm-pharmacogenomics-heterozygote-rescue`
- **Registration status:** Frozen prior to evaluating mutant GSM bioactivity across `ChEMBL CHEMBL1156480`, `PMC6945062`, `PMC11837686`, `PMC13254515`, and `ChEMBL1926647`.
- **Scope note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.
- **Verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Single Unresolved Scientific Question

Can a zero-refit 3D structural and Monod–Wyman–Changeux (MWC) allosteric model anchored solely on cryo-EM coordinates (`7D8X` `PSEN1–E2012 GSM` and `6IYC` `PSEN1–APP-C83`), published MD pocket contact frequencies (`PMC9627667`), and wild-type GSM cooperative free energies predict out-of-sample (a) which pathogenic `PSEN1`, `PSEN2`, and `APP` TMD variants resist low-potency acidic versus high-potency bridged-imidazole/indole GSM scaffolds, and (b) when physiological human heterozygosity (`Mut/WT`) compensates for homozygote-refractory mutations?

## 2. Competing Pre-Registered Zero-Refit Predictors

1. **`M0` (Sequence Pathogenicity Null):** `AlphaMissense` pathogenicity score (and AlphaFold3 DSSP relative solvent accessibility `RSA`).
2. **`M1` (Pure 3D Euclidean Pocket-Distance Decay):** $S_1(v) = \exp(-d_{\text{GZR}}(v) / 6.0\,\text{\AA})$, where `APP-C83` TMD residues (`6IYC` Chain E) are mapped into the `7D8X` coordinate frame via Kabsch SVD rigid-body superposition of shared `PSEN1` Chain B `CA` atoms (verified RMSD `< 1.0 Å`).
3. **`M2` (Coupled MWC Pocket-Steric + Intrinsic `E–S` Open-State Tilt Law):**
   $$\Delta G_{\text{net}}(v, d) = \Delta G_{\text{scaffold}}(d) + \Delta\Delta G_{\text{E-S}}(v) + \Delta\Delta G_{\text{pocket}}(v)$$
   where $\Delta G_{\text{scaffold}}(d) = -RT \ln(C_{\text{ref}} / \text{IC}_{50,\text{WT},d})$ represents wild-type allosteric coupling (favoring the closed/processive state `C`), $\Delta\Delta G_{\text{E-S}}(v)$ represents baseline mutant destabilization ($-RT\Delta\ln(\text{A}\beta_{37/42})$ when available, else $+RT\Delta\ln(\text{A}\beta_{42/40})$), and $\Delta\Delta G_{\text{pocket}}(v) \ge 0$ quantifies direct contact-shell and `TM2-TM3` polar-latch steric loss computed from `7D8X` distance, `PMC9627667` MD contact frequency, and amino-acid chemistry (`Pro`, `Gly`, charge/hydrophobicity disruption). Under two-state MWC balance, fractional `Aβ42` lowering is bounded by the closed-state occupancy shift relative to DMSO vehicle.

**Divergent Prediction (`M1` vs `M2`):** `M1` predicts distal pore/TM6 mutants (`G384A`, `V261F`, `R278I`, `S290C`, `ΔE9`) respond uniformly across GSM scaffolds. `M2` predicts scaffold-potency bifurcation: low-coupling first-generation GSMs (`sulindac sulfide`, `GSM-1`) fail whenever intrinsic $\Delta\Delta G_{\text{E-S}}$ exceeds $|\Delta G_{\text{scaffold}}|$, whereas high-coupling modulators (`RO7019009`, `BPN-15606`, `RG6289`) overcome distal $\Delta\Delta G_{\text{E-S}}$ and fail sharply when $\Delta\Delta G_{\text{pocket}}$ disrupts the luminal pocket or `TM2–TM3` latch.

## 3. Heterozygote Allelic-Rescue and Subunit-Competition Model

- **Physiological knock-in heterozygote:** `PSEN1` or `APP` carriers express 50% WT + 50% mutant complexes; `PSEN2` carriers express intact `WT PSEN1` plus 50% WT / 50% mutant `PSEN2` (with secretory share $f_{\text{PSEN2,sec}} = 0.15$).
- **Plasmid overexpression subunit replacement:** Overexpressed `pIRES-NEO2` presenilin competes with endogenous presenilin for limiting `NCSTN/APH1/PEN2` cofactors ($\theta_{\text{oe}} \in [0.80, 0.95]$), accounting for why transfected `H4 APPSwe + PSEN2 N141I` shifts `IC50` strongly (`PMC13254515` `Table 6`) while physiological knock-in `PSEN2 N141I/+` retains substantial `WT PSEN1` modulation.
- **Validation anchors:** `PMC11837686` (`PS1 L166P/+` vs `L166P/L166P` across 5 GSM scaffolds) and `PMC11713813` (randomized Phase 1 living human CSF `RG6289` pharmacodynamics: `+500% Aβ37/40`, `+150% Aβ38/42`, `n = 12`).
- **Uncertainty ensemble:** Seeded 500-draw `±35%` Monte Carlo reporting medians and 5th–95th percentile intervals across all `239+` unique human `PSEN1`, `PSEN2`, and `APP` TMD variants.
