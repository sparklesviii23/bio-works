# Cardiac research V2 — execution brief for the principal investigator

Work in /Users/vii/Projects/bio/cardiac-death-mathematics. Execute this assignment end to end using the existing repository. The requested output consists of two corrected papers, real human data analyses, reproducible simulation experiments, complete mathematical proofs, a Lean 4 project, and a critical assessment of what each result establishes. Begin with the existing files. Do not spend the first iteration generating a replacement project scaffold.

## 1. Decisions the research must support

**Paper A.** Determine when most sudden cardiac deaths (SCDs) occur above the 35% left ventricular ejection fraction (LVEF) threshold. Separate population composition, individual absolute risk, observation time, incomplete measurements, competing mortality and treatment selection. Estimate what is identifiable in each population. Test whether any proposed improvement over continuous LVEF survives external validation.

**Paper B.** Determine which mechanisms best explain human Brugada syndrome (BrS), what distinguishes them, which mechanisms may coexist, and whether causal uniqueness is identifiable. Give separate answers for the type 1 ECG phenotype, the underlying electrical and structural substrate, initiation of ventricular fibrillation (VF), persistence of VF and variation between people. A mechanism explaining one endpoint need not explain the others.

**Common theory.** Determine whether the observation and identifiability mathematics genuinely connects these problems. State a shared theorem only if it yields a testable restriction or nontrivial conclusion in both applications. Otherwise maintain independent papers.

Pursue complete solutions, including rigorous disproofs where appropriate. A proof about a mathematical model establishes an implication conditional on its assumptions. Human causal conclusions require additional evidence. Never claim a unique biological cause merely because one simulator fits best. Do not require a positive result, novelty, a single mechanism, or a specific percentage of successful formalization.

## 2. Establish the baseline and preserve the work

1. Read applicable project instructions, inspect Git status and preserve uncommitted changes. Create a versioned snapshot or manifest with hashes before edits. Do not reset the repository, overwrite original raw data or commit restricted records. Keep inputs read-only and store derived data separately.
2. Read both manuscripts and supplements, scripts/run_cardiac_analysis.py, scripts/generate_figures.py, results/cardiac_analysis_results.json, results/theorem_status_table.json, results/numerical_claims_audit.csv, tests, validation, literature, and formal_verification/CardiacResearch.lean plus all imported files. Inspect reproduce_all.sh before running it.
3. Reproduce the baseline independently. Capture versions, random seeds, commands, exit codes, hashes and error logs. Identify hard-coded values, imported results, manual transcriptions, placeholder outputs, synthetic data and missing sources. Trace each empirical number to a table, figure, denominator, endpoint, time horizon and original source.
4. Create a claim ledger with stable IDs for every theorem, proof step, empirical result and causal interpretation. Track dependencies, version, source, status, limitations, reviewer and exact evidence location. Reopen downstream conclusions when a dependency fails.
5. Freeze an analysis plan before examining new outcomes. Record prior exposure to published results. Timestamp amendments and mark exploratory findings. Separate source replication, exploratory model development, locked evaluation and independent validation.
6. If resources permit, use independent agents for clinical extraction, survival analysis, electrophysiology, mathematical proof, Lean formalization and adversarial review. Give each a distinct work area. The lead must reconcile discrepancies. If independent review is unavailable, clearly label the checks as self-review.

## 3. Source and data acquisition

Find primary studies, supplements and data dictionaries through PubMed, Europe PMC, Crossref, repositories, trial registries and research data portals. Check updates, errata, withdrawals, duplicate participants and overlapping registries. Verify current professional guidance and preserve clinical context for historical cohorts. Save search strings, dates, selection counts and exclusions. Do not label the review systematic unless its process supports that description.

Start with these sources, verify their details and follow citation chains.

### Paper A

