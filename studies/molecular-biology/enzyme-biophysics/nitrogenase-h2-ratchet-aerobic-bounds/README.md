# Nitrogenase Obligate $\text{H}_2$-Evolution Ratchet, Mo/V/Fe Isozyme Stoichiometry & Aerobic $\text{O}_2$-Protection Impossibility Bounds

**Author:** Pomirleanu Vlad-Andrei  
**Target Challenge:** FutureHouse Millennium Problem #12 (*New Nitrogenases*)  
**Compiled Paper:** [nitrogenase_h2_ratchet_aerobic_bounds.pdf](paper/nitrogenase_h2_ratchet_aerobic_bounds.pdf) · **LaTeX Source:** [nitrogenase_h2_ratchet_aerobic_bounds.tex](paper/nitrogenase_h2_ratchet_aerobic_bounds.tex)  
**Formal Proofs (`Lean 4.36.0`):** [NitrogenaseRatchetBounds.lean](formal/NitrogenaseRatchetBounds.lean) · **Toolchain:** [lean-toolchain](formal/lean-toolchain)  
**Interactive Offline Workbench:** [explorer.html](interactive/explorer.html)  
**Protocol:** [PROTOCOL.md](PROTOCOL.md) · **Design Decisions:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)

> **Epistemic & Scope Statement:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## Executive Summary of Quantitative Findings

1. **Exact 9-State Thorneley–Lowe Triple-Product & Microscopic `16 + 4w` MgATP Factorization (`[CONDITIONAL MATH]`, Theorem 1 & SymPy `T1`):**  
   Stationary node-by-node flux conservation across $E_0 \dots E_7$ and $E_4(\text{N}_2\cdot 2\text{H})$ simplifies without approximation to:
   $$\frac{J_{\text{H}_2}}{J_{\text{N}_2}} = (1 + a)(1 + b)(1 + c), \qquad \frac{\text{MgATP}}{\text{N}_2} = 12 + 4(1 + a)(1 + b)(1 + c)$$
   where $a = k_{L2}/k_e$, $b = k_{L3}/k_e$, and $c = \frac{k_{L4}(k_e + k_{\text{rev}}p_{\text{H}_2})}{k_{\text{re}}p_{\text{N}_2}k_e}$. Across `500` random 9-state Continuous-Time Markov Chain evaluations, maximum numerical relative discrepancy is `6.14e-15` (`0/500` violations).
2. **Hyperbaric $50\text{ atm}$ Simpson–Burris Floor & Zero-Parameter `1 atm` Synthesis (`[CONDITIONAL MATH + OBSERVED DATA]`, Theorem 2 & [module2_isozyme_kinetics_stoichiometry.json](results/module2_isozyme_kinetics_stoichiometry.json)):**  
   Even as $p_{\text{N}_2} \to \infty$ drives $c \to 0$, pre-$E_4$ hydride protonolysis bounds $\lim_{p_{\text{N}_2}\to\infty} J_{\text{H}_2}/J_{\text{N}_2} = (1+a)(1+b) > 1$ whenever $a>0$ or $b>0$. Multiplying the observed hyperbaric `MoFe` floor (`1.1265` at `50 atm` $\text{N}_2$, `PMID:6585956`; `1.13` at `339 kPa`, `PMID:8424785`) by the independent $E_4(4\text{H})$ branching term $1 + (5.1\text{ atm}^{-1} \times 1\text{ atm})^{-1} = 1.1961$ (`PMID:30183278`) yields a zero-fit `1 atm` prediction **`1.352` $\text{H}_2/\text{N}_2$ (`17.41 MgATP/N2`)**, matching high-flux wild-type *A. vinelandii* `MoFe` in EuropePMC JATS XML `PMC11913218` (**`1.297`, `17.19 MgATP/N2`**) within `4.2%`, while predicting `VFe` $K_m^{\text{app}}(\text{N}_2) = 0.217\text{–}0.269\text{ atm}$ (observed `0.30 atm`).
