#!/usr/bin/env python3
"""
Builds the three permanent evidence-governance deliverables inside evidence_inventory/:
  1. worldwide_dataset_and_evidence_inventory.csv  (EXACT 17 required columns)
  2. controlled_access_pi_dossier.csv              (actionable PI request table)
  3. master_gap_register.csv                       (exact 9 allowed statuses)
Strictly filters raw Zenodo/Figshare/DataCite search outputs for genuine PH relevance
(removing keyword false positives caused by OR "cohort"/"dataset" terms!).
"""
from __future__ import annotations

import csv
import re
from pathlib import Path
import pandas as pd

HERE = Path(__file__).resolve().parent

INV_COLS = [
    "title",
    "authors_institution",
    "country",
    "publication_year",
    "identifier_doi_accession_url",
    "repository",
    "patient_and_donor_counts",
    "disease_classifications",
    "available_measurements",
    "study_design",
    "access_and_licensing",
    "potential_cohort_overlap",
    "relevant_research_questions",
    "data_quality_and_limitations",
    "downloaded_and_analyzed",
    "exclusion_reason_if_applicable",
    "project_gaps_addressed",
]

ALLOWED_STATUSES = {
    "RESOLVED",
    "PARTIALLY RESOLVED",
    "COMPUTATIONALLY EXHAUSTED",
    "DATA-LIMITED",
    "ACCESS-LIMITED",
    "RESOURCE-LIMITED",
    "EXPERIMENTALLY DEPENDENT",
    "CLINICALLY DEPENDENT",
    "CONTRADICTED",
}


