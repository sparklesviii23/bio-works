# Analysis Protocol

**Authors:** Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu  
**Scope:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Module Pipeline
1. **Module 1 (`[CONDITIONAL MATH]`):** Ten closed-form symbolic theorems verified in `SymPy` (`residual == 0`) plus `500` seeded random draws each (`5,000` total) in `src/module1_symbolic_theorems.py`.
2. **Module 2 (`[OBSERVED DATA] + [EXPLORATORY SIMULATION]`):** Live JATS XML parsing of `PMC5451470` (`Sakiyama et al., 2017`) testing `Model H0` vs. `Model H1` with Fisher exact tests, paired with a zero-fit `2,000`-draw acute ethanol hepatorenal ODE ensemble (`±30%` jitter).
3. **Module 3 (`[OBSERVED DATA]`):** Live retrieval of two independent CDC NHANES cycles (`2015–2016 _I`, `2017–2018 _J`; `DEMO`, `BIOPRO`, `MCQ`, `ALQ`, `DR1TOT`, `RXQ_RX`). Temporal holdout trains exclusively on `2015–2016` and evaluates zero-refit on `2017–2018`. Direct `RXQ_RX` prescription lookup plus Theorem 10 partial-ID bounds address ULT reverse causation.
4. **Module 4 (`[OBSERVED DATA]`):** Raw mmCIF coordinate parsing of 12 RCSB PDB structures (`6 URAT1` cryo-EM + `ADH1B*1`, `ADH1B*2`, `ALDH2`, `XDH`, `ABCG2`) with automated UniProt ortholog and mutation flagging.
5. **Module 5 (`[OBSERVED DATA] + [EXPLORATORY SIMULATION]`):** Non-circular Van 't Hoff MSU solubility fit strictly on in vitro physical-chemistry data (`10–40 °C`), 2D Ostwald nucleation phase diagram, zero-refit population comparison to NHANES strata, Theorem 9 14-day flare ODE, and counterfactual scenario ensemble.

## 2. Anti-Circularity & Data Hygiene
- Symbolic theorems and Van 't Hoff calibration parameters are frozen prior to evaluating NHANES strata or `PMC5451470` odds ratios.
- Observational `ΔR²` from NHANES cross-sectional dietary recall is explicitly separated from causal treatment shares.
- Automated coordinate verification replaced candidate structures lacking `HIS47` (`1U3U`, `1HDZ`) with verified `ADH1B*2` (`1HDY`) and flagged rat `Q3ZAV1` orthologs among `URAT1` cryo-EM entries (`9J72`, `9J5W`, `9J75`).
