# Design Decisions Log (v2)

**Study:** `rubisco-activity-specificity-pareto-identifiability`  
**Author:** Pomirleanu Vlad-Andrei  

1. **Exact `9I27` ↔ *Nature* 2025 Prywes DMS verification:** Programmatic sequence alignment checks all `457` overlapping residues between `9I27` chain A and `prywes2025_dms.csv`, confirming **`100.00%` identity at offset `0`** prior to shell stratification.
2. **Outer second-shell expansion (`5–16 Å`) driven by physics and DMS tolerance:** Module 7 shows `6–12 Å` carries median DMS fitness `0.063` (strongly constrained), whereas `>12 Å` carries median fitness `0.781`, matching both the `R = 15 Å` electrostatic peak (`ρ = +0.565`, `p = 0.023`) and McDonald 2025 distal hits (`15.9–20.1 Å`). Module 8 therefore scans `5.0–16.0 Å` while retaining strict steric clash, buried-charge, and DMS tolerance (`>= 0.45`) gates.
3. **Charge-balanced dipole pairing (Theorem 6):** Double-mutant design explicitly reports net monopole shift `ΔΦ_C2` and highlights pairs whose opposing formal charges cancel `ΔΦ_C2` to `< 3.5 kJ/mol`.
4. **Honest negative-test retention:** Extended 4-feature LOOCV ridge on `n=16` PDBs degrades `R²` from `+0.035` to `-0.877` (overfitting) and is reported directly rather than pruned.
5. **Compact repository footprint (`< 30 MB`):** Raw `prywes2025_dms.csv` (`2.4 MB`), `AF_KIE_analysis.xlsx`, and all `22` gzipped biological-assembly CIFs are kept in `.cache_pdb/` during execution, distilled into compact JSON summaries in `data/`, and deleted prior to commit.
6. **Zero-CDN offline explorer & strict audit gate:** `interactive/explorer.html` contains zero external URLs; `audit/independent_verify.py` enforces zero banned words, forbidden labels, personal pronouns, non-finite JSON, broken links, missing `F1–F8` figures, and `< 30 MB` folder budget.