- Oregon SUDS, PMID 16545646. https://pubmed.ncbi.nlm.nih.gov/16545646/
- Fingesture, PMID 41313719. https://pubmed.ncbi.nlm.nih.gov/41313719/
- PROFID, PMID 39378245. https://pubmed.ncbi.nlm.nih.gov/39378245/
- Maastricht registry, PMID 12831814. https://pubmed.ncbi.nlm.nih.gov/12831814/
- Check ARIC, CHS, MESA, Framingham, BioLINCC, UK Biobank, applicable PhysioNet collections and relevant trial repositories. Verify adjudicated endpoints, timing and access individually. Hospital mortality and diagnostic ECG labels do not substitute for adjudicated community SCD.

### Paper B

- Research-only Brugada ECG Database, Zenodo record 3266179. https://zenodo.org/records/3266179
- Same-patient ECG imaging and electrophysiological substrate, PMID 25810336. https://pubmed.ncbi.nlm.nih.gov/25810336/
- Human VF imaging, PMID 39624903. https://pubmed.ncbi.nlm.nih.gov/39624903/
- RVOT voltage mapping, PMID 28472282. https://pubmed.ncbi.nlm.nih.gov/28472282/
- Histopathology and connexin evidence, PMID 26516000. https://pubmed.ncbi.nlm.nih.gov/26516000/
- BRAVE randomized trial, PMID 40294736. https://pubmed.ncbi.nlm.nih.gov/40294736/
- Genetics and curation, PMIDs 38426305, 29959160 and 38747976.
- Background reviews, PMIDs 40505939 and 39355588. Separate animal-model evidence from human evidence.
- Search for newer independent human cohorts, opposing findings, null results, same-person longitudinal or paired measurements, and alternative interpretations of imaging reconstructions.

### Data access and reality checks

Prioritize actual research-permitted human data analysis in the first work session. For Zenodo, inspect metadata, current and earlier versions, file formats, data-use requirements and the cited DOI. Download authorized files, verify checksums, and cite the record as required. Independently count people, visits and ECGs. Do not assume the advertised 119 patients all have usable data, outcomes, raw waveforms, controls or maps.

For each source record whether it contains raw signals, derived features, repeated observations, patient-level measurements, digitized figures, summary tables or only narrative findings. Verify units, age ranges, sex and ancestry coverage, subgroup definitions, missing codes and label provenance. Confirm whether correspondence across modalities is available at the same person, region and time. Avoid linking records across sources without authorization.

Use approved access only. Do not bypass applications, accept agreements on the user's behalf, contact investigators, publish data or submit anything externally. Do not attempt reidentification. Keep row-level records, credentialed files and identifiers out of reports, Git and third-party services. Apply source-specific disclosure controls. For restricted data, record exact access requirements and proceed with the accessible analyses. Make a separate reproducibility path for authorized researchers.

If human records are unavailable for a particular calculation, extract compatible published summary statistics with denominators and sampling uncertainty. Preserve the distinction between reconstructed and observed values. Never synthesize patient records from marginal tables and describe them as observed. Never count the combined populations of overlapping studies as unique patients.

## 4. Paper A — repair the evidence and estimands

### A. Reconstruct the apparent paradox

Define the population, index date, risk horizon t, exposure window, high-risk stratum H, low-risk stratum L, SCD adjudication and competing outcomes. Use LVEF ≤35% versus >35% as the initial comparison. Do not label everyone above 35% as having preserved LVEF. Analyze conventional narrower strata where data permit. Keep primary and secondary prevention, ICD status, clinical indications and treatment eras distinct.

For high-risk prevalence π and same-horizon cumulative SCD incidences rH(t), rL(t), prove the population identity

    share_L(t) = (1−π) rL(t) / [π rH(t) + (1−π) rL(t)].

Derive the exact majority criterion with positivity and denominator assumptions. Cover ties, zero events, empty strata and zero risks without illegal division. Generalize to multiple strata and continuous LVEF via integration. Explain why computing the share from the same counts is an accounting identity. It cannot by itself estimate how much of a biological phenomenon was causally explained.

