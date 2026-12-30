# Aging Clock, Atomic APOE Electrostatics, Molecular Subtypes & Connectome Cliff

End-to-end biophysical modeling and real-data testing across five open frontiers of Alzheimer's disease:

1. **Aging-Clock Mystery** — Gompertz incidence (`T_d = 5.35 yr`, `R² = 0.9979`), 6 physical clocks, and real DLBS exponential acceleration tests.
2. **3D Atomic APOE2/APOE3ch Shield + PubChem Screen** — Real RCSB PDBs (`1NFO`, `1NFN`, `1GS9`, `2L7B`), Debye–Hückel electrostatics (`51.6×` stronger local R136S shift vs. distal `-1` control), and live PubChem screening of 18 FDA generics (exploratory only).
3. **Five Hidden Molecular Subtypes** — Tijms 2024 mixing attenuation (`+15.5 pp` precision matching gain) and real DLBS 4-axis independence (`PR = 3.70/4.00`).
4. **Ground Zero Neurons & Day-1 Spine-Collapse Gap** — Cable ATP fragility (`ρ = +0.874` vs. Braak rank) and real Edinburgh Day-1 arena (`21.2%` churn vs. `34.4%` Aβ+).
5. **Brain Power-Grid Percolation & Early-Warning Flickers** — Real 68-region human connectome (`A4b_hub_cascade f₅₀ = 0.0294` vs. `A2_AD_tau_order f₅₀ = 0.3235`) and real DLBS cortical-thickness cliff (`2.53 mm`, `ΔAIC = +16.82`).

## Deliverables
| File | Description |
| --- | --- |
| `interactive/five_frontiers_lab.html` | Single-file offline interactive explorer (zero CDNs) |
| `paper/alzheimer_five_frontiers.pdf` | Compiled research paper with 6 vector PDF figures |
| `paper/SUMMARY.md` | Concise summary of computed bounds, hypotheses inconsistent with model or data, and open tests |
| `figures/F1_*.pdf` – `F6_*.pdf` | Vector SVG + PDF figures for all 5 frontiers + synthesis |
| `results/*.json` | Structured, finite-JSON outputs and PubChem cache |
| `audit/independent_verify.py` | Integrity, JSON-purity, zero-CDN, and disk-budget (`< 30 MB`) audit |

## Quickstart
```bash
chmod +x run.sh
./run.sh
```
Runs Frontiers 1–5 (reusing cached PubChem data when present), synthesis, offline HTML builder, report generator, LaTeX PDF compilation (`tectonic`), `pytest -q tests/`, and `python -m audit.independent_verify`.

## Honest Limits
- Computational drug repurposing candidates from PubChem are **exploratory hypotheses only — not medical advice or dosing recommendations**.
- Isolated APOE2 crystal (`1NFO`) does **not** show lower static N-terminal patch potential than APOE3 (`1NFN`), indicating dynamic salt-bridge switching or lipidation matters.
- DLBS population-mean amyloid SUVR does **not** show exponential acceleration (`ΔAIC = -1.09`).
- Real Edinburgh Day-1 competing-risk model `H4` achieves best LOAO log-loss (`0.6029`) but modest single-spine AUROC (`0.594`).
- Intact DLBS W1→W3 age-adjusted thickness CV did **not** predict memory decline (`p = 0.658`).
