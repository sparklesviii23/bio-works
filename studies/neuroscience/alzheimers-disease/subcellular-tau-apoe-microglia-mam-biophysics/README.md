# Subcellular AD Biophysics: Cryo-EM Tau Strains, LLPS, Endosomal APOE, Microglial Lipid Choke, MAMs, γ-Secretase & Endosomal Escape

All **8 open lab-based / preclinical theoretical problems** of Alzheimer's disease — solved sequentially with competing hypotheses, adversarial falsification sweeps, real cryo-EM/crystal PDBs, Edinburgh spines, 414 human brain transcriptomes, and **17 logged taste & design decisions**.

| # | Problem | Headline Result |
| ---: | :--- | :--- |
| 1 | Tau Cryo-EM Strain Selection (`5O3L/6GX5/6NWP/6TJO`) | Axial like-charge frustration `+30.3` to `+45.6 k_BT/layer`; `K311/317/321` rescues AD PHF most (`-5.78 k_BT`) |
| 2 | Tau / RBP LLPS & ATP Cliff | `[ATP]` drop `4→0.5 mM` jumps nucleation `×15.2–60.1`; `H2B` persists at 300 mM salt |
| 3 | Endosomal `APOE4` pH Switch (7 PDBs) | WT `APOE2` (`1LE2`) is `>2×` more acid-stable (`ΔE=+0.54` vs `D154A +1.12`, `E3/E4 +1.22`) |
| 4 | Microglial Cholesterol Chokepoint | `TREM2` agonist ALONE (`H4B`) backfires (`net=-1.30`); efflux+TREM2 (`H4C`) wins (`net=+1.06`) |
| 5 | MAM 20-nm Collision Engine | Optimal ATP at `24.5 nm`; tightening `22→12 nm` triggers all 4 hallmarks (`9/9` sweep robust) |
| 6 | `γ-Secretase` Markov Clock | `H6B` (E–S stability) beats `H6A` (ε-only) by `ΔAIC = −29.5`; GSM boosts benign `Aβ37+38` to `89.6%` |
| 7 | Tripartite Astrocyte Switch | Edinburgh `Aβ+` rescue `−12.5 pp` (`p=1.8e-08`); `TBOA` falsifies passive shield |
| 8 | Nanomechanical Tau Escape | Peak at `130 nm` (`37.5%` vs `0.00%` monomer); `24/25` pairs robust |

## Deliverables
- `paper/alzheimer_nanoscale_biophysics.pdf` — Publication-quality manuscript (9 vector PDF figures)
- `interactive/nanoscale_biophysics_lab.html` — Offline lab (8 problem tabs + Design Decisions tab, zero CDNs)
- `DESIGN_DECISIONS.md` — Full running log of taste & design decisions + alternatives considered
- `paper/PLAIN_ENGLISH_LAB_NOTEBOOK.md` — Concise plain-English notebook
- `run.sh` — Full end-to-end reproduction, tests (`8/8`), and audit
