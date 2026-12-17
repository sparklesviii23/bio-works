"""Public citations. Keys keep labels consistent between the print and digital reports."""

import csv
from pathlib import Path

sources = {}


def add(key, label, link):
    if key in sources:
        raise KeyError(key)
    if type(link) == int:
        link = f"https://pubmed.ncbi.nlm.nih.gov/{link}/"
    if link.startswith("PMC"):
        link = f"https://pmc.ncbi.nlm.nih.gov/articles/{link}/"
    if link.startswith("10."):
        link = "https://doi.org/" + link
    sources[key] = (label, link)


add("archive", "User research archive · member digests", "results/provenance.csv")
add("atlas", "User atlas · source text", "input/atlas.txt")
add("bmpnet", "Combinatorial BMP signaling", "PMC5612783")
add("spr", "Binding measurements across assays · Table 2", "PMC11346422")
add(
    "review",
    "FDA integrated review. Tables 39 to 49, 56, 57 and Figure 7",
    "https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761363Orig1s000IntegratedR.pdf",
)
add(
    "fda",
    "FDA prescribing information · 2026",
    "https://www.accessdata.fda.gov/drugsatfda_docs/label/2026/761363s012s016s017lbl.pdf",
)
add("bmphet", "Circulating BMP9 and BMP10 heterodimers", "PMC6052235")
add("han", "Circulating proteomics during treatment", "10.1183/13993003.01483-2024")
add("pilot", "BMP target engagement · nine treated patients", 42160453)
add("pulsar", "PULSAR · randomized phase 2 study", "10.1056/NEJMoa2024277")
add("pulsarg", "PULSAR · BMPR2 subgroup analysis", 40035659)
add(
    "abstract",
    "Variant responses · ERS abstract only",
    "https://publications.ersnet.org/content/erj/68/suppl70/oa1221",
)
add("lox", "LOXL2 and experimental vascular remodeling", "PMC11482525")
add("antag", "Experimental ligand antagonism · preprint", "PMC12424817")
add("d2", "DELPHI-2 carrier screening", "PMC8295506")
add(
    "gencons",
    "International genetic testing consensus",
    "https://publications.ersnet.org/content/erj/61/2/2201471.full",
)
add("pvsex", "PVDOMICS · sex and right heart outcomes", 39524046)
add("carriers", "Deep phenotyping of unaffected carriers", 38991711)
add(
    "clin",
    "ClinGen · current PAH gene assessments",
    "https://search.clinicalgenome.org/kb/conditions/MONDO:0015924/by-gene",
)
add("curate", "ClinGen · published expert curation", "PMC10766870")
add("sox", "SOX17 regulatory loci and PAH", 30527956)
add("bbj", "BioBank Japan · summary statistics", "https://pheweb.jp/downloads")
add(
    "bolt",
    "BOLT-LMM specification · ALLELE1",
    "https://alkesgroup.broadinstitute.org/BOLT-LMM/BOLT-LMM_manual.html",
)
add("eqtl", "eQTL Catalogue · release 8", "https://www.ebi.ac.uk/eqtl/Data_access/")
add("inter", "INTERVAL blood expression genetics", "PMC11906350")
add("natri", "Single-cell lung eQTL study", 38548990)
add("catheter", "Pulmonary artery endothelial sampling", "PMC10728171")
add("artery", "Elastin in PH associated with left heart disease", 37479718)
add("explant", "Lung proteomics and transcriptomics", "PMC12391885")
add("spatial", "Spatial transcriptome of IPAH lesions", "PMC11348978")
add("clone", "Clonality of plexiform endothelium", 9486960)
add("transplant", "Two transplants in one patient", 41577266)
add("iron", "Iron trials in nonanemic PAH", 33735594)
add("rvrna", "Human RV molecular atlas", "PMC13753616")
add("chamber", "Paired ischemic heart samples", "PMC6629151")
add("protein", "Boucherat et al. · RV matrix proteins", "10.1038/s44161-022-00113-w")
add(
    "tables",
    "RV protein tables · pinned data mirror",
    "https://github.com/yanqin-niu/PH-RV-remodeling/tree/99a86bff9ed3779a2d780fc2a574a4c93dc293e6/data/raw",
)
add("ct", "Human RV unloading in CTEPH", "10.1038/s44161-025-00672-8")
add("ran", "Ranolazine · small randomized trial", 33223140)
add("mr", "CMR prognostic cohort", 31862635)
add("mrdata", "CMR data · version 1", "10.17632/863psf5dcx.1")
add("br", "Brussels RV cohort", "PMC9119555")
add("brdata", "Brussels data", "10.5281/zenodo.5574447")
add(
    "defs",
    "Seventh WSPH · definitions and diagnosis",
    "https://publications.ersnet.org/content/erj/64/4/2401324",
)
add("guidelines", "ESC and ERS guidelines for PH", "10.1093/eurheartj/ehac237")
add("ers", "ERS PAH treatment update · 2026", 42705705)
add("trans", "Longitudinal IpcPH cohort", 37332851)
add("cadence", "CADENCE · phase 2 CpcPH with HFpEF", 41904795)
add("passion", "PASSION · CpcPH with HFpEF", 38939948)
add("partition", "Pressure partition study in PAH", 43115008)
add("increase", "INCREASE · PH with interstitial lung disease", 33440084)
add("perfect", "PERFECT · PH with COPD", 38811045)
add("gas", "Oxygenation · meta-analysis of randomized trials", 41073131)
add("focus", "FOCUS · prospective pulmonary embolism follow-up", 35484821)
add("race", "RACE · inoperable CTEPH", 35926542)
add("pvod", "PVOD and PCH · genetic cohort", 28087362)
add("pvrev", "PVOD clinical review", 40104258)
add("edema", "Small PVOD series · edema", 36523326)
add("delay", "Diagnosis delay survey", 38357903)
add("detect", "DETECT · high-risk systemic sclerosis", 23687283)
add("platelet", "Published platelet RNA classification study", 37345802)
add("ehr", "PAH phenotype validation at two sites", 33345949)
add("tilea", "Țilea et al. · laboratory ratios", 40941614)
add("zenith", "ZENITH · high-risk PAH", 40167274)
add("hyper", "HYPERION · recently diagnosed PAH", 41025556)
add("deesc", "Treatment de-escalation · observational evidence", 42341978)
add("bleed", "Real-world EHR safety analysis", "PMC13209685")
add("rise", "RISE observational study", "PMC13689535")
add("aspire", "ASPIRE · longitudinal walk study", "PMC11289657")
add("aspdata", "Sheffield · ASPIRE release", "10.15131/shef.data.24573370.v1")
add("animal", "Animal models and translational limits", 40528193)
add("omop", "Mapping PH registries to OMOP", "PMC8565035")
add(
    "pvdata",
    "PVDOMICS · BioLINCC access",
    "https://biolincc.nhlbi.nih.gov/studies/pvdomics/",
)
add(
    "wc",
    "RNA general-k · pinned source",
    "https://github.com/sparklesviii23/solved-conjectures/tree/c09e766e09e7ff32a467ce7f78b98c81ce4a883c/research/rna-general-k",
)
for k, l in [
    ("turner-designability", "Turner model"),
    ("rna-canonical-occupancy-folding", "Canonical occupancy and folding"),
    ("rna-mod-and-knots", "Modifications and knots"),
]:
    add(
        k,
        l + " · pinned source",
        "https://github.com/sparklesviii23/bio-works/tree/8380bc3acfd8b7cf497b98d9348aff48bda45931/"
        + k,
    )
