# Four-State Structural Biophysics, Nucleotide-Cycling Kinetics, and Orthogonal OFF+ON Escape Minimization Across KRAS G12C, G12D, and Pan-RAS Tri-Complex Inhibitors

**Author:** Pomirleanu Vlad-Andrei  
**Status:** **Substantially Solved** *(4-state 3D physics, kinetic/stoichiometric bounds & 10 Lean 4 theorems proved · Switch-II+Switch-II combos & decoupled bypass switching disproved · Prospective wet-lab & clinical trial validation still open)*  
**Paper:** [paper/main.pdf](paper/main.pdf) ([LaTeX source](paper/main.tex))  
**Formal Proofs:** [proofs/KrasEscapeProofs.lean](proofs/KrasEscapeProofs.lean) ([axiom log](proofs/lean.log) — 10 Lean 4 theorems, 0 `sorry`, 0 custom axioms)  
**Data Provenance:** [DATA_SOURCES.md](DATA_SOURCES.md)

> **Verdict at a glance — What is proved, disproved, solved, and still open:**
> - **Proved:** Ten machine-checked Lean 4 theorems establish the exact steady-state GDP-OFF depletion and GTP-ON potentiation laws under nucleotide-cycling mutations (`gdp_fraction_decreases_with_cycling`, `off_state_cycling_escape`, `on_state_cycling_potentiation`), coupled competitive CYPA--Glue vs. RAF1-RBD thermodynamics (`tricomplex_raf1_competition_eq`), indirect effector-gain escape explaining `Y71H` (`effector_gain_escape_y71h`), collateral hypersensitivity (`collateral_hypersensitivity_kras`), minimax OFF+ON combination dominance (`dual_state_off_on_minimax`), the stoichiometric `CYPA` ceiling explaining `KRAS` copy-amplification escape (`kras_amplification_stoichiometric_escape`), exact base-editor transversion blind-spot hazard (`base_editor_transversion_blindspot`), and downstream bypass switch futility (`bypass_switch_futility`).
> - **Disproved:** (1) That pairing two Switch-II pocket inhibitors (`Adagrasib + Divarasib` or `Sotorasib + Adagrasib`) meaningfully suppresses evolutionary escape (it cuts somatic hazard by only **9.3%--19.5%**, leaving `36`--`59` shared escapes—worse than `RMC-6236` monotherapy alone); (2) that transition-only ABE/CBE CRISPR base-editor screens cover the KRAS resistance landscape (**67.2%--75.0%** of viable 1-nt escapes, `81` variants, are transversions invisible to ABE/CBE); and (3) that raising a stoichiometric `CYPA` molecular glue to infinite dose can suppress `KRAS`-amplified tumors once `[KRAS]<sub>tot</sub> > [CYPA]<sub>tot</sub>` (`34.0%` escapes at `1.5×` and `50.3%` at `2.0×`).
> - **Solved:** An analytical zero-fit four-state 3D biophysical engine (using the exact Theorem 2 kinetic formula $\Delta\Delta G_{\mathrm{cyc}} = RT\ln[(1+r_{\mathrm{mut}})/(1+r_{\mathrm{G12C}})]$) across `1,729` KRAS substitutions and all six clinical inhibitors (**Sotorasib, Adagrasib, Divarasib, MRTX1133, Daraxonrasib/RMC-6236, Elironrasib/RMC-6291**) achieves **global AUROC `0.950`** (95% CI `[0.892, 0.990]`; ±25% sweep `0.932`--`0.963`; pure 3D pocket-only `0.932`; within-Switch-II pocket selectivity `0.909`; Weiss et al. Ba/F3 $\mathrm{GI}_{50}$ $\rho = 0.759$), is independently corroborated by **40 OpenMM AMBER14+GBn2 flexible Switch-II relaxations** (resolving rigid-backbone misses `R68S` on Adagrasib $+0.49 \to +4.37$ and `Q61H` on RMC-6236 $+2.24 \to +0.34$ kcal/mol), uncovers a **5.0× higher experimental RAF1 lethal-loss barrier** at Tri-Complex sites (`30.0%` vs. `6.0%` in Weng *Nature* 2024 DMS), proves orthogonal OFF+ON combos slash escape hazard by **82.6%--98.4%**, maps ancestry-enriched gnomAD v4.1 germline pocket alleles, and builds a unified Two-Axis Clinical Resistance Triage framework.
> - **Still open:** Experimental saturation prime-editing or biochemical IC<sub>50</sub> validation of the 81 unscreened 1-nt transversions and gnomAD germline alleles, clinical dosing and tolerability trials for upfront orthogonal OFF+ON drug combinations, and clinical validation of catalytic KRAS PROTAC degraders and KRAS + TEAD/SHP2/MEK regimens for copy-amplified and lineage-plastic tumors.