To quantify population composition, specify a defensible reference population, common follow-up, covariate support and standardization estimand. Compare standardized event shares under alternative population compositions and risks. Show reference dependence and uncertainty. Where decomposition depends on order, report both orders or a justified symmetric decomposition. Avoid arbitrary percentages of a vaguely defined residual.

### B. Correct the PROFID follow-up error

Verify all extraction against the paper, methods and supplementary tables. Reproduce 1,193/25,058 and 1,567/107,603 among non-ICD patients. Check mean follow-ups of 46.5 and 57.6 months. Label their crude ratio of about 3.27 as a ratio of observed proportions over differing follow-up. Label 1,567/2,760 as a share of recorded events in that sample. Do not present either as a common-time clinical risk comparison.

Determine whether the reported events include resuscitated arrests or other composites. Keep ICD therapy separate. Obtain published or authorized patient-level estimates at common horizons such as 12 and 36 months. Verify whether each estimate is a pooled prediction, crude observed cumulative incidence or standardized model output. Use compatible population weights. Do not combine model-based estimates with unrelated denominators without justification. Account for covariance or show a sensitivity analysis. Do not infer survival curves or exact person-time rates from means alone.

When individual time-to-event data permit, compute cumulative incidences using Aalen–Johansen, with explicit handling of competing death, censoring, delayed entry, administrative horizons, time-dependent exposure and treatment changes. Check whether cause-specific and subdistribution estimands answer different questions. Verify any weighting assumptions and examine informative censoring. Give interval estimates using appropriate clustered resampling. If the required fixed-horizon contrast is unidentified, provide bounds or label it unavailable.

### C. Repair missingness and selection claims

Reconstruct the full sampling flow in Oregon and Fingesture. Verify the preliminary counts of 121/714 and 716/5,869 with measured pre-event LVEF, eligibility for each denominator, time since imaging and ascertainment at death. Check whether excluded records were actually eligible to have LVEF observed.

Define q as the observed fraction among eligible cases and θobs as the observed low-LVEF proportion. Prove the unrestricted missing-data interval

    [q θobs, q θobs + 1−q].

Show attainability of both ends and every intermediate value, or specify the finite-sample discrete set. Treat q=0 separately. Reverse endpoints correctly when converting to the share above 35%. Distinguish lack of identification from sampling error. Provide confidence regions for the partially identified quantity where feasible.

Evaluate monotone selection in both plausible directions, selection odds sensitivity, informative testing history, temporal drift and measurement misclassification. Calculate the tipping point for a majority conclusion. Do not assume missing at random without justification. Explain why data from SCD cases alone cannot identify population risks without noncase denominators.

### D. Reassess the pooled 72% claim

Reproduce the original calculation and its 47.7%–87.9% interval and I² near 98.8%. Check whether the three sources even estimate a common quantity. Compare source populations, missingness, measurement windows, selection by ICD status, case definitions and observation times.

Prefer separate estimates when pooling is unjustified. If defensible, predefine the estimand and weighting. Include sensitivity to transformations, between-study variance and small-study interval methods. Explain the limitations of three studies. Do not interpret the pooled estimate as a universal majority. Do not pool incompatible cohorts solely to increase precision. Show unpooled results and missingness bounds prominently.

### E. Test remaining clinical and statistical claims

- Recalculate the example positive predictive value at 54 events per 100,000 per year and 90% sensitivity/specificity. State that this is a hypothetical illustration at a specified prevalence. Vary specificity and prevalence. Do not call the illustrative PPV a universal ceiling.
- Establish exactly when classical measurement error attenuates a linear slope. State independence, moments, mean assumptions and slope sign. Give counterexamples for differential errors. Do not extend linear attenuation automatically to hazard models or dichotomized LVEF.
- Separate ranking, calibration, clinical utility and treatment benefit. Quantify uncertainty in the available evidence. Check censoring and event definitions for each metric.
- Distinguish within-stratum from across-population discrimination in PROFID. Do not infer whole-population discrimination from restricted-range results.
- Keep sudden death, adjudicated arrhythmic death, cardiac arrest, device therapy and all-cause mortality separate. Provide causal diagrams for observation, device selection, confounding and competing mortality. State which causal quantities cannot be learned.