add(
    "eterna",
    "Eterna model comparisons",
    "https://github.com/sparklesviii23/eterna-v1-hard-puzzles",
)
for num in (
    10767,
    75793,
    163456,
    169471,
    185479,
    210248,
    228643,
    254617,
    243193,
    303084,
    277556,
    134890,
    33463,
    117261,
    113439,
    48149,
    130391,
    84538,
    24988,
    198618,
    240921,
    249696,
    345645,
    345643,
    345646,
    256539,
    272776,
    293580,
    334990,
    335228,
    335339,
    325715,
    325416,
    236251,
    317316,
    229083,
    240923,
    242014,
    120852,
):
    add(
        str(num),
        "GSE" + str(num),
        "https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE" + str(num),
    )


def write_sources():
    with Path("results/sources.csv").open("w", newline="") as f:
        c = csv.writer(f)
        c.writerow(["key", "source", "url_or_file"])
        c.writerows((k, *v) for k, v in sources.items())


add("ferro", "Ferroptosis and pulmonary inflammation", 39421926)
add("pvc", "Multibeat coupling and worsening", 32384024)
add("pvpipe", "Pressure-volume computational pipeline", 41171248)
add("rvshock", "Acute RV failure physiology", "PMC12687080")
add("tap", "TAPSE/sPAP validation in severe PH", 31500448)
add("postop", "Longitudinal motion after cardiac surgery", 37875236)
add(
    "godeep",
    "PVRI GoDeep global PH registry",
    "https://pvrinstitute.org/learning-research/godeep-global-ph-registry",
)

