# Living-human clinical and volume tests

**[INFERRED PHYSICAL BOUND] Takeaway — A smaller brain scan can coexist with slower clinical decline. Neither the scan nor a rebound in test scores can tell us how many individual synapses survived.**

[INFERRED PHYSICAL BOUND] Run `python clinical/run.py` from the lab root to regenerate the tables from the [frozen extracts](data/). [Six tests](test_clinical.py) check units, sources, sham responses, missing data and mathematical consistency. The [registry reader](fetch_registry.py) optionally refreshes 19 arm-level records from three ClinicalTrials.gov studies over HTTPS. All other inputs are transcriptions or graph readings from the sources below. CLARITY CDR-SB values were imported from the earlier trial audit and checked against the FDA review.

## Which hypotheses survived?

| Evidence | Decision | What would distinguish the mechanisms? |
|---|---|---|
| [IN-SILICO SIMULATION] | The CLARITY week 27 gap is compatible with either a proportional or a slower time course. An instant full-size benefit misses three early intervals. | Serial free amyloid, soluble tau and function linked within people. |
| [IN-SILICO SIMULATION] | Carrying 27.1% slowing to every antibody misses ENGAGE and both GRADUATE trial intervals. | Match central exposure, stage, adverse effects and the species being bound. |
| [INFERRED PHYSICAL BOUND] | A persistent cost alone misses the observed short-term change in RBANS after umibecestat cessation under an equal-background assumption. | Matched follow-up, practice controls and linked structural and synaptic measures. |
| [INFERRED PHYSICAL BOUND] | Equating target engagement with clinical benefit fails. | Quantify engagement of the injury-causing compartment separately from the assay signal. |
| [INFERRED PHYSICAL BOUND] | Even exact additive volume accounting does not uniquely separate tissue loss and fluid or glial changes. | Calibrated regional imaging of water and tissue, inflammation and synaptic markers, with ARIA timing. |

## A shared observation equation

[IN-SILICO SIMULATION] Let benefit be positive on each outcome's own scale. For a decline endpoint, write the advantage as a rapid functional change plus placebo worsening times the preventable share times the intercepted fraction, minus a reversible or persistent cost. In [run.py](run.py), `advantage` combines interception by two mechanisms as `1 − (1 − a)(1 − e b)`. Here a is the first intercepted fraction, e the second assay response and b the unknown transmission to the pathogenic compartment. The product assumes independent opportunities to prevent the same downstream injury. Zero accessibility makes a large assay shift clinically silent. A shared equation provides a consistency test. It supplies no calibrated human molecular conversion.

[OBSERVED HUMAN TRIAL] [CLARITY](data/clarity.csv) placebo-minus-treated CDR-SB gaps were 0.067, 0.172, 0.228, 0.366, 0.390 and 0.451 at weeks 13 through 79. Both groups declined. The week 27 interval was 0.049–0.294. The [donanemab](data/cognition.csv) week 76 CDR-SB contrasts were 0.70 overall and 0.67 in the low/medium tau group, reported as 28.9% and 36.0%. The primary iADRS rates were 22.3% and 35.1%. Published contrasts take precedence over subtraction of rounded means.

[IN-SILICO SIMULATION] Set the proportional coefficient to 0.451/1.663 at the last CLARITY visit. Week 27 predicts 0.170 using only the placebo trajectory and this coefficient. Multiplying that trajectory by a delayed shape proportional to t/(208+t), normalized to one at week 79, gives 0.071. Time is in weeks. This shape borrows the two-year prior burden convention and **rescales** it to the final outcome. It is not a physical maximum for aggregate tau. Both shapes lie inside every marginal interval. Applying the same proportional coefficient externally predicts 0.656 for combined donanemab versus 0.70 observed, but 0.423 for ENGAGE versus −0.03 and 0.990/0.816 for GRADUATE versus 0.31/0.19. [All predictions](results/clinical_bridge.csv).