### F. Retrospective prediction if eligible data exist

Require pre-index LVEF, follow-up, validated endpoints and a defensible population at risk. Predefine minimum precision and effective sample size using event counts. Compare continuous LVEF and a threshold baseline against parsimonious nonlinear or competing-risk models. Use the same people, time horizon and outcome. Keep repeated visits and family groups together. Fit preprocessing and imputation only inside training folds. Protect a temporal, geographic or study-level holdout. Never use the final test cohort for model selection.

Report discrimination, prevalence-aware precision–recall, censoring-adjusted Brier score, calibration slope and intercept, observed-versus-expected plots and paired uncertainty at common horizons. Check subgroup sample size and calibration. If no eligible independent cohort exists, report internal validation only. A published benchmark is not a new model fitted by this project. No clinical deployment or patient-specific recommendations.

## 5. Paper B — decide what the human evidence can distinguish

### A. Specify the scientific hypotheses before fitting

Write a causal diagram and an explicit table of competing explanations:

- D: activation delay or conduction abnormality is dominant.
- R: abnormal recovery or repolarization is dominant.
- S: structural substrate is upstream or independently informative.
- C: coupled electrical and structural effects within people.
- M: heterogeneous subgroups, potentially with different dominant processes.
- N: available measurements and their errors cannot discriminate the proposed explanations.

These descriptions are not automatically mutually exclusive. Define nested and overlapping models, which effects are constrained to zero, which terms are shared, which quantities are measured and which are latent. Specify falsifying observations for each mechanism and each endpoint before examining held-out outcomes. Do not treat fibrosis, conduction delay and recovery gradients as interchangeable variables.

Separate a causal driver from a mediator, a consequence, a correlate and a marker of measurement quality. Distinguish substrate, trigger and propagation. Explain where mechanisms may differ across patients, episodes or scales. Compare a coupled model with a mixture using person-level joint distributions, not simply differences across study averages.

### B. Human evidence extraction

For each study verify the diagnostic definition, spontaneous versus provoked phenotype, symptomatic status, previous VF, ascertainment pathway, control group, sex and age distribution, family clustering, medication context where available, recording modality, timing, endpoint and blinded adjudication. Distinguish BrS from an isolated ECG pattern or phenocopy.

Extract sample sizes separately for enrolled people, analyzable people, recordings, regions and VF episodes. Do not treat electrodes, episodes or pixels as independent patients. Verify specifically the denominators behind reported 19/21, 0/6, 8/10 and 100% spatial overlap. Determine which findings came from selected analyzable episodes. Report uncertainty and selection bias. Check registry overlap by center, time and investigator.

Compare direct human measurements, ECG imaging reconstructions, invasive maps, histology, CMR, genetics and outcome studies. Record whether activation and recovery were measured in the same people and anatomical locations. Assess mapping resolution, inverse reconstruction, phase estimation, reference choice, filtering, spatial smoothing, registration and shared error.

Determine whether recovery time contains activation time algebraically. Where appropriate, evaluate activation–recovery intervals and their sensitivity to shared timing error. Examine whether apparent spatial overlap exceeds chance under realistic correlated spatial nulls when maps are accessible. Preserve anatomy and spatial dependence. Do not infer within-person co-localization by overlaying unrelated cohort averages.

Review randomized intervention evidence separately. Distinguish effects on VF recurrence in selected participants from evidence that one pathway is causal or exclusive. Analyze plausible off-pathway effects, competing explanations and selection. Do not infer the origin of disease directly from an effective intervention.

