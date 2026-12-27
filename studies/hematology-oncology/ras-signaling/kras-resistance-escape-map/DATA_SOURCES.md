# Data Sources and Provenance

Every crystal structure, experimental deep mutational scanning table, clinical resistance benchmark, sequence transcript, and population frequency used in this study comes from public open-access scientific repositories. No private or restricted patient-level records are included.

## 1. RCSB Protein Data Bank (18 mmCIF Crystal Structures)

Retrieved via RCSB PDB (`https://files.rcsb.org/download/<PDB_ID>.cif.gz`):

- **OFF-State Covalent G12C Switch-II Pocket (4):** `6OIM` (Sotorasib `MOV`), `6UT0` (Adagrasib `M1X`), `9DMM` & `9PZY` (Divarasib `A1AWR`).
- **Dual-State Non-Covalent G12D Switch-II Pocket (2):** `7RPZ` (MRTX1133 GDP `6IC`), `7T47` (MRTX1133 GTP/GMPPCP `6IC`).
- **ON-State Tri-Complex Molecular Glues + CYPA (8):** `9AX6` (Daraxonrasib/RMC-6236 G12D, KRAS chain B + CYPA/ligand `A1AHB` chain C), `9BG6` (G12V), `9BGC` (G12R), `9BGB` (Q61H), `9BFX` (Elironrasib/RMC-6291 G12C, KRAS chain A + CYPA chain D + ligand `A1AOD`), `8G9P` (RMC-4998), `8TBF` (RMC-7977 WT), `8TBL` (RMC-7977 G12D).
- **Native Signaling & Nucleotide States (4):** `6XI7` (KRAS-GTP + RAF1-RBD-CRD), `6VJJ` (KRAS-GTP + RAF1-RBD), `6EPL` (KRAS + SOS1), `4OBE` (KRAS-GDP).

## 2. Experimental Deep Mutational Scanning & Open-Access Literature (Europe PMC)

- **`PMC10866706`** (Weng et al., *Nature* 2024): Supplementary Table S5 (`41586_2023_6954_MOESM6_ESM.xlsx`), containing 29,928 experimental thermodynamic free-energy measurements across 3,453 unique KRAS substitutions (`folding`, `RAF1`, `PIK3CG`, `RALGDS`, `SOS1`, `DARPin K27`, `DARPin K55`, `full length RAF1`), parsed into `results/benchmarks/weng2024_kras_dms_ddG.csv`.
- **Open-Access Full-Text Cohorts & Reviews:** `PMC11111408` (*Nature* 2024, RMC-7977), `PMC11149917` (*Cancer Discovery* 2024, RMC-6236), `PMC9394399` (*Cancer Discovery* 2022, JDQ443 / Sotorasib / Adagrasib mutant IC<sub>50</sub>), `PMC10293011` (*Nature Cancer* 2023, YAP1/TEAD bypass), `PMC11528210` (2024 PDAC resistance), `PMC13308734` (2025 KRAS resistance drivers & combinations), alongside published benchmarks from Awad et al. (*NEJM* 2021), Koga et al. (*JTO* 2021), Tanaka et al. (*Cancer Discovery* 2021), and Wang et al. (*J Med Chem* 2022).

## 3. Coding Sequence and Human Germline Population Frequencies

- **NCBI RefSeq `NM_004985.5` & Ensembl `ENST00000311936` (GRCh38, KRAS4B 188 aa):** Exact minus-strand coding coordinates used for 1-nt transition/transversion hazard mapping and gnomAD variant translation.
- **gnomAD v4.1 (`KRAS`, GRCh38):** Gene constraint (`pLI = 0.9998`, `LOEUF = 0.226`, `oe_mis = 0.482`) and 131 mapped KRAS4B germline missense variants (`results/benchmarks/gnomad_v4_kras_missense.csv`).
