# Analytical Protocol & Data Provenance

**Author:** Pomirleanu Vlad-Andrei

**Epistemic Status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope:** Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## 1. Formal & Symbolic Verification Protocol

1. **Pure Lean 4 Core Formalization (`formal/CrisprZeroAtpBounds.lean`):**
   - Toolchain pinned to `leanprover/lean4:v4.36.0` in [formal/lean-toolchain](formal/lean-toolchain).
   - Zero external library imports (no Mathlib), zero incomplete placeholders, zero native code reflection, and zero custom declarations outside standard Lean 4 core.
   - All algebraic inequalities and Markov generator identities are formulated over exact rational numbers (`Rat`), natural numbers (`Nat`), and normalized finite probability distributions (`FinDist`).
2. **Continuous & Stochastic Symbolic Cross-Verification (`src/module1_symbolic_theorems.py`):**
   - Twelve continuous-time and differential/integral identities (`T1` through `T12`) are checked symbolically in SymPy `1.14.0` until algebraic residuals simplify identically to `0`.
   - Every symbolic theorem undergoes `500` independent randomized parameter draws (`6,000` total draws; deterministic seed `20270101`).

## 2. Empirical Data Acquisition & Hygiene Protocol

All raw external files are fetched from official public scientific archives, stored exclusively in `.cache_data/` (excluded from repository size budget), and recorded with SHA-256 cryptographic digests in `results/*.json`:

1. **High-Throughput CRISPR R-Loop Binding & Cleavage Kinetics (`src/module2_crispr_rloop_kinetics.py`):**
   - **Archive:** Finkelstein Lab `NucleaSeq` + `CHAMP` repository (`Supplemental_File_1.xlsx`, Jones et al., *Nature Biotechnology* 39, 84-93, 2021).
   - **Inclusion Criteria:** All `29,964` target rows across `sgRNA 1` (`7,081`), `sgRNA 2` (`7,081`), `crRNA 3` (`7,901`), and `crRNA 4` (`7,901`). Single-mismatch analysis includes exact protospacer substitutions at positions `1..20` relative to the cognate PAM; double-mismatch epistasis pairs (`13,680` enzyme-pair measurements) match each two-substitution variant `(s1, s2)` to its two constituent single substitutions measured on the same guide library.
   - **Primary Metrics:** Log10 cleavage specificity $\log_{10} S = \log_{10} k_{\mathrm{clv,matched}} - \log_{10} k_{\mathrm{clv,variant}}$, apparent `dCas9` binding penalty $\Delta\mathrm{ABA}$ ($k_B T$), and log10 epistasis $\varepsilon_{12} = \log_{10} S_{12} - (\log_{10} S_1 + \log_{10} S_2)$, tested via Spearman rank correlation, Mann-Whitney U tests, Wilcoxon signed-rank tests, and `1,000`-draw permutation tests.

2. **Atomic 3D Structural & Canonical Sequence Hygiene (`src/module3_pdb_audit.py`):**
   - **Archives:** RCSB Protein Data Bank mmCIF coordinate files (`16` experimental structures: `4ZT0`, `4UN3`, `4OO8`, `5F9R`, `5B2R`, `5FQ5`, `6O0Z`, `6O0Y`, `5Y36`, `7Z4K`, `7Z4L`, `7Z4J`, `7S4U`, `7S4X`, `6VPC`, `5B43`) and UniProt REST FASTA sequences (`Q99ZW2` `SpCas9`, `U2UMQ6` `AsCas12a`, `P0AG76` `TadA`).
   - **Hygiene Checks:** Automated detection of catalytic trap substitutions (`D10A` in `RuvC-I`, `H840A` in `HNH`) from both resolved coordinate residues and `_struct_ref_seq_dif` records, preventing misinterpretation of catalytically inactivated crystal traps as wild-type active complexes.
   - **Geometric Metrics:** Minimum Euclidean distance from catalytic anchor $C_\alpha$ (`His840`/`Ala840` in `SpCas9`, `Asp908` in `AsCas12a`) to resolved DNA backbone phosphorus (`P`) atoms; `REC3` sensing domain (`residues 497-713`) contacts within `8.5 A` of RNA/DNA phosphates; and `TadA-8e` (`chains E, F`) `ssDNA` bubble phosphate count within `10.0 A` in `6VPC`.

3. **High-Throughput Base-Editor Single-Molecule Bystander Outcomes (`src/module4_base_editor_bystanders.py`):**
   - **Archives:** BE-Hive public Figshare repositories (Arbab et al., *Cell* 182, 463-480, 2020; efficiency tables `DOI: 10.6084/m9.figshare.10673816`, single-molecule allele frequency tables `DOI: 10.6084/m9.figshare.10678097`).
   - **Inclusion Criteria:** Eight matched human `12kChar` screens (`HEK293T` and `U2OS` across `ABE`, `BE4`, `evoAPOBEC1-BE4`, and `eA3A-BE4`, `57,077` efficiency rows) filtered to loci with $\ge 50$ total deep-sequencing reads and at least one substrate base inside the active canonical editing window (`positions 4-8` for `ABE`, `BE4`, `eA3A-BE4`; `positions 3-9` for hyperwide `evoAPOBEC1-BE4`), yielding `30,776` evaluated window outcome distributions.
   - **Exact Absolute Pure Yield Reconstruction:** Overall edited read fraction $F_{\mathrm{edit}}$ from the efficiency table is multiplied by the conditional single-molecule frequency of alleles carrying the target base conversion at the focal window position (closest to canonical center position `6`) and wild-type bases at all non-focal protospacer positions.
   - **Negative / Assumption-Boundary Control & Permutation Audit:** Evaluates both the unweighted equal-rate bound ($r = 1$, $B = B_{\mathrm{window}}$) and the empirically rate-weighted hazard ratio bound $C(\rho)$ ($\rho = -\sum_{j \ne \mathrm{focal}} \ln(1 - p_j) / [-\ln(1 - p_{\mathrm{focal}})]$), quantifying where deaminase motif selectivity ($r > 1$) departs from naive equal-rate counting alongside a `1,000`-shuffle label permutation null.

4. **Cellular `BER`/`UNG` Repair Partitioning & Chromatin `ATP`-Remodeler Rescue (`src/module5_repair_and_chromatin_rescue.py`):**
   - **Causal `+/- UGI` & Cross-Cell Repair Partitioning:** Pairs `HEK293T_12kChar_eA3A.pkl` (`+UGI`) against `HEK293T_12kChar_eA3A_noUGI.pkl` (`-UGI`, `4,730` shared human genomic targets) to quantify `UNG`-mediated `C->G/A` transversion partitioning vs. `C->T` transition retention (`p_rep`) and normalized single-edit purity enrichment among surviving transition alleles, alongside cross-editor `ABE` inosine vs. `CBE` uracil transversion comparison across `HEK293T` and `U2OS`.
   - **Nucleosome Breathing & `SNF2h (+ATP)` Kinetics:** Fits origin-anchored first-order cleavage rate constants across `0..120 min` timecourses from open-access `eLife` source tables (Isaac et al., *eLife* `5:e13450`, 2016) spanning `601` nucleosome positions `RNA#1..RNA#6`, natural `5S` vs. `601` breathing substrates, and `SNF2h + ATP` active ISWI remodeling (`3` biological replicates).
   - **In Vivo Human Chromatin Occupancy Validation:** Evaluates `18,363` complete human chromosomal sgRNA records from Horlbeck et al. (*eLife* `5:e12677`, 2016), computing raw and Doench-sequence-adjusted partial Spearman correlations and ordinal-quintile stratification against `MNase-seq` nucleosome signal.