Recheck genetic yields, pathogenicity classifications, ancestry and overlap. Separate diagnostic yield from heritability and penetrance. Do not count variants of uncertain significance as confirmed causes. A negative test does not identify a physiological mechanism.

### C. Real human dataset execution

Run a reproducible exploratory and confirmatory analysis on the accessible human Brugada dataset. Produce a machine-readable data dictionary and a cohort flow table before modeling. Identify whether the available columns contain measurements capable of distinguishing the hypotheses.

If only derived ECG features exist, limit inference accordingly. Do not reconstruct fictitious waveforms, physiological maps or genotypes. If no controls exist, avoid between-group diagnostic accuracy claims. If outcome labels are absent, do not claim prognostic accuracy. If usable paired observations exist, prioritize within-person comparisons with appropriate uncertainty.

Search for independent data supporting the same measurements. Analyze the most informative eligible cohort without peeking across the held-out split. Compare source-level estimates when raw records cannot be combined. If summary digitization is lawful, record the source figure, extraction uncertainty and resolution. Never invent covariance, correlations or pairing.

### D. Mechanistic simulation study

Implement and run two complementary classes of models.

1. An analytically tractable observation model for proving exactly what can be recovered, constructing equivalences and verifying estimators.
2. A forward electrophysiology simulation for testing whether those conclusions survive more realistic observations. Use established, documented, appropriately licensed models and software where feasible. Record versions, original model equations or references, assumptions and validation domains. Keep simulations offline and research-only.

Build a common observation pipeline for all candidate models. Start with a simple excitable cable or sheet and assess whether higher-dimensional anatomical detail is supported by available measurements. Include an explicit mapping from latent states to observable features. If the model does not include torso geometry and lead fields, label outputs as simulated local signals or proxies. Do not call them clinical ECGs.

Compare conduction-dominant, recovery-dominant, structural, coupled and heterogeneous model families under matched observation noise, computational budgets and calibration data. Use physiological constraints from identified sources, with explicit uncertainty. Do not tune a model solely to make its preferred mechanism win. Avoid inverse crimes by generating validation data with independent discretizations or alternative forward models.

Focus on explaining recorded observations and distinguishing hypotheses. Do not give patient-specific induction procedures, invasive stimulation instructions, methods to provoke VF or clinical treatment settings.

Before inference, establish numerical validity through time-step and mesh refinement, boundary checks, analytic or manufactured benchmarks where available, independent solver comparisons, unit checks, stability testing and failed-run accounting. Report how numerical error compares with measurement uncertainty. Preserve unsuccessful simulations and classify failure reasons.

Run synthetic recovery experiments with known labels before interpreting human results. Include pure, coupled, heterogeneous, missing-measurement and model-misspecification scenarios. Evaluate recovery confusion matrices, interval coverage, uncertainty, calibration, sensitivity to priors, noise and resolution, and how frequently the procedure incorrectly declares a unique mechanism. Detect equivalent models and label switching. Keep synthetic findings separate from empirical findings.

Fit human data only to observed variables. Use likelihood-based, hierarchical or simulation-based inference as appropriate. Validate the inference procedure on synthetic data. Report profile likelihoods or posterior geometry, parameter trade-offs, uncertainty, sensitivity to model discrepancy and prior dependence. Include a simpler descriptive baseline. Match complexity fairly.

Evaluate prespecified held-out predictions. Prefer testing against a measurement modality, study or patient group not used in fitting. Where only aggregate external summaries exist, evaluate their compatibility without claiming person-level validation. Present a model-by-observation table showing prediction, uncertainty, observed value, source, and whether it was used for fitting.

Compare out-of-sample predictive performance with uncertainty, model adequacy and sensitivity to competing specifications. Permit the conclusions that multiple models remain plausible or that all candidate models are inadequate. A favorable information criterion or Bayes factor alone cannot establish biological truth.

