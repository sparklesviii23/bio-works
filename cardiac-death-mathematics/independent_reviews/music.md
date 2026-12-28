# MUSIC independent methodological review
Reviewer: human-data agent, independent of the statistical implementation. 27 December 2026. Rechecked PhysioNet release [1.0.1](https://doi.org/10.13026/z3m7-rf58), subject-info.csv, subject-info_codes.csv, subject-info_definitions.csv, the analysis lock and statistical_analysis/music.py. This audit used participant data locally in memory and published no individual records.

## Source and target

The Spanish ambulatory symptomatic heart-failure cohort answers a clinically narrower question than out-of-hospital arrest surveillance or a contemporary post-infarct non-ICD cohort. Time starts at enrolment. No time-varying device, transplant-aftercare or updated LVEF histories are reconstructed. The released sudden-death label includes death during attempted resuscitation and qualifying unwitnessed events. Arrhythmia was not necessarily recorded. Information on adjudicator blinding, precise imaging lag, general-population selection probabilities and site clustering is insufficient in the CSV. These results concern risk of SCD *before transplantation* in the available cohort, with observed management. Censoring transplant changes the estimand and requires extra assumptions.

The catalogue describes median follow-up of 44 months. Column B in the current CSV has a median of 1,805 days and 703 values beyond 1,460 days. Column C caps B at 1,460 days. The two columns yield the same event indicators through the two horizons. Do not equate reported and computed medians or infer rates from either one. There were 695 blank exit fields with cause zero, matching the documented survivor count. This supports but cannot prove interpreting those blanks as administrative follow-up. The dictionary distinguishes 11 prior ICD codes from other devices, including 4 unknown types. No-device sensitivity must exclude all prior devices. Do not infer ICD-free follow-up from a baseline field. There were 94 SCDs in all, below even one locked 200-event gate.

## Independent calculation

After running statistical_analysis/music.py, run `python3 scripts/zenodo_music_audit.py`. It reads SHA-verified data by variable name and recomputes incidence with exact rational inverse censoring weights. At each event time count SCD with weight 1/G(t−), then update G with censoring among those left after deaths and transplantation. Division by baseline stratum size gives the Aalen–Johansen incidence under event-first ties. This follows by induction from Y(t)/n = S(t−)G(t−) when all enter at baseline. All four estimates match the forward implementation within 1e−14. Whole-day timestamps permit the same comparisons at 365 versus 365.25 and 1095 versus 1095.75. No evidence that this difference changes case assignment. Person bootstrap uncertainty is conditional on the centre mixture. Centre identifiers were unavailable.

## Stronger sensitivity for the full cohort

Exploratory extension after reviewing the counted outcomes. Across all 992, include all three missing-EF people and allow unrestricted outcomes for early censors. With observed SCD counts h and l, early censor counts cH and cL and u potentially eligible sudden deaths among missing-EF cases, the event-share interval is
[l/(l+h+cH+u), (l+cL+u)/(l+h+cL+u)].
For the lower extreme all eligible unknown events occur in the lower-EF group and no known higher-EF censor has an event. Reverse the assignments for the upper extreme. Outcomes after transplant or other death cannot contribute. For these horizons, u consists of two lost participants. The remaining missing-EF participant is event-free through the first horizon and has a competing death by the second. The feasible set is discrete. These extreme completions are sharp for these records since censoring was strictly before the horizon. See results/zenodo_music_audit.json.

| Horizon | SCD ≤35 / >35 | Censored ≤35 / >35 | Full-cohort above-35 fraction |
|---|---|---|---|
| 12 months | 28 / 10 | 1 / 4 | 10/41 to 4/11 |
| 36 months | 58 / 22 | 3 / 6 | 22/85 to 15/44 |

Neither an arbitrary allocation of missing LVEF nor unrestricted censor outcomes can produce a majority in the realized cohort, even jointly. This is a finite-cohort statement conditional on correct timing, measured EF, cause coding and the pre-transplant definition. It gives no confidence guarantee for a wider population. An independently verified unmeasured endpoint misclassification rate or treatment crossover analysis is absent.

## Review disposition

No blocking numerical discrepancies. Retain the follow-up warning and the distinction between transplant as a competing outcome and as censoring. As a software caveat, calc() refuses zero risks, so its use in future bootstrap samples containing no events in a stratum would terminate rather than quietly omit a replicate. The locked run completed. The unrestricted share bound printed by the main script is for the measured 989 only. Use the separate calculation here for all 992. Neither exercise validates prediction or treatment benefit.
