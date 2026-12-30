# Does basal pSer262 make neurons susceptible to a pTyr29 trigger?

[Figure](comparison.png) · [Methods](METHODS.md) · [Simulator](pair.py) · [Additional measurements](human.csv) · [Previous candidate comparison](../tau_sites/README.md)

**A rapid trigger is possible, but adding the same pTyr29 pulse to all tau forms did not improve prediction of the human one-hour response.** The simplest version predicts substantial activity loss in a group that showed no clear loss. A version with different responses to the trigger in different cells remains possible. Human data do not establish that either site is necessary.

The test concerns two distinct roles. Basal pSer262 means tau already phosphorylated at serine 262 before amyloid arrives. The proposed trigger is a transient increase in phosphorylation at tyrosine 29 after exposure. The model allows both to act within a cell, without requiring the two phosphates to be on the same tau molecule.

![Human data, the predicted 2N4R mismatch, two activity time courses and simulated site interventions](comparison.png)

## What the human studies establish

**The first-hour observation concerns neuronal activity.** In [Buchholz et al. (2025), Figure 4E](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/), the fraction of active human stem-cell-derived neurons fell from 62.21% to 46.25% under amyloid. The corresponding change in tau-deficient neurons was 58.92% to 57.88%. The difference in the two drops is **14.92 percentage points (pp)**. I used that contrast to set the scale for the virtual interventions. Knockout-related adaptation could also contribute to the difference.