add(
    "phase3",
    "1000 Genomes · Phase 3 reference",
    "https://www.internationalgenome.org/data-portal/data-collection/phase3",
)
add(
    "lddiagnostic",
    "Summary-statistic LD mismatch",
    "https://stephenslab.github.io/susieR/articles/rss_mismatch.html",
)
add(
    "priors",
    "Variant-specific priors and colocalization",
    "10.1371/journal.pgen.1011697",
)
add(
    "carrierdata",
    "GSE79613 · family endothelium",
    "https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE79613",
)
add("carrierblood", "BMPR2 signaling across PH subgroups", "PMC13617594")
add("suhx", "SuHx and hypoxia RV study", "10.1152/physiolgenomics.00166.2012")
add("42579", "GSE42579", "https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE42579")
add(
    "panuk",
    "Pan-UKB · UK Biobank project 31063 · CC BY 4.0",
    "https://pan.ukbb.broadinstitute.org/downloads/",
)
add(
    "panukref",
    "Karczewski, Gupta, Kanai et al. · Pan-UKB, 2025",
    "10.1038/s41588-025-02335-7",
)
add(
    "ukfield",
    "UK Biobank · blood count definitions",
    "https://biobank.ndph.ox.ac.uk/ukb/label.cgi?id=100081",
)
add("gtex8", "GTEx Portal · V8 gene TPM and annotations", "https://gtexportal.org/home/downloads/adult-gtex/bulk_tissue_expression.GTExv8")
add("gtexpaper", "GTEx Consortium · 2020", "10.1126/science.aaz1776")
add("gwascat", "GWAS Catalog · GCST007228", "https://www.ebi.ac.uk/gwas/studies/GCST007228")
add("phwarning", "PAH phenotype misclassification and MR", 40967765)
add("mechcell", "Variable stiffness response in human PAECs", "PMC11707666")
add("matchedipsc", "Matched native and iPSC-derived endothelium", "PMC5387706")
add("mixture", "Combinatorial BMP signaling across contexts", "PMC9127470")
add("mixdata", "CaltechDATA · BMP response profiles", "https://data.caltech.edu/records/4ry4k-5gf89")
add("phospho", "Endothelial BMP9 and BMP10 phosphoproteomics", "PMC10910747")
add("gtex11", "GTEx V11 · tissue QTLs and fine mapping", "https://gtexportal.org/home/downloads/adult-gtex")
add("gtexapi", "GTEx API · precomputed associations", "https://gtexportal.org/api/v2/redoc")
add("kremer", "Right ventricular mass and changes in load", 43071796)
add("kremerdata", "Kremer et al. · supplementary tables and figures", "PMC13792361")
add("scg", "Chan, Klein, Fan and Inan · SCG-RHC · PhysioNet, version 1.0.0", "10.13026/133d-pk11")
add("scgpaper", "Intracardiac pressure in heart failure", "PMC9347221")
add("ste", "ASD Simplified Technical English · Issue 9", "https://www.asd-ste100.org/assets/files/ASD-STE100_ISSUE9.pdf")
add("kamp", "Kamp et al. · Hannover research letter, Table 1 · public manuscript", "https://www.mhh.de/fileadmin/mhh/lebao/downloads/Letter_Sota_Response_BMPR2.pdf")
add("gu", "Family endothelial cells and compensatory pathways", 28017794)
add("catnotes","eQTL Catalogue · release history", "https://www.ebi.ac.uk/eqtl/Release_notes/")
add("qtd7","eQTL Catalogue · dataset sizes in release 7", "https://github.com/eQTL-Catalogue/eQTL-Catalogue-resources/blob/master/data_tables/dataset_metadata_r7.tsv")
add("qtd8","eQTL Catalogue · dataset sizes in release 8", "https://github.com/eQTL-Catalogue/eQTL-Catalogue-resources/blob/master/data_tables/dataset_metadata_r8.tsv")
add("dutch","Dutch IPAH and PVOD panel study · 126 patients","PMC7602048")
add("dnmt","Germline and somatic variants in the PAH Biobank",40878867)
add("rare26","Additional variants in PAH genes with lower evidence",41882294)

