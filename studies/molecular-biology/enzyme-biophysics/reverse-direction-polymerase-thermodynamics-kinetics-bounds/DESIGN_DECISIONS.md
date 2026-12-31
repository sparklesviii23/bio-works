# Design Decisions

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Documentation of methodological choices for theoretical modeling and public-data reanalysis; not medical advice.

1. **Separating equilibrium thermodynamics from kinetic `5'-PPP` traps:** Canonical `3'→5'` extension using `5'-NTP` monomers produces the identical net chemical reaction as `5'→3'` extension (`Chain_n + NTP ↔ Chain_{n+1} + PPi`). Modeling `k_pyro` and `k_deact` explicitly as off-pathway kinetic sinks prevents conflating thermodynamic favorability with kinetic stall and distributive death (Theorems 1–4).
2. **Including `exo−` targets alongside `exo+` analysis:** All four Millennium Problem #11 targets (`Taq`, `T7 RNAP`, `M-MLV RT`, `Phi6 RdRP`) operate with `q = 0` (`exo−`). Evaluating both `exo+` (Theorem 1–2) and `exo−` (Theorems 3–4, 9) regimes avoids over-attributing the directional asymmetry solely to proofreading.
3. **Direct EuropePMC XML parsing over manual transcription:** All Thg1/TLP kinetic tables (`PMC11404450`, `PMC3985462`, `PMC3061083`, `PMC3701042`) are parsed programmatically from cached JATS XML downloaded via `curl -sfL` with retry logic, retaining raw small-sample counts and reporting `p = 0.067` honestly for `PMC3985462`.
4. **Automated PDB hygiene auditing:** Both engineered mutations (`1RTD`, `4MH8`) and non-catalytic `Ca²⁺` trap ions (`3IAY`) are detected programmatically and flagged explicitly rather than silently pooled as wild-type `Mg²⁺` catalytic pairs. `4MH8` (apo) is excluded from the inter-metal mean (`n = 7` holo `5'→3'` structures vs `n = 8` holo `3'→5'` structures).
5. **Direct GitHub DMS retrieval (`PB1DMS` + `PB2-DMS`):** Raw CSVs from `YuanLiUmich/PB1DMS` and `jbloomlab/PB2-DMS` provide clean, versioned, reproducible substitution matrices aligned to `7NHX` chain `B` (`98.35%` WT identity) without fragile third-party parquet endpoints.
6. **Zero external dependencies in interactive explorer:** `interactive/explorer.html` embeds its JSON payload inline with pure SVG plotting and zero CDN links, ensuring permanent offline operation.
7. **Compact repository footprint:** Transient caches (`.cache_data/`, `__pycache__/`, `.pytest_cache/`) are excluded prior to commit while keeping `src/`, `results/`, `figures/`, `paper/`, `interactive/`, `tests/`, and `audit/` fully self-contained under `30 MB`.