## 6. Mathematical research program

For each proposed theorem, write the precise statement first, audit quantifiers and boundary conditions, search prior art, prove it or give a counterexample, and state what real observation would be needed to apply it.

### Paper A obligations

- A1. Prove the majority criterion from events and conditional probability, including the link between the probability model and its algebraic reduction.
- A2/A3. Reconcile conflicting theorem IDs. Derive PPV from a joint probability model, prove the exact domain and equality cases for the proposed bounds, and identify which parameters must be fixed.
- Calibration. Prove ranking invariance under strictly increasing transforms and derive its consequence for a defined AUROC with tie handling. Supply a valid example where calibration changes. Merely proving that multiplying by a positive constant preserves order is partial.
- A4. Derive the attenuation formula from the observation equation and the covariance assumptions. A fraction between zero and one alone is insufficient.
- A5. Prove the missing-data decomposition, sharpness, attainability, selection-restricted bounds and edge cases. Verify that every example corresponds to a valid joint law.
- A6. Derive cumulative incidence from a competing-risk model before exhibiting a ranking reversal. Distinguish finite and infinite horizons.
- A7. Construct coherent potential-outcome distributions with prediction and benefit rankings reversed. State identification requirements. Separate hypothetical numerical examples from estimates of real treatment effects.

### Paper B obligations

- B1. Define observational equivalence separately for noiseless measurements, equality of observable probability laws, finite-sample indistinguishability and causal equivalence.
- B2. Repair the move from one scalar linear observation to a multilead time series. Specify the admissible parameter set, nuisance terms, temporal sampling, lead operators and noise law. Prove non-injectivity only on the stated domain. Confirm all counterexamples satisfy physical constraints. Never infer that every surface ECG is insufficient from a scalar example.
- B3. Prove sharp identified sets with constructive attainability. Extend to measurement intervals where justified.
- B4. Repair the mixture claim. Equality of means is weaker than equality of distributions. Specify the observable sigma-algebra and compare full pushforward laws. Construct a genuine pair of observationally equivalent data-generating models if possible. Also show when higher moments or repeated measurements distinguish them. Account for person-specific latent classes versus within-person co-occurrence.
- B5. Prove the rank criterion in the stated linear model, with the correct number of latent variables, known coefficients and nuisance dimensions. Examine conditioning and noise amplification. For nonlinear models, distinguish local from global injectivity. Full local rank alone does not establish global uniqueness. Multiple leads can contain independent information even within one modality.
- B6. Build coherent causal models with the same observational distribution and different intervention distributions, if the assumptions allow. A numerical equality followed by an unequal arithmetic expression is insufficient.
- U1. Derive a meaningful inference consequence from non-injectivity. For example, establish a lower bound on worst-case estimation error for a specified target whose values differ across observationally equivalent states. State when the target remains identifiable despite latent ambiguity.

### Harder results to pursue

Study whether the finite-dimensional examples extend to clinically relevant observation operators. Search for constructive equivalence classes, identifiable combinations, stability estimates, and finite-sample testing limits under nonzero measurement noise. Explicitly connect the observation operator to measured lead signals or mapped features. State which properties are proved for a simplified model, numerically investigated for a richer model, or supported by human observations.

Investigate whether additional observed modalities resolve ambiguities. Quantify improvement using actual paired data if available. A measurement proposed by theory remains an unvalidated proposal until tested.

If retaining rare-event first passage, large deviations, excitable networks or percolation, state their precise contribution. Define the stochastic process and observed event, justify assumptions, and prove any asymptotic approximation or label it heuristic. Do not identify a mathematical threshold crossing with human SCD without empirical validation. Remove decorative mathematics that does not answer either research question.

## 7. Lean 4 — formalize every retained mathematical claim

