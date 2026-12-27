# Three-Dimensional Multi-State Biophysics, Kinetic Trapping, and Two-Axis Clinical Triage of Menin Inhibitor Resistance in Acute Leukemia

**Author:** Pomirleanu Vlad-Andrei  
**Status:** **Substantially Solved** *(3D physics, kinetic bounds & 10 theorems proved · Reversible G331D & MEN1-WT switching disproved · Prospective wet-lab & clinical trial validation still open)*  
**Paper:** [paper/main.pdf](paper/main.pdf) ([LaTeX source](paper/main.tex))  
**Formal Proofs:** [proofs/MeninEscapeProofs.lean](proofs/MeninEscapeProofs.lean) ([axiom log](proofs/lean.log) — 10 Lean 4 theorems, 0 `sorry`, 0 custom axioms)  
**Data Provenance:** [DATA_SOURCES.md](DATA_SOURCES.md)

> **Verdict at a glance — What is proved, disproved, solved, and still open:**
> - **Proved:** Ten machine-checked Lean 4 theorems establish the exact coupled Cheng--Prusoff competitive ratio (`ic50_ratio_eq`), guaranteed collateral hypersensitivity whenever a mutation weakens MLL1 while sparing an alternate inhibitor (`collateral_hypersensitivity`), the `G331D` slow-off-rate kinetic ceiling (`kinetic_trapping_floor`), strict 9.7-fold kinetic breakthrough via targeted menin degradation (`protac_beats_kinetic_trap`), strict minimax escape-hazard reduction under dual inhibition (`dual_inhibitor_minimax_dominance`), the exact transversion blind spot of CRISPR base editors (`base_editor_blindspot_exact`), and the mathematical futility of switching between reversible menin inhibitors during non-genetic `MEN1`-wild-type relapse (`nongenetic_switch_futility`).
> - **Disproved:** (1) That standard adenine/cytosine CRISPR base-editor screens capture the full resistance landscape (**64.3%--74.2%** of viable 1-nt escapes, `57` novel variants, are transversions invisible to ABE/CBE); (2) that pairing the two FDA-approved inhibitors **revumenib + ziftomenib** suppresses escape (it cuts somatic hazard by only **21.0%**, $H = 42.25$, worse than enzomenib or bleximenib monotherapy alone); and (3) that any reversible menin inhibitor switch can overcome `G331D` kinetic trapping ($t_{90\%} = 79.7\text{ h}$ even at infinite dose; `70.7%` intact at 12 h) or decoupled `MEN1`-WT bypass ($\alpha = 0$).
> - **Solved:** A strictly zero-fit 3D multi-state biophysical engine (`v6`, explicit covalent-graph rotatable-tail relaxation + neighbor side-chain repacking across all `2,413` pocket substitutions) predicts biochemical $K_i$ shifts at **$r = 0.766$** ($p = 7.93 \times 10^{-7}$), **$\rho = 0.807$**, **RMSE `0.86 kcal/mol`**, **Hyper-AUC `0.947`**, generalizes to **40 strictly unseen cellular $\text{IC}_{50}$ pairs** at **$r = 0.740$ / AUROC `0.867`** (invariant across $\pm 25\%$ parameter sweeps: `0.861`--`0.875`), matches an independent multi-laboratory external cohort at **$\rho = 0.850$**, maps the exact `2,314.6 Å³` escape-proof MLL1 pharmacophore core, flags ancestry-enriched gnomAD v4.1 germline alleles (`T349M`, `M327V`, `R335C/H`, `L380V`), and unifies on-target `MEN1` and non-genetic `MEN1`-WT relapses into a Two-Axis Clinical Resistance Triage framework.
> - **Still open:** Experimental saturation prime-editing/TR-FRET validation of the 57 unscreened 1-nt transversions and gnomAD germline alleles, prospective clinical trial testing of upfront minimax pairs (`Ziftomenib + Bleximenib`) with serial plasma cfDNA subclone tracking, and clinical dosing/differentiation-syndrome optimization for menin PROTACs and orthogonal `KAT6/7` (`PF-9363`) or `MEK` combinations.

---

## Summary of the Paper

Menin inhibitors---including revumenib (SNDX-5613), ziftomenib (KO-539), bleximenib (JNJ-75276617), enzomenib (DSP-5336), and emilumenib (DS-1594)---induce deep remissions in *KMT2A*-rearranged, *NPM1*-mutant, and *NUP98*-rearranged acute leukemias, yet relapse occurs rapidly through somatic `MEN1` pocket mutations (~38.7% of clinical relapses) or non-genetic `MEN1`-wild-type bypass (~40--60%).