add("biopsyrisk","Transbronchial biopsy in PH · systematic review",36867520)
add("interact","Patient-specific endothelial measurements during catheterization",42612575)
add("flow","Endothelial responses to shear and pressure · preprint",40766446)
add("integrin","Integrin and the pulmonary artery in PAH",39829438)

add("lymph","Pulmonary lymphoid tissue in IPAH",22108206)
add("endmt","Endothelial to mesenchymal transition in PH","10.1161/CIRCULATIONAHA.114.008750")

add("mwpl","Metabolomics Workbench · ST005219 · PR003370","10.21228/M82W1V")
add("mwsmc","Metabolomics Workbench · ST003455 · PR002128","10.21228/M8JN72")
add("mwnmr","Metabolomics Workbench · ST000464 · PR000356","10.21228/M81K5Z")
add("plasmamet","Plasma in 402 patients with PAH and 76 controls","PMC13756107")
add("smcmet","Metabolic changes in arterial smooth muscle","PMC11786732")
add("isotope","Stable isotope data in human pulmonary artery cells",31942023)
add("fission","Mitochondrial fission and metabolism","PMC11889635")
add("glutamine","Glutamine metabolism and pulmonary hypertension",40680382)

add("painverse","Patient-specific mechanical inversion in the proximal pulmonary arteries",33836475)
add("paivus","Ultrasound of elastic pulmonary arteries in pulmonary hypertension",12591838)
add("pacmr","Constitutive models and imaging of the pulmonary artery",36068032)
add("shell","Inflation of cylindrical and spherical shells","10.1007/s10659-021-09823-x")

add("cdg","Parameter inference in pulmonary hypertension",36854380)
add("cdgdata","CDG NCSU, cardiovascular system model, PH observations","https://github.com/mjcolebank/CDG_NCSU/tree/a700810b8514494a81975f82f6ee70aa7534681c/Cardiovascular-Systems-Model-PH/OUT")

add("cadencerv","Cardiac imaging in CADENCE",42999959)
add("transfull","Full tables from the postcapillary progression study","PMC10271598")
add("quantile","R sample quantile definitions","https://stat.ethz.ch/R-manual/R-patched/RHOME/library/stats/html/quantile.html")
add("wilcoxon","R rank sum and signed rank tests","https://stat.ethz.ch/R-manual/R-patched/RHOME/library/stats/html/wilcox.test.html")

