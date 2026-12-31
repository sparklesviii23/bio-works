# Pre-Registered Protocol: Causal-to-Human Translation of APOE3 Christchurch (R136S) Across 931 Sporadic Human Brains

- **Study folder:** `apoe3-christchurch-causal-human-resilience-translation`
- **Registration status:** Frozen prior to inspecting holdout datasets `GSE206744`, `GSE118553`, `GSE132903`, and `GSE33000`.
- **Scope note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.
- **Verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Single Unresolved Scientific Question

Which causal transcriptional axis perturbed by `APOE3 Christchurch (R136S)` in **isogenic knock-in experiments** (`GSE338592` human `PSEN1 E280A` hiPSC neural cultures and `GSE297743` humanized `APOE3-R136S` microglia under amyloid and tau challenge) translates **zero-refit out-of-sample** to:
1. **Holdout H1 (`GSE206744`, `5,483` single nuclei, `N = 1` Colombian `PSEN1 E280A + APOE3ch/ch` homozygote patient):** tau-spared `Frontal Pole` and `Hippocampus` versus tau-breakthrough `Occipital Cortex`.
2. **Holdout H2 (`GSE118553`, `112` unique human donors):** sporadic dementia-resistant `AsymAD` (`33`) versus symptomatic `AD` (`52`) in association cortex (`Entorhinal`, `Temporal`, `Frontal`) while remaining flat in `Cerebellum`.
3. **Holdout H3 (`GSE132903` `n = 195` MTG + `GSE33000` `n = 624` PFC [`310 AD`, `157 Huntington's Disease`, `157 Controls`] = `819` donors; `931` total sporadic donors across H2+H3):** separating `AD vs Control` and specifically **`AD vs Huntington's Disease`** after adjusting for age, sex, and pan-neuronal markers (`RBFOX3`, `ENO2`, `SNAP25`).

## 2. Competing Pre-Registered Axes (Frozen Before Holdouts)

- **`H_A` (`HSPG_Endolysosomal_Tau_Gate`, 22 genes):** `LRP1, LRP8, VLDLR, SDC1, SDC2, SDC3, SDC4, GPC1, EXT1, EXT2, NDST1, HS6ST1, HS6ST3, SULF1, SULF2, BIN1, PICALM, RAB5A, RAB7A, VPS35, VPS29, CTSD`.
- **`H_B` (`cGAS_STING_Type1_IFN_Innate`, 22 genes):** `CGAS, STING1, TBK1, IRF3, IRF7, IRF9, STAT1, STAT2, ISG15, IFIT1, IFIT2, IFIT3, IFITM3, MX1, OAS1, OAS2, BST2, CXCL10, USP18, IFIH1, DDX58, C3`.
- **`H_C` (`Lipid_OXPHOS_Synaptic_Homeostasis`, 22 genes):** `ABCA1, ABCG1, PLIN2, ACSL1, CLU, LPL, GPX4, NDUFS1, NDUFB8, NDUFV1, COX4I1, COX5A, UQCRC1, ATP5F1A, ATP5F1B, SOD2, TFAM, PPARGC1A, NPTX2, SYP, PVALB, SLC1A2`.
- **`H_0` (Red-Team Nulls):** `1,000` size-matched (`k = 22`) random background gene-set permutations plus pan-neuronal/age/sex residualization.

## 3. Clone-Level Pseudobulk & Donor-Level Independence

- In `GSE338592`, both **strict `3-vs-3` CRISPR clone-level** pseudobulk (averaging technical replicates within clones `c1`, `c2`, `c3`) and replicate-level (`7-vs-3`) statistics are reported to expose pseudoreplication.
- In `GSE118553`, multi-region association cortex values are averaged to **1 score per unique human donor** before hypothesis testing.
- In `GSE33000`, `AD vs Huntington's Disease` serves as an explicit neurodegeneration-specificity control.