This study integrates **30 high-resolution X-ray crystal structures**, a **zero-fit 3D multi-state physics engine** across all **2,413** single-amino-acid pocket substitutions, **10 machine-checked Lean 4 theorems**, **gnomAD v4.1** human germline constraint data, and open-access biochemical, cellular, base-editor, and clinical patient datasets ([paper/main.pdf](paper/main.pdf)).

### Main Findings

1. **Zero-fit 3D rotatable-tail physics reaches sub-1 kcal/mol accuracy without training on mutation labels:** Distinguishing rigid ring cores from rotatable acyclic pendant tails (Rodrigues 3D torsion sampling) and allowing surface pocket-wall neighbor repacking yields **$r = 0.766$** ($p = 7.93 \times 10^{-7}$), **$\rho = 0.807$**, **RMSE `0.86 kcal/mol`**, **Res-AUROC `0.857`**, and **Hyper-AUROC `0.947`** on 30 TR-FRET $K_i$ pairs, transferring cleanly to **40 strictly unseen cellular $\text{IC}_{50}$ pairs** ($r = 0.740$, **AUROC `0.867`**) and an independent multi-laboratory benchmark including clinical patient rescue ($\rho = 0.850$, $p = 0.0037$).
2. **Substrate-envelope overhang governs somatic escape burden:** Enzomenib sits **93.0%** inside native MLL1's volume (`0.0%` atoms $>3\text{ Å}$ outside) and incurs only **30** viable 1-nt escapes ($H = 34.50$). Bleximenib shows the lowest real mutant crystal clash (**10.4 Å³ / 2.2%**). Ziftomenib overhangs by **39%** and incurs **56** viable 1-nt escapes ($H = 80.25$).
3. **64%--74% of viable 1-nt escapes sit in the CRISPR base-editor blind spot:** Across all six inhibitors, **57** viable 1-nt transversions (including `M327R`, `G331C/V`, `V376F`) are unreachable by standard ABE/CBE base-editor screens.
4. **Minimax dual-inhibitor optimization:** **Bleximenib + M-808 (covalent Cys334)** slashes somatic escape hazard by **92.1%** ($H = 2.75$, leaving only **2** viable 1-nt escapes). Among clinical reversible drugs, **Ziftomenib + Bleximenib** cuts hazard by **59.7%** ($H = 14.00$), whereas **Revumenib + Ziftomenib** cuts hazard by only **21.0%** ($H = 42.25$).
5. **Breaking `G331D` kinetic trapping and `MEN1`-WT bypass:** Under `G331D` ($t_{1/2} = 24\text{--}72\text{ h}$), even an infinite-dose reversible pill needs **$t_{90\%} = 79.7\text{ h}$** (`70.7%` intact at 12 h), whereas a **menin PROTAC** ($k_{\text{deg}} = 0.25\text{ h}^{-1}$) cuts $t_{90\%}$ **9.7× to `8.3 h`** (`3.5%` intact). For `MEN1`-WT relapses (`PRC1.1`/`BCOR`, `RAS`/`MAPK`, `NUP98`-r), reversible menin switching is mathematically futile (Theorem 10) and requires orthogonal `KAT6/7` (`PF-9363`), `BCL2`, or `MEK` co-targeting.
6. **Pre-existing human germline pharmacogenetics (gnomAD v4.1):** Thirteen viable germline pocket alleles are predicted to confer baseline single- or multi-drug resistance (`T349M` 3.4× SAS, `M327V`, `R335C` 8.6× AFR, `R335H`, `L380V` 46.6× ASJ, `H322Y`, `I377F` EAS), while common alleles `E371D` (`AC = 219`) and `V372I` (`AC = 40`, 25.6× AMR) remain drug-sensitive.

---

## Prior Field Contributions Built Upon

