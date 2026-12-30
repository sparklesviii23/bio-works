# Which tau modification could drive dysfunction in the first hour?

[Figure](comparison.png) · [Methods and reproducibility](METHODS.md) · [Simulator](candidates.py) · [Source measurements](horie.csv)

**My first candidate for a role in susceptibility is phosphorylation of tau at serine 262 (pSer262). My first candidate for a newly induced, rapid signal is phosphorylation at tyrosine 29 (pTyr29).** I found no human study that shows either modification rising at synapses before dysfunction and then shows that selectively preventing that rise preserves function. A mechanism involving pre-existing tau still fits.

The distinction matters. A pre-existing modification could make the neuron sensitive to amyloid. A different modification could change within minutes but have little effect on activity. The published data support different parts of these two stories.

## What the human experiment measures

After a one-hour amyloid exposure, the fraction of active human stem-cell-derived neurons fell from **62.21% to 46.25%** in the wild-type cultures. In cultures lacking tau, it fell from **58.92% to 57.88%**. The difference between those two drops is **14.92 percentage points**. I used that difference as the simulator target. These are measurements from a published graph, rounded here. They are sensitive to culture conditions and possible adaptation to the absence of tau. [Buchholz et al., Figure 4E and §2.13](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/)

The readout was spontaneous calcium activity in neurons supported by mouse astrocytes. This can change because of synaptic transmission, intrinsic excitability, calcium handling or network effects. Imaging followed a roughly 20-minute staining step. The experiment establishes the exposure length. It does not show the exact minute dysfunction began or count failing synapses. I tested both 60 and 80 minutes as model endpoints.

![Two human comparisons and the simulated time course and rescue of four mechanisms](comparison.png)

## Why Ser262 leads for susceptibility