Preserve the existing Lean toolchain and Mathlib project. Audit all declarations in CardiacResearch/PopulationBurden.lean, CompetingAndMissing.lean, Identifiability.lean and the umbrella file. The previous report's 15/15 figure is unverified. Inventory actual declarations and compare them line by line with the papers.

1. Freeze a denominator of original manuscript claims before revisions. Give new claims separate IDs. Track narrowings, withdrawals, merges and replacements explicitly. Do not inflate coverage by deleting difficult statements or counting supporting lemmas as headline results.
2. For every theorem write a formal specification, list its assumptions and include a nonvacuous example where relevant. Check domains, time horizons, observables, probability measures and conclusions against the manuscript.
3. Build modules for finite distributions, events, conditional probability, measures, mixture laws, competing risks, missingness, linear and nonlinear observations, causal counterexamples, statistical decision bounds and numerical certificates as required. Reuse Mathlib. Derive formulas from model definitions.
4. Formalize the entire chain from definitions through supporting lemmas to each final statement. Avoid assuming the target result, importing its substance as a premise, or proving a tautology in place of a scientific claim.
5. Prove exact arithmetic and essential inequalities with rational arithmetic or certified bounds. For computed finite inputs, record the exact input representation and provenance. Formal verification of calculations does not authenticate source data.
6. No sorry, admit, sorryAx, custom proof-bypassing axioms, untrusted oracles, circular definitions, vacuous inconsistent premises, hidden modules or disabled checks. Audit transitive dependencies using #print axioms. Record standard axioms explicitly. Do not use native_decide to bypass a required kernel-checked certificate.
7. Build the actual umbrella target from a clean copy of the project using its pinned toolchain. Verify all intended modules are imported. Record exact commands, commit, version, warnings, failures and exit codes. A count of Lake jobs is not a theorem count.
8. Require a second semantic review comparing each displayed manuscript theorem with its Lean declaration. Identify differences in quantifiers, proof assumptions, scope and output. A compiled narrower lemma receives partial credit only.
9. Produce formal_verification_matrix.csv and JSON with claim ID, source location, informal statement, Lean file and declaration, exact scope, formal dependencies, missing work, axiom audit, build result, reviewer and status.
10. Report four denominators separately: original principal claims, final principal claims, supporting lemmas and computational certificates. Give counts for fully verified, partially verified, unformalized and withdrawn. Put empirical observations, clinical interpretations and novelty claims in a separate evidence ledger outside Lean coverage.

Pursue full formal coverage of both papers' mathematics. If a proof remains open, isolate the smallest precise missing statement and retain successful compilable modules. Do not claim that Lean verifies a patient's disease mechanism, clinical outcomes, sample representativeness or model adequacy.

## 8. Numerical certification and independent reproduction

Automatically inventory numerical and symbolic claims in both papers, abstracts, tables, figure captions and slides. Use stable labels and assert that every source reference resolves. Include denominators, signs, units, rounding and intervals. Track extraction from original data separately from calculation.

Independently reproduce central results using a second implementation. Use exact arithmetic for counts and algebra, appropriate interval methods for rigorous inequalities and separate statistical uncertainty for estimated quantities. Do not certify global extrema with grid searches.

Add regression tests for unequal follow-up, incompatible endpoints, zero events, empty strata, proportions outside [0,1], missingness extremes, sharpness witnesses, competing outcomes, calibration ties, repeated people across folds, mixture mean versus distribution, rank-deficient examples, ill-conditioned observations and simulator numerical convergence.

Test that synthetic and human tables cannot be silently merged. Mark every figure panel as observed, reconstructed, fitted, held out, illustrative or theoretical. Recompute all outputs from declared inputs. No manually edited result values in LaTeX or slides.

## 9. Independent review and research integrity

Run distinct mathematical, electrophysiology, statistical, numerical, clinical and Lean semantic reviews. Search for the strongest contradictory human evidence. Test whether an apparent mechanism is an artifact of model design, selected cases, reconstruction assumptions, circular diagnostic labels or reused validation data.