| Research Group / Resource | Landmark Study / Archive | What This Study Built Upon |
| :--- | :--- | :--- |
| **Dana-Farber / MSKCC / Syndax** (Perner, Stein, Armstrong et al.) | [*Nature* 2023](https://doi.org/10.1038/s41586-023-05755-9) | Discovery of clinical `MEN1` pocket mutations (`M327`, `G331`, `T349`, `S160`) in AUGMENT-101 |
| **CRISPR Base-Editor & Structural Atlas** | [*Nature Communications* 2026 (`PMC13377036`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC13377036/) | 30 TR-FRET $K_i$ pairs, 65 cellular $\text{IC}_{50}$ shifts, 2,478 ABE/CBE screen rows, and WT/M327I co-crystals |
| **University of Michigan** (Grembecka, Cierpicki et al.) | [*Blood* 2026 (`PMC13507986`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC13507986/) | Independent ziftomenib/revumenib MV4;11 $\text{GI}_{50}$ benchmark and `8VA6`/`8VA5`/`9PY8`/`9PY9` crystals |
| **MSKCC / NYU Clinical Rescue** | [*Leukemia* 2026 (`PMC13233292`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC13233292/) | Clinical eradication of revumenib-resistant `M327I` (`29.8% → 0.000%`) after switch to bleximenib |
| **Janssen / Bleximenib Preclinical** | [*Blood* 2024 (`PMC11419783`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11419783/) | Bleximenib (`JNJ-75276617`) activity against `M327I` and `T349M` models |
| **G331D Kinetic Trapping** (Soto et al.) | [*JBC* 2024 (`PMC11490872`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC11490872/) | Experimental MLL1 dissociation rates (`t1/2` 7.7 min → 24--72 h) and mutant MLL1 co-crystals (`9C4S`--`9C4V`) |
| **KAT6A/7 (`PF-9363`) Epigenetic Bypass** (Huang & de Bock; Gordon; Michmerhuizen) | [*Cancer Discovery* / `PMC12630542`](https://pmc.ncbi.nlm.nih.gov/articles/PMC12630542/) | `PF-9363` efficacy against `G331D+T349M` and `MEN1`-WT `NUP98`-r / `MLL`-r PDXs |
| **DFCI / COG Menin + MEK Combination** (Pikman, Stegmaier et al.) | [*Blood Advances* 2026 (`PMC13334795`)](https://pmc.ncbi.nlm.nih.gov/articles/PMC13334795/) | COG `N=1,750` `RAS`-mutant `KMT2A`-r prognosis (`51.2%`) and Menin + MEK PDX synergy |
| **Plasma cfDNA Surveillance** | [`PMC13272672`](https://pmc.ncbi.nlm.nih.gov/articles/PMC13272672/) | Early plasma cfDNA detection of emergent `MEN1` resistance clones |
| **RCSB PDB, UniProt & gnomAD v4.1** | [RCSB PDB](https://www.rcsb.org) · [UniProt `O00255`](https://www.uniprot.org/uniprotkb/O00255) · [gnomAD v4.1](https://gnomad.broadinstitute.org) | 30 mmCIF structures, exact 610-aa/615-aa isoform mapping, and 713 human germline missense alleles |

---

## Visual Overview

### 1. Substrate-Envelope Overhang and 3D Pocket Contact Fingerprints
![Substrate-envelope overhang and contact fingerprints](figures/dark/f1_envelope_contacts_dark.png)

### 2. Zero-Fit `v6` Validation and Physical Ablation Ladder
![Zero-fit validation and ablation ladder](figures/dark/f2_validation_ablation_dark.png)

### 3. CRISPR Base-Editor Transversion Blind Spot and Five-Drug Rescue Matrix
![Transversion blind spot and five-drug rescue matrix](figures/dark/f3_transversion_rescue_matrix_dark.png)

### 4. Minimax Two-Drug Combinations and gnomAD v4.1 Germline Pharmacogenetics
![Minimax two-drug combinations and gnomAD pharmacogenetics](figures/dark/f4_minimax_gnomad_dark.png)

### 5. Escape-Proof 3D Pharmacophore, G331D PROTAC Kinetics, and Two-Axis Clinical Triage
![Escape-proof pharmacophore, G331D PROTAC kinetics, and clinical triage](figures/dark/f5_pharmacophore_g331d_triage_dark.png)

---

## Folder Contents

| Path | Contents |
| :--- | :--- |
| `paper/main.pdf`, `paper/main.tex` | Unified manuscript and LaTeX source |
| `proofs/MeninEscapeProofs.lean`, `proofs/lean.log`, `proofs/check-lean.sh` | 10 machine-checked Lean 4 theorems and verified standard-axiom log |
| `code/` | Reproducible Python pipeline: experimental parsing, structural anatomy, `v6` rotatable-tail engine, pharmacophore/ODE solver, hostile audit, and figure generator |
| `results/` | Frozen structural tables, experimental benchmarks, 3D volumetric pharmacophore & PROTAC ODE outputs, full 2,413-variant `v6` atlas, sensitivity sweeps, minimax pairs, watchlist, gnomAD pharmacogenetics, and Two-Axis triage matrix |
| `figures/light/`, `figures/dark/` | All five publication figure pairs (`f1`--`f5`) in light (paper) and dark (README) themes |
| `DATA_SOURCES.md` | Complete public provenance for all 30 PDB structures, 8 Europe PMC papers, UniProt/RefSeq isoforms, and gnomAD v4.1 |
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
