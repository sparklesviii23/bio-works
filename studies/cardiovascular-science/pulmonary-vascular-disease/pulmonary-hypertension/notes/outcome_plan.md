# Follow-on outcome tests

Local plan made after finding the data, reading repository descriptions, headers and published results, before calculating associations or inspecting individual rows in the three new outcome datasets. This is a retrospective reanalysis. It has no outside timestamp or registration.

## ASPIRE, DOI 10.15131/shef.data.24573370.v1

Preserve the deposited patient split. Check participant keys, duplicate histories, timing, diagnosis, event consistency and published counts before fitting. The source selected people with repeated tests. That can select survivors even at an apparent baseline. This is the incremental shuttle walk test, distinct from a six-minute walk. Do not extrapolate to incident unscreened cohorts.

Primary comparison within this dataset uses the change in 36-month inverse probability of censoring weighted (IPCW) Brier score when adding baseline shuttle distance to age, recorded sex, diagnosis (if variable), and baseline WHO III/IV. A negative change favors the added predictor. Fit Cox models on the training set with no hyperparameter search. Use Breslow ties and training baseline hazard. Account for censoring in test assessment using test reverse Kaplan-Meier under independent censoring. Report paired patient bootstrap conditional on models plus sensitivity to refitting and censoring where feasible. Show predicted and observed risk, time-dependent AUC and sex-specific calibration.

Secondary assessment at 12 months among survivors still observed and retested by then. Contrast using baseline, current distance and both (equivalent to current plus change) for risk to month 36. Never look beyond the landmark for predictors. Compare inclusion and retesting rates. Explore association between recorded sex and outcome conditional on clinical characteristics and walk. Check for overclaiming mediation. No analysis here tests an intervention, lesion regression or surrogacy.

## Clinical imaging cohorts

Descriptive extensions only. Check outcome coding and units before interpreting clinical worsening (MRI, DOI 10.17632/863psf5dcx.1) and death/transplant (echo, DOI 10.5281/zenodo.5574447). Recompute coupling using raw components. Compare rank consistency, load-matched heterogeneity, sex differences and outcome concordance. Assess whether a ratio outperforms its denominator or components and whether the same marker is available across cohorts. Use resampling and held-out predictions if event support and endpoint timing permit. No tuning to extract a clinical rule. Avoid pooling non-equivalent outcomes. Distinguish method agreement from calibration against direct pressure-volume measurements.