3. **Super-Additive Isozyme Waste Amplification (`MoFe -> VFe -> FeFe`, Theorem 3 & `PMC9310841` / `PMC11913218`):**  
   Across live-parsed JATS XML tables, `1 atm` $\text{H}_2/\text{N}_2$ increases from **`1.30–1.35` (`17.4 MgATP/N2`)** in `MoFe` to **`3.46` (`25.84 MgATP/N2`)** in `VFe` (`PMC11913218` `CA11.70`) and **`4.896 ± 0.415` (`31.59 ± 1.66 MgATP/N2`)** across `n = 5` clean purified `FeFe` (`AnfDGK`) preparations (`PMC9310841` Table 1; surging to `13.60` = `66.4 MgATP/N2` under `+5 μM V` misincorporation). By Theorem 3, **`37.5%` (`+3.69 ATP/N2`)** of wasted ATP in `VFe` and **`43.1%` (`+6.72 ATP/N2`)** in `FeFe` arise strictly from multiplicative cross-epistasis $4(ab + ac + bc + abc)$ between pre-$E_4$ hydride loss and slower $E_4$ reductive elimination.
4. **16-Structure RCSB PDB Atomic Invariance & `11.8`-Order `FeSII` Tunneling Shutdown (`[OBSERVED DATA]`, [module3_pdb_audit.json](results/module3_pdb_audit.json)):**  
   Across `16` crystal and cryo-EM structures (`1.00–3.00 Å`, min UniProt identity `94.82%`), catalytic `Fe2–Fe6` (`2.561, 2.612, 2.579 Å`), interstitial carbide `C–Fe` (`1.995, 2.017, 2.000 Å`), and `P-cluster -> M-cluster` (`13.285, 13.673, 13.580 Å`) remain invariant across `MoFe`, `VFe`, and `FeFe`. Across inter-component electron-transfer states, `[4Fe-4S] -> P-cluster` edge distance expands from **`14.626 Å`** (`1N2C` `MoFe ADP·AlF4-`) and **`14.703 Å`** (`8OIE` `FeFe ADP·AlF3`) to **`19.883 Å`** in nucleotide-free `2AFH` (`325×` Marcus attenuation) and **`39.253 Å`** in the cryo-EM ternary `MoFe–NifH–FeSII` ("Shethna") $\text{O}_2$-locked complex `8RHP` (`140` `<4.5 Å` heavy-atom contacts to `NifH`, `238` to `NifDK`; **`1.72 × 10^-12` tunneling ratio**).
5. **Passive-Membrane Aerobic Impossibility & `15,105`-Protein UniProt Genomic Atlas (`[CONDITIONAL MATH + OBSERVED DATA]`, Theorems 6–8 & [module4_uniprot_diazotroph_atlas.json](results/module4_uniprot_diazotroph_atlas.json)):**  
   Theorem 6 demonstrates that for *any* passive membrane conductance $G > 0$ and $\text{O}_2/\text{N}_2$ permeability ratio $\kappa = P_{\text{O}_2}/P_{\text{N}_2} \approx 2.0$, active respiratory $\text{O}_2$ scavenging must satisfy $V_{\text{resp}} \ge \kappa \frac{O_{\text{ext}} - O_{\text{crit}}}{N_{\text{ext}}} J_{\text{fix}}$ **independently of $G$** (and spherical core anoxia requires Thiele modulus $\phi \ge 10.91$, $\text{Da} \ge 119.0$). Across **`15,105` UniProtKB nitrogenase-superfamily entries** yielding **`2,040` verified catalytic diazotroph organisms** (`788` non-diazotrophic `Bch/Chl/Nfl` organisms excluded), microaerobic `bd`-oxidase `CydA` enriches strongly in aerobic/microaerobic diazotrophs (`73.19%` vs `41.59%` in obligate anaerobes, **Fisher `OR = 3.83, p = 1.15e-38`**, `10,000`-permutation `Z = +13.05`), `FeSII` occurs strictly in aerobes (`3.15%` vs `0.00%`, `p = 9.22e-8`, with **`96.97%` (`32/33`) co-encoding `CydA`**), and high-ATP `VFe/FeFe` nitrogenases enrich in obligate anaerobes vs aerobes (`14.37%` vs `8.30%`, `OR = 1.85, p = 9.92e-5`) and in heterocystous vs non-heterocystous cyanobacteria (`23.24%` vs `0.00%`, `p = 1.56e-7`).
