# Methods and evidence for the six-month simulation

[Findings](README.md) · [Interactive experiment](lab.html) · [Immune and vascular model](CLEARANCE.md)

This is a deterministic compartment model with human pharmacokinetics, laboratory binding, empirical response delays and alternative clinical observation models. It omits neuronal electrophysiology, local diffusion gradients, explicit multivalent geometry, patient heterogeneity, adherence and individual adverse-event histories. It uses no participant-level records. Trial summaries informed the design, so all checks are retrospective.

## 1. Clinical and assay inputs

The [six FDA visits](../mechanisms/visits.csv) occur at weeks 13, 27, 39, 53, 65 and 79. We use 189 days for month 6 and 553 days for month 18. Positive gaps are placebo minus treated worsening, taken from the reported adjusted contrasts in [FDA Table 6](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144). Rounded arm means can differ slightly from reported contrasts. The alternative FDA population overlaps the main population. It provides sensitivity data, not replication.

[Horie et al., CTAD slide 8](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/CTAD-2025/Horie-et-al_Effects-of-LEC-on-PF_CTAD25-final.pdf?hash=304348d8-7554-4f86-97fb-c184adfe48ae#page=8) report total free plus bound CSF protofibril (PF) percentage changes. The [conference abstract](https://pmc.ncbi.nlm.nih.gov/articles/PMC12725903/) describes a trial subset. Normalizing both arm baselines to 1 gives placebo U = 1.19, 1.29 and treated M = 1.59, 1.45 at months 12 and 18. The reported p-values are 0.0126 and 0.2774. We treat group percentage changes as representative concentrations, use days 371 and 553 for these visits and linearly interpolate U.

The **replay** scenario interpolates M between baseline and the two later means. The **early** and **late** scenarios add 0.40 to U by day 91 or increase the excess from zero on day 189 to 0.40 on day 371. Both reach the same final excess of 0.16. **Common** sets M = U with no treatment-specific extra supply. It misses the later treated means when clearance rates are equal, and serves as a forward sensitivity. The PF trajectories are compartment proxies. No conversion of plaques to molecular mass is implied. Other oligomers have a common, constant drive of 1 in both arms. Their assays cannot inherit the PF trends.

The three biomarker comparisons use [PMDA Tables 54–56](https://www.pmda.go.jp/files/000267068.pdf#page=74) and [the study's transcription](../mechanisms/markers.csv). For the month 13 PET visit use day 553 × 13/18. These subsets have distinct samples. The estimates lack the joint covariance needed for formal multivariate comparisons.

## 2. Exposure and exchange

[kinetics.py](kinetics.py) implements the two-compartment reference subject in [Majid et al., Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC11646937/). This 72 kg male, albumin 43 g/L, non-Japanese, antibody-negative reference uses the Process A multiplier 1. We simulate 720 mg intravenously over one hour every 336 hours from time zero. These are experimental inputs consistent with the [trial](https://pubmed.ncbi.nlm.nih.gov/36449413/) and [label, sections 2 and 11](https://dailymed.nlm.nih.gov/dailymed/fda/fdaDrugXsl.cfm?setid=9d1ff786-e577-410a-a273-c4d7d0e4e975&type=display). There is no dose optimization.

Let X and Y be central and peripheral drug amounts in mg, S = X/V1 the serum concentration in mg/L and R the CSF proxy in ng/mL. Use hours for this block, V1 = 3.24 L, V2 = 2.00 L, CL = 0.0154 L/h, Q = 0.00718 L/h. The antibody mass is approximately 150,000 g/mol.

```text
J = Q (X/V1 − Y/V2)
X′ = infusion − CL S − J            Y′ = J
R′ = log(2)/(24 h_eq) × (1000 r S − R)
CSF proxy in nM = R / 150
```

All amounts start at zero. A matrix exponential propagates the linear system exactly over each constant-input segment. A late-cycle mean serum level of 139.15 µg/mL follows from 720/(336 CL). This is a fixed reference individual. The model predicts a seventh-dose serum peak of 287 µg/mL and AUC over that interval of 46,502 µg·h/mL versus 307 ± 70.2 and 37,700 ± 9,110 reported in [PMDA Table 16](https://www.pmda.go.jp/files/000267068.pdf#page=34).

**Calibration and challenge.** Solve for r and the equilibration half-time h_eq in days from the two absolute MAD4 mean CSF measurements only. The ratio of early to late concentrations determines the lag, then the absolute level determines r. [Logovinsky et al., Tables 4–5](https://pmc.ncbi.nlm.nih.gov/articles/PMC4822297/) group late samples as days 10–14. PMDA specifies day 14 after dose seven for this regimen. We use 24 and 336 hours after infusion start. The small MAD4 group had six treated participants. The modeled serum means of 250 and 66 µg/mL at those times are above the measured 211 and 37.5. We never force the serum ratios to match.

| CSF, ng/mL | Observed mean ± SD | Two-point fit | Slower transfer | Bulk washout |
|---|---:|---:|---:|---:|
| 10 mg/kg every 14 d, dose 7 + 24 h | 263 ± 106 | 263 | 203 | 318 |
| Same, late sample | 116 ± 109 | 116 | 150 | 110 |
| 15 mg/kg single dose + 24 h | 96.3 ± 45.1 | 234 | 97 | 325 |
| 3 mg/kg every 28 d, dose 4 + 24 h | 25.0 ± 13.3 | 56 | 31 | 74 |

The fit gives r = 0.00155449 and h_eq = 0.99445 days. The slower model uses 3 days with r unchanged, selected after inspecting the additional groups. The third calculation tests 1.2 fluid volumes/day, h_eq = 0.578 days, from [Johanson et al., Table 4](https://pmc.ncbi.nlm.nih.gov/articles/PMC2412840/). [Silverberg et al.](https://pubmed.ncbi.nlm.nih.gov/11723260/) measured ventricular CSF production at 0.20 ± 0.06 mL/min in seven people with AD. Bulk flow, antibody exchange, and antigen clearance can differ. The fit has two parameters and two calibration means. The additional groups expose its limitations.

## 3. Finite drug and target pools

The local drug D in nM is driven by serum with the same exchange lag as R. A multiplier m changes the supply to this compartment relative to CSF. In the absence of uptake D = m R/150. There is no assumption that lumbar CSF and free synaptic interstitial fluid are equal in humans. Site access spans 0.03, 0.1, 0.3, 1 and 3. These are stress values without probabilities. They can represent differences in partition or competition from sinks omitted by the model.

Let F and C denote free and complexed material in multiples of untreated baseline. B₀ is the hypothetical baseline concentration of accessible sites in nM. Initially F = 1 and D = C = 0. Use days below. With k_e = log(2)/h_eq and S in mg/L,

```text
j = k_on D F − k_off C
D′ = k_e (m r S × 10⁶ / 150000 − D) − B₀ j
F′ = M′ + k_f M − k_f F − j
C′ = j − k_c C
```

The source M′ + k_f M produces M exactly for equal removal rates. With unequal clearance the treated total deviates from M. The untreated solution has zero drug and source U′ + k_f U. Binding cancels from both (F + C)′ and (D + B₀ C)′. Complex clearance removes both partners. Serum is a reservoir with negligible feedback from this compartment. There is no explicit recirculation of antibody, saturable barrier transport, plaque competition or competition among the alternative targets.

| Material | Association /M/s | Dissociation /s | Ratio in nM | Basis |
|---|---:|---:|---:|---|
| Small Aβ42 PF | 5.3 × 10⁵ | 4.5 × 10⁻⁴ | 0.849 | [Söderberg et al., Table 6](https://pmc.ncbi.nlm.nih.gov/articles/PMC10119362/) |
| Large Aβ42 PF | 7.6 × 10⁵ | 1.1 × 10⁻⁴ | 0.145 | Same assay |
| Synthetic Aβ40(S26C)₂ | 2.28 × 10⁶ | 3.25 × 10⁻³ | 1.425 | [Yang et al., Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC12255133/), two replicates, immobilized antibody |
| Crosslinked Aβ42, 2–3, 6–8, 8–12 units | 5.3 × 10⁵ assumed | Calculated | 270, 67.3, 29.1 | [PMDA §3.1.1.1](https://www.pmda.go.jp/files/000267068.pdf#page=13), equilibrium data |

Use k_on times 86400 × 10⁻⁹ and k_off times 86400. The ratio of mean rate constants differs slightly from the mean measured apparent first-arm affinities (0.97 and 0.16 nM). These are reduced one-site representations of multivalent binding on laboratory surfaces. For the equilibrium-only targets we borrow the smaller PF association rate and infer dissociation. Multiplying both rates by 0.01, 0.1 or 10 tests kinetic sensitivity. The variability and different extraction methods in [human tissue binding work](https://doi.org/10.1002/alz.71350) limit transportability.

**How much target?** [Noguchi-Shinohara et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12010060/) report 0.110 ± 0.056 pg/mL of PF immunoreactivity in 34 amyloid-positive MCI participants. [Savage et al., cohort 2](https://pmc.ncbi.nlm.nih.gov/articles/pmid/24553930/) report 1.52 pg/mL of oligomer signal in 40 AD cases in a different assay. Treating pg/mL as literal mass and dividing by particle g/mol gives nM. One unit per 100 or 500 kDa PF gives 1.1 × 10⁻⁶ or 2.2 × 10⁻⁷ nM. The stabilized dimer uses 8,660 g/mol. Crosslinked sizes use 2.5, 7 and 10 times 4,514 g/mol as representative masses. These are deliberately separate alternatives. Assay standards do not count sites or establish local abundance. Sensitivities multiply the load by 10³, 10⁵ and 10⁶. In the common-source small-PF model, increasing the load a millionfold to 1.1 nM reduces capacity from 0.360 to 0.230.

**How fast is removal?** [Mawuenyega et al.](https://www.sciencemagazinedigital.org/sciencemagazine/20101224?pg=62) estimated human Aβ42 fractional clearance of 5.3%/h in AD and 7.6%/h in controls. We borrow 1.272/day as a first-order proxy. Human PF and antibody-complex turnover are unknown. Common-source sensitivities use 0.05, 0.25, 1.272 and 1.824/day and k_c/k_f of 0.1, 1 or 3. Slow complex clearance can accumulate bound material and reduce sustained removal of free antigen. Read the resulting totals as predictions to check against measured totals.

## 4. Biochemical changes and downstream injury

[pathways.py](pathways.py) defines q as fractional reduction of the modeled component of ongoing injury. Negative values are allowed. The direct driver is 1 − (F + ρ C)/U with ρ = 0, 0.3, 0.5 or 1. The filter for delayed response is q′ = (driver − q)/τ with q(0) = 0. A zero lag means immediate tracking. [Shankar et al., Fig. 1C–D](https://sabatini.hms.harvard.edu/sites/g/files/omnuum4056/files/sabatinilab/files/2007_shankar_jnsci.pdf#page=3) describe spine recovery in rat hippocampal slices. Assuming 0.75 spines/µm as the fixed recovered level, 0.26 at washout and 0.60 five days later gives τ = −5/log[(0.75−0.60)/(0.75−0.26)] ≈ 4.22 days. This is a derived developmental slice proxy. Tests include 0, 14, 28 and 90 days.

An independent response uses Dⁿ/(Dⁿ + IC₅₀ⁿ) with D = m R/150, n = 0.5, 1 or 2, the same lag and [PMDA §3.1.1.5](https://www.pmda.go.jp/files/000267068.pdf#page=15) attachment potency. No PF binding multiplier is applied again. The adjacent mouse slice experiment used 1,000 nM Aβ challenge with 2 or 20 nM lecanemab. Only the higher concentration showed significant rescue relative to Aβ alone. The concentration in that assay cannot be treated as a human threshold.

### Alternative tau mechanisms

Let g(t) be the fraction of new tau input suppressed. We test an instantaneous step, fractional fitted plaque removal, or 1 − F/U for either reference PF. Compare no delay with delayed copies of those inputs, assigning zero suppression before onset. The assumption of one-for-one suppression is deliberately generous. Define G(t) = ∫g(s) ds/365.25 and v in reciprocal years.

```text
T_placebo = exp(κ t / 365.25)       T_treated / T_placebo = exp(−v G)
q_stock = 1 − exp(−v G)
q_events = 1 − (1 − g) exp(−v G)
q_soluble′ = log(2) (g − q_soluble) / 23
```

The first equation follows when the untreated gross rate is v and a common clearance rate δ gives κ = v − δ. The main example sets δ = 0, v = κ. The second weights incident events proportional to the current formation rate times burden. The last replaces aggregate toxicity with a soluble pool starting at equal levels, using the [23 ± 6.4 day human tau labeling half-life](https://pmc.ncbi.nlm.nih.gov/articles/PMC6137722/). That value does not measure tangle clearance, seeding or the half-life of plasma p-tau181.

[Meisl et al., Fig. 3 and Results](https://discovery.ucl.ac.uk/id/eprint/10137920/1/sciadv.abh1448.pdf#page=4) used several human modalities to estimate an effective rate near 0.14/year. We test 0.08 and 0.22/year as further published estimates, with no claim that these define a human confidence interval. Evidence for local replication after Braak III motivates including a zero-path-length comparison. Large v with compensating δ or nonlinear injury from total burden changes the result. For example, injury proportional to T raised to a power n gives precisely the stock prediction with v multiplied by n.

The delay grid adds a travel time L/s to one cellular lag, keeping existing in-transit injury active. L = 0, 10, 50 or 100 mm is hypothetical. [Mercken et al.](https://pubmed.ncbi.nlm.nih.gov/8613759/) measured bulk physiological mouse optic-axon tau movement at 0.2–0.4 mm/day. [Stancu et al., Fig. 2](https://doi.org/10.1007/s00401-015-1413-4) observed seeding and impaired function by 10 days in P301S mouse slices. [Mueller et al., Fig. 7](https://www.nature.com/articles/s41598-025-21920-8#Fig7) report lower excitatory synapse density at 28 days after human AD-derived tau exposure in cultured mouse neurons. We use 0, 10 or 28 days as alternatives, never add the two experiments together and infer no minimum human latency. No verified human time from one new seed to a dead synapse was available.

## 5. Conditional clinical bounds and tests

Let P(t) be the piecewise-linear placebo CDR-SB change through the six [FDA visits](../mechanisms/visits.csv), starting at zero. Let f be the constant share of its instantaneous increase due to the pathway. Then

```text
C(t) = ∫ q(s) dP(s)              predicted gap = f C(t) − α Z(t) − β A(t)
```

C is the result at f = 1 without clinical penalties. The [clearance equations](CLEARANCE.md) define Z as a transient response to plaque removal and A here as the active treated fraction with MRI edema or effusion. The default α = β = 0 leaves both sensitivities out of the main result. A negative C represents possible worsening. The required share is the target divided by C for C > 0. A share above one is inadmissible. Negative inputs remain visible rather than being clipped. The model assumes a nonnegative placebo trajectory with no compensating clinical improvement, a stable proportional relationship between injury and worsening, and no effect on other causes. Without these restrictions there is no such upper bound.

**Why a day-one stop bounds accumulated tau.** If g ≤ 1 and v ≥ 0 then G(t) ≤ t/365.25 and q_stock ≤ 1 − exp(−vt/365.25). A nonnegative dP preserves that inequality. Integrating gives the maximum for that v and P. Within any interval of unknown nonnegative worsening, placing all the worsening at the end maximizes its contribution because this envelope is nondecreasing. At v = 0.22/year, keeping weeks 13 and 27 gives at most 0.04761 points. Dropping the week 13 constraint gives at most 0.06736. These are envelopes for the specified model and point inputs, not confidence bounds. The rate needed for a given gap is a scalar root of C(189) minus that gap. The roots at the marginal interval endpoints are sensitivity calculations only.

**Uncertainty.** For a fixed kinetic scenario the interval of shares intersecting all six reported marginal intervals is the intersection of 0 ≤ f ≤ 1 with lowᵢ ≤ f Cᵢ ≤ highᵢ. Empty intersections use blank cells. This is descriptive and has no simultaneous coverage guarantee. For an extra week 27 check, write the day-one full-share capacity as (a−b) P₁₃ + b P₂₇, with a and b the exact mean q on the first two intervals. Using the triangle inequality, a bound on the standard error of gap minus capacity is SE_gap + |a−b| SE₁₃ + b SE₂₇, independent of the unknown correlations. SE_gap is approximated from the printed interval width divided by 3.92. The output `approx_low_contrast_minus_linear_cap` subtracts 1.96 times that bound. It assumes fixed v, linear interpolation, normal errors, unrounded inputs and no uncertainty in the biological model. It is an exploratory diagnostic without multiplicity adjustment. It must not be used to claim rejection of tau biology.

**Other observation models.** For kinetic shape alone we also compare (i) f set from the week 79 contrast and the observed placebo curve, (ii) an instantaneous functional difference proportional to q(t) scaled at week 79, and (iii) a constant gain on the integral of absolute avoided exposure scaled at week 79, with no intermediate clinical inputs. In (iii) integrate the filtered U−F for direct PF and exp(κt/365.25) q_stock for tau. The last two readouts have unconstrained gains. None of these calibrations is prospective validation. The paired-pathway calculations solve a two-by-two system for shares matching weeks 27 and 79. Both shares must be nonnegative and sum to at most one. A remaining share belongs to unchanged causes. Invalid solutions remain labeled in the output.

[The biomarker checks](challenges.py) scale simulated soluble response to the final plasma p-tau181 gap, absolute tau burden difference to final meta-temporal PET gap and the direct relief or its integral to the final neurogranin gap. The separate literal plasma calculation divides the interpolated contrast by the placebo baseline 3.740 pg/mL plus interpolated placebo changes of 0.230, 0.278 and 0.201. These are assumed observation functions. The analysis does not treat an injury marker as a validated mediator.

**Synaptic marker illustration.** [Vanderlinden et al., Fig. 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC11848342/) report a 6.0% decline in hippocampal Braak II SV2A tracer SUVR over two years in amnestic MCI (30 at baseline, 21 at follow-up). The model uses decay constant λ = −log(0.94)/(2 × 365.25). With all marker loss driven by the pathway, the modeled difference per 100 baseline units is 100 exp(−λt) [exp(λ∫q ds)−1]. For the target illustration use q = 0.172/0.626 constant. PET reflects tracer binding, and signal can change without changes in synapse counts. This secondary translation uses a separate cohort and does not establish a clinical slope.

## 6. Reproduction and output guide

From this directory use Python 3.12 and the packages in [requirements.txt](requirements.txt). The numerical rebuild uses only the adjacent [visits](../mechanisms/visits.csv), [biomarker table](../mechanisms/markers.csv) and local parameters. The optional source checker also compares the [soluble table](../dual/soluble.csv). The offline lab needs only its HTML file to run. Keep the report and data beside it for local links.

```sh
uv run --no-project --python 3.12 --with-requirements requirements.txt sh run.sh
# Optional PDF checks require Poppler. Omit --fetch when the public PDFs are cached.
uv run --no-project --python 3.12 --with-requirements requirements.txt python verify_sources.py --fetch
# Optional offline browser regression, with Chrome installed.
uv run --no-project --python 3.12 --with playwright python smoke.py
```

[verify_sources.py](verify_sources.py) checks hashes and selected passages in nine public PDFs. It checks all six primary and sensitivity FDA visits, PK and CSF anchors, PF and dimer binding, PMDA potency, treated and placebo soluble totals, PET contrasts at months 6–18, and ARIA-E data. The remaining papers, figures, inferred masses, lags and clinical assumptions are documented above. The PDF audit does not verify all scientific assumptions.

The internal time step is one hour. [Binding](kinetics.py) uses a second-order, L-stable two-stage singly diagonally implicit Runge–Kutta method. Each stage reduces to a scalar quadratic for complex concentration after the two conservation equations eliminate free concentrations. A rationalized smaller root avoids cancellation. There is no clipping. The solver rejects nonfinite states and negative concentrations beyond numerical tolerance. [Response filters](pathways.py) integrate a piecewise-linear input analytically. Remaining integrals use trapezoids. Sudden switches have up to one grid step of timing uncertainty. [Numerical tests](test_physics.py) include a separate continuous five-state Radau solution with appreciable target consumption, unequal clearance, step halving over 553 days, zero exposure, equal-clearance conservation, independent tau quadrature and endpoint normalization. [Clearance tests](test_clearance.py) check analytic solutions and the survival convolution.

| Output | How to read it |
|---|---|
| [Summary](results/summary.json) | Fitted exposure, reference pathways, rate and potency thresholds, time envelopes, mixtures and biomarker checks. The four serum/CSF pairs follow the calibration table order. |
| [Binding](results/binding.csv) | 1,944 settings from three exchange models, six target alternatives, supply, response, turnover, load and fixed-affinity speed tests. One-factor challenges supplement the access and source grid. Counts have no probability interpretation. |
| [Access](results/access.csv) | Minimum supply multiplier by 18 bisections over [0,8]. Blank means no crossing found below 8. This search interval is computational, with no biological status. |
| [Tau](results/tau.csv) | 180 day-one scenarios for stock or event injury. Zero distance uses one speed placeholder. A final step after day 189 gives no early protection. |
| [Responses](results/response.csv) | Synaptic lag sensitivity and independent attachment assay scenarios. |
| [Visits](results/visits.csv) | Primary and alternative FDA estimates, full-share capacities and scaled comparisons. The bounded week 79 fit is blank when the share would exceed one. In other summary tables `week27_scaled_to_79` retains positive algebraic extrapolations even above one. Check `fraction79` first. |
| [Predictions](results/predictions.csv) | Selected days for the two reference PF models. `tau_stock_relief` denotes the separate complete-arrest comparison. |
| [Clearance](results/clearance.csv) | PET, immune and ARIA-E sensitivities. |

[experiment.py](experiment.py) embeds precomputed visit responses in [lab.html](lab.html). Activity retained by complexes enters the direct calculation affinely, so interpolation between 0 and 1 is exact up to rounding. The share and penalty controls also act linearly. Tau input choices use fixed reference exposures to let the direct settings vary independently. The [offline browser check](smoke.py) exercises every selector, both sliders, reset and the desktop and phone layouts.