* **The human functional study measured this site.** When the authors restored different forms of tau, 1N4R restored a strong response to amyloid. It had the highest basal pSer262 signal. The authors measured phosphorylation before exposure, in separate samples. 1N4R names the form of tau used in that group. [Buchholz et al., Figure 5](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/)
* **There is some site-specific evidence for protection.** In rodent neurons, a tau variant that could not be phosphorylated at Ser262 protected dendritic spines from amyloid. The analogous Ser356 variant also protected them. The endpoint was spine density at 24 hours. An upstream kinase responded by 15 minutes, which does not establish when Ser262 changed. [Mairet-Coello et al., Figures 1 and 5–6](https://pmc.ncbi.nlm.nih.gov/articles/PMC3784324/)
* **Independent human brains show a disease association.** Wesseling and colleagues found Ser262 and Thr217 among the modified peptides that most distinguished Alzheimer’s and control tissue in a study of 49 cases and 42 controls. [Wesseling et al., Figure 2C](https://pmc.ncbi.nlm.nih.gov/articles/PMC8168922/) I also extracted 14 site-specific measurements from [Horie et al., Table S1](https://link.springer.com/article/10.1186/s40478-020-01019-z). Soluble pSer262 occupancy averaged 0.39% in Alzheimer’s tissue and 0.007% in controls. For Ser356 the values were 0.40% and 0.36%. There were only two donors per group. The authors report the Ser262 ratio as greater than ten. The very low control value, assay calibration and tissue averaging limit interpretation. These differences cannot supply minute-scale rates. [Extracted values](results/tissue.csv)
* **The most relevant timing evidence cuts against a simple Ser262 trigger.** In a rodent time course, a combined Ser262/Ser356 signal lagged early calcium and spine changes by about an hour. This weighs against the measured bulk of that response initiating the first changes in that preparation. It leaves room for an earlier local signal below the detection limit. [Zempel et al., Figure 1F](https://pmc.ncbi.nlm.nih.gov/articles/PMC3831312/)

### A test that the simplest Ser262 explanation fails

I tested whether the basal pSer262 signal alone explains how much activity each form loses. Two human groups make that hard to reconcile with the measured means.

| Restored tau | Basal pSer262 signal relative to wild type | Activity without amyloid | Activity with amyloid | Drop in active neurons |
|---|---:|---:|---:|---:|
| 1N4R | 9.71× | 63.71% | 49.56% | 14.15 pp |
| 2N4R | 6.88× | 55.98% | 59.30% | −3.32 pp |

A common proportional or smoothly saturating, concave relationship through zero, calibrated to 1N4R and the tau-free control, predicts a drop of **at least 8.32 points** for 2N4R. The difference from the measured mean is 11.64 points. The approximate standard error of that discrepancy ranges from 3.77 to 5.99 points across three assumptions about correlations. The observed small rise in 2N4R is compatible with noise. [Calculation](results/priming.csv)

I also left each of the six restored forms out in turn. Predicting loss from basal pSer262 in proportion to the signal gave a root mean squared error of **7.92 points**. Predicting the same background response as tau-free controls gave **6.54 points**. Six group means cannot settle this comparison statistically. A sharp threshold, localization, expression level, other modifications or interactions unique to one isoform could change it. [Held-out predictions](results/holdout.csv) · [Errors](results/validation.csv)

## Why Tyr29 leads for speed

In primary human cortical cells, the signal attributed to pTyr29 peaked at the **first one-minute sample** while total tau stayed stable. The study used an amyloid fragment (Aβ25–35) and whole-cell extracts. The one-hour activity study used full-length Aβ40/42 oligomers. The experiments did not measure the modification and the impairment together. The blots do not establish a synaptic decay half-life. [Williamson et al., Figure 5B–C](https://www.jneurosci.org/content/jneuro/22/1/10.full.pdf#page=5)

I tested three ways that a fast signal might matter.

1. **A reversible response.** With a hypothetical five-minute decay half-life, the most favorable single downstream lag gives **3.35 of 14.92 points** at minute 60. Reaching the target without amplification requires a decay half-life of at least **18.30 minutes** if all remaining activity can be affected, or **42.07 minutes** if only half can be affected. At minute 80 the first bound rises to 24.56 minutes. [Reversible simulations](results/kinetics.csv) · [Limits](results/limits.csv)
2. **More tau through slower clearance.** Tyr29 phosphorylation can stabilize tau in experimental systems. [Kim et al.](https://www.nature.com/articles/s41593-024-01777-2) The human neuron peptide covering Tyr29 had a turnover half-life of 5.09 days. [Sato et al., Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC6137722/) Even completely halting clearance for an hour would add only **0.57%** to that steady-state pool with unchanged production. Under proportional coupling that gives 0.35 points. A much smaller, faster local pool or strong amplification would change this calculation. Protein turnover and phosphate removal have different clocks. [Turnover test](results/turnover.csv)
3. **A longer-lasting downstream effect.** A short pulse can start a disturbance that persists after phosphorylation subsides. I fitted this model separately to show what it would predict at earlier times. Its fitted rate is unknown in human synapses.

## What would separate the explanations?

I held the observed one-hour loss fixed and allowed four different mechanisms to produce it. The simulation then removed **only the newly induced change** from minute 10 onward. Amyloid, basal tau and any existing downstream disturbance remained. The model predicts how much of the 14.92-point effect would be prevented at minute 60.

| Assumed mechanism | Reference loss at minute 10 | Reference loss prevented at minute 60 | Range prevented across tested parameters |
|---|---:|---:|---:|
| Brief signal peaking at minute 1 | 14.96 pp | 3.71 pp | 0.45–8.37 pp |
| Sustained signal starting immediately | 0.97 pp | 14.19 pp | 13.55–14.60 pp |
| Sustained signal starting at minute 30 | 0.00 pp | 14.92 pp | 14.92 pp |
| Pre-existing tau makes the neuron susceptible | 3.24 pp | 0.00 pp | 0.00 pp |

The ranges show the effect of varying model assumptions. They exclude measurement uncertainty. The minute-1 peak is the only feature taken from the human Tyr29 experiment. Neither sustained curve is an observed Ser262 time course. The zero and full protection in the last two rows follow from how the scenarios are defined. [All predictions](results/scenarios.csv) · [Time windows](results/windows.csv)

**The most informative missing evidence is timing and selective rescue in the same human preparation.** Compare synaptic pTyr29, pSer262 and pSer356 relative to local total tau with a direct measure of synaptic transmission and the calcium signal, including baseline, the first few minutes, around 10–15 minutes, 30 and 60 minutes. A measurement only at the end could miss the transient entirely.

* If the site changes **after** transmission falls, that measured change cannot initiate the earlier loss.
* If preventing only the induced change at one site preserves transmission while basal tau, amyloid engagement and baseline function remain intact, that site gains causal support. An early intervention matters for a transient trigger. Late failure to rescue cannot exclude it.
* If the relevant change is absent or fully prevented and the loss continues, while removing tau still protects, pre-existing vulnerability becomes more plausible. Partial effects at two sites could indicate a shared pathway. Joint and individual effects would then need comparison.

A single 10-minute intervention distinguishes the short pulse and immediate sustained examples by at least 5.18 points across this grid. The closest two of the four prediction ranges are only 0.32 points apart. No single time point reliably resolves all mechanisms. [Timing comparison](results/timing.csv)

## Other candidates worth retaining

| Candidate | Why it remains in the comparison |
|---|---|
| pSer356 | Shares the rodent protective result. Both Ser262 and Ser356 occur in early human tau pathology. The functional test of a tau fragment in mouse slices does not isolate either phosphate. [Islam et al.](https://www.nature.com/articles/s41591-024-03400-0) |
| pTyr18 | A distinct site from Tyr29. Recombinant tau can acquire this modification quickly. In mouse neurons it affects glutamate-driven calcium entry and toxicity. The trigger differs from amyloid, and effects can differ by endpoint. [Kanaan et al., Figure 4](https://pmc.ncbi.nlm.nih.gov/articles/PMC3272324/) · [Miyamoto et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC5438564/) |
| pSer396, pSer404 and pSer422 | Human synaptic fractions show enrichment of the paired PHF-1 epitope and pSer422. Ser396 has a specific role in physiological synaptic depression in rodents. Neither observation establishes first-hour amyloid causality. [Henkins et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC3410970/) · [Regan et al.](https://pubmed.ncbi.nlm.nih.gov/25810511/) |
| pThr217 and pThr205 | The former tracks amyloid pathology well in human tissue. A neuronal study found no rise in pThr217 with extracellular amyloid oligomers in its assay. Thr205 phosphorylation can protect against amyloid toxicity in mice. [Horie et al.](https://doi.org/10.1186/s40478-020-01019-z) · [Thr217 study](https://pmc.ncbi.nlm.nih.gov/articles/PMC10336182/) · [Ittner et al.](https://pubmed.ncbi.nlm.nih.gov/27856911/) |
| Asp421 cleavage and Lys274/Lys281 acetylation | Cleavage was reported within two hours in an animal neuronal culture. The acetylation pair has evidence for impaired plasticity from mouse models. Neither supplies the missing human first-hour causal comparison. [Gamblin et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC187753/) · [Tracy et al.](https://pubmed.ncbi.nlm.nih.gov/27041503/) |

This is a targeted comparison. A probability for each site would require comparable measurements of the alternatives. The data support prioritizing Ser262, Ser356 and Tyr29 for different reasons. They leave the identity and even the necessity of a newly induced modification open.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)