6. **Radical-SAM `NifB -> NifEN -> NifDK` Mitochondrial Biogenesis Bottleneck & Compact Archaeal Rescue (`[CONDITIONAL MATH + OBSERVED DATA]`, Theorems 9–10 & [module5_nifb_maturation_mitochondrial_rescue.json](results/module5_nifb_maturation_mitochondrial_rescue.json)):**  
   Theorem 9 (`nifb_sequential_maturation_pipeline_yield` / `archaeal_nifb_pipeline_dominance`) and Theorem 10 (`mitochondrial_holoenzyme_steady_state_threshold`) demonstrate weakest-link multiplication $Y_{\text{tot}}(O_{\text{in}}) = \prod_i \frac{k_{\text{mat},i}}{k_{\text{mat},i}+k_{\text{ox},i}O_{\text{in}}} \le \min_i Y_i$ and an unconditional `NifB`-imposed matrix $\text{O}_2$ ceiling even if mature `holo-NifDK` were $\text{O}_2$-immune ($k_{\text{ox,DK}}=0$). Exact 256-ray Shrake–Rupley `1.40 Å` SASA across `NifB` crystal structures shows open 3-cluster `NifB` (`7JMB`: **`90.96 Å²`**) exposes **`12.06×`** more `[Fe-S]` surface than buried `FeMo-co` (`3U7Q`: **`7.54 Å²`**; `P-cluster`: **`0.25 Å²`**; `FeSII`-locked `NifH` in `8RHP`: **`0.00 Å²`** vs `21.37 Å²` unprotected `2AFH`), while resting archaeal `NifB` (`6Y1X`) closes a loop plug that cuts exposure `7.87-fold` to **`11.56 Å²`**. Across **`5,840` UniProt biogenesis proteins** (`1,560` `NifB` + `4,280` `NifEN`), compact single-domain `SAM`-only `NifB` (`~308 aa`, lacking the aggregation-prone `PF02579` `NifX` tail of `~474 aa` bacterial fusions) enriches in Archaea vs Bacteria (**`97.32%` vs `5.50%`, Fisher `OR = 624.7, p = 1.37e-110`**) and drives natural `NifEN`-bypass (**`12.40%` vs `0.60%`, `OR = 23.4, p = 5.34e-12`**, corroborated by `PMC11573651` *Roseiflexus*), explaining why `100%` of functional `NifB` hits in yeast mitochondria (`2/3` vs `0/25`, `p = 0.00794`, `PMC6911178`) and *Nicotiana* organelles (`3/3` vs `0/27`, `p = 2.46e-4`, `PMC9239050`; plus `137 nmol C2H4/min/mg` in transgenic rice mitochondria, `PMC9486962`) are compact archaeal orthologs that expand tolerable mitochondrial $O_{\text{in}}$ **`5.0×` to `8.4×`** (`0.31 μM -> 1.55–2.59 μM`).

---

## Summary Tables

### 1. Pure `Lean 4.36.0` & `SymPy` Verified Bounds (`[CONDITIONAL MATH]`)

