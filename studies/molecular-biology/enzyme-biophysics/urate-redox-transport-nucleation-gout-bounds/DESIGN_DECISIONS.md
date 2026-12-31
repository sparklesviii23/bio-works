# Design Decisions

**Authors:** Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu  
**Scope:** Methodological record for theoretical modeling and public-data reanalysis; not medical advice or clinical dosing guidance.

1. **Verifying `ADH1B*2` (`HIS47`) from raw atomic coordinates:** Automated auditing revealed that `1U3U` retains `ARG47` and `1HDZ` carries `GLY47`; querying RCSB for `P00325` identified `1HDY` as the authentic `HIS47` structure.
2. **Flagging rat vs. human `URAT1` cryo-EM structures:** Automated UniProt accession extraction caught rat `Q3ZAV1` on `9J72`, `9J5W`, and `9J75` alongside human `Q96S37` on `9B1F`, `9B1G`, and `9B1H`, preventing cross-species residue-numbering confusion (`ARG477` rat vs. `ARG473` human).
3. **Direct `RXQ_RX` prescription integration in NHANES:** Cross-sectional gout studies suffer from reverse causation because urate-lowering therapy drops diagnosed patients below `6.8 mg/dL`. Parsing `RXQ_RX_I.xpt` and `RXQ_RX_J.xpt` directly identifies treated individuals alongside Theorem 10 sharp partial-ID bounds.
4. **Zero external dependencies in `sklearn`-free NHANES regression:** Module 3 uses exact L2-regularized `L-BFGS-B` logistic regression (`scipy.optimize`) and exact Mann–Whitney AUROC so the entire data pipeline runs inside `PY_DATA`.
5. **Hepatic acetaldehyde proxy caveat:** In Module 2's acute hepatorenal ODE, the intra-hepatic unbuffered acetaldehyde trace serves strictly as a directional genotype ordering diagnostic (elevated in `Lys+` vs. `Glu/Glu`), not plasma steady-state concentration.
6. **100% offline interactive explorer & compact footprint:** `interactive/explorer.html` embeds inline JSON and SVG rendering with zero CDN URLs; transient caches (`.cache_data/`, `__pycache__/`, `.pytest_cache/`) are deleted before commit (`< 30 MB`).
