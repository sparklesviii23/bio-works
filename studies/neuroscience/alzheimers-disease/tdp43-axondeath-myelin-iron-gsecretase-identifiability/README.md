# Out-of-Assay Gamma-Secretase Processivity, TDP-43 Cryptic-Exon Axonal Hysteresis, and Oligodendrocyte Myelin-Iron-Cholesterol Turnover

Theoretical work, machine-verified, and retrospective reanalysis of public datasets. *Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.*

> **Scope note:** Computational modeling and public-data reanalysis only; not medical advice or clinical dosing guidance.
>
> **Epistemic tags:** `[OBSERVED DATA]` = direct calculations on public human/experimental datasets; `[CONDITIONAL MATH]` = deductive bounds under stated assumptions; `[EXPLORATORY SIMULATION]` = multi-parameter scenario ensembles reported with sensitivity intervals.

## Core Modules & Headline Findings

1. **Out-of-Assay Gamma-Secretase Processivity (`eLife 102274`, `Fig 1+2 -> Fig 3 ELISA`) `[OBSERVED DATA + CONDITIONAL MATH]`**
   - Pre-analysis protocol locked before scoring `Fig 3` ([PROTOCOL.md](PROTOCOL.md)); programmatic formula audit confirms zero circular `Fig 3` references in `Fig 1` or `Fig 2`.
   - Raw workbook audit flagged `E14 = -53.09 nM` (`S169L` replicate 4), header conflict `G117 = 'Aβ42->Aβ48'` vs `G7 = '[Aβ38] = [VVIA]'`, `12` negative cells, and `25` exact zero cells.
   - Structural audit of `6IYC` chain B (`PSEN1`) against UniProt `P49768` detected the engineered cryo-EM crosslink `Q112C`; all 6 assayed FAD residues match wild-type, with `F386` at `3.82 A` from catalytic `D385`.
   - **Negative ratio result:** On WT-H-aligned `log(Abeta42 / Abeta40)` MAE across `S169L`, `S170F`, `G378E`, and `F386S`, `Model B` (`0.478`; complete-case `0.446`) does **not** outperform `Model A` (`0.427`) or `Model 0` (`0.321`); bootstrap 95% interval for `Model B - Model A` is `[-0.183, 6.105]`. Unaligned MS ratio MAE shows the same ordering against `Model 0` (`Model B = 0.270` vs `Model A = 0.531` vs `Model 0 = 0.217`).
   - **Absolute peptide split:** `Model B` lowers absolute `Abeta40` log-MAE to `0.350` (vs `Model A = 0.486`, `Model 0 = 0.697`), while exposing a `1.56-4.18x` systematic ELISA `Abeta42` excess across all four quantifiable mutants (peak `F386S`: `2.42x` `Abeta40`, `4.18x` `Abeta42`, stalled `Abeta43 = 140.9 nM`).

2. **TDP-43 Cryptic-Splicing and Axonal Transport Hysteresis Bridge (`STMN2` / `UNC13A`) `[OBSERVED DATA + CONDITIONAL MATH + EXPLORATORY SIMULATION]`**
   - Structural audit of `7PY2` (`TDP-43` fibril, 3-layer slab) against UniProt `Q13148`: zero sequence mismatches across residues `282-360`, axial CA spacing `4.874 +/- 0.023 A`.
   - Ensembl GRCh38 verification confirmed both cryptic-exon risk loci inside `UNC13A` (`rs12608932` at `19:17641880-17641880`, MAF `0.435`; `rs12973192` at `19:17642430-17642430`, MAF `0.278`, 550 bp apart).
   - Across a 500-draw `+/-35%` Monte Carlo ensemble, `95.2%` of `H2_B` hysteresis trajectories remain locked below 70% of baseline `L_crit` at year 12 despite 100% tau clearance at year 6 (median `16.6 mm` `[5-95%: 9.5-41.6]` vs `STMN2`-rescued `57.5 mm`).
   - In `GSE138852` entorhinal neurons (`13214` nuclei; `3` AD vs `3` Ctrl 2-donor pools), `STMN2` drops after both pan-synaptic residualization and 3-vs-3 pool pseudobulk (`resid_pb_d = -4.11`, `p = 0.0156`), whereas `UNC13A` is near-null on 3'-biased snRNA-seq (`d_sc = -0.063`, `pb_p = 0.5155`).
   - In bulk donor-aggregated cohorts, `GSE48350` (`137` inferred donors from `253` samples) retains pan-synaptic-residualized `UNC13A` (`donor_resid_d = -0.59`, `p = 0.0007`), whereas `GSE5281` (`36` inferred donors from `161` samples) attenuates strongly after residualization (`STMN2 r_syn = 0.941`, `donor_resid_p = 0.1066`).
   - Partial-identification bounds on CLARITY AD (`27.1%` unstratified slowing) at 45% latent TDP-43 prevalence place cryptic-negative slowing in `[37.0%, 49.3%]` assuming cryptic-positive slowing lies in `[0%, 15%]`.

