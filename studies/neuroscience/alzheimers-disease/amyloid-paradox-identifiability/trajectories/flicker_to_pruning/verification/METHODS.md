# Methods and audit trail

[Results](README.md) · [Analysis](spines.py) · [Figures](plot.py) · [Tests](test_spines.py) · [Source checksums](data/manifest.csv)

## Scope and estimand

[INFERRED BOUND] The target is the probability that a *new*, reversible transmission stall at an identified synaptic contact ends in irreversible failure **before that contact first recovers**. The numerator needs failures occurring during verified episodes. The denominator needs all incident episodes with known first exits, or appropriate competing-risk follow-up for censored episodes. After a recovery, a subsequent loss belongs to another risk period. A sample taken at one time disproportionately represents long episodes when onset times are sampled at random relative to the recording.

[INFERRED BOUND] The search covered PubMed, PMC, publisher supplements, Edinburgh DataShare, Zenodo, Dryad and author code using combinations of amyloid, tau, washout, silencing, longitudinal spine calcium, spine survival, microglial contact, engulfment, depletion, complement and debris. I sought same-contact measurements, then used interventions in separate experiments to test alternative explanations. This is a targeted public-data search through December 2026. A missing public record does not imply the measurements were never made.

[OBSERVED NEURON/PRECLINICAL] [Buchholz et al., Figs. 4–5](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) measured neuronal activity after an acute challenge. [Shankar et al., Fig. 1D](https://sabatini.hms.harvard.edu/sites/g/files/omnuum4056/files/sabatinilab/files/2007_shankar_jnsci.pdf#page=3) measured spine density after ten days with amyloid oligomers and five days in control medium in rat cultures. Their population endpoints cannot resolve individual stall exits. [Hong et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC5094372/) measured complement-dependent effects on structure and hippocampal potentiation in distinct experiments. I used these as published context. [Original human and animal evidence](../PRUNING.md)

[OBSERVED NEURON/PRECLINICAL] The closest public files used for new calculations are below. Only the first two supply longitudinal single-spine calcium measurements with later structural annotations. The remaining studies test parts of the mechanism independently.

| Study | Material actually analyzed | Constraint |
|---|---|---|
| [Gobbo et al., PMID 41902755](https://pubmed.ncbi.nlm.nih.gov/41902755/) | [Ten source CSVs](data/manifest.csv), individual event counts or rates, survival and a separate PS assay | Short recordings, continued extract exposure, no microglial intervention, uncertain S7 linkage |
| [Li et al., PMID 42467781](https://pubmed.ncbi.nlm.nih.gov/42467781/) | [Original archive](activity/raw_data.zip), single-spine ΔF/F samples and morphology, 611 sites at the landmark visit | Learning model, one stimulus response can change independently of transmission |
| [Hristovska et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC9586953/) | [Paired source measurements](contact/data/calcium_paired.csv) | Activity and contact, no fate |
| [Weinhard et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC5964317/) · [Liu et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC8182072/) · [Tremblay et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC2970556/) | [Digitized timelines, mouse-level dots and example field](contact/README.md) | Published graphics have limited resolution and selection |
| [Cangalaya et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC7470825/) | [Two original workbooks](contact/sources/) with contact by fate and randomized intervention | Mouse summaries after laser injury, function missing |
| [Rueda-Carrasco et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) and [correction](https://pmc.ncbi.nlm.nih.gov/articles/PMC11377753/) | [3,358 source cells from 15 workbooks](microglia/observations.csv) | Culture and mouse experiments have no common spine keys across outcomes |

[INFERRED BOUND] I did not join sites across studies, assume equal row order identifies the same spine, infer failed transmission from one event-free minute or treat a position occupied later as proof of return. The [contact audit](contact/README.md) also details the limits of the [Nebeling deposit](https://doi.org/10.5061/dryad.63xsj3v68). Examples and published plots are labeled separately from machine-readable observations. No private source material was obtained.

## Reconstructing the probability from independent arithmetic

[IN-SILICO SIMULATION] Let A be two-year fractional marker decline, f the share of the log decline passing through stalls, r the fraction of surviving contacts stalled, and H the recovery half-time in hours if recovery were the only exit. With steady flows per surviving contact-year, exponential recovery and no replacement, the balance is

$$
L=f[-\log(1-A)/2],\qquad R=8766\,r\log(2)/H,\qquad q=\frac{L}{R+L}.
$$

[INFERRED BOUND] Here L and R are rates per surviving contact, and q is dimensionless. The calculation in [spines.py](spines.py) reads no original model output. A [regression test](test_spines.py) compares the new calculation to [the frozen earlier estimate](../results/first_spell.csv) afterward. The 27 scenarios use A = .06, f ∈ {.10, .65, 1}, r ∈ {.001, .01, .10}, and H ∈ {.25, 1, 24}. These are stress tests, with no probability attached to the assumed inputs. For any chosen q between zero and one and positive L, recovery flow R = L(1−q)/q reproduces the same aggregate loss. Without restrictions on r and H, the rate alone gives no informative bound beyond [0,1] in closure.

[INFERRED BOUND] For the rounded target q₀ = 1/3020 and n ideal independent completed entries, P(at least one loss) = 1 − (1 − q₀)ⁿ. With zero losses the one-sided 95% upper limit is 1 − .05^(1/n). At n = 9,046 this first falls below q₀. Observing no events in such a study would challenge the target under those assumptions. Correlated spines, repeated episodes, misclassification and censoring require a design accounting for those dependencies. No binomial test of q₀ was applied to the proxy endpoints.

## Gobbo data and keys

[OBSERVED NEURON/PRECLINICAL] The unchanged files in [data](data/) are from Francesco Gobbo and Tara Spires-Jones, [Edinburgh DataShare 10.7488/ds/8077](https://doi.org/10.7488/ds/8077), 2026, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). [Article](https://doi.org/10.1111/ejn.70480) · [Repository methods and dictionary](https://datashare.ed.ac.uk/bitstreams/44ae89f4-6e3c-47a4-b6e5-902fa9709b35/download) · [Authors’ code](https://github.com/francesco-gobbo/Astrocyte-proximity-protects-synapses-in-AD). All tables in [results](results/) and figures in [figures](figures/) are new derivations. The paper describes image availability on request. The archive used here gives processed event counts and rates per recording or per session. I did not redetect events from image pixels.

[OBSERVED NEURON/PRECLINICAL] The authors report randomized slice treatment and blinded scoring of structure and astrocyte proximity. Spontaneous event detection used short recordings, typically 60 seconds, and a 2.5σ threshold after trace processing. The experiments compared mock-depleted versus Aβ-immunodepleted human Alzheimer brain homogenate. Immunodepletion need not isolate a single molecular species. Removing amyloid from the input material is different from rescuing a spine after exposure. F6 also varies the glutamate transporter inhibitor TBOA. Only the vehicle arm is used as the main repeat comparison. S5 studied wild-type mice with Aβ+ material according to the dictionary.

[INFERRED BOUND] Use the conjunction of animal, slice and region of interest (ROI) within each source experiment. The reconstruction enforces uniqueness and confirms treatment, sex, linked identifiers, fate, contact and rates where available in both wide and long files. F6 also uses its explicit ROI_ID. F3 and S5 session means were independently recomputed from available per-recording rates. Rounding tolerances are 10⁻⁹ Hz for those means and 10⁻⁸ Hz for S7 links and cutoffs. The event counts remain as published. A missing second recording is never assigned zero. In F3 three POST counts have blank corresponding rates, so the authors’ available-rate average is used.

[OBSERVED NEURON/PRECLINICAL] F3 has 1,513 sites in 46 slices from 18 mice. Of these, 138 lack a structural score, all in Aβ− slices. F6 has 2,958 sites in 60 slices from 26 mice with 18 missing structural scores and seven missing two-hour means. S5 has 136 sites from four mice. F3 reproduces every F4 survival count across 86 slice/proximity groups. F6 reproduces all 119 F7 removal counts. One group (S2509180512, proximal, Aβ− with TBOA) has 21 surviving spines in F6 and 20 in F7. It includes a retained record with no two-hour rate. The individual records are retained. [Structural reconciliation](results/structural_check.csv)

[OBSERVED NEURON/PRECLINICAL] F3 and S7 agree in both early rates for all 667 keys in common. S7 has eight unmatched entries, all from S2405150522. Among the 667, 519 are marked present in F3, 143 absent and five unscored. Dates differ for 77 matched keys. Requiring dates to agree leaves 452 present, 133 absent and five unscored. The one main Aβ+ session-zero candidate with positive S7 signal is S2405150423, ROI6, dated 2024-08-02 in F3 and 2024-07-09 in S7. The tables do not establish which linkage or annotation explains these discrepancies.

[INFERRED BOUND] The main structure analysis respects F3. The sensitivity labeled `S7_priority` treats all 143 conflicts as present, including date discrepancies, deliberately favoring activity. `min_absent` and `max_absent` in [counts](results/counts.csv) permit any resolution of those conflicts and unscored structures while trusting remaining structural labels. These conditional limits apply only to visible absence. For functional follow-up, require positive structural survival plus matched date, rates and IDs. A match is necessary yet still does not verify physical identity. `return_day` flags a matching positive rate after a session zero. Interpret a false flag only with `link` and `date_match`. Empty cells mean unavailable. The 24 h rate column is preserved even where the link was rejected.

## Outcomes and uncertainty

[INFERRED BOUND] Time zero for activity comparisons is the positive baseline. The first-recording screen requires positive average baseline and zero in POST_n. The repeat requires a measured POST2_n. The session screen uses a positive baseline mean and zero mean over all available two-hour recordings. Threshold checks use at most one-quarter, at most one-half and above 100% of baseline. Comparators include the remainder in the same arm. For the F5 probe experiment, compare changes (2 h / baseline − 1) strictly above each slice median against the remainder. The 2,959 F5 spines come from 24 separate slices with no shared slice identifiers with the calcium experiments. PS is a surface signal, without a direct measure of engulfment.

[INFERRED BOUND] For the unadjusted within-slice analysis, discard missing structural scores, compute subgroup absence proportions, subtract comparator from exposed and keep only slices with both groups. Average those differences by mouse and give each contributing mouse equal weight. The 95% intervals are percentile ranges from 20,000 mouse resamples, omitted below five mice. Leave-one-mouse-out estimates and all 2ⁿ sign flips test sensitivity. The latter require symmetry or exchangeability, and do not randomize post-exposure activity. Separate within-mouse treatment comparisons include only animals with both conditions scored. Only four such mice remain in F3 and five in F6 vehicle. The PS interaction compares the within-slice contrasts across treatments among the five paired mice.

[INFERRED BOUND] The adjusted sensitivity fits a linear probability model with a separate intercept per slice, baseline and its square, and pre-exposure astrocyte proximity. The term of interest is the binary group indicator. Demeaning removes slice intercepts. Pooled coefficients weight observations differently from the equal-mouse analysis. Resample whole mice 10,000 times and refit using sums of within-slice cross-products. The output counts full-rank draws. Regression tests compare the accelerated calculation to explicit slice indicators. The random seed for both analyses is 41902755. The threshold choices are exploratory, and these intervals and sign-flip p-values are unadjusted. Regression to the mean and selection on a post-treatment response remain possible.

[INFERRED BOUND] The [learning analysis](activity/README.md) specifies stimulus windows, attrition, alternative thresholds, permutation scheme and bootstraps. The [intervention audit](contact/README.md) specifies digitization, censoring, all 924 balanced randomizations of six of 12 mice and Holm adjustment over the 12 comparisons. The [TREM2 audit](microglia/README.md) covers the correction, normalization, missing linkage, block replication and compatible quiet-to-active transition bounds.

[IN-SILICO SIMULATION] For a counterexample, assume no replacements or false disappearances over a short interval. Write observed disappearance D as the probability F that a contact fails multiplied by the probability C of visible removal given failure. In the first example C = 1 in both arms. In the second, F equals the control disappearance rate in both arms and C = D/F. Inputs are unadjusted post-treatment arm means after direct spine injury, separate from the pre/post randomized contrast. This construction reproduces only mean loss. It does not purport to explain formation, injury, genotype or the other experiments. Relaxing these simplifying assumptions adds more possible explanations.

## Reproduction

Run from the folder containing this file. The reference environment is Python 3.12.14 with [pinned packages](requirements.txt). If needed, create a local environment and install those dependencies first. The default script performs no network access.

```sh
./run.sh
```

The script rebuilds four analyses and three figures, then runs the full verification test suite. Set `PYTHON` to an absolute executable path to choose an environment. The tests use the parent study’s frozen [first-spell result](../results/first_spell.csv) for the numerical comparison. Original inputs remain unchanged.

Optional independent source checks from the same directory use the following commands. The first two need network access. The third uses the included originals with openpyxl and PyMuPDF installed.

```sh
python spines.py --fetch
python microglia/reanalyze.py --fetch
python contact/extract_contact.py
```

The Li analysis checks its local ZIP and rebuilds measurements on each run. See the [contact sources](contact/sources/), [TREM2 manifest](microglia/manifest.csv) and [learning archive checks](activity/source_checks.csv) for provenance.
