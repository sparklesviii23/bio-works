# HUCA integrity amendment
Sun Dec 27 21:33:22 UTC 2026
First execution failed a table reconciliation after AUC computation. Seven v1 records had code 2 despite the published binary definition. The 2×2 table then covered only 356 rows and an AUC using uncollapsed class weights was invalid. Discarded that output. Treat v1 nonzero codes together (matches the published 76 cases), also exclude all code 2 records as a robustness check. Require binary labels and full table coverage. Four signal pairs had identical raw bytes, with concordant diagnosis labels within each version. Keep primary by nominal subject and report sensitivity collapsing duplicates to one waveform. Floating subtractions of mV can break exact median ties. Round extracted contrasts to 6 decimal places in mV, finer than the quarter microvolt grid induced by the two medians, before ranking. No score polarity changes, fit or selection.

## Exploratory B9
Sun Dec 27 21:34:28 UTC 2026
After examining the reclassification effect, partition positive-negative pairs into A (stable positives), B (newly positive), C (stable negatives). Compare each group pair with half ties, keeping score and cohort frozen, and verify weighted reconstruction of each AUC. Resample independently within A, B and C for this secondary analysis, fixing the three group sizes, and propagate to the difference by common resamples. No further hypothesis testing.

## Exploratory complete coding sensitivity
Sun Dec 27 21:40:59 UTC 2026
After checking the binary coding change, enumerate every binary assignment to the seven anomalous v1 code-2 records, retaining all other labels and all signal scores. This exhausts the preselected finite sensitivity set. It is not sampling uncertainty or a claim that arbitrary labels are plausible.