add("acutevq","Acute gas exchange and pressure in COPD with PH",19875684)
add("tetons","Phase 3 trials in idiopathic pulmonary fibrosis",42149993)
add("tetonpool","Combined analysis of two trials in idiopathic pulmonary fibrosis",42776606)
add("gasdata","Published oxygenation forest plots","PMC12519707")
add("maron","Trial of tadalafil in veterans with pulmonary hypertension and COPD","PMC9053004")
add("waxpat","US 11730710, Table 11, oxygen saturation at week 16","https://patents.justia.com/patent/11730710")
add("waxmirror","US 11730710, Table 11, alternate source","https://trea.com/information/treatment-for-interstitial-lung-disease/patentgrant/ab9920e6-3077-4a58-bbed-981460cc0a59")
add("wan","Estimation of a mean and standard deviation from quartiles",25524443)
add("revman","Cochrane statistical methods in Review Manager 5","https://www.cochrane.org/authors/handbooks-and-manuals/handbook/current/statistical-methods-revman5")

add("cthistory","Venous thromboembolism history and molecular phenotypes",42877973)
add("ctmicro","Human vein and capillary disease in CTEPH",25142477)
add("ctpea","Single cell RNA from human endarterectomy specimens","PMC12912402")
add("ctartery","Molecular associations in chronic thromboembolic pulmonary hypertension",32110389)
for num in (249694,291508,271435):
    add(str(num),"GSE"+str(num),"https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE"+str(num))

add("ctearly","Baseline computed tomography after acute pulmonary embolism",36621756)
add("ctearlyconf","Expert assessment in the FOCUS subset","10.1093/eurheartj/ehac544.1901")
add("ctimage","Expert review of initial images in six hospitals",34854928)

add("pvscore","Identification of venous or capillary involvement in PAH",42275164)
add("pvsupp","PVOD score, Figures S3, S6 and S9 and supplementary methods","PMC13519332")
add("pvdeath","Fatal pulmonary edema in pulmonary veno-occlusive disease",9440597)
add("hoslem","Hosmer and Lemeshow test in ResourceSelection version 0.3-6","https://rdrr.io/cran/ResourceSelection/src/R/hoslem.test.R")

add("mildph","Outcomes in mild pulmonary hypertension in the UK","PMC10659956")
add("platefull","Classification criteria and sampling in the platelet study","PMC10356096")

add("ehrtables","Validation data and sampling, Tables 2, 4 and 5","PMC8129727")
add("ehrtest","External validation of claims algorithms, Table 4","PMC5833187")

add("tileafull","Admission biomarker study. Tables 1 through 6","PMC12428362")
add("tileacrit","Comment on the interpretation of NTAR and RGR",41515550)
add("tileareply","Response on units, repeated admissions and events",41515551)
add("delong","Nonparametric covariance analysis for areas under the curve",3203132)
add("medroc","MedCalc methods for ROC intervals","https://www.medcalc.org/en/features/roccurves.php")

add("pbapprox","Approximation of sums of independent Bernoulli variables","10.1137/S0040585X9797821X")

add("mirbase22","miRBase release 22","https://www.mirbase.org/download/PREVIOUS_RELEASES/22")
add("mircurrent","miRBase current release","https://www.mirbase.org/download/CURRENT/README/")
add("ena","European Nucleotide Archive. PRJNA1439884","https://www.ebi.ac.uk/ena/browser/view/PRJNA1439884")
add("cfdna","Plasma cell-free DNA in PAH",36004627)
add("vesicles","CD62e-positive endothelial microparticles",19782291)
add("notch","NOTCH3 extracellular domain",41514036)
add("notchdata","NOTCH3 study tables and cohort definitions","PMC12823441")