| ID | Formal Bound | `Lean 4.36.0` Theorem | SymPy Residual | 500-Draw MC Violations |
|---|---|---|---|---:|
| **T1** | 9-State Thorneley–Lowe Triple-Product & `12 + 4r` MgATP | `thorneley_lowe_triple_product` / `thorneley_lowe_microscopic_atp` | `0` | `0 / 500` |
| **T2** | Hyperbaric Simpson–Burris Floor & Exact $K_m^{\text{app}}(\text{N}_2)$ | `simpson_burris_hyperbaric_floor` / `simpson_burris_strict_early_leak` | `0` | `0 / 500` |
| **T3** | Super-Additive `MoFe -> VFe -> FeFe` Waste Epistasis | `isozyme_waste_superadditivity` | `0` | `0 / 500` |
| **T4** | Selective $E_4$ $\text{H}_2$ Inhibition, $E_2$-$\text{C}_2\text{H}_2$ Invariance & `2:1` `HD` | `selective_h2_inhibition_and_hd_stoichiometry` | `0` | `0 / 500` |
| **T5** | Constant-Charge Reductive-Elimination Thermodynamic Trigger | `coupled_reductive_elimination_trigger` | `0` | `0 / 500` |
| **T6** | Passive-Membrane Gas-Selectivity Impossibility ($G$-Invariant) | `aerobic_passive_membrane_impossibility` | `0` | `0 / 500` |
| **T7** | 3D Spherical Reaction-Diffusion Thiele–Biot Core Anoxia | `SymPy_PDE_extension_of_T6` ($\phi_{\text{crit}} = 10.9066$) | `0` | `0 / 500` |
| **T8** | Coupled Respiratory Protection ATP Self-Powering Threshold | `respiratory_atp_coupling_feasibility` | `0` | `0 / 500` |
| **T9** | `FeSII` Shethna Switch Resynthesis Ceiling & Burst Bifurcation | `fesii_shethna_switch_duty_cycle_bound` | `0` | `0 / 500` |
| **T10** | Marcus `[4Fe-4S] -> P-Cluster` Tunneling Attenuation | `SymPy_Marcus_ET_extension` | `0` | `0 / 500` |
| **T11** | Sequential `NifB` Weakest-Link & Compact Archaeal / `NifEN`-Bypass Dominance | `nifb_sequential_maturation_pipeline_yield` / `archaeal_nifb_pipeline_dominance` | `0` | `0 / 500` |
| **T12** | Coupled Mitochondrial `[Fe-S]` Supply & `NifB` Radical-SAM $\text{O}_2$ Ceiling | `mitochondrial_holoenzyme_steady_state_threshold` | `0` | `0 / 500` |

### 2. Plant & Microbial Organellar Aerobic Feasibility (`[CONDITIONAL MATH + EXPLORATORY EVALUATION]`)

| Cellular Compartment | $O_{\text{ext}}$ ($\mu$M) | $\text{P/O}_{\text{scav}}$ | Thm. 6 Min $V_{\text{resp}}/J_{\text{fix}}$ | Avail. $V_{\text{resp}}/J_{\text{fix}}$ | `MoFe` Net Ext. ATP/$\text{N}_2$ | Status |
|---|---:|---:|---:|---:|---:|---|
| Daytime Chloroplast Stroma (PSII Active) | `300.0` | `0.0` | `1.200` | `0.25` | `17.41` | Infeasible ($\text{O}_2$ destruction + uncoupled) |
| Night / Root Non-Photosynthetic Plastid | `210.0` | `0.0` | `0.840` | `0.40` | `17.41` | $\text{O}_2$-unsafe without exogenous ATP + oxidase |
| Plant Mitochondrial Matrix (Respiring) | `180.0` | `2.3` | `0.720` | `4.50` | **`0.00`** | **Feasible ($\text{O}_2$-safe + 100% ATP self-powered)** |
| Root Nodule Symbiosome (Leghemoglobin) | `0.05` | `2.0` | `0.000` | `3.80` | `2.21` | **Feasible (buffered $< O_{\text{crit}}$ + coupled)** |
| *Azotobacter vinelandii* (`CydAB` + `FeSII`) | `250.0` | `1.5` | `1.000` | `8.00` | **`0.00`** | **Feasible (ultra-respiration + burst clutch)** |

---

## Repository Structure & Data Attribution

