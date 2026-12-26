# Multi-state 3D biophysics, incomplete penetrance, and identical-twin bifurcation in inherited cardiac disease

[Bio Works](../../../../README.md#study-index)　✦　[Visual walkthrough](#visual-walkthrough)　✦　[Replaying the checks](#replaying-the-checks)　✦　[Credit and reuse](#credit-and-reuse)

**Pomirleanu Vlad-Andrei** · December 2026 · draft

**[Research paper · 37 pages (PDF)](paper/main.pdf)** · [LaTeX source](paper/main.tex) · [Lean 4 proofs](formal/CardiacBiophysicsTheorems.lean) · [Scripts](scripts/) · [Audit logs](audit/) · [SHA-256 manifest](SHA256SUMS.txt)

---

**Across the primary genes tested for inherited cardiomyopathies and cardiac channelopathies, more than three in four distinct missense variants recorded in ClinVar carry an uncertain or conflicting interpretation (8,542 strict VUS and 1,276 conflicting out of 11,093 verified core-7 missense records).** Even when a variant is known to cause disease, two relatives---and occasionally monozygotic twins sharing identical germline DNA---can experience opposite clinical fates.

This study examines both questions across **64,019 ClinVar GRCh38 records** in eight primary cardiac genes (*MYH7*, *MYBPC3*, *SCN5A*, *LMNA*, *PKP2*, *TNNI3*, *TNNT2*, and *TTN*), an **archived January 2021 ClinVar snapshot for prospective temporal validation**, **21 experimental cryo-EM and X-ray protein complexes**, **7 AlphaFold models**, **807,162 gnomAD v4.1 individuals**, **1,450 *SCN5A* patch-clamp variants**, the **2,730-patient SHaRe hypertrophic cardiomyopathy registry**, **192 phenotyped healthy cardiac MRI volunteers**, **GTEx v10 left-ventricle expression and cis-eQTLs**, **ENCODE regulatory elements**, and **Open Targets fine-mapped modifiers**.

Ten mathematical theorems (20 statements) are machine-checked in Lean 4 with zero placeholders. Seven rounds of adversarial stress testing (23 attacks) were executed across the study; every excluded model, replaced experimental design, and retracted claim is documented transparently in Section 13 of the [paper](paper/main.pdf).

## Key findings at a glance

| Question | Core result | Independent verification |
| :--- | :--- | :--- |
| Why do sequence predictors fail to separate opposite heart diseases in the same gene? | Uniform monomeric destabilization cancels out of two-state Boltzmann equilibria (Theorems 2--3). Zero-parameter 3D multi-state physics separates *MYH7* HCM vs.\ DCM (**AUROC 0.770** vs.\ AlphaMissense 0.458) and *SCN5A* LQT3 vs.\ Brugada (**AUROC 0.917** vs.\ 0.447). | Real wet-lab patch-clamp ($n=273$ Peak $I_{\mathrm{Na}}$ **0.796** vs.\ 0.691) and **429 unseen patients** (**0.675** vs.\ 0.324 inverted). |
| Why did protein-only models miss pathogenic *MYBPC3* variants? | **27.8% (10/36)** of pathogenic *MYBPC3* "missense" variants sit at the 0 bp exon-end donor guanine and disrupt RNA splicing rather than protein folding (Theorem 5A). Adding exon-boundary splicing raises *MYBPC3* within-gene AUROC by **+0.168** (0.705 $\to$ 0.873). | Dual-channel LRT $\chi^2 = 36.14$ ($p = 1.42 \times 10^{-8}$) controlling AlphaMissense + REVEL + ESM-1b + gene; 0/132 benign false positives on GRCh38 $\Delta R_i \ge 2.0$ bits. |
| Does the classifier survive zero-circularity and prospective temporal validation? | Removing all gnomAD frequency features retains **AUROC 0.953** on ClinVar $\ge 2\star$ (no BS1 controls; vs.\ AlphaMissense 0.932) and **0.829** on Expert Panel (vs.\ 0.786). Frozen strictly on **January 2021 ClinVar**, Mode 1 (+PM5) predicts 2021$\to$2026 reclassified VUS/conflicting at **100.0% PPV (58/58; 95% CI 93.8--100%)** and all post-2021 new classifications at **100.0% PPV (257/257; 60.6% coverage)**. | Zero training/test overlap (Audit #20); frequency-free temporal AUROC **0.948** vs.\ AlphaMissense 0.904 and REVEL 0.864. |
| How much of the 9,818 uncertain/conflicting cohort reaches high computational confidence? | Calibrated Bayesian evidence (Theorems 4, 10A) classifies **33.7% (3,304/9,818)** at **99.8% Mode 2 OOF PPV** (31.1% of 8,542 strict VUS; 50.9% of 1,276 conflicting), narrowing residual uncertain variants from **71.4% down to 20.8% (2,044 variants)**. | **31-fold lower positive prediction rate** in 192 healthy cardiac MRI volunteers (**1/192** vs.\ AlphaMissense 31/192), persisting at matched coverage (**9.0$\times$**), matched sensitivity (**3.0$\times$**), and 100% coverage (**3.9$\times$**). |
| Why do global allele filters fail non-European patients? | Global pooling dilutes population-enriched benign variants (Theorem 1B): **199 of 246 (80.9%)** BS1 rescues are missed by global AF, and **97.5%** occur in non-European ancestries. Zero-count uncertainty is **33.2$\times$ wider** in African than European ancestry. | Live 51-variant biobank audit (Japan TogoVar, Ensembl/dbSNP, GGVP) exposed a multiallelic rsID pooling hazard (2/2 naive upgrades retracted; 9/51 replicated, 0/51 BS1 in open public APIs). |
| Why do relatives and identical twins with the exact same mutation diverge? | In calibrated cohort variance decomposition, the primary mutation accounts for 15.5%--24.0% of population liability variance (Theorem 6); polygenic modifiers (*BAG3* opposite-sign HCM/DCM pleiotropy, *PLN*, *NOS1AP*, *SCN10A* enhancer) interact super-additively (Theorem 8B). Theoretical ODE/SDE models show slow bursting amplifies neighbor stress **10.6$\times$** (Theorem 7), bistable remodeling yields bimodal states (**Sarle BC 0.854** vs.\ Gaussian 0.333; Theorem 10B), and identical 25-year therapy shows a **+71.4 pp pure hysteresis irreversibility gap**. | GTEx v10 vs.\ v8 concordance $r = 0.9994$; topological EAD cliff ($0 + 0 \to 1$); matched monostable linear control shows **0.0 pp** hysteresis gap (Audit #22). |
| What sits inside the remaining 20.8% (2,044) residual uncertain cohort? | Cellular microenvironment mapping assigns **100%** into seven candidate mechanistic strata (coiled-coil heptad seams, site-specific PTM/trafficking motifs, 703 stress-routed / 343 simulated stress-collapse variants, flexible loops, sub-threshold splicing, ancestry starvation), projecting **56.4%--86.8%** wet-lab savings conditional on assay yield (Theorem 9). | Coiled-coil seam ClinVar $\mathrm{OR} = \infty$ ($p = 4.3 \times 10^{-3}$) and partial gnomAD selection $p = 7.19 \times 10^{-7}$ controlling AlphaMissense + REVEL + gene. |

---

## Visual walkthrough

Every figure below is rendered directly from the verified study tables and JSON outputs (dark theme for GitHub viewing; matching light-theme 300-DPI figures are embedded in the [compiled PDF](paper/main.pdf) and stored under [`figures/light/`](figures/light/)).

### 1. The bi-phenotypic blind spot (Theorems 2 and 3)

![Figure 1: Bi-phenotypic blind spot of sequence-only predictors versus multi-state 3D structural physics](figures/dark/Fig1_biphenotypic_blindspot.png)

**What this shows:** Sequence conservation models know that a position is important, so they cannot distinguish a mutation that jams a molecular switch *open* from one that breaks it *shut*. In **a--b**, zero-parameter 3D geometry separates hypercontractile *MYH7* HCM (surface SRX interacting-heads interface, median $3.2\,\text{\AA}$) from hypocontractile DCM (buried catalytic core, median $11.1\,\text{\AA}$) at AUROC 0.770 ($p=10^{-4}$), whereas AlphaMissense, REVEL, and ESM-1b sit near 0.50 (coin flip). In **c--d**, 3D proximity to the $\mathrm{Na_v1.5}$ IFM inactivation latch versus the DEKA selectivity filter separates *SCN5A* LQT3 (gain-of-function) from Brugada syndrome (loss-of-function) at AUROC 0.917.

---

### 2. Dual-channel exon-boundary splicing and adversarial stress controls (Theorem 5)

![Figure 2: Multi-gene spatial-block benchmarks, MYBPC3 exon-boundary splicing, and 1D decoy control](figures/dark/Fig2_multigene_benchmarks_and_splicing.png)

**What this shows:** Evaluating strictly across held-out 50-residue structural blocks (**a**), adding exon-boundary splicing physics raises *MYBPC3* within-gene AUROC by **+0.168** (0.705 to 0.873). Panel **b** shows that pure 3D structural physics (zero sequence features, AUROC 0.868) outperforms a matched 1D residue-position plus chemistry decoy (0.602) by +0.266 and maintains gains across ClinVar $\ge 2\star$, ClinGen Expert Panel, and rare-benign cohorts. Panel **c** exposes the underlying biology: 27.8% (10/36) of pathogenic *MYBPC3* missense variants---including iconic founder variants p.Glu542Gln and p.Glu258Lys---sit at the 0 bp exon end and disrupt RNA splicing while appearing harmless to protein-only predictors.

---

### 3. Ancestry dilution equity and label-free natural selection (Theorem 1)

![Figure 3: Ancestry dilution rescues, gnomAD sample-size asymmetry, and purifying selection in 8,542 unlabeled VUS](figures/dark/Fig3_ancestry_dilution_and_selection.png)

**What this shows:** Filtering by a single global allele frequency hides population-specific benign variants behind European sample dominance. In **a**, **199 of 246 (80.9%)** benign BS1 rescues are missed by global AF, and **97.5%** occur in non-European ancestries (South Asian, African, East Asian, and Admixed American). Panel **b** quantifies the remaining equity bottleneck: because gnomAD v4.1 samples far fewer African chromosomes, observing zero alleles ($\mathrm{AC}=0$) carries a **33.2-fold wider** penetrance upper bound in African than in European ancestry. Panel **c** provides a completely label-free biological check: across 8,542 unlabeled ClinVar VUSs, pure 3D biophysics strongly predicts human purifying selection in gnomAD ($\rho = -0.197$, $p = 4\times 10^{-75}$; partial $p = 9.1\times 10^{-9}$ controlling AlphaMissense and REVEL).

---

### 4. Bayesian ACMG calibration and physical mechanism attribution (Theorem 4)

![Figure 4: Spatial-block out-of-fold ACMG Bayesian calibration and mechanistic breakdown of pathogenic candidates](figures/dark/Fig4_acmg_calibration_and_vus_rescue.png)

**What this shows:** To avoid double-counting correlated evidence, likelihood ratios are calibrated strictly out-of-fold across 50-residue blocks (**a**: Brier score 0.081, ECE 0.028, cleanly supporting $-4$ to $+2$ ACMG points). Panel **b** shows the Phase 1 high-precision tier breakdown across all seven core genes (2,808/9,818 variants), while panel **c** attributes physical disease mechanisms---SRX-IHM lock disruption, motor core transduction, $\mathrm{Na_v1.5}$ inactivation gate vs.\ pore collapse, hydrophobic core misfolding, and cryptic exon-end splicing---to 1,745 high-confidence pathogenic VUS candidates.

---

### 5. Multiscale cellular ODE simulators and independent external cohorts

![Figure 5: Real patch-clamp validation, MYH7 cross-bridge ODE, external cohorts, and 192 healthy MRI volunteers](figures/dark/Fig5_multiscale_simulators_and_external.png)

**What this shows:** Independent external tests with zero overlapping training labels confirm that 3D physics captures real cellular physiology and hospital outcomes. In **a**, 3D $\mathrm{Na_v1.5}$ physics beats AlphaMissense on real wet-lab patch-clamp peak current collapse (0.796 vs.\ 0.691), persistent late current gain (0.732 vs.\ 0.702), and **429 unseen non-ClinVar-P/LP patients** (0.675 vs.\ 0.324 inverted). In **b**, a zero-parameter 3-state sarcomere cross-bridge ODE separates hypercontractile *MYH7* HCM (median 148.9% WT force) from hypocontractile DCM (12.0% WT, $p=5.2\times 10^{-4}$). Panel **c** confirms generalization to the CardioBoost holdout (AUROC 0.943, 100% NPV) and 331 unseen SHaRe HCM VUSs ($r = 0.490$, $p = 2\times 10^{-21}$). Panel **d** shows a **31-fold lower positive prediction rate** among 192 healthy cardiac MRI volunteers (1/192 = 0.52% vs.\ 31/192 = 16.1%).

---

### 6. Five-stratum decomposition of uncertain variants and penetrance spread (Theorem 6)

![Figure 6: Five-stratum Bayesian decomposition of uncertain variants, Theorem 6 variance decomposition, and 10,000-carrier penetrance curves](figures/dark/Fig6_bayesian_vus_anatomy_and_penetrance.png)

**What this shows:** Integrating calibrated Bayesian evidence, GRCh38 splicing, and ancestry $\FAF$ yields high-confidence computational classifications for **33.3% (3,270/9,818)** in baseline Mode 2 (**33.7% / 3,304** with orthogonal `PM5`) (**a**), triages another 45.9% into leaning pathogenic (17.8%) and leaning benign (28.1%), and isolates **20.8% (2,044) residual uncertain variants**. Panel **b** illustrates calibrated carrier liability variance decomposition (Theorem 6): the primary mutation accounts for 15.5%--24.0% of population liability variance, polygenic background adds 17.5%--18.0%, and clinical/environmental factors add 20.5%--25.5%. Consequently (**c**), age-60 disease probability for the *exact same* mutation spans 15.0%--97.6% for *MYH7* p.Arg403Pro (6.5$\times$) and 0.1%--20.4% for *SCN5A* p.Arg225Trp (205$\times$) depending on polygenic background.

---

### 7. Dual genomic cis-eQTL architecture, causal modifiers, and nonlinear epistasis

![Figure 7: GTEx v10 cis-eQTL architecture, Open Targets L2G modifiers, EAD epistasis phase diagram, and multi-hit synergy](figures/dark/Fig7_genetic_modifiers_and_epistasis.png)

**What this shows:** Human left-ventricle multi-omics (**a**) uncovers two opposite regulatory regimes: *SCN5A* (36 TPM, 25 LV cis-eQTLs in the *SCN10A* enhancer, while *SCN10A* itself is only 0.04 TPM) and *LMNA* (48 TPM, 2 eQTLs) are cis-dosage-tunable, whereas sarcomere force genes (*MYH7*, *MYBPC3*, *TNNI3*, *TNNT2*; 1,364--4,527 TPM) have zero LV cis-eQTLs and are buffered by 53--56 ENCODE super-enhancers. Panel **b** highlights fine-mapped causal modifiers from Open Targets, led by ***BAG3* (L2G 0.991)** with exact opposite-sign pleiotropy (protective in DCM, risk-increasing in HCM). Panels **c--d** prove nonlinear biophysical epistasis (Theorem 8B): neither mild *SCN5A* late current nor common $I_{\mathrm{Kr}}$ reduction causes arrhythmias alone, yet together they cross a lethal early afterdepolarization cliff ($0 + 0 \to 1$), while *MYH7* + *PLN* boosts diastolic stiffness to 255% WT (+30% super-additive excess) and *SCN5A* + cis-eQTL + $39.5^\circ\text{C}$ fever collapses upstroke to 43% WT.

---

### 8. Why identical twins diverge and why early preventive therapy works 3.2$\times$ better (Theorems 7 and 8)

![Figure 8: Transcriptional bursting shear, bistable saddle-node curve, identical-twin trajectories, and therapeutic hysteresis](figures/dark/Fig8_identical_twin_discordance_and_bifurcation.png)

**What this shows:** Even when two monozygotic twins share 100% identical germline DNA and polygenic risk, two physical mechanisms split their fates. First (**a**, Theorem 7), stochastic two-allele transcriptional bursting creates uneven mutant protein across neighboring cardiomyocytes; slow epigenetic bursting amplifies cell-to-cell mechanical shear **10.6-fold** ($3.23\% \to 34.15\%$). Second (**b**, Theorem 8A), positive fibrotic feedback creates a bistable saddle-node tipping point ($[\mu_{\mathrm{SN1}}, \mu_{\mathrm{SN2}}] = [0.1756, 0.3152]$) where one identical drive $\mu$ supports both a healthy compensated state ($x_1$) and a severe fibrotic state ($x_3$). Panel **c** tracks two genetically identical twins at $\mu = 0.275$ locking into opposite lifelong trajectories, yielding **49.5% twin discordance** (**d**) and a **3.2-fold therapeutic hysteresis window** (18.4% severe disease with early age-20 myosin inhibition vs.\ 58.4% when started after tipping at age 55).

---

### 9. Dissecting the 2,044-variant residual core and projected wet-lab routing (Theorem 9)

![Figure 9: Complete 7-origin dissection of the 2,044 residual uncertain core, coiled-coil validation, stress chamber, and assay routing economics](figures/dark/Fig9_indeterminate_core_habitat_and_routing.png)

**What this shows:** Rather than treating the remaining 20.8% (2,044 residual uncertain variants) as an undifferentiated black box, cellular microenvironment modeling assigns 100% into seven candidate physical strata (**a**). Panel **b** validates newly modeled structure physics on independent real data: coiled-coil heptad seam disruption in *MYH7*/*LMNA*/*TNNT2* rods hits 30.7% of ClinVar P/LP vs.\ 0.0% of B/LB ($\mathrm{OR} = \infty$, $p = 4.3\times 10^{-3}$) and survives partial gnomAD purifying selection ($p = 7.2\times 10^{-7}$) controlling AlphaMissense, REVEL, and gene identity. Panel **c** shows the in-silico stress chamber: 46.0% (194/422) of indeterminate *SCN5A* variants look safe at $37^\circ\text{C}$ yet collapse under $39.5^\circ\text{C}$ fever plus cis-eQTL stress (Theorem 9B). Routing each variant to its candidate mechanism-matched assay (**d**, Theorem 9A) projects experimental costs from USD 3.37M to USD 0.45M (**86.8% projected savings**; **56.4%--84.2%** under conservative cost sensitivity with a 20% re-assay penalty, conditional on assay yield).

---

### 10. Non-circular ablations, frozen 2021$\to$2026 temporal validation, matched volunteer audit, and equal-duration hysteresis (Theorem 10)

![Figure 10: Non-circular AUROC ablations, frozen 2021-to-2026 ClinVar temporal validation, matched-coverage volunteer audit, and equal-duration 25-year hysteresis isolation](figures/dark/Fig10_v2_temporal_noncircular_and_hysteresis.png)

**What this shows:** Four independent stress-tests reinforce the entire study without wet-lab expenditure. In **A**, removing all gnomAD population frequency inputs confirms non-circular discrimination above AlphaMissense across ClinVar Expert Panel (0.829 vs.\ 0.786), ClinVar $\ge 2\star$ with zero BS1 controls (0.953 vs.\ 0.932), and prospective 2021$\to$2026 temporal cohorts (0.948 vs.\ 0.904). In **B**, freezing the model strictly on January 2021 ClinVar labels yields **100.0% prospective PPV** on reclassified 2021 VUS/conflicting variants (52/52 Mode 1; **58/58** with orthogonal `PM5`) and all post-2021 newly classified variants (**257/257**, 60.6% coverage). In **C**, the lower positive prediction rate in 192 healthy cardiac MRI volunteers persists across raw (**31$\times$**), matched-coverage (**9.0$\times$**), matched-sensitivity (**3.0$\times$**), and 100\%-coverage (**3.9$\times$**) operating points. In **D**, holding active therapy duration strictly identical (25 years, ages 45$\to$70) isolates a **+71.4 percentage point pure hysteresis irreversibility gap** (0.2% severe pre-bifurcation vs.\ 71.6% post-bifurcation), compared with **0.0 pp** in a matched monostable linear control.

---

## Adversarial validation (what broke, what was excluded, and how it was fixed)

Every phase of this project underwent structured adversarial stress testing (7 rounds, 23 distinct attacks). Major failures that were caught and permanently excluded or replaced include:
- **Pooled gradient-boosted trees (Round 1):** Memorized gene base rates and dropped $-0.042$ AUROC in leave-one-gene-out testing. *Excluded* and replaced with within-gene standardization plus 3-parameter orthogonal stacking (Theorem 5B).
- **Naive benign `AC = 2..14` scoring (Round 4):** Produced 56% Likely Benign NPV. *Excluded* and anchored strictly to $\ge 0.30\times$BS1 plus dual-channel negative concordance, reducing healthy MRI volunteer positive calls 31-fold to 0.52% (1/192).
- **Unphysical bistable ground state $\mu_{\mathrm{SN1}} < 0$ (Round 5):** Allowed a benign heart to remain fibrotic. *Excluded* and recalibrated to $\mu_{\mathrm{SN1}} = 0.1756 > 0$ (0.0% benign severe disease across a 2.4$\times$ noise sweep).
- **Broad 100-residue PTM/motif windows (Round 6):** Failed ClinVar enrichment ($\mathrm{OR} = 1.05$, $p = 1.00$). *Excluded* and replaced with site-specific UniProt PTM/kinase/mutagenesis coordinates ($\mathrm{OR} = 2.44$, 88 hits).
- **Stopped 15-year pulse & duration-confounded therapy test (Round 7, Audit \#22):** Stopping a 15-year early pulse left 45 untreated years (82.9% severe by age 80). *Replaced* with an equal-duration 25-year state-stratified protocol (ages 45$\to$70), isolating a $+71.4$ pp pure hysteresis irreversibility gap versus $0.0$ pp in a monostable linear control.
- **Multiallelic rsID contamination trap (Round 6, Audit \#19):** Abbreviated dbSNP queries initially upgraded two non-European variants (`rs199473110` and `rs727503242`). Strict exact-allele verification proved both counts belonged to alternative alleles at the same rsID. *Both upgrades were retracted*, establishing 9/51 exact-allele replications and 0/51 BS1 rescues in open public APIs.

---

## Replaying the checks

Start inside `studies/cardiovascular-science/cardiac-genetics-biophysics/cardiac-vus-biophysics/`.

### 1. Verify all 10 mathematical theorems (20 statements) in Lean 4
```sh
elan run leanprover/lean4:v4.36.0 lean formal/CardiacBiophysicsTheorems.lean
```
Exits with status `0`, zero warnings, zero `sorry`, and zero custom axioms.

### 2. Regenerate all 10 light- and dark-theme figures and v2 validation audits
```sh
python3 -m venv .venv
.venv/bin/python -m pip install numpy scipy pandas scikit-learn statsmodels matplotlib
.venv/bin/python scripts/21_make_deepmind_light_dark_figures.py --root . --out figures
.venv/bin/python scripts/22_v2_major_revision_engine.py
.venv/bin/python scripts/23_v2_hostile_audit_and_hysteresis_fix.py
.venv/bin/python scripts/24_make_fig10_v2_temporal_and_hysteresis.py
```

### 3. Verify cryptographic SHA-256 integrity of all committed files
```sh
shasum -a 256 -c SHA256SUMS.txt
```

### 4. Recompile the 34-page research paper PDF from LaTeX source
```sh
(cd paper && tectonic main.tex)
```

Full end-to-end data download URLs, PDB/AlphaFold accessions, and script order (`scripts/01` through `scripts/21`) are documented in Section 14 of [paper/main.pdf](paper/main.pdf).

---

## Limits and open questions

- **Not a standalone clinical diagnostic tool:** Computational and population evidence supplies calibrated ACMG/ClinGen criteria that must be integrated by a clinical geneticist with ECG, echocardiography, cardiac MRI, and family pedigree data.
- **Irreducible identical-twin timing noise:** Germline DNA alone cannot predict *which* monozygotic twin crosses the bistable threshold first (Theorems 6--8); longitudinal cardiac MRI and trigger monitoring remain necessary.
- **Public non-European biobank gap:** Open public non-European cohorts remain too small to close the 33.2-fold African zero-count uncertainty gap without expanded open-access allele frequency resources.
- **Not peer reviewed:** This draft has not yet undergone journal peer review.

---

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)