[INFERRED PHYSICAL BOUND] A three-column matrix contains proportional, delayed and immediate constant shapes, each with last value one. For endpoint shares x and inverse final amplitude s, the constraints are lo × s ≤ matrix × x ≤ hi × s, x ≥ 0 and sum(x) = 1. [Linear programming](results/mixture_limits.csv) permits an instantaneous constant component of **0–34.6%** of final benefit with the final mean fixed and **0–71.6%** if that mean ranges over its interval. Either of the other components can occupy 0–100%. The result applies to this shape family and pointwise interval box. It is neither joint inference nor a bound on all fast biology.

[IN-SILICO SIMULATION] [Sensitivity runs](results/mixture_sweep.csv) sample 40,000 Dirichlet(1,1,1) mixtures per anchor condition with seed 84217 and uniform endpoint variation in the second condition. Acceptance counts reflect the chosen sampling distribution. Study arms, visits and overlapping populations are correlated, and cross-study tests ignore calibration uncertainty.

## Withdrawal and target engagement

[OBSERVED HUMAN TRIAL] In the pooled Generation studies, [RBANS](data/washout.csv) mean changes at week 13 were +0.4 with umibecestat and +2.9 with placebo. Relative impairment can occur when both groups improve. The last-on versus last-off contrasts were −2.8 and −0.5 points, with different analysis samples. Median time between visits was 3.5 months, IQR 2.8–5.6. For participants with paired assessments the mean within-person changes were +0.9 and −1.4 points, respectively (364 and 241). Atabecestat also showed a month-three RBANS deficit with evidence of recovery after withdrawal. In APECS, week 104 CDR-SB worsened by 2.02 in the higher verubecestat arm versus 1.58 on placebo. EPOCH found no convincing week 78 ADAS-Cog11 benefit. These populations, timings and scales differ.

[INFERRED PHYSICAL BOUND] The difference in within-person RBANS changes was +2.30, with approximate unadjusted 95% Welch interval +0.94 to +3.66, using the reported change SDs and group sizes. Attrition, retesting and disease stage remain alternatives. [Intervals](results/rbans.csv).

[IN-SILICO SIMULATION] Under an equal-background approximation, a cost initially 2.8 falling to 0.5 after 3.5 months gives a 1.41-month apparent half-time if entirely reversible. With reversible share f, remaining cost is 2.8 × (1−f + f exp(−t/τ)). Different f and τ give the same post-treatment gap. No individual trajectory or rate of synapse restoration was fitted. [Equivalent examples](results/washout_equivalent.csv) · [Sham and persistence checks](results/washout_sweep.csv).

[OBSERVED HUMAN TRIAL] [TANGO](data/tau.csv) found a 92.6% fall from baseline in **unbound N-terminal CSF tau** versus 8.8% with placebo at week 76. Week 78 CDR-SB changes in the corresponding arm and placebo were both 1.85. TOGETHER reported 33–58% slower **tau PET accumulation** across regions and arms, with week 80 CDR-SB changes of 1.85 and 2.15 versus 1.81 on placebo. The primary endpoint missed despite a secondary ADAS-Cog14 signal. AuTonomy conference data showed free CSF p-tau217 reductions of 89.8% and 92.2% from baseline at week 104, with only 5 and 10 samples at that visit. The primary iADRS-MCI and secondary CDR-SB tests missed. A CSF assay decline differs from removal of pre-existing tau aggregates.

[IN-SILICO SIMULATION] [Tau transfer scenarios](results/tau_transfer.csv) multiply the reported signal by the causal share and accessible fraction on a unit decline scale. They deliberately challenge the identity map and do not equate within-arm CSF reductions with placebo-adjusted PET changes. Zero access and zero pathway contribution remain indistinguishable in clinical summaries.

## What does MRI actually constrain?

[OBSERVED HUMAN TRIAL] Each value below is excess whole-brain loss versus placebo. Positive values indicate more shrinkage. Only lecanemab, gantenerumab and verubecestat have multiple fixed-visit contrasts in the [main extract](data/volume.csv). Umibecestat also has on/off summaries and separate [registry visits](data/registry_volumes.csv). Units differ by study.

