# Empirical Dataset Availability & Suitability Inventory

| Dataset / Source | Access Status | Population & Size | Longitudinal Adjudicated SCD? | Suitability & Disposition |
|---|---|---|---|---|
| **PROFID Pooled Cohorts (`PMID 39378245`)** | Published aggregate IPD meta-analysis (open abstract/results) | 20 post-MI cohorts, $N = 140,204$ ($4,086$ primary events) | **Yes** (SCD / ICD therapy) | **ANALYZED (aggregate):** Exact Theorem A1 verification ($56.78\%$ non-ICD SCDs at LVEF $>35\%$). Individual patient records require consortium DUA. |
| **Oregon SUDS (`PMID 16545646`)** | Published community registry (aggregate) | Multnomah County, OR ($660,486$ pop; $714$ SCDs; $121$ LVEF) | **Yes** (prospective SCD) | **ANALYZED (aggregate):** Theorem A5 Manski bounds ($83.05\%$ missing) & meta-analysis. |
| **Fingesture (`PMID 41313719`)** | Published autopsy-verified cohort (aggregate) | Northern Finland ($5,869$ autopsy SCDs; $716$ LVEF) | **Yes** (medicolegal autopsy) | **ANALYZED (aggregate):** Theorem A5 Manski bounds ($87.80\%$ missing), LVEF–fibrosis $\rho = 0.21$, & meta-analysis. |
| **Maastricht Registry (`PMID 12831814`)** | Published community SCA registry (aggregate) | $492$ OHCA cases ($92/100,000$/yr) | **Yes** (SCA) | **ANALYZED (aggregate):** First-manifestation non-ascertainment ($52\%$ men, $59\%$ women). |
| **UZ Brussel Brugada Registry (`PMID 38426305`)** | Published 30-yr registry (aggregate) | $N = 500$ BrS ($104$ *SCN5A*+, $48$ VA over 84 mo) | **Yes** (VA) | **ANALYZED (aggregate):** Genetic yield ($20.8\%$) & pLoF risk synthesis. |
| **PTB-XL (PhysioNet)** | Open access | $21,799$ clinical 12-lead ECGs | **No** (diagnostic ECG labels only, no longitudinal SCD) | **NOT SUITABLE** for longitudinal SCD risk benchmark. |
| **MIMIC-IV / MIMIC-IV-ECG** | Credentialed PhysioNet DUA | ICU/hospital admissions | **No** (in-hospital/all-cause mortality; not general-population adjudicated SCD) | **RESTRICTED / NOT GENERAL POPULATION.** |
| **UK Biobank / BioLINCC (ARIC, MESA, FHS, CHS) / All of Us** | Restricted (application + IRB/DUA required) | Large general-population cohorts | **Yes** (in select cohorts) | **ACCESS RESTRICTED:** Documented transparently; no patient-level data fabricated. |