- [formal/NitrogenaseRatchetBounds.lean](formal/NitrogenaseRatchetBounds.lean) — Pure core `Lean 4.36.0` formalization of Theorems 1–10 over `Rat`.
- [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) $\to$ [results/module1_symbolic_theorems.json](results/module1_symbolic_theorems.json) — 12 `SymPy` symbolic theorems + 6,000 Monte Carlo checks.
- [src/module2_isozyme_kinetics_stoichiometry.py](src/module2_isozyme_kinetics_stoichiometry.py) $\to$ [results/module2_isozyme_kinetics_stoichiometry.json](results/module2_isozyme_kinetics_stoichiometry.json), [data/isozyme_stoichiometry_benchmarks.csv](data/isozyme_stoichiometry_benchmarks.csv) — Live EuropePMC JATS XML (`PMC9310841`, `PMC11913218`, `PMC13812686`, `PMC4012840`, `PMC9977276`, `PMC11253609`) & core REST benchmarks (`PMID:6585956`, `30183278`, `31283201`, `8424785`, `1336937`).
- [src/module3_pdb_audit.py](src/module3_pdb_audit.py) $\to$ [results/module3_pdb_audit.json](results/module3_pdb_audit.json) — 16-structure RCSB PDB mmCIF + UniProt FASTA active-site, nucleotide-trap, and `8RHP` `FeSII` geometry audit.
- [src/module4_uniprot_diazotroph_atlas.py](src/module4_uniprot_diazotroph_atlas.py) $\to$ [results/module4_uniprot_diazotroph_atlas.json](results/module4_uniprot_diazotroph_atlas.json), [data/diazotroph_species_summary.csv](data/diazotroph_species_summary.csv) — 15,105-protein UniProtKB diazotroph evolutionary & $\text{O}_2$-protection genomic atlas.
- [src/module5_nifb_maturation_mitochondrial_rescue.py](src/module5_nifb_maturation_mitochondrial_rescue.py) $\to$ [results/module5_nifb_maturation_mitochondrial_rescue.json](results/module5_nifb_maturation_mitochondrial_rescue.json) — 5,840-protein `NifB/NifEN` scaffold genomics, 3D Shrake–Rupley `[Fe-S]` exposure (`7JMB`, `7BI7`, `6Y1X` vs `3U7Q`, `2AFH`, `8RHP`), and live EuropePMC mitochondrial `NifB` screen validation (`PMC4855529`, `PMC5601070`, `PMC6911178`, `PMC9239050`, `PMC9486962`, `PMC11573651`).
- [src/build_figures.py](src/build_figures.py) $\to$ [figures/F1_thorneley_lowe_ratchet_and_hyperbaric_bounds.pdf](figures/F1_thorneley_lowe_ratchet_and_hyperbaric_bounds.pdf) .. [figures/F6_nifb_biogenesis_sasa_and_mitochondrial_rescue.pdf](figures/F6_nifb_biogenesis_sasa_and_mitochondrial_rescue.pdf).
- [src/build_explorer.py](src/build_explorer.py) $\to$ [interactive/explorer.html](interactive/explorer.html) — 100% offline interactive quantitative simulator.
- [tests/test_study.py](tests/test_study.py) & [audit/independent_verify.py](audit/independent_verify.py) — End-to-end pytest suite and pre-push epistemic/Lean/packaging audit gate.

**Database & Literature Licensing Notice:** Protein sequence and domain records were retrieved from the UniProt Database (`uniprot.org/help/license`); 3D macromolecular coordinates from the RCSB Protein Data Bank (`rcsb.org/pages/usage-policy`); and open-access JATS XML full texts (`PMC9310841`, `PMC11913218`, `PMC13812686`, `PMC4012840`, `PMC9977276`, `PMC11253609`, `PMC5563456`, `PMC11754109`) from Europe PMC (`europepmc.org`). Users reusing individual open-access articles or database records should consult each source's license terms.

## End-to-End Reproduction

```bash
bash run.sh
```
