# Data Sources and Provenance

Every experimental benchmark, crystal structure, isoform sequence, and population frequency used in this study comes from public open-access scientific repositories. No private or restricted patient-level records are included.

## 1. RCSB Protein Data Bank (30 mmCIF Crystal Structures)

Retrieved via RCSB PDB (`https://files.rcsb.org/download/<PDB_ID>.cif.gz`). All 30 structures use 610-aa numbering (`O00255-1`); positions $\ge 150$ map $+5$ to clinical 615-aa numbering (`NM_000244.4`).

- **Primary Wild-Type Functional States (7):** `4GQ6` (WT + MLL1 MBM1), `7UJ4` (WT + Revumenib `OQ4`), `8VA6` (WT + Ziftomenib `K5O`), `9WKU` (WT + Bleximenib `9N6`), `9WN9` (WT + Enzomenib `2IZ`), `9WKW` (WT + Emilumenib/DS-1594 `7IX`), `6WNH` (WT + Covalent M-808 `7MM`).
- **Mutant Drug Co-Crystals (9):** `8E90` (M327I + Revumenib), `8VA5` (M327I + Ziftomenib), `9PY8` (G331R + Ziftomenib), `9PY9` (T349M + Ziftomenib), `9PYA` (Ziftomenib mutant), `9WKV` (M327I + Bleximenib), `9WNA` (M327I + Enzomenib), `9WKX` (M327I + DS-1594), `9WNJ` (M327I + Ziftomenib).
- **Mutant MLL1 & Apo Reference Structures (14):** `9C4S` (G331R + MLL1), `9C4T` (M327I + MLL1), `9C4U` (T349M + MLL1), `9C4V` (G331D + MLL1), `9C4W`–`9C4Z` (Apo mutants), `7O9T` (Apo WT), `3U88` (MLL1 + LEDGF), `3U86` (JunD), `6O5I` (MI-3454), `6PKC` (VTP-50469), `9WNI` (WT + Ziftomenib).

## 2. Open-Access Literature & Experimental Supplements (Europe PMC)

- **`PMC13377036`** (*Nature Communications*, 2026): Raw Excel supplements (`MOESM4`, `MOESM6`, `MOESM7`, `MOESM12`) parsed into `results/benchmarks/biochemical_ki_30.csv`, `matched_ki_ic50_fig4b.csv`, `base_editor_screen_2478.csv`, and `cellular_ic50_fig3a_37lines.csv`.
- **`PMC13507986`** (*Blood*, 2026): Independent MV4;11 cellular $\mathrm{GI}_{50}$ and biochemical FP $\mathrm{IC}_{50}$ benchmark for ziftomenib and revumenib across WT, T349M, G331R, M327I, and G331D.
- **`PMC13233292`** (*Leukemia*, 2026): MSKCC/NYU clinical case documenting eradication of revumenib-resistant `MEN1` M327I (`29.8% -> 0.000%`) after switching to bleximenib.
- **`PMC11490872`** (*Journal of Biological Chemistry*, 2024): Experimental MLL1 dissociation kinetics (`G331D` $t_{1/2} = 24\text{--}72\text{ h}$ vs. WT $7.7\text{ min}$).
- **`PMC11419783`** (*Blood*, 2024): Preclinical characterization of bleximenib (`JNJ-75276617`).
- **`PMC12630542`** (2025): `KAT6A/7` inhibitor `PF-9363` overcoming `G331D+T349M` and `MEN1`-WT resistance in `MLL`-r and `NUP98`-r PDX models.
- **`PMC13334795`** (*Blood Advances*, 2026): Children's Oncology Group (`N = 1,750`) `RAS`-mutant `KMT2A`-r prognostic cohort and dual menin + MEK inhibition.
- **`PMC13272672`** (2026): Plasma cfDNA early detection of emergent `MEN1` resistance mutations.

## 3. Sequence Isoforms and Human Germline Population Frequencies

- **UniProt `O00255` & NCBI RefSeq (`NM_000244.4` 615-aa vs. `NM_130799` 610-aa):** Exact coding sequences used for 1-nt transition/transversion codon mapping and 610-aa/615-aa alignment.
- **gnomAD v4.1 (`MEN1`, GRCh38):** Gene constraint (`pLI = 1.00`, `LOEUF = 0.204`) and 713 mapped 615-aa missense variants (`results/benchmarks/gnomad_v4_men1_missense_615.csv`).
