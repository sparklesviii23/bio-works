# Lecanemab dose comparisons in Study 201

[study201.csv](study201.csv) contains adjusted changes from baseline in six arms of the double-blind core trial. There are 174 rows covering five active regimens and a shared placebo arm. The data are separate from Clarity AD. The later Study 201 open-label extension follows a subset of this same trial.

## Data sources

The [posted results for NCT01767311](https://clinicaltrials.gov/study/NCT01767311?tab=results) supply 168 rows. The [registry JSON](https://clinicaltrials.gov/api/v2/studies/NCT01767311) reports a results posting date of March 4, 2026. Outcome numbers below start at 1 in the registry. The other six rows come from [Swanson et al., 2021](https://doi.org/10.1186/s13195-021-00813-8), [supplement and protocol](https://pmc-oa-opendata.s3.amazonaws.com/PMC8053280.1/13195_2021_813_MOESM1_ESM.zip), Table S4, individual treatment groups.

| Outcome | Month | Units | Source |
|---|---|---|---|
| Amyloid PET | 12, 18 | Centiloids | 3 |
| ADCOMS | 12, 18 | points | Table S4 at 12 and 4 at 18 |
| CDR-SB | 12, 18 | points | 5, checked against Table S7 at 18 |
| ADAS-Cog14 | 12, 18 | points | 6 |
| CSF Aβ1–42, total tau, phosphorylated tau | 12, 18 | pg/mL | 7 |
| MRI hippocampus, total and both sides separately | 6, 12, 18 | mm³ | 8 and 9 |
| MRI whole brain and total ventricles | 6, 12, 18 | mm³ | 10 and 11 |

Registry outcome 1 reports a mean and standard deviation at month 12 for ADCOMS. Table S4 supplies a compatible adjusted mean and standard error instead. The clinical tables label months 12 and 18 as weeks 53 and 79. Earlier clinical trajectories appear in supplementary Figures S2 and S3. The registry tables provide no earlier core clinical, CSF or PET visits. This extraction uses tabulated results only.

## Reading the file

- `arm` identifies the randomized group. The number before `q` is the intravenous dose in mg/kg, followed by its interval in weeks. The protocol defines monthly dosing as every four weeks. `interval_days` refers to active infusions. Placebo has zeros in both numeric regimen fields.
- `mean` is the arm's least-squares mean change from baseline. Larger positive changes on each clinical scale indicate greater impairment. `se` is the standard error of that arm mean. `n` counts participants analyzed for that outcome at that visit. The file preserves registry precision and the original sign of change.
- Reusing placebo correlates the five placebo-adjusted contrasts. The tables lack a full covariance matrix across arms, visits and outcomes. Arm means are rounded. For example, 1.102 minus 1.499 gives −0.397 on CDR-SB, while Table S7 reports −0.396 for the fitted contrast at month 18 (90% interval −0.821 to 0.028).

## Limits of this comparison

**Treatment assignment changed during the trial.** The protocol used response-adaptive randomization. After about 300–350 randomizations, a safety amendment stopped assigning APOE ε4 carriers to 10 mg/kg every two weeks. It also stopped treatment for 25 carriers in that arm who had been in the trial for less than six months. In the full analysis set, carrier prevalence was 30% on that regimen, 89% on 10 mg/kg every four weeks and 71% on placebo. The clinical models adjusted for carrier status. Remaining differences in composition, exposure and follow-up limit dose comparisons. The prespecified Bayesian 12-month ADCOMS success criterion was missed (64% probability against an 80% target). See [Swanson et al., trial design, Table 1 and discussion](https://pmc.ncbi.nlm.nih.gov/articles/PMC8053280/).

**The biomarker groups are small.** CSF and PET participation was optional. Across arms there are 87 and 71 CSF p-tau observations at months 12 and 18, compared with 598 and 531 for CDR-SB. The highest-frequency 10 mg/kg arm has only ten p-tau observations per visit. The investigators pooled the 10 mg/kg arms for the paper's main CSF comparison. Registry outcome 7 reports the arms separately. An arm-level association cannot establish within-person mediation. PET measures plaque burden, and CSF Aβ1–42 and p-tau provide indirect information about soluble proteins. These measures do not quantify free toxic protofibrils or tau-dependent synaptic injury.

## Reproduction

From this directory, run `../.venv/bin/python study201.py --check` to validate the existing CSV or `../.venv/bin/python study201.py` to regenerate it. The script reads `../private/disc_201.json`, fetching and caching the public registry record only if missing. It validates arm identities, endpoint labels, visit-specific participant totals, units, dispersion type, complete rows and every month-18 CDR-SB estimate against Table S7. The six Table S4 values are transcribed in the script.

- Registry snapshot SHA-256 `a366280059c2d99f5c82d07897d380700283e6fd46cd949bb7d47ea103225038`
- CSV SHA-256 `10c30ab062fcd07c5d1fb74fc387c0ff60ecaedc555e3ecc5faabe489c58e172`

## Additional clinical visits from Figure S3B

[early201.csv](early201.csv) adds 20 approximate CDR-SB contrasts. A positive `gap` means less worsening on that regimen than on placebo. This file contains placebo minus active adjusted **change** at the same visit. Use [study201.csv](study201.csv) for the individual arm estimates at weeks 53 and 79.

[Swanson et al., supplementary material](https://pmc-oa-opendata.s3.amazonaws.com/PMC8053280.1/13195_2021_813_MOESM1_ESM.zip) provides both the figure and the protocol. Figure S3B shows adjusted mean change and one standard error above and below each mean from a mixed model for repeated measures. Its horizontal axis is in months. Protocol Table 8, panels A and B on pages 100–101, places the core CDR assessments at nominal study weeks 13, 27, 39, 53, 65 and 79. The extracted visits are months 3, 6, 9 and 15. Week 1 is the first dosing week.

[early201.py](early201.py) records the manually read pixel rows of the two error-bar caps for each arm at all six visits. The original 1275 × 1092 PNG is `word/media/image4.png` inside the supplement DOCX, with SHA-256 `28ec69e920e0431ecd841e8403a27fa66b33a1660cfe07705f98046b1be3bd64`. The zero and 2.5-point ticks lie at rows 61 and 536, giving 190 pixels per point. Subtracting each active arm's midpoint row from placebo's midpoint row and dividing by 190 gives the gap. This avoids reading the endpoints of overlapping line segments. Some caps are partly obscured, especially at month 3. The visible ends and the five-pixel thickness of the bars help locate their centers.

Run `../.venv/bin/python early201.py --check` to compare all 20 rows with the recorded coordinates and audit the two visits with tabulated results. Omit `--check` to regenerate the file. At weeks 53 and 79, the largest absolute differences from the corresponding registry estimates were 0.00279 points for 12 arm means, 0.00211 for 12 standard errors, and 0.00242 for ten gaps. These checks support a common estimand. They cannot guarantee the same precision at earlier visits. A one-pixel error in either arm shifts the gap by about 0.005 points. Retaining three decimals for calculation does not imply that precision. Sampling uncertainty is substantially larger than the digitization discrepancies. The same patients contribute across visits and the five contrasts reuse the same placebo estimate.
