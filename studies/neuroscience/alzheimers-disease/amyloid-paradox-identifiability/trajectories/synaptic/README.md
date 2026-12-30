# Does synaptic dysfunction predict decline at similar amyloid and tau levels?

**After synaptic recovery** · [Compare three explanations for a lasting deficit](../recovery/lab.html) · [Evidence and results](../recovery/README.md)

[Interactive experiments](lab.html) · [Methods and reproducibility](METHODS.md) · [Human results](results/human.json) · [Simulated trajectories](results/contrast.json) · [Earlier residual activity study](../residual/README.md)

**Human synaptic markers predict later cognitive decline after adjustment for measured amyloid and tau. Whether the association persists with identical free soluble amyloid and regional tau histories remains unresolved.** A prediction alone cannot separate the two clinical models. In both, synaptic dysfunction can affect later cognition, even with identical tau trajectories.

The clearest distinguishing prediction concerns **recovery**. If synaptic function returns to its starting level and tau stays equal throughout, does an earlier episode still leave a cognitive deficit after the reversible response has faded? The original Model A says yes. Model B says almost none. When we allowed the effect of earlier injury to fade in A and refit the trial data, the predictions could overlap again.

## 1. What the human studies show

### An earlier synaptic marker predicts later progression

[Oh et al., Nature Medicine, Figure 4 and Supplementary Table 6](https://pmc.ncbi.nlm.nih.gov/articles/PMC12092275/) measured the cerebrospinal fluid (CSF) protein ratio YWHAG:NPTX2. Higher values are associated with greater impairment. The ratio is a proxy for processes involving synapses. It cannot measure the functional state of a synapse directly.

We recalculated the pooled hazard ratios from cohort estimates in the authors’ [supplementary workbook](https://pmc-oa-opendata.s3.amazonaws.com/PMC12092275.1/41591_2025_3565_MOESM3_ESM.xlsx). Among 520 amyloid- and tau-biomarker-positive people with mild cognitive impairment or mild dementia, 274 progressed at least one clinical stage. Over 1–15 years, one standard deviation higher baseline ratio predicted a **2.24-fold progression hazard** (95% CI 1.84–2.73). The authors adjusted for initial clinical stage, p-tau181:Aβ42, neurofilament light, neurogranin, age, sex and APOE4 dose. A hazard ratio describes relative event rates over time. It does not give an individual's probability of decline.

The cohort estimates varied substantially (I² about 79%). ADNI estimated 2.61, Knight-ADRC 1.74. The small Stanford estimate was extremely unstable and carried about 0.05% of the weight. Removing it gave 2.23 (1.83–2.72). In 171 initially unimpaired biomarker-positive participants, a separate outcome of dementia onset had a pooled hazard ratio of 2.97 (1.58–5.57), with 35 events.

Two other analyses help check that this is a longitudinal signal.

- [Anderson et al., BIOCARD, Table 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC12687933/) followed 269 initially unimpaired people for an average of 16 years. Higher baseline NPTX2 was associated with a more favorable global cognitive slope after accounting for Aβ42:Aβ40 and p-tau181. The slope coefficient was +0.014 standardized units per year per standard deviation of NPTX2 (SE 0.004, reported p=0.002). This measures NPTX2 alone. A lower denominator can also raise the ratio above.
- [Galasko et al., UCSD, Table 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC6911971/) found NPTX2 predicted longitudinal CDR-SB worsening after adjustment for CSF Aβ42, tau and other covariates. SNAP25 and neurogranin did not significantly predict that particular outcome. Marker choice matters.

These observational results support added prognostic information. A marker could reflect earlier disease, reserve, simultaneous injury, or processes that affect future tau. In particular, [Oh et al., Figure 4b](https://pmc.ncbi.nlm.nih.gov/articles/PMC12092275/) also linked the ratio to the relationship between later amyloid and tau PET. Adjusting for baseline tau cannot remove effects mediated by subsequent tau accumulation.

### Our comparison of participants with similar scans

We used the plotted points in [Oh et al., Figure 4b–c](https://www.nature.com/articles/s41591-025-03565-2) to relate earlier CSF ratio groups to **later ADAS-13 score**, amyloid PET in Centiloids (CL) and global tau PET uptake ratio (SUVR). The study describes imaging 4–15 years after CSF collection. The published plot supports 70 amyloid-positive observations, including 22 in the high ratio group. These are approximate readings from a figure. We did not have original clinical records.

We compared the upper ratio group with the other two groups combined, choosing pairs on both scans without looking at cognition. Higher ADAS-13 means worse cognition.

| Allowed absolute PET differences | Pairs | Higher ratio had worse score | Mean gap, ADAS-13 points | Median gap |
|---|---:|---:|---:|---:|
| 5 CL, 0.025 SUVR | 7 | 7 of 7 | +12.5 | +8.7 |
| **10 CL, 0.05 SUVR** | **13** | **12 of 13** | **+10.2** | **+8.7** |
| 20 CL, 0.10 SUVR | 17 | 15 of 17 | +12.0 | +9.7 |

For the middle row the average absolute differences were 4.0 CL and 0.022 SUVR. The paired 95% interval for the mean gap was approximately 5.5–14.9 points, conditional on those pairs. Across *every* maximum-size pairing allowed by those limits the mean difference ranged from +7.1 to +14.2 points, with 11 or 12 of 13 in the same direction. Limiting the comparison to only the top and bottom groups yielded just four pairs at those limits. Under wider limits only 4 of 7 extreme-group pairs were in the same direction. The comparison has limited support where tau is high.

Across all 70 observations, adding the upper-group indicator to a regression on both PET measurements increased leave-one-out R² from 0.317 to 0.388. Root mean squared error fell from 10.01 to 9.47 ADAS-13 points. The adjusted group difference was +8.55 points (approximate robust 95% interval 2.45–14.65). Modeling curved PET effects gave +7.90 points. See the [complete checks](results/human.json).

**The 10.2-point difference measures cognitive level at follow-up.** These figures do not expose baseline cognition, exact follow-up intervals, detailed comorbidities or previous tau trajectories. PET was observed around the later assessment, so this conditional comparison uses information unavailable at baseline. Matching on later PET may itself induce selection bias. The matched and progression analyses draw on overlapping research. They cannot be treated as independent replications.

Amyloid PET quantifies deposits. The [CLARITY AD CSF protofibril analysis](https://pmc.ncbi.nlm.nih.gov/articles/PMC12725903/) reports free and antibody-bound material together. Neither measurement provides the free soluble pool required for the proposed comparison.

## 2. A controlled simulation with identical free amyloid

We reused the [earlier paired models](../dual/METHODS.md). We set the free, antibody-bound and plaque amyloid trajectories equal within each simulated pair and imposed one difference in synaptic dysfunction. The contrast is in arbitrary model units. Its peak of 0.20 has no validated conversion to a human biomarker. We measured extra worsening from baseline on the modeled CDR-SB scale, which includes cognition and function.

- **A, synaptic preservation**, lets accumulated synaptic injury affect the score even after synaptic function recovers. The original 14 fits assigned zero direct weight to accumulated tau injury.
- **B, mixed response plus tau injury**, combines a reversible response to synaptic dysfunction and plaque with accumulated tau-related injury. The original 14 fits assigned zero direct weight to current synaptic function. They still allow synapses to influence cognition through the reversible response.

| Condition | A, median extra worsening at month 18 | B, median extra worsening at month 18 |
|---|---:|---:|
| Persistent dysfunction, tau starts equal and can change | 0.1021 | 0.0716 |
| Persistent dysfunction, tau identical throughout | 0.1021 | 0.0345 |
| Persistent dysfunction, both tau and reversible response identical | 0.1021 | 0 |
| Dysfunction resolves at month 12, tau can change | 0.0340 | 0.0152 |
| **Dysfunction resolves at month 12, tau identical throughout** | **0.0340** | **0.000018** |

A persistent difference in synaptic function can predict decline in **both models** even when tau remains equal. In B, a mixed response can change directly with synaptic dysfunction. The temporary disruption is more informative. With tau fixed, the resulting month-18 gap in A ranged from 0.0290 to 0.0522 points, versus less than 0.0006 in B across the same 14 settings. The distinction also held in 308 compatible combinations from 82 kinetic settings in the [earlier activity sweep](../residual/README.md). These are not independent samples.

**The distinction depends on persistence.** We relaxed the assumption that synaptic injury lasts forever and refit A to the original trial contrasts. With a one-month half-life for the clinical effect of old injury, eight paired settings still passed the previous screens. In those fits A relied more on tau, and its median gap after recovery fell to 0.00020 points. B gave 0.00004. The ranges overlapped. Both short and long persistence can fit the earlier aggregate observations. [Refit sensitivity](results/persistence.json)

## 3. Two ways to draw the wrong conclusion

**Matching scans can miss intervening tau exposure.** We constructed histories that started and ended with exactly equal synaptic function, reversible response and both regional tau states, while keeping free and bound amyloid equal throughout. Tau differed between visits. At month 36 the median remaining clinical difference was 0.0576 points in A and 0.0302 in B. Even B can leave a persistent deficit if previous tau exposure differed. The histories were deliberately chosen to demonstrate ambiguity. They say nothing about how common such histories are.

**An independent predictor can reflect a shared cause.** In a separate synthetic forecast we trained on 500 samples of 520 observations per setting and evaluated expected error in new observations. In the strict comparison with both tau and the mixed response fixed, the marker improved prediction in a median 91.6% of samples under A and 2.6% under B. Introducing one unmeasured cause of both the marker and decline raised B's figure to 95.4%, with zero direct synaptic effect. This is a constructed sensitivity test. Its numerical results depend on the assumed marker reliability and noise. [Prediction results](results/forecast.json)

## 4. The most informative next comparison

Look for existing longitudinal records with a **temporary deterioration followed by recovery of synaptic function**. Measure two distinct outcomes.

1. For prognosis, predict subsequent change using only information available at the prediction date. Compare a model with prior cognition, age, disease stage, amyloid and regional tau to the same model with synaptic measures. Validate in separate participants and a separate cohort.
2. For the mechanism, compare change from before an episode to after recovery. Evaluate whether the earlier duration and magnitude of synaptic dysfunction predict persistent worsening when current function, the reversible response and *cumulative* tau burden are comparable. Account for measurement error, time-varying confounding, reasons for follow-up and dropout. Include repeat free versus bound amyloid measurements if available. A proxy for the mixed response needs its own validation.

Persistent worsening under those conditions would weigh against the original B. Near-complete recovery would challenge permanent accumulation in A while remaining compatible with a rapidly reversible version of A. The simulations demonstrate a difference between specific equations. Human evidence has yet to select the causal pathway. Clinical evaluation is required. No treatment decisions follow from this research.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)