| [OBSERVED HUMAN TRIAL] Study | Selected observations | Source qualification |
|---|---|---|
| CLARITY | About 2.0 and 3.0 mL at 6 and 12 months. 4.077 mL (3.030–5.123) at week 79. | Early means read from graph, final adjusted FDA contrast. Hippocampal loss was 0.019 mL smaller at week 79. |
| TRAILBLAZER-ALZ 2 | 6.66 mL (5.56–7.76) at week 76. | Registered adjusted whole-brain contrast. Hippocampal loss 0.02 mL smaller. |
| ENGAGE and EMERGE | Approximately 1 mL at week 78 in ENGAGE. No detectable whole-brain difference reported in EMERGE. | Secondary review estimate, qualitative null left missing. |
| GRADUATE I / II | Approximately 0/0 points at week 48, 0.3/0.2 at week 104 and 0.32/0.36 at week 116. | Percentage points of baseline volume. Early arm labels rounded to 0.1. |
| EPOCH A / B | 0.4/0.4 points at week 13 and 0.4/0.5 at week 78. | Percentage points of baseline volume. Direct week 78 minus week 13 contrast 0.0 (−0.2 to 0.1) in both arms. |
| GENERATION pooled | 0.48 at week 26, 0.41 last on and 0.23 last off. | **Annualized** percentage points per year. No direct inference of tissue recovery. |

[INFERRED PHYSICAL BOUND] For umibecestat, S5 prints a positive placebo week 26 value inconsistent with the article text. The main article reports −0.52 and both registry series support the negative sign. [Independent recomputation](results/registry_checks.csv) gives excess annualized losses of 0.470 and 0.491 at week 26. The Generation 1 contrast at week 52 is 0.236 annualized. At nominal visit times, cumulative contrasts are thus nearly equal (0.235 vs 0.236 points). Declining annualized rates alone need no return of lost volume. Registry arm sizes and timing differ across visits.

[INFERRED PHYSICAL BOUND] The whole-brain observation is the sum of **signed** excess losses from plaque, interstitial fluid or edema, glia, neuropil and neuronal soma. These are conceptual disjoint volumes. Neurites and synapses share the neuropil term. Ventricular expansion is a separate observation and is not added to parenchymal loss. One total gives rank one with four undetermined directions. With all losses nonnegative the neural fraction can range from zero to one. Allowing one compartment to swell removes that bound absent further constraints. MRI segmentation and hydration can add measurement error.

[IN-SILICO SIMULATION] [Counterexamples](results/volume_witnesses.csv) allocate 10% of each antibody total to plaque and zero to plaque in the BACE examples, then assign 0%, 70%, −15% or 125% to neural tissue. Remaining volume is split 60/40 between fluid and glia and neural volume 85/15 between neuropil and soma. Negative loss means preservation or expansion relative to placebo. Each reproduces the same aggregate. These allocations demonstrate nonidentification by construction. The [sweep](results/volume_sweep.csv) varies neural shares from −25% to 130%, plaque shares 0–20% for antibodies and splits across 0–100%, with 10,000 independent draws per reported total. No allocation is inferred to be safe.

[IN-SILICO SIMULATION] [Time-course tests](results/volume_time_checks.csv) force plateau, linear, quadratic or proportional-to-PET shapes through the last visit and compare earlier values. An early plateau fits EPOCH much better than linear accumulation, but misses early GRADUATE. PET at week 52 is a rough proxy for week 48 there. In a separate [transport test](results/volume_transport.csv), a common mL-per-Centiloid coefficient fixed by lecanemab predicts 5.96 mL for donanemab and 4.28 mL for ENGAGE versus 6.66 and about 1 observed. Centiloids measure PET signal, with no established direct conversion into plaque volume.

## Source key