def main() -> None:
    rows: list[dict] = []

    def add(title, authors, country, year, ident, repo, counts, dx, meas, design,
            access, overlap, rqs, lims, dl_an, excl, gaps):
        rows.append(dict(zip(INV_COLS, [
            title, authors, country, year, ident, repo, counts, dx, meas, design,
            access, overlap, rqs, lims, dl_an, excl, gaps
        ])))

    # ---- A. CORE & NEWLY ANALYZED HUMAN OMICS / SPATIAL / SINGLE-NUCLEUS ----
    add("Small-RNA sequencing of human PAH / CTEPH / control plasma/lung (142 runs)",
        "Multiple original depositors (complete manifest audited locally)", "Multi-country", "2018-2024",
        "142 SRA/ENA accessions (2,111,389,468 reads; derived/whole/*.json)", "SRA / ENA",
        "142 sequencing runs (2.11B total reads; 68.5M initial partial reads)", "PAH / CTEPH / Control",
        "Small-RNA reads; miR-550a vs miR-550b exact start orientation (20,695 vs 0)", "Cross-sectional",
        "Open public archive; 142/142 derived JSONs published in repo", "Check original study IDs per manifest",
        "miRNA orientation / annotation artifact", "No independent wet-lab Northern/qPCR validation",
        "Yes (142/142 complete)", "", "G-SMRNA-JSON")

    add("GSE117261 — Systems Analysis of Human PAH Lung Transcriptome (PHBI)",
        "Stearman et al., Indiana Univ. School of Medicine", "USA", "2019",
        "GSE117261 / PMID 33343881", "NCBI GEO",
        "83 donors (58 PAH: 32 IPAH, 17 APAH, 5 FPAH, 3 Other, 1 WHO4; 25 FD Ctrl)", "Group 1 PAH / WHO4 / FD",
        "Affymetrix HuGene 1.0 ST (GPL6244) bulk lung mRNA", "Cross-sectional",
        "Open public GEO", "SHARES 68/83 (81.9%) EXACT PHBI_### DONORS WITH GSE254617",
        "BMPR2 modifier discovery, lung PAH signature training", "End-stage explanted lungs; microarrays; PHBI overlap with GSE254617",
        "Yes (downloaded & analyzed)", "", "G-BMPR2-INDEP, G-COHORT-OV, G-W3-LOSO")

    add("GSE254617 — Integrative Multiomics in the Lung Reveals a Protective Role of Asporin in PAH (PHBI)",
        "UCLA / PHBI Consortium", "USA", "2024",
        "GSE254617 / PMID 39958970", "NCBI GEO",
        "148 donors (96 PH: 40 IPAH, 34 APAH, 8 HPAH, 6 PVOD, 6 Unk, 2 WHO4; 52 FD) -> 80 STRICTLY DISJOINT from GSE117261",
        "IPAH / APAH / HPAH / PVOD / WHO4 / FD", "Bulk lung RNA-seq (txiCounts), sex, age, sequencing batch",
        "Cross-sectional", "Open public GEO",
        "SHARES 68 EXACT PHBI_### DONORS WITH GSE117261; 80 new donors analyzed strictly disjoint",
        "Zero-overlap external lung replication, PVOD vs FD/IPAH, OOS signature AUC",
        "End-stage explant lungs; PVOD n=3 in disjoint subset (n=6 total)",
        "Yes (80 disjoint donors analyzed)", "", "G-COHORT-OV, G-EXT-REP, G-PVOD, G-W3-LOSO")

    add("GSE113439 — Gene expression profiling of pulmonary arterial hypertension",
        "Mura et al., Western University", "Canada", "2019",
        "GSE113439 / PMID 30963672", "NCBI GEO",
        "26 lungs (15 PAH incl. 1 CTEPH; 11 normal Ctrl)", "IPAH / CHD-PAH / CTD-PAH / CTEPH / Ctrl",
        "Affymetrix HuGene 1.0 ST (GPL6244) bulk lung mRNA", "Cross-sectional",
        "Open public GEO", "CRITICAL: 22/23 SAMPLES (11/11 Ctrl + 11/12 PAH) ARE EXACT DUPLICATES OF GSE53408 (r=0.99917-0.99933)",
        "Lung PAH discovery / cross-cohort concordance check", "Small n; duplicates GSE53408; opposite rank-norm sign on top genes vs PHBI",
        "Yes (analyzed; overlap audited)", "", "G-COHORT-OV, G-W3-LOSO")

    add("GSE53408 — Metabolomic heterogeneity of severe pulmonary arterial hypertension",
        "Zhao et al., University Health Network Toronto", "Canada", "2014",
        "GSE53408 / PMID 26317340", "NCBI GEO",
        "23 lungs (12 severe PAH; 11 normal Ctrl)", "Severe PAH / Ctrl",
        "Affymetrix HuGene 1.0 ST (GPL6244; 3,268 probes in series matrix)", "Cross-sectional",
        "Open public GEO", "CRITICAL: 22/23 EXACT DUPLICATES OF GSE113439 (r=0.99917-0.99933); NOT independent of GSE113439",
        "Duplicate-overlap forensic audit", "Series matrix contains filtered 3,268 probes; duplicates GSE113439",
        "Yes (audited; NOT counted independently)", "22/23 exact sample overlap with GSE113439 (r>0.999)", "G-COHORT-OV")

    add("GSE272776 — Human PAH vs Normal Control Lung RNA-seq",
        "Original GEO depositors", "China/International", "2024",
        "GSE272776", "NCBI GEO", "16 lungs (10 PAH; 6 Ctrl)", "PAH / Ctrl",
        "Bulk lung RNA-seq (FPKM)", "Cross-sectional", "Open public GEO", "None detected",
        "External lung RNA-seq replication & OOS AUC", "Small sample size (n=16); FPKM scaling",
        "Yes (downloaded & analyzed)", "", "G-EXT-REP, G-W3-LOSO")

    add("GSE256539 — Digital Spatial Profiling of Human IPAH Vascular Lesions",
        "Univ. of Colorado", "USA", "2024",
        "GSE256539 / PMID 38568479", "NCBI GEO",
        "220 GeoMx ROIs collapsed to 16 DONORS (11 IPAH, 5 Ctrl)", "IPAH plexiform/obliterative vs Ctrl",
        "NanoString GeoMx DSP spatial transcriptomics", "Cross-sectional (donor-nested ROIs)",
        "Open public GEO", "None detected", "Donor-level lesion biology; dual-organ survival audit",
        "Severe ROI pseudoreplication if uncollapsed; raw file uses RTS probe IDs",
        "Yes (collapsed to donor level)", "", "G-ROI-PSEUDO, G-W2-PROBE")

    add("GSE79613 — iPSC-derived EC from BMPR2 mutation carriers (affected vs unaffected)",
        "Gu et al., Stanford University", "USA", "2017",
        "GSE79613", "NCBI GEO", "3 families (paired affected HPAH vs unaffected carrier; Fam1 has 3 HPAH lines averaged)",
        "BMPR2 HPAH vs unaffected BMPR2 carrier", "Bulk RNA-seq (iPSC-EC)", "Family-paired case-control",
        "Open public GEO", "None detected", "Direct BMPR2 penetrance contrast",
        "Only 3 families (df=2); severe statistical power floor (80% MDES d=1.62-2.14)",
        "Yes (3-family paired fix)", "", "G-BMPR2-INDEP, G-FAM-PAIR")

    add("GSE10767 — EBV-immortalized B-cells from BMPR2 mutation carriers",
        "Original GEO depositors", "USA", "2008",
        "GSE10767", "NCBI GEO", "Affected vs unaffected BMPR2 carriers (small lymphoblastoid cohort)",
        "BMPR2 HPAH vs unaffected carrier", "Microarray (B-cell lines)", "Cross-sectional",
        "Open public GEO", "None detected", "Direct BMPR2 penetrance contrast",
        "Non-vascular cell line; small sample size; low power",
        "Yes (included in Z_indep_7)", "", "G-BMPR2-INDEP")

    add("GSE240921 — Human Right Ventricle Bulk RNA-seq (Compensated vs Decompensated)",
        "Original GEO depositors", "International", "2023",
        "GSE240921", "NCBI GEO", "Human RV (Ctrl, compensated, decompensated PAH-RV)", "PAH-RV / Ctrl",
        "Bulk RV RNA-seq", "Cross-sectional", "Open public GEO", "None detected",
        "RV transcriptomic meta-analysis, Warburg/MPC/FeS ratio", "Cross-sectional; cannot prove temporal causality",
        "Yes (analyzed)", "", "G-RV-DISJOINT, G-BMPR2-INDEP")

    add("GSE345645 — Human Right Ventricle Bulk RNA-seq Cohort",
        "Original GEO depositors", "International", "2025",
        "GSE345645", "NCBI GEO", "142 total RVs -> 131 strictly donor-disjoint after removing 11 snRNA hearts",
        "RVF / PAH-RV / Ctrl", "Bulk RV RNA-seq", "Cross-sectional", "Open public GEO",
        "SHARES 11 HEARTS (P01343-P01697) WITH snRNA COHORT — removed in B2 4-layer meta-Z",
        "Donor-disjoint 4-layer RV meta-analysis", "11 overlapping hearts must stay excluded from combined meta-Z",
        "Yes (131 disjoint analyzed)", "", "G-RV-DISJOINT")

    add("GSE198618 — Human Right Ventricle Validation Cohort (B2 4-layer)",
        "Original GEO depositors", "International", "2022",
        "GSE198618", "NCBI GEO", "Human RV validation cohort", "PAH-RV / Ctrl",
        "Bulk RV transcriptomics", "Cross-sectional", "Open public GEO", "None detected",
        "Independent RV replication (5 dual-organ genes pass single-cohort q<0.05)", "Small validation n",
        "Yes (analyzed in B2)", "", "G-RV-DISJOINT")

    add("Human RV snRNA-seq (11 donor hearts: 4 NF, 4 pRV, 3 RVF)",
        "Original cohort (cached snrna_labels.parquet)", "International", "2024",
        "11-heart snRNA-seq (P01343-P01697)", "Cached study archive",
        "11 donors (14,004 CM; 3,011 EC; 9,469 FB nuclei)", "NF / pRV / RVF",
        "Single-nucleus RNA-seq", "Cross-sectional (donor-nested nuclei)", "Cached processed matrix",
        "11 hearts overlap GSE345645 (removed from B2 meta-Z)",
        "Cell-type bioenergetics, EndMT, EC KLF2-YAP donor tests", "Huge pseudoreplication if pooled; donor n=11 low power",
        "Yes (collapsed to donor + MixedLM)", "", "G-SNRNA-PSEUDO, G-KLF2-YAP")

    add("GSE303084 — Pressure Points: Human EC Responses to Hemodynamic Stress",
        "Univ. of Washington", "USA", "2025",
        "GSE303084 / PMID 40766446", "NCBI GEO",
        "72 RNA-seq libraries (9 paired human EC donors x flow/pressure conditions)",
        "Healthy primary human EC (in vitro shear/pressure)", "Bulk RNA-seq (GeneCounts1 & 2)",
        "Donor-paired experimental perturbation", "Open public GEO", "None (in vitro EC)",
        "Experimentally tests KLF2/KLF4/NOS3/BMPR2/SOX17/YAP1/WWTR1 mechanotransduction",
        "In vitro 2D/flow chamber; mRNA only (misses YAP nuclear translocation)",
        "Yes (downloaded & analyzed)", "", "G-KLF2-YAP")

    add("GSE131793 — PBMC Gene Expression in PAH vs Matched Healthy Controls",
        "NIH Clinical Center", "USA", "2019",
        "GSE131793 / PMID 31617731", "NCBI GEO", "20 donors (10 PAH; 10 age/sex-matched Ctrl)",
        "IPAH / CHD-PAH / Healthy", "Affymetrix HuGene 1.0 ST (GPL6244) PBMC", "Matched case-control",
        "Open public GEO", "None (peripheral blood)", "Tissue-boundary negative control for lung signatures",
        "Small n=20; all female sample subset", "Yes (downloaded & analyzed)", "", "G-EXT-REP")

    add("GSE130391 — Comparing CTEPH to Control and IPAH Pulmonary Arteries",
        "Vanderbilt University", "USA", "2020",
        "GSE130391 / PMID 32110389", "NCBI GEO", "22 PA tissues (14 CTEPH, 4 IPAH, 4 Ctrl)",
        "CTEPH / IPAH / Ctrl", "Affymetrix HG-U133 Plus 2 (GPL570)", "Cross-sectional",
        "Open public GEO", "None", "Group 4 CTEPH pulmonary artery comparison",
        "GPL570 probe annotation not cached locally; not scored yet",
        "Downloaded (metadata audited)", "GPL570 annotation file not cached locally", "G-EXT-REP")

    add("GSE48149 — Lung Tissues in SSc-PF, SSc-PAH, IPF, IPAH, and Normal",
        "Univ. of Pittsburgh", "USA", "2011",
        "GSE48149 / PMID 32210969", "NCBI GEO", "53 lungs (8 IPAH, 9 NL, 13 IPF, SSc-PF/PAH)",
        "IPAH / SSc-PAH / SSc-PF / IPF / NL", "Illumina GPL16221 microarray", "Cross-sectional",
        "Open public GEO", "None detected", "Group 3 ILD vs Group 1 PAH boundary comparison",
        "GPL16221 probe annotation not cached locally",
        "Downloaded (metadata audited)", "GPL16221 annotation file not cached locally", "G-EXT-REP")

    add("GSE240941 — GEO record (n=107, FTP matrix HTTP 404)",
        "Original GEO depositors", "Unknown", "2023-2024",
        "GSE240941", "NCBI GEO", "107 samples listed in GEO esummary", "PH / Control (metadata only)",
        "Series matrix unavailable (HTTP 404 on FTP)", "Unknown", "Unavailable via automated FTP",
        "Unknown", "Potential external PH cohort", "FTP series matrix returned HTTP 404",
        "No (download failed)", "HTTP 404 on NCBI GEO FTP series matrix", "G-DATA-404")

    add("GSE14323 — Hepatitis C Cirrhosis Liver Dataset (QUARANTINED)",
        "Original GEO depositors", "USA", "2009",
        "GSE14323", "NCBI GEO", "HCV cirrhosis / HCC / normal liver", "Non-PH liver disease (WRONG DISEASE)",
        "Liver microarray", "Cross-sectional", "Open public GEO", "N/A",
        "Previously mis-used as PoPH proxy — PERMANENTLY QUARANTINED",
        "Does NOT measure portopulmonary hypertension or plasma BMP9",
        "No (decoupled & quarantined)", "Wrong disease cohort; replaced by Rochon 2020 PMID 32312062", "G-GSE14323")

    # ---- B. GENETICS, GWAS, CLINGEN & CLINICAL PATIENT COHORTS ----
    add("GCST007228 — International PAH Meta-Analysis GWAS (11.37M SNPs)",
        "Rhodes et al., Imperial College / International Consortium", "UK/EU/USA", "2019",
        "GCST007228 / PMID 30578415", "EBI GWAS Catalog", "2,085 PAH cases / 9,659 controls (11,372,499 SNPs)",
        "IPAH / HPAH", "Genome-wide association summary stats", "Case-control GWAS",
        "Open public", "Overlaps UK/US PAH cohorts", "Two-sample MR & SuSiE colocalization (B1)",
        "Summary stats; primarily European ancestry", "Yes (analyzed in B1)", "", "G-MR-GWAS")

    add("ClinGen PH Expert Panel BMPR2 Variant Specification v2.0.0",
        "ClinGen Pulmonary Hypertension VCEP (namespace GN125)", "International", "2026",
        "10.5281/zenodo.21434642", "Zenodo", "Official ACMG/AMP rule specification (28 active codes, 78 mentions)",
        "HPAH / BMPR2 clinical variant interpretation", "JSON ACMG/AMP rule specification (approved 2026-01-30)",
        "Expert consensus curation", "Open (CC)", "Standard guideline (no donor overlap)",
        "Clinical variant classification rules for BMPR2", "BMPR2-specific rules; NOT a penetrance survival dataset",
        "Yes (downloaded & parsed in V4)", "", "G-CLINGEN")

    add("ASPIRE Registry Public Split (Train + Test, Longitudinal 6MWD)",
        "Sheffield PH Unit (ASPIRE Registry)", "UK", "2020",
        "public_aspire_train.csv / public_aspire_test.csv", "Public study supplement",
        "676 train (107 ev) + 294 test (35 ev) unique <=24m uncensored patients", "PAH subtypes",
        "Longitudinal 6MWD, age, sex, WHO FC, survival time/event", "Longitudinal cohort",
        "Open public supplement", "Single UK center", "Landmarked prediction & simple baseline comparisons (V3B)",
        "No RHC/NT-proBNP/CMR columns in public split", "Yes (analyzed in V3B & fix3)", "", "G-ASPIRE-BASE")

    add("Public Cardiac MRI PH Cohort (public_cmr.xlsx)",
        "Published supplement (cached in ph-audit)", "International", "2020",
        "public_cmr.xlsx", "Public supplement", "38 patients x 65 clinical/CMR variables", "PH",
        "CMR RVEF, demographics, WHO FC, comorbidities", "Cross-sectional/follow-up",
        "Open public supplement", "Small single-site cohort", "RV imaging reference check",
        "Small n=38; no binary mortality column detected automatically", "Yes (audited in V3B)", "", "G-CMR-BASE")

    # ---- C. POSTED-RESULT CLINICAL TRIALS & PRIMARY BENCHMARK LITERATURE ----
    add("FDA BLA 761363 / EMA Winrevair EPAR (Sotatercept Pharmacology)",
        "Acceleron / Merck / FDA / EMA", "USA/EU", "2024",
        "FDA BLA 761363 / EMA Winrevair EPAR", "Regulatory archive",
        "Preclinical SPR kinetics + pivotal PAH trials", "Group 1 PAH",
        "ActRIIA-Fc SPR Kd: ActA/B/GDF11 ~10-50 pM; BMP10 ~200x weaker; BMP9 minimal",
        "Regulatory review dossier", "Open public", "Summarizes PULSAR/STELLAR",
        "SPR benchmark for V1 structural contact correlation test", "No mutant I83N+Y51S experimental Kd",
        "Yes (anchored in V1)", "", "G-SPR-BENCH")

    add("PoPH Plasma BMP9 Reduction Cohort (Rochon et al. 2020)",
        "Rochon et al., Circulation", "USA/France", "2020",
        "PMID 32312062", "PubMed / Circulation", "PoPH vs advanced liver disease controls",
        "Portopulmonary hypertension (PoPH)", "Plasma BMP9 (-43%, p=0.006) & BMP10 (NS)",
        "Human clinical biomarker cohort", "Published paper summary", "Distinct from GSE14323",
        "Replaces quarantined GSE14323 in 4-organ BMP9 rescue model", "Summary effect only (no IPD)",
        "Yes (literature anchor)", "", "G-GSE14323")

    add("BMPR2 Carrier Penetrance Benchmarks (Larkin 2012 & Evans 2016)",
        "Larkin et al. ERJ / Evans et al. Lancet Respir Med", "USA/International", "2012 / 2016",
        "PMID 22523364 / PMID 26803277", "PubMed", "Large HPAH pedigree cohort + 1,550 PAH patients",
        "BMPR2 HPAH carriers", "Lifetime penetrance F~42%, M~14%, All~27%; median onset ~35 yr",
        "Pedigree / registry meta-analysis", "Published summary stats", "US/EU HPAH families",
        "Empirical Weibull cure-fraction fit (V4)", "Summary anchors only; IPD requires US PAH Biobank/EGA",
        "Yes (fitted in V4)", "", "G-PEN-FIT")

    # Add genuine posted-result clinical trials from CSV (top 10 key ones)
    ct_path = HERE / "clinicaltrials_posted_results_ph.csv"
    if ct_path.exists():
        ct = pd.read_csv(ct_path)
        for _, r in ct.head(12).iterrows():
            add(f"{r['nct_id']}: {str(r['title'])[:95]}",
                str(r["sponsor"])[:60], "International", str(r["start_date"])[:4],
                f"{r['nct_id']} ({r['url']})", "ClinicalTrials.gov",
                f"n={r['enrollment']} ({r['phases']}, {r['overall_status']})", str(r["category"]),
                "Posted aggregate efficacy & adverse-event tables", "Randomized clinical trial",
                "Open aggregate posted results (IPD restricted)", "Sponsor trial program",
                "Trial MLE calibration (STELLAR/ZENITH/PULSAR/INCREASE/PROSERA)",
                "Aggregate tables only; no IPD covariates",
                "Yes (key trials calibrated in V2)" if r["nct_id"] in {"NCT04576988", "NCT04896008", "NCT03496207", "NCT02630316"} else "Indexed (metadata)",
                "", "G-TRIAL-CAL")

    # ---- D. STRICTLY FILTERED GENUINE PH ZENODO RECORDS ----
    ph_re = re.compile(
        r"pulmonary\s+(arterial\s+)?hypertension|pulmonary\s+vascular|bmpr2|sotatercept|"
        r"actriia|follistatin|cteph|pvod|right\s+ventric|ph-ild|phbi|pah\b", re.I
    )
    z_path = HERE / "zenodo_ph_datasets_files.csv"
    n_z_added = 0
    if z_path.exists():
        zdf = pd.read_csv(z_path)
        for _, r in zdf.iterrows():
            ttl = str(r["title"])
            if not ph_re.search(ttl):
                continue
            if str(r["zenodo_id"]) == "21434642":
                continue  # already added explicitly
            add(ttl[:110], "Zenodo depositor(s)", "International", str(r["pub_date"])[:4],
                f"{r['doi']} ({r['url']})", "Zenodo",
                f"{r['n_files']} files ({r['total_size_mb']} MB; {r['file_exts']})", "PH / PAH / Related",
                str(r["data_files_preview"])[:110], str(r["resource_type"]),
                f"{r['access_right']} ({r['license']})", "Unverified",
                "Supplementary external evidence discovery", "Not yet individually harmonized",
                "No (indexed; filtered for relevance)", "Metadata screened; outside primary human replication scope" if not bool(r["has_tabular_or_omics"]) else "",
                "G-WORLD-INV")
            n_z_added += 1
            if n_z_added >= 22:
                break

    # ---- E. CONTROLLED-ACCESS DATASETS FOR PI MEETING ----
    ca_list = [
        ("PVDOMICS (NHLBI Redefining Pulmonary Hypertension Through Pulmonary Vascular Disease Phenomics)",
         "NHLBI / 7 US PH Centers", "USA", "2023", "NHLBI BioLINCC / NSRR (pvdomics)", "BioLINCC / NSRR",
         "~1,200 subjects (Groups 1-5 PH + controls)", "WHO Groups 1-5 PH + Healthy + Disease Ctrls",
         "Longitudinal RHC, CMR, echo, CT, multi-omics, survival", "Prospective multicenter observational",
         "Controlled access (IRB + DUA + BioLINCC request)", "Distinct deep-phenotyping cohort",
         "Groups 2/3 PH, noninvasive diagnosis, longitudinal hemodynamic ODE calibration",
         "Requires institutional PI request", "No (ACCESS-LIMITED)", "Controlled access", "G-GRP23, G-LONG-ODE, G-DIAG-PH"),
        ("US PAH Biobank (Whole-Exome, WGS, Clinical & Pedigree Cohort)",
         "Nichols et al., Cincinnati Children's / 38 US Centers", "USA", "2012-2026",
         "https://www.pahbiobank.org (pahbiobank@cchmc.org)", "US PAH Biobank",
         ">2,800 PAH patients + relatives", "Group 1 PAH / HPAH / BMPR2 carriers",
         "WES/WGS, clinical hemodynamics, outcomes, biological samples", "Multicenter longitudinal biobank",
         "Controlled access (Application + Steering Committee + DUA/IRB)", "May overlap US PH centers",
         "Underpowered BMPR2 modifier discovery (MDES d<0.4), penetrance modeling",
         "Requires institutional PI approval", "No (ACCESS-LIMITED)", "Controlled access", "G-BMPR2-PWR, G-PEN-FIT"),
        ("dbGaP phs000998 — PAEC RNA-seq in PAH vs Controls",
         "Stanford / NHLBI", "USA", "2016", "https://www.ncbi.nlm.nih.gov/projects/gap/cgi-bin/study.cgi?study_id=phs000998",
         "NCBI dbGaP", "Primary human PAEC lines (PAH vs Ctrl)", "Group 1 PAH",
         "Primary pulmonary artery endothelial RNA-seq", "Case-control",
         "Controlled access (dbGaP DAR + SO approval + IRB)", "Possible Stanford overlap w/ GSE79613",
         "Endothelial mechanotransduction & BMPR2 signaling", "Requires dbGaP authorized investigator",
         "No (ACCESS-LIMITED)", "Controlled access", "G-KLF2-YAP, G-BMPR2-PWR"),
        ("EGA EGAD00001003423 / EGAC00001000259 — NIHR BioResource Rare Diseases PAH WGS",
         "Morrell et al., Univ. of Cambridge / UK PAH Cohort", "UK", "2018",
         "https://ega-archive.org/datasets/EGAD00001003423 (dac@bioresource.nihr.ac.uk)", "EGA",
         ">1,000 PAH WGS cases + rare disease controls", "IPAH / HPAH / PVOD (EIF2AK4)",
         "Whole-genome sequencing + clinical phenotypes", "National multicenter cohort",
         "Controlled access (EGA DAC application + institutional ethics)", "Overlaps GCST007228 GWAS summary stats",
         "BMPR2 rare modifiers, PVOD/EIF2AK4 penetrance", "Requires DAC approval",
         "No (ACCESS-LIMITED)", "Controlled access", "G-BMPR2-PWR, G-PVOD"),
        ("UK Biobank — Cardiac MRI, Hospital EHR & WGS/WES",
         "UK Biobank Resource", "UK", "2024", "https://www.ukbiobank.ac.uk", "UK Biobank",
         "~500,000 participants (~100,000 cardiac MRI)", "Population / Group 2 & 3 PH ICD codes",
         "CMR, spirometry, proteomics (Olink), WES/WGS, longitudinal outcomes", "Prospective population cohort",
         "Controlled access (Approved project + fee + IRB)", "Independent population cohort",
         "Early preclinical PH screening, RV-PA coupling, Group 2/3 PH", "Low Group 1 IPAH prevalence; fee required",
         "No (ACCESS-LIMITED)", "Controlled access", "G-GRP23, G-DIAG-PH"),
        ("Vivli / YODA Clinical Trial Individual Patient Data (IPD) Portals",
         "Industry Trial Sponsors via Vivli / YODA", "International", "2020-2026",
         "https://vivli.org / https://yoda.yale.edu", "Vivli / YODA",
         "Multiple Phase 2/3 PAH RCTs (patient-level)", "Group 1 PAH / PH-ILD",
         "Longitudinal RHC, 6MWD, AE timing (epistaxis/telangiectasia/Hgb), dosing", "RCT IPD",
         "Controlled access (Independent proposal + DUA + scientific review)", "Same underlying RCTs as aggregate postings",
         "Patient-level bleeding risk model, ODE calibration on longitudinal RHC", "Access timelines 3-9 mo; Merck sotatercept IPD availability varies",
         "No (ACCESS-LIMITED)", "Controlled access", "G-BLEED-IPD, G-LONG-ODE"),
    ]
    for item in ca_list:
        add(*item)

    inv_df = pd.DataFrame(rows)
    assert list(inv_df.columns) == INV_COLS
    inv_df.to_csv(HERE / "worldwide_dataset_and_evidence_inventory.csv", index=False)
    print(f"Wrote worldwide_dataset_and_evidence_inventory.csv ({len(inv_df)} rows, {len(INV_COLS)} cols, incl. {n_z_added} filtered Zenodo PH records)")

    # 2. Controlled-access PI dossier CSV
    pi_rows = []
    for item in ca_list:
        pi_rows.append({
            "dataset": item[0], "portal_or_contact": item[4], "repository": item[5],
            "approximate_n": item[6], "key_modalities": item[8],
            "access_requirements": item[10], "project_gaps_closed": item[16],
        })
    pd.DataFrame(pi_rows).to_csv(HERE / "controlled_access_pi_dossier.csv", index=False)
    print(f"Wrote controlled_access_pi_dossier.csv ({len(pi_rows)} rows)")

    # 3. Master Gap Register (40 gaps, exact 9 allowed statuses)
    gaps = [
        ("G-SMRNA-JSON", "Small-RNA Audit", "28 missing whole-file intermediate JSONs (114/142 exposed)", "RESOLVED",
         "142/142 derived/whole/*.json and first_check/*.json exposed & sum-verified (2,111,389,468 reads; 20,695 A22 vs 0 B22).", "Wet-lab qPCR/Northern validation remains separate."),
        ("G-SMRNA-WET", "Small-RNA Audit", "No experimental validation of miR-550a exact start site", "EXPERIMENTALLY DEPENDENT",
         "Sequencing annotation verified across 142 public runs.", "Requires RT-qPCR/Northern blot & functional EC/SMC assays."),
        ("G-BMPR2-INDEP", "BMPR2 Modifiers", "Naive 9-contrast Stouffer ignored shared controls (GSE117261, GSE256539)", "RESOLVED",
         "Replaced with 7 strictly independent datasets (Z_indep_7) + 9x9 covariance-adjusted Z_cov_9 (VIF=1.276) + DerSimonian-Laird random-effects (I^2, Q, LODO).", "Causality still unproven (see G-BMPR2-PWR)."),
        ("G-BMPR2-ENRICH", "BMPR2 Modifiers", "Global carrier-to-tissue concordance enrichment claim (old p=0.0005)", "CONTRADICTED",
         "After donor collapse, 3-family pairing, and independent-cohort pooling, permutation enrichment vanished completely (723 vs 726.6, p=0.5747).", "Report honestly as dissolved global signal; retain PDE8A/LTBP1 only as remodeling associations."),
        ("G-BMPR2-CAUSAL", "BMPR2 Modifiers", "PDE8A & LTBP1 claimed as causal penetrance modifiers", "CONTRADICTED",
         "Carrier-only Z weak (PDE8A p_c=0.061; LTBP1 p_c=0.304; 0 standalone q_c<0.05). External disjoint GSE254617 confirms strong remodeling association (PDE8A adj_p=0.024, PVOD p=9.0e-6; LTBP1 adj_p=1.0e-5) but NOT penetrance causality.", "Requires high-power carrier pedigree genomics."),
        ("G-BMPR2-PWR", "BMPR2 Modifiers", "Severe carrier sample-size floor (80% MDES d=1.62-2.14)", "ACCESS-LIMITED",
         "Public GEO has only 2 tiny carrier datasets (GSE79613 3 families, GSE10767 small B-cell).", "Request US PAH Biobank (>2,800 patients + relatives) & EGA EGAD00001003423 WGS."),
        ("G-COHORT-OV", "Reproducibility", "Hidden cohort overlaps: GSE254617/GSE117261 & GSE113439/GSE53408", "RESOLVED",
         "NEWLY DISCOVERED: 68/83 exact PHBI IDs shared between GSE254617 and GSE117261 (80 disjoint left). NEWLY DISCOVERED: 22/23 samples in GSE53408 are exact duplicates of GSE113439 (r=0.99917-0.99933)! Documented in cohort_overlap_and_independence_audit.csv.", "Never pool overlapping sets without deduplication."),
        ("G-EXT-REP", "External Replication", "Lack of zero-overlap external human PAH lung validation", "RESOLVED",
         "Tested 80 strictly disjoint PHBI donors in GSE254617 (r=+0.600 vs GSE117261; ANGPT2 adj_p=8.6e-9, ASPN 2.3e-14, SNAP25 4.3e-7, LTBP1 1.0e-5, PDE8A 0.024, TM7SF2 0.037, CA4 0.014; FUZ/TARS2/BIRC3/BMPR2/SOX17/OSMR fail to replicate).", "GSE130391 (GPL570) & GSE48149 (GPL16221) await local probe annotations."),
        ("G-W3-LOSO", "Lung Signature", "w3_3 LOSO top-30 AUC collapsed to 0.085-0.489 (mean 0.280)", "CONTRADICTED",
         "Root-caused: near-zero/negative rank-norm t-stat correlations across heterogeneous platforms + min|t| Winner's Curse caused 16-27/30 sign flips. In contrast, on disjoint GSE254617 (n=80), w3_3b consensus achieved AUC=0.834 & L2 LogReg (trained on GSE117261) achieved AUC=0.920 (PBMC neg control 0.190).", "Retire w3_3a naive min|t| rule; report tissue-boundary PBMC null honestly."),
        ("G-ROI-PSEUDO", "Pseudoreplication", "GSE256539 GeoMx ROIs treated as independent replicates", "RESOLVED",
         "Collapsed 220 ROIs -> 16 donors (11 IPAH, 5 Ctrl) across discover_bmpr2_shield.py, wall1_vessel_cure_sim.py, and w2_2a donor audit (only 4/15 dual-organ genes survive donor p<0.05).", "Small donor n=16 limits power."),
        ("G-FAM-PAIR", "Pseudoreplication", "GSE79613 Fam1 3 HPAH lines ungrouped in Welch test", "RESOLVED",
         "Averaged Fam1 lines & switched to 3-family paired contrast (df=2) in discover_bmpr2_shield.py & wall3_penetrance_brake_sim.py.", "Small df=2."),
        ("G-SNRNA-PSEUDO", "Pseudoreplication", "11-heart snRNA pooled nuclei overstated CM/EC/FB p-values", "RESOLVED",
         "Added donor-level Welch, MW, ordinal trend, and MixedLM. CM bioenergetics dissolved (p=1e-105 -> donor Welch p=0.438, MixedLM p=0.451); EC borderline (Welch p=0.125, MixedLM p=0.044); FB SURVIVES (Welch p=0.023, trend p=0.0087, MixedLM p=0.0020).", "Larger donor snRNA cohort needed to power CM/EC tests."),
        ("G-KLF2-YAP", "Mechanotransduction", "EC KLF2-YAP/TAZ correlation claimed from pooled snRNA", "CONTRADICTED",
         "Donor-level within-heart correlation in 11 hearts is null (mean_rho=+0.005, p=0.705). CONFIRMED in live donor-paired human EC hemodynamic stress (GSE303084, n=72): flow strongly moves KLF2/KLF4/NOS3/BMPR2/SOX17/ID1/ANGPT2/EDN1 (p=5e-10 to 0.004) while YAP1/WWTR1 mRNA stays flat (p=0.38-0.74).", "YAP/TAZ mechanosensing is post-translational (nuclear translocation); requires imaging/ChIP."),
        ("G-RV-DISJOINT", "RV Meta-Analysis", "11 snRNA hearts overlapped GSE345645 in B2 4-layer meta-Z", "RESOLVED",
         "Excluded 11 overlapping hearts (P01343-P01697) from GSE345645 (n=131 remaining); 3,427 genes pass donor-disjoint 4-layer q<0.05; 5 dual-organ genes pass GSE198618 q<0.05.", "Cross-sectional; cannot prove temporal RV failure causality."),
        ("G-W2-PROBE", "Code Integrity", "w2_2_rv_genetics_sex_paradox.py NanoString RTS probe-ID mismatch & regex bug", "RESOLVED",
         "Detected RTS0020877 probe IDs vs HGNC symbols & regex bug; standalone w2_2a_dual_organ_DONOR_LEVEL_AUDIT.csv recomputed via HGNC series matrix (only 4/15 survive donor p<0.05).", "Refactor w2_2 if rerun for manuscript tables."),
        ("G-GSE14323", "Data Hygiene", "Quarantined HCV cirrhosis dataset used as PoPH BMP9 proxy", "RESOLVED",
         "Decoupled from d3_d4_endmt_landscape_wholebody.py; replaced with real human PoPH plasma BMP9 reduction (-43%, p=0.006; Rochon 2020 PMID 32312062).", "Summary effect only; no individual-level PoPH matrix."),
        ("G-ACTRIIA-STAT", "Structural Biology", "Static contact counts overstated as binding-affinity predictors", "CONTRADICTED",
         "V1 SPR benchmark across 5 ActRIIA complexes (FDA BLA 761363 / EMA EPAR): contacts <4.5 A vs dG_exp Pearson r=+0.187 (p=0.764), Spearman rho=-0.100 (p=0.873).", "Never infer experimental Kd from contact counts alone."),
        ("G-TYR51-BB", "Structural Biology", "TYR51 crystal contacts assumed to be phenolic side-chain contacts", "PARTIALLY RESOLVED",
         "V1 50x pose perturbation (+/-1 A, +/-4 deg) showed Activin A TYR51 is 96% zero-contact (6.25 A), while BMP10/BMP9 contacts <4.5 A are backbone-dominated (bb=9.4/6.1 vs sc<4.5A=0.7/0.3; sc<6.5A=9.2/7.0). Y51S acts indirectly via beta-strand/second-shell relaxation.", "Requires converged FEP/BAR (B3) + wet-lab DSF/SPR."),
        ("G-ACTRIIA-HB", "Structural Biology", "Distance-only N/O pairs conflated with hydrogen bonds", "RESOLVED",
         "Baker-Hubbard >=120 deg audit completed: WT BMP10_7PPA has 7 distance pairs vs 0 strict H-bonds; ActA_7U5P 6->1; BMP9_4FAO 4->2.", "Superposed templates still add pose uncertainty."),
        ("G-2B0U-KNOT", "Structural Biology", "2B0U Follistatin alignment included 2 extra N-term Cys & altloc", "RESOLVED",
         "Fixed in V1.3 using deduplicated last-7 conserved cystine-knot C-alpha atoms: Kabsch RMSD dropped from 5.1-5.7 A -> 1.315 A (BMP10) and 1.330 A (BMP9), revealing consistent ND redesign hotspots (VAL15, GLN14, LEU16, ARG6, LYS18, MET50).", "Experimental Follistatin mutant binding untested."),
        ("G-B4-FS-MD", "Structural Dynamics", "Follistatin 2B0U explicit-solvent selectivity MD missing", "RESOLVED",
         "6/6 explicit TIP3P + 150 mM NaCl GPU MD runs completed (B4): core ND+FSD1+FSD2 favors ActA (-117.5 kcal/mol) over BMP10 (-94.9) & BMP9 (-93.2, COM drift +0.81 A, 76.9% retention).", "MM-GBSA is enthalpy proxy, not experimental dG; superposed starting poses."),
        ("G-B5-BMPR2-MD", "Structural Dynamics", "BMPR2 3G2F explicit-solvent variant MD missing", "RESOLVED",
         "5/5 explicit TIP3P + 150 mM NaCl 500 ps GPU MD runs completed (B5): R491W snaps Arg491-Glu386 (8.05 A, 0%), K230E breaks Lys230-Glu243 (4.61 A, 25%), C347Y doubles core water (0.5->1.05), R332Q preserves both bridges.", "500 ps single trajectory per variant; full unfolding requires us MD / DSF."),
        ("G-B3-FEP-MD", "Structural Dynamics", "21-window bidirectional Y51S FEP/BAR + n=3 MD replicates", "RESOURCE-LIMITED",
         "RUNNING LIVE on GPU (PID 78728, started 16:35 on Y51S_21w_fwd Free_ActRIIA; est. ~2.5-3.5 hr total). Left undisturbed; do not collide.", "Integrate CSV/PNG once external GPU run completes."),
        ("G-ACTRIIA-WET", "Therapeutics", "Experimental folding, Kd, selectivity & bleeding risk of I83N+Y51S", "EXPERIMENTALLY DEPENDENT",
         "Computational geometry, SPR benchmark, pose perturbation & MD completed; B3 FEP running.", "Requires recombinant expression, DSF melting, SPR/BLI vs ActA/B/GDF11/BMP9/BMP10, and in vivo bleeding assay."),
        ("G-BIFURC-GCRIT", "Math Modeling", "G_crit=0.70 over-interpreted as universal clinical threshold", "RESOLVED",
         "Dimensionless scaling proved G_crit/K_h = 2.0000 for n=2 (0.70 purely reflects illustrative K_h=0.35); bistability vanishes at n=1.", "Empirical human feedback strength K_h & n unmeasured."),
        ("G-ODE-IDENT", "Math Modeling", "Structural & practical parameter identifiability of remodeling ODE", "RESOLVED",
         "V2 Fisher Information Matrix proved steady-state only has eff_rank=3/5 (cond=2.31e20) & dynamic E(t) has cond=2.92e6; formally proved in Lean 4 (ode_steady_state_scale_nonidentifiability).", "Absolute kinetic rates require longitudinal human biopsies/imaging."),
        ("G-SOBOL-UQ", "Math Modeling", "Global sensitivity & uncertainty quantification missing", "RESOLVED",
         "V2 Saltelli/Sobol (N=4,096, +/-50% uncertainty): sequential > single 95.3%, sequential > simultaneous 0.4% (k_block drives advantage); RV 3-target gain 2.13-3.57x.", "Model-conditional uncertainty; not empirical patient RCT proof."),
        ("G-TRIAL-CAL", "Pharmacology", "Off-target bleeding / trial efficacy parameters uncalibrated", "PARTIALLY RESOLVED",
         "V2 exact binomial MLE calibrated to ZENITH (epistaxis OR=11.06 [4.36, 28.10], telangiectasia OR=9.51, Hgb OR=9.94), STELLAR (+40.8 m, PVR -234.6), and INCREASE (+31.12 m).", "90% sparing projection assumes log-linear exposure-response; unvalidated in humans."),
        ("G-WOMERSLEY", "Hemodynamics", "0D steady Poiseuille omits pulsatile wave reflection & compliance", "RESOLVED",
         "V3 15-generation asymmetric 1D Womersley tree quantified oscillatory hydraulic power at 13.3%-17.2% of total RV power (End-stage PAH: 505.3 steady + 77.4 osc mW, Z1 phase -59.3 deg); formally proved in Lean 4.", "No patient-specific 3D CT/FSI arterial geometry (requires imaging cohort)."),
        ("G-ASPIRE-BASE", "Clinical Prediction", "Longitudinal ASPIRE walk-test gain & simple baseline comparisons", "PARTIALLY RESOLVED",
         "Strict landmarked AUCs inconclusive (6m p=0.074, 12m p=0.356, 18m p=0.592). V3B test-set baselines (n=294, 35 ev): Age+Sex 0.723 vs Full 0.740 (6MWD 0.665, WHO-FC 0.524).", "Lacks RHC, NT-proBNP, and CMR features in public split."),
        ("G-CMR-BASE", "Clinical Prediction", "Small public CMR dataset (n=38) limits RV imaging modeling", "DATA-LIMITED",
         "public_cmr.xlsx loaded & audited (38 x 65 cols); insufficient n for ML training/validation.", "Requires PVDOMICS or UK Biobank CMR."),
        ("G-PEN-FIT", "Genetics / Penetrance", "BMPR2 penetrance simulator unanchored to human age-of-onset curves", "PARTIALLY RESOLVED",
         "V4 fitted sex-stratified Weibull cure-fraction curves to Larkin 2012 & Evans 2016 (F pi=0.414, M pi=0.138, lambda=40.3 yr, k=2.66; 3.00x sex ratio; bootstrap 95% CIs).", "No individual-level carrier pedigree survival data (needs US PAH Biobank/EGA)."),
        ("G-CLINGEN", "Genetics / Rules", "Outdated variant interpretation rules not checked", "RESOLVED",
         "Downloaded & parsed official ClinGen PH VCEP BMPR2 v2.0.0 (Zenodo 21434642, approved 2026-01-30; 28 ACMG/AMP codes, 78 mentions).", "Applies to BMPR2 classification rules, not polygenic modifiers."),
        ("G-LEAN-SCOPE", "Formal Verification", "Over-broad theorem names implied biological proof beyond algebra", "RESOLVED",
         "Added explicit Epistemic Scope headers to all 5 Lean 4 files; added 3 new genuine theorems (105 -> 108 main / 195 total; 0 errors, 0 sorry, 0 axioms under Lean 4.36.0).", "Formalization covers mathematical models only, never empirical biology."),
        ("G-HARDCODE", "Reproducibility", "Hardcoded local absolute paths in legacy scripts", "RESOLVED",
         "All new/updated scripts use portable relative paths, env vars, or Path.home() fallbacks; repo-wide local-home-path grep verified clean.", "Check full grep after final manuscript edits."),
        ("G-MR-GWAS", "Causal Genetics", "Tiny GWAS subset vs full GCST007228 summary stats", "RESOLVED",
         "Full 11.37M-SNP GCST007228 two-sample MR & SuSiE colocalization completed in B1.", "Primarily European ancestry; lacks non-European PAH GWAS."),
        ("G-PVOD", "PH Subtypes", "Limited public PVOD human molecular data", "DATA-LIMITED",
         "Disjoint GSE254617 includes PVOD n=3 (n=6 total), showing PDE8A PVOD vs FD p=9.0e-6, LTBP1 p=0.006, ACVRL1 p=0.0033, ASPN p=6.2e-5.", "Severely underpowered (n=3-6); requires EIF2AK4/PVOD consortium cohort."),
        ("G-GRP23", "PH Subtypes", "Group 2 (HFpEF) & Group 3 (ILD/COPD) lack human multi-omics & safe drugs", "ACCESS-LIMITED",
         "INCREASE benchmark integrated (+31.12 m, SpO2 neutral); GSE48149 downloaded for metadata.", "Requires PVDOMICS / UK Biobank / dedicated Group 2 & 3 cohorts."),
        ("G-LONG-ODE", "Dynamic Calibration", "No longitudinal patient-level RHC + biopsy time series", "ACCESS-LIMITED",
         "Theoretical ODE identifiability & Sobol UQ exhausted (V2).", "Requires PVDOMICS or Vivli/YODA longitudinal RHC IPD."),
        ("G-BLEED-IPD", "Clinical Safety", "Individual-level bleeding risk predictor unavailable", "ACCESS-LIMITED",
         "Aggregate ZENITH ORs computed via MLE (V2).", "Requires trial sponsor IPD via Vivli/YODA or prospective cohort."),
        ("G-DIAG-PH", "Early Diagnosis", "No simple validated noninvasive blood/imaging test for early PAH/PVOD", "CLINICALLY DEPENDENT",
         "Lung RNA signatures do NOT transfer to PBMC blood (GSE131793 AUC=0.190-0.590).", "Requires prospective multicenter diagnostic study with catheter gold standard."),
        ("G-WORLD-INV", "Evidence Governance", "Unstructured external search without reproducible API log", "RESOLVED",
         "Logged 63 REST API queries across 8 sources (Zenodo, GEO, BioStudies, DataCite, Figshare, ClinicalTrials.gov, EuropePMC, OpenAlex); built filtered 17-column inventory.", "Controlled-access records & non-English paywalled journals remain outside automated APIs."),
    ]
    for g in gaps:
        assert g[3] in ALLOWED_STATUSES, f"Bad status: {g[3]}"
    gdf = pd.DataFrame(gaps, columns=[
        "gap_id", "domain", "original_problem", "status",
        "evidence_and_work_performed", "remaining_limitations_or_requirement"
    ])
    gdf.to_csv(HERE / "master_gap_register.csv", index=False)
    print(f"Wrote master_gap_register.csv ({len(gdf)} gaps)")
    print(gdf["status"].value_counts().to_string())


if __name__ == "__main__":
    main()
