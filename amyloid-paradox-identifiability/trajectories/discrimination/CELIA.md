# CELIA clinical and tau measurements

[Data](celia.csv) · [Chart audit](celia.py) · [Trial registry NCT05399888](https://clinicaltrials.gov/study/NCT05399888)

CELIA tested the effect of lowering tau production with intrathecal diranersen in amyloid-positive early Alzheimer’s disease. The [sponsor reports](https://investors.biogen.com/node/30601) no prior anti-amyloid treatment. The [AAIC presentation, slides 5–9](https://investors.biogen.com/static-files/e68b8af3-5678-4479-afa7-9f5113672e20#page=5) describes 416 randomized participants, of whom 406 received study treatment or placebo. They had mild cognitive impairment or mild dementia, MMSE 21–30 and global CDR 0.5–1.

**The primary dose-response test at week 76 missed its endpoint (p = 0.21).** The individual dose comparisons below were nominal. These sponsor-reported phase 2 conference data are exploratory. Testing the consequences of tau lowering in CELIA cannot identify whether tau mediated another drug’s effect in a different trial.

| Assigned treatment | Dosed | CDR-SB change at week 24, approximate | Week 48, approximate | Week 76 benefit, reported | Nominal two-sided p |
|---|---:|---:|---:|---:|---:|
| Placebo every 12 weeks | 115 | 0.59 | 1.18 | Reference | — |
| 60 mg every 24 weeks | 60 | 0.60 | 1.00 | 0.54 | 0.12 |
| 115 mg every 24 weeks | 115 | 0.71 | 1.31 | 0.28 | 0.33 |
| 115 mg every 12 weeks | 116 | 0.50 | 1.32 | 0.18 | 0.53 |

**Printed results.** The [sponsor’s 14 July 2026 release](https://www.globenewswire.com/news-release/2026/07/14/3326960/0/en/biogen-presents-phase-2-celia-data-at-aaic-demonstrating-meaningful-clinical-outcomes-and-robust-tau-reduction-with-diranersen-in-early-alzheimer-s-disease.html) reports placebo minus treated week 76 differences of 0.54, 0.28 and 0.18 points. Use these directly. [AAIC slides 9 and 11](https://investors.biogen.com/static-files/e68b8af3-5678-4479-afa7-9f5113672e20#page=9) give the primary test and nominal dose comparisons, and week 76 arm estimates rounded to one decimal place. In table order these are 2.1, 1.5, 1.8 and 1.9, with SE 0.2, 0.3, 0.2 and 0.2. The tabulated week 76 counts are 100, 55, 100 and 94. Treatment discontinuation was 12.2%, 13.3%, 20.0% and 25.0%. The placebo-controlled period ends at week 76.

**Graph measurements.** We transcribed two plots from Biogen’s [investor presentation](https://investors.biogen.com/static-files/efc2d008-ea61-48c1-849c-919325c009a4), as preserved by [6ix](https://6ix.com/deck/cdgp1ztz/biogen-aaic-2026). This deck has different slide numbers from the AAIC scientific talk. The two sets of slides report the same study.

- [Investor slide 11](https://6ix-events-pro.s3.amazonaws.com/decks/p/cdgp1ztz/11.webp) gives the adjusted CDR-SB point estimates with ±1 SE. Columns `cdr24`, `cdr48` and `cdr76` approximate the change from baseline, with positive values indicating worsening. The three `se` columns describe **individual arm estimates**. Some error bars overlap, so we used a visible cap on one side. Between-arm and repeated-visit covariance is unknown. The reported week 76 contrasts and p-values are in `gap76` and `p76`. Zero in the placebo gap field denotes the reference.
- [Investor slide 14](https://6ix-events-pro.s3.amazonaws.com/decks/p/cdgp1ztz/14.webp) gives geometric mean ratios of CSF total tau to baseline at weeks 12, 24, 36, 48, 60 and 72. Baseline is 1. The `tau` columns are ratios, with values below 1 indicating reductions. The Lumipulse assay measures total soluble tau in CSF. Its relationship to synaptic toxicity, propagation-competent tau and intracellular aggregates is unknown. The [AAIC biomarker slide 18](https://investors.biogen.com/static-files/e68b8af3-5678-4479-afa7-9f5113672e20#page=18) gives specimen counts at week 24 of 106, 55, 106 and 108, and at week 72 of 101, 50, 85 and 90. The last measurement precedes the final clinical score by four weeks. The investor graph labels week 60, while the AAIC specimen-count table omits that visit.

## Reading precision and audit

Both charts use 1600 × 901 pixel images. For CDR-SB we read x = 429, 693 and 1000 pixels with y ≈ 293.5 + 129.6 × change. For CSF tau we read x = 188, 324, 462, 598, 735, 872 and 1008 including baseline, with y ≈ 474.5 − 246 × ratio. The audit masks the four line colors, skips 10 pixels near markers and fits each segment with three iterations of line fitting and rejection beyond two vertical pixels. The week 24 placebo marker is partly obscured by the lower-dose arm. We use the line leading from that visit to week 48. The audit checks six CSF segments per arm and both clinical segments after week 24, plus 12 error-bar caps. Printed results are checked against separately transcribed values in the script.

A two-pixel shift changes a single arm reading by about 0.015 CDR-SB points or 0.008 in tau ratio. Two opposing shifts can change a clinical contrast by about 0.031. Extra digits support reproduction of the chart reading. The pixel tolerance describes extraction precision only. Sampling and modeling uncertainty remain.

From this directory with NumPy, Pillow and curl, run `python celia.py --fetch` to populate missing slide images in the parent directory’s ignored private cache. Run `python celia.py` for the offline audit. The script checks SHA-256 digests before image analysis. It leaves the transcribed CSV unchanged.