Maintain an issue register with exact location, severity, explanation, dependencies, repair, regression test, review outcome and remaining uncertainty. Reopen affected claims after any change. Do not close proof gaps by changing their names.

Verify novelty against mathematics, inverse problems, electrophysiology and survival-analysis literature. For each contribution identify its closest precedent, differences in assumptions and conclusions, and what is inherited. Treat Bayes identities, elementary rank arguments and standard missingness bounds as established mathematics unless a genuinely new extension is demonstrated. Separate a useful application from a new theorem.

## 10. Required outputs and completion criteria

Update the existing manuscript files and compile both PDFs. Preserve V1. Inspect rendered pages for equations, clipping, references, tables and legibility. Include a structured abstract, precise populations and claims, limitations, data access, methods, reproducibility and a statement of what would falsify the principal conclusions.

Produce at minimum:

- A short executive verdict and a V1-to-V2 correction table.
- Reproducible search and source ledgers, citation checks and cohort overlap map.
- Data manifest, access status, data dictionaries, cohort flow and independent counts.
- Paper A crude-versus-fixed-horizon comparison, missingness bounds, sensitivity plots, pooling decision and validation report.
- Paper B human evidence matrix, same-person analysis where possible, mechanistic predictions, forward simulation code, convergence and recovery tests, held-out results, causal diagrams and competing explanations.
- Complete proof appendices, counterexamples and a theorem dependency graph.
- Lean project, clean build log, axiom audit and semantic verification matrix.
- Numerical claims audit, independent calculations, automated tests and error register.
- Reproducible environment with one documented command for public inputs and separate authorized-data targets. Fail clearly when required inputs are absent.
- Peer-review reports, novelty audit, precise open-problem register and a professor-ready ten-minute presentation with uncertainty visible.

Keep progress reports short and evidence-based. Prioritize executing the analysis and proving results over generating administrative files. Proceed autonomously on all accessible work. Never publish, contact people or request protected records on the user's behalf. If a dataset or theorem is blocked, continue independent tasks and record the precise obstacle.

## 11. Final response

Start with plain-language answers to these questions.

1. What explains the low-LVEF paradox mathematically, and how much can be attributed empirically to population composition?
2. Which populations actually support a majority above 35%, and how much missingness or selection would overturn that result?
3. What changed after accounting for unequal follow-up, adjudication and competing mortality? Is pooling still defensible?
4. Which real human files were opened and analyzed? Give unique people, events, recordings, paired observations and exclusions. Separate aggregate evidence, individual data and simulations.
5. Which Brugada mechanism best explains each endpoint? What observations support it and what contradicts it? Can any single mechanism be established as necessary, sufficient or unique?
6. Could the analysis distinguish coexisting mechanisms from patient subgroups? What did repeated observations and paired modalities contribute?
7. Which hypotheses were distinguishable in simulations, which survived independent human validation, and which remain observationally equivalent?
8. Did any prediction improvement replicate externally? Give absolute performance and uncertainty.
9. Which V1 claims were upheld, narrowed, disproved or withdrawn? Which mathematical results are original?
10. What did Lean actually verify? Report original and revised coverage with exact declarations and missing obligations.
11. Which findings depend on assumptions that remain untested? What is the smallest missing observation, dataset or mathematical proposition needed for each unresolved question?
12. Is each paper ready for independent review or journal submission? Explain separately.

Give direct links to the papers, data and evidence manifests, central results, proof files, Lean matrix, build logs and reproduction instructions. End with a compact table separating mathematical proof, formal verification, simulation, human evidence and causal confidence.

Success means obtaining the strongest correct result available, including a rigorous demonstration that a desired conclusion is not identifiable. Never manufacture a unique mechanism, a new theorem or a verification percentage to satisfy the assignment.
