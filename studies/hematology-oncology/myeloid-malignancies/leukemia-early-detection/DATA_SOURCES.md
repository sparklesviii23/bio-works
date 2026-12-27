# Public Data Sources and Provenance

All analyses in this study rely exclusively on publicly accessible human cohorts. Raw data archives exceeding repository size limits are not duplicated in Git; every source URL, accession, and retrieval endpoint is documented below for exact independent reproduction.

| # | Cohort | Accession / Source | Sample Size | Public Retrieval Endpoint |
|---:|---|---|---:|---|
| 1 | Fabre et al. *Nature* 2022 (SardiNIA) | `PMC9177423` (`MOESM4`–`MOESM15`) | 385 (4,295 VAFs; 55 rep pairs; 43 Tru-Q) | `https://pmc-oa-opendata.s3.amazonaws.com/PMC9177423.1/` |
| 2 | Bick Lab Mack & Pershad (BioVU) | `bicklab/mtp` | 892 clone trajectories | `https://raw.githubusercontent.com/bicklab/mtp/main/Mack_Pershad_s01.txt` |
| 3 | Robertson LBC *Nat Med* 2022 | `GSE178936` (1% & 2% VAF) | 261 (10,173 calls) | `https://ftp.ncbi.nlm.nih.gov/geo/series/GSE178nnn/GSE178936/suppl/` |
| 4 | BeatAML 2.0 (*Cancer Cell* 2022) | `aml_ohsu_2022` (cBioPortal) | 942 samples / 777 unique AML pts | `https://www.cbioportal.org/api/studies/aml_ohsu_2022` |
| 5 | TCGA-LAML (PanCancer Atlas) | `laml_tcga_pan_can_atlas_2018` | 200 unique AML pts | `https://www.cbioportal.org/api/studies/laml_tcga_pan_can_atlas_2018` |
| 6 | UKCTOCS Pre-AML Cohort | Published supplementary calls | 47 cases / 46 controls | UKCTOCS non-germline SNV/indel/mCA supplementary table |
| 7 | EPIC 2018 (Abelson *Nature*) | Discovery & Validation tables | 132 cases / 676 controls | Abelson et al. *Nature* 2018 Supplementary Tables 1 & 2 |
| 8 | MDS-IWG 2022 (IPSS-M, *NEJM Evid*) | `mds_iwg_2022` (cBioPortal) | 3,323 total / 2,792 LFS / 2,393 matched | `https://www.cbioportal.org/api/studies/mds_iwg_2022` |
| 9 | MSK-MDS 2020 | `mds_mskcc_2020` (cBioPortal) | 4,231 pts (44,483 mutations) | `https://www.cbioportal.org/api/studies/mds_mskcc_2020` |
| 10 | MSK-CH 2020 & 2023 (Bolton *Nat Genet*) | `msk_ch_2020`, `msk_ch_2023` | 24,146 + 42,714 pts | `https://www.cbioportal.org/api/studies/msk_ch_2020` |
| 11 | Klinikum Lippe (Germany) | `KL_dataset.xlsx` | 77,355 pts / 523,844 CBCs | Public clinical hematology CBC archive |
| 12 | Leeds UK & Pavia Italy Cytopenia | Published baseline + outcomes | 204 + 312 pts | Gu et al. *Nat Genet* 2023 / MN-Predict public tables (`PMC10484784`) |
| 13 | Singapore Pre-AML / MDS 5hmC | `GSE253126` | 233 samples (5,290 peaks) | `https://ftp.ncbi.nlm.nih.gov/geo/series/GSE253nnn/GSE253126/suppl/` |
| 14 | Plasma cfDNA 5hmC AML + Controls | `GSE237057` | 365 samples (184 AML / 181 ctrl) | `https://ftp.ncbi.nlm.nih.gov/geo/series/GSE237nnn/GSE237057/suppl/` |
| 15 | Paired BM/PB AML 5hmC + Azacitidine | `GSE152431` | 155 matched samples (69 pts) | `https://ftp.ncbi.nlm.nih.gov/geo/series/GSE152nnn/GSE152431/suppl/` |
