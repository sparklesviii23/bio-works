# Design Decisions

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Methodological record for theoretical modeling and public-data reanalysis; not medical advice or clinical dosing guidance.

1. **Affine-invariant zero-refit module scoring (Theorem 10):** Cohort-level z-scores standardize `FPKM`, `TPM`, and `log2-CPM` onto a common scale without fitting any weights to responder labels.
2. **Handling `GSE91061` `PRCR` labels & paired biopsies:** Response label `PRCR` maps cleanly to responders (`n = 10` pre-tx), while paired `Pre` and `On` biopsies directly test Theorem 9 adaptive remodeling (`IFNG`, `IDO1`, `CXCL9`, `PDCD1`).
3. **Exact `4H2I` `AMPCP` ligand ID (`A12`):** Automated HETATM inspection mapped the phosphonate inhibitor `A12` directly to the dinuclear `Zn²⁺` pair (`2.06 Å`).
4. **Transparent reporting of cross-cancer heterogeneity:** Underpowered cohorts (`GSE126044`, `n = 16`) and non-significant pre-treatment modules (`GSE91061`, `p = 0.420`) are reported alongside significant results (`GSE176307`, `p = 0.030`; pooled `MERI` `0.661`).
5. **100% offline interactive explorer & compact repository:** `interactive/explorer.html` embeds JSON and SVG inline (zero CDN URLs); transient caches are excluded before commit (`< 30 MB`).
