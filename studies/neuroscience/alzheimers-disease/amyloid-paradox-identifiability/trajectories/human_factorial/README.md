# Does amyloid still disrupt neurons when tau is absent?

[Figure](comparison.png) · [Calculations and sources](METHODS.md) · [Reproduce the analysis](run.sh) · [Original four-arm simulator](../factorial/README.md)

**The strongest experiment favors a rapid response that depends on tau. Whether a change in toxic tau explains the clinical benefit of removing amyloid remains open.** Human neurons grown without tau largely resisted an amyloid-induced loss of spontaneous activity. Restoring one form of tau restored susceptibility. A second lab saw smaller effects of amyloid after tau depletion, with important exceptions. In living people, I found four observational groups and randomized amyloid treatment within baseline tau subgroups. I found no published comparison that independently randomized both treatments in the same population.

There is a third explanation worth keeping. Normal tau already in a neuron could make it susceptible to amyloid. An amyloid-triggered change in tau could also cause injury. Both mechanisms can produce the same four means, even if the first involves no newly formed toxic tau at all.

![Activity falls more when tau is present, one isoform restores susceptibility, GAP-43 tracks tau status in people, and two clinical subgroup contrasts span zero.](comparison.png)

## The closest experiment with independent control of both factors

[Buchholz et al., Figure 4E](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=15) compared human stem-cell-derived neurons with and without tau, under vehicle or amyloid-β (Aβ) oligomer exposure. This is the closest analogue I found for rapid function. Mouse astrocytes supported the cultures. The endpoint was the percentage of neurons with spontaneous calcium activity after an hour. It measures activity and does not establish cell death, synapse loss or cognitive change.

| Tau state | Without added Aβ | With added Aβ | Loss of active neurons |
|---|---:|---:|---:|
| Tau present | 62.21% | 46.25% | **15.96 percentage points** |
| Tau absent | 58.92% | 57.88% | **1.04 percentage points** |

I digitized the figure and checked the four means against its 16 plotted symbols. Subtracting within each row accounts for the lower baseline activity of tau-deficient neurons. The difference between the two losses is **14.92 percentage points**. About **6.5%** of the original loss remained. The ratio describes this assay alone. Interpreting it as a fraction of Alzheimer's disease caused by tau would be unjustified.

- **Restoring tau mattered.** In a separate experiment, restoring the 1N4R form of tau brought back a 14.15-point loss. With the control protein in tau-deficient neurons the estimated loss was −1.38 points, a small increase. The other five forms showed losses between −3.35 and +1.06 points. The untreated baselines and the calcium sensor differed between experiments. [Figure 5B–C](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=17) · [All forms](results/effects.csv)
- **The number of repeats matters.** All 256 ways of dropping one symbol from each group left a positive interaction, from 9.78 to 19.69 points. Assuming independent means, a normal approximation gives a 95% interval of 7.92 to 21.91 points. Using a very small sample multiplier with two degrees of freedom widens it to −0.44 to 30.27. The article reports three to four experimental repeats and many cells. Exact pairing is unavailable. These are sensitivity checks, separate from the authors’ statistical tests. [Uncertainty](results/sensitivity.csv) · [Influence of individual observations](results/symbols_check.csv)

## Comparing the real four groups with the simulator

I reran the [same four-arm model](../factorial/model.py) with matched single-treatment responses. I held the modeled harmful tau activity identical in the tau-only and combined arms. I used the model’s ratio of amyloid effects with and without this constraint, scaled by the measured 15.96-point loss with tau present. **This tests response patterns only.** Avoiding exposure in a culture differs from reversing established disease. The code never converts an hour of calcium activity to a clinical time course or a spinal fluid concentration.

| Assumption | Response retained | Predicted loss with tau held fixed |
|---|---:|---:|
| Amyloid injury independent of tau, additive effects | 100% | 15.96 points |
| Half of the modeled benefit goes through tau | 50% | 7.98 points |
| All of the modeled benefit goes through tau | 0% | 0.00 points |
| **Observed in tau-deficient human neurons** | **6.5%** | **1.04 points observed** |