add("blackwell","Blackwell order for binary experiments. Proposition 18","https://arxiv.org/abs/1401.3146")
add("emaZ","EMA assessment report on ZENITH. Tables 23, 36 and 38 to 40","https://www.ema.europa.eu/en/documents/variation-report/winrevair-vr-0000278021-epar-assessment-report_en.pdf")
add("longsafety","Longitudinal safety from the start of treatment in SOTERIA and parent studies","https://publications.ersnet.org/content/erjor/early/2026/10/22/23120541.01546-2026.full.pdf")
for trial,study in [("PULSAR","03496207"),("STELLAR","04576988"),("ZENITH","04896008"),("HYPERION","04811092")]:
    add("tab"+trial.lower(),trial+" baseline and event counts. NCT"+study,"https://clinicaltrials.gov/study/NCT"+study+"?tab=results")

add("withdrawals","Olsson and colleagues. Withdrawal of prostacyclin pathway therapy",40268508)
add("regular","Cohn and Kumar. Universal optimality on spheres","10.1090/S0894-0347-06-00546-7")
add("theta","NIST Digital Library of Mathematical Functions. Equation 20.5.3","https://dlmf.nist.gov/20.5#E3")
for code,study in [("waterloo","07700303"),("sirius","07266519"),("sofapi","07357974"),("vascreg","07487441")]:
    add(code,("Vascular imaging" if code=="vascreg" else code.upper())+" study record. NCT"+study,"https://clinicaltrials.gov/study/NCT"+study)

add("walkgab","Gabler and colleagues. Trial effects and prediction interval, Table 4","PMC4237273")
add("imhof","Distribution of quadratic forms in normal variables","10.1093/biomet/48.3-4.419")
add("trialmeta","Hemodynamic changes and event rates. Figure 2 and Tables S2 to S4","PMC8556931")
add("deathrev","Death counts by trial and treatment, Table 1","PMC9639175")
add("barst","Epoprostenol trial, Table 4 and mortality",8532025)
add("air","AIR study. Pressure measurements before and after inhalation",12151469)
add("trep","Subcutaneous treprostinil, indexed resistance and deaths",11897647)
add("berap","Beraprost and clinical events",12821234)
add("super","SUPER-1 trial",16291984)
add("superctd","Connective tissue disease subgroup of SUPER-1",17985403)
add("apath","APATH. Deaths and change in pulmonary vascular resistance",22362846)
add("patent1","Riociguat. PATENT-1 events in the two main arms","https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=8092c64b-e240-43c3-9d2e-e0dd7708d96f")
add("pvripd","Hemodynamics as intermediate endpoints in PAH","PMC4146736")
add("risktrial","Risk scores and clinical worsening in two trials",41738165)
add("lowgoal","Low-risk status in three trials",37230098)
add("cwdeath","Clinical worsening and mortality in PAH trials",35862151)
add("regdefs","ClinicalTrials.gov. Results data elements","https://clinicaltrials.gov/policy/results-definitions")
add("ctqueries","Frozen registry search results","input/trial_query.tsv")
for k,code in [("arrow","02234141"),("torrey","04456998"),("apd","02279160"),("elevate","04712669"),("fres","04732221")]:
    add(k,"Registry entry and study results. NCT"+code,"https://clinicaltrials.gov/study/NCT"+code+"?tab=results")