I measured additional outcomes in [Figures 4G–H and 5E–F](https://doi.org/10.1002/alz.14403). Among active wild-type neurons, mean calcium peak frequency went from about 3.93 to 3.82 per minute, and mean peak height from 0.454 to 0.464. The authors found no statistically significant change in these measures. The active fraction fell more clearly. Fewer cells meeting the activity criterion can reflect altered synapses, intrinsic excitability, network behavior or calcium handling. The active subset itself may change between conditions. [All 12 activity comparisons](results/phenotype.csv)

The cultures had mouse astrocyte support. The one hour refers to exposure before an approximately 20-minute staining step and subsequent imaging. The exact onset is unresolved. The simulator tests endpoints at 60 and 80 minutes separately. Neither is a clinical or cognitive endpoint.

**A rapid Tyr29 response has been reported in a separate experiment.** [Williamson et al. (2002), Figure 5B–C](https://www.jneurosci.org/content/jneuro/22/1/10.full.pdf#page=5) found a transient antibody signal assigned to pTyr29 that peaked at the first one-minute sample in primary human cortical cultures. Total tau remained stable. They used the Aβ25–35 fragment and whole-cell extracts. Buchholz used full-length Aβ40/42 oligomers. The human Tyr29 experiment gives no synapse-specific pulse size, decay half-life, isoform comparison or proof of toxicity. [Kim et al.](https://www.nature.com/articles/s41593-024-01777-2) link Tyr29 phosphorylation to tau stabilization in cellular models, a different outcome.

**The two studies cannot establish the sequence within an individual human neuron.** I found no matched human dataset measuring basal pSer262, the acute pTyr29 response, and synaptic transmission with selective perturbations of both sites.

## Test 1 · Does the model predict which tau forms are vulnerable?

The [second activity experiment, Figure 5B, C and G](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) compared six human tau isoforms restored individually in tau-deficient neurons. The pSer262 signal was measured under basal conditions in separate samples. A fold signal relative to wild type can reflect both the amount of tau and the fraction phosphorylated. The activity data cannot distinguish these possibilities.

I calibrated the response to 1N4R, the form with the largest pSer262 signal. In the first model, basal pSer262 determines the proportion of vulnerable activity and all forms experience the same transient trigger. In the second, pSer262 changes the rate at which that trigger disrupts activity.

| Human neuronal group | Basal pSer262 signal | Observed activity drop | Predicted drop with shared pulse | Predicted drop with pSer262 affecting rate |
|---|---:|---:|---:|---:|
| 1N4R, used for calibration | 9.71× | 14.15 pp | 14.15 pp | 14.15 pp |
| 2N4R | 6.88× | −3.32 pp | 8.32 pp | 8.84 pp |
| 0N4R | 2.71× | 1.06 pp | 2.49 pp | 3.03 pp |
| Wild type, mixed isoforms | 1.00× | 8.67 pp | 0.14 pp | 0.41 pp |

The negative drop is a small rise in the plotted mean, compatible with sampling variation. The 2N4R prediction error of 11.64 pp has an approximate standard error of 3.77–5.99 pp across assumed within-group correlations. The size of that mismatch warrants attention, though the selection of these forms after inspecting small groups prevents a clean confirmatory test. Wild type is an additional check because endogenous tau expression differs from restoring a single form. [Predictions for every form](results/anchor.csv) · [Uncertainty](results/uncertainty.csv)

The mismatch persisted across 16 pulse and recovery combinations at 60 minutes. The rate model predicted a **2N4R drop of 8.74–10.41 pp**. At 80 minutes it predicted 8.76–12.00 pp. Increasing the steepness of the pSer262 dependence can reduce the 2N4R error but worsens the transfer to wild type. [Timing sensitivity](results/sensitivity.csv) · [Steepness check](results/threshold.csv)

### Can tau location explain the difference?

The central marks in the axonal enrichment plots in [Buchholz et al., Figure 3B](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=13) were about 3.30 for 1N4R and 5.25 for 2N4R. As a sensitivity test, I let lower axonal enrichment increase vulnerability in proportion to its inverse. The predicted 2N4R drop fell to **4.72 pp**. The proxy improves the numerical fit, but the ratio is not a measurement of synaptic pSer262. The authors also note that differences in overall sorting between isoforms did not reach significance.

A separate study, [Bell-Simons et al. (2025), Figure 4](https://pmc.ncbi.nlm.nih.gov/articles/PMC12611310/), tested human neurons expressing 0N3R tau with single substitutions at Ser262. I read normalized axonal enrichment of about 1.32 and 1.29 for the phosphorylation-blocking and phosphorylation-mimicking variants, respectively. Dendritic enrichment was about 1.17 and 1.12. These close values and the authors' broader sorting results offer little support for a large automatic change in localization from Ser262 alone. The comparison used a different isoform, substitutions imperfectly mimic phosphorylation, and it did not test the proposed acute amyloid response. [Published panel](https://pmc-oa-opendata.s3.amazonaws.com/PMC12611310.1/ACEL-24-e70215-g001.jpg)

### Did adding Tyr29 improve prediction?

I held out each restored form in turn, fitted one common response to the remaining five, then predicted the omitted group. The root mean squared errors were **7.92 pp with basal pSer262 alone and 7.92 pp with the added common pulse**. A pulse alone and an alternative tau-dependent response independent of both markers each scored 7.33 pp. Adding the exploratory location measure to the joint model yielded 7.27 pp. This small, post hoc comparison cannot rank those last two explanations with confidence. None predicted the large 1N4R response when it was withheld. [Validation](results/validation.csv) · [Individual predictions](results/holdout.csv)

The exact tie has a mathematical explanation. With a fixed observation time, a shared pulse multiplies each group's vulnerability by a common number. Refitting the response strength absorbs that number. The same endpoint would fit a different rapid signal with the same downstream effect. This tells us why the current human measurements cannot identify pTyr29 as the trigger.

## Test 2 · How different would the trigger have to be?

The mean 2N4R response was slightly below even the tau-free background loss, so a purely harmful trigger cannot reproduce that mean exactly. I instead asked what effective trigger would allow **at most 2 pp of extra loss above the tau-free background**. Two points is an illustrative tolerance, chosen to make the prediction concrete.

In the rate model, 2N4R would need an effective trigger no stronger than **17.6% of the 1N4R trigger** in the reference scenario. Across 16 timing combinations the ceiling ranged from 10.2% to 18.2%. With the location adjustment, the reference ceiling rises to 28.0%. The wild-type mean would require 6.2 times the 1N4R effective trigger in the unadjusted reference case. The latter calculation is particularly sensitive to the small wild-type baseline signal.

Effective trigger strength combines the local Tyr29 signal and the response to it. Only with equal downstream coupling and identical pulse shapes would these be ratios of Tyr29 peak amplitudes. **No such ratio has been measured in these neurons.** The results also include 1, 4 and 8 pp tolerances. [Inverted response](results/trigger_requirements.csv) · [Timing grid](results/trigger_grid.csv)

## Test 3 · What would distinguish a joint mechanism?

The virtual experiment keeps the amyloid challenge and ordinary tau functions fixed. For the reference calculation, each intervention reduces its assigned input by 80%. These numbers are model predictions for the 14.92 pp wild-type contrast.

| Assumed cause | Reduce basal pSer262 | Reduce the pTyr29 pulse | Reduce both |
|---|---:|---:|---:|
| Both required in one pathway | 11.93 pp | 11.45 pp | 14.22 pp |
| Basal pSer262 alone | 11.93 pp | 0 | 11.93 pp |
| pTyr29 alone | 0 | 11.45 pp | 11.45 pp |
| Another tau-dependent process | 0 | 0 | 0 |
| Two independent pathways, equal shares | 5.97 pp | 5.73 pp | 11.69 pp |

Each number is activity loss prevented. The single interventions overlap by **9.16 pp** in the joint model, calculated by adding their individual benefits and subtracting the combined benefit. Across the 60-minute timing grid the overlap is 7.49–9.24 pp. It is zero in the specified additive model. Other nonlinearities, saturation or nonspecific effects can also produce overlap. [All four-arm simulations](results/factorial.csv) · [Interaction contrasts](results/interaction.csv)

**Timing matters for the trigger.** In the reference model, completely removing the induced signal from minute 1 onward prevents 13.81 pp of the final loss. Starting at minute 10 prevents only 3.71 pp. The minute-10 prediction varies from 0.45 to 11.27 pp across timing assumptions. Model predictions depend on the assumed persistence of downstream dysfunction. [Interruption results](results/interruption.csv)

## What would change the conclusion?

The most informative human evidence would link **baseline local pSer262, early local pTyr29 and direct synaptic transmission in the same preparation**, especially in 1N4R and 2N4R. Measurements at baseline, in the first few minutes, around 10–15 minutes and at 30 and 60 minutes would resolve changes hidden by the endpoint. The calcium readout should be tracked alongside the direct synaptic measure.

* An early local Tyr29 response that is much smaller in 2N4R could explain why it appears resistant. Comparable local signals and comparable downstream coupling would weigh against the simple joint model.
* Protection when the induced Tyr29 response is selectively prevented from the outset would support its necessity. Continued dysfunction despite confirmed suppression would weigh against that role.
* If reducing basal Ser262 also prevents the Tyr29 rise, Ser262 could be upstream of trigger formation. If Tyr29 still rises but function is protected, Ser262 may instead determine the response to that trigger.

These comparisons require verification of site specificity, baseline function, tau quantity and localization, and amyloid engagement. A joint functional effect would still leave open whether the two modifications occur on the same molecule.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)