The simple tau-independent model misses the observed loss by 14.92 points. The fully tau-dependent model misses by 1.04. A proportional change from baseline and a log-odds comparison give a similar pattern. The model separation follows directly from the specified pathways. The measured four-group response is the independent evidence. [Model runs](results/simulator.csv) · [Predictions](results/predictions.csv) · [Alternative scales](results/scales.csv)

**Dependence is easier to show than mediation.** A stable property of the neuron could determine sensitivity to Aβ. Chronic absence of tau can change development and excitability. Neither mechanism requires rapid tangle formation or propagation. In the previous fractional intervention model, a shared downstream process and a fully tau-mediated process both retained 20.1% of the amyloid response. A limit on total preventable injury let a direct mechanism retain only 18.8%. These are separate counterexamples under the previous 80% intervention, not estimates of knockout efficacy.

## Did other human neurons behave the same way?

[Ng et al., 2024](https://doi.org/10.1038/s41380-024-02463-2) studied human cortical neurons from two donor backgrounds. The findings depend on the preparation and endpoint.

| Outcome | With ordinary tau | With strong tau depletion | What the comparison adds |
|---|---:|---:|---|
| Excess normalized firing, day 5, [Fig. 3B](https://pmc-oa-opendata.s3.amazonaws.com/PMC11408257.1/PMC11408257.1.pdf#page=7) | +1.39 | −0.05 | Whole Alzheimer's brain extract versus the same extract depleted of Aβ. Bursting showed similar attenuation. Synchrony did not. |
| Loss of normalized synaptic density with isolated brain-derived Aβ, exon 4 panel, [Fig. S7D](https://pmc-oa-opendata.s3.amazonaws.com/PMC11408257.1/41380_2024_2463_MOESM1_ESM.pdf#page=18) | 17.75% | −0.31% | Partial tau depletion gave 7.75%. The exon 1 panel had a weak initial response and did not clearly replicate this gradient. |
| Increase in a cell-death marker relative to matched control, day 5, [Fig. 5B](https://pmc-oa-opendata.s3.amazonaws.com/PMC11408257.1/PMC11408257.1.pdf#page=9) | +3.74 and +3.91 | +0.70 or +0.90, and +1.39 | Two donor panels. About 19–36% of the excess marker signal remained by point estimate. The residual is uncertain. |

A rise in firing and a fall in the percentage of active neurons are different abnormalities. Pooling them would lose that distinction. In the whole-extract synaptic-density assay, removing Aβ alone made little difference in the exon 4 panel. Other components could contribute. Tau depletion also altered baseline excitability. [All 33 comparisons](results/cell_contrasts.csv)

There is evidence against a universal tau requirement. [Van Vierbergen et al., Figure 4](https://doi.org/10.1186/s44477-026-00062-9) found damaged neurites near plaques even in human neurons lacking tau **grafted into mice**. This concerns structural damage in a mouse host, separate from the rapid calcium response and from patient outcomes.

## The closest comparisons in living people

### All four measured biomarker groups

[Roveta et al., section 3.1.2](https://pmc.ncbi.nlm.nih.gov/articles/PMC13720864/) reported 787 Alzheimer’s Disease Neuroimaging Initiative (ADNI) participants. The endpoint is cerebrospinal fluid (CSF) GAP-43, a synaptic protein. Amyloid status came from PET imaging and tau status from CSF phosphorylated tau-181.

| Mean GAP-43, pg/mL | Amyloid negative | Amyloid positive | Positive minus negative |
|---|---:|---:|---:|
| p-tau negative | 4,028 (315 people) | 3,948 (171) | −80 |
| p-tau positive | 7,536 (45) | 7,307 (256) | −229 |
| Higher minus lower p-tau group | +3,508 | +3,359 | **−149** |

The cross-sectional difference of differences was **−149 pg/mL**, with an approximate 95% interval of **−1,120 to +822**. GAP-43 was much higher in p-tau-positive people at either amyloid status. The four groups do not clearly show that the amyloid association changes with tau. In the same study’s Geneva cohort of 109, neurogranin differed by −9 pg/mL between amyloid groups at low tau and by +104 between tau groups at positive amyloid. The fourth group was missing. [Calculated contrasts](results/observed_groups.csv)

A negative biomarker test leaves normal tau present. PET largely reflects deposited amyloid, while the cell assays challenged neurons with soluble material. Disease stage, shared CSF release or clearance, and conditioning on a potential mediator can all change the observed associations. These cross-sectional means cannot establish the sequence of events. Neither a small conditional amyloid association nor the paper’s statistical mediation result identifies a causal pathway.

### Randomized amyloid treatment with tau measured at baseline

I compared absolute placebo-adjusted benefits on the Clinical Dementia Rating Sum of Boxes (CDR-SB). Positive benefits indicate less worsening. The last column subtracts the higher-tau estimate from the lower-tau estimate within the same trial.

| Study and baseline PET groups | Lower tau | Higher tau | Difference, approximate 95% interval |
|---|---:|---:|---:|
| [Clarity AD, slide 14](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/ADPD-2024/Charil_ADPD2024_Presentation---3Mar2024_-final-secured.pdf?hash=f292ee1e-e4df-4038-94f4-8a0792453f0f#page=15) · lecanemab at 18 months, low vs intermediate/high | 0.59 | 0.49 | +0.10 [−0.74, +0.94] |
| [TRAILBLAZER-ALZ 2](https://jamanetwork.com/journals/jama/fullarticle/2807533) · donanemab at 76 weeks, low/medium vs high only | 0.67 | 0.69 | −0.02 [−0.59, +0.55] |

Both trials show benefit estimates even at lower baseline PET burden. Both differences are imprecise. The lecanemab subgroup analysis was post hoc and comes from a sponsor conference presentation. The high-only donanemab analysis was post hoc. Absolute points and relative slowing can differ when groups decline at different rates. [Subgroup calculations](results/clinical.csv) · [Analysis of disease stage](https://pubmed.ncbi.nlm.nih.gov/42273802/)

These studies randomized amyloid treatment alone. Lower tau PET signal cannot rule out rapid toxic actions of soluble or intracellular tau. Conversely, [CELIA](../discrimination/CELIA.md) randomized tau lowering without a concurrent randomized amyloid intervention. Joining separate trials would require inventing the response to both treatments together.

## Where a clinical answer could come from

I found three especially relevant protocols in the [registry screen](registry.csv), checked December 28, 2026. No results were posted for these comparisons when checked.

- [Alzheimer’s Tau Platform, Regimen A](https://clinicaltrials.gov/study/NCT07167966) includes AADvac1, continued donanemab and their combination after a common six-month donanemab period. Prior treatment carries over, and the neither-treatment arm is missing.
- [DIAN-TU Tau NexGen](https://clinicaltrials.gov/study/NCT05269394) staggers lecanemab and randomized etalanetug or placebo differently in symptomatic and asymptomatic participants. The change in treatment over time could be informative. Time and disease stage complicate comparisons.
- [E2814 with lecanemab](https://clinicaltrials.gov/study/NCT06602258) tests several doses of a tau antibody on a common lecanemab background. It estimates the added effect of that antibody on top of amyloid treatment. It lacks the parallel groups without lecanemab.

**The missing measurement is the added protection from removing amyloid when the proposed toxic tau activity is already held fixed.** Measure that contrast and its counterpart without tau suppression, with matched free soluble Aβ exposure, verified engagement of the proposed tau species, early synaptic measures and later cognition. To distinguish an induced toxic tau event from a need for ordinary tau, the most informative comparison would selectively suppress the proposed pathological activity while preserving normal tau function. A rapid tau change preceding protection and loss of the extra amyloid benefit under that selective intervention would favor mediation. A preserved amyloid benefit despite verified suppression would favor a parallel route. An unverified tau intervention or a saturated outcome would still leave ambiguity. [Earlier timing experiment](../factorial/README.md)

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)