add("rats","Right ventricular RNA in six rats","PMC11608234")
add("273007","GSE273007","https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE273007")
add("ratproject","Raw paired fragments. PRJNA1139786","https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1139786")
add("transcript","Ensembl data releases","https://ftp.ensembl.org/pub/")
add("kallisto","kallisto. RNA sequence quantification","10.1038/nbt.3519")
add("kallversion","kallisto 0.52.0","https://github.com/pachterlab/kallisto/releases/tag/v0.52.0")
add("sratk","NCBI. Sequence Read Archive toolkit","https://github.com/ncbi/sra-tools/wiki/01.-Downloading-SRA-Toolkit")
add("sraobj","NCBI. Public SRA files on AWS","https://www.ncbi.nlm.nih.gov/sra/docs/sra-aws-download/")
add("ani400","Review of experimental treatments in animals","PMC8266793")
add("repurpose","Review of drugs for other indications. Table 1","PMC7682234")
add("negph","Negative trials in pulmonary hypertension",40620169)
add("anireg","Registry search. Data at the time of review","input/animal_query.tsv")
add("animalmap","Animal study index. Selected fields","input/animal_labels.tsv")
add("animixed","Eligibility codes for the trial records","input/animal_review.tsv")
add("ranstudy","Two registrations of the ranolazine study",29531764)
add("carved","Carvedilol and right heart function in rats",20508210)
add("metrat","Metformin and pulmonary pressure in rats",27296990)
add("metmct","Metformin in experimental disease",19814724)
add("simrat","Simvastatin in rats",12406854)
add("simreversal","Simvastatin and disease reversal in rats",12963647)
add("simnull","Negative statin study in rats",17675370)
add("imatrat","Two kinase inhibitors in rats",18955668)
add("imatreversal","PDGF inhibition in experimental disease",16200212)
add("spirorat","Aldosterone and pulmonary pressure",22787113)
add("spirorat2","Mineralocorticoid receptor antagonism",23457185)
add("simsix","Simvastatin and right ventricular mass",20460548)
add("asastat","ASA-STAT. Aspirin and simvastatin",21593252)
add("impres","IMPRES. Oral imatinib",23403476)
add("imatpilot","Imatinib pilot trial",20581169)
add("impahct","IMPAHCT. Inhaled imatinib",41738079)
add("sorafenib","Sorafenib dose study",20010555)
add("spiron","Spironolactone crossover study",32426108)
add("carvedph","Carvedilol in the PAHTCH trial",28814664)
add("terg","Terguride trial and other therapies",32034759)
add("viph","Review of inhaled aviptadil and other agents",23997048)
add("metsap","NCT03617458. Statistical analysis plan, section 1.24","https://cdn.clinicaltrials.gov/large-docs/58/NCT03617458/Prot_SAP_000.pdf")
for k,code in [("mettrial","03617458"),("carvtrial","02507011"),("spirotrial","02253394"),
               ("piog","00825266"),("asareg","00384865"),("simreg","00180713"),("ranreg","02829034"),
               ("ranreg2","01839110"),("imreg","00902174")]:
    add(k,"Registry results. NCT"+code,"https://clinicaltrials.gov/study/NCT"+code+"?tab=results")



add("pahtchreg","PAHTCH registry results. NCT01586156","https://clinicaltrials.gov/study/NCT01586156?tab=results")
add("pahtchpaper","PAHTCH. Figure 3 and Tables 1 and 5","10.1172/jci.insight.95240")


add("godeep26","PVRI GoDeep. Data as of January 2026","PMC13013090")
add("trifit","TriNetX. Cardiac rehabilitation in PH",38152382)
add("trisota","TriNetX. Follow-up data for sotatercept",41485617)
add("nistdp","NIST SP 800-226. Guidelines for evaluating differential privacy guarantees","https://csrc.nist.gov/pubs/sp/800/226/final")
add("balle","Analytic calibration of the Gaussian mechanism","https://proceedings.mlr.press/v80/balle18a.html")
add("secure","Secure aggregation for machine learning","10.1145/3133956.3133982")
add("negbin","Distributed noise for a count","PMC5598559")
add("binarydp","Optimal binary differential privacy via graphs","10.1109/JSAIT.2024.3384183")

add("pvunits","Units for the pulmonary vascular resistance index","PMC6712411")
add("rhcpit","Pressure measurements during right heart catheterization","PMC9487613")

add("gupte","Universally optimal privacy mechanisms for minimax agents","https://arxiv.org/abs/1001.2767")
add("ghosh","Universally utility-maximizing privacy mechanisms","10.1137/09076828X")

add("rdwh","Distributions of red cell volume and the histogram width","PMC7754411")
add("rdwcalc","Definitions of red cell distribution width","PMC12797824")
add("medpct","MedCalc. Summary statistics and percentile ranks","https://www.medcalc.org/en/manual/summary-statistics.php")
add("kdigo","KDIGO 2024 guideline. Practice points 1.1.3.1 and 1.1.3.2","https://kdigo.org/wp-content/uploads/2024/03/KDIGO-2024-CKD-Guideline.pdf")
add("stagefive","National Kidney Foundation. Chronic kidney disease, stage G5","https://www.kidney.org/kidney-topics/stage-g5-chronic-kidney-disease-ckd")

