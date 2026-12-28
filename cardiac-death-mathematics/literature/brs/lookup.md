# Supplemental lookup record • 2026-12-27 UTC

The enumerated searches and selection accounting are in discovery/ and README.md. Below are targeted retrieval and checking routes, not extra systematic screens. The original PMID/DOI crosswalk and access.csv contain the retained citations and exact URLs.

## Europe PMC targeted lookups

Queries used with REST search (format=json, resultType=lite, pageSize 20 for the first group, 18 for the second). Results were used to follow citation chains and resolve identifiers. Only the additional IDs identified in README enter the supplemental denominator.

```
TITLE:"Contemporary Perspectives on J-Wave Syndromes"
TITLE:"Brugada syndrome" AND TITLE:"delay" AND AUTH:Postema
TITLE:"Brugada syndrome" AND TITLE:"absence" AND AUTH:Zumhagen
TITLE:"Brugada syndrome" AND TITLE:"ajmaline" AND TITLE:"conduction"
TITLE:"Brugada" AND TITLE:"consensus" AND FIRST_PDATE:[2024-01-01 TO 2026-12-27]
TITLE:"Brugada" AND TITLE:"ventricular fibrillation" AND (TITLE:mapping OR TITLE:drivers OR TITLE:mechanisms)

AUTH:Monaco AND TITLE_ABS:Brugada AND PUB_YEAR:2025
TITLE_ABS:Brugada AND TITLE_ABS:"ventricular fibrillation" AND TITLE_ABS:rotor AND SRC:MED
TITLE_ABS:"Brugada syndrome" AND TITLE_ABS:"conduction" AND TITLE_ABS:"repolarization" AND PUB_YEAR:2026
```

## Web retrieval and verification strings

```
Pannone in vivo mapping human VF Brugada repolarization heterogeneity pdf 100% cliff episodes VUB
BRAVE Brugada ablation trial VF full text trial registration 2025 2026 randomized Pappone
2026 Brugada syndrome ESC guidance diagnosis provoked ESC 2022 guideline ventricular arrhythmia Brugada original recommendations
"in vivo mapping" "cliffs" Pannone "BrS" 94.3 site:researchportal.vub.be OR site:academic.oup.com OR filetype:pdf
"Right ventricular outflow tract high-density" Brugada lines conduction site:academic.oup.com
"Brugada Syndrome Ablation" BRAVE 25 0.288 95% ablation 2025 25 Nademanee fulltext pdf
"Pannone" "cliffs" "28" "BrS" "19" phase VF maps controls 2024 "rotational" patient
"cliff" "VF" "BrS" "photogrammetry" ECGi control mapping Pannone filetype:pdf 2024
"author correction" "Brugada" "Barc" supplementary original article corrected 2022 genome
site:vub.be "vubirfiles" OR "ws/portalfiles" OR "portal" filetype:pdf "VUB" accepted version
"Genetic Testing in Brugada Syndrome" "30-Year" filetype:pdf Pannone Brussels genetic testing BrS
"Cardiac Electrophysiological Substrate" "Supplemental Table 1" Zhang BrS 25 ECGI demographic spontaneous patients age
site:academic.oup.com "Brugada syndrome" "Recommendation Table" "2022 ESC Guidelines" 43 diagnosis clinical features
```

OpenAlex works by DOI for PMIDs 39624903, 40294736, 38747976, 38426305 and 25810336 identified additional university copies. Some publisher pages returned HTTP 403, a retired VUB mirror returned 503 and OpenAlex content required authentication. Official university repositories provided the four non-PMC PDFs in access.csv. Public Figshare article lookup by resource DOI for Z15, V24 and G24 returned no linked items. No accounts or access agreements used. Public PMC XML and available supplements were accessed from the NCBI open-data bucket. For PDFs, text extraction used pdftotext -layout and key pages were visually checked with pdftoppm. The H15 supplement's Online Methods used the public document XML. Only derived summaries have been retained.

BRAVE registration was checked against the primary trial conference abstract [Heart Rhythm late-breaking trials](https://www.heartrhythmjournal.com/article/S1547-5271%2825%2902182-4/fulltext) and the ClinicalTrials.gov acronym, title and sites. The proof omits the final digit. The registry record and final publication are not harmonized. Trial registry status refers to metadata at retrieval, not current care guidance.