[OBSERVED HUMAN TRIAL] **L1–L3** · [FDA clinical review, tables 6, 11 and 13, PDF pp. 144–145, 155 and 157](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=157) · [CLARITY conference figure, slide 13](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/AAIC-2023/AAIC-2023-Plenary-Irizarry-biomarker-14July2023-FINAL-v3.pdf?hash=63ce87af-4e61-4c66-bf27-a5aba458147b#page=13) · [PMDA table 52](https://www.pmda.go.jp/files/000267068.pdf#page=73). The graph uses 5 mL ticks and was read to the nearest 0.5 mL per arm. Nominal months were paired with nearby visit weeks. [CLARITY publication](https://pubmed.ncbi.nlm.nih.gov/36449413/).

[OBSERVED HUMAN TRIAL] **D1–D2** · [TRAILBLAZER-ALZ 2, Figure 2 and Supplement 3 eFigure 6](https://pmc.ncbi.nlm.nih.gov/articles/PMC10352931/) · [NCT04437511 results, outcomes 7–8 and 11–13](https://clinicaltrials.gov/study/NCT04437511?tab=results). Registry arm means imply 6.67 mL by rounded subtraction. The posted contrast is 6.66. The review below tabulates a different 6.3 mL approximation.

[OBSERVED HUMAN TRIAL] **A1–A3** · [ENGAGE and EMERGE](https://pubmed.ncbi.nlm.nih.gov/35542991/) · [Belder et al. synthesis](https://pubmed.ncbi.nlm.nih.gov/39304242/) and [accepted manuscript, Table 1](https://eprints.soton.ac.uk/509813/1/THELANCETNEUROLOGY-D-24-00401.pdf#page=35) · [ENGAGE registration](https://clinicaltrials.gov/study/NCT02477800?tab=results) and [EMERGE registration](https://clinicaltrials.gov/study/NCT02484547?tab=results).

[OBSERVED HUMAN TRIAL] **G1–G2** · [Bittner et al., Figures 1 and 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC11848197/) · [GRADUATE clinical outcomes](https://pmc.ncbi.nlm.nih.gov/articles/PMC10794000/).

[OBSERVED HUMAN TRIAL] **V1–V3** · [Verubecestat volume analyses, Tables 2 and 3](https://academic.oup.com/brain/article/143/12/3816/6012787) · [EPOCH](https://pubmed.ncbi.nlm.nih.gov/29719179/) and [registry adjusted contrasts](https://clinicaltrials.gov/study/NCT01739348?tab=results) · [APECS](https://pubmed.ncbi.nlm.nih.gov/30970186/). A and B label the two active arms in ascending order. APECS differences use subtraction of published means.

[OBSERVED HUMAN TRIAL] **U1 and B1** · [Generation pooled analysis, Table 2 and Supplement S5](https://pmc.ncbi.nlm.nih.gov/articles/PMC11567862/) · [Generation 1](https://clinicaltrials.gov/study/NCT02565511?tab=results) and [Generation 2](https://clinicaltrials.gov/study/NCT03131453?tab=results) · [EARLY atabecestat](https://pmc.ncbi.nlm.nih.gov/articles/PMC7816119/). EARLY uses nominal months 3, 6 and 12, coded as weeks 13, 26 and 52.

[OBSERVED HUMAN TRIAL] **T1–T4** · [TANGO](https://pmc.ncbi.nlm.nih.gov/articles/PMC10724064/) · [TOGETHER clinical report](https://www.sciencedirect.com/science/article/pii/S1474442226003571) · [TOGETHER imaging abstract](https://pmc.ncbi.nlm.nih.gov/articles/PMC12739807/) and [sponsor secondary readouts](https://www.ucb.com/sites/default/files/press_files/b0fe0dc65ad9f265.pdf) · [AuTonomy AD/PD 2026 presentation](https://www.jnjmedicalconnect.com/media/attestation/congresses/neuroscience/2026/adpd/results-from-the-phase-2b-auonomytrial-of-anti-p-tau.pdf). Conference findings remain preliminary.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)