add("pvdlong","Longitudinal PVDOMICS · protocol version 1.2","https://lriapps.ccf.org/pvd/L-PVDPROTOCOL_v1.2.pdf")
add("pvdtop","TOPMed · PVDOMICS genetic data in dbGaP","https://www.ncbi.nlm.nih.gov/projects/gap/cgi-bin/study.cgi?study_id=phs002451.v1.p1")
add("pvbase","PVDOMICS · initial clinical classification","PMC9897285")
add("pvdict","BioLINCC · PVDOMICS 2026a data dictionary","https://biolincc.nhlbi.nih.gov/media/studies/pvdomics/data_dictionary/PVDOMICS_2026a.pdf")
add("pvforms","BioLINCC · PVDOMICS case report forms","https://biolincc.nhlbi.nih.gov/media/studies/pvdomics/PVDOMICS_Case_Report_Forms.pdf")
add("pvmetric","PVDOMICS · imaging and metabolites","PMC13240081")
add("ukcluster","Protein groups in serial samples · Figure 4 and supplement","PMC12369885")

add("gdfgradient","Transpulmonary proteomics in heart failure · Tables 2 and 3","PMC12784310")
add("olinkgdf","Olink Target 96 Cardiovascular II · GDF2 assay","https://olink.com/assay/target/cardiovascular-ii/growth-differentiation-factor-2")
add("npx","Olink · relative quantification","https://olink.com/knowledge/faq?query=npx")

add("gtexnames","GTEx · sample attributes and isolation batch","https://www.ncbi.nlm.nih.gov/projects/gap/cgi-bin/GetListOfAllObjects.cgi?object_type=variable&study_id=phs000424.v8.p2")

add("ratsra","NCBI. Sequence Read Archive project PRJNA1139786. Submitted file names","https://www.ncbi.nlm.nih.gov/sra/?term=PRJNA1139786")
add("hcoppaper","HCOP resources","10.1093/bib/bbab155")
add("hcop","HGNC. Human and rat orthology predictions","https://www.genenames.org/tools/hcop/")
add("hcopterms","HGNC license","https://www.genenames.org/about/license/")
add("genego","Bioconductor 3.21. Genome annotation for human genes","https://bioconductor.org/packages/3.21/data/annotation/html/org.Hs.eg.db.html")
add("matrixgo","GO 0030198. Extracellular matrix organization","https://amigo.geneontology.org/amigo/term/GO%3A0030198")
add("collagengo","GO 0030199. Collagen fibril organization","https://www.ebi.ac.uk/QuickGO/term/GO%3A0030199")
add("arb","Arb real ball arithmetic","https://flintlib.org/doc/arb.html")

add("townson","BMP9 and BMP10 at two temperatures. Figures 1 and 2",22718755)
add("growth","Type II receptor binding. Table 2",35643319)
add("aykul","Kinetic fits. Supplementary Tables S1 to S3",26961869)
add("aykuls","Supplementary Tables S1 to S3. Numerical values","https://ars.els-cdn.com/content/image/1-s2.0-S0021925820401103-mmc1.pdf")
add("actc","Activin A and B. Supplementary file 2",35736809)
add("nodal","Activin A reference measurements. Table 1",25603319)
add("bmpfour","BMP4 binding. Table 1",27365221)
add("bli","Single and mixed receptor measurements. Tables 2 and 3",34241280)

add("arterybench","Mechanical measurements on human conduit arteries. Figures 1 and S1 to S9",37479718)
add("arterydata","Source data for the conduit artery study","https://pmc.ncbi.nlm.nih.gov/articles/PMC10362055/#Sec45")

if __name__ == "__main__":
    write_sources()
