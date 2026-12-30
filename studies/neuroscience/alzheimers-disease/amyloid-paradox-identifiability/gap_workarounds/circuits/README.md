# Can an active test reveal surviving memory?

[INFERRED PHYSICAL BOUND] **We can measure whether the brain responds. We still cannot tell from that response alone which old memories are recoverable.** An acute placebo comparison limits the time available for structural repair. Six months allows changes in disease, attention, behavior, withdrawal and connectivity. Neither design counts the connections that formed.

## What people could still do

[OBSERVED HUMAN TRIAL] The [UK independent subgroup analyses, NICE TA111, pp. 15, 19, 23](https://dementiapartnerships.com/wp-content/uploads/sites/2/nice-ta111.pdf#page=15) used placebo-controlled trials of at least 24 weeks, intention-to-treat analyses and last observation carried forward. The [frozen transcription](data/severity.csv) keeps **99%** intervals and sample sizes. Below, positive ADAS-Cog differences mean less impairment on average than on placebo. A slower decline can generate this difference with nobody improving over their own baseline.

| [OBSERVED HUMAN TRIAL] Drug | MMSE 21+ | MMSE 10–20 | MMSE 10–14 subset |
|---|---:|---:|---:|
| Donepezil | 2.03 | 3.94 for 15–20 only | 3.63 |
| Galantamine | 2.40 | 4.10 | 6.10 |
| Rivastigmine | 1.20 | 3.70 | 5.00 |

[OBSERVED HUMAN TRIAL] For the exact mild 21–26 bracket the [Seltzer trial tabulation](https://www.nice.org.uk/guidance/ta217/documents/alzheimers-disease-donepezil-galantamine-rivastigmine-and-memantine-review-eisai-ltdpfizer-ltd-joint-submission2) gives donepezil advantages of 2.3 ADAS-Cog and 1.8 MMSE at 24 weeks. It is an overlapping check. The broader mild category above cannot be restricted retrospectively.

[INFERRED PHYSICAL BOUND] We formed a participant-weighted donepezil estimate for 10–20 from two disjoint groups (396 and 253). The other two drugs already include 10–14 within 10–20. Using fixed inverse-variance weights within each stratum gives 1.83 (1.39–2.27) at 21+, 3.97 (3.40–4.53) at 10–20 and 5.49 (4.44–6.54) at 10–14. Pooling **within-drug differences** gives +1.98 (1.23–2.72) at 10–20 versus 21+. These estimates use different weights, so the latter differs from subtracting pooled estimates. The sign persists for correlations −0.5 through +0.5. [Estimates](results/effects.csv) · [Drug-level intervals](results/strata.csv).

[IN-SILICO SIMULATION] Fit a common 10–14 to mild ratio r by minimizing Σ(y₁−ry₀)²/(s₁²+r²s₀²) across drugs. The [grid](results/shape.csv) minimizes at 2.75 with a 3.84-unit profile range 2.03–3.80. This challenges an exact plateau or collapse **on this score**. An identical biological response with severity-specific score sensitivity in this ratio would fit equally well. A small mild decline, different scale sensitivity, study mix and dropout can all inflate that ratio.

[OBSERVED HUMAN TRIAL] Advanced disease used the Severe Impairment Battery (SIB). [Donepezil, MMSE 1–10](https://pubmed.ncbi.nlm.nih.gov/16581404/) showed 5.7 points (1.5–9.8). [Galantamine, 5–12](https://pubmed.ncbi.nlm.nih.gov/19042161/) showed 4.36 (1.3–7.5). [Rivastigmine, 5–12](https://link.springer.com/article/10.1186/alzrt229) showed [4.53 (0.47–8.59)](https://www.journalslibrary.nihr.ac.uk/downloads/other-nihr-research/cochrane-programme-grants/Rivastigmine-for-Alzheimers-disease.pdf#page=26). A [pooled donepezil analysis](https://pubmed.ncbi.nlm.nih.gov/20634594/) included an exact 6–9 subgroup with 7.6 points and reported an effect even at 1–5. It is excluded from pooling to prevent double counting.

[INFERRED PHYSICAL BOUND] The separate advanced SIB summary is 4.76 (2.64–6.87) with mixed eligibility, including people above MMSE 9. There is no common SIB–ADAS conversion here. This evidence challenges universal absence of a symptomatic response below MMSE 10. It cannot locate a threshold for retrieving an individual memory.

[OBSERVED HUMAN TRIAL] Mild cognitive impairment (MCI) was not uniformly biomarker-confirmed prodromal disease. [Donepezil at 24 weeks](https://www.cochrane.org/evidence/CD006104_no-existe-evidencia-para-apoyar-el-uso-de-donepezilo-para-pacientes-con-deterioro-cognitivo-leve-dcl) gave 1.90 ADAS-Cog13 points (0.51–3.29) with four other measures negative. [Galantamine at two years](https://pmc.ncbi.nlm.nih.gov/articles/PMC11536474/) gave 0.21 ADAS-MCI (−0.37 to 0.78, advantage orientation). [Rivastigmine over up to four years](https://pubmed.ncbi.nlm.nih.gov/17509485/) gave −0.10 (−0.63 to 0.44) on its reported composite. These visits and scales remain separate.

## Short challenges provide stronger timing controls

[OBSERVED HUMAN TRIAL] In a randomized, blinded crossover among 14 men with mild AD, the [donepezil study](https://pubmed.ncbi.nlm.nih.gov/19262966/) reported [maze-learning differences](https://pmc-oa-opendata.s3.amazonaws.com/PMC12876371.1/gr3.jpg) of 0.43, 0.38, 0.58, 0.30 and 0.11 standardized units at 1, 2, 3, 6 and 8 hours. We used the difference row printed in Figure 3. The peak uses a within-person residual SD. The overall relative effect was 0.30. A [rivastigmine imaging comparison](https://pubmed.ncbi.nlm.nih.gov/21592058/) found prefrontal activation differences during recognition in 20 people with mild AD. We found no comparable acute severity-stratified score contrast there.

[OBSERVED HUMAN TRIAL] In a [randomized galantamine crossover, Tables 1–2](https://pmc.ncbi.nlm.nih.gov/articles/PMC9306507/) 48 of 50 were evaluable in the challenge phase. Saccadic reaction time changed by −9.9 ms and frontal theta by −17.9%. Delayed recall changed by −0.21 words (−0.63 to +0.21) and recognition by −0.89 (−2.72 to +0.94). The EEG signal can change without a detectable recall advantage. At six months, an open-label composite separated 11 responders and 32 nonresponders. Acute frontal theta reduction differed by 25.3% in magnitude across these groups. [Contrasts](data/challenge.csv)

[INFERRED PHYSICAL BOUND] An additional ranking check uses the [reported overlap counts](data/overlap.csv). Figure 2 mixes absolute and relative labels, and its visible points cannot verify both sets. Treat these as **conditional arithmetic on the text**, with neither curve selected for prediction. Assume distinct ranks, greater reduction in responders, and literal overlap of the two observed ranges. If a responders and b nonresponders overlap, from a+b−1 to ab pairs are discordant. The bottom responder and top nonresponder force the first a+b−1. Ordering the others either way attains both extremes. The [exact rank bounds](results/response_bounds.csv) follow by division by the number of pairs.

| [INFERRED PHYSICAL BOUND] Acute EEG | Range overlap | Possible same-sample AUROC | Across all 11 × 32 with arbitrary missing ranks |
|---|---|---|---|
| Absolute theta | 2/9 and 3/24 | 0.972–0.981 | 0.597–0.989 |
| Relative theta | 4/5 and 9/14 | 0.486–0.829 | 0.097–0.966 |

[INFERRED PHYSICAL BOUND] Denominators are inferred from the reported percentages. The last column lets every unmeasured pair win or lose. Outcome selection, many tested signals, incomplete measurements, open-label follow-up and ambiguous caption prevent a validated AUROC claim. The responder definition mixes cognition, behavior and daily function.

## Prior network experiment

[IN-SILICO SIMULATION] [Frozen seed rows](data/repair.csv) are a subset of trajectories/restoration/results/networks.csv. In each of 192 simulated networks, 11 patterns were stored and 64 hidden details scored after a partial cue. Subtract damaged accuracy within seed from accuracy after replacing contacts with different partners and inferred weights. Gain was +2.54 percentage points at 50% deletion, +1.48 at 60%, −2.29 at 75% and −5.54 at 90%. New contacts with zero weight gave exactly zero. [All scenarios](results/restoration.csv) use mean ±1.96 across-seed standard errors. At 100% deletion the comparator and replacement both reached chance. The sign change concerns that repair algorithm. No human MMSE value maps to a known deletion fraction.

## Perturbation proof and calibration

[INFERRED PHYSICAL BOUND] Let X include every baseline scan, biomarker and matching variable available to a classifier. Under equal class-conditional laws, independent scores from the two labels are exchangeable for any fixed function of X, conditional on independent training. Thus P(score₁ > score₀) = P(score₀ > score₁). Adding half the ties gives AUROC 0.50. Equal *means alone* are insufficient. Leakage between training and test samples also breaks the proof.

[INFERRED PHYSICAL BOUND] Let a sham-adjusted challenge have oriented standardized mean separation d and equal Gaussian noise SD σ. Averaging n repeats with common correlation ρ gives variance σ²[ρ+(1−ρ)/n]. The independent score difference is normal with twice that variance. Hence AUROC = Φ(d / {√2 σ √[ρ+(1−ρ)/n]}). An AUROC of 0.80 requires 1.190 independent-noise SD of separation at one measurement. Uncoupled responses leave the AUROC exactly at chance.

[OBSERVED HUMAN NEUROPHYSIOLOGY] [Motor cortex P30, Table 1 and Fig 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC3100642/) reports means ± SD of 32.5 ±9.8 µV (4 controls), 21.1 ±8.2 (5 MCI) and 16.0 ±6.9 (5 AD). N100 correlation with MMSE was −0.029. [Bagattini et al.](https://pubmed.ncbi.nlm.nih.gov/31077959/) observed greater early responses with greater impairment after prefrontal stimulation. Direction cannot be transferred blindly between sites.

[INFERRED PHYSICAL BOUND] [Fourteen plotted values](results/amplitudes.csv) use (457.5−pixel y) × 50/414.5 µV. We recover control versus others AUROC 0.900 (two-sided exact permutation p = .024), but 37/45 = 0.822 for controls plus MCI versus AD (p = .060). The reported 0.882 cannot arise from ordinary untied ranks with 45 pairs. The reported hemisphere means for AD also do not average to the printed bilateral mean. We retained the published group summaries for calibration. [Exact tests and 30,000 stratified bootstrap replicates](results/diagnosis.csv) are descriptive.

[OBSERVED HUMAN NEUROPHYSIOLOGY] [Hagan et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12821375/) report stimulation complexity (PCI-ST) of 20.1 ±7.57 in 28 people with early AD and 28.2 ±8.68 in 27 controls. A total of 55 of 73 participants remained after exclusions. This is diagnostic information across stimulation sites. It does not label surviving memory content.

[IN-SILICO SIMULATION] Divide the group difference by the root mean square of the two SDs for P30 (1.947) and PCI (0.995). Use the acute maze peak (0.58) as a deliberately favorable third reference. For each task independently, multiply by an assumed transfer fraction from −0.25 to 1. The memory label is recoverable versus erased. The MRI label is intact tissue with fluid change versus synaptic loss at matched volume change. The same assumptions generate the same expected AUROC for both. They have separate Monte Carlo draws. [Results](results/roc.csv) contain 350 repetitions per setting with 100 independent observations per label, seed 55019.

| [IN-SILICO SIMULATION] Half the contrast transfers, one measurement | Expected AUROC | Middle 95% of memory runs | Sensitivity at 90% specificity |
|---|---:|---:|---:|
| P30 | 0.754 | 0.683–0.818 | 38% |
| PCI | 0.637 | 0.570–0.708 | 22% |
| Acute cognitive challenge | 0.581 | 0.498–0.658 | 16% |

[IN-SILICO SIMULATION] For PCI, four independent measurements yield 0.759, four correlated at 0.6 yield 0.663 and doubling noise yields 0.570. A separate [source-sampling analysis](results/source_noise.csv) draws normal means and chi-square variances 50,000 times at reported sample sizes. At half transfer the central 95% range for P30 is 0.583–0.960. This does not account for selective reporting. The [sham simulation](results/shams.csv) generates 20,000 observations per class. A nuisance shift of 0.8 alone produces 0.672 raw and 0.500 after matched subtraction. A true 0.5 signal yields 0.618 after correction, and reversed coupling 0.377. Imperfect sham matching can leave residual artifacts.

[OBSERVED HUMAN TRIAL] Excess whole-brain volume loss was 4.077 mL in CLARITY and 6.66 mL in ALZ 2. [Source key](VOLUME_SOURCES.md) · [Values](data/volume.csv).

[INFERRED PHYSICAL BOUND] With the P30 reference SD, reaching 0.80 at one measurement requires 10.09 µV. At the two mean excess-volume differences this is equivalent to 2.47 and 1.51 µV/mL **if** transfer is linear and all the difference is informative. [Thresholds](results/requirements.csv) vary the volume estimates and classification target. These are design requirements only. An unknown slope, fluid changes, cortical excitability or inhibition can mimic a tissue effect. Zero guaranteed gain over chance remains the defensible lower bound for an optimally oriented test.

[INFERRED PHYSICAL BOUND] A decisive validation would predefine two separate outcomes. For memory, verify learning before loss, withhold item details, test cue-specific reinstatement and later unprompted retention without relearning, and include unfamiliar items. For MRI, match initial shrinkage and compare serial water-sensitive imaging with independent synaptic-density and injury measures after fluid stabilization. Use active and sensory-matched sham challenges, counterbalance order, repeat across sites and lock the classifier before testing held-out participants. Such labels are still proxies unless independently validated.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)