3. **Oligodendrocyte Myelin-Iron-Cholesterol Turnover Triad `[OBSERVED DATA + EXPLORATORY SIMULATION]`**
   - In a 500-draw `+/-35%` mass-conserved ODE ensemble, combined triad intervention exceeds every single-arm intervention in `100.0%` of draws (year-30 intact myelin median `0.65` `[5-95%: 0.54-0.76]` vs untreated `0.40`).
   - In `GSE138852` entorhinal cortex, oligodendrocytes exhibit the highest heavy-ferritin `FTH1` expression (`3.157` vs neurons `1.672` log1p CP10K), pool-surviving myelin reductions (`PLP1 pb_d = -2.58`, `p = 0.0364`; `MOBP pb_d = -2.83`, `p = 0.0262`), and microglial `ACSL1` elevation (`pb_d = +4.44`, `p = 0.0056`).
   - Donor-level `GPX4` drops in both bulk cohorts (`GSE5281 donor_d = -2.08`, `p = 3.33e-05`; `GSE48350 donor_d = -0.67`, `p = 9.72e-05`), whereas `ACSL4` does not replicate in `GSE48350` (`d = 0.00`).
   - In `GSE48350` healthy controls (`n = 57` donors, ages 20-99), `ldam_efflux_5gene` correlates with age beyond 1,000 random matched gene sets (`rho = +0.525`, `p_perm = 0.046`), whereas `iron_ferritin_4gene` is borderline (`rho = +0.508`, `p_perm = 0.082`) and `myelin_6gene` mRNA is null (`rho = +0.014`).
   - In `DLBS` (`ds004856`) strictly `Abeta-` adults (`n = 236`), age correlates with lower `CortWMVol/TIV` (`rho = -0.345`, `p = 5.50e-08`) and higher `log10(WMH/TIV)` (`rho = +0.612`, `p = 1.31e-25`). On the `LetNumSeqTot5` Wave 3 holdout (`n_test = 34`), simple `M1 (last score + age)` (`R^2 = 0.514`) exceeds the cascade model `M3` (`R^2 = 0.485`); raw carry-forward `M0` is `0.350`. In `ENIGMA HCP` (`n = 68`), structural strength predicts functional degree beyond coarse anatomical lobes (partial `rho = +0.534`, `Delta R^2 = +0.197`).

## Deliverables
- [Manuscript PDF](paper/tdp43_myelin_iron_gsecretase_identifiability.pdf) · [LaTeX](paper/tdp43_myelin_iron_gsecretase_identifiability.tex) · [Summary](paper/SUMMARY.md)
- [Offline Interactive Explorer](interactive/tdp43_myelin_gsecretase_lab.html) (zero CDNs)
- [Pre-Analysis Protocol](PROTOCOL.md) · [Design Decisions](DESIGN_DECISIONS.md)
- Figures: `figures/M1_gsecretase_out_of_assay.{svg,pdf}`, `figures/M2_tdp43_cryptic_axon_bridge.{svg,pdf}`, `figures/M3_myelin_iron_ferroptosis_triad.{svg,pdf}`, `figures/M4_integrated_synthesis.{svg,pdf}`

## Reproduce
```bash
chmod +x run.sh
./run.sh
```