---

## Summary of the Paper

This study directly takes up an explicit open problem framed in the **Outstanding Questions** of **Isermann, Sers, Der, and Papke** (*Trends in Cancer* 11(2):91–116, 2025; [`PMC13308734`](https://pmc.ncbi.nlm.nih.gov/articles/PMC13308734/)): *"whether the resistance mechanisms observed with KRAS G12C inhibitors will predominantly drive resistance in multiselective RAS(ON) therapies or if novel mechanisms will emerge as the resistance drivers,"* and *"will the combination strategies used with KRAS G12C inhibitors be directly applicable to multiselective RAS(ON) therapies, or could more effective combination approaches be identified?"* Direct KRAS inhibitors now span three structurally distinct classes—OFF-state covalent G12C Switch-II pocket inhibitors (sotorasib, adagrasib, divarasib), dual-state non-covalent G12D Switch-II inhibitors (MRTX1133), and ON-state cyclophilin A (`CYPA`) tri-complex molecular glues (daraxonrasib/`RMC-6236` and elironrasib/`RMC-6291`). Continuing the research of our predecessors—who discovered clinical Switch-II escape mutations (Awad, Tanaka, Koga, Weiss), solved the tri-complex RAS(ON) structures and clinical relapse biology (Holderfield, Jiang, Dilly, Hagenbeek), and mapped 3,453 experimental KRAS folding and effector free energies by deep mutational scanning (Weng, Faure, Escobedo & Lehner, *Nature* 2024)—this work unifies those empirical findings into a single zero-fit four-state 3D biophysical engine and ten machine-checked Lean 4 theorems to answer *why* resistance routes diverge across drug classes and *which* orthogonal combinations minimize evolutionary escape.

This study integrates **18 high-resolution RCSB PDB X-ray crystal structures**, **3,453 experimental Weng et al. (*Nature* 2024) deep mutational scanning free-energy measurements**, a **zero-fit four-state 3D biophysical engine**, **10 machine-checked Lean 4 theorems**, and **gnomAD v4.1** human germline population data ([paper/main.pdf](paper/main.pdf)).

### Main Findings

1. **Orthogonal RAF1 effector-envelope law (`0.0%` vs. `29.4%` overlap; `5.0×` higher fitness cost):** All five Switch-II pocket crystal states sit completely outside native RAF1-RBD (`0/27` residues, `9.7`--`12.0 Å` away), where only **6.0%** of experimental DMS mutations impair RAF1 binding. Tri-complex glues (`Glue + CYPA`) overlap **29.4%** of RAF1 contact residues, incurring a **30.0%** experimental lethal RAF1 penalty (**5.0× higher**) and cutting monotherapy 1-nt escapes nearly in half (`31`--`35` vs. `44`--`68`).
2. **Analytical zero-fit four-state 3D physics + OpenMM flexible-loop relaxation:** Replacing heuristic cycling penalties with the exact Theorem 2 formula $\Delta\Delta G_{\mathrm{cyc}} = RT\ln[(1+r_{\mathrm{mut}})/(1+r_{\mathrm{G12C}})]$, the engine achieves **global AUROC `0.950`** (`[0.892, 0.990]`; ±25% sweep `[0.932, 0.963]`), **pure 3D pocket-only AUROC `0.932`** ($n=48$), **within-Switch-II selectivity AUROC `0.909`** ($n=26$), and **Spearman $\rho = 0.759$** on Weiss et al. (`PMC9394399`) Ba/F3 $\mathrm{GI}_{50}$ fold-changes. Forty **OpenMM AMBER14+GBn2** flexible Switch-II relaxations resolve both rigid-backbone misses (`R68S` on Adagrasib $+0.49 \to +4.37$; `Q61H` on RMC-6236 $+2.24 \to +0.34$ kcal/mol).
3. **Orthogonal OFF+ON combinations crush somatic escape hazard by `82.6%`--`98.4%`:** **Sotorasib + RMC-6291** cuts hazard by **98.4%** ($H = 0.75$, leaving only 1 viable 1-nt escape `A59E`); **Sotorasib + RMC-6236** cuts hazard by **94.4%** ($H = 2.25$, 2 escapes); **Divarasib/Adagrasib + RMC-6236** cuts hazard by **83.9%**; and **MRTX1133 + RMC-6236** cuts G12D escape hazard by **82.6%** (leaving only `Y64`). Pairing two Switch-II drugs yields only **9.3%--19.5%** reduction.
4. **Nucleotide-cycling escape vs. ON-state potentiation and the `CYPA` stoichiometric ceiling:** `G13D`, `A59S`, `A146T`, `K117N`, and `Q61H` collapse f<sub>GDP</sub> from `28.6%` to `1.5%`--`4.5%` (`6.3×`--`18.9×` OFF-state IC<sub>50</sub> loss) while boosting ON-state target availability `+34%`--`+38%` (independently confirmed by Weng et al. DARPin K27 vs. K55 DMS shifts, $p = 9.76\times 10^{-3}$). Conversely, mutant `KRAS` copy amplification past `[CYPA]<sub>tot</sub>` forces `34.0%` (`1.5×`) to `50.3%` (`2.0×`) of active KRAS to escape stoichiometric sequestration (Theorem 8).
5. **67%--75% CRISPR base-editor blind spot and gnomAD v4.1 germline alleles:** **81** viable 1-nt transversions are invisible to ABE/CBE screens. gnomAD v4.1 (`KRAS pLI = 0.9998`) reveals ancestry-enriched pocket/cycling alleles including `R68T` (`18.4×` EAS), `H95Q/N`, `K117N` (`16.9×` SAS), `K117R` (`56.0×` ASJ), `T58I` (`27.4×` FIN), and `A59G` (`10.0×` AMR).

---

## Prior Field Contributions Built Upon

| Research Group / Resource | Landmark Study / Archive | What This Study Built Upon |
| :--- | :--- | :--- |
| **UNC Lineberger / Charité** (Isermann, Sers, Der, Papke) | [*Trends in Cancer* 2025 (`PMC13308734`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC13308734/) | Framed the motivating *Outstanding Questions* on whether G12C resistance drivers carry over to RAS(ON) multi-selective inhibitors and which combination strategies best suppress escape |
| **Lehner Lab / CRG** (Weng, Faure, Escobedo, Lehner) | [*Nature* 2024 (`PMC10866706`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC10866706/) | 3,453 experimental KRAS folding, RAF1, PI3K, RALGDS, and SOS1 free-energy measurements (`MOESM6`) |
| **Revolution Medicines** (Holderfield, Jiang et al.) | [*Nature* 2024 (`PMC11111408`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11111408/) · [*Cancer Discov* 2024 (`PMC11149917`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11149917/) | Daraxonrasib (`RMC-6236`) / `RMC-7977` tri-complex mechanism, clinical biology, and `9AX6`/`9BFX`/`8TBF` crystals |
| **Dana-Farber / MGH / Kindai** (Awad, Tanaka, Koga et al.) | [*NEJM* 2021](https://doi.org/10.1056/NEJMoa2105281) · [*Cancer Discov* 2021](https://doi.org/10.1158/2159-8290.CD-21-0365) · [*JTO* 2021](https://doi.org/10.1016/j.jtho.2021.04.015) | Clinical & saturation-mutagenesis resistance profiles for sotorasib and adagrasib (`Y96D`, `H95`, `R68S`, `Q99L`) |
| **Novartis / Mirati / Genentech** (Weiss, Wang et al.) | [*Cancer Discov* 2022 (`PMC9394399`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC9394399/) · [*J Med Chem* 2022](https://doi.org/10.1021/acs.jmedchem.1c01688) | Head-to-head Switch-II mutant IC<sub>50</sub> benchmarks, MRTX1133 (`7RPZ`/`7T47`), and divarasib (`9DMM`) crystals |
| **Genentech TEAD Bypass** (Hagenbeek et al.) | [*Nature Cancer* 2023 (`PMC10293011`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC10293011/) | YAP1/TEAD lineage plasticity bypass and pan-TEAD rescue |
| **RCSB PDB, NCBI RefSeq, Ensembl & gnomAD v4.1** | [RCSB PDB](https://www.rcsb.org) · [gnomAD v4.1](https://gnomad.broadinstitute.org) | 18 mmCIF structures, exact `NM_004985.5` / `ENST00000311936` codon mapping, and 131 germline missense alleles |

---

## Visual Overview

### 1. Orthogonal RAF1 Effector-Envelope Law and 3D Contact Fingerprints
![Orthogonal RAF1 envelope law and contact fingerprints](figures/dark/f1_orthogonal_envelope_contacts_dark.png)

### 2. Zero-Fit Multi-Class Validation and Six-Drug Orthogonal Rescue Matrix
![Zero-fit validation and six-drug rescue matrix](figures/dark/f2_zero_fit_validation_matrix_dark.png)

### 3. Nucleotide-Cycling Escape and CYPA Stoichiometric Amplification Ceiling
![Nucleotide-cycling escape and CYPA stoichiometric ceiling](figures/dark/f3_cycling_and_cypa_ceiling_dark.png)

### 4. Minimax Two-Drug Combinations and CRISPR Base-Editor Blind Spot
![Minimax two-drug combinations and base-editor blind spot](figures/dark/f4_minimax_blindspot_gnomad_dark.png)

### 5. Unified Two-Axis Clinical Resistance Triage Flowchart
![Unified Two-Axis KRAS clinical resistance triage](figures/dark/f5_two_axis_kras_triage_dark.png)

---

## Folder Contents

| Path | Contents |
| :--- | :--- |
| `paper/main.pdf`, `paper/main.tex` | Unified manuscript and LaTeX source |
| `proofs/KrasEscapeProofs.lean`, `proofs/lean.log`, `proofs/check-lean.sh` | 10 machine-checked Lean 4 theorems and verified standard-axiom log |
| `code/` | Complete Python pipeline: 3D anatomy & DMS parser, 4-state zero-fit physics engine, cycling/CYPA ODEs, minimax/gnomAD/audit script, and figure generator |
| `results/` | Frozen structural overhang tables, Weng DMS & gnomAD benchmarks, full 1,729-mutant 4-state physics atlas, minimax pairs, watchlist, ODE outputs, sensitivity sweep, and Two-Axis triage matrix |
| `figures/light/`, `figures/dark/` | All five publication figure pairs (`f1`--`f5`) in light (paper) and dark (README) themes |
| `DATA_SOURCES.md` | Complete public provenance for all 18 PDB structures, DMS tables, literature cohorts, and gnomAD v4.1 |
| `SHA256SUMS.txt` | Cryptographic integrity manifest for all tracked files in the study |

---

## Verification and Reproduction

```bash
# 1. Verify cryptographic SHA-256 integrity of all tracked files:
shasum -a 256 -c SHA256SUMS.txt

# 2. Verify all 10 Lean 4 theorems (zero external dependencies beyond Lean 4.36):
(cd proofs && ./check-lean.sh)

# 3. Recompile the LaTeX manuscript PDF:
(cd paper && tectonic main.tex)
```

*Note: This study presents computational biophysics, formal mathematical proofs, and secondary reanalyses of published public datasets. It is intended for research and hypothesis generation, not direct individual clinical decision-making.*

---

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)
